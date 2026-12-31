#!/usr/bin/env bash
# Usage: manual-revert.sh <version>   (see versions with: make status)
set -euo pipefail
source "$(dirname "$0")/env.sh"
start=$SECONDS
nomad job revert "$JOB" "${1:?usage: manual-revert.sh <version>}"
echo "Manual revert finished in $((SECONDS - start))s"
