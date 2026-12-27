# Changelog

All notable changes to `dgcosenza/grafana` are documented in this file.

Maintained by **Daniel G. Cosenza from FNX Labs**.

## [13.4.1] - 2026-12-27

### Initial Hardened Multi-Arch Release
- Added hardened, rootless multi-arch (`linux/amd64`, `linux/arm64`) Grafana OSS (`13.4.1`) image on Debian 13 (`trixie-slim`).
- Packaged SHA-256-verified official Grafana OSS release archives in a slim runtime layout (stripping unreferenced `*.map` browser sourcemaps and excluding stale bundled plugin binaries), paired with a zero-dependency static Go `/usr/local/bin/grafana-healthcheck` binary, hardened entrypoint with `GF_*__FILE` secret expansion, minimal Debian 13 runtime packages (`ca-certificates`, `tzdata`), native `USER 10001:10001` (`grafana`), `WORKDIR /usr/share/grafana`, `VOLUME ["/var/lib/grafana"]`, `EXPOSE 3000/tcp`, and flattened `FROM scratch` final stage for 100% Dive efficiency.
- Enabled daily automated builds with Trivy + Grype 0-CVE hard gates, Dive efficiency gate (`>= 95%`), Cosign OIDC signatures, SPDX + CycloneDX SBOM attestations, SLSA Build L3 provenance, and 3-registry parity (Docker Hub, GHCR, GitLab).
