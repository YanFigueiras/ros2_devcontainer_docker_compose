#!/usr/bin/env bash
set -euo pipefail

export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export LANGUAGE=C.UTF-8

MODE=${1:-simulation}
case "$MODE" in
  simulation)
    export SIMULATION=1
    DEFAULT_FCU_URL="udp://:14550@127.0.0.1:14557"
    ;;
  hardware)
    export SIMULATION=0
    DEFAULT_FCU_URL="serial:///dev/ttyUSB0:921600"
    ;;
  *)
    echo "Modo inválido: $MODE (use 'simulation' ou 'hardware')" >&2
    exit 1
    ;;
esac

tmux_shared_dir=${TMUX_SHARED:-$HOME/tmux_shared}
if [[ ! -d "$tmux_shared_dir" ]]; then
  echo "Diretório compartilhado não encontrado: $tmux_shared_dir" >&2
  exit 1
fi

if [[ ! -f "$tmux_shared_dir/.tmux.conf" ]]; then
  echo "Arquivo $tmux_shared_dir/.tmux.conf não encontrado" >&2
  exit 1
fi

if [[ ! -f "$tmux_shared_dir/session.yml" ]]; then
  echo "Arquivo $tmux_shared_dir/session.yml não encontrado" >&2
  exit 1
fi

ln -sf "$tmux_shared_dir/.tmux.conf" "$HOME/.tmux.conf"

mkdir -p "$HOME/.config/tmuxinator"

HOST_IP=$(hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^192\.168\.50\.' | head -n1)
if [[ -z "$HOST_IP" ]]; then
  HOST_IP=$(hostname -I 2>/dev/null | awk '{print $1}')
fi
if [[ -z "$HOST_IP" ]]; then
  HOST_IP=127.0.0.1
fi

export ROS_HOSTNAME=${ROS_HOSTNAME:-$HOST_IP}
export ROS_IP=${ROS_IP:-$ROS_HOSTNAME}
export ROS_MASTER_URI=${ROS_MASTER_URI:-http://$ROS_HOSTNAME:11311}
export FCU_URL=${FCU_URL:-$DEFAULT_FCU_URL}
export TMUX_SESSION_NAME=${TMUX_SESSION_NAME:-openvins_stack}
export STACK_MODE=$MODE

if tmux has-session -t "$TMUX_SESSION_NAME" 2>/dev/null; then
  echo "Sessão $TMUX_SESSION_NAME já está ativa. Anexando..."
  exec tmux attach -t "$TMUX_SESSION_NAME"
fi

exec tmuxinator start -p "$tmux_shared_dir/session.yml" mode=$MODE
