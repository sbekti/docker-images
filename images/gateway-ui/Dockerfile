# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.24@sha256:73ccbb50bd7aee45389a12248d61e76f144a841429551fd6208201b535b09868 AS build

ARG TARGETOS TARGETARCH

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download
COPY *.go page.html ./

RUN go test ./... \
 && go vet ./... \
 && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags='-s -w' -o /gateway-ui .

FROM scratch

COPY --from=build /gateway-ui /gateway-ui

USER 65532:65532

EXPOSE 8080
ENTRYPOINT ["/gateway-ui"]
