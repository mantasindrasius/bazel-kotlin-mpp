# `/plan-pr-stack` — the two-pass model, the step map, the flow

## Plan PR Stack — From Requirements to a Stack of Draft PRs, in Two Passes

Alternative to `/plan-red` when the work is large enough to split across **multiple PRs planned
ahead**. Interview the user, decompose the work into an ordered stack, then build the stack in
**two passes**, both in the **current worktree**, one branch at a time.

**A stack is usually a mix of kinds, and each node is planned as the kind it is.** `/plan-red` is the
path for a node that _adds_ behaviour; a bug fix, a migration, a restructure, an infra change or a
test rebalance each has its own planning command, its own artifacts and its own idea of what "red"
means — a reproduction, a plain-language restructure layout, a recorded baseline. What no node may skip is its
**changeset** (a stacked PR is picked up context-free, so it is the only carrier of the background)
and its **`## Verification`** section: tests wherever they reach, and where they genuinely cannot, a
named and executable proof. A node with a code change and no way to tell whether it worked is not an
acceptable PR, and it does not get a branch. See `references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_ and
`references/plan-pr-stack-kinds.md` § _Verification — every node, whatever its kind, or its branch is not cut_.

**Trunk-merge safety — every node, non-negotiable.** A stack is not an excuse to land a broken
`master`. **Each PR must be mergeable on its own** (green CI, no dependency on a successor's
implementation) **and must not break production or local dev** when it is the only slice that lands.
That is separate from _independently greenable_ (concurrent `/green` while predecessors are still
red) — see `pr-stack/references/independence.md` § _Two independence properties_. When a slice would leave production
or `yarn dev` (and the usual local workflows for the touched packages) worse off until a successor
merges, the plan is wrong: add stubs, register routes with safe empty behaviour, gate incomplete
wiring behind a later node, or move the breaking change — do not ship "404 until n12". **Data:**
invalidating **local dev data** (reset DB, wipe caches, re-run migrations locally) is acceptable
without a separate ask. Anything that breaks or irreversibly migrates **production data** must be
surfaced in **Step 1** and recorded in the changeset (`## Stack Context → Trunk-merge safety` and,
when needed, `## Decisions & Trade-offs`) — never assumed OK.

- **Pass 1 — plan every PR (commit 1 of each).** For each PR in stack order: cut the stacked
  branch, write its own changeset + initial discovery (**plus a PRD when its kind warrants one**),
  commit those **docs only**, push, and **open the draft PR immediately** with `gh stack submit`.
  When pass 1 ends, every PR of the stack exists on GitHub, registered as a stack, with a one-commit
  planning branch each.
- **Pass 2 — red every PR, bottom-up (commit 2 of each).** Revisit PR₁ → PRₙ. For each: check it
  out, `/pr-stack-rebase` it onto its now-moved base, verify the build and record the baseline, then
  run **the red step this node's kind calls for** — for a feature node the `/plan-red` step (stub API
  it owns, failing acceptance tests, failing unit/integration tests); for a bug fix a reproduction;
  for a refactor the layout, callers and hand seams in plain language and a baseline; for a migration or an infra node its recorded proof —
  verify that guardrail, and commit it as the PR's **second commit**. Push. The next layer's rebase
  picks those stubs up, which is what lets it compile against them. What each guardrail contains goes
  into the end-of-turn summary under **Decided without review** (Step 9), not into a mid-turn gate.
