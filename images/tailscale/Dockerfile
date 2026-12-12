# syntax=docker/dockerfile:1

ARG TAILSCALE_VERSION=v1.106.5

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS build

ARG TARGETOS TARGETARCH
ARG TAILSCALE_VERSION

WORKDIR /src

RUN apk add --no-cache git \
 && git clone --branch "${TAILSCALE_VERSION}" --depth 1 \
      https://github.com/tailscale/tailscale.git . \
 && mkdir /out \
 && GOOS=$TARGETOS GOARCH=$TARGETARCH \
      TAGS="ts_kube,ts_package_container,ts_include_cli" \
      ./build_dist.sh --strip -o /out/tailscaled ./cmd/tailscaled

FROM tailscale/tailscale:${TAILSCALE_VERSION} AS upstream

# The base upstream uses for this release.
FROM tailscale/alpine-base:3.24@sha256:f5e0b974ffe44dffd2ed443b775f81f5ef9f168d45004240eef791871bb281f2

COPY --from=build /out/tailscaled /usr/local/bin/tailscaled
COPY --from=upstream /usr/local/bin/containerboot /usr/local/bin/containerboot

RUN ln -s tailscaled /usr/local/bin/tailscale

CMD ["/usr/local/bin/containerboot"]
