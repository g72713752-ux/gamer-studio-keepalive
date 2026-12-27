# gamer-24-7 — Free Lightning AI Studio Auto-Restart

GitHub Actions workflow that restarts a Lightning AI CPU Studio every 4 hours so it stays within the Lightning Free 4-hour Studio session limit.

## Working configuration (tested)

- **Lightning account:** `rolex7642938`
- **Organization:** `rolex7642938-org`
- **Teamspace:** `default-project`
- **Studio:** `gamer-24-7`
- **Machine:** `CPU`
- **Workflow schedule:** `15 */4 * * *` (every 4 hours at `:15` UTC)
- **Workflow file:** `.github/workflows/restart-gamer.yml`

## Required GitHub secret

Add this repository secret under **Settings → Secrets and variables → Actions**:

| Secret | Value |
| --- | --- |
| `LIGHTNING_LOGIN_JSON` | Full contents of `~/.lightning/login.json` from the signed-in `rolex7642938` Lightning CLI login |

The workflow writes this to `$HOME/.lightning/login.json` inside the GitHub runner and uses the Lightning SDK to stop and start the Studio.

> **Expiry:** the Lightning CLI login is valid for up to 7 days. When it expires, run `lightning login` again in the Studio terminal and update the `LIGHTNING_LOGIN_JSON` secret with the new `~/.lightning/login.json` file contents.

## Manual test / restart

Run the workflow manually with **Actions → Restart gamer Studio for free 4-hour window → Run workflow**.

The workflow:
1. Installs the latest `lightning-sdk`.
2. Restores the owner login file from `LIGHTNING_LOGIN_JSON`.
3. Reads Studio status.
4. Stops the Studio if it is running.
5. Starts it on `CPU` and waits for `Running`.

### Verified test runs

- Start from stopped: **success** (`Stopped` → `Running`)
- Full restart: **success** (`Running` → `Stopped` → `Running`)

Run URLs:
- https://github.com/g72713752-ux/gamer-studio-keepalive/actions/runs/52111724552
- https://github.com/g72713752-ux/gamer-studio-keepalive/actions/runs/52111964668

## Optional: auto-start OpenCode Web inside the Studio

After each restart, running processes are preserved only if configured through Lightning's on-start action. Copy `gamer-on_start.sh` to:

```text
~/.lightning_studio/on_start.sh
```

inside `gamer-24-7`, then make it executable:

```bash
mkdir -p ~/.lightning_studio
cp gamer-on_start.sh ~/.lightning_studio/on_start.sh
chmod +x ~/.lightning_studio/on_start.sh
```

This starts `opencode web --hostname 0.0.0.0 --port 7860` and runs a lightweight keepalive loop so Lightning Free does not sleep the Studio after 10 minutes of inactivity.

## Notes

- Keep only one CPU Studio running in the account; only one CPU Studio is free at a time.
- Do not enable paid hardware or “Always on”.
- The unused old `vishalrj1022-org` workflow secret `LIGHTNING_API_KEY` is not used by this workflow.
