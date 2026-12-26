# /fix-pr — address review comments and failing checks

## Fix PR — address review comments and failing checks

Work a PR toward mergeable, end to end. Two workstreams feed one fix loop:

- **Review threads** — triage each **discussion** (every reply and human reaction, not just the
  opening comment), **signal the verdict on GitHub itself via reactions**, fix what deserves fixing.
- **Checks** — diagnose every failed check; if checks are still running, **poll and start fixing
  failures as they appear** — never idle until the whole run completes.

The procedure's steps live in three files, run in this order:

| Step                     | File                                             |
| ------------------------ | ------------------------------------------------ |
| Step 0, Step 1           | this file                                        |
| Step 2 — collect threads | `.agents/skills/pr/references/fix-pr-threads.md` |
| Step 3 — collect checks  | `.agents/skills/pr/references/fix-pr-checks.md`  |
| Step 4 — triage threads  | `.agents/skills/pr/references/fix-pr-threads.md` |
| Step 5 — the fix loop    | this file                                        |
| Step 6 — exit condition  | `.agents/skills/pr/references/fix-pr-checks.md`  |
| Step 7 — readiness check | this file                                        |

The reactions and replies that Steps 4 and 5 post follow
`.agents/skills/pr/references/fix-pr-threads.md` § _The reaction protocol_.

## Post-wrap — no row, no TODOs

A post-wrap procedure (`pr-lifecycle` skill § _Post-wrap_): it has no `[wf]` row and seeds no
TODO, and it adds nothing to the PR description's `## Workflow` section (Step 0's legacy-row
cleanup is its only edit there). Its state is GitHub's — the
head SHA, its checks, its threads — so a re-run on new threads or failures starts again from
Step 0 and finds what is still open. Done when Step 6's exit condition holds and Step 7 passed:
`<sha> · checks green · <n> threads (<f> fixed, <r> replied)`. Halts, beyond the skill's, are the
summary's **⛔ Needs you**: a flaky or infra check that needs a retrigger (named); the same check
red on a **third** consecutive push; a fix for one failure that keeps causing another; a merged or
closed PR; uncommitted tracked changes unrelated to the fixes. Reacting and replying on threads is
this command's normal work, not a gate.

## Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

With `#cursor-subagent` (or `#composer`), `#glm`, or `#coder` in the request, this command's work is done by the Cursor
agent (`agent -p`), driven by the smallest allowed subagent (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred) — the
the profile's offload skill (`.agents/profile/tooling.md` § _Implementation offload_), stage F (a fresh session), with the
skill's **row consent**. `#composer` uses `COMPOSER_MODEL`; `#glm` uses `glm-5p3-flash`; `#coder` runs on a Coder workspace (`coder-remote` skill) and implies `#glm`. The main agent readies the host (guiding the user through a missing Cursor agent
CLI or login), runs the preflight, briefs the driver, reports a halt — the Cursor agent's ⛔ — in its
end-of-turn summary, and verifies the result. Every step of this procedure still runs; only who types changes. A retrigger and a third push for the same failing check come back as a ⛔ halt; a disagreement reply is posted and reported, as below.
Only on request — never chosen on the agent's own initiative. Every modifier this command honours,
`#yolo` included, is defined once in the `behaviour-modifiers` skill
(`.agents/skills/behaviour-modifiers/SKILL.md`).

## Step 0: Resolve the PR

- Default: the PR of the **current branch**. `$ARGUMENTS` may name a PR number or branch instead.
- ```bash
  repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
  gh pr view <N> --json number,title,url,state,isDraft,baseRefName,headRefName,reviewDecision
  ```
- If the PR is merged or closed, **halt ⛔** — there is nothing to fix; the summary names
  `/follow-up-branch` as the option for acting on post-merge comments.
- If the working tree has uncommitted tracked changes, **halt ⛔** — PR fixes must not be
  entangled with unrelated in-flight work.
- If the PR body's `## Workflow` still carries rows after Wrap (PR, Checks and threads, Approve,
  Land — planned before the rows ended at Wrap), first carry out what an open TODO under them
  still owes outside GitHub's own state — an open `Plan page:` ready publish is made now, per the
  the profile's plan-source skill (`.agents/profile/tooling.md` § _Plan sources_), whose publish procedure applies once `isDraft` is false; manual mode reports the
  advice) — then delete the rows with their TODOs from the body (`pr-lifecycle` skill, step
  contract step 2 _Rows after Wrap_) and say so in the report. The other TODOs (checks, threads,
  readiness, approval) are this command's or `/yolo`'s ordinary work and need no carrying. That
  is the only edit this command makes to the `## Workflow` section.

## Step 1: Stack currency — BEFORE reading any diff or writing any fix

