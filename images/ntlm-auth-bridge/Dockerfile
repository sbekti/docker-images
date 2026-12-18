# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS build

ARG TARGETOS TARGETARCH

WORKDIR /src

COPY go.mod main.go ./
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags='-s -w' -o /ntlm-auth-bridge .

FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

RUN apk add --no-cache samba-winbind-clients

COPY --from=build /ntlm-auth-bridge /usr/local/bin/ntlm-auth-bridge

EXPOSE 9555
ENTRYPOINT ["/usr/local/bin/ntlm-auth-bridge"]
