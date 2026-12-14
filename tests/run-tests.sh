#!/usr/bin/env bash
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
failures=0

check() {
  local name=$1
  shift
  if "$@"; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    failures=$((failures + 1))
  fi
}

test_help() {
  local output
  output=$("$ROOT/bin/eval-done" --help)
  [[ $output == *"Usage: eval-done"* ]]
}

test_status_state() {
  local state="$TMP/status"
  "$ROOT/bin/eval-done" --label nightly --status 0 --duration 75 --state-dir "$state" --no-desktop --quiet
  [[ -f "$state/last-run.json" ]] && grep -q '"duration":75' "$state/last-run.json"
}

test_command_exit_code() {
  local state="$TMP/command"
  local code
  "$ROOT/bin/eval-done" --label check --state-dir "$state" --no-desktop --quiet -- bash -c 'exit 7'
  code=$?
  [[ $code -eq 7 ]]
}

test_invalid_status() {
  local state="$TMP/invalid"
  local code
  "$ROOT/bin/eval-done" --status nope --state-dir "$state" --no-desktop --quiet >/dev/null 2>&1
  code=$?
  [[ $code -eq 2 ]]
}

test_duration_format() {
  # shellcheck source=../lib/notify.sh
  . "$ROOT/lib/notify.sh"
  [[ $(format_duration 125) == "2m 05s" ]]
}

check "help text exits zero" test_help
check "status mode writes state" test_status_state
check "wrapped command exit code is returned" test_command_exit_code
check "invalid status is rejected" test_invalid_status
check "duration formatting" test_duration_format

if (( failures > 0 )); then
  printf '%d test(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all tests passed\n'
