# Step 7 — check, dry run, apply

## 7. Check, dry run, correct, apply — then prove the baseline still holds

```bash
restructure check plan.jsonl             # lexical only: no language engine starts, answers in milliseconds
restructure apply plan.jsonl --dry-run   # resolves every operation, writes nothing
restructure apply plan.jsonl
```

`check` reports **all** malformed operations rather than stopping at the first. The dry run rehearses
the **whole** plan, not just its first operation: each operation's edits are folded into an in-memory
overlay as well as into the coordinate ledger, so operation _N+1_ resolves against the text its
predecessors would have written. Nothing reaches disk and no journal is written.

**Correct the plan here, in this row, until the dry run is clean.** A refused operation is a plan
defect to fix — a wrong anchor, a definition ordered after its user, a seam that must grow to carry a
whole `impl` — not a reason to stop. Fix it, re-run `check` and the dry run, and repeat. When several
operations fail and you want every refusal in one pass, `restructure check plan.jsonl --deep` resolves
each operation through the apply path with one index and no writes. A correction that changes the
layout — a seam moved, split or dropped — goes into the changeset's layout and under **Decided without
review**. Nobody reviewed the operations before this row (_Workflow row_), so the clean dry run is
the guard; apply only after it.

**Indexing is paid once per serve instance, and you can watch it.** The first Rust operation on that
instance waits for rust-analyzer to load the crate graph and prints the server's own progress as
`indexing:` lines; every later request on the same instance reuses that warm server and waits only for
it to catch up with the edits. A request that
gives up says so as _indexing_, names how long it waited and where the server had got to, and points
at `--indexing-budget <seconds>`. **That is a slow or loaded machine, not a defect in the plan** —
raise the budget or re-run. (A message reading `plan is malformed: rust-analyzer never finished
loading the crate graph` is from an older build; rebuild the executor.)

If it stops partway:

```bash
restructure status plan.jsonl            # completed / in_flight / pending / failed
restructure apply plan.jsonl --resume
```

If it **stalls** rather than stops, nothing waits forever: an engine silent for 120s is killed and
the request fails naming it, and a client that hears nothing — not even the server's heartbeat — for
60s gives up and prints the instance log tail. Read that log, then `restructure daemon status`
(`in_flight`, `idle`). Recover with `restructure daemon stop` and re-run, or `--no-daemon` to take the
instance out of the picture. Never kill `restructure` or a language server by pattern — another
worktree's instance matches the same pattern.

Then make the changeset's hand seams (step 3.5) — each one listed, nothing else — as their own visible
change, and read every `note: unrewritten reference` line against that list. A reference the list
does not name is a caller the Plan row missed: fix it and add it to the list.

Then re-run every gate from step 1 and **compare against the recorded numbers**:

```bash
the profile's type-check command (`.agents/profile/commands.md` § *Type check*)   # or the package's cargo check, or mypy for Python
the profile's changed-files lint                    # TypeScript only — see below; Python has `ruff` instead
the profile's build command (`.agents/profile/commands.md` § *Build a package*)              # must still succeed
<the step-1 scope>                                      # zero regressions against /tmp/baseline.txt
```

- **A crate can fail `yarn lint:rust` before and after any change.** In `pdf-native-parser`,
  `--all-features` enables the `coverage` feature, whose `#![feature(coverage_attribute)]` is `E0554`
  on stable — so that failure is not yours, and `yarn test:rust` is the compile gate to use. Check
  whether a lint failure exists at baseline before believing you caused it.
- **There is no Rust equivalent of the changed-files lint.** These crates carry no `rustfmt.toml` and are not
  rustfmt-formatted, so running rustfmt restyles code well beyond the move and destroys the one thing
  that made the diff reviewable. If relocated bodies came out inconsistently indented, fix it with a
  whitespace-only dedent, which keeps every moved line byte-identical.

### Review the visibility report, then diff the moved lines

