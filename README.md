# Auto-restart `gamer` Lightning AI Studio for free 24/7

Lightning AI Free provides **one CPU Studio 24/7 at no cost**, but the session must be **restarted every 4 hours** and idle Studios sleep after 10 minutes. Lightning has no built-in external scheduler for that restart, so use GitHub Actions (free, no credit card) to stop/start `gamer` on a schedule.

## 1. Give the API key permission to start `gamer`

The existing `LIGHTNING_API_KEY` belongs to the service account `Gamer`. In the `gamer` Studio UI, open **Share Studio** and enable **Allow anyone in the teamspace to access** (or equivalent "Share Studio access"). This lets the teamspace service account start/stop `gamer`.

Without sharing, the API returns: `403 private Studio access is required`.

## 2. Create the GitHub Actions workflow

Copy `.github/workflows/restart-gamer.yml` into a GitHub repository at `.github/workflows/restart-gamer.yml`. It stops `gamer` if running, waits until `Stopped`, starts it on `CPU`, and waits for `Running`.

Add this repository secret:

| Secret | Value |
| --- | --- |
| `LIGHTNING_API_KEY` | Your Lightning AI API key (`lit_sa_...`) |

The workflow defaults to:

- Studio: `gamer`
- Teamspace: `vishalrj1022-org/default-project`
- Machine: `CPU`
- Cron: `15 */4 * * *` (every 4 hours at :15 UTC)

For a safety margin against GitHub Actions cron delays, change the cron to `15 */3 * * *` (every 3 hours). Run the workflow once with **Run workflow** to align `gamer`'s 4-hour clock to the schedule before relying on the cron.

## 3. Auto-start OpenCode Web and prevent idle sleep inside `gamer`

Copy `gamer-on_start.sh` to `~/.lightning_studio/on_start.sh` in the `gamer` Studio and make it executable:

```bash
mkdir -p ~/.lightning_studio
cp gamer-on_start.sh ~/.lightning_studio/on_start.sh
chmod +x ~/.lightning_studio/on_start.sh
```

Lightning runs `on_start.sh` on every Studio start, so OpenCode Web returns after each 4-hour restart. The script also runs a lightweight keepalive every 4 minutes to stay under the free 10-minute idle-sleep timeout.

## Notes

- Keep `gamer` as the only running CPU Studio. Only one CPU Studio is free at a time; a second running CPU Studio requires paid credits.
- This uses GitHub Actions on `ubuntu-latest` (free minutes; no credit card) and Lightning Free compute. Do not switch `gamer` to paid hardware or `Always on`; those require Pro/credits.
- GitHub Actions cron runs in UTC and can be delayed by a few minutes under load, so the 4-hour limit is safer with a 3-hour schedule or a 1-hour safety margin.
- If the workflow errors with `insufficient balance`, make sure no other Studio (e.g. `scratch-studio-devbox`) is running and that `gamer` is stopped before starting it on CPU.
