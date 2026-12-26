### 4. File Length Gate → Restructure

Check every source file this PR touched against the file-length limit — **500 lines for production code, 1000 lines for test files** (the "Source File Length" metric
of `/analyze-clean-code`) **before** quality scoring. This gate exists because per-PR growth is
invisible in a diff review: `chat_tools.py` reached 2082 lines through ~25 individually-wrapped PRs.
It covers **all** tracked extensions — including `.py` and `.rs`, which `/analyze-clean-code`'s
changed-file grep does not pass — and diffs the **whole PR range**, not `HEAD~1`:

```bash
base=$(gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || echo master)
git fetch origin "$base" --quiet \
  || { echo "GATE ERROR: cannot fetch origin/$base — fix before proceeding, do not skip" >&2; exit 1; }
mb=$(git merge-base "origin/$base" HEAD) \
  || { echo "GATE ERROR: no merge-base with origin/$base — fix before proceeding, do not skip" >&2; exit 1; }
changed=$(git diff --name-status -M "$mb"..HEAD -- \
    '*.ts' '*.tsx' '*.js' '*.jsx' '*.mjs' '*.cjs' '*.mts' '*.cts' '*.rs' '*.py') \
  || { echo "GATE ERROR: git diff against $mb failed — fix before proceeding, do not skip" >&2; exit 1; }
printf '%s\n' "$changed" | while IFS=$'\t' read -r status old new; do
    [ -n "$status" ] || continue
    f=${new:-$old}                                         # R/C rows carry old<TAB>new; use the new path
    [ -f "$f" ] || continue                                # skip deletions
    now=$(wc -l < "$f" | tr -d ' ')
    was=$(git show "$mb:$old" 2>/dev/null | wc -l | tr -d ' ')   # old path at base; 0 only for true adds
    case "$f" in
      tests/*|*/tests/*|*/test_*.py|test_*.py|*/_test.py) limit=1000 ;;   # test files: suites live under tests/ or carry the test-file naming
      *) limit=500 ;;
    esac
    [ "$now" -ge "$limit" ] && printf '%s → %s\t%s\n' "$was" "$now" "$f"
  done
```

An empty or unresolvable base must **abort the gate loudly**, never let it pass vacuously — a
missing `origin/$base` with an unguarded `merge-base` yields an empty range and a silently green
gate. Renames are resolved (`--name-status -M`): an unchanged 600-line file renamed by the PR
counts as `600 → 600` (alert-only case below), not as a fake `0 → 600` crossing.

**Alert in the summary**: every file the loop prints appears in this step's output **and** in the final
summary (step 10) as a 🔴 line with its before → after line counts — a clean quality score in a later
step never absorbs or silences this alert. Then act by case:

| Case                                                                | Action                                                                                          |
| ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| This PR pushed the file past its limit (500 production / 1000 test) | 🔴 **Decompose now**                                                                            |
| File was already over its limit and this PR grew it further         | 🔴 **Decompose now**                                                                            |
| File was already over its limit but this PR did not grow it         | ⚠️ Alert only — add it to the changeset's Refactoring Needed section and flag it in the summary |

**Decompose** — by language:

- **TypeScript / Rust**: load the `code-restructuring` skill
  (`.agents/skills/code-restructuring/SKILL.md`) and split each breaching file into focused modules
  (< 300 lines each where practical — the ⭐⭐⭐ bucket). The skill's execution discipline applies in
  full — green baseline before, engine-driven intents, same green after.
- **Python (and any other language the skill rejects)**: there is no refactoring engine here — split
  by hand under the same discipline: green test baseline before, mechanical moves only (no behaviour
  change), imports updated, same green after.
- **A test file** (any language): **migration to fluent comes first** — it is the No. 1 priority,
  and a non-fluent test file is never split as it is (`.agents/skills/testing/references/fluent-style.md` § _Oversized test files come first_). Score it. At 8 or above, split it like any other file. Below
  8, **the Wrap bound decides whether this PR rewrites it**, in every mode, with no halt
  (`.agents/skills/testing/references/fluent-style.md` § _Migrating in Wrap and refactor PRs_ and
  § _When a PR grows an oversized, non-fluent test file_): the PR's share at least a third of the
  lines at `$mb` → migrated here (step 2 has usually done it already), below → hand off. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.) Migrating here means the whole
  file under the test-style proof (same tests green, every behaviour still asserted, coverage not
  lower), then splitting only what is still over its limit. Handing off means a `non-fluent-tests` record
  with `**Priority:** 1` and a history row carrying the decision, and no split. In the alert-only
  case, file that record next to the `oversized-file` one.

