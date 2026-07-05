#!/usr/bin/env bash
# shellcheck shell=bash
# Directory and size helpers meant to be sourced from .bashrc.

SF_SHELL_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=shell/config.sh
. "$SF_SHELL_DIR/config.sh"

# Create a directory (and parents) then change into it.
mkcd() {
  if [ "$#" -ne 1 ]; then
    printf 'mkcd: expected one directory\n' >&2
    return 2
  fi
  mkdir -p -- "$1" || return 1
  cd -- "$1" || return 1
}

# Move up N levels from the current directory. Defaults to one.
cdup() {
  local levels i target
  levels="${1:-1}"
  case "$levels" in
    ''|*[!0-9]*)
      printf 'cdup: levels must be a positive integer\n' >&2
      return 2
      ;;
  esac
  if [ "$levels" -lt 1 ]; then
    printf 'cdup: levels must be a positive integer\n' >&2
    return 2
  fi
  target="."
  i=0
  while [ "$i" -lt "$levels" ]; do
    target="$target/.."
    i=$((i + 1))
  done
  cd -- "$target" || return 1
}

# Print the size of a file in bytes.
sf_bytes() {
  local path
  path="${1:?sf_bytes: file required}"
  if [ ! -e "$path" ]; then
    printf 'sf_bytes: no such file: %s\n' "$path" >&2
    return 1
  fi
  if stat -c '%s' -- "$path" >/dev/null 2>&1; then
    stat -c '%s' -- "$path"
  else
    stat -f '%z' -- "$path"
  fi
}

# Convert a byte count to a short human readable string.
sf_human() {
  local bytes value unit
  bytes="${1:?sf_human: byte count required}"
  case "$bytes" in
    ''|*[!0-9]*)
      printf 'sf_human: not a byte count: %s\n' "$bytes" >&2
      return 2
      ;;
  esac
  value="$bytes"
  unit="B"
  if [ "$value" -ge 1099511627776 ]; then
    value=$((value / 1099511627776))
    unit="TiB"
  elif [ "$value" -ge 1073741824 ]; then
    value=$((value / 1073741824))
    unit="GiB"
  elif [ "$value" -ge 1048576 ]; then
    value=$((value / 1048576))
    unit="MiB"
  elif [ "$value" -ge 1024 ]; then
    value=$((value / 1024))
    unit="KiB"
  fi
  printf '%s %s\n' "$value" "$unit"
}

# Print a size line for a path, honouring SF_SIZE_UNIT.
fsize() {
  local path bytes
  path="${1:?fsize: file required}"
  bytes=$(sf_bytes "$path") || return 1
  if [ "$SF_SIZE_UNIT" = "bytes" ]; then
    printf '%s\n' "$bytes"
  else
    sf_human "$bytes"
  fi
}

# Succeed when the file is larger than the configured warning threshold.
size_over() {
  local path bytes limit
  path="${1:?size_over: file required}"
  limit="${2:-$SF_WARN_BYTES}"
  bytes=$(sf_bytes "$path") || return 1
  case "$limit" in
    ''|*[!0-9]*)
      printf 'size_over: limit must be bytes\n' >&2
      return 2
      ;;
  esac
  [ "$bytes" -gt "$limit" ]
}
