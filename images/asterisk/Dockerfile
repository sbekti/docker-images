# syntax=docker/dockerfile:1

FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

# A fixed ID lets Kubernetes verify that the container runs as non-root.
RUN addgroup -S -g 10001 asterisk \
 && adduser -S -D -H -u 10001 -G asterisk asterisk \
 && apk add --no-cache \
      asterisk \
      asterisk-sounds-en \
      asterisk-sounds-moh

USER 10001:10001

ENTRYPOINT ["/usr/sbin/asterisk"]
CMD ["-fp"]
