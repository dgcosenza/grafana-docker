# Grafana OSS for Debian 13 (trixie-slim)

[![Daily CI](https://github.com/dgcosenza/grafana-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/grafana-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/grafana-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/grafana-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/grafana-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/grafana-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/grafana-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/grafana-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/grafana-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/grafana-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/grafana-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/grafana-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/18825/badge)](https://www.bestpractices.dev/projects/18825)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fgrafana%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/grafana-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fgrafana%2Fsupply-chain.json)](https://github.com/dgcosenza/grafana-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fgrafana%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/grafana-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/grafana-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/grafana-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/grafana-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/grafana-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/grafana-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/grafana-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/grafana-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/grafana-docker?label=version&logo=github)](https://github.com/dgcosenza/grafana-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/grafana-docker?label=released&logo=github)](https://github.com/dgcosenza/grafana-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/grafana-docker?logo=github)](https://github.com/dgcosenza/grafana-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/grafana?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/grafana)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/grafana/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/grafana)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/grafana-docker/pkgs/container/grafana)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/grafana-docker/blob/main/LICENSE)
[![Upstream License: AGPL-3.0](https://img.shields.io/badge/upstream-AGPL--3.0-green?logo=opensourceinitiative&logoColor=white)](https://github.com/grafana/grafana/blob/main/LICENSE)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/grafana-docker?logo=github)](https://github.com/dgcosenza/grafana-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Observability & Alerts):** Open-source observability and visualization platform for building live dashboards, alerts, and queries across Prometheus, Loki, SQL databases, and cloud metrics.

A hardened, multi-arch, rootless **Debian 13 (`trixie-slim`)** container image of [Grafana OSS](https://github.com/grafana/grafana), the open-source observability, metrics visualization, alerting, and dashboarding platform. Built from SHA-256-verified official Grafana OSS release archives for runtime assets, with the backend rebuilt from the matching verified upstream source so Go module CVEs can be patched before the next upstream archive ships, paired with a zero-dependency static Go healthcheck binary, and flattened into a minimal single-layer runtime stage. Maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/grafana`](https://hub.docker.com/r/dgcosenza/grafana)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/grafana`](https://github.com/dgcosenza/grafana-docker/pkgs/container/grafana) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/grafana`](https://gitlab.com/dgcosenza/containers/container_registry) (identical signed digest)
- **Packaging Repository:** [`dgcosenza/grafana-docker`](https://github.com/dgcosenza/grafana-docker)
- **Upstream Application:** [`grafana/grafana`](https://github.com/grafana/grafana) (`AGPL-3.0`)

---

## Overview

`dgcosenza/grafana` packages verified Grafana OSS releases for `linux/amd64` and `linux/arm64` with strict runtime and supply-chain hardening:

- **Verified upstream binaries:** Downloads official Grafana OSS release archives and verifies per-architecture SHA-256 checksums before extraction. Rebuilds the `grafana` backend from the matching SHA-256-verified upstream source commit, raising OpenTelemetry-Go modules to the first fixed releases (`go.opentelemetry.io/otel*` `1.48.0`, `otlplog` `0.24.0`) when the published archive still embeds the vulnerable versions.
- **Slim, zero-CVE layout:** Follows Grafana's slim runtime layout (omitting stale pre-bundled plugin binaries and unreferenced `*.map` browser sourcemaps) so Trivy and Grype pass with **0 fixable CVEs** across all severities. Install only the external plugins you need via `GF_PLUGINS_PREINSTALL` or `grafana cli plugins install` into `/var/lib/grafana/plugins`.
- **Rootless & read-only rootfs ready:** Runs strictly as `USER 10001:10001` (`grafana`) with `WORKDIR /usr/share/grafana`, verified under `--read-only --cap-drop ALL --security-opt no-new-privileges:true` with writable `/var/lib/grafana`, `/var/log/grafana`, and `/tmp`.
- **Minimal runtime surface:** Excludes `curl`, package caches, and build tools from the final image; ships only updated Debian 13 `ca-certificates`, `tzdata`, upstream AGPL-3.0 notices, a hardened entrypoint supporting `GF_*__FILE` secret expansion, and a tiny static Go healthcheck binary (`/usr/local/bin/grafana-healthcheck`) with `100%` Dive efficiency.
- **Hardened supply chain:** Zero fixable CVEs (Trivy + Grype on SPDX SBOM), Dive `>= 95%`, Cosign OIDC signatures, SPDX + CycloneDX SBOMs, and SLSA Build L3 provenance.

---

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| Grafana OSS | `13.4.1` |
| Grafana Commit | `fe71560c5b99` |
| Go | `1.27.5` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Compressed size (per arch) | `amd64: 188.0 MB, arm64: 177.8 MB` |
| Last verified build (UTC) | `2027-01-02` |
| Published multi-arch digest | `dgcosenza/grafana@sha256:0b0574bf6da90d4e21453b5fb19d35a98d5aa097eb312a5eea81d86a550de6fd` |
| GHCR mirror | `ghcr.io/dgcosenza/grafana@sha256:0b0574bf6da90d4e21453b5fb19d35a98d5aa097eb312a5eea81d86a550de6fd` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/grafana@sha256:0b0574bf6da90d4e21453b5fb19d35a98d5aa097eb312a5eea81d86a550de6fd` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (17 upstream-unfixed) |

Currently tracked upstream-unfixed findings (no fix released): `CVE-2025-69720`, `CVE-2026-119373`, `CVE-2026-119374`, `CVE-2026-119379`, `CVE-2026-119586`, `CVE-2026-146838`, `CVE-2026-154739`, `CVE-2026-154740`, `CVE-2026-159452`, `CVE-2026-16742` (+7 more in CI artifacts).
<!-- versions:end -->

---

## Supported Tags & Tag Policy

Identical OCI digests are published to **Docker Hub** (`dgcosenza/grafana`), **GHCR** (`ghcr.io/dgcosenza/grafana`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/grafana`), accompanied by an automated signed [GitHub Release](https://github.com/dgcosenza/grafana-docker/releases):

| Tag | Policy | Description |
| --- | --- | --- |
| `<version>-<YYYYMMDD>` (e.g. `13.4.1-20261227`) | **Immutable** | Date-stamped daily rebuild. |
| `sha-<short>` | **Immutable** | Packaging Git commit tag. |
| `<version>` (e.g. `13.4.1`) | Moving | Latest Debian 13 rebuild of that Grafana OSS release. |
| `<major>` (e.g. `13`) | Moving | Latest verified release in the major track. |
| `latest` | Moving | Latest verified Grafana OSS build. |

**Retention policy:** Floating tags (`latest`, `<major>`) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays. See [`RETENTION.md`](https://github.com/dgcosenza/grafana-docker/blob/main/RETENTION.md) and the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).

**Production pinning:** Pin by immutable digest:

```yaml
image: dgcosenza/grafana:13.4.1@sha256:<digest>
# or via GitHub Container Registry (identical digest):
image: ghcr.io/dgcosenza/grafana:13.4.1@sha256:<digest>
# or via GitLab Container Registry (identical digest):
image: registry.gitlab.com/dgcosenza/containers/grafana:13.4.1@sha256:<digest>
```

---

## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Smoke-tested (UID/GID `10001`, `grafana --version`, live `grafana server` under `--read-only --cap-drop ALL --security-opt no-new-privileges:true`, `/api/health` returning `database=ok` and exact version, `/login` HTTP 200, AGPL-3.0 notices, and `HEALTHCHECK` healthy), Dive-gated, and scanned on x86_64 runners. |
| `linux/arm64` | **Published & natively tested** | Smoke-tested (UID/GID `10001`, `grafana --version`, live `grafana server` under `--read-only --cap-drop ALL --security-opt no-new-privileges:true`, `/api/health` returning `database=ok` and exact version, `/login` HTTP 200, AGPL-3.0 notices, and `HEALTHCHECK` healthy), Dive-gated, and scanned on ARM64 runners. |

---

## Quick Start

### Hardened Standalone Run

```bash
docker run -d \
  --name grafana \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /tmp:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  --tmpfs /var/log/grafana:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  -v grafana-data:/var/lib/grafana \
  -p 127.0.0.1:3000:3000 \
  dgcosenza/grafana:latest
```

### Installing Plugins on Startup

Use `GF_PLUGINS_PREINSTALL` to install additional plugins (such as Prometheus, Loki, Tempo, PostgreSQL, or community plugins) into the persistent `/var/lib/grafana/plugins` volume:

```bash
docker run -d \
  --name grafana \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /tmp:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  --tmpfs /var/log/grafana:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  -v grafana-data:/var/lib/grafana \
  -e GF_PLUGINS_PREINSTALL="grafana-clock-panel,grafana-piechart-panel" \
  -p 127.0.0.1:3000:3000 \
  dgcosenza/grafana:latest
```

### Hardened Docker Compose

See [`docker-compose.yml`](https://github.com/dgcosenza/grafana-docker/blob/main/docker-compose.yml) for a read-only, rootless Docker Compose service:

```bash
docker compose up -d
```

---

## Configuration

### Paths, Ports & Environment

| Resource | Default | Purpose |
| --- | --- | --- |
| `GF_PATHS_HOME` | `/usr/share/grafana` | Grafana installation root (`WORKDIR`) |
| `GF_PATHS_DATA` | `/var/lib/grafana` | Persistent data volume (`VOLUME ["/var/lib/grafana"]`, owner `10001:10001`) |
| `GF_PATHS_LOGS` | `/var/log/grafana` | Log directory (owner `10001:10001`) |
| `GF_PATHS_PLUGINS` | `/var/lib/grafana/plugins` | Installed runtime plugins directory |
| `GF_PATHS_PROVISIONING` | `/etc/grafana/provisioning` | Datasource, dashboard, alerting, and plugin provisioning configs |
| `GF_PATHS_CONFIG` | `/etc/grafana/grafana.ini` | Main Grafana INI configuration file |
| `3000/tcp` | Exposed HTTP port | Grafana Web UI and HTTP API listener |
| `GF_*__FILE` | Optional | File-based secret expansion (e.g. `GF_SECURITY_ADMIN_PASSWORD__FILE=/run/secrets/admin_pass`) |
| `TZ` | `Etc/UTC` | Container timezone |

---

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD ["/usr/local/bin/grafana-healthcheck"]
```

`/usr/local/bin/grafana-healthcheck` is a minimal static Go binary compiled with zero third-party dependencies. It probes `http://127.0.0.1:${GF_SERVER_HTTP_PORT:-3000}/api/health` (honoring `GF_SERVER_PROTOCOL` and `GF_SERVER_SERVE_FROM_SUB_PATH` / `GF_SERVER_ROOT_URL`) and verifies both HTTP `200` and `"database": "ok"`.

---

## Supply-Chain Verification

Every published digest across Docker Hub, GHCR, and GitLab Container Registry is keyless-signed with **Sigstore Cosign** (GitHub OIDC), attested with **SPDX** and **CycloneDX** SBOMs, and backed by **SLSA Build L3** provenance (`actions/attest-build-provenance`).

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/grafana-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/grafana:latest

gh attestation verify oci://ghcr.io/dgcosenza/grafana:latest --owner dgcosenza
```

---

## Security

- **Preflight gates:** Every push and PR runs **Hadolint** (warning+), **ShellCheck**, **Zizmor**, **Gitleaks**, and **public-content/attribution/license** checks.
- **Zero fixable CVEs:** Every architecture must pass **Trivy** (`--ignore-unfixed`, all severities) and **Grype** on the Syft SPDX SBOM (`--only-fixed --fail-on negligible`) with **0 fixable findings**, plus a strict **Dive** efficiency gate (`>= 95%`, `<= 5%` wasted).
- **Cryptographic parity:** Pushed GHCR manifest `rootfs.diff_ids` are verified against the exact locally scanned image before signing and tag promotion.
- See [`SECURITY.md`](https://github.com/dgcosenza/grafana-docker/blob/main/SECURITY.md) for vulnerability reporting and [`docs/TROUBLESHOOTING.md`](https://github.com/dgcosenza/grafana-docker/blob/main/docs/TROUBLESHOOTING.md) for operational guidance.

---

## Build Locally

See [`docs/BUILD.md`](https://github.com/dgcosenza/grafana-docker/blob/main/docs/BUILD.md) for all build arguments and multi-stage details:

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

---

## Support

See [`SUPPORT.md`](https://github.com/dgcosenza/grafana-docker/blob/main/SUPPORT.md) for community support channels and voluntary maintenance donations.

---

## License

- **Packaging, Dockerfile, scripts, healthcheck, and CI workflows:** [MIT License](https://github.com/dgcosenza/grafana-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream application:** Grafana OSS (`AGPL-3.0`) - see [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/grafana-docker/blob/main/THIRD-PARTY-NOTICES.md) and [Grafana upstream license](https://github.com/grafana/grafana/blob/main/LICENSE).
