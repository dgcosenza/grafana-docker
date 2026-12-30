# Security policy

Maintainer: Daniel G. Cosenza from FNX Labs.

## Supported versions

Only the `latest`, current `<major>`, and newest `<version>` tags are supported. The image is rebuilt daily from `debian:trixie-slim` with a full `apt-get upgrade`, the latest stable Go toolchain on Debian 13 (for the Grafana backend rebuild and the static healthcheck binary), and the latest stable release of `grafana/grafana` verified via official SHA-256 checksums. When a published Grafana archive still embeds fixable Go module CVEs, the backend is rebuilt from the matching verified upstream source with the patched module versions.

## Reporting a vulnerability

Open a private security advisory at
<https://github.com/dgcosenza/grafana-docker/security/advisories/new>. Please do not open a public issue for an undisclosed vulnerability.

## What this repository covers

This repository owns the packaging layer: the Dockerfile, entrypoint, static healthcheck binary, smoke tests, CI workflow, and published tags. Vulnerabilities in Grafana OSS itself should be reported upstream via Grafana Labs' security policy at <https://github.com/grafana/grafana/security/policy>.

## Scanning and gates

* **Trivy:** the build fails on any fixable vulnerability of **any severity** across OS packages and Go modules. Full reports are attached as 90-day artifacts and SARIF results are uploaded to GitHub code scanning.
* **Grype:** runs as a blocking gate (`--only-fixed --fail-on negligible`, all severities) against the Syft SPDX SBOM, with reports archived for 90 days.
* **SBOM & Provenance:** SPDX and CycloneDX SBOMs are generated with Syft, attested with keyless Cosign OIDC, and backed by SLSA Build Level 3 provenance.
* **Least-privilege runtime:** runs as `grafana` (`10001:10001`), verified under `--read-only`, `--cap-drop ALL`, and `--security-opt no-new-privileges:true`, with build tools and `curl` excluded from the final image.

## Hardening recommendations

* Pin CI/CD and production references by `@sha256:<digest>`.
* Run with `--read-only`, `--cap-drop ALL`, and `--security-opt no-new-privileges:true`, providing writable mounts only for `/var/lib/grafana`, `/var/log/grafana`, and `/tmp`.
* Pass sensitive settings (such as `GF_SECURITY_ADMIN_PASSWORD` or database credentials) via mounted secret files using `GF_*__FILE` environment variables.
* Place Grafana behind a TLS-terminating reverse proxy or configure native HTTPS, and disable anonymous access unless explicitly intended.
