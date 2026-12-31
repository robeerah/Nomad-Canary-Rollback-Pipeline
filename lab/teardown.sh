#!/usr/bin/env bash
# Stops this lab only.
set -euo pipefail
source "$(dirname "$0")/../scripts/env.sh"
nomad job stop -purge "$JOB" >/dev/null 2>&1 || true
if [ -f "$STATE/nomad.pid" ]; then
  pid="$(cat "$STATE/nomad.pid")"
  # Check it is still our agent before killing it: PIDs get reused.
  if ps -o args= -p "$pid" 2>/dev/null | grep -qF "$ROOT/lab/nomad.hcl"; then
    sudo kill -INT "$pid"
  fi
  sudo rm -f "$STATE/nomad.pid"
fi
docker compose -f "$ROOT/lab/compose.yaml" down
echo "Lab stopped."
