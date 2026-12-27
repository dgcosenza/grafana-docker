#!/usr/bin/env bash
# Smoke test for dgcosenza/grafana.
# Verifies rootless + read-only + cap_drop ALL execution (uid/gid 10001):
#   1. Non-root UID/GID 10001, WORKDIR /usr/share/grafana, grafana --version
#      matching EXPECTED_VERSION, static healthcheck binary present, and bundled
#      AGPL-3.0 license and NOTICE.md under /usr/share/doc/grafana-notices/.
#   2. Full grafana server startup under --read-only --cap-drop ALL
#      --security-opt no-new-privileges:true with writable tmpfs mounts for
#      /var/lib/grafana, /var/log/grafana, and /tmp.
#   3. Live HTTP verification of GET /api/health (database == "ok" and version
#      matching EXPECTED_VERSION) and GET /login returning HTTP 200.
#   4. Built-in Docker HEALTHCHECK transitioning to healthy under hardened flags.
set -euo pipefail

IMAGE="${1:-${IMAGE:-dgcosenza/grafana:latest}}"
EXPECTED_VERSION="${EXPECTED_VERSION:-}"
NAME="${NAME:-grafana-smoke}"

cleanup() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

dump_diagnostics() {
  echo "=== Container health ===" >&2
  docker inspect -f '{{json .State.Health}}' "$NAME" >&2 || true
  echo "=== Container logs ===" >&2
  docker logs "$NAME" 2>&1 | tail -n 80 >&2 || true
}

echo "== 1. Verify rootless UID/GID 10001, WORKDIR, grafana --version, and bundled notices"
docker run --rm \
  --network none \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  -e EXPECTED_VERSION="$EXPECTED_VERSION" \
  --entrypoint bash \
  "$IMAGE" -euxc '
    test "$(id -u)" = "10001"
    test "$(id -g)" = "10001"
    test "$(pwd)" = "/usr/share/grafana"
    test -x /usr/local/bin/grafana-healthcheck
    test -x /usr/local/bin/docker-entrypoint.sh

    GF_VER="$(grafana --version)"
    echo "$GF_VER"
    if [ -n "${EXPECTED_VERSION}" ]; then
      printf "%s\n" "$GF_VER" | grep -qF "${EXPECTED_VERSION#v}"
    else
      printf "%s\n" "$GF_VER" | grep -qE "[0-9]+\.[0-9]+\.[0-9]+"
    fi

    test -r /usr/share/doc/grafana-notices/LICENSE
    grep -qF "GNU AFFERO GENERAL PUBLIC LICENSE" /usr/share/doc/grafana-notices/LICENSE
    test -r /usr/share/doc/grafana-notices/NOTICE.md
    grep -qF "Grafana Labs" /usr/share/doc/grafana-notices/NOTICE.md
  '

echo "== 2. Verify image HEALTHCHECK metadata"
HC_TEST="$(docker image inspect --format='{{json .Config.Healthcheck.Test}}' "$IMAGE")"
echo "Configured HEALTHCHECK: ${HC_TEST}"
grep -qF '"/usr/local/bin/grafana-healthcheck"' <<< "$HC_TEST"

echo "== 3. Start grafana server under --read-only --cap-drop ALL --security-opt no-new-privileges:true"
docker run -d --name "$NAME" \
  --read-only \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --tmpfs /var/lib/grafana:rw,nosuid,uid=10001,gid=10001,size=256m \
  --tmpfs /var/log/grafana:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  --tmpfs /tmp:rw,noexec,nosuid,uid=10001,gid=10001,size=64m \
  -e GF_ANALYTICS_REPORTING_ENABLED=false \
  -e GF_ANALYTICS_CHECK_FOR_UPDATES=false \
  -e GF_ANALYTICS_CHECK_FOR_PLUGIN_UPDATES=false \
  -p 127.0.0.1:0:3000 \
  --health-interval=2s \
  --health-start-period=5s \
  --health-timeout=5s \
  --health-retries=15 \
  "$IMAGE" >/dev/null

PORT_MAP="$(docker port "$NAME" 3000/tcp | head -n 1)"
HOST_PORT="${PORT_MAP##*:}"
test -n "$HOST_PORT"
echo "Grafana bound to 127.0.0.1:${HOST_PORT}"

echo "== 4. Wait for GET /api/health returning database=ok and expected version"
HEALTH_JSON=""
for _ in $(seq 1 45); do
  if [ "$(docker inspect -f '{{.State.Running}}' "$NAME")" != "true" ]; then
    echo "ERROR: Container exited prematurely." >&2
    dump_diagnostics
    exit 1
  fi
  if HEALTH_JSON="$(curl -fsS --max-time 3 "http://127.0.0.1:${HOST_PORT}/api/health" 2>/dev/null)"; then
    if printf '%s' "$HEALTH_JSON" | jq -e '.database == "ok"' >/dev/null 2>&1; then
      break
    fi
  fi
  sleep 2
done

echo "Health response: ${HEALTH_JSON}"
if ! printf '%s' "$HEALTH_JSON" | jq -e '.database == "ok"' >/dev/null 2>&1; then
  echo "ERROR: /api/health did not report database=ok." >&2
  dump_diagnostics
  exit 1
fi

REPORTED_VER="$(printf '%s' "$HEALTH_JSON" | jq -r '.version // empty')"
if [ -n "$EXPECTED_VERSION" ]; then
  if [ "$REPORTED_VER" != "${EXPECTED_VERSION#v}" ]; then
    echo "ERROR: Expected version ${EXPECTED_VERSION#v}, got ${REPORTED_VER}." >&2
    dump_diagnostics
    exit 1
  fi
else
  test -n "$REPORTED_VER"
fi

echo "== 5. Verify GET /login returns HTTP 200 and serves Grafana UI"
LOGIN_STATUS="$(curl -sS --max-time 5 -o /tmp/grafana-login.html -w '%{http_code}' "http://127.0.0.1:${HOST_PORT}/login")"
echo "GET /login HTTP status: ${LOGIN_STATUS}"
if [ "$LOGIN_STATUS" != "200" ]; then
  echo "ERROR: Expected HTTP 200 from /login, got ${LOGIN_STATUS}." >&2
  dump_diagnostics
  exit 1
fi
grep -qi "grafana" /tmp/grafana-login.html
rm -f /tmp/grafana-login.html

echo "== 6. Wait for Docker HEALTHCHECK to report healthy"
for _ in $(seq 1 30); do
  status="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$NAME")"
  [ "$status" = "healthy" ] && break
  [ "$status" = "unhealthy" ] && { dump_diagnostics; exit 1; }
  sleep 2
done
if [ "$(docker inspect -f '{{.State.Health.Status}}' "$NAME")" != "healthy" ]; then
  echo "ERROR: Container did not become healthy in time." >&2
  dump_diagnostics
  exit 1
fi

test "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "true"
test "$(docker exec "$NAME" id -u)" = "10001"
test "$(docker exec "$NAME" id -g)" = "10001"
echo "Smoke test passed."
