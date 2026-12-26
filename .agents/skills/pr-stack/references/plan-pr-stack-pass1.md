# `/plan-pr-stack` — Step 3 and pass 1: settle the plan, cut each branch, write its docs

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

### Step 3: Settle the plan — no stack document is written

**There is no `docs/<area>/1-WIP/STACK-*.md`.** Each PR's stack context is embedded in its own changeset
in Step 4b, so nothing shared is created here and nothing has to be handed between branches later.

What this step produces is agreement, not a file. Settle and write down for your own use:

- the **green waves**, in **node numbers** (`n1 … nN`, `n<k>` = branch `pr-k-<slug>` = title `K/N`;
  no PR exists yet, and nothing here waits on one) — which nodes are in wave 1 (startable the moment
  the stack is planned), which in wave 2, and so on, and for every node above wave 1 exactly which
  predecessor behaviour it waits on. This is the grouping each changeset and each PR description
  will carry, written the same way in both;
- the stack order — branch and base per PR — **derived from the waves**, not chosen separately: the
  waves concatenated, blockers leading each wave (Step 1 question 8). Write down the
  transitive-dependent count that justifies each wave-leading position; Step 9 reports it;
- **`TRUNK`** — `master` unless the user named another;
- the **stack slug** — one or two kebab-case words, associative, chosen once and never changed. It
  goes in every PR title as `(#<slug> K/N)` and in every changeset's `## Stack Context`. See
  `pr-stack/references/pr-titles.md` § _PR titles_ for what makes a good one;
