#!/usr/bin/env bash
# Start FastAPI + Vite on checkout-assigned ports (127.0.0.1 only).
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?}"
: "${PORT:?}"
: "${API_PORT:?}"
: "${LOOP_ROOT:?}"

# shellcheck source=/dev/null
source "${LOOP_ROOT}/scripts/checkout/_lib.sh"

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIDS="$CHECKOUT_ARTIFACTS/pids.txt"
: >"$PIDS"

record_pid() { echo "$1" >>"$PIDS"; }

create_venv() {
  local venv="$REPO_ROOT/backend/.venv"
  rm -rf "$venv"
  if python3 -m venv "$venv" 2>/dev/null && [[ -x "$venv/bin/python" ]]; then
    return 0
  fi
  rm -rf "$venv"
  if command -v virtualenv >/dev/null 2>&1; then
    virtualenv "$venv"
    return 0
  fi
  echo "need python3-venv or virtualenv to create backend/.venv" >&2
  return 1
}

ensure_deps() {
  if [[ ! -x "$REPO_ROOT/backend/.venv/bin/python" ]]; then
    create_venv
    "$REPO_ROOT/backend/.venv/bin/pip" install -q -r "$REPO_ROOT/backend/requirements.txt"
  fi
  if [[ ! -d "$REPO_ROOT/frontend/node_modules" ]]; then
    (cd "$REPO_ROOT/frontend" && npm ci --silent 2>/dev/null) || \
      (cd "$REPO_ROOT/frontend" && npm install --silent)
  fi
}

ensure_deps

export API_PORT PORT
setsid bash -c 'cd "$1" && exec "$2" -m uvicorn main:app --host 127.0.0.1 --port "$3"' \
  _ "$REPO_ROOT/backend" "$REPO_ROOT/backend/.venv/bin/python" "$API_PORT" \
  >>"$CHECKOUT_ARTIFACTS/api.log" 2>&1 &
record_pid "$!"

setsid bash -c "cd \"\$1\" && exec npm run dev -- --host 127.0.0.1 --port \"\$2\" --strictPort" \
  _ "$REPO_ROOT/frontend" "$PORT" \
  >>"$CHECKOUT_ARTIFACTS/ui.log" 2>&1 &
record_pid "$!"

wait_for_port "$API_PORT" 45
wait_for_port "$PORT" 45