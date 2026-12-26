## Post-wrap — procedures, not rows

Once the Wrap row is ✅ the rows are done and the PR is open and ready. What happens after that is
implicit in having a PR, so it is never planned as a row and never carries a TODO — not in the
changeset, not in the wrap commit, not in the PR description. Each procedure reads its state from
GitHub (the head SHA, its checks, its threads, the comments already posted), so a re-run picks up
where the last one stopped without a checkbox to tell it:

| Procedure                                                                      | Run with  | When                                                                           |
| ------------------------------------------------------------------------------ | --------- | ------------------------------------------------------------------------------ |
| Checks and threads — fix until green on the head SHA, then the readiness check | `/fix-pr` | whenever checks fail or threads arrive; `/next` runs it once every row is done |
| Approve — `#skipreview` once every gate holds                                  | `/yolo`   | every `/yolo` run, after `/fix-pr`                                             |
| Land — wait for stack predecessors, then `#automerge` or `merge-async`         | `/yolo`   | only with `#automerge` in that invocation                                      |

A post-wrap halt has no row to write ⛔ into: it is the summary's **⛔ Needs you**, and the
developer answers by invoking the procedure again with their decision. Approve and Land act on
GitHub on the developer's behalf, so they come from the invocation, never from a changeset line
(`.agents/commands/yolo.md`).

## Runners

- **`/next`** runs exactly one step: the first row that is not ✅ or ➖, with that row's
  `Run with` command and tags. It is the same as invoking that command by hand. Once every row is
  done it runs `/fix-pr`, the post-wrap step. Procedure: § _/next — run one row_ below.
- **`/yolo`** runs the rows in order until every row is ✅ or ➖, or one halts. It then runs the
  post-wrap procedures: `/fix-pr`, **Approve** (`#skipreview`), and with `#automerge` in the
  invocation **Land**. It implies `#yolo` for the whole run. Procedure:
  `.agents/skills/pr-lifecycle/references/yolo-runner.md` and
  `.agents/skills/pr-lifecycle/references/yolo-approve-land.md`.

Both grep the rows fresh before every step, so a developer edit between steps is honoured.

## /next — run one row

`/next` is the same as invoking the next row's command by hand — the runner above. This section
adds only how the row is picked. Arguments arrive as `$ARGUMENTS`.

1. **Resolve the changeset and grep its rows** (`.agents/skills/pr-lifecycle/SKILL.md` § _Step contract_, steps 1–2). After the wrap, read
   them from the PR body, or from the wrap commit's message until a PR exists, as step 1 _After the
   wrap_ says. None or more than one changeset, and no wrapped PR for the branch → end the turn
   naming the candidates.
2. **Take the next row** — the skill's next-row grep (first ⬜, ⏳ or ⛔).
   - ⬜ or ⏳ → run it; a ⏳ row resumes at its first open TODO.
   - ⛔ → run it only when this invocation carries the developer's answer to that halt (in
     `$ARGUMENTS` or the conversation). Otherwise do nothing and end the turn reporting the halt:
     its **Result** and the options it lists.
   - Every row ✅ or ➖ → the rows are done; run the post-wrap step, `/fix-pr`, end to end
     (§ _Post-wrap_ above). It has no row and `/next` writes none. Approve and Land
     are `/yolo`'s alone.
3. **Run the row's command by following that command's file end to end**, with the
   row's tags plus any tags in this invocation (`/next #composer` adds `#composer` to the row's
   own). The command closes its row and ends with its own summary; `/next` adds nothing to it.

`/next` runs one row, never two. When a command owns several consecutive rows (`/plan-red` owns
Plan and Red), the command's own file decides whether it closes them in one run.

### /next rules

- Never edit the rows yourself beyond what the row's command does.
- `#skipreview` and `#automerge` are never posted by `/next`.