- the **owned API surface** per PR (this becomes each changeset's `## Stack Context`);
- per node, its **kind** and the **verification rung** it reaches — settled in Step 1 question 2 and
  written down here, because they decide what 4b writes (PRD or no PRD, which changeset template) and
  what 6's routing does with that node. A node still at V5, or whose kind is unsettled, is **not
  ready for pass 1**: its branch is not cut until both are answered. Any node at V4 carries the
  user's recorded consent from Step 1;
- per PR, its **`Greenable independently?`** answer — and for each `no`, exactly which test drives
  which predecessor stub. This is the same fact as its wave: wave 1 ⇔ `yes`;
- any **restructure / ground-softening node** from Step 2b: its position **in this stack**, which
  nodes it rewrites under, and the accepted breakage. A restructure node has no acceptance tests and
  its pass-2 commit is a plan plus a baseline, not stubs and tests — so pass 2 treats it differently,
  and that has to be settled here rather than discovered in Step 6. Never a PR off `$TRUNK`.

Settle the waves even when every PR is independently greenable — a stack that is **all wave 1** is
information, not an empty answer, and each changeset still has to state its own row.

**Each PR carries its own wave; no whole-stack wave table is committed.** Step 4b writes
`### Green wave` into every changeset and Step 4d puts the same line in every PR description, so the
grouping is readable from any PR without opening a second document. What is _not_ created is one
shared table of all the rows: it would live in PR₁ — the first to wrap — and so disappear while the
PRs above still wanted it. Step 9 reports the whole grouping to the user; after that it is
reconstructed by reading the open PRs.

## Pass 1 — plan every PR and open its draft (commit 1 of each)

### Step 4: For each PR in order (PR₁ → PRₙ) — branch, docs, push, and open the PR

Process PRs **in stack order** so each successor branches off its predecessor. Stay in **this
worktree**. After each layer is on GitHub, switch to the next branch — do not keep a checkout of a
branch that is already pushed. **Pass 1 writes docs only** — no stubs, no tests, no `src/` changes.
Those come in pass 2, as each PR's second commit.

#### 4a — Create the stacked branch in this worktree and check it out

- PR₁: cut from `$TRUNK` (`origin/master` unless the interview set another). Check out that tip
  **without pinning the local trunk branch** (the primary clone often already has `master` checked
  out):
  ```bash
  git fetch origin "$TRUNK"
  git checkout --detach "origin/$TRUNK"
  gh stack init --base "$TRUNK" pr-1-<slug>
  ```
  `gh stack init --base "$TRUNK"` creates (or adopts) the first stack branch, checks it out, and
  records `$TRUNK` as the stack trunk. Do not `git checkout "$TRUNK"` here if another worktree
  already has it. Do not omit `--base` when `$TRUNK` is not the repo default.
- PRₖ (k > 1): while still on PRₖ₋₁ (the current top of the stack):
  ```bash
  gh stack add "pr-${k}-${slug}"
  ```
  This creates the next branch at the current HEAD, adds it to the stack, and **checks it out**.
  PRₖ₋₁ is no longer checked out here. Its branch holds exactly its planning commit; pass 2 will
  return to it, add its red commit, and rebase this successor on top. `gh stack add` cannot insert
  below an existing successor — a late placement change (softening node that should sit under a
  layer already submitted) is reconstruction, not another `add`. See the placement warning in
  Step 2b.
- Do **not** `git checkout -b` as a substitute for `gh stack init` / `gh stack add` — those commands
  are what keep `.git/gh-stack` tracking honest.
- Do **not** create a worktree per PR here. Two reasons, both from the `pr-stack` skill:
  - **A worktree pins its branch**, and git refuses to update a branch checked out elsewhere —
    pass 2 must be able to check every stack branch out **here**.
  - A worktree in this monorepo costs **~7 GB** once `node_modules`, `src/protogen` and the Python
    venvs exist. Six is ~42 GB. The branch is on the remote as soon as 4d finishes; recreating a
    worktree later is cheap (`gh stack checkout <PR#>`).
- Per-PR worktrees belong to whoever runs `/green`, created only for the PRs actually being worked
  — see Step 10.
- This worktree already has its dependencies. If it does not: `yarn install` plus package-level
  builds (the profile's build command (`.agents/profile/commands.md` § _Build a package_)) for the packages in scope — never a full-repo build.

#### 4b — Create this PR's PRD + changeset + initial discovery

- **Write this node's artifacts for its kind**, per the matrix in `references/plan-pr-stack-kinds.md` § _Node kinds — settle one per
  node_. Follow `.agents/skills/planning/references/planning-phase.md` **Step 4** (PRD) and **Step
  5** (changeset), scoped to **this PR only** — with the PRD step applying to a **behaviour-adding**
  node, and to a behaviour-changing node **only when the change is user-visible**. Each PRD's
  headline decisions go into Step 9's summary under **Decided without review**. A node that gets none writes `None — <kind>, no user-visible
  behaviour delta` in that slot rather than inventing one.
- **Start each changeset per the `pr-lifecycle` skill § _Start a changeset_**
  (`.agents/skills/pr-lifecycle/SKILL.md`), with the preset for this node's kind (`references/plan-pr-stack-kinds.md` § _Node kinds — settle one per node_);
  a `Workflow override` from the interview is written into the rows themselves. In commit 1 the
  Plan row is ✅ with today's date and what it wrote; every other row is ⬜. These rows are the node's dispatch — `/next`, `/yolo` and `/yolo-pr-stack` read the
  stage from it, not from this command.
- **A plan-page stack: every node's changeset carries `## Plan Page Tracker`** for the page item(s)
  that node delivers, and the publish TODOs (the Plan Page Tracker template comes from the profile's plan-source skill, `.agents/profile/tooling.md` § _Plan sources_): under the guardrail row, `Plan page: PR #<N> · draft listed by the pass-1
  publish` (ticked in commit 2, once the publish happened). The ready publish is not a TODO:
  `/pr-wrap` step 9 makes it once it readies the draft (`PR #<N> · ready for review`, the
  reconcile, the `--resolve` ids of the threads this node addresses). In manual mode each reads as advice to the developer.
- **Every node writes a changeset, whatever its kind** — that is not one of the variables. A stack
  node is picked up by an implementer or an agent holding none of this planning conversation, and the
  changeset is the only place its background, State A, State B, boundary, inherited dependencies and
  verification method exist.
- **`## Verification`** carries the rung settled in
  Step 1, the exact command a reviewer re-runs, the before-state and the required after-state. For a
  Feature node this points at the acceptance tests 6e will write; for a Refactor or a mechanical
  migration it is the recorded baseline **plus the evidence that baseline covers what moves**; for an
  infra node it is the deterministic command with its before-output. A V4 node carries
  `**Approved:** <who>, <date>` from Step 1. **A node with no verification method does not get a
  branch** — go back to Step 1 rather than cutting one and hoping pass 2 finds a proof.
- **The `**Complexity**` header line sizes the implementer:** `/yolo-pr-stack` reads it to size each implementer's model and effort; a node without one is sized by
  guesswork. Re-score it in commit 2 if
  the red step shows the node is bigger or smaller than planned.
- **Every changeset MUST carry a `## Stack Context` section** (template in `pr-stack/references/stack-context.md` § _Stack context lives in each changeset_):
  the stack name and **slug**, the **`Epic`** issue link (`#pending` in pass 1, filled in pass 2's
  Step 6g once Step 5's 3b has opened it — same back-fill as the PR number), this PR's position
  `k of n`, its **`Kind`** (the resolved
  `(Type, Behaviour)` pair) and its **`Workflow`** — the preset name and the pass-2 route — plus a
  **`Workflow override`** line whenever the developer chose something other than the kind's
  default. Step 6c-route reads those lines to pick this node's red step; every row after the
  guardrail is read from the `[wf]` rows, which is why an override must be written into the
  rows as well. An override that exists only as prose in `## Decisions & Trade-offs` is
  invisible to both. Then its branch and base, its successor **branch** from
  the settled plan (or `none — top of stack`; never a predecessor — that changeset wraps and
  disappears first), the seam its boundary follows, its **owned API surface**, its **`### Green
  wave`** (`**Wave:** k of m`, its own **node number**, the nodes of that wave it can be greened
  **concurrently with**, the nodes it **blocks** and what each needs from it, and the real
  dependency edges as opposed to the branch line — **all in node numbers**, because no PR number
  exists at this point and a slot left for one is a slot nobody back-fills), its
  **`### Trunk-merge safety`** (production + local dev workflows when this PR merges alone; local
  dev data may break; production data only with Step 1 consent), and its **Greenable independently?**
  answer.
  **The wave and the greenability answer may not disagree**: `**Wave:** 1 of m` means startable now,
  which forces `Greenable independently? yes`; any wave above 1 forces a `no` naming the PR whose
  behaviour is missing. The wave is also the same decision as the `K/N` in this PR's title — if they
  contradict each other, the line was not derived from the waves; go back to Step 1 question 8.
  **State this PR's own row only** — its wave, its concurrency, what it blocks. Never a sibling's
  status; that is the shared manifest returning. This replaces the shared manifest: it is created with the
  PR, wrapped with the PR, and deleted with the PR. The PR's own number and URL are not known
  yet — leave that slot as `#pending` and fill it in pass 2 (Step 6g), in the same commit as the
  red step, so the PR keeps exactly two planning commits.
- **`## Prerequisites` is per node**: only what Step 2b found relevant to **that node**, with a
  **Restructure Prerequisite** block only when the fix is a restructure inside this node's own
  files. A ⛔ blocking item also earns a TODO under the row that clears it.
- **Every node above a systemic restructure node MUST carry
  `## Inherited Restructure — expect rewrite`** (template:
  `pr-stack/references/restructure-node.md` § _A restructure node_): which node restructures what, that **this node is
  planned against the pre-restructure structure on purpose**, and that repairing the fallout is a
  follow-up commit on this branch after its next `/pr-stack-rebase`. Without this section the
  implementer reads the breakage as a mistake and "fixes" it by editing the restructure node.
- **Every changeset except PR₁'s MUST carry an `## Inherited Dependencies — do not implement here`
  section** (template: `pr-stack/references/independence.md` § _Declaring inherited dependencies_): each predecessor-owned symbol this PR builds on, who
  owns it, that it is a stub during this PR's green, what this PR does instead, and a
  **Greenable independently? yes/no** line.
  Describing inherited state in _State A_ is not a substitute — State A says what exists, this says
  what the implementer must **not** build. Whoever runs `/green` reads the changeset, and the
  changeset is the only place this is written.
- **Forward-only, own files only.** Name this PR's successor **branch** in this changeset (settled
  in Step 3). Do **not** edit the predecessor's changeset or PRD from this branch — those files are
  inherited; a commit here would put the predecessor's docs in this PR's diff and conflict when
  the predecessor wraps and deletes them. The predecessor already named this branch as its successor
  before `gh stack add`. Successor GitHub URLs are reported in Step 9, not stamped into predecessor
  docs.
- Tick the Plan row's first TODOs in this PR's changeset (`Record initial discovery`,
  `Cross-check <package-dir>/docs/todo/ and <package-dir>/docs/code-issues/`, `Create/update PRD documentation`,
  `Create changeset`). A node whose kind warrants no PRD — every behaviour-preserving node, and a
  bug fix or migration with no user-visible delta — writes `None — <kind>, no user-visible behaviour
  delta` in that slot rather than inventing one. Nest the plan-derived TODOs under their rows now
  (milestones under Green; under Wrap `Verification executed — result recorded` — the one TODO every
  node owes at wrap — plus the optional `/pr-wrap` steps this node needs, `.agents/skills/code-cleaning/references/pr-wrap.md` § _Workflow row_). This PR's
  `{slug}-initial-discovery.md` must exist next to the changeset — copy the Step 2 whole-work
  file into it as Exploration 1 (full dump), then append any PR-specific follow-up. Do **not**
  delete the whole-work source until every planned PR has its companion.

#### 4c — Commit the planning docs: commit 1 of this PR

- Stage **only** this PR's PRD, changeset and discovery companion — never the whole-work discovery
  file, never anything under `src/`. Never use `--no-verify`.
- This commit is the PR's plan. Pass 2 adds the red step as a **separate, second** commit; do not
  amend this one later.
