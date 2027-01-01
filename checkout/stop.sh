#!/usr/bin/env bash
# Stop checkout processes; idempotent.
set -euo pipefail

kill_tree() {
  local pid="$1"
  [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  if kill -0 "$pid" 2>/dev/null; then
    pkill -P "$pid" 2>/dev/null || true
    kill "$pid" 2>/dev/null || true
  fi
}

if [[ -n "${CHECKOUT_ARTIFACTS:-}" && -f "${CHECKOUT_ARTIFACTS}/pids.txt" ]]; then
  while read -r pid; do
    [[ -n "$pid" ]] || continue
    kill_tree "$pid"
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
fi

# ponytail: grace then SIGKILL only if still alive
if [[ -n "${CHECKOUT_ARTIFACTS:-}" && -f "${CHECKOUT_ARTIFACTS}/pids.txt" ]]; then
  sleep 0.5
  while read -r pid; do
    [[ -n "$pid" ]] || continue
    kill -9 "$pid" 2>/dev/null || true
    pkill -9 -P "$pid" 2>/dev/null || true
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
fi