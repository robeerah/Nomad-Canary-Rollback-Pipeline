# Nomad Canary Deployment & Auto-Rollback Demo

## Objective
A demo service proving that Nomad can automatically roll back a deployment if health checks fail, and providing a runbook for manual rollbacks.

Push to `main` -> build image -> push to GHCR -> canary on Nomad -> promote if healthy, roll back if not.

## Needs
Linux or WSL2 with Docker, the **Linux** build of Nomad, `jq`, `curl` and `make`. Windows `.exe` or Chocolatey installs do not work here. Consul runs in Docker, so it needs no install.

## The "1-Command" Lab Setup
```bash
make setup
```

- Nomad: http://localhost:14646
- Consul: http://localhost:18500

These are not the default ports, so the lab does not touch any other Consul on the machine.

## Use
```bash
make demo          # deploy good, then broken; shows and times the rollback
make status        # deployments, versions, health of each copy
make revert V=0    # manual rollback to version 0, timed
make down          # stop this lab
```

Nomad runs in dev mode, so its history is lost when WSL restarts. Run `make setup` again.

## CI
The deploy job needs a self-hosted runner in WSL with the label `nomad-lab`. Keep the repo private while a runner is attached.

To show a failed pipeline, first let a good push deploy. Then set `ARG SIMULATE_FAILURE=true` in the `Dockerfile` and push to `main`. The run goes red and the old version stays live. Revert the commit afterwards.

## Docs
- [Runbook](docs/runbook.md)
- [Review checklist](docs/checklist.md)
