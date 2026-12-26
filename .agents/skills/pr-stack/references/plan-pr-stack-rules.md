# `/plan-pr-stack` — rules

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

## Rules

- **`gh stack` is required.** If it is not installed, stop and ask the user to install it. Never
  substitute plain `gh pr create` for a stack.
- **Every stack this command plans carries an epic issue — the DAG's home** (Step 5's 3b): created
  here from the settled plan, kept current by the stack-epic tool's sync (`.agents/profile/tooling.md` § _Stack epic_) at landing wave boundaries.
  GitHub stays the source of truth: the stack object + PR bases for topology, the epic for the
  DAG/waves.
- **Refuse a detached start.** `ORIGINAL_BRANCH` must be a named branch; if
  `git branch --show-current` is empty, stop.
- **Cross-check `<package-dir>/docs/todo/`, every in-scope `<package-dir>/docs/code-issues/` and the open
  deferred answers (`<package-dir>/docs/deferred-answers/`, `docs/<area>/deferred-answers/`) (Step 2b) before
  decomposing.** An open deferred answer the stack would build on is a question for the interview. Record every relevant item in the affected node's `## Prerequisites` with a verdict;
  give a blocking one a TODO under the row that clears it; give a large or shared-code one its own **stack node** or
  its own Restructure Prerequisite. Never a PR off `$TRUNK`. Never absorb a large restructure into a
  feature node.
- **Every PR this command opens is a stack member.** Ground-softening and code-improvement PRs the
  user approved are nodes — `gh stack init` / `gh stack add` — not sibling PRs off `$TRUNK`.
- **The kinds matrix is the default, not a gate.** When the developer names a different workflow for
  a node, or the slice fits no listed kind, give them the mechanical consequence and a recommendation
  (recommended option first), then **follow their decision** and record it in that node's
  `## Decisions & Trade-offs` so the missing artifact reads as a choice. Per node, not per stack.
  Prefer a command that already implements what they asked for over improvising one. The single
  thing not up for preference is that the node has a `## Verification`
- **Settle every node's kind in the interview (Step 1 question 2), per slice, before the edges.**
  The family — behaviour-adding / changing / preserving — decides that node's artifacts and the shape
  of its proof; the kind decides which command plans it. Never infer a node's kind from the stack's
  purpose: a feature stack routinely carries a fix under it and a migration beside it. A node whose
  kind cannot be settled has two families in one diff — split it, which is free before pass 1
- **Every node writes its own changeset, whatever its kind.** A stack node is picked up with none of
  the planning conversation in context, and the changeset is the only carrier of its background,
  State A/B, boundary, inherited dependencies and verification. What the kind varies is the **PRD**
  (none for a behaviour-preserving node, and for a fix or migration with no user-visible delta), the
  changeset **template**, and the contents of **commit 2**
- **No node without verification, and no branch for a node that has none.** Every changeset carries
  `## Verification` naming the highest rung it reaches — V1 an executable test, V2 a recorded
  baseline that demonstrably covers what moves, V3 a deterministic command with its before-output,
  V4 a scripted manual procedure with the developer's recorded consent. Tests are the default, not
  the fallback; where a lower rung is chosen, name what blocks the higher one. "This code has no
  tests" is the reason to write one, not a blocker. V5 is never acceptable
- **A V2 node that finds a baseline gap writes the missing test first**, in its own commit 2. A green
  baseline over an untested file is a coincidence, not a guardrail
- **Pass 2 routes by kind (Step 6c-route)** — a Feature node's red step is stubs and failing tests; a
  bug fix's is a reproduction red _for the defect_; a Refactor's is a plain-language layout plus a baseline; a
  migration's or infra node's is the recorded proof; a rebalance's is the replacement tests, and it
  **deletes nothing in pass 2**. Follow the command that owns the kind rather than working from
  memory
