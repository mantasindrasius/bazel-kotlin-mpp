# Self-Review at the Codebot Bar

Review this PR's diff the way Codebot (`codebot-review[bot]`) will, and fix what it would report
**before** the PR goes up for review. Every Codebot round costs a push, a CI run and a re-review.
In the review loop this bar was distilled from, 42 % of its findings arrive after the first round, mostly because a fix opened the next
hole on the same surface. Run by `/pr-wrap` step 5.5 and, on a fix diff, by `/fix-pr` step 5.

Codebot's own prompts live in `wix-private/codebot`,
`packages/codebot-review-engine/src/prompts/` and `src/reviewers/`. The repo-side guidance it reads
is the root `REVIEW.md` (what not to report) and `RISK.md` (risk-level corrections).

## The bar — what counts as a finding

Report and fix an issue only when **all** of these hold. This is Codebot's own filter:

1. This PR introduced it — not pre-existing code the diff only passes through.
2. It is one discrete, actionable defect, and the author would fix it if told.
3. The affected code is **named**, not guessed: "this may break X" is not a finding until the
   caller that breaks is found.
4. It is not an intentional change recorded as a decision: the changeset's
   `## Decisions & Trade-offs` or migration `### Decisions` (the PR body's `## Decisions` after the
   wrap), or a `docs/todo/` or `deferred-answers/` record.

Severity, as Codebot assigns it:

- **P0** — a primary workflow breaks, data is lost, money is wrong, security is weaker, success is
  reported on failure, deployment breaks, or **the change does not do what it is for**: the new
  path is not wired, or the new tests do not reach the code they claim to test.
- **P1** — wrong behaviour users or callers will realistically hit; a failure hidden in a secondary
  path; a default that silently picks the wrong environment, endpoint or mode; duplicated logic
  likely to drift; a misleading API, doc or test.
- **P2** — a rare edge case with small impact; a concrete inconsistency; a test or doc gap.

Codebot does **not** report style, formatting, preference, or anything CI already catches
(compile, type, import, lint errors). Neither does this review — those belong to steps 5 and 7.

## Procedure

1. List the changed files and the diff against the PR's base
   (`.agents/skills/coding/references/changed-files.md` § _Identify the changed files_; on a stack
   branch, only after the rebase gate).
2. For each changed file, walk the classes below that apply to it. They are ordered by how often
   the reviewer raised them across one large repository (528 findings, 2026-11-27 → 30).
3. For each class, **search the whole surface, not only the changed hunk**: every caller, sibling
   entry point, test double and parallel implementation of what the diff changed.
4. Fix every P0/P1/P2 hit in code, with a test that pins any behaviour fix. A hit the PR must not
   fix (another stack node owns it, or the developer decided against it) gets its decision
   recorded where `REVIEW.md` tells Codebot to look — never a silent skip.
5. Re-run the classes on the diff your fixes produced. A fix is new code and gets the same bar.

## Defect classes and the self-check for each

| #   | Class                                                               | Self-check on the diff                                                                                                                                                                                                                                                                                                                                                    |
| --- | ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | **Boundary input** (parsers, env vars, settings, proto/JSON fields) | One bad-input case each: empty, malformed, oversized, too deep, wrong case or Unicode, trailing data. Each is rejected with a clear error, not coerced                                                                                                                                                                                                                    |
| 2   | **Change not wired through every path** — most P0s                  | Grep every caller, start path, sibling entry point, test double and fallback branch of each new field, flag or option. One test reaches the new behaviour from the **real** entry point                                                                                                                                                                                   |
| 3   | **UI state and async**                                              | For each new state, cache or effect: what happens on a conversation, run or page switch, and on a response that arrives late? Keys carry their scope; effects cancel on change                                                                                                                                                                                            |
| 4   | **Domain rule or calculation** (counts, estimates, matches)         | Name each input the rule ignores; add a test where that input changes the answer                                                                                                                                                                                                                                                                                          |
| 5   | **Race, atomicity, idempotency**                                    | Each read-then-write and "already exists" check: what do two pods or two retries do at once? The write is conditional or locked; only the winning transition reports                                                                                                                                                                                                      |
| 6   | **Security, privacy, tenancy**                                      | New log lines, telemetry fields, URLs and query strings carry no user or model data; new queries filter by tenant; secrets come from a master-only source                                                                                                                                                                                                                 |
| 7   | **Scope, identity, filter keys**                                    | Each new map, dedupe or cache key lists every dimension it must carry (tenant, pool, class, turn, run)                                                                                                                                                                                                                                                                    |
| 8   | **Docs stale against the code**                                     | Grep the package `docs/`, `AGENTS.md`, README and the changeset for every symbol, count, path and behaviour the diff changed                                                                                                                                                                                                                                              |
| 9   | **Error swallowed or mis-mapped**                                   | Each new `except`/`catch` and refusal: the caller sees a failure status, and the log keeps the cause                                                                                                                                                                                                                                                                      |
| 10  | **Build, packaging, Nx inputs, images**                             | A new cross-package import or dependency is in the Dockerfile `COPY` lines, the staging scripts, the Nx `inputs` and the lockfiles                                                                                                                                                                                                                                        |
| 11  | **State transitions**                                               | Draw the table for each new status or flag, including disable, re-enable and zero-rows; test each edge                                                                                                                                                                                                                                                                    |
| 12  | **Lifecycle and bounds**                                            | Each new task, loop, thread, queue or temp dir has a stop, a cancel and a cleanup on success **and** failure, and a bound                                                                                                                                                                                                                                                 |
| 13  | **Links and conflict markers**                                      | For moved or changed `.md`, run the profile's docs-link check (`.agents/profile/commands.md` § _PR readiness checks_) for each area touched (and the profile's agents-shape check (`.agents/profile/commands.md` § _Agents shape check_) for `.agents/`); open every relative link and § pointer in the changed lines that no checker covers; grep the diff for `<<<<<<<` |
| 14  | **Skill or process text** (`.agents/`)                              | Grep the other skills and commands that restate each changed rule; they say the same thing                                                                                                                                                                                                                                                                                |
| 15  | **Stored data compatibility**                                       | Each changed persisted shape or identity hash: an old stored row still reads back the same                                                                                                                                                                                                                                                                                |
| 16  | **Parallel implementations drift** (TS ↔ Python, client ↔ server)   | Change both, and run the shared fixtures against both                                                                                                                                                                                                                                                                                                                     |

## Fixing a finding without opening the next one

- **Fix the class, not the instance.** When a check hits one path, search for the same mistake in
  every sibling path (class 2's grep) and fix them together. Codebot reports each sibling in a later
  round otherwise.
- **Close the hole, do not move it.** For a race or a state bug, write the failing interleaving as a
  test first, then the fix. A third finding on the same surface means the design is wrong, not the
  last patch — redesign that surface, or halt per the caller's rules.
- **Check what the fix trades away.** A fix that moves data (query string → header, cache → store)
  or adds a lock changes another property; name it in the commit and the PR body.

## Output

```markdown
### Codebot-bar self-review

| Class    | Hits | Fixed | Recorded instead (where) |
| -------- | ---- | ----- | ------------------------ |
| 2 Wiring | 1    | 1     | —                        |
```

State "no hits" explicitly when the table is empty. List every recorded-instead item under
**Decided without review** in the caller's summary.
