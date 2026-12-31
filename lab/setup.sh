#!/usr/bin/env bash
# Starts this lab's Consul and Nomad. Safe to run again.
set -euo pipefail
source "$(dirname "$0")/../scripts/env.sh"

for tool in docker nomad curl jq; do
  command -v "$tool" >/dev/null || { echo "ERROR: $tool is not installed" >&2; exit 1; }
done
case "$(command -v nomad)" in
  /mnt/*|*.exe) echo "ERROR: this is the Windows Nomad. Install the Linux one (see README)." >&2; exit 1 ;;
esac
docker info >/dev/null 2>&1 || { echo "ERROR: Docker is not running, or you are not in the docker group" >&2; exit 1; }

mkdir -p "$STATE"
docker compose -f "$ROOT/lab/compose.yaml" up -d
wait_for Consul "$CONSUL_HTTP_ADDR/v1/status/leader"

if curl -fsS -m 2 "$NOMAD_ADDR/v1/status/leader" >/dev/null 2>&1; then
  echo "  Nomad already running"
else
  if pgrep -x nomad >/dev/null; then
    echo "ERROR: another Nomad agent is running. Two agents on one Docker can remove each" >&2
    echo "other's containers. Stop the other one first (see: pgrep -a nomad)." >&2
    exit 1
  fi
  echo "Starting Nomad (needs sudo)..."
  sudo -v
  # shellcheck disable=SC2024
  sudo sh -c 'setsid nomad agent -dev -config="$1" >"$2/nomad.log" 2>&1 </dev/null & echo $! >"$2/nomad.pid"' \
    sh "$ROOT/lab/nomad.hcl" "$STATE"
  wait_for Nomad "$NOMAD_ADDR/v1/status/leader" || { tail -20 "$STATE/nomad.log"; exit 1; }
fi

echo
echo "Nomad    $NOMAD_ADDR"
echo "Consul   $CONSUL_HTTP_ADDR"
