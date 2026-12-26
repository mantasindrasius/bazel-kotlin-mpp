# Independence, and what a PR may depend on

## Two independence properties — do not conflate them

A stack has **two** different independence properties, and they fail in opposite directions. Most
stack bugs come from claiming one and meaning the other.

**1. Independently mergeable (backwards / successors).** PR₁ can merge to `master` with green CI
regardless of whether PR₂…PRₙ are green — and **must not break production or local dev** when it is
the only stack slice that lands. Achieve this by:

- **Self-contained tests.** A PR's tests exercise only the API that PR owns. They never assert
  behaviour implemented by a **successor**.
- **Stub APIs for forward dependencies.** If PRₖ needs to reference something a successor will
  implement, the successor exposes that symbol as a **compile-only stub** (correct signature/types,
  body throws `NotImplementedError` / returns a typed placeholder, marked `TODO`). The stub is
  **owned by the PR that will implement it**, and lives in that PR's branch first so successors
  inherit a compilable symbol.
- **Trunk-merge safety for runtime, not just compile.** Register servicers and routes the product
  already calls; prefer safe empty or stubbed behaviour over missing endpoints. Incomplete wiring in a
  later node is fine only when this PR still leaves production and local dev **workflows** working
  (`yarn dev`, package dev scripts, deploy smoke paths). **Local dev data** may be invalidated
  (reset DB, re-migrate) without a separate planning ask. **Production data** changes require
  explicit developer consent during `/plan-pr-stack` Step 1 and a record in the changeset — never
  assumed OK.

**2. Independently greenable (forwards / predecessors).** PRₖ's `/green` can complete _while_ PR₁…PRₖ₋₁
are still red. This is what makes concurrent `/green` real, and it is the property that is easy to
lose without noticing.

A stacked branch **inherits its predecessors' code — including their stubs.** So during concurrent
`/green`, PRₖ sees PR₁'s _signatures_, not PR₁'s _behaviour_. A test on PRₖ that drives a predecessor's
still-stubbed surface cannot pass until that predecessor's `/green` lands, no matter how correct PRₖ is.

For each inherited symbol PRₖ needs, choose **one** and write it down:

| Choice                                                         | When                                                                | Consequence                                                                                |
| -------------------------------------------------------------- | ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| **Code against the stub's signature; don't implement it**      | Always, for production code                                         | PRₖ compiles and builds; the behaviour arrives with the predecessor                        |
| **Inject a test double at the seam**                           | The test is about PRₖ's own logic and the predecessor is incidental | PRₖ stays independently greenable                                                          |
| **Use the real predecessor object and declare the sequencing** | The test's value _is_ the real integration                          | PRₖ is **not** greenable until that predecessor is green — must be recorded as green order |

**Never implement a symbol another PR owns**, even when its stub is in front of you and the fix looks
like one line. Two PRs implementing the same symbol is a guaranteed conflict, and the owning PR's
tests are the ones specifying it.

## Declaring inherited dependencies — REQUIRED in every changeset

Every changeset except the bottom one carries this section, so whoever runs `/green` learns the
boundary from the document they are already reading rather than from anywhere else:

```markdown
## Inherited Dependencies — do not implement here

Symbols this PR builds on that a **predecessor owns**. They arrive as stubs; implementing them here
would collide with the PR that owns them.

| Symbol / module                    | Owned by | State during this PR's green | What this PR does                                                                |
| ---------------------------------- | -------- | ---------------------------- | -------------------------------------------------------------------------------- |
| `DatasetOperations.queue_download` | PR 1     | stub, `TODO(pr-1)`           | calls it; does not implement it                                                  |
| `ServerConfig` provider parsing    | PR 3     | stub, `TODO(pr-3)`           | tests construct `ServerConfig(...)` directly instead of going through `from_env` |

**Greenable independently?** yes | no — needs PR N green first (why).
```

A `no` is a legitimate answer, not a defect — but it must be **explicit**, and it must appear in that
PR's own `## Stack Context` so nobody schedules the work in an order that cannot finish.
