# Step 3 — understand the shape, list the callers

## 3. Understand the shape before proposing a split

**First confirm the vocabulary can express the split.** Read the coverage table in
`references/plan-schema.md` before provisioning anything — building the executor for a target no
operation can reach is wasted setup, and the refusal is by design rather than a gap to work around.
A file that is one large class of statics is the common case; see _When this skill is the wrong tool_.

Then use the LSP tool and search — never read a whole file just to guess at seams.

```
LSP documentSymbol   <file>            # the outline: what is in here
LSP findReferences   <file> <line> <col>  # who depends on this symbol
LSP incomingCalls    <file> <line> <col>  # call graph, for cohesion
Grep                                    # import edges the LSP will not show
```

Cluster symbols by what they actually touch. A good split leaves few edges crossing the new
boundary; if every proposed module still imports the others, the seam is wrong.

**Map the callers before you fix a boundary — the count is a decision, not a byproduct.**
`findReferences` over each symbol you intend to move gives the set of files _outside_ the target that
the restructure will rewrite. That set is the difference between a four-file diff and a forty-file one,
and which one you ship is a choice you make here or discover in review.

The three languages leave you in very different positions:

- **Rust can keep every caller still.** `extract_module`'s `reexport` leaves a `pub use` in the parent,
  so a caller that reached an item by module path resolves through the facade and is never touched, and
  an item reached through its _type_ needs nothing at all. See the classification below.
- **TypeScript rewrites every importer, and the plan cannot stop it.** `reexport` is Rust-only;
  `move_symbol` has no facade field, and a re-export line in the old module is _code_, which a plan may
  not contain. For TypeScript the importer set **is** the diff.
- **Python rewrites every importer too, and a facade is expressible but not by a plan.** rope updates
  each `from x import y` as part of the move. `from .new_module import symbol` left in the old module
  would keep the old path alive, and unlike Rust's `pub use` there is no field that asks for one — it
  is an import statement, which is code, so it lands in the same place TypeScript's does: a line the
  developer adds after apply, outside the plan.

That leaves three honest options for a TypeScript or Python split. The Plan row picks one — option 2
when a cheaper seam exists, otherwise option 1 — and records the pick, the importer count and the
options it declined in `## Decisions & Trade-offs` and under **Decided without review**. Option 3 is
the developer's alone, taken by editing the changeset:

1. **Accept the churn.** Every importer ends up pointing at the module that owns the symbol — the
   honest structure, and a large review surface. State the size before you generate, not after.
2. **Pick a seam with fewer importers.** The same cohesion argument often reaches a boundary whose
   external reference count is far lower. Worth one pass before accepting option 1.
3. **Keep a facade, added outside the plan.** One export line in the old module, written by the
   developer after apply — not by you, and not in the plan. It keeps the old path alive as a second way
   to reach the symbol, so say whether it is the package's permanent public surface or scaffolding you
   intend to remove.

Either way the inventory goes in the changeset: the caller files by name, or their count and the
packages they sit in. A reviewer cannot infer blast radius from a table of modules.

**In Rust, classify every item before choosing a seam.** A free function, struct, enum, static, const
or type alias is reached by a **module path**, so moving it breaks every caller that wrote that path —
those need a `reexport` facade on `extract_module`, or callers dealt with first. An inherent associated
function or method is reached through its **type**, so the `impl` carrying it moves anywhere in the
crate with no caller changing.

**Persist the analysis as Initial Discovery** (`.agents/skills/pr-lifecycle/references/start-changeset.md` § _Start a changeset_ step 3). Pick the changeset
slug at the start of this step, **before** the first LSP / Grep / Read, and write the companion as
soon as that first pass returns — a stop before step 4 must not lose the dump.

**"Free" means free of caller churn, and that is not the same as movable.** Moving a **whole** `impl`
is free and is usually the largest single win available. **Cutting an `impl` in half is not**: the new
module is written outside the `impl`, so a member left behind that calls one that moved references a
path which never resolved from where it sits, and the operation refuses. No ordering fixes that — an
`impl` body cannot hold a `mod`, so the sibling can be moved neither first nor second. The seam has to
grow to carry the whole `impl`, or be cut where nothing crosses.

Two things that look like the same problem and are not, both of which work: a whole `impl` moving while
the parent calls its methods, and a path-reached item moving while the parent still names it — the
import pass restores the binding for the second. Do not plan around either.

