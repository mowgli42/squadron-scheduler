#!/usr/bin/env bash
# Fast functional smoke: API metrics, UI shell, proxied API, unit tests.
set -euo pipefail
: "${PORT:?}"
: "${API_PORT:?}"

require_cmd() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || { echo "missing command: $c" >&2; exit 2; }
  done
}
require_cmd curl grep

metrics="$(curl -fsS "http://127.0.0.1:${API_PORT}/metrics")"
echo "$metrics" | grep -q '"executable_pct"'
echo "$metrics" | grep -q '"next_action"'

html="$(curl -fsS "http://127.0.0.1:${PORT}/")"
echo "$html" | grep -q 'Can we generate'

curl -fsS "http://127.0.0.1:${PORT}/api/metrics" | grep -q '"executable_pct"'

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=/dev/null
source "$REPO_ROOT/backend/.venv/bin/activate"
cd "$REPO_ROOT/backend"
python -m unittest test_metrics test_buildup -v