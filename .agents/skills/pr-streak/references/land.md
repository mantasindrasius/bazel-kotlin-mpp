# `/merge-pr-streak` — prepare and land every unit of a streak

## Merge PR Streak — each stack bottom-up, each one-off PR on its own

Land every open PR of a streak. A streak is several independent units (`pr-streak` § _Landing_), so
this command is a loop over units, each landed by the command that already lands that kind of unit:

| Unit        | Prepare                                                    | Land                                                                                              |
| ----------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| a stack     | `/fix-pr-stack` (`.agents/commands/fix-pr-stack.md`)       | `/merge-pr-stack` (`.agents/commands/merge-pr-stack.md`) — bottom-up, `merge-async`               |
| a one-off   | `/fix-pr` (`.agents/commands/fix-pr.md`), then `/yolo`'s Approve | `/yolo`'s Land (`pr-lifecycle/references/yolo-approve-land.md` § _Land_) — the `#automerge` comment on an ordinary PR |

Invoking `/merge-pr-streak` **implies `#automerge`** for every PR the Step 0 confirmation lists — the
registry says so (`behaviour-modifiers` § _Commands that imply a modifier_). **Pass it on
explicitly**: every `/fix-pr` and every `/yolo` Approve and Land this command runs on a one-off PR is
run with `#automerge` in its invocation, so after Approve Land merges (the `#automerge` comment)
instead of stopping at ready. It never waives a gate: a red or pending check, optional
ones included, holds that unit.


## Step 0 — preflight: the streak and its units

1. **Find the nodes** — the candidates from `pr-streak` § _Membership — which PRs belong to the
   streak_'s discovery query, open or merged, each checked against its conditions: same repository,
   matching `**Streak**` metadata at the head, a known author. A candidate that fails one is listed
   as **excluded, with the reason**, and is never fixed, approved or merged. The developer's Step 0
   confirmation (item 4) is the fourth condition: it confirms the exact PR numbers.
2. **Group them into units** — the letter in each title (`(#<slug> 6b/9)`), confirmed by the bases
   and `gh stack view` per stack; a PR based on the trunk with nothing based on it is one-off. A
   stacked chain that is not registered stops the command: adopt it first (`gh stack init --base "$TRUNK" <its branches, bottom-up>`, then `gh stack sync` — the adopt path for PRs that already exist, `pr-stack/references/gh-stack.md`; `sync` rebases and pushes, so every branch of the chain must be free) or land it with `/merge` + `/repoint`, the developer's choice.
3. **Order the units by streak order** — the default walk, not a promise: a unit's place is its
   lowest open node number. Units are independent and may land in any order (a halted unit does not
   hold the others), but every merge moves the trunk, so they land **one at a time**.
4. **Show the plan and confirm once** — the exact PR numbers with their authors, the units, the
   excluded candidates and why, the order, the draft PRs that are not
   ready (a draft is never merged: report it and skip its unit, or the rest of its stack above it),
   and anything already merged. This is the one confirmation; `/merge-pr-stack`'s Step 0
   confirmation for each stack is covered by it.

## Per unit, in order

**A stack** — run `/fix-pr-stack` over it, then `/merge-pr-stack` over it, each as written, scoped to
that stack's PRs. Their final reports are kept for the streak report. A halt in one stack stops that
stack only; continue with the next unit and report it.

**A one-off PR** — run `/fix-pr` on it until its checks are green and its threads answered, then
`/yolo`'s Approve and Land, as written for an ordinary PR (no predecessor wait). Wait for `MERGED`.

After each merge, the units still open re-prove their tips on the new trunk inside their own
commands (`/merge-pr-stack`'s restack check; Land step 2 for a one-off) — never by rebasing another
unit's branch from here.

## Reckon once, after the last merge

`/merge-pr-stack` Wave 4 (`pr-stack/references/merge-stack-wave.md` § _Wave 4_) runs per stack inside
its own command. Then, once for the streak: the TODOs every unit added that are still open, in one
table with a **Unit** column, and the disposition the developer chose for each in the fix passes.

## Final report

```
## /merge-pr-streak — #<slug> · <merged | partially merged | halted>
stack a   n1 #31 ✅ <sha> · n5 #35 ✅ · n7 #37 ✅ · n8 #38 ✅
stack b   n2 #32 ✅ · n6 #36 ⛔ `test:it` red on <sha> · n9 #39 ⏸ above n6
one-off   n3 #33 ✅ via #automerge · n4 #34 ✅ via #automerge
```

Then each stack's `/merge-pr-stack` report, each one-off's Land line, every unit left open with what
holds it, and the streak's TODO table.

## Rules

- **Each unit by its own command.** A stack lands only through `/merge-pr-stack` (`merge-async`), a
  one-off PR only through `/yolo`'s Land (the `#automerge` comment). Never `gh pr merge` on a stack member.
- **One unit at a time, in streak order.** Never wait on another unit for anything but the trunk.
- **Never merge past a failing or pending check**, optional ones included, and never a draft.
- **Never rebase, fix or retarget a unit from another unit's run.**
- Never `--no-verify`, never amend, never `#forcemerge`, never `gh stack unstack` without consent.
