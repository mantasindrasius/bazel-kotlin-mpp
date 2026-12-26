# Rules, Python forms, and limits

## Rules

- **The changeset comes before the plan.** The plain-language layout is the reviewable artefact; the
  JSONL is its mechanical consequence, written by the Restructure row. Proposing a split only in chat leaves nothing for the next session, and
  nothing for `/wrap-context-docs` to act on.
- **No PRD, and no acceptance tests.** A behaviour-preserving change has nothing new to accept — its
  acceptance criterion is the baseline recorded in step 1. A test written to accept a restructure is
  testing code that was already there.
- **Never put code in a plan.** No `text`, `code`, or `content` field; the parser rejects them. If an
  operation seems to need a snippet, the vocabulary is wrong for what you are trying to do — say so
  rather than working around it.
- **Never declare a new file.** There is no `create_file`. Files come into existence because
  `move_symbol` named a target that did not exist, or `extract_module_to_file` ran.
- **Commit each row's work with its row update, and nothing else.** The Plan row commits the
  changeset and its initial-discovery companion (step 1's test-suite migrations first, one test-only
  commit per suite, then step 2's dead-code removal in its own commit before them) — no `plan.jsonl`
  (local edit — test-style migration in Wrap and refactor PRs: `.agents/profile/local-edits.md`); the Restructure row commits the apply, the hand seams, the resolved
  code-issue records, and no plan. Relevant paths only, never `--no-verify`, never amend. The executor stages
  moves with `git mv`, so check `git diff --cached --stat` before each commit: if you `git mv` files
  into place before the plan runs, **any later commit silently absorbs those renames** — a commit
  meant for one package can land a second package's tree alongside it with no warning.
- **An unsupported operation is a hard error, by design.** Not every operation exists in every
  language — see the coverage table in `references/plan-schema.md` before planning against Rust.
- **Delete the code-issue records this run resolved** (`git rm`, new measurement in the commit message) — and file
  new ones for what it declined to touch. See the `deferred-work` skill.
- **A plan does not outlive its apply.** It lives at `<source-package-dir>/restructure/<changeset-slug>/plan.jsonl`
  only until `restructure apply` has run and the baseline is green again; step 8 deletes it. A
  `plan.jsonl` on a branch that is ready for review, or on `master`, is a leftover — `/pr-wrap` and
  `/wrap-context-docs` refuse to ready a PR that still has one.
- **Verify with the compiler and the suite, not by reading the diff.** `tsc --noEmit` / `cargo check`
  proves it still type-checks; only a package build plus a test run at baseline proves behaviour held.

## Python: forms rope can miss, and what to grep for

`check --deep` predicts _refusals_; it says nothing about a move that exits 0 having done half the
job. After every cross-package `move_file`, `restructure` prints `note: unrewritten reference in …`
for files that still mention the moved module — a **warning, not a refusal**. Read those lines; two of
the forms below cannot be rewritten by any engine, so refusing would block moves that are correct as
far as the tool can act.

| Form                                         | rope                                   | Grep starting point                                                         |
| -------------------------------------------- | -------------------------------------- | --------------------------------------------------------------------------- |
| `from pkg.mod import name`                   | rewritten everywhere                   | —                                                                           |
| `from pkg import mod` at module level        | rewritten                              | —                                                                           |
| `from pkg import mod` deferred in a function | **skipped**                            | `from <pkg> import <mod>` inside a `def`                                    |
| `from . import mod` deferred                 | call site rewritten, import left stale | `from \. import <mod>` inside a `def`                                       |
| `"pkg.mod.attr"` in a string                 | unreachable                            | `"<pkg>.<mod>`                                                              |
| `Path(__file__).parents[N]`                  | unreachable                            | no textual grep — see the Python blind spots the restructure tool documents |

Eleven of fourteen hand fixes in one real split were the same shape: _a module reached through its
package rather than by its own dotted path._

## When this skill is the wrong tool

- The change adds or alters behaviour — restructuring tools preserve it by construction.
- The target language is none of TypeScript, Rust or Python.
- The edit is a one-line rename in a single file, where the plan costs more than the edit.
- **The vocabulary cannot express the split.** No operation moves a class member, and `extract_class`
  refuses statics, `super`, `#private` reads, `this` writes, accessors, and decorated members by name
  — so a file that is one large class of statics is out of reach _by design_. Halt the Plan row ⛔,
  name what the tool can reach instead, and offer the alternatives below, rather than quietly falling
  back to retyping.

Describe the alternative accurately when you offer it. "I would retype it by hand" and "I would
generate it from the AST and diff it against the original" are different risks, and a developer
choosing between them deserves the real one.

## If you restructure by hand anyway

Sometimes the developer weighs the tradeoff and chooses the unreachable target regardless. That is
their call. The engine guarantee is then gone, so replace it with evidence:

- **Derive the moved text mechanically** from the AST — never retype it. A codemod that slices each
  member verbatim and rewrites only the declaration header and `this.` qualifiers keeps every other
  character byte-identical, and stays re-runnable from the pristine original.
- **Analysis is checker-based from line one** — the same rule as step 3, and it matters more here.
  Build a `ts.createProgram` and ask `checker.getSymbolAtLocation`; never match identifiers textually. Textual matching cannot tell a
  top-level import from a local that shadows it (`const PDFDocument = (await import('pdfkit')).default`)
  nor a type-property named `join` from `path.join` — and it gets both wrong silently, so the damage
  shows up much later as unused-import lint errors and missing imports. Retrofitting the checker means
  redoing the analysis and regenerating everything; starting with it costs about twenty lines.
- **Verify the span you actually copied.** A fidelity diff that compares `getStart()`→`getEnd()` is
  blind to leading and trailing trivia — exactly where extraction bugs live. `getEnd()` stops at the
  semicolon, so a trailing `// comment` falls into the _next_ declaration's leading trivia and silently
  re-documents the wrong symbol. If the extraction reasons about comments, the diff must too: compare
  leading JSDoc per symbol, and reconcile total comment counts before and after.
- **Diff the result against the original programmatically.** Compare each moved body
  whitespace-insensitively, and compare string and template-literal contents _exactly_ — reindentation
  inside a template literal is a real behaviour change that a whitespace-insensitive diff hides.
- **Give the codemod a dry run, and require idempotence.** Snapshot the tree, regenerate from the
  pristine original, and diff: if a second run does not reproduce it byte for byte, something was
  hand-patched and the mechanical guarantee is gone. Make this a standing invariant, not a late check.
- **A fix you re-apply after every run belongs in the generator.** Hand-patching the same defect on
  four consecutive runs is the signal you are compensating for a generator bug instead of fixing it.
- Then run step 7 in full. Hand work raises the bar on verification; it does not lower it.
