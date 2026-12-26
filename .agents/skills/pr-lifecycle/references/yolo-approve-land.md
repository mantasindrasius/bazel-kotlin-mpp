## Approve — `#skipreview`

Run once `/fix-pr` is done — no row is appended and nothing is ticked. A re-run proves every gate
again on the current `$SHA`; an approval still standing after the last push is the idempotent
case below.

**Wait on the head SHA, not a pending count.** Pin `SHA=$(git rev-parse HEAD)`, check it equals
`origin/$BRANCH`, and wait until **CI** and **the review bot** both exist on `$SHA` and are
terminal (`gh api "repos/$repo/commits/$SHA/check-runs"`; short polls with
`scripts/poll-pr-check.sh`, backgrounded if the harness would time out, keeping the turn
open on it). The review bot posts late, so once both are terminal, sweep the threads once more (`/fix-pr`
Step 2). Anything new sends the run back to `/fix-pr`, then Approve again.

`#skipreview` lifts _review required_ where the review bot supports it, so it is posted **only** when every line holds. Any
line failing halts ⛔ with the reason. Never post it "to unblock" and leave the rest for
later.

**With merge intent on an ordinary PR, post `#automerge` here instead of `#skipreview`.** The
`#automerge` comment approves the PR and turns on auto-merge, and it does nothing on a PR that is
already APPROVED (`behaviour-modifiers` skill § _Not modifiers — bot control tokens_). So the same gates apply, the
one comment is Approve and Land step 3 together, and no `#skipreview` comes before it.

```bash
gh pr view "$PR" --json state,isDraft,headRefOid,mergeable,statusCheckRollup,reviewDecision \
  --jq '{state, isDraft, head: .headRefOid, mergeable, review: .reviewDecision,
         notGreen: [.statusCheckRollup[] | select((.conclusion // .state // "")
                    | test("SUCCESS|NEUTRAL|SKIPPED") | not) | (.name // .context)]}'
```

`notGreen` only sees checks that have **registered** on `$SHA`; an optional check (coverage, a
Standards report, any check branch protection does not require) that has not registered yet is
absent, not non-green. So also prove the set is complete — every check that ran on the previous head
(`$PREV_SHA`, the tip before the last push) is present on `$SHA`:

```bash
names() { { gh api "repos/$repo/commits/$1/check-runs" --paginate --jq '.check_runs[].name'
            gh api "repos/$repo/commits/$1/status" --jq '.statuses[].context'; } | sort -u; }
missing=$(comm -23 <(names "$PREV_SHA") <(names "$SHA"))   # must be empty
```

On the PR's first push there is no `$PREV_SHA`. A poll interval is no proof, because a delayed
optional check can register after it. Prove the set against the **base tip** instead: every check
that ran on `origin/<base>`'s head must be present on `$SHA`, or be one that cannot apply to this
diff, such as a package's own target that is not in the affected graph. The summary names each
exclusion and why:

```bash
BASE_SHA=$(git rev-parse "origin/$base")
missing=$(comm -23 <(names "$BASE_SHA") <(names "$SHA"))   # each one: wait for it, or name why it cannot run here
```

A check still missing after CI and review-bot are terminal plus two more poll intervals
halts ⛔ with its name. Never post past a check you merely assume will not come.

| Must hold                                                                                                                                                                                                                                                                                | Means                                                                                                                                                                                                                                                              |
| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `state == OPEN`, `isDraft == false`                                                                                                                                                                                                                                                      | the PR is up for review                                                                                                                                                                                                                                            |
| `head == $SHA == origin/$BRANCH`                                                                                                                                                                                                                                                         | the checks you read ran on the code that would merge                                                                                                                                                                                                               |
| `missing` empty, then `notGreen == []`                                                                                                                                                                                                                                                   | every check registered, completed and passed — **optional (non-required) ones included**. A failing optional check is fixed like a required one (`/fix-pr`), or Approve halts ⛔ asking about a retrigger. A flake classified but not retriggered is **not** green |
| `mergeable != CONFLICTING`                                                                                                                                                                                                                                                               | nothing to restack first                                                                                                                                                                                                                                           |
| every 👍 thread carries its 🚀; no thread's latest human ask is unanswered                                                                                                                                                                                                               | the review was worked through, not just the checks                                                                                                                                                                                                                 |
| no code-issue record added since `mb=$(git merge-base "origin/$base" HEAD)` survives — except, under `/yolo-pr-stack`, one whose history row assigns it to the sweep node, and a `non-fluent-tests` record on a suite that existed at `$mb` (`/pr-wrap` 7.6a attributes it pre-existing) | the filter below prints nothing, bar sweep-assigned records                                                                                                                                                                                                        |
| no pre-existing record got worse; none marked `Resolved`                                                                                                                                                                                                                                 | the numbers in each touched record, and `git diff "$mb" -U0 -- '*/docs/code-issues/*.md' \| grep -c '^+\*\*Status:\*\* Resolved'` prints `0`                                                                                                                       |
| no suppression, threshold tweak or ignore-list entry added                                                                                                                                                                                                                               | `git diff "$mb"..HEAD` grep for them                                                                                                                                                                                                                               |
| every `[wf]` row ✅ or ➖; no ⛔ anywhere in this run                                                                                                                                                                                                                                    | the rows ended clean                                                                                                                                                                                                                                               |

