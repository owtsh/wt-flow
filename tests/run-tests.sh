#!/usr/bin/env bash
# End-to-end checks for bin/wt-new and bin/wt-rm.
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

failures=0

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'fail %s\n' "$1"; failures=$((failures + 1)); }

sandbox="$tmp/sandbox"
mkdir -p "$sandbox"
git -C "$sandbox" init -q
git -C "$sandbox" config user.name "wt tests"
git -C "$sandbox" config user.email "wt-tests"
git -C "$sandbox" commit -q --allow-empty -m "init"

config="$tmp/config.json"
printf '{"worktree_root": "%s", "branch_prefix": "exp/"}\n' "$tmp/trees" > "$config"
export WT_CONFIG="$config"

run_in_sandbox() {
  ( cd "$sandbox" && "$@" )
}

if run_in_sandbox "$repo_root/bin/wt-new" demo >/dev/null 2>&1; then
  pass "wt-new creates a worktree"
else
  fail "wt-new creates a worktree"
fi

if [ -d "$tmp/trees/demo" ]; then
  pass "worktree directory exists"
else
  fail "worktree directory exists"
fi

if git -C "$tmp/trees/demo" rev-parse --abbrev-ref HEAD | grep -qx "exp/demo"; then
  pass "branch is exp/demo"
else
  fail "branch is exp/demo"
fi

if run_in_sandbox "$repo_root/bin/wt-new" "bad name" >/dev/null 2>&1; then
  fail "wt-new rejects bad names"
else
  pass "wt-new rejects bad names"
fi

printf 'dirty\n' > "$tmp/trees/demo/dirty.txt"
if run_in_sandbox "$repo_root/bin/wt-rm" demo >/dev/null 2>&1; then
  fail "wt-rm keeps dirty worktrees"
else
  pass "wt-rm keeps dirty worktrees"
fi

if run_in_sandbox "$repo_root/bin/wt-rm" demo --force --delete-branch >/dev/null 2>&1; then
  pass "wt-rm --force removes the worktree"
else
  fail "wt-rm --force removes the worktree"
fi

if [ ! -d "$tmp/trees/demo" ]; then
  pass "worktree directory is gone"
else
  fail "worktree directory is gone"
fi

if [ "$failures" -ne 0 ]; then
  printf '%d check(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all checks passed\n'