Determine whether this branch is part of a PR stack (the base-tracking order from the `pr-stack`
skill: `gh stack view`, the changeset's `## Stack Context`, or a non-master `baseRefName`).

- **Stack member** → run `/pr-stack-rebase` in **single mode** on this branch now. This is a
  hard gate exactly like `/green`'s: comments and check failures are evaluated against the code,
  and a stale merge-base makes leaked ancestor commits look like this PR's work. Already-current is
  verify-and-publish — cheap, never a skip — and the rebased state is pushed **before** any
  comment or check fix is started, so every fix lands on a published baseline. Never widen into cascade mode from here.
- **Ordinary branch** → make sure the branch is current enough that comments map onto the code
  (`/merge` if the user wants the base merged in; do not do it unprompted).

If the rebase force-pushed, note it in the report — the push restarts CI (fold that run into the
Step 3 loop), and review comments on rewritten lines become "outdated" on GitHub, but they still
get triaged (Step 2).

## Step 5: The fix loop — fix, push, re-check, repeat

Process the queue (agreed comments + change-caused/standards check failures) as one loop:

1. **Fix** the current batch:
   - Fixes only — no drive-by refactors, no scope creep beyond what the comments/failures ask.
   - A comment or failure about behaviour gets a test that pins the fix
     (the profile's test-style rules, `.agents/profile/tooling.md` § _Test style_).
   - the profile's changed-files lint (`.agents/profile/commands.md` § _Lint changed files_) and the affected packages' `type-check` / tests must
     pass locally.
   - **Fix the class, not the instance**, and run `.agents/skills/coding/references/review-bar.md`
     on the fix diff before pushing (§ _Fixing a finding without opening the next one_). The review bot
     re-reviews every push: a sibling path left with the same mistake, or a fix that opens the next
     hole, is the next round's finding.
   - If a fix turns out to be wrong or infeasible mid-implementation, downgrade the verdict:
     reply on the thread explaining what was found (the earlier 👍 must not be left dangling).
2. **Commit and push** per `/update-pr` discipline: only files relevant to the fixes, on the
   current branch, message referencing what was addressed. Never `--no-verify`, never amend.
   Plain `git push` — the only force-push in this command is the one Step 1's rebase already did.
   Batch sensibly: one push per round of fixes, not one per comment — every push restarts CI.
3. **Mark the addressed comments** — for each comment whose fix is now on the remote:
   ```bash
   gh api -X POST repos/$repo/pulls/comments/<databaseId>/reactions -f content='rocket'
   ```
   - Optionally (and when the fix is non-obvious, do) reply on the thread with the commit SHA:
     `Fixed in <short-sha>` (behind the agent prefix, like every reply).
   - **Never resolve human review threads.** Under the standing owner permission, a PR owner may
     resolve a fixed review bot thread after the fix is pushed, verified, replied to and marked 🚀.
     Do not resolve an unfixed or newly questioned thread merely to clear the gate.
   - 🚀 goes only on comments whose fix is actually pushed and verified — a partially-addressed
     comment gets a reply describing what remains, not a rocket.
4. **Re-check** — the push restarted CI. Return to Step 3's poll-and-queue rhythm: fix new
   failures as they appear, and exit the loop only when every check has completed **green** and
   every comment has its verdict acted on. A check classified flaky or infra still leaves the head
   red. It is not an exit: **halt ⛔** naming the check and the retrigger it needs (Step 3),
   never report done past it.

**Convergence guard**: if the same check fails on a **third** consecutive push, stop the loop and
**halt ⛔** — repeated red on the same target means the diagnosis is wrong or the failure is
environmental, and more blind pushes only burn CI. Likewise halt if a fix for one failure keeps
causing another.

## Step 7: Readiness check — before requesting another review

After Step 6's final sweep, and immediately before dispatching an exact-head review, run the
profile's PR-readiness check (`.agents/profile/commands.md` § _PR readiness checks_) with the PR
number. If the profile names none, walk this section's checks by hand.

Require exit 0 on the current ready PR and the pushed head. This checks every commit's package-doc
routing (including hand edits after a wrap), local doc edits, remaining WIP,
exact-head CI completion and review-thread acknowledgements. Quiet resolved threads pass;
later non-owner activity requires a newer owner reply or 🚀 even on a resolved thread. GitHub exposes
`resolvedBy` but no `resolvedAt`, so the check conservatively treats comments, edits and reactions
after the opening comment as potentially post-resolution.
An unresolved thread also passes when the PR owner's latest reply declares a fix in a commit from
this PR and the owner has added the 🚀 reaction. Use `Fixed in <commit SHA>` so the gate can bind
the attestation to this PR; later non-owner activity requires a newer acknowledgement, and a later
reviewer reply requires the latest reply to be the owner's fix declaration. This is the owner's attestation,
not automatic proof that the defect is fixed. The owner may resolve fixed review bot threads under
the standing permission after replying and marking 🚀; human threads remain with their reviewer.
Passing this pre-review gate does not relax the workflow's separate merge-time thread rules.
If the gate fails, keep the review request unsent, fix the named failures and rerun;
any later commit or push invalidates the result. Route doc corrections through the wrap procedure
(`/pr-wrap`'s Post-wrap Mode).

## Report

- The PR, and whether Step 1 rebased (old → new SHA) or verified-current.
- The triage table: every **thread**, its latest substantive human ask, human replies/reactions
  that affected the reading, its verdict, and the reaction/reply posted.
- Every check: final state, classification (change-caused / standards / flaky / infra), and for
  fixed ones the failure → fix mapping.
- Per fix: files touched, test added/updated, and the commit SHA.
- Loop rounds used (pushes) and lint / type-check / test state — flag anything not green
  explicitly.
- **Every disagreement and decline reply posted**, with its thread link and the substance of what
  was argued — these went out under the user's identity without an approval step, so the report is
  where the user learns they exist. Never fold one into a one-line "addressed the comments".
- Items left for the user: out-of-scope routing, questions answered.
- In the skill's summary these go under **Done**; the disagreement, decline and out-of-scope replies
  under **Decided without review**.

## Rules

- **Triage whole threads** — later human activity reopens a resolved, outdated, 🚀'd or
  author-replied thread.
- **Reactions are the protocol**: 👍 before fixing, 🚀 once pushed; never double-react, never 👎,
  never 👍 without fixing or walking it back, never 🚀 an unpushed or partial fix, never resolve a
  human thread; only fixed review bot threads may be owner-resolved under the standing permission.
- **Never wait for the full check run to start fixing**; never one blocking 30-minute poll.
- **Never retrigger, cancel, or flakiness-build a check unprompted.**
- **Done only on a terminal, green head SHA** after the final sweep (Step 6).
- Stack-wide counterpart: `/fix-pr-stack`.
