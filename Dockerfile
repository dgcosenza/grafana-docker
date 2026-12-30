# syntax=docker/dockerfile:1.7

ARG GO_BASE=golang:1.27.5-trixie@sha256:9e90ede802d84ae4c908cea5ebd9751386bd5c925d94e51c45b38844341e4e50
ARG DEBIAN_BASE=debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
ARG GRAFANA_VERSION=13.4.1
ARG GRAFANA_COMMIT=fe71560c5b99cec28dd57b2ebd72aae7bdd6212b
ARG GRAFANA_SHA256_AMD64=b5b19a018c5cd20bb94b6fdbe248a1572a04a51b060e9cf4ee16275ccc8f32ba
ARG GRAFANA_SHA256_ARM64=74eeb121a4b5a69802a7d497c0e931d3ba2bc79aa01f91f57863c2d500946e16
ARG GRAFANA_SRC_SHA256=10ea6e01f3cc292e1badb0b1946634cc09460a66796004092c6d1ba22d5a618d

ARG IMAGE_CREATED=""
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/grafana-docker"

# ---- Stage 1: verify official Grafana OSS release, rebuild backend with patched OTel, build healthcheck ----
FROM ${GO_BASE} AS builder

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG GRAFANA_VERSION
ARG GRAFANA_COMMIT
ARG GRAFANA_SHA256_AMD64
ARG GRAFANA_SHA256_ARM64
ARG GRAFANA_SRC_SHA256
ARG TARGETOS=linux
ARG TARGETARCH

WORKDIR /src/healthcheck

COPY cmd/healthcheck /src/healthcheck

# Official archives still supply conf/, public/, and AGPL notices. The grafana
# backend is rebuilt from the matching upstream commit so OpenTelemetry-Go
# modules can be raised to the first fixed releases (otel 1.48.0, otlplog 0.24.0)
# when the published binary still embeds the vulnerable versions.
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) EXPECTED_SHA="${GRAFANA_SHA256_AMD64}" ;; \
        arm64) EXPECTED_SHA="${GRAFANA_SHA256_ARM64}" ;; \
        *) echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    test -n "${EXPECTED_SHA}"; \
    test -n "${GRAFANA_COMMIT}"; \
    test -n "${GRAFANA_SRC_SHA256}"; \
    TARBALL_URL="https://dl.grafana.com/oss/release/grafana-${GRAFANA_VERSION}.linux-${TARGETARCH}.tar.gz"; \
    curl --retry 4 --retry-delay 5 --retry-all-errors --connect-timeout 15 --max-time 300 \
        -fsSLo /tmp/grafana.tar.gz "${TARBALL_URL}"; \
    echo "${EXPECTED_SHA}  /tmp/grafana.tar.gz" | sha256sum -c -; \
    mkdir -p /tmp/grafana-extract /out/bin /out/notices; \
    tar -xzf /tmp/grafana.tar.gz -C /tmp/grafana-extract --strip-components=1; \
    mv /tmp/grafana-extract/conf /out/conf; \
    mv /tmp/grafana-extract/public /out/public; \
    find /out/public -type f -name '*.map' -delete; \
    install -m 0644 /tmp/grafana-extract/LICENSE /out/notices/LICENSE; \
    install -m 0644 /tmp/grafana-extract/NOTICE.md /out/notices/NOTICE.md; \
    rm -rf /tmp/grafana.tar.gz /tmp/grafana-extract; \
    SRC_URL="https://github.com/grafana/grafana/archive/${GRAFANA_COMMIT}.tar.gz"; \
    curl --retry 4 --retry-delay 5 --retry-all-errors --connect-timeout 15 --max-time 300 \
        -fsSLo /tmp/grafana-src.tar.gz "${SRC_URL}"; \
    echo "${GRAFANA_SRC_SHA256}  /tmp/grafana-src.tar.gz" | sha256sum -c -; \
    mkdir -p /src/grafana; \
    tar -xzf /tmp/grafana-src.tar.gz -C /src/grafana --strip-components=1; \
    rm -f /tmp/grafana-src.tar.gz; \
    grep -q '^module github.com/grafana/grafana$' /src/grafana/go.mod

WORKDIR /src/grafana