The code-issue row's check (the `non-fluent-tests` carve-out is applied, not only described):

```bash
# Records added since $mb that count against this PR — a non-fluent-tests record on a suite that
# existed at $mb is pre-existing and is skipped. Must print nothing.
{ git diff --diff-filter=A --name-only "$mb" -- '*/docs/code-issues/*.md'
  git ls-files -o --exclude-standard -- '*/docs/code-issues/*.md'; } | sort -u | while read -r r; do
  case "$(basename "$r")" in non-fluent-tests-*)
    pkg=${r%/docs/code-issues/*}
    suite=$(sed -n 's/^\*\*Location:\*\* `\([^`]*\)`.*/\1/p' "$r")
    # a suite this PR renamed lives under its old path at $mb
    base=$(git diff -M --name-status "$mb" -- | awk -F'\t' -v n="$pkg/$suite" '$1 ~ /^R/ && $3 == n {print $2}')
    git cat-file -e "$mb:${base:-$pkg/$suite}" 2>/dev/null && continue ;;
  esac
  echo "$r"
done
```

Then post the comment and wait for it to land:

```bash
gh pr comment "$PR" --body '#skipreview'
for i in $(seq 1 12); do
  s=$(gh pr view "$PR" --json reviewDecision,mergeStateStatus --jq '.reviewDecision+" "+.mergeStateStatus')
  echo "$s"; case "$s" in APPROVED*) break;; esac; sleep 6
done
```

- **Idempotent**: if a `#skipreview` comment already exists **after the last push**, do not post
  another. Poll instead.
- **APPROVED observed** — Approve is done. Expect `mergeStateStatus` `CLEAN`; on a **stack member**
  it may stay `BLOCKED` until predecessors land — not a failure, say so in the report.
- **Any push after posting dismisses the approval.** Run `/fix-pr` and Approve again. A
  later `/pr-stack-rebase` force-push also dismisses it; `/merge-pr-stack` re-posts it.
- **Open deferred answers do not gate Approve.** They are listed in the PR description's
  `## Deferred answers` section, synced before `#skipreview` is posted, so the approval is given on
  a PR that shows them.
- **No merge intent → the run ends here.** No `gh pr merge`, no `merge-async`. "Ready for merge" is
  the deliverable.

## Land — `#automerge` or `merge-async` (only with merge intent)

Run after Approve, no row appended, and only when this invocation expressed merge
intent. It authorizes landing **this PR only**. It never waives a gate, and never authorizes
merging, retargeting or repairing another node. On an ordinary PR the approval is the
`#automerge` comment itself, so step 3 checks every other gate before it and waits for `APPROVED`
after it.

1. **Wait for predecessors.** An ordinary PR based on `master` has none. On a stack member, resolve
   the topology with the `pr-stack` skill (`gh stack view`; `gh pr view <n> --json state,mergedAt`):
   - every predecessor `MERGED` and this PR's base is the trunk → step 2;
   - any still open → **wait**, polling on a long interval (minutes), backgrounded if needed, turn
     kept open. Never merge, fix, rebase or nudge a predecessor. If the session must end, the row is
     ⛔ **`READY, NOT MERGED`**, naming each blocking PR and its state;
   - a predecessor **closed without merging** → ⛔. The stack's shape changed; that is the
     developer's decision.
2. **Re-prove the tip on its new base.** Registered stack: GitHub restacks the PR — never
   hand-retarget; fetch and confirm `baseRefName` is the trunk and `origin/<trunk>..origin/$BRANCH`
   holds only this PR's commits. If GitHub could not restack, repair with `/pr-stack-rebase` single
   mode (never `gh stack sync`). Unregistered chain: `/repoint`. If the tip changed, `/fix-pr`
   and Approve run again on the new `$SHA`.
3. **Re-check the gate**, immediately before merging, on the current `$SHA`: every Approve gate
   line, plus every predecessor `MERGED` and base the trunk; `reviewDecision == APPROVED` and
   `mergeStateStatus == CLEAN` (`UNSTABLE` means a non-required check failed — a fail); `notGreen ==
   []`, optional checks included; no `#automerge` posted and no `merge-async` job started for this
   tip. **Optional checks are not skippable**: a failing or pending non-required check blocks the
   merge exactly as a required one does — never merge because a check "is not required", and never
   rely on `#automerge` or `merge-async` to wait for it.
   - **Ordinary PR** (not in a registered stack) → the `#automerge` comment that Approve already
     posted in place of `#skipreview`. Exactly `#automerge`: never a label, never behind the agent
     prefix (the bot recognises only the bare token): `gh pr comment "$PR" --body '#automerge'`.
     Do not post it on a PR that is already APPROVED; the bot then only adds the `auto pr` label.
   - **Registered stack member** → **`merge-async`**, never `#automerge` or a regular merge: GitHub
     refuses `gh pr merge`, `PUT .../merge` and a bot's merge for a stack PR (`pr-stack` golden rule
     3). Use `/merge-pr-stack` 3e's loop for **this PR only**, with an explicit `commit_title`:

     ```bash
     title=$(gh pr view "$PR" --json title --jq .title)
     U=$(gh api -X PUT "repos/${repo}/pulls/${PR}/merge-async" -f merge_method=squash \
           -f "commit_title=${title}  (#${PR})" --jq .details.uuid)
     while true; do
       s=$(gh api "repos/${repo}/pulls/${PR}/merge-async/${U}" --jq .status 2>/dev/null || true)
       case "$s" in merged) break ;; pending|enqueued) sleep 5 ;;
         *) echo "merge-async did not merge (status=${s:-empty})" >&2; exit 1 ;; esac
     done
     ```

     `pending` and `enqueued` are **not merged**; anything else is ⛔. Never run `/merge-pr-stack`
     itself here — it walks the whole stack.

   Never `gh pr merge` or any other merge API. If the path cannot complete the merge, ⛔ with the
   blocked gate.

