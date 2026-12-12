#!/usr/bin/env bash
# Notification helpers for eval-done.

have_command() {
  command -v "$1" >/dev/null 2>&1
}

format_duration() {
  local total=${1:-0}
  if (( total < 60 )); then
    printf '%ss' "$total"
    return 0
  fi

  local minutes=$((total / 60))
  local seconds=$((total % 60))
  if (( minutes < 60 )); then
    printf '%dm %02ds' "$minutes" "$seconds"
    return 0
  fi

  local hours=$((minutes / 60))
  minutes=$((minutes % 60))
  printf '%dh %02dm' "$hours" "$minutes"
}

status_word() {
  local status=$1
  if (( status == 0 )); then
    printf 'finished'
  else
    printf 'failed'
  fi
}

notify_desktop() {
  local title=$1
  local body=$2
  local urgency=$3
  if have_command notify-send; then
    notify-send -u "$urgency" "$title" "$body" >/dev/null 2>&1
    return 0
  fi
  return 1
}

notify_terminal() {
  local title=$1
  local body=$2
  local quiet=$3
  if [[ $quiet == "1" ]]; then
    return 0
  fi
  printf '[%s] %s\n' "$title" "$body"
}

notify_all() {
  local label=$1
  local status=$2
  local duration=$3
  local quiet=${4:-0}
  local desktop=${5:-1}
  local word title body urgency
  word=$(status_word "$status")
  title="Eval ${word}: ${label}"
  body="Status ${status} after $(format_duration "$duration")"
  if (( status == 0 )); then
    urgency="normal"
  else
    urgency="critical"
  fi
  notify_terminal "$title" "$body" "$quiet"
  if [[ $desktop == "1" ]]; then
    notify_desktop "$title" "$body" "$urgency" || true
  fi
}
