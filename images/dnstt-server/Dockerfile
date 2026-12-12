# syntax=docker/dockerfile:1

ARG DNSTT_COMMIT=0c5c52a57d899c05428c116898941761a2ed83c2

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS build

ARG TARGETOS TARGETARCH
ARG DNSTT_COMMIT

WORKDIR /src

RUN apk add --no-cache git \
 && git clone https://www.bamsoftware.com/git/dnstt.git . \
 && git checkout --detach "${DNSTT_COMMIT}" \
 && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH \
      go build -trimpath -ldflags="-s -w" -o /out/dnstt-server ./dnstt-server

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

# The base can ship packages older than the patched ones in the repository.
RUN apk upgrade --no-cache \
 && apk add --no-cache dante-server \
 && addgroup -S -g 10001 dnstt \
 && adduser -S -D -H -u 10001 -G dnstt dnstt

COPY --from=build /out/dnstt-server /usr/local/bin/dnstt-server
COPY sockd.conf /etc/sockd.conf

USER 10001:10001

ENTRYPOINT ["/usr/local/bin/dnstt-server"]
