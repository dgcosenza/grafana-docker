#!/usr/bin/env bash
# Hardened rootless entrypoint for dgcosenza/grafana.
# Maintained by Daniel G. Cosenza from FNX Labs.
set -euo pipefail

: "${GF_PATHS_HOME:=/usr/share/grafana}"
: "${GF_PATHS_CONFIG:=/etc/grafana/grafana.ini}"
: "${GF_PATHS_DATA:=/var/lib/grafana}"
: "${GF_PATHS_LOGS:=/var/log/grafana}"
: "${GF_PATHS_PLUGINS:=/var/lib/grafana/plugins}"
: "${GF_PATHS_PROVISIONING:=/etc/grafana/provisioning}"

if [ -w "${GF_PATHS_DATA}" ] && [ ! -d "${GF_PATHS_PLUGINS}" ]; then
  mkdir -p "${GF_PATHS_PLUGINS}"
fi

# Expand GF_*__FILE environment variables into GF_* values for mounted secrets.
while IFS='=' read -r var_name _; do
  case "${var_name}" in
    GF_*__FILE)
      base_name="${var_name%__FILE}"
      file_path="${!var_name}"
      if [ -n "${!base_name:-}" ]; then
        echo "ERROR: Both ${base_name} and ${var_name} are set (mutually exclusive)." >&2
        exit 1
      fi
      if [ ! -r "${file_path}" ]; then
        echo "ERROR: Secret file '${file_path}' for ${var_name} is not readable." >&2
        exit 1
      fi
      secret_val="$(<"${file_path}")"
      export "${base_name}=${secret_val}"
      unset "${var_name}"
      ;;
  esac
done < <(env)

export HOME="${GF_PATHS_HOME}"

if [ "${1:-}" = "grafana" ]; then
  exec "$@"
fi

if [ "${1:-}" = "cli" ]; then
  exec /usr/share/grafana/bin/grafana "$@"
fi

exec /usr/share/grafana/bin/grafana server \
  --homepath="${GF_PATHS_HOME}" \
  --config="${GF_PATHS_CONFIG}" \
  --packaging=docker \
  "$@"