- **6e verifies every kind, and gates nothing.** What it verifies changes — tests, a reproduction
  failure message, a baseline with its coverage evidence, a recorded command output — and every
  node's guardrail is listed in Step 9's summary under **Decided without review**. One layer's
  guardrail never stands in for the next. A guardrail that cannot be made to hold halts that node's
  row ⛔ and stops pass 2 there
- **Every changeset carries `## Workflow`, from its kind's preset** (the `pr-lifecycle` skill § _Presets_:
  Feature and contract change → feature, Bug fix → bugfix, Refactor → restructure, mechanical
  migration → migration, Test rebalance → rebalance, Infra → infra). Commit 1 closes the Plan row,
  commit 2 the guardrail row; the rows below are the node's to run, and this command names none of
  them
- **`<type>` in each PR title follows that node's kind** (`feat` / `fix` / `refactor` / `chore` /
  `test`). A squash merge makes it a permanent `master` commit message, so a `feat` on a
  behaviour-preserving node is a false changelog entry nobody can correct
- **Suggest a ground-softening restructure, never impose one**, and do it once for the whole body of
  work rather than per node. A decomposition that can only be cut by layer, or two nodes that keep
  wanting the same file, is the structure fighting the plan — propose the restructure that makes a
  vertical slice possible.
- **A systemic restructure node does not block the planning of the nodes above it**, and its
  execution is _allowed_ to break their stubs, contracts and red tests. Plan them against the
  pre-restructure structure, declare it in each one's `## Inherited Restructure — expect rewrite`,
  and repair the fallout as a follow-up commit on the affected branch after its `/pr-stack-rebase` —
  never by amending a planning or red commit, and never by editing the restructure node from a
  successor branch.
- **A restructure node has no PRD and no acceptance tests**, and its pass-2 commit is a
  plain-language layout plus a recorded baseline, not stubs and failing tests — and no `plan.jsonl`.
  Writing the plan, checking it, dry-running it and `restructure apply` are its `/green`, not its
  pass 2 — and that `/green` deletes the plan once applied; it never goes up for review.
- **The line is derived from the green waves, never volunteered.** Waves concatenated; inside each
  wave, most transitive dependents first, PRs nothing waits on last. A PR that depends on nothing
  belongs in wave 1 and at the back of it.
- **Every changeset carries `### Green wave` and every PR description carries the same wave line**,
  and the two stay in sync — including when pass 2 moves a PR between waves.
- **The epic's block is the third copy of the waves, and the only one the stack-epic tool reads.** Created at
  Step 5's 3b with its dependency edges added, revised in Step 6h. A stack whose epic has only
  `line` edges shows as a linear chain, whatever the PR bodies say.
- **Waves, concurrency, blocks and edges are written in node numbers** (`n1 … nN`), which exist from
  the moment the decomposition is settled. Never leave a PR-number slot to back-fill after submit. A
  PR number appears only where the dependency is on the **composition of an already-open PR**, and
  then alongside its node: `n3 (#2403)`.
- **A PR states its own wave and nothing else.** No committed whole-stack wave table.
- **Two passes, two commits per PR.** Pass 1 commits docs only (PRD, changeset, discovery) and opens
  the draft; pass 2 adds exactly one red commit (stubs + failing tests + changeset check-offs).
  Never amend commit 1; a correction after commit 2 is pushed is a third commit.
- **Pass 1 writes no `src/`.** No stubs and no tests until pass 2 — the stack must exist on GitHub in
  full before any branch is rewritten.
- **Pass 2 runs bottom-up and rebases before it writes.** Each layer's Step 6b `/pr-stack-rebase`
  (single mode) comes before its build, stubs and tests; skipping it means compiling against a
  predecessor that has no stubs yet. Verify `origin/<base>..HEAD` is one commit after the rebase and
  two after the red commit.
