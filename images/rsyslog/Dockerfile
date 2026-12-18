# syntax=docker/dockerfile:1

FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

# The base can ship packages older than the patched ones in the repository.
RUN apk upgrade --no-cache \
 && apk add --no-cache rsyslog \
 && addgroup -S -g 10001 collector \
 && adduser -S -D -H -u 10001 -G collector collector

USER 10001:10001

ENTRYPOINT ["/usr/sbin/rsyslogd", "-n", "-iNONE", "-f", "/etc/rsyslog.conf"]
