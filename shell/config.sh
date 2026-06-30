#!/usr/bin/env bash
# shellcheck shell=bash
# Reads the JSON config into SF_* variables. Missing keys keep defaults.

SF_SIZE_UNIT="${SF_SIZE_UNIT:-human}"
SF_WARN_BYTES="${SF_WARN_BYTES:-1048576}"
SF_MAX_DEPTH="${SF_MAX_DEPTH:-3}"

sf_config_path() {
  if [ -n "${SF_CONFIG:-}" ]; then
    printf '%s\n' "$SF_CONFIG"
  else
    printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/shell-functions/config.json"
  fi
}

sf_load_config() {
  local path line key value
  path="${1:-$(sf_config_path)}"
  if [ ! -f "$path" ]; then
    printf 'sf_load_config: missing %s, using defaults\n' "$path" >&2
    return 1
  fi
  while IFS= read -r line; do
    key="${line%%=*}"
    value="${line#*=}"
    case "$key" in
      size_unit) SF_SIZE_UNIT="$value" ;;
      warn_bytes) SF_WARN_BYTES="$value" ;;
      max_depth) SF_MAX_DEPTH="$value" ;;
    esac
  done < <(python3 - "$path" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
for key in ("size_unit", "warn_bytes", "max_depth"):
    if key in data:
        print(f"{key}={data[key]}")
PY
)
}
