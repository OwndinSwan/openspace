#!/usr/bin/env bash
# Start Agent Canvas in the background and restart it if it exits.
set -u

export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"
LOG="$HOME/openhands.log"

# Let the GitHub Codespaces host name through. A loopback bind answers only to
# known host names; without this the forwarded port shows an error page.
if [ -n "${CODESPACE_NAME:-}" ]; then
  export OH_ALLOWED_HOSTS="${CODESPACE_NAME}-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
fi

# Do not start a second copy on a later container start.
if pgrep -f "agent-canvas --port 8000" > /dev/null 2>&1; then
  echo "Agent Canvas is already running."
  exit 0
fi

# Supervisor: up to 3 attempts, each failure written to the log.
nohup bash -c '
  LOG="$HOME/openhands.log"
  export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"
  for i in 1 2 3; do
    echo "=== attempt $i $(date -Is) ===" >> "$LOG"
    if ! command -v agent-canvas >> "$LOG" 2>&1; then
      echo "agent-canvas is not on PATH" >> "$LOG"
      sleep 10
      continue
    fi
    agent-canvas --port 8000 >> "$LOG" 2>&1
    echo "=== exited with code $? $(date -Is) ===" >> "$LOG"
    sleep 5
  done
' > /dev/null 2>&1 &

echo "Agent Canvas starting. Log: $LOG"
