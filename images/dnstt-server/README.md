# dnstt-server

[dnstt](https://www.bamsoftware.com/software/dnstt/) server with the
[Dante](https://www.inet.no/dante/) SOCKS5 server, for amd64 and arm64. Clients
such as Diglett reach the Internet through DNS queries: dnstt-server decrypts
each stream and hands it to Dante on `127.0.0.1:1080`.

Run the two processes side by side in one network namespace, such as one
Kubernetes pod:

```sh
dnstt-server -udp :5300 -privkey-file /keys/server.key t.example.com 127.0.0.1:1080
sockd -f /etc/sockd.conf -p /tmp/sockd.pid
```

`/etc/sockd.conf` accepts only local clients and allows CONNECT only to public
IPv4 addresses. It refuses private, loopback, link-local (including cloud
metadata), CGNAT, benchmarking, and multicast destinations, including hostnames
that resolve to them. It logs each CONNECT and its destination to stderr; every
client appears as `127.0.0.1` because streams arrive through dnstt-server.

Enforce the same limits with a network policy too. dnstt authenticates only the
server, so anyone who knows the domain and public key can use the proxy. Keep the
server off when it is not needed.

Generate a keypair with:

```sh
docker run --rm -v "$PWD:/keys" ghcr.io/sbekti/dnstt-server \
    -gen-key -privkey-file /keys/server.key -pubkey-file /keys/server.pub
```

UID and GID are 10001. The image runs with a read-only root file system when
`/tmp` is writable. The dnstt commit is pinned in the Dockerfile.

Build with `docker build -t dnstt-server:test images/dnstt-server` and run
`sh images/dnstt-server/test.sh dnstt-server:test`. The test builds the
matching dnstt-client and checks a real request through the tunnel.
