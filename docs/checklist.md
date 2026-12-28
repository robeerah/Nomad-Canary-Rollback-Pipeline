# Nomad Job Review Checklist

Before approving any PR that modifies a `.nomad` file, check the following:

- [ ] **Auto-Revert:** Is `auto_revert = true` set in the `update` block? (If not, is there a documented reason why?)
- [ ] **Canary:** Is `canary` set to at least `1`?
- [ ] **Health Checks:** Is there a Consul `check` block defined? (Do not rely solely on the process running).
- [ ] **Min Healthy Time:** Is `min_healthy_time` set appropriately to prevent flapping?
- [ ] **Healthy Deadline:** Is `healthy_deadline` long enough for the app to actually start up?
- [ ] **CI Wait:** Does the GitHub Actions workflow actually wait for the deployment to finish, rather than just submitting the job?