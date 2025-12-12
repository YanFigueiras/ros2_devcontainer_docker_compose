#!/usr/bin/env bash
set -euo pipefail

SESSION_FROM_ENV=${TMUX_SESSION_NAME:-}
SESSION_ARG=${1:-}
if [[ -z "$SESSION_ARG" ]]; then
  if [[ -n "$SESSION_FROM_ENV" ]]; then
    SESSION_ARG="$SESSION_FROM_ENV"
  else
    SESSION_ARG=$(tmux display-message -p '#S' 2>/dev/null || echo "openvins_stack")
  fi
fi
SESSION="$SESSION_ARG"

if command -v ros2 >/dev/null 2>&1; then
  pkill -SIGINT -f "ros2 launch" 2>/dev/null || true
  pkill -SIGINT -f "ros2 run" 2>/dev/null || true
fi
sleep 4
tmux kill-session -t "$SESSION"