- **Submit each PR as soon as its branch is planned.** `git push -u origin HEAD` first (this branch
  only), then `gh stack submit --auto`. Submit once per PR, in pass 1; pass 2 pushes plainly and
  never re-submits. If submit fails because a predecessor is pinned, halt the node's Plan row ⛔ — do not
  `--force`, do not `gh stack sync`.
- **Nobody pins a stack branch until Step 8 has run.** Pass 2 must check every branch out here, and
  the cascade must be free to borrow each one. If a branch is pinned, halt its guardrail row ⛔; do not work
  around it with a second worktree.
- **`gh stack init --base "$TRUNK"`** — never assume `master` when the user named another trunk.
- **Use this worktree.** Create and check out each next stack branch in place (`gh stack init`, then
  `gh stack add`). After a layer is pushed in pass 1, do not return to it until pass 2 reaches it.
- **Restore `$ORIGINAL_BRANCH` when pass 2 is done**, including when that branch is `master`, and
  **then run the cascade `/pr-stack-rebase from #1 to #n`** as the completion gate. Confirm
  `git branch --show-current` matches afterwards. Do not leave this worktree detached or on a stack
  branch. Do not delete this worktree. Never delete the stack branches.
- **The cascade is expected to be verify-and-return on every layer.** A rebased layer is a finding to
  report, a stopped cascade means the stack is not complete and `/green` is not unblocked.
- **Never edit a predecessor's changeset or PRD from a successor branch.** Name the successor
  **branch** in this PR's own Stack Context before `gh stack add`. The PR's own number and URL go
  into its own changeset in pass 2 (Step 6g).
- **Title every PR at 4d, then revise all of them in Step 5.** The per-PR title is a projection;
  the revision pass is where `N`, the shared slug, and any `--auto` leftovers are corrected. A title
  is not planning output — it is the commit message that lands on `master`. Re-read them in Step 9.
- **Never pass `--open` to `gh stack submit`** in this command; it would publish drafts for review.
- **Never run `gh stack unstack`** (it deletes the stack on GitHub) without explicit user consent.
- **Per-PR `/green` worktrees rebase themselves with `/pr-stack-rebase`**, bottom-up. `gh stack sync`
  / `gh stack rebase` are stack-wide and belong to a worktree where every stack branch is free.
- **Delete a temporary implementer worktree** once every row of that node's `## Workflow` is ✅ or
  ➖, unless the user asked to keep it. Verify nothing is unpushed or uncommitted first, and never delete the branch
  itself. Do not create those worktrees during planning.
- Never skip the interview, the per-slice kind question, or the decomposition question — they
  gather input before anything is written. Never skip the per-PR guardrail verification in Step 6e
  — whatever that node's kind makes it (tests, a reproduction failure, a baseline, a recorded command
  output) — and never present it as a gate: it goes into the summary.
- **Build must pass before writing any tests** (Step 6c) — on planning docs plus inherited stubs
  alone. If it does not, stop and report the exact failing command; never patch a predecessor's stub
  to get past it.
- Each PR is **independently mergeable**: self-contained tests, no dependency on a successor's green,
  and **safe to merge to trunk alone** — production and local dev workflows keep working; local dev
  data may break; production data impact only with explicit Step 1 consent, recorded in the
  changeset.
- **Every changeset but PR₁'s declares its inherited dependencies** and answers
  _Greenable independently?_. A PR that needs a predecessor green first is acceptable; an undeclared
  one is not.
- **Never implement a symbol another PR owns**, however small the stub looks.
- Every cross-PR forward dependency is a **stub owned by the implementing PR**; the branch must build
  on stubs alone.
- Draft PR bases form the stack (predecessor branch), not `$TRUNK` (except PR₁, whose base is
  `$TRUNK`).
- Never link a successor's docs back to a predecessor. Do not patch predecessor docs from a
  successor branch to satisfy that rule.
- Tests fully implemented, no conditional logic, no fallbacks, no try/catch to swallow errors.
- Never put "red phase"/"green phase" in code or test descriptions.
- Never use `--no-verify`.
