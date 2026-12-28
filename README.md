# Nomad Canary Deployment & Auto-Rollback Demo

## Objective
A demo service proving that Nomad can automatically roll back a deployment if health checks fail, and providing a runbook for manual rollbacks.

## The "1-Command" Lab Setup
To spin up the local sandbox (Nomad + Consul) and run the demo:
```bash
make setup