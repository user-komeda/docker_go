FROM almalinux:minimal@sha256:61a5d87b6ef31f1db8ac1a6f24fe99bc90e93ecc1234c56a61fc5caf980d8a3b AS base

ENV GO_VERSION=1.27.4

RUN microdnf update -y \
    && microdnf clean all


FROM base AS downloader

RUN microdnf install -y --setopt=install_weak_deps=0 \
        ca-certificates \
        curl-minimal \
        tar \
        gzip \
    && microdnf clean all

RUN curl -fsSL \
    "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" \
    -o /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm -f /tmp/go.tar.gz


FROM base AS builder

ENV GOROOT=/usr/local/go
ENV GOPATH=/go
ENV PATH="${GOROOT}/bin:${GOPATH}/bin:${PATH}"
ENV GOTOOLCHAIN=local
ENV CGO_ENABLED=0

RUN microdnf install -y --setopt=install_weak_deps=0 \
        git \
        openssh-clients \
        ca-certificates \
    && microdnf clean all

COPY --from=downloader /usr/local/go /usr/local/go

RUN mkdir -p "${GOPATH}/src" "${GOPATH}/bin" \
    && go version

RUN CGO_ENABLED=0 \
    GOOS=linux \
    GOARCH=amd64 \
    GOAMD64=v1 \
    GOMAXPROCS=4 \
    GOCACHE=/root/.cache/go-build \
    go build -p=4 -trimpath std

WORKDIR /app