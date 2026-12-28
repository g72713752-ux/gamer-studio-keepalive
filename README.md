# gamer-24-7 — Free Lightning AI Studio Hourly Auto-Restart

GitHub Actions workflow that restarts a Lightning AI CPU Studio every hour so it always stays inside the Lightning Free 4-hour Studio session limit.

## Working configuration

- **Lightning account:** `rolex7642938`
- **Organization:** `rolex7642938-org`
- **Teamspace:** `default-project`
- **Studio:** `gamer-24-7`
- **Machine:** `CPU`
- **Workflow schedule:** `15 * * * *` (every hour at `:15` UTC)
- **Workflow:** `.github/workflows/restart-gamer.yml`
- **Repo:** https://github.com/g72713752-ux/gamer-studio-keepalive

## Required GitHub secret

Add under **Settings → Secrets and variables → Actions**:

| Secret | Value |
| --- | --- |
| `LIGHTNING_LOGIN_JSON` | Full contents of `~/.lightning/login.json` from the `rolex7642938` Lightning CLI login |

The workflow:
1. Restores the most recent rotated Lightning login from GitHub Actions cache.
2. Compares the cached login with the `LIGHTNING_LOGIN_JSON` secret and uses whichever has the later expiry.
3. Allows the Lightning SDK to refresh/rotate the token when needed. Lightning refresh tokens rotate and **slide the refresh expiry forward**, so hourly runs keep the login alive indefinitely.
4. Saves the rotated login back to GitHub Actions cache for the next hourly run.
5. Stops `gamer-24-7` if running, starts it on `CPU`, and waits for `Running`.

> **No ongoing secret rotation needed:** The `LIGHTNING_LOGIN_JSON` secret is only the initial bootstrap login. After the first refresh, the rotated token lives in the GitHub Actions cache and is preferred over the stale secret automatically. Only update the secret if the Actions cache is cleared or the login is revoked.

## Manual test / restart

**Actions → Restart gamer Studio every hour → Run workflow**

Verified workflow result:
```text
[before] gamer-24-7: status=Running
Stopping gamer-24-7 to reset the free session window...
Starting gamer-24-7 on CPU...
[after] gamer-24-7: status=Running
```

## Optional: auto-start OpenCode Web inside `gamer-24-7`

Copy `gamer-on_start.sh` to `~/.lightning_studio/on_start.sh` inside the Studio:

```bash
mkdir -p ~/.lightning_studio
cp gamer-on_start.sh ~/.lightning_studio/on_start.sh
chmod +x ~/.lightning_studio/on_start.sh
```

It starts `opencode web --hostname 0.0.0.0 --port 7860` and runs a keepalive loop so the Studio does not sleep after 10 idle minutes.

## Notes

- Keep only one CPU Studio running; only one CPU Studio is free at a time.
- Do not enable paid hardware or “Always on”.
- The old `LIGHTNING_API_KEY` secret is not used by this workflow.
