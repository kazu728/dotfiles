#!/bin/sh
set -eu

# Without -a, macOS pkill skips its ancestors, which include the shell running make build.
# Not -x zsh: it matches the name a login shell gives itself, such as -zsh. pkill exits with 1 when no zsh runs.
pkill -URG -a -U "$(id -u)" zsh || [ $? -eq 1 ]

if ! "$1" --autostart=false server status >/dev/null 2>&1; then
  echo "No Rex server is running; skipped reloading it." >&2
  exit 0
fi
"$1" --autostart=false config reload
