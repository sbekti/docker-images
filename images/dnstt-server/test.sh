#!/bin/sh
# End to end: dnstt-client -> dnstt-server -> Dante -> the Internet, as in the Kubernetes pod.
set -eu
image=${1:-dnstt-server:test}
dockerfile="$(dirname "$0")/Dockerfile"
commit=$(sed -n 's/^ARG DNSTT_COMMIT=//p' "$dockerfile")
go=$(sed -n 's/^FROM .* \(golang:[^ ]*\) AS build$/\1/p' "$dockerfile")
work=$(mktemp -d)
pod="dnstt-test-$$"
trap 'docker rm -f "$pod" "$pod-server" "$pod-client" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
chmod 777 "$work"

docker run --rm --entrypoint sh "$image" -ec '
    test "$(id -u)" = 10001
    sockd -V -f /etc/sockd.conf
'
docker run --rm -v "$work:/keys" "$image" \
    -gen-key -privkey-file /keys/server.key -pubkey-file /keys/server.pub
docker run --rm -v "$work:/out" "$go" sh -ec "
    apk add --no-cache git >/dev/null
    git clone -q https://www.bamsoftware.com/git/dnstt.git /src
    cd /src && git checkout -q --detach $commit
    CGO_ENABLED=0 go build -o /out/dnstt-client ./dnstt-client
"

hardened="--read-only --cap-drop ALL --security-opt no-new-privileges --tmpfs /tmp"
# shellcheck disable=SC2086
docker run -d --name "$pod" $hardened --entrypoint sockd "$image" -f /etc/sockd.conf -p /tmp/sockd.pid >/dev/null
# shellcheck disable=SC2086
docker run -d --name "$pod-server" --network "container:$pod" $hardened -v "$work:/keys:ro" "$image" \
    -udp :5300 -privkey-file /keys/server.key t.test 127.0.0.1:1080 >/dev/null
# shellcheck disable=SC2086
docker run -d --name "$pod-client" --network "container:$pod" $hardened -v "$work:/keys:ro" \
    --entrypoint /keys/dnstt-client "$image" \
    -udp 127.0.0.1:5300 -pubkey-file /keys/server.pub t.test 127.0.0.1:7000 >/dev/null

curl() { docker run --rm --network "container:$pod" curlimages/curl:8.17.0 -sS -m 20 -o /dev/null -w '%{http_code}' \
    --socks5-hostname 127.0.0.1:7000 "$@"; }
test "$(curl https://example.com)" = 200
# SOCKS reply 2 means Dante's rules refused the destination.
for blocked in 169.254.169.254 10.0.0.1 127.0.0.1 192.168.1.1; do
    curl "http://$blocked/" 2>&1 | grep -q "connection to $blocked\. (2)" || { echo "not refused: $blocked" >&2; exit 1; }
done
# Names that resolve to private addresses must be refused too.
for blocked in localtest.me 10.0.0.1.nip.io; do
    curl "http://$blocked/" 2>&1 | grep -q "connection to $blocked\. (2)" || { echo "not refused: $blocked" >&2; exit 1; }
done
echo "dnstt-server: tunnel works and private destinations are refused"
