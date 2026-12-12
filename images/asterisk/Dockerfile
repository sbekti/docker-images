# syntax=docker/dockerfile:1

FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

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
