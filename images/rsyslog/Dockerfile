# syntax=docker/dockerfile:1

FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

# The base can ship packages older than the patched ones in the repository.
RUN apk upgrade --no-cache \
 && apk add --no-cache rsyslog \
 && addgroup -S -g 10001 collector \
 && adduser -S -D -H -u 10001 -G collector collector

USER 10001:10001

ENTRYPOINT ["/usr/sbin/rsyslogd", "-n", "-iNONE", "-f", "/etc/rsyslog.conf"]
