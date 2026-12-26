# The PR's changed files

The base-resolution block that `/validate-tests`, `/validate-prod-ready`, `/analyze-clean-code`, `/review-bar` and `/pr-wrap` step 7.7 run to learn which files the PR changed.

## Identify the changed files

```bash
err="${TMPDIR:-/tmp}/pr-base.err"
if ! base=$(gh pr view --json baseRefName --jq .baseRefName 2>"$err"); then
  grep -q 'no pull requests found' "$err" \
    || { cat "$err" >&2; echo "ERROR: cannot resolve the PR's base — fix before proceeding, do not skip" >&2; exit 1; }
  base=master   # no PR yet: an ordinary branch, based on master
fi
git fetch origin "$base" --quiet \
  || { echo "ERROR: cannot fetch origin/$base — fix before proceeding, do not skip" >&2; exit 1; }
mb=$(git merge-base "origin/$base" HEAD) \
  || { echo "ERROR: no merge-base with origin/$base — fix before proceeding, do not skip" >&2; exit 1; }
git diff --name-only --diff-filter=d "$mb"..HEAD
```

Each command appends its own filter to the last `git diff` line (a file-extension `grep -E`), or none. The resolved `$mb` is the merge-base the command's later diffs use: a later shell call starts without `$mb`, so re-run this block in the same shell or pass the resolved SHA literally — with `mb` unset, `git diff ..HEAD` is an empty diff and the check passes silently.

Diff the **whole PR range** (merge-base with the PR's base), never `HEAD~1` — on a multi-commit
PR, `HEAD~1` analyzes only the last commit and every earlier commit passes unchecked.
Only "no PR for this branch" means `master`; any other lookup failure aborts, because guessing
the base of a stacked PR would analyze its predecessors' commits as this PR's.
