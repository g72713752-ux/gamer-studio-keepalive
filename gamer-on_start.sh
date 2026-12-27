#!/bin/bash
# Install as ~/.lightning_studio/on_start.sh in the gamer Studio.
# Lightning runs this file from the Studio home directory on every Studio start.
set -u

export HOME="${HOME:-/home/zeus}"
export PATH="/usr/local/bin:$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

LOG_DIR="$HOME/.lightning_studio/logs"
mkdir -p "$LOG_DIR"

# Start OpenCode Web if it is not already running. Uses the Studio's saved
# OpenCode configuration/state and listens on 0.0.0.0:7860.
if ! pgrep -f "opencode web" >/dev/null 2>&1; then
    nohup opencode web --hostname 0.0.0.0 --port 7860 >"$LOG_DIR/opencode-web.log" 2>&1 &
fi

# Keepalive: Lightning Free sleeps an idle Studio after 10 minutes. File writes
# and a tiny CPU activity plus a local HTTP request every 4 minutes reset the
# inactivity timer without needing paid "Always on".
nohup bash -c '
while true; do
    date -u > /tmp/lightning-keepalive
    python3 -c "sum(i * i for i in range(250000))" >/dev/null 2>&1 || true
    curl -fsS -m 10 -u "${OPENCODE_SERVER_USERNAME:-admin}:${OPENCODE_SERVER_PASSWORD:-}" \
        http://127.0.0.1:7860/global/health >/dev/null 2>&1 || true
    sleep 240
done
' >/dev/null 2>&1 &
