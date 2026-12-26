# Steps 5–6 — snapshot and plan

## 5. Take the snapshot

The Restructure row continues here, after step 0, with the changeset's layout as its input. Every anchor is written in the coordinates of the tree _as it is now_. Hash each file the plan
touches; the executor refuses to run if any has changed since.

```bash
shasum -a 256 <file>       # -> sha256:<digest> in the header line
```

## 6. Write the plan from the layout

Turn each move in the changeset's layout into operations, in the layout's dependency order. One JSON
object per line. Line 1 is the snapshot header; every later line is one operation, applied in order.
See `references/plan-schema.md` for the full vocabulary.

**Where it lives, and for how long.** Write it to
`<source-package-dir>/restructure/<changeset-slug>/plan.jsonl` — under the package the code moves
**out of**, never under a new package's directory. A root workspace glob can claim that directory: with
`example/*-node-*` in the root uv workspace, a new package directory that holds only a plan and no
`pyproject.toml` breaks every `uv sync --locked`.
The plan is a **build input, not a deliverable**: the reviewable artefact is the changeset's layout and
the applied tree, and the plan's anchors are coordinates in a tree that stops existing the moment it is
applied. The Restructure row writes it, checks it and applies it, so no review commit carries it.
Commit it only when the row halts part-way, so that a resumed run finds it — and **delete it in
step 8** either way. It never reaches `master`, and it is never on a branch that is ready for review.

**Let the tool compute the anchors**, rather than arithmetic on doc-comment markers. The path is
relative to the crate you run it in:

```bash
# from the package root, for a file holding `pub fn min_of` and `pub fn max_of` next to each other
restructure anchors <file.rs> --items min_of,max_of
# -> {"kind":"range","file":"<file.rs>","range":{"start":{"line":45,"character":0},"end":{"line":53,"character":0}}}
```

It emits the `anchor` object to paste straight into a plan, covering the named items with their
attached doc comments and attributes, and refuses a name the file does not define or a run with
anything between its members.

**What it covers depends on what the language's extractions act on.** In Rust an anchor spans whole
top-level items, because `extract_module` groups them. Python has no such operation — `extract_method`
and `extract_variable` act on statements _inside_ a function — so there it answers with the statement
run of one named function, its leading docstring excluded, and refuses more than one item:

```bash
restructure anchors src/shapes.py --items summarise_box
# -> {"kind":"range","file":"src/shapes.py","range":{"start":{"line":430,"character":0},"end":{"line":433,"character":0}}}
```

That range is a valid `extract_method` target as emitted; narrow it if you want less than the whole
body.

```jsonl
{"v":2,"snapshot":{"src/shapes.ts":"sha256:ab12…"}}
{"op":"move_symbol","anchor":{"kind":"position","file":"src/shapes.ts","position":{"line":26,"character":16}},"to":"src/geometry.ts","with_private_deps":true}
{"op":"extract_method","anchor":{"kind":"range","file":"src/shapes.ts","range":{"start":{"line":411,"character":4},"end":{"line":467,"character":5}}},"name":"computeBounds"}
{"op":"organize_imports","anchor":{"kind":"file","file":"src/shapes.ts"}}
```

Use `restructure anchors` or the acceptance harness (`positionAt`, `rangeOf`, `fileAnchor`) to emit
coordinates in **0-based UTF-16** (LSP). Schema v1 and `symbol` anchors are refused.

**Anchors are in original snapshot coordinates throughout.** Do not adjust for earlier operations —
the executor's ledger does that, including in files an operation did not name.

Use a **position anchor** on the declaration for rename/move/inline operations. Use a **range anchor**
for extractions. Use a **file anchor** for whole-file import passes and `move_file`.

**Resolve a range anchor's extent structurally, never by arithmetic on the next item's marker.**
"Start marker → next item's marker, minus 2" fails in two ways that both produce a plausible-looking
range: adjacent seams destroy each other's markers, so extracting the second erases where the first
ended; and a doc comment is routinely a _prefix_ of another one (`/// Get page dimensions with
optional MediaBox and CropBox` inside `… CropBox from context`), so the marker matches the wrong line.
Match braces or indentation forward from a unique start anchor instead — that depends on nothing but
the seam itself.

**Splitting a file into its own directory: ask for both steps at once.** `extract_module` takes
`to_file: true`, which groups the items and gives the module its file in one operation, never naming
the intermediate `mod` keyword. Prefer it — every plan re-indexes the parts of the crate it changed, and
on a fresh instance (first command in the checkout, or after a rebuild) the first plan pays the whole
cold index; this is what makes a real split cost two plans instead of four.

Without it the split is two phases and the second runs bottom-up: phase 1 groups items into inline
`mod` blocks with `extract_module`; phase 2 gives each one its own file with `extract_module_to_file`,
one operation per module, **last module first**, because working upward keeps every un-processed anchor
at coordinates that have not moved yet.

**A file shaped as one big `impl` plus thin free-function wrappers needs staging, and the order is not
obvious.** The wrappers reference the `impl`'s methods, so:

| Plan | Operations                                                                                       |
| ---- | ------------------------------------------------------------------------------------------------ |
| 1    | `extract_module` with `to_file: true` over the **free-function** seams (with `reexport: "glob"`) |
| 2    | `extract_module` with `to_file: true` over the **`impl`** seams                                  |

Plan 1 is what unlocks plan 2: once the wrappers are real files their calls are _cross-file_, which a
single-file assist never rewrites. That dependency is real, not an artefact of plan counting — it is
why this is two plans and not one. Re-hash the file and re-derive every anchor against the tree plan 1
left, and run `yarn test:rust` after **each** plan rather than only at the end.
