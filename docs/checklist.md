# Nomad Job Review Checklist

Before approving any PR that modifies a `.nomad` file, check the following:

- [ ] **Auto-Revert:** Is `auto_revert = true` set in the `update` block? The default is false. (If not, is there a documented reason why?)
- [ ] **Every group:** Does the `update` block apply to every service group? A group-level block overrides the job-level one.
- [ ] **Canary:** Is `canary` set to at least `1`?
- [ ] **Promotion:** Is `auto_promote = true`, or is a named person promoting? Otherwise the rollout waits.
- [ ] **Health Checks:** Is there a Consul `check` block defined, and does it fail when the service can't do its job? (Do not rely solely on the process running).
- [ ] **Min Healthy Time:** Is `min_healthy_time` set appropriately to prevent flapping?
- [ ] **Healthy Deadline:** Is `healthy_deadline` long enough for the app to actually start up, including the image pull?
- [ ] **Progress Deadline:** Is `progress_deadline` a deliberate choice? `0` fails on the first unhealthy copy. Otherwise a bad deploy can take this long (default 10m) to roll back.
- [ ] **Image Tag:** Is it a commit SHA? With `:latest`, a rollback can bring back the same bad image.
- [ ] **Stable Version:** Does `nomad job history` show a version with `Stable = true`? A first deploy has nothing to roll back to.
- [ ] **Capacity and Ports:** Is there room for the canary, and no static port that stops it running beside the old copy?
- [ ] **Compatibility:** Can old and new versions run together, and is rolling back safe after any migration?
- [ ] **CI Wait:** Does the GitHub Actions workflow actually wait for the deployment to finish, rather than just submitting the job?
