FROM almalinux:minimal@sha256:61a5d87b6ef31f1db8ac1a6f24fe99bc90e93ecc1234c56a61fc5caf980d8a3b

ENV GO_VERSION=1.27.4
ENV GOROOT=/usr/local/go
ENV GOPATH=/go
ENV PATH="${GOROOT}/bin:${GOPATH}/bin:${PATH}"
ENV GOTOOLCHAIN=local
ENV CGO_ENABLED=0

RUN microdnf install -y \
    git \
    openssh-clients \
    ca-certificates \
    curl-minimal \
    tar \
    gzip \
    make \
    && microdnf clean all

RUN curl -fsSL \
    "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" \
    -o /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm -f /tmp/go.tar.gz \
    && mkdir -p "${GOPATH}/src" "${GOPATH}/bin" \
    && go version

WORKDIR /app