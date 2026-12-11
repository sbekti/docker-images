# syntax=docker/dockerfile:1

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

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
