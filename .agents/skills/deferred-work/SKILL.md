---
name: deferred-work
description: >-
  The file-per-item records this repo keeps for work it did NOT do and decisions nobody reviewed — changeset TODOs and code issues in the docs of the package they describe (`<package>/docs/todo/`, `<package>/docs/code-issues/`), and deferred answers, the questions a `#yolo` run decided instead of asking (`docs/<area>/deferred-answers/` for Product, `<package>/docs/deferred-answers/` for Technical). Defines when deferring is legitimate at all (the bar is high: the goal of a changeset is its full planned scope), the record formats, how planning cross-checks both as changeset prerequisites, the restructure-before-green contract, and how records are closed. Use when planning a changeset or a PR stack, when something cannot be finished, when persisting `/analyze-code-issues` output, when a `#yolo` run would have asked a question, or when landing a stack.
---

# Deferred Work — TODOs, Code Issues and Deferred Answers

Three records, one file per item, all read as often as they are written, and all **in the docs of
what they describe** — so a record travels with the code it is about, and someone reading a
package finds its open debt without knowing this skill exists.

```
<package>/docs/                       ← e.g. example/example-server/docs/
├── code-issues/                      ← THE RECORD: analyzer findings, one file per issue
│   └── <category>-<file-slug>[-<symbol>].md
├── todo/                             ← THE RECORD: deferred work, one file per item
│   └── YYYY-MM-DD-<slug>.md
└── deferred-answers/                 ← THE RECORD: a Technical question #yolo decided, one per file
    └── YYYY-MM-DD-<slug>.md

docs/<area>/deferred-answers/         ← THE RECORD: a Product question #yolo decided, one per file
└── YYYY-MM-DD-<slug>.md

.agents/skills/deferred-work/         ← the rules, not the records
├── SKILL.md                          ← you are here: the bar and the paths
└── references/
    ├── record-conventions.md         ← ownership, no index, naming, lifecycle, what a record is not
    ├── rules.md                      ← the rules every write to a record follows
    ├── todo-record.md                ← TODO file format, categories, lifecycle
    ├── code-issue-record.md          ← code-issue file format, identity, reconciliation
    ├── deferred-answer-record.md     ← deferred-answer file format, Product vs Technical, review
    └── planning-cross-check.md       ← Step 2b: verdicts, right-sizing, restructure prerequisite
```

`<package>` is the package's **directory**, not its npm name: a record for `@wix/example-server`
lives at `example/example-server/docs/code-issues/`. Shell snippets throughout use
`PKG=<the package directory>`, so the two record directories are `$PKG/docs/todo/` and
`$PKG/docs/code-issues/`.

| Record              | Path                                                                                 | One file is                                                                                                                        | Written by                                                           | Read by                                                       |
| ------------------- | ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------- | ------------------------------------------------------------- |
| **Changeset TODO**  | `$PKG/docs/todo/`                                                                    | one thing a changeset planned or discovered and **could not** finish                                                               | `/green`, `/plan-red`, `/plan-pr-stack`, `/pr-wrap`, `/fix-pr-stack` | planning Step 2b, `/fix-pr-stack` Wave 1, `/pr-wrap` step 7.6 |
| **Code issue**      | `$PKG/docs/code-issues/`                                                             | one analyzer finding against one symbol or file                                                                                    | `/analyze-code-issues`                                               | Step 2b, `/code-restructuring` step 1.5                       |
| **Deferred answer** | `$PKG/docs/deferred-answers/` (Technical), `docs/<area>/deferred-answers/` (Product) | one question a `#yolo` run decided instead of asking: the options, the asker's pick, the supervisor's review, what was built on it | any command under `#yolo` (`behaviour-modifiers` skill)              | the developer, Step 2b, the summary and PR body               |

## The rule that comes before every format

**A changeset's goal is the full scope that was planned.** The PRD and the changeset are the
contract. A TODO file is not a scope-reduction lever, not a way to end a session tidily, and not
somewhere to park the part that turned out to be hard.

Before writing a TODO for **planned** scope, the deferral must pass **all four**:

1. **It is impossible now, not merely expensive.** Name the thing that makes it impossible. If the
   sentence you write is "this would take a while", it fails.
2. **Every route around it is wrong.** Name the two or three ways you could proceed and say why each
   is _incorrect_ rather than inconvenient.
3. **The developer consented.** You asked, in this session, and they agreed to defer. Record their
   words. An unconsented deferral of planned scope is a silent scope cut, which is the failure this
   record exists to make impossible.
