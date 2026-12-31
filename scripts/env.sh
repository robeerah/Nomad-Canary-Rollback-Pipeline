# Sourced by every script: always talk to THIS lab, never another one.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export NOMAD_ADDR="http://127.0.0.1:14646"
export CONSUL_HTTP_ADDR="http://127.0.0.1:18500"
export JOB="demo-food-truck"
unset NOMAD_TOKEN NOMAD_NAMESPACE NOMAD_REGION CONSUL_HTTP_TOKEN
STATE="$ROOT/.lab"

wait_for() { # name url
  for _ in $(seq 1 60); do
    curl -fsS -m 2 "$2" 2>/dev/null | grep -q '[0-9]' && { echo "  $1 is up"; return 0; }
    sleep 1
  done
  echo "ERROR: $1 did not start ($2)" >&2
  return 1
}
