# wt-flow

Helpers for one git worktree per experiment. `wt-new` creates a worktree and
its branch, `wt-rm` removes both when the experiment is over.

```sh
bin/wt-new parser-rewrite --from main
bin/wt-rm parser-rewrite --delete-branch
```

Configuration is read from `~/.config/wt-flow/config.json` (override with
`WT_CONFIG`); see `worktrees.example.json` for the keys.

Exit codes: `0` success, `1` git or config failure, `2` usage error.

Run the checks with `tests/run-tests.sh`.