The Plan row decides these from the classification above and writes the decision in the layout. The
proof is the Restructure row's check and dry run (step 7): reasoning about refusals has been wrong in
both directions, and a seam they refuse is corrected there. A correction that changes the layout is
recorded in the changeset (step 7).

**A seam is one contiguous range of whole items, so file order is the seam plan.** `extract_module`
takes a single span; scattered-but-related items cannot be grouped until something has moved them
adjacent. If the cohesion argument reaches a cluster that is spread through the file, the honest first
step is a reordering pass, not a cleverer anchor.

**A facade the tool writes is checked; a facade you write by hand is not.** `reexport` is refused
outright when the module name is already taken, when a nested item's own module would not be
re-exported with it, and when a seam would separate an attribute's string path from the item it names.
Write the `pub use` yourself and none of that applies, so check it yourself:

- **`static`s the submodules need stay in the parent**, reached through `super::`.
- **A macro's string path resolves in the item's own scope.** `#[serde(default = "default_extend")]`
  must stay in the same module as the struct — no reference query reports that site, because serde
  builds the call out of the string's _contents_ and the identifier it generates has no span to find.
- **Glob re-exports collide silently.** Two `pub use m::*;` lines that both bring in the same name are
  `E0659` at the use site, not at the re-export.

**Order seams so a definition is extracted before anything that references it.** Dependency order
beats line order, and they are different axes: build a small DAG of which seams define symbols other
seams use, sort it definitions-first, and use line order only to break ties. See the placeholder note
in `references/plan-schema.md` for what a violation costs.

**Verify after every seam, not only at the end.** The per-seam gate is the same gate as step 7 — type-check,
lint, build, and tests — not a compile check alone. A `cargo check` after each Rust seam is one
illustration of that gate, not a substitute for it; on a Python split the same step-7 list means
the restructure tool's lint (`.agents/profile/tooling.md` § _Restructure_) and the restructure tool's unit tests (`.agents/profile/tooling.md` § _Restructure_)
after every seam, because rope writes imports on one long unsorted line and skipping lint let
hundreds of findings accumulate across a real split.

**Match references semantically from the first query, not textually.** This bites the _analysis_ for a
tool-driven split, not only a hand-written one. A regex over identifiers reported phantom edges between
nearly every pair of seams on one real file, because `new` matches every `Document::new()`,
`Vec::new()` and `HashMap::new()` in it. Require a qualifier — `(self|Self|manager|TypeName)\s*(\.|::)\s*name\b`
— or ask the compiler. Retrofitting this means redoing the analysis and every conclusion drawn from it.

**Build the referencer ➜ definer table before proposing a layout.** Group every reference to each
seam's items _by which seam the reference lives in_. A seam is movable only if nothing outside it
reaches its items from a scope the new module's path will not reach:

```
REFERENCER            ->  DEFINER                 verdict
global_context_api    ->  context_construction    OK — the import pass restores the binding
context_session       ->  context_compaction      BLOCKER — cross-seam inside one impl
```

**Count with the AST, not with grep.** A `grep -c` over member-looking lines overcounts badly
(nested functions, object literals, type members), and that number tends to leak into how you frame
the work to the developer. Get the outline from `documentSymbol` or the compiler API.

Check the **public surface** before you move it. Reflection over a class
(`Object.getOwnPropertyNames`, descriptor copying, `instanceof`, subclassing) constrains what the
result may be: class statics are non-enumerable own properties and object-literal properties are
not, so "class of statics → object literal" is a behaviour change wherever anything enumerates it.

## 3.5 List the callers and the hand seams — what the plan will not reach

The Restructure row turns the layout into operations without the analysis in front of it, so the
changeset must carry everything that analysis found outside the moved code. Two lists:

- **Callers, per package.** For each file and symbol that moves, every file outside the target that
  reaches it, grouped by package. Include the forms a reference query does not report: attribute-style
  access through a parent (`from pkg import mod` then `mod.name`, `pkg.mod.name`), dotted-string
  paths (`"pkg.mod.attr"` in mocks, config, entry points; `#[serde(default = "…")]`), and imports
  deferred inside a function. _Python: forms rope can miss_ below has the grep for each.
- **Hand seams.** Every edit no operation makes: a string path, a `Path(__file__).parents[N]`, an
  import rope leaves stale, a manifest or workspace entry (`pyproject.toml`, `package.json`, a root
  workspace glob). Name the file and the change. The Restructure row makes these edits after the apply
  (step 7), as their own visible change. A facade line is not on this list: it is the developer's
  (step 3, option 3).

A list the Restructure row has to extend is a list the Plan row left short. Make it complete here.