- **The changeset decides each node's workflow.** Every node's changeset carries `[wf]`
  rows filled from the preset for its kind (`.agents/skills/pr-lifecycle/references/presets.md` § _Presets_;
  the mapping is in `references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_). Commit 1 closes its Plan row, commit 2 its
  guardrail row; every later row is the node's own to run, and nothing in this command names it.
- **Completion gate.** When pass 2 ends, restore the starting branch and run a **cascade
  `/pr-stack-rebase` over the whole stack** (`from #1 to #n`). Every layer is expected to come back
  _already current, leak-free_; anything else is brought current before the stack is handed off.

Another agent may pick up any node's next `[wf]` row **only after the completion gate** — pass 2 rewrites
predecessors and rebases successors, and a branch pinned in another worktree cannot be checked out
here. After the gate, **this worktree is back on the branch it started on** — if that was `master`,
it must be on `master` again (a named branch checkout, not detached `origin/master` and not a stack
branch).

Load the `pr-stack` skill (`.agents/skills/pr-stack/SKILL.md`) first — it defines the stack model,
the `gh stack` tooling contract, base tracking, per-changeset stack context, the forward-only doc
linking rule, the worktree-pinning constraint, and the independence invariant. This command assumes
those definitions.

**Prerequisites**

- `gh` CLI authenticated (`gh auth status`).
- **`gh stack` extension installed** — see Step 0. The stack must end up registered on GitHub, not
  merely chained by base branches.
- User has described a body of work that plausibly spans more than one PR.

### Step 0: Preflight — `gh stack` is REQUIRED

```bash
gh auth status
gh extension list | grep -q 'github/gh-stack' && gh stack --version
```

If the extension is missing, **stop**. Do not fall back to plain `gh pr create` — that produces an
unregistered chain, which this command treats as incomplete. Ask the user to install it:

```bash
gh extension install github/gh-stack
```

Ask rather than installing it yourself: it changes their tooling, and external dependencies are the
developer's call. When they confirm, re-run the preflight and continue.

## Execution Flow

**Record the starting branch before anything else.** This worktree is the planning worktree — do
**not** create a second one — and it must be restored when the stack is complete, **including when
that starting branch is `master`**:

```bash
ORIGINAL_BRANCH=$(git branch --show-current)
TRUNK=master   # override after the interview if the user named a different trunk
git status --porcelain | grep -v '^?? '   # must be empty: no tracked-file changes
```

If `$ORIGINAL_BRANCH` is **empty**, HEAD is detached. **Stop.** A detached start cannot be restored
to a named branch in Step 7, and the worktree would be left on the top stack branch (pinning it).
Ask the user to check out a named branch first — usually `master`, or the trunk they intend to
return to.

If the tree has tracked-file changes, **stop** and ask the user to commit or stash them. If
`ORIGINAL_BRANCH` is already a stack branch from a previous attempt, confirm with the user before
continuing. `master` (or whatever named branch this worktree started on) is the common case — record
it and put this worktree back on that branch in Step 7; do not leave it detached or on a stack
branch.

## Step map

Every step and section of `/plan-pr-stack`, and the file that holds it (all in `.agents/skills/pr-stack/references/`). A step named without a file in these references is located here.

| Step or section                                                                                             | File                            |
| ----------------------------------------------------------------------------------------------------------- | ------------------------------- |
| Step 0 — preflight; Execution Flow; Flow; Related                                                           | `plan-pr-stack-overview.md`     |
| Step 1 — the interview                                                                                      | `plan-pr-stack-interview.md`    |
| Step 2, Step 2b, Softening the ground                                                                       | `plan-pr-stack-analysis.md`     |
| Node kinds, The matrix is the default routing, Verification, A systemic restructure / ground-softening node | `plan-pr-stack-kinds.md`        |
| Step 3, Step 4 (4a–4c)                                                                                      | `plan-pr-stack-pass1.md`        |
| Step 4d, Step 5 (the pass 1 checkpoint, 3b the epic)                                                        | `plan-pr-stack-pass1-submit.md` |
| Step 6 (6a–6c-route), Step 6g                                                                               | `plan-pr-stack-pass2.md`        |
| 6c-bis, 6c-ter, 6c-quater, 6c-quinquies, 6d, 6e, 6f                                                         | `plan-pr-stack-red-steps.md`    |
| Step 6h, Step 7, Step 8, Step 9, Step 10, Out-of-Scope Ideas                                                | `plan-pr-stack-completion.md`   |
| Rules                                                                                                       | `plan-pr-stack-rules.md`        |

## Flow

```
/plan-pr-stack
  record ORIGINAL_BRANCH (stop if detached) and TRUNK
  interview → KIND per slice + verification rung + trunk-merge safety per slice (prod + local dev;
              local dev data may break; prod data only with explicit consent)
  → whole-work discovery → cross-check the deferred-work records
  → propose any ground-softening restructure (ask; once for the whole work)
  → size each fix: in-node, Restructure Prerequisite, or its own stack node (never a PR off trunk)
  → group the PRs into GREEN WAVES (wave 1 = startable now; wave k = unblocked by the waves below)
  → derive the line from the waves: waves concatenated, blockers leading each wave
  → settle slug, owned surfaces, per-PR wave, per-node kind + verification method
  → PASS 1 (per PR, in this worktree, in order)
        gh stack init --base "$TRUNK" | gh stack add
        changeset (ALWAYS — incl. ## Workflow from the kind's preset, Plan row ✅,
          ### Trunk-merge safety, ### Green wave, ## Verification) + discovery
          + PRD only when the kind warrants one → commit 1 (docs only)
        git push -u origin HEAD → gh stack submit --auto → retitle (<type> = the kind)
        → body: ## Stack block with Kind, Verification, **Wave k of m**, concurrent-with, blocks
  → checkpoint: gh stack view (no ⚠), revise every title, open the epic issue (the DAG's home) + stamp its URL into every PR body, delete whole-work discovery, report
  → PASS 2 (per PR, in this worktree, in order PR₁ → PRₙ)
        git checkout pr-k → /pr-stack-rebase (single; picks up the predecessor's stubs)
        build + baseline → ROUTE BY KIND:
          feature   → stubs → failing acceptance tests → failing unit/it tests
          fix       → reproduction test, red for the defect (+ stub only if it owns one)
          refactor  → plain-language layout + recorded baseline, coverage on (+ the test the baseline is missing)
          migration → baseline + behaviour-preservation tests (+ new-contract tests)
          infra     → the deterministic command with its before-output recorded
          rebalance → the replacement tests, green, + equivalence proof (delete nothing)
        → verify that guardrail (every kind; recorded for the summary, no gate) →
        commit 2 (the guardrail + changeset check-offs + ## Workflow Plan/guardrail rows ✅ + own PR URL + refined wave)
        → git push origin HEAD → PATCH the PR body's wave line to match
  → git checkout ORIGINAL_BRANCH   # if that was master, this worktree is on master again
  → /pr-stack-rebase from #1 to #n   # completion gate: every layer already current, leak-free
  → Step 9 summary: per node its rows, Decided without review (guardrails, PRDs, wave drift), next row
  → (per PR, in the implementer's own worktree, when its GREEN WAVE is clear — wave 1 first)
        the node's [wf] rows, in order, each with its command — by hand, /next, /yolo,
        or /yolo-pr-stack; every row's command runs /pr-stack-rebase first on a stack branch
        /pr-stack-rebase  → also whenever this branch's base has moved (this branch only)
  → gh stack sync (restack / retarget between merges, from a stack-wide worktree)
```

Unregistered-stack fallback only: `/merge` (stay current with base) → `/repoint` (onto master after
the predecessor lands).

## Related

**Commands**: `/plan-red` (its Steps 7–9 are what pass 2 runs for a **Feature** node),
`/reproduce` (a **Bug fix** node's red step), `/plan-tdd-migration` (a **Migration** node),
`/code-restructuring` (a **Refactor** node's pass 2 and its `/green`), `/plan-test-rebalance` (a
**Test rebalance** node), `/add-to-pr-stack` (ad-hoc
draft PR on an **existing** stack tail), `/split-pr-to-stack` (carve an **existing** PR into stacked
slices; this command plans a stack from requirements), `/green`, `/green-attack`,
`/validate-changes`, `/pr-stack-rebase` (single mode in pass 2, cascade mode as the completion
gate), `/fix-pr-stack` (rebase, comments, local-gated fixes), `/merge-pr-stack` (land the finished
stack bottom-up), `/merge`, `/repoint`, `/pr-wrap`,
`/wrap-context-docs`
**Skill**: `pr-stack` (`.agents/skills/pr-stack/SKILL.md`)
**Skills**: the profile's plan-source skill (`.agents/profile/tooling.md` § _Plan sources_) — a Stash page as the input (Step 1, 4b, Step 5 item 6) — plus `pr-stack`, `deferred-work` (`.agents/skills/deferred-work/SKILL.md`) — the TODO and
code-issue records Step 2b reads, `code-restructuring` — a restructure node's `/green`
**References**: `.agents/skills/pr-lifecycle/SKILL.md` (the `[wf]` rows, presets,
halts and the summary), `.agents/skills/planning/references/planning-phase.md`,
`.agents/skills/pr-lifecycle/references/initial-discovery.md`,
`.agents/skills/pr-lifecycle/references/changeset.md` §2.5,
`.agents/skills/pr-lifecycle/references/restructure.md`
**GitHub docs**: <https://gh.io/stacks> · stacked pull requests + the `gh stack` extension
