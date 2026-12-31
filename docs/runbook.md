# Runbook: a deploy went bad, what do I do?

Set `NOMAD_ADDR` for your cluster first. Replace `<job>` with the job name.

## 1. Look (1 minute)

    nomad job deployments <job>
    nomad job status <job>

| Latest deployment | Meaning | Do this |
|---|---|---|
| `failed`, description says "rolling back" | Nomad is reverting by itself | Go to step 3 |
| `failed`, no rollback mentioned | `auto_revert` is off, or no earlier stable version exists | Step 2 |
| `running` | Rollout still going | Wait, or stop it: `nomad deployment fail <id>` |
| `successful`, but users see errors | The health check missed the fault | Step 2 |

## 2. Roll back by hand

    nomad job history <job>            # pick the newest good version with Stable = true
    nomad job revert <job> <version>

A revert restores the job spec, not databases or other data. If the bad release
ran a migration, get the service owner before you revert.

## 3. Confirm

    nomad job deployments <job>        # newest deployment is successful
    nomad job status <job>             # expected number of copies running

Check that the service's `/health` answers 200 and that errors have stopped.

## 4. Find the cause

    nomad deployment status <id>
    nomad alloc status <alloc-id>
    nomad alloc logs -stderr <alloc-id>

## 5. Before the next deploy

Revert or fix the bad commit in git. Otherwise the next push deploys it again.

## Timings from the lab

| Rollback | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Automatic (`make demo`) | 61s | 60s | 59s |
| Manual (`make revert V=n`) | 40s | 39s | 32s |

Automatic includes the 45s Nomad waits for the broken version to become healthy.
Manual starts when the command is run, so it leaves out the time taken to notice the problem.
