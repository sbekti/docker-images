# syntax=docker/dockerfile:1

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

# The base can ship packages older than the patched ones in the repository.
RUN apk upgrade --no-cache \
 && apk add --no-cache rsyslog \
 && addgroup -S -g 10001 collector \
 && adduser -S -D -H -u 10001 -G collector collector

USER 10001:10001

ENTRYPOINT ["/usr/sbin/rsyslogd", "-n", "-iNONE", "-f", "/etc/rsyslog.conf"]
