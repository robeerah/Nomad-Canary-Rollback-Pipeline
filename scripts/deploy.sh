#!/usr/bin/env bash
# Usage: deploy.sh <image>
# Waits for the whole rollout. Exits non-zero if it failed, even when Nomad
# has already rolled back successfully.
set -euo pipefail
source "$(dirname "$0")/env.sh"
image="${1:?usage: deploy.sh <image>}"
job="$ROOT/nomad/job.nomad"

nomad job validate -var "image=$image" "$job"

# Without -detach, `nomad job run` follows the deployment to the end.
code=0
nomad job run -var "image=$image" "$job" || code=$?

# Second check: is the version we asked for really the current one?
live="$(curl -fsS "$NOMAD_ADDR/v1/job/$JOB" | jq -r '.TaskGroups[0].Tasks[0].Config.image')"
echo
echo "Requested: $image"
echo "Current:   $live"

if [ "$code" -ne 0 ] || [ "$live" != "$image" ]; then
  echo "ROLLOUT FAILED (nomad exit code $code)" >&2
  nomad job deployments "$JOB" >&2 || true
  exit 1
fi
echo "ROLLOUT OK"
