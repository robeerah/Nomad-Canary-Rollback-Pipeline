#!/usr/bin/env bash
# Shows versions, deployments, and what each running copy answers.
set -euo pipefail
source "$(dirname "$0")/env.sh"
nomad job deployments "$JOB"
echo
nomad job history "$JOB" | grep -E '^(Version|Stable)' || true
echo
curl -fsS "$CONSUL_HTTP_ADDR/v1/health/service/$JOB" |
  jq -r '.[] | "\(.Service.Address):\(.Service.Port)"' |
  while read -r addr; do
    printf '%s  ' "$addr"
    curl -sS -m 2 -w '  HTTP %{http_code}\n' "http://$addr/health" | tr -d '\n' || true
    echo
  done
