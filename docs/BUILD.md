# Building from source

Maintained by **Daniel G. Cosenza from FNX Labs**. Back to the [README](https://github.com/dgcosenza/grafana-docker#readme).

```bash
git clone https://github.com/dgcosenza/grafana-docker.git
cd grafana-docker

docker buildx build \
  --platform linux/amd64 \
  --load \
  --build-arg IMAGE_CREATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --build-arg IMAGE_REVISION="$(git rev-parse HEAD)" \
  -t dgcosenza/grafana:local \
  .

./tests/smoke.sh dgcosenza/grafana:local
```

| Build Arg | Default | Purpose |
| --- | --- | --- |
| `GO_BASE` | `golang:1.27.5-trixie@sha256:<digest>` (pinned in `Dockerfile`) | Official Go builder base on Debian 13 (verifies Grafana archive and builds `/usr/local/bin/grafana-healthcheck`). |
| `DEBIAN_BASE` | `debian:trixie-slim@sha256:<digest>` (pinned in `Dockerfile`) | Official Debian 13 slim runtime base. |
| `GRAFANA_VERSION` | `13.4.1` | Upstream `grafana/grafana` OSS release version. |
| `GRAFANA_COMMIT` | `fe71560c5b99cec28dd57b2ebd72aae7bdd6212b` | Pinned upstream release commit SHA recorded in OCI labels. |
| `GRAFANA_SHA256_AMD64` | Pinned in `Dockerfile` | Expected SHA-256 checksum for `grafana-<version>.linux-amd64.tar.gz`. |
| `GRAFANA_SHA256_ARM64` | Pinned in `Dockerfile` | Expected SHA-256 checksum for `grafana-<version>.linux-arm64.tar.gz`. |
| `GRAFANA_SRC_SHA256` | Pinned in `Dockerfile` | Expected SHA-256 checksum for the Grafana source archive at `GRAFANA_COMMIT`. |
| `IMAGE_CREATED` | `""` | RFC 3339 UTC build timestamp. |
| `IMAGE_REVISION` | `""` | Packaging repository Git SHA. |
| `IMAGE_SOURCE` | `https://github.com/dgcosenza/grafana-docker` | Source URL for OCI labels. |

**Multi-stage build:** (1) `builder` downloads the official Grafana OSS tarball for `TARGETARCH`, strictly verifies its SHA-256 checksum, extracts `conf/`, `public/` (stripping unreferenced `*.map` browser sourcemaps), and upstream `LICENSE` + `NOTICE.md` while omitting stale pre-bundled plugin binaries; downloads the matching Grafana source archive for `GRAFANA_COMMIT`, verifies `GRAFANA_SRC_SHA256`, raises OpenTelemetry-Go modules to at least `1.48.0` / otlplog `0.24.0` with `go get` when needed, rebuilds `bin/grafana` (`CGO_ENABLED=0`, `-trimpath`), and compiles the zero-dependency static Go `/usr/local/bin/grafana-healthcheck` binary (`CGO_ENABLED=0`, `-trimpath`, `-ldflags="-s -w"`); (2) `os-base` upgrades Debian 13 (`apt-get upgrade`), installs `ca-certificates` and `tzdata`, strips apt lists and man/info pages (preserving Debian copyright notices), creates rootless user `grafana` (`10001:10001`), copies Grafana runtime files, notices, entrypoint, and healthcheck, provisions `/etc/grafana/grafana.ini` and `/etc/grafana/ldap.toml`, and verifies `grafana --version`; (3) final `FROM scratch` stage flattens the rootfs for 100% Dive efficiency (`0 B` waste) and runs as `USER 10001:10001`.
