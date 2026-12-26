# Deferred-work reconciliation of `/green`

## Step 3.5 — Reconcile the Deferred-Work Records, and Write the Outcome into the Changeset

Green is the phase that either clears the debt this changeset planned around or admits it did not.
Both outcomes are recorded, in **two places** — and the changeset is the one that is easy to forget,
because it is also the one that gets deleted at wrap. Load the `deferred-work` skill
(`.agents/skills/deferred-work/SKILL.md`) for the formats.

Both records live in the docs of the package they describe: `<package-dir>/docs/todo/` and
`<package-dir>/docs/code-issues/`, where `<package-dir>` is the directory (`example/example-server`),
not the npm name.

### Step 3.5a — Write what you actually did into the changeset

Every row in this changeset's
`## Prerequisites` tables gets its **Outcome** cell filled — one line, concrete, naming the commit
or the file:line where the work landed:

```markdown
| Item                                                                                   | Verdict     | Disposition               | Outcome                                                                                                                              |
| -------------------------------------------------------------------------------------- | ----------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `example/example-server/docs/todo/2026-08-14-analyzer-fallback.md`                     | ⛔ Blocking | Fixed here — see Scope    | ✅ **Resolved** — fallback deleted in `a1b2c3d`; `analyzer-port.ts:88` now throws. Record deleted                                    |
| `example/example-server/docs/code-issues/oversized-file-pdf-fill-flow-service.md`      | ⛔ Blocking | Restructure prerequisite  | ✅ **Resolved** — 940 → 4 files, max 210 lines (step 0.5, `9e8d7c6`). Record deleted                                                 |
| `example/example-server/docs/code-issues/missing-tests-subasset-processing-service.md` | ⚠ During    | Acceptance tests cover it | ◐ **Partly** — `splitSubassets` now entered by the it tier (12% → 71%); `mergeSubassets` still uncovered. Record updated, stays open |
| `example/example-server/docs/todo/2026-07-02-subasset-revision-guard.md`               | ⚠ During    | Must not widen the window | ➖ **Unchanged** — write stayed inside the existing revision check; no new exposure. Record untouched                                |
```

Do this **before** touching the records, not after: the changeset is where the mapping from _this
changeset_ to _that record_ exists, and it is the only place a reviewer can see the debt was actually
dealt with rather than merely listed at planning time. An Outcome cell left blank at wrap is
indistinguishable from work nobody did.

### Step 3.5b — Then update the records themselves

Three states, and the middle one is the one that gets
skipped:

| What green achieved                                                 | Record action                                                                                                                                                                                                                                                                                                                                                           |
| ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Fully resolved**                                                  | **`git rm` the file** in the commit that fixes it; the commit message says what closed it and, for a code issue, the new measurement. Git keeps the history; there is no `Resolved` status                                                                                                                                                                              |
| **Partly addressed**                                                | the record **stays open** and is _updated_: a `Measurement history` row with the improved numbers (or, for a TODO, a `**Progress:**` line), and _What is left_ / _What would close it_ narrowed to the remainder. Say which PR moved it. A partial fix whose file is deleted is worse than no fix recorded at all — the next planner's Step 2b never sees the remainder |
| **Untouched** (a ⚠ during / — unrelated verdict, or a fix deferred) | leave the record alone. It is already correct, and rewriting it to say "considered again" is churn                                                                                                                                                                                                                                                                      |

### Step 3.5c — Then account for anything the changeset planned and did not deliver

The bar is high, and
it is the point of this step:

> **The goal of this changeset is the full scope its PRD and changeset planned.** A TODO file is not
> a scope-reduction lever, not a way to end a long session tidily, and not somewhere to park the part
> that turned out to be hard.

Before writing one for **planned** scope, all four must hold — and if any fails, go back and finish
the work:

1. **Impossible now, not merely expensive** — and you can name the thing that makes it impossible.
2. **Every route around it is wrong** — you named the alternatives and each is _incorrect_, not just
   inconvenient.
3. **The developer consented** — through the skill's planned-scope halt, with the blocker and the
   refuted alternatives; their answer is quoted in the TODO file. A blanket invocation is not that
   answer. An unconsented deferral of planned scope is a silent scope cut.
4. **What remains still ships something coherent.** A half-wired feature is broken, not deferred —
   finish it or halt.

Legitimate: an unpublished `@wix/ambassador-*` type, an unregistered permission scope, another team's
endpoint, a proto not yet republished, a predecessor stack PR still stubbed, a decision the developer
postponed, or work that could only proceed by breaking a repo boundary (a fallback, a
test-environment branch, implementing a symbol another node owns).

**Not** legitimate: it is hard; it is slow; the tests are flaky; the file is enormous; the session is
running long; "we can follow up".

Work the changeset **never planned** is a different thing — a `**Category:** Future enhancement`
entry, welcome and needing no consent.

Each deferral is **one new file**, `<package-dir>/docs/todo/YYYY-MM-DD-<slug>.md`, never an append to an existing
one. It must state _why it could not be done_, _what was done instead_ (with `file:line` for every
`TODO`/`FIXME` marker the implementation left), and _when it becomes possible_ — that last line is
what `/fix-pr-stack` reads. Then name the file in the changeset row it explains (path in backticks,
not a link), and say so in the summary with a visual indicator. **Silence is not deferral.**

### Step 3.5d — Report it

The green summary states, per prerequisite: resolved / partly / unchanged /
deferred, and names every record file touched. `/pr-wrap` re-checks this and `/wrap-context-docs`
acts on it — both read the Outcome column, so a gap here surfaces there rather than being lost.
