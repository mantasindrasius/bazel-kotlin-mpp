# Steps 1–2 — baseline, code issues, dead code

## 1. Establish a green baseline — before touching anything

**First, migrate the suites the restructure will touch.** A test file the plan will change beyond a
mechanical edit (a `use` path, a renamed symbol) — tests that move with the code, tests split along
with a file — is a touched suite. When it is below its fluent bar and within the bound, migrate it
now, against the production code as it is, one test-only commit per suite, and only then take the
baseline below: the migrated suites are the restructure's proof, and from here on the tests change
only mechanically (`.agents/skills/testing/references/fluent-style.md` § _Migrating in Wrap and
refactor PRs_, _In a refactor PR_). Tests that move to another crate are migrated whatever the size
of the file they leave. List each migrated suite in `## Baseline` with its proof block. (Local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`.)

**Pick the test scope first — it is your call, sized to the blast radius of the plan**
([`testing/references/test-scope.md`](../../testing/references/test-scope.md)):

| The plan                                                                                | Scope                                                                                                                                                        |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| A local move — an extracted method, a split file, a rename inside one module            | the tests of the moved files and of their importers, in every tier (e2e and it tests found by name), plus the importers in other packages for a moved export |
| A restructure that reaches most of a package — its core, its public surface, many seams | the target package's whole suite                                                                                                                             |
| A restructure across packages, or of a shared contract                                  | the whole suite of every affected package, or CI's full run on the pushed SHA against the base's green run (`full suite — pending CI @ <sha>`)               |

Write the scope and the reason in `## Baseline`. Step 7 runs the **same** scope. When the apply
turns out to reach further than planned (step 7's importer diff), widen the scope and re-baseline
on the original code before you compare.

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)      # must succeed
<the chosen scope, coverage on> 2>&1 | tee /tmp/baseline.txt # record pass/fail counts per suite
```

Write the numbers down. They are the acceptance criteria for step 7.

**Run the baseline once, with coverage on.** That one run gives the pass/fail counts, the coverage
directories step 1.5 reads, and the evidence for the changeset's `## Verification` that the suites
execute what moves (V2). Do not run coverage again as a separate step.

- **A red baseline is a stop, not a warning.** If the build fails or tests already fail, halt the
  row ⛔ with the failures — the options are to fix it or to scope around it _first_. Restructuring on top of red makes both problems unattributable.
- **One carve-out: running as another changeset's restructure prerequisite.** When this restructure
  is the `## Prerequisites` → _Restructure Prerequisite_ of a feature changeset that has already been
  through `/plan-red`, the branch is red **by design** — those failing tests are the plan. The
  baseline is then _green everywhere except that changeset's own planned red tests_: list them by
  name in `## Baseline` as known-red, and hold every other suite to green. **Anything red that is not
  on that list is still a stop.** After the apply, those tests must still fail **for the same reason**
  — a planned red test that goes green during a behaviour-preserving restructure was broken, or was
  never testing the feature. Halt ⛔ and name the test either way. See the
  [`deferred-work` skill](../../deferred-work/SKILL.md).
- **In a fresh worktree, build first.** Unbuilt workspace dependencies surface as a wall of
  `TS2307: Cannot find module '@acme/…'` that reads exactly like a restructure that broke every
  import. A package-level build (the profile's build command (`.agents/profile/commands.md` § _Build a package_)) resolves them. If you see TS2307
  after a restructure, check whether the same
  errors exist at baseline before believing you caused them.
- **Nx in a worktree caches to the main checkout.** It derives the cache dir from the git _common_
  dir, so another session pruning that cache kills your build with `ENOENT … .nx/cache/terminalOutputs/…`
  — which reads as a broken build, not a cache miss. Isolate with
  `NX_CACHE_DIRECTORY="$PWD/.nx-worktree-cache" NX_DAEMON=false`, and delete the directory afterwards.
- **Redirect long background builds to a file, never through a pipe.** the profile's build command redirected to a file, never through a pipe in
  the background buffers everything until exit, so the log looks empty and the run looks dead.
- **Too slow for the chosen scope?** Narrow it only to a scope the table above still allows, and
  say so in `## Baseline` — never below the moved files, their importers and their consumers.

## 1.5. Run code-issue analysis — before choosing seams

After the green baseline (step 1) and **before** dead-code removal (step 2), run the
[`analyze-code-issues`](../../analyze-code-issues/SKILL.md) skill on the target package:

```bash
the code-analysis tool's build (`.agents/profile/tooling.md` § *Code analysis*)
# coverage dirs: from the step-1 baseline run, not a second run
code-analysis issues --path <target-dir> \
  --coverage-dir <target-dir>/coverage-unit \
  --coverage-dir <target-dir>/coverage-it \
  --coverage-dir <target-dir>/coverage-e2e
```

Put the targeting note (highest CRAP, coverage gaps, hot files, large files, intersections) into the
restructure changeset. It informs which files to split first; it does not replace step 3's
structural analysis.

**Read the package's existing record first.** `/analyze-code-issues` persists one file per verified
finding next to the package's dev docs, so some of this restructure's targets are probably already
written down — with a hand-verification note and a _what would close it_ section that names the seam:

```bash
ls <package-dir>/docs/code-issues/ 2>/dev/null
grep -rl 'Restructure:\*\* required' <package-dir>/docs/code-issues/ | \
  xargs grep -L 'Status:\*\* Resolved'
```

Every open issue marked `Restructure: required` in the target package is a candidate seam, and one
this restructure declines to touch is a decision to state in `## Decisions & Trade-offs` — not an
omission. List the issues this run intends to close in the changeset, and delete them at
step 8 (`git rm`, with the new measurement in the commit message). Findings the analysis turns up that this
restructure will _not_ address get their own issue files, per
[`analyze-code-issues`](../../analyze-code-issues/SKILL.md) step 7.

## 2. Remove dead code first — it is not yours to move

Dead code carried through a restructure costs review attention on both sides of the diff and can
force a deletion into a change that was supposed to preserve behaviour. Find it and remove it as a
**separate step, before the plan**.

```bash
the profile's type-check command (`.agents/profile/commands.md` § *Type check*)   # tsconfig has noUnusedLocals + noUnusedParameters
yarn lint                      # @typescript-eslint/no-unused-vars, module scope
code-analysis dead-code --path <target-dir> \
  --coverage-dir <target-dir>/coverage-unit \
  --coverage-dir <target-dir>/coverage-it \
  --coverage-dir <target-dir>/coverage-e2e
```

The targeting note from step 1.5 already carries the three buckets. **Dead** is a delete candidate;
**missing-tests** is not — those symbols are referenced from production. **Test-only** needs a
consumer check (other packages, package `exports`) before deletion.

**These tools have a blind spot that matters here: they do not see class members.** Neither
`no-unused-vars` nor `noUnusedLocals` flags an unreachable `private` method — they only reach module
scope. So dead code accumulates precisely inside the oversized classes this skill gets pointed at,
and splitting one is what finally exposes it: members become module-scope functions, the linter wakes
up, and a lint failure lands in the middle of your restructure.

`code-analysis dead-code` closes that gap for TypeScript with a `this.X` / `Class.X` reachability
pass. Prefer its **Dead** list over re-deriving the graph by hand. Confirm each dead member with
find-references before deleting — TypeScript `private` is compile-time only, so members are still
enumerable at runtime via `Object.getOwnPropertyNames`; check for reflection over the class before
assuming a private member is unobservable.

- **Record before deleting.** Write what you found and why it is unreachable into the changeset
  (`## Decisions & Trade-offs`), and list each deletion under **Decided without review** — that is
  where the developer reviews it. A whole file to delete that the changeset does not name halts the
  row ⛔ instead.
- **Encode the deletion, do not hand-apply it.** If you are driving a codemod, give it an explicit
  drop list plus a guard that _refuses_ to drop anything still referenced. A deletion that can only
  succeed when the reachability claim holds is worth far more than one you eyeballed.
- Whole-repo unused-export detection (`knip`, `ts-prune`) is not installed here. Adding it needs
  developer consent — see the dependency rule in AGENTS.md. Package-scoped unused detection with a
  coverage join lives in `code-analysis dead-code` instead.
