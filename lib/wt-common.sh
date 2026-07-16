#!/usr/bin/env bash
# Shared helpers for creating and removing per-experiment worktrees.
# Sourced by bin/wt-new and bin/wt-rm.

set -euo pipefail

WT_CONFIG="${WT_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/wt-flow/config.json}"

wt_die() {
  printf 'wt: %s\n' "$*" >&2
  exit 1
}

wt_note() {
  printf 'wt: %s\n' "$*" >&2
}

wt_have() {
  command -v "$1" >/dev/null 2>&1
}

wt_require_git() {
  wt_have git || wt_die "git is required but was not found on PATH"
}

wt_read_config() {
  local key="$1"
  local fallback="$2"
  if [ ! -f "$WT_CONFIG" ]; then
    printf '%s\n' "$fallback"
    return 0
  fi
  python3 - "$WT_CONFIG" "$key" "$fallback" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError) as exc:
    sys.stderr.write("wt: cannot read config: %s\n" % exc)
    sys.exit(1)
value = data.get(key, fallback)
sys.stdout.write("%s\n" % (value if isinstance(value, str) else fallback))
PY
}

wt_branch_prefix() {
  wt_read_config branch_prefix "exp/"
}

wt_root_setting() {
  wt_read_config worktree_root "../worktrees"
}

wt_repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || wt_die "not inside a git repository"
}

wt_worktree_root() {
  local repo_root setting
  repo_root="$(wt_repo_root)"
  setting="$(wt_root_setting)"
  case "$setting" in
    /*) printf '%s\n' "$setting" ;;
    *) printf '%s/%s\n' "$repo_root" "$setting" ;;
  esac
}

wt_validate_name() {
  local name="$1"
  [ -n "$name" ] || wt_die "worktree name is required"
  case "$name" in
    .|..) wt_die "invalid name: $name" ;;
    *[!A-Za-z0-9._-]*) wt_die "invalid name: $name (letters, digits, dot, dash, underscore only)" ;;
  esac
  printf '%s\n' "$name"
}

wt_worktree_path() {
  local name="$1"
  printf '%s/%s\n' "$(wt_worktree_root)" "$name"
}

wt_branch_for() {
  local name="$1"
  printf '%s%s\n' "$(wt_branch_prefix)" "$name"
}
