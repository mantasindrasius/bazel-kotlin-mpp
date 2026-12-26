# Migration plans — the wrap score

What `/pr-wrap` step 7.4 does for a changeset planned under a migration plan
(`.agents/skills/planning/references/migration-plan.md`).

## The wrap score

`/pr-wrap` scores every changeset that has a `**Migration**` line, before it reconciles the
deferred-work records (`/pr-wrap` step 7.4). It reads the plan's _Compliance_ section and the PR's
diff against the merge base, and gives **one** outcome:

| Outcome          | Means                                                                               | What the wrap does                                                                                                                                                                                      |
| ---------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ⛔ **Against**   | the diff moves against a compliance rule                                            | Fix it in place, like a code issue this PR added, then score again. If it cannot be fixed in two attempts, halt the Wrap row ⛔                                                                         |
| ⬆️ **Advanced**  | the planned step (or another step in budget) is done, and nothing is against        | At this step, mark the step ✅ with this PR's number in the plan file (a micro-step has no status), and update the plan's _Measures_ and any map row, compliance rule or step the work showed was wrong |
| ➖ **Held**      | advance level: no step, nothing against, and no step was in reach within the budget | Write why there was no step in reach                                                                                                                                                                    |
| ⚠️ **Missed**    | advance level: no step, nothing against, but a step was in reach within the budget  | Write a `Missed migration step` TODO (`deferred-work/references/todo-record.md`), then let step 7.6 decide it                                                                                           |
| ✅ **Compliant** | hold level: nothing against                                                         | Write the rules checked                                                                                                                                                                                 |

The hold level has no budget, so its only outcomes are ⛔ Against and ✅ Compliant. Advanced, Held
and Missed are for the advance level only.

**Against comes first.** A PR that took a step and also moved against the plan is ⛔ until the
against part is fixed.

**The wrap owns the plan-file updates.** Until the wrap, the PR body's `## Migration` section is
the only migration tracking for the PR — the plan file is not edited while the work runs. Step 7.4
is the point where the plan is brought up to date with what the PR did: the step marked ✅ with the
PR number (⬆️ Advanced), the _Measures_ that moved, and any map row, compliance rule or step the
work showed was wrong. A PR whose only migration act was such a plan correction records it as its
`## Migration` content, with the outcome ✅ Compliant and the correction named — and it reaches
step 7.4 even when its changeset has no `**Migration**` header line, because the diff touches the
plan file.

**The wrap makes the PR traceable.** The PR body must carry the `## Migration` section with the
`#<name>` text, at every level — a PR without the section, or with a section that omits the tag,
is invisible to the back-trace search below. When either is missing (planned before the claim
rule, a plan-file edit with no claim), the wrap writes or completes it now, from this step's
outcome, instead of letting the PR merge untraceable.

**Evidence for each outcome:** the compliance rules checked, with the command or guard test that
checked them; the step id; for Held, the steps in reach and why each was above the budget or not
in reach; for Missed, the step and the TODO path.

Write the outcome and its evidence into the changeset's `### Score`, and check that
`### Decisions` still says what the branch did — a row the code no longer matches is corrected,
with `— changed at wrap: <reason>`. Then report the score in the summary under **Decided without
review**, and in the PR body:

The score replaces the claim line, and keeps the files list for the PRs still open:

```markdown
## Migration

`#mh-deep-modules` · advance · budget M — ⬆️ **Advanced**: D1.5 done (plan marked ✅ in this PR) — moves `jobs/job_cost.py` → `credits/`
Compliance C1–C8: ✅ none against (new import edges: `git diff … | grep …` — 2, both allowed)
```

The `#<name>` text in PR bodies is how to find every PR of a migration:
`gh pr list --state all --search '"#mh-deep-modules" in:body'`.

## Missed steps go to the sweep

A ⚠️ Missed outcome writes one TODO record per missed step, `**Category:** Missed migration step`,
with the tag in its `**Source:**` line and the plan step id in _What is left_. It needs no consent:
it records an opportunity, not a cut of planned scope.

- **In a stack** (`/yolo-pr-stack`), the **sweep node** collects every `Missed migration step` TODO
  that the stack added and does the steps (`.agents/skills/pr-stack/references/yolo-sweep.md` § _The sweep node_). These TODOs do
  not go to the TODO gate unless the sweep cannot do the step.
- **In a single PR**, step 7.6 decides the TODO like any other. The next planner with the tag
  takes it first (_Choosing the step_, item 1).
