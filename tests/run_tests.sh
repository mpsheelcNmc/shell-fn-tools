#!/usr/bin/env bash
# Test runner for the sourced helpers. No network, no external packages.
set -u

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
failures=0

note() { printf '%s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; failures=$((failures + 1)); }

check_syntax() {
  local file
  for file in "$ROOT"/shell/*.sh "$ROOT"/tests/*.sh; do
    if bash -n "$file"; then
      note "syntax ok: ${file#"$ROOT"/}"
    else
      fail "syntax: ${file#"$ROOT"/}"
    fi
  done
}

check_config() {
  if python3 -m json.tool "$ROOT/config/defaults.json" >/dev/null; then
    note "json ok: config/defaults.json"
  else
    fail "json: config/defaults.json"
  fi
}

test_mkcd() {
  local work
  work=$(mktemp -d)
  (
    cd "$work" || exit 1
    # shellcheck source=../shell/functions.sh
    . "$ROOT/shell/functions.sh"
    mkcd alpha/beta || exit 1
    [ "$PWD" = "$work/alpha/beta" ] || exit 1
    cdup 2 || exit 1
    [ "$PWD" = "$work" ] || exit 1
  ) || fail "mkcd and cdup"
  rm -rf "$work"
}

test_sizes() {
  local work file limit
  work=$(mktemp -d)
  file="$work/access.log"
  printf '%*s' 2048 '' > "$file"
  # shellcheck source=../shell/functions.sh
  . "$ROOT/shell/functions.sh"
  [ "$(sf_bytes "$file")" = "2048" ] || fail "sf_bytes"
  [ "$(sf_human 2048)" = "2 KiB" ] || fail "sf_human"
  limit=1024
  size_over "$file" "$limit" || fail "size_over above limit"
  limit=4096
  if size_over "$file" "$limit"; then
    fail "size_over below limit"
  fi
  rm -rf "$work"
}

test_bad_args() {
  local status
  # shellcheck source=../shell/functions.sh
  . "$ROOT/shell/functions.sh"
  cdup nope >/dev/null 2>&1
  status=$?
  [ "$status" -eq 2 ] || fail "cdup rejects non numeric input"
}

check_syntax
check_config
test_mkcd
test_sizes
test_bad_args

if [ "$failures" -ne 0 ]; then
  printf '%d check(s) failed\n' "$failures" >&2
  exit 1
fi
note "all checks passed"