RUN set -eux; \
    ver_lt() { dpkg --compare-versions "${1#v}" lt "${2#v}"; }; \
    bump_mod() { \
        bump_mod_name="$1"; bump_mod_min="$2"; \
        bump_mod_cur="$(go list -m -f '{{.Version}}' "${bump_mod_name}")"; \
        if ver_lt "${bump_mod_cur}" "${bump_mod_min}"; then \
            echo "Bumping ${bump_mod_name} ${bump_mod_cur} -> ${bump_mod_min}"; \
            go get "${bump_mod_name}@${bump_mod_min}"; \
        else \
            echo "Keeping ${bump_mod_name} ${bump_mod_cur} (minimum ${bump_mod_min})"; \
        fi; \
    }; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/sdk v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/sdk/log v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/sdk/metric v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/trace v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/metric v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/log v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlptrace v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetricgrpc v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetrichttp v1.48.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploggrpc v0.24.0; \
    GOTOOLCHAIN=local bump_mod go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploghttp v0.24.0; \
    GOTOOLCHAIN=local go mod tidy; \
    GOTOOLCHAIN=local CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
        go build -buildvcs=false -trimpath \
        -ldflags="-s -w -X main.version=${GRAFANA_VERSION} -X main.commit=${GRAFANA_COMMIT} -X main.buildBranch=release-${GRAFANA_VERSION}" \
        -o /out/bin/grafana ./pkg/cmd/grafana; \
    /out/bin/grafana --version | grep -qF "${GRAFANA_VERSION}"; \
    GOTOOLCHAIN=local go version -m /out/bin/grafana | grep -F 'go.opentelemetry.io/otel/exporters/otlp/otlplog/otlploggrpc' | grep -Eq 'v0\.(2[4-9]|[3-9][0-9])\.'; \
    GOTOOLCHAIN=local go version -m /out/bin/grafana | grep -F 'go.opentelemetry.io/otel/exporters/otlp/otlpmetric/otlpmetricgrpc' | grep -Eq 'v1\.(4[8-9]|[5-9][0-9])\.'; \
    rm -rf /src/grafana /go/pkg/mod /root/.cache/go-build

WORKDIR /src/healthcheck

RUN set -eux; \
    GOTOOLCHAIN=local CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
        go build -trimpath -ldflags="-s -w" -o /out/grafana-healthcheck .

# ---- Stage 2: hardened, rootless Debian 13 runtime -------------------------
FROM ${DEBIAN_BASE} AS os-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive
ARG GRAFANA_VERSION

RUN set -eux; \
    apt-get update; \
    apt-get -y --no-install-recommends upgrade; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        tzdata; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /usr/share/man/* /usr/share/info/*; \
    groupadd --gid 10001 grafana; \
    useradd --uid 10001 --gid 10001 --home-dir /usr/share/grafana --no-create-home --shell /usr/sbin/nologin grafana; \
    install -d -m 0755 \
        /usr/share/grafana/bin \
        /usr/share/grafana/conf \
        /usr/share/grafana/public \
        /usr/share/grafana/data/plugins-bundled \
        /etc/grafana/provisioning/datasources \
        /etc/grafana/provisioning/dashboards \
        /etc/grafana/provisioning/notifiers \
        /etc/grafana/provisioning/plugins \
        /etc/grafana/provisioning/access-control \
        /etc/grafana/provisioning/alerting \
        /var/lib/grafana/plugins \
        /var/log/grafana \
        /usr/share/doc/grafana-notices

COPY --from=builder /out/bin/grafana /usr/share/grafana/bin/grafana
COPY --from=builder /out/conf/ /usr/share/grafana/conf/
COPY --from=builder /out/public/ /usr/share/grafana/public/
COPY --from=builder /out/notices/ /usr/share/doc/grafana-notices/
COPY --from=builder /out/grafana-healthcheck /usr/local/bin/grafana-healthcheck
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN set -eux; \
    install -m 0644 /usr/share/grafana/conf/sample.ini /etc/grafana/grafana.ini; \
    install -m 0644 /usr/share/grafana/conf/ldap.toml /etc/grafana/ldap.toml; \
    printf '%s\n' "${GRAFANA_VERSION}" > /.grafana-version; \
    chmod 0644 /.grafana-version; \
    chown -R 10001:10001 \
        /var/lib/grafana \
        /var/log/grafana \
        /etc/grafana/provisioning \
        /usr/share/grafana/data; \
    /usr/share/grafana/bin/grafana --version | grep -qF "${GRAFANA_VERSION}"

# ---- Stage 3: flattened runtime image (zero Dive waste) --------------------
FROM scratch

ARG GRAFANA_VERSION
ARG GRAFANA_COMMIT=""
ARG IMAGE_CREATED
ARG IMAGE_REVISION
ARG IMAGE_SOURCE

# hadolint ignore=DL3067
COPY --from=os-base / /

ENV PATH="/usr/share/grafana/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
    TZ=Etc/UTC \
    GF_PATHS_HOME=/usr/share/grafana \
    GF_PATHS_DATA=/var/lib/grafana \
    GF_PATHS_LOGS=/var/log/grafana \
    GF_PATHS_PLUGINS=/var/lib/grafana/plugins \
    GF_PATHS_PROVISIONING=/etc/grafana/provisioning \
    GF_PATHS_CONFIG=/etc/grafana/grafana.ini

WORKDIR /usr/share/grafana
VOLUME ["/var/lib/grafana"]
EXPOSE 3000/tcp

USER 10001:10001

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["/usr/local/bin/grafana-healthcheck"]

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["cfg:default.log.mode=console"]

LABEL org.opencontainers.image.title="Grafana OSS (Debian 13)" \
      org.opencontainers.image.description="Hardened, rootless multi-arch Grafana OSS observability and dashboarding platform on Debian 13 (trixie-slim), maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/grafana" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${GRAFANA_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${IMAGE_CREATED}" \
      org.opencontainers.image.licenses="AGPL-3.0" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.base.name="debian:trixie-slim" \
      io.github.dgcosenza.grafana.upstream_version="${GRAFANA_VERSION}" \
      io.github.dgcosenza.grafana.upstream_commit="${GRAFANA_COMMIT}"
