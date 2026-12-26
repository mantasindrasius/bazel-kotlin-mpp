# Steps 5–6 — run targeting and write the targeting note

## 5. Run targeting

```bash
<the profile's code-analysis tool> report   # the profile names it: .agents/profile/tooling.md § Code analysis; with None, analyze by hand per the skill's method
code-analysis issues --path <pkg-dir> \
  --coverage-dir coverage-unit \
  --coverage-dir coverage-it \
  --coverage-dir coverage-component \
  --coverage-dir coverage-e2e
code-analysis hot-files --path <pkg-dir> --top 20
code-analysis types --path <pkg-dir>    # type-escape density; add --no-typecheck to skip mypy
```

Pass every copied tier directory, and run from the package directory — `--coverage-dir` is
resolved against the current directory, not against `--path`. Omit a flag only when that tier does
not exist on the package. `issues` already includes the dead / missing-tests / test-only sections.
A function is covered if **any** run entered it. Use the dedicated command when you only want that
classification:

```bash
code-analysis dead-code --path <pkg-dir> \
  --coverage-dir coverage-unit \
  --coverage-dir coverage-it \
  --coverage-dir coverage-component \
  --coverage-dir coverage-e2e
```

`types` needs no coverage run. Its **authoritative** half type-checks the target with mypy, which
is the slow part and only applies to Python — so `--no-typecheck` gives the syntactic census alone
in milliseconds. It also accepts `--fail-on-violations` to exit non-zero, which is opt-in: the
report is advisory by default like every other metric in this skill.

## 5b. Judged category: non-fluent tests

The one category no tool computes. Score test suites against the fixed rubric in
[`testing/references/fluent-style.md`](../../testing/references/fluent-style.md) § _The score_ — ten
yes/no checks per test, suite score = the mean — after loading the
[`fluent-tests`](../../fluent-tests/SKILL.md) skill for what each check means in the suite's framework.

**Scope is the test files you were asked about, not the package.** Scoring by reading is expensive,
so it runs over: the test files a PR touched when invoked from `/pr-wrap` or `/validate-tests` (they
hand you the list, and for a pre-existing file only the tests the PR did **not** write count); the
files a planner names at Step 2b; every test file under `--path` only when the developer asks for a
package-wide measurement. Say which in the targeting note.

A suite scoring **below 7** is a `non-fluent-tests` finding against the file — and a test file of
**≥ 1000 lines** scoring **below 8** is one too, with `**Priority:** 1 — oversized, <n> lines`. List
the Priority 1 records first in the targeting note. Record one per suite, never per test. The per-test score table **is** the record's `Verified by hand` section — a judged
score without its rows cannot be re-checked by the next run.

## 6. Produce a targeting note

Summarize for the developer:

- Top CRAP functions (TypeScript, Rust and Python) — complex **and** untested
- Lowest-coverage files
- Highest git churn files
- **Large source files** — ≥ 500 lines too large for production code, ≥ 1000 for test files; 300–499 ok (reduce when possible); < 300 great
- **Authored type escapes** — every one is a finding; the threshold is 0
- **Dead code** — unused in production and not referenced by tests. Delete candidate. Confirm with
  find-references before removing, and check other packages when the symbol is **exported**.
- **Missing tests** — referenced from production, not entered by **any** of unit / it / component /
  e2e. Add tests; do **not** delete. A single coverage run is not enough — the report says how
  many runs were merged.
- **Test-only** — imported by tests, not by production. Public API, test helper, or unused
  production. Check consumers before deleting.
- **Non-fluent suites** (5b, when in scope) — suite score, test count, most-failed checks. A
  migration candidate (`.agents/skills/testing/references/fluent-style.md` § _Migrating a suite_), never a delete
- **Intersection**: high CRAP ∩ hot files = best restructuring candidates
- **Large ∩ hot**: too-large files (500 production / 1000 test) ∩ hot files = split-first candidates when churn and size align
- **Escapes ∩ hot**: files with the highest escape **density** ∩ hot files = the code most likely to
  break silently while it is being changed, since the type system is not holding it. Use the
  per-100-line rate here, not the raw count — a large file always wins on count

Reported only — no CI gate. File-length thresholds match [`/analyze-clean-code`](../../coding/references/analyze-clean-code.md#source-file-length).

## Reading a type-escape report

Two numbers, and the gap between them is often the real finding.

- **Authored** escapes are what someone wrote and can delete in that file — `any` / `Any`,
  `as any`, `cast(Any, …)`, `# type: ignore`, `@ts-expect-error`, a bare `dict`, `dyn Any`,
  `unsafe`, `transmute`. **Threshold 0**: every one is a finding.
- **Leaked** escapes are `Any` reaching the code from a dependency that ships no type information.
  Counted and attributed to the responsible dependency, but **not** held to the threshold — the
  remedy is a stub package, not an edit to the file that reports it.

**Count and density are separate metrics.** The table is ordered by count, because that is what the
zero threshold measures. The `per 100 lines` column is the density metric: it answers how
concentrated the escapes are rather than how many there are, and it is the one to intersect with
churn. Attribution of leaked `Any` is incomplete by nature — mypy only names a dependency it
reports an import error for, so one that ships no `py.typed` without erroring counts toward the
total without being named.

**"Not measured" is not "clean".** Only Python has an authoritative pass, and it needs a synced
venv and a `pyproject.toml` at or above the target. When it cannot run, the report says so rather
than reporting zero leaked escapes — read that as _unknown_, and do not conclude the package is
well typed from the authored count alone.

**Annotation coverage is not precision.** A package can report ~100% of annotation slots filled
while the type checker still calls 14% of its expressions `Any`, because `Any` leaking in from an
untyped dependency is invisible to a syntactic pass. The report names that divergence when it is
material; when it does, trust the type checker and treat the annotation figure as the flattering
one. Rust's escape signal is the weakest of the three by design — it counts type erasure and
soundness escapes only.
