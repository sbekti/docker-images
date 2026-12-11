# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM golang:1.27.4-alpine3.24@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS build

ARG TARGETOS TARGETARCH

WORKDIR /src

COPY go.mod main.go ./
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags='-s -w' -o /ntlm-auth-bridge .

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

RUN apk add --no-cache samba-winbind-clients

COPY --from=build /ntlm-auth-bridge /usr/local/bin/ntlm-auth-bridge

EXPOSE 9555
ENTRYPOINT ["/usr/local/bin/ntlm-auth-bridge"]