4. **The remaining scope still ships something coherent.** A changeset whose deferral leaves a
   half-wired feature is not deferred, it is broken — finish it or stop and ask.

Legitimate blockers, concretely:

- an external dependency that does not exist yet — an unpublished `@wix/ambassador-*` type, an
  unregistered permission scope, another team's endpoint, a proto not yet republished;
- a decision only the developer can make, which they were asked for and postponed;
- a predecessor PR in the same stack that is still a stub (the stack's own sequencing);
- work that would require breaking a boundary this repo enforces — implementing a symbol another
  stack node owns, adding a fallback, adding a test-environment branch to production code;
- infrastructure that does not exist — a missing coverage tier, an unbuilt harness, a toolchain gap.

**A finding is not a TODO.** An oversized file, an untested complex function, dead code, a type
escape: these are analyzer findings and live in `$PKG/docs/code-issues/`, written by
`/analyze-code-issues`. Never file one as a `docs/todo/` entry, and never invent a TODO category
("Deferred split") to hold it.

**Not** legitimate, and this list is the whole point of the section: it is hard; it is slow; the
tests are flaky; the file is enormous; the session is running long; it is polish; "we can do it in a
follow-up". Those are descriptions of the work, not obstacles to it.

> A deferral of something the changeset never planned is not a deferral at all — it is a
> **future enhancement**, and those are welcome. Write them freely with
> `**Category:** Future enhancement`; rules 1–4 govern _planned scope_ only.

## Reading both records at planning time

Planning reads these **after** the code analysis, once you know which files and modules the change
touches, and **before** the changeset is written. Discovering an item during `/green` is late: by
then the only choices are to work around it, silently make it worse, or stop.

**[`references/planning-cross-check.md`](references/planning-cross-check.md)** is that step — the
scan commands, the verdict table (⛔ blocking / ⚠ during / ℹ answered / — unrelated), how to
right-size each fix, the **restructure prerequisite** contract that `/green` executes before any
implementation, and what to do when a restructure spans a whole PR stack.

It also covers the **other** source of a restructure prerequisite: not a record at all, but the
planner noticing that the structure as it stands would make this change harder or riskier —
**softening the ground**. That one is _suggested to the developer and never decided_, must be
justified by a named difficulty in this change rather than by tidiness, and if declined gets filed
(a code issue if measurable, else a `Future enhancement` TODO) so it is not re-proposed as new next
session. On a stack (`/plan-pr-stack`), an **approved** ground-softening or shared-code fix is a
**stack node** — never a PR this command opened that is not in the stack.

## Branches

Read and run the reference for the record or step in hand:

| When                                                                             | Read and run                                                         |
| -------------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| Writing or closing a TODO                                                        | `.agents/skills/deferred-work/references/todo-record.md`             |
| Writing or reconciling a code issue                                              | `.agents/skills/deferred-work/references/code-issue-record.md`       |
| Writing or reviewing a deferred answer (Product vs Technical, supervisor review) | `.agents/skills/deferred-work/references/deferred-answer-record.md`  |
| Planning Step 2b: verdicts, right-sizing, the restructure prerequisite           | `.agents/skills/deferred-work/references/planning-cross-check.md`    |
| Ownership, indexes, naming, lifecycle, what a record is not                      | `.agents/skills/deferred-work/references/record-conventions.md`      |
| Any write to a record: the rules                                                 | `.agents/skills/deferred-work/references/rules.md`                   |
| Putting the open deferred answers to the developer (`/review-deferred-answers`)  | `.agents/skills/deferred-work/references/review-deferred-answers.md` |

## Related

**Commands**: `/yolo`, `/yolo-pr-stack`, `/review-deferred-answers`, `/plan-red`, `/plan-pr-stack`, `/green`, `/pr-wrap`, `/fix-pr-stack`, `/add-to-pr-stack`,
`/merge-pr-stack`,
`/analyze-code-issues`, `/wrap-context-docs`, `/tech-backlog`
**Skills**: [`behaviour-modifiers`](../behaviour-modifiers/SKILL.md) (`#yolo`), [`analyze-code-issues`](../analyze-code-issues/SKILL.md),
[`code-restructuring`](../code-restructuring/SKILL.md), [`pr-stack`](../pr-stack/SKILL.md),
[`planning`](../planning/SKILL.md)
**References**: [`planning-phase.md`](../planning/references/planning-phase.md) Step 2b,
[`pr-lifecycle/references/changeset.md`](../pr-lifecycle/references/changeset.md) §2.5,
[`pr-lifecycle/references/restructure.md`](../pr-lifecycle/references/restructure.md)