Unless the test file was handed to a migration PR (above — then nothing is split here), the split
lands **in this PR**: record the module layout and before → after line counts
in a Restructuring section of this PR's existing changeset. When the `code-restructuring` skill is
entered from this gate, that section **stands in for** the skill's own `Type: Refactor` changeset
(and its initial-discovery companion) — skip the skill's changeset step rather than opening a second
changeset for the same PR.

- **An oversized file is a code issue, never a TODO — and it is written to the code-issue
  convention, not just mentioned.** Whenever step 4 prints a file (decomposed, alert-only or
  deferred), `<package-dir>/docs/code-issues/` must hold its record when the step ends:
  1. Run `/analyze-code-issues` on the package; it reconciles first (step 7a–7e) and writes
     `oversized-file-<file-slug>.md` (**no date prefix**, identity is category + file + symbol).
  2. If the record exists, **update** it (7f): append a Measurement history row with before → after
     lines and this PR; `git rm` the file when the split landed (the commit message carries before → after);
     keep it `Open` when it did not. Never create a second file for the same file.
  3. If the analyzer did not surface it (step 4's line count is the detector), still write it in the
     7g format with `**Detected:**` naming `/pr-wrap` step 4, a `**Restructure:** required` line, and
     a mandatory _Verified by hand_ section.
  4. Prove it, including what is not committed yet (step 4's moves and the record are usually
     uncommitted when this runs): `{ git diff --name-only "$mb" -- '*/docs/code-issues/oversized-file-*.md'; git ls-files -o --exclude-standard -- '*/docs/code-issues/oversized-file-*.md'; } | sort -u`
     lists the record for every printed file (the first half compares the working tree and index to
     `$mb`, the second finds untracked files). A printed file with no record is a failed step.
     Never write a `docs/todo/` file for a split, and never invent a TODO category for one.
- **A decomposition this PR caused is never deferred by this command.** The split lands here. When it
  cannot — the split will not reach the same green, so it is reverted — **halt the row ⛔** with the
  options _a) re-plan the split_ · _b) defer with a named blocker_ (the code-issue record's history
  row then quotes the developer's answer). That halt is the only way a split is deferred, besides the
  oversized non-fluent test file handed to a migration PR (above), and one more
  exception: when `/yolo-pr-stack`'s Stage W brief assigns a stack-shared file to the sweep node,
  that brief is the recorded decision, and the record's history row names the sweep node.
- A file this PR did **not** grow, but which the analyzers flag, is a
  `<package-dir>/docs/code-issues/` record and the next planner's Step 2b problem — file it and move on
  rather than splitting it here (`/analyze-code-issues` step 7).
- **On a stack branch — a file that predecessor or successor PRs also modify — split here, then
  cascade.** The rename fallout is repaired, not avoided:
  1. **Publish the split first.** This command does not otherwise push until step 9,
     `/code-restructuring` leaves its moves uncommitted, and `/pr-stack-rebase` refuses a dirty or
     unpushed worktree. So once the split is green, commit it (with the code-issue record change)
     and `git push` before any cascade.
  2. **Cascade the whole tail.** Rebase **every** layer above this branch, bottom-up, as one
     contiguous range (`/pr-stack-rebase` cascade mode over the PR range, each layer in its own
     worktree), whether or not a given layer touches the file: skipping a layer leaves its
     descendants based on the pre-split tip. Each rebased layer must reach the same green.
  3. **A failed cascade never reverts the split.** `/pr-stack-rebase` pushes layers one by one and
     stops on the first failure, so earlier successors are already published on top of the split,
     and reverting it here would leave them on a removed tip. **Halt the row ⛔** instead: **Result**
     names the layers that moved and the layer that failed and why; the split stays in place.

  Never write a `docs/todo/` split record for a stack-shared file.
