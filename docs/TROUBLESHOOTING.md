# Troubleshooting

Maintained by **Daniel G. Cosenza from FNX Labs**. Back to the [README](https://github.com/dgcosenza/grafana-docker#readme).

- **Permission denied on `/var/lib/grafana`:** The container runs strictly as UID/GID `10001:10001` (`grafana`). Ensure any host bind mount or persistent volume mounted at `/var/lib/grafana` is owned by `10001:10001` (`chown -R 10001:10001 <data-dir>`).
- **Read-only filesystem startup errors:** When running with `--read-only`, provide writable mounts (volume or `tmpfs` owned by `10001:10001`) for `/var/lib/grafana`, `/var/log/grafana`, and `/tmp`.
- **Installing datasource or panel plugins:** This image uses Grafana's slim layout (empty `/usr/share/grafana/data/plugins-bundled`) to eliminate stale bundled plugin CVEs and reduce image footprint. Install plugins declaratively via `GF_PLUGINS_PREINSTALL` or interactively via `grafana cli --pluginsDir /var/lib/grafana/plugins plugins install <plugin-id>`.
- **Using Docker or Kubernetes secrets:** Append `__FILE` to any `GF_*` setting (for example `GF_SECURITY_ADMIN_PASSWORD__FILE=/run/secrets/grafana_admin_password`) and ensure the secret file is readable by UID `10001`.
- **Custom HTTP port or subpath healthcheck:** `/usr/local/bin/grafana-healthcheck` automatically honors `GF_SERVER_HTTP_PORT`, `GF_SERVER_PROTOCOL`, and `GF_SERVER_SERVE_FROM_SUB_PATH` + `GF_SERVER_ROOT_URL`. If Grafana takes longer to migrate a large database on first boot, increase `--health-start-period`.
