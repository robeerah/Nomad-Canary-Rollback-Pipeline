#!/usr/bin/env bash
# Deploys a good version, then one with a broken /health, and times the rollback.
set -euo pipefail
source "$(dirname "$0")/env.sh"
stamp="$(date +%Y%m%d%H%M%S)"
good="demo-food-truck:good-$stamp"
bad="demo-food-truck:bad-$stamp"

echo "== 1. Deploy a good version"
docker build -q -t "$good" "$ROOT"
"$ROOT/scripts/deploy.sh" "$good"

echo
echo "== 2. Deploy a broken version. Do not touch anything."
docker build -q --build-arg SIMULATE_FAILURE=true -t "$bad" "$ROOT"
start=$SECONDS
if "$ROOT/scripts/deploy.sh" "$bad"; then
  echo "UNEXPECTED: the broken version was accepted" >&2
  exit 1
fi

live=""
for _ in $(seq 1 15); do
  live="$(curl -fsS "$NOMAD_ADDR/v1/job/$JOB" | jq -r '.TaskGroups[0].Tasks[0].Config.image')"
  [ "$live" = "$good" ] && break
  sleep 1
done
echo
if [ "$live" = "$good" ]; then
  echo "PASS: rolled back to $good by itself in $((SECONDS - start))s"
else
  echo "FAIL: current version is $live, expected $good" >&2
  exit 1
fi
