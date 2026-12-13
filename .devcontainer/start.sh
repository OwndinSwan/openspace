#!/usr/bin/env bash
# Start Agent Canvas in the background so it survives a closed browser tab.
set -u

export PATH="$HOME/.npm-global/bin:$HOME/.local/bin:$PATH"

# Allow the GitHub Codespaces host name. Without this, the app answers only to
# localhost and the forwarded port shows an error page.
if [ -n "${CODESPACE_NAME:-}" ]; then
  export OH_ALLOWED_HOSTS="${CODESPACE_NAME}-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
fi

# Do not start a second copy on a later container start.
if pgrep -f "agent-canvas" > /dev/null 2>&1; then
  echo "Agent Canvas is already running."
  exit 0
fi

nohup agent-canvas --port 8000 > "$HOME/openhands.log" 2>&1 &
echo "Agent Canvas starting. Log: $HOME/openhands.log"
