#!/usr/bin/env bash
# State helpers for eval-done.

state_file() {
  local state_dir=$1
  printf '%s/last-run.json\n' "$state_dir"
}

write_state() {
  local state_dir=$1
  local label=$2
  local status=$3
  local duration=$4
  local timestamp=$5
  local file
  file=$(state_file "$state_dir") || return 1
  mkdir -p "$state_dir" || return 1
  printf '{"label":"%s","status":%s,"duration":%s,"finished_at":"%s"}\n' "$label" "$status" "$duration" "$timestamp" > "$file"
}