Two checks, and they are not interchangeable — **run both**.

**Visibility is an output of every extraction, not an implementation detail.** rust-analyzer rewrites
a relocated item to `pub(crate)`, and one real split widened **56 items** that way, six of them struct
fields whose privacy was the enforcement of an invariant:

```rust
pub(crate) document: Document,  // private - use execute_mutation for modifications
```

The comment now contradicts the code, and an invariant the compiler used to enforce is prose. So:

- Read the `visibility:` lines `restructure` prints for each operation and **account for every one**.
- Prefer seams that keep a private helper with its only caller. Cutting between the two is what forces
  the widening.
- Fix the doc comments the widening made false, in this PR (step 8).

**Then diff every moved line against `HEAD`, normalised.** Strip `pub(crate)` and whitespace and
set-compare the moved lines against the original: on the split above that reduced the whole restructure
to **11 differing lines**, all of them one requalification. It is a seconds-long, near-total proof that
behaviour held, and it should close every restructure.

Run it **alongside** the visibility review, never instead of it. Normalising `pub(crate)` away is
exactly what hides the 56 widenings — each check is blind to precisely what the other reports.

**Then close with the statement diff, which is blind to something both of the others miss.**

```bash
restructure verify --against HEAD
```

It compares every line that carries behaviour — excluding `use`, `mod` and bare wrappers, and stripping
the indentation a relocation always changes — as multisets across the whole crate. What it catches that
nothing else can is **trivia attached to no item**: rust-analyzer relocates a comment along with the
item it belongs to, and a comment belonging to nothing is simply not carried. The compiler cannot see
it, the suite cannot see it, and the moved-line diff cannot see it either, because those lines moved
nowhere. On one real split two such comments went missing and only this surfaced them.

Three checks for Rust, each blind to what the others report. Run all three. **For Python there are
two:** the visibility review and the moved-line diff still apply where extractions widen visibility;
`restructure verify --against` does not — it filters `use`/`mod`/bare wrappers and every fixture in
`verify.rs` is Rust. Run the restructure tool's test (`.agents/profile/tooling.md` § _Restructure_) and
the restructure tool's lint (`.agents/profile/tooling.md` § _Restructure_) instead of treating verify as the third check.

**Expect two tails, and budget for them.**

- **Unused imports.** Moving code out leaves the parent importing what the moved code needed. The
  hollowed-out case — `use std::sync::{};` — is dropped for you; the rest is not, because there is no
  Rust `organize_imports` and a plan cannot delete. It is a hand edit outside the plan. **Make it as
  its own visible change** — imports only — and list it under **Decided without review**.
- **A relocated `impl` member comes out `pub(crate)` and stays there.** It is reported on stdout and on
  the journal entry, but not undone — narrowing it back would be `E0624` for a private method with a
  sibling-module caller. Account for it, and fix any doc comment it made false.

- **Not finished until build and tests are back to baseline.** "Type-check passes" is not the bar; a
  restructure that compiles and fails a test has changed behaviour.
- **Report the comparison, not an impression.** State baseline vs after. A test failing both before
  and after is pre-existing — say that explicitly rather than letting it read as your regression.
- **Attribute a failure before claiming it is unrelated.** Run the single file in isolation, re-run
  the step-1 scope, and where it is cheap, swap the original file back and run again. A load-sensitive
  race can pass alone and fail in a 29-file suite; only the comparison tells you which you have.
- **Check the callers were rewritten the way you intended, not merely legally.** The compiler proves
  every importer still resolves; it says nothing about _what_ they now import. Diff the importer set
  against the step-4 inventory: a file you did not expect means the seam caught more than you planned,
  and an importer now reaching past a facade into a deep path is a structure regression that compiles
  perfectly.
- **New lint errors are a finding, not noise.** They are usually step 2's blind spot surfacing —
  dead code that became visible. Go back to step 2 rather than silencing the rule.