4. **Wait for `MERGED`, not "queued".** Poll `gh pr view "$PR" --json state,mergeCommit` until
   `state == MERGED`; ✅ with the merge commit. A refusal or a check flipping while queued re-runs
   `/fix-pr`, Approve and step 3. Afterwards read the successors' restack state **read-only**
   and report any repair they need.
5. **Reconcile the plan page** when the PR description carries a `Plan page:` TODO — the
   profile's plan-source skill (`.agents/profile/tooling.md` § _Plan sources_) carries the
   reconcile procedure. A failed or manual reconcile is
   reported, never a reason to halt: the PR is already merged.

## Report

The skill's summary, headed for the whole run —
`## /yolo — <changeset basename> · #<PR> <merged | ready, not merged (blocked on #N) | ready for merge | halted at row k / at <procedure>>`
— with every `[wf]` row, then one line per post-wrap procedure (`/fix-pr`: its done line; Approve:
`✅ APPROVED · CLEAN / BLOCKED (stack)`; Land: `✅ MERGED <sha> via #automerge / merge-async` /
`⏳ waiting on #N` / `⛔ optional check failing` / `➖ no merge intent`) in place of the single row line.
**Decided without review** is not optional — nobody saw these decisions before they reached
GitHub, so the report is where the developer reviews them. It lists every cleanup, refactor and
split applied (file:line or commit); every code issue fixed in place, before → after, pre-existing
ones separately; every TODO disposition; and **every disagreement / decline / out-of-scope reply
posted by `/fix-pr`**, linked, with what it argued. **Deferred answers** follows it. It has every record the
run wrote, one table for the whole run (`behaviour-modifiers/references/yolo.md` § 4), or the line
_"No deferred answers."_

## Rules

- **Never merge past a failing check, optional ones included**, and land a registered stack member
  only through `merge-async`.
- **Never retrigger, cancel or flakiness-build a check unprompted.** Never `--no-verify`, never
  amend, never `gh stack submit --open`.
