#!/usr/bin/env bash
# Stop checkout processes; idempotent.
set -euo pipefail

term_group() {
  local pid="$1"
  [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  kill -0 "$pid" 2>/dev/null || return 0
  kill -TERM -- "-${pid}" 2>/dev/null || kill -TERM "$pid" 2>/dev/null || true
}

kill_group() {
  local pid="$1"
  [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  kill -0 "$pid" 2>/dev/null || return 0
  kill -KILL -- "-${pid}" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
}

if [[ -n "${CHECKOUT_ARTIFACTS:-}" && -f "${CHECKOUT_ARTIFACTS}/pids.txt" ]]; then
  while read -r pid; do
    [[ -n "$pid" ]] || continue
    term_group "$pid"
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
  sleep 0.5
  while read -r pid; do
    [[ -n "$pid" ]] || continue
    kill_group "$pid"
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
fi