# Third-Party Notices

This repository's packaging, build scripts, static healthcheck helper, and CI workflows are licensed under the **MIT License** by **Daniel G. Cosenza from FNX Labs** (see [`LICENSE`](LICENSE)).

The built OCI container image bundles and distributes the following open-source software under their respective licenses:

## Upstream Application

- **Grafana OSS** (`grafana/grafana`)
  - Repository: https://github.com/grafana/grafana
  - Upstream Copyright: Grafana Labs and contributors (including portions derived from Kibana, Copyright 2012-2013 Elasticsearch BV)
  - License: `AGPL-3.0` (https://github.com/grafana/grafana/blob/main/LICENSE)
  - In-image copies: `/usr/share/doc/grafana-notices/LICENSE` and `/usr/share/doc/grafana-notices/NOTICE.md`

## Base Operating System & Runtime Dependencies

- **Debian 13 (`trixie-slim`)** base packages (`ca-certificates`, `tzdata`, and core system runtime) and statically linked Go modules embedded in Grafana OSS and `/usr/local/bin/grafana-healthcheck`: Various open-source licenses (AGPL-3.0, Apache-2.0, MIT, BSD-3-Clause, ISC, GPL, LGPL). Complete package inventory and license metadata are included in the published SPDX and CycloneDX SBOMs attached to every GitHub Release and OCI registry attestation.
