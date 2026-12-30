# Repository Guidelines

Maintained by **Daniel G. Cosenza from FNX Labs**.

## Scope & Architecture
- Hardened OCI container image (`dgcosenza/grafana`) published with identical signed digests (`linux/amd64`, `linux/arm64`) to Docker Hub, GHCR, and GitLab Container Registry.
- Built from SHA-256-verified official Grafana OSS release archives (`grafana/grafana`, `AGPL-3.0`) for runtime assets, with the `grafana` backend rebuilt from the matching SHA-256-verified upstream source commit after raising OpenTelemetry-Go modules to the first fixed releases when needed, in a slim runtime layout (omitting stale bundled plugin binaries and unreferenced `*.map` browser sourcemaps), paired with a zero-dependency static Go healthcheck binary (`/usr/local/bin/grafana-healthcheck`) and copied into a minimal flattened Debian 13 (`trixie-slim`) runtime running strictly rootless (`grafana`, UID/GID `10001`) with `WORKDIR /usr/share/grafana`, `VOLUME ["/var/lib/grafana"]`, `EXPOSE 3000/tcp`, bundled AGPL-3.0 notices, and CI-verified live smoke tests and healthcheck.

## Non-Negotiable Security & Supply-Chain Rules
- **Zero fixable CVEs:** Both Trivy and Grype (on SPDX SBOM) must report `0` fixable findings of any severity before release. Never weaken or bypass security gates.
- **Image efficiency:** Dive efficiency must remain `>= 95%` (keep rootfs layers lean and waste-free via the flattened `FROM scratch` copy pattern).
- **Cryptographic provenance:** Verify pushed GHCR rootfs layers match the scanned local image; stage by commit tag, Cosign OIDC sign, attach SPDX/CycloneDX SBOMs + SLSA Build L3 provenance, and run `cosign verify` before promoting `:latest` or version tags.
- **Pinned tooling:** Pin all GitHub Actions to full 40-char commit SHAs and verify downloaded release binaries/archives with SHA-256 checksums.
- **Least privilege:** Never weaken container hardening defaults (`USER 10001:10001`, `--read-only`, `--cap-drop ALL`, `no-new-privileges`).

## Local Validation
Run before opening a PR or pushing changes:
```bash
.github/scripts/public-check.sh
hadolint --config .hadolint.yaml Dockerfile
shellcheck -S warning $(git ls-files '*.sh')
zizmor --offline .github/workflows
```

## Public Content & Attribution
- Preserve maintainer attribution (`Daniel G. Cosenza from FNX Labs`), dual MIT packaging / upstream AGPL-3.0 license badges, and the `<!-- versions:start -->` / `<!-- versions:end -->` README markers.
- Never commit secrets, personal emails, private hostnames, or deployment-specific details; `.github/scripts/public-check.sh` is mandatory and blocking.
