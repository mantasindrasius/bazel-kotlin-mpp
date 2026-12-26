# `/yolo-pr-stack` — the pipeline per ready node

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## The pipeline, per ready node

### 0 — Ephemeral worktree

```bash
W="$(dirname "$PWD")/yolo-<slug>-n<k>"        # a sibling of the planning worktree
git fetch origin pr-<k>-<slug>
git worktree add "$W" pr-<k>-<slug>            # must succeed: nothing pins the branch
git -C "$W" status --porcelain | grep -v '^?? '   # must be empty
git -C "$W" rev-list --count origin/pr-<k>-<slug>..HEAD   # must be 0
(cd "$W" && <the profile's install command> && <the profile's build command>)   # .agents/profile/commands.md § Install dependencies, § Build a package — each package in scope; never a full-repo build
```

If the add is refused because the branch is pinned, **stop that node** and mark it `stopped:0` —
somebody is working on it. Do not `--force` and do not make a second copy.

### Binding a subagent to the worktree

The Agent tool has no working-directory parameter, and `isolation: "worktree"` would cut a fresh
branch, which is the opposite of what is wanted. Bind in the prompt, and say all of this:

- **First action:** `cd <W>` and confirm `git rev-parse --show-toplevel` is `<W>` and
  `git branch --show-current` is `pr-<k>-<slug>`. Stop if either differs.
- Every file path is absolute and under `<W>`. Every Bash call starts with `cd <W> &&`, because the
  shell may not persist. Never touch the planning worktree or any other worktree.
- Work **this branch only**: no `gh stack sync`, no `gh stack rebase`, no `gh stack submit`, no cascade
  rebase. `/pr-stack-rebase` in single mode is the only rebase. Never amend, never `--no-verify`.
- The branch is a stack member and a successor's base: **commit and push** before reporting.
- Run the rows named in the brief **as `/yolo` runs a row** (`.agents/skills/pr-lifecycle/references/yolo-runner.md` § _The loop_, steps 1–4): grep the rows before each row, run its command's file end to
  end with the row's tags, and confirm the row reads ✅ or ➖ in the committed rows (after the wrap,
  in the PR body, or the wrap commit's message until a PR exists, per the skill's step contract
  step 1) before the next. A row that halts ⛔ ends the
  stage. The halts listed in `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_ apply unchanged.
- **Modifiers: `#yolo`** (plus any the request carries), on its own line in the brief
  (`behaviour-modifiers` skill § _Passing modifiers down_): never ask, record a question as a
  deferred answer and report `❓ question` instead of acting on it, and bound every tool output.
- **Migration:** when the node's changeset has a `**Migration**` header line, copy it to its own
  line under the modifiers line (`behaviour-modifiers` skill § _Not modifiers — migration tags_).
  The `[W]` stage scores it (`/pr-wrap` step 7.4).
- Report in the format of `references/yolo-reports.md` § _Subagent report format_, and nothing else.

Fork-style context is not needed and costs tokens. Use a **fresh** subagent for `[G]` and a **fresh** one for `[W]` (stage `[F]` continues `[W]`'s agent, see below) with the brief
above, the PR number, the changeset path, and the rows to run. Do not paste the whole of these references.

### Stage G — the Green row

Run the node's **Green row** (and any ⬜ row before the Wrap row) in `<W>` — whatever command it
names: `/green`, `/green-100`, `/code-restructuring`, `/plan-tdd-migration`. On a stack branch the
row's command commits and pushes its work. Its halts end the stage: nothing red, a planned-scope
deferral, a stack gate (ancestor functionality, a leak in `origin/<base>..HEAD`, unplanned
deletions), tests or type-check still red.

**Model and effort.** From the changeset's complexity score — `references/yolo-sizing.md` § _Sizing every subagent — model and effort, always stated_. Pass both
`model` and `effort` on the Agent call and announce the choice first.

### Stage W — the Wrap row

Start only when `[G]` reported ✅ and pushed. Run the node's **Wrap row** (`/pr-wrap`) in `<W>`. Under
the step contract it applies every cleanup, Minor included, decomposes files this PR pushed over their limit (500 production / 1000 test)
lines, solves every code issue this PR added, decides each TODO and lists it in its summary, wraps
the docs, retitles, and marks the draft ready — without asking.

**Stack-shared files are the one thing the brief adds.** `/pr-wrap` step 4 splits a file that other
stack PRs also modify and then cascades a rebase over the whole tail, each layer in its own
worktree. That cannot run here — sibling pipelines have those branches pinned. So the brief
overrides it: **do not split a stack-shared file**; record it in the file's
`<package-dir>/docs/code-issues/` record (its history row: left for the sweep node) and list it in
the report. The sweep node splits it later. Every other file is decomposed now.

**An oversized, non-fluent test file** a node grew is decided by that node's share of it, as under
`/yolo` (`.agents/skills/testing/references/fluent-style.md` § _When a PR grows an oversized,
non-fluent test file_): ≥ one third of the legacy lines → `[W]` migrates it in the node (unless it is
stack-shared — then it is the sweep's); below → a `**Priority:** 1` record whose history row names
the sweep node.

**Model and effort.** `[W]`'s row for the node's complexity, raised by one when the `references/yolo-sizing.md` rule says so —
pass both `model` and `effort`, announce first.

### Stage F — post-wrap: `/fix-pr`, then Approve

Start only when `[W]` reported ✅. **Continue `[W]`'s own agent** with `SendMessage` (load it with
`ToolSearch("select:SendMessage")` if its schema is not loaded) — do not spawn a new one. Same context, same conversation: it already
holds the diff, the changeset and every cleanup decision, which is what makes its answers to review
comments accurate, and it is already bound to `<W>`. The message names the procedures and the stop
conditions below. Cursor: resume the same subagent the same way. Run, in `<W>`, the post-wrap `/fix-pr`
(Wrap step 9 already readied the PR; nothing here has a row or a TODO) **repeatedly**, until both
hold on the **current head SHA**:

- every check is terminal and passing, and
- every review thread is addressed — the main (non-nit) comments fixed or answered with evidence, per
  `fix-pr.md`'s reaction protocol.

One `/fix-pr` run already polls running checks and fixes failures as they appear, so the loop is for
what it hands back: a new push that restarts CI, a new comment, a bot re-review. Between rounds the
subagent re-reads the PR state; it does not sleep-poll. Its halts end the loop with a 🔴, and it
**never** retriggers a flaky check unprompted:

- a flaky or infra failure that needs a retrigger → ⛔ naming the retrigger;
- the same check failing on a **third** consecutive push → ⛔;
- a fix for one failure that keeps causing another → ⛔;
- **a round cap of 5.** A fifth round with the PR still not green is a ⛔, not a sixth try.

Then **`/yolo`'s Approve** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Approve_): wait out the checks on the head SHA,
sweep the threads once more, check every gate line, post `#skipreview`, observe `APPROVED`. A stack
member staying `BLOCKED` until its predecessors land is expected. **Then, with merge intent, `/yolo`'s
Land** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_, steps 1–4) for this node only: wait for every predecessor to merge, re-prove
the tip on its new base (`/fix-pr` and Approve again when it moved), re-check every gate, then
`merge-async` and wait for `MERGED`. A registered stack lands only through `merge-async` (`pr-stack`
golden rule 3), never through an `#automerge` comment or a regular merge, and never past a failing
check — optional (non-required) ones included; `[F]` treats a red optional check as a red check.
Without merge intent there is no Land here.

**Model and effort.** Whatever `[W]`'s agent already runs — a continued agent cannot change either. So `[F]`
has `[W]`'s model and effort, and there is no escalation or de-escalation; the announcement says
`continues [W]'s agent` with those values. A check that keeps failing or a thread arguing a design
point is what the round cap and the halts are for: the stage stops and reports.
If the agent is no longer resumable (context exhausted, harness restarted), start a fresh agent on
`[W]`'s row for the node, with the same brief, announce it, and say so in the ledger.

### 3 — Green: remove the worktree

The node is done when stage F ends with the green condition above and its Approve observed `APPROVED`. Then, from the **orchestrator**:

```bash
git -C "$W" status --porcelain | grep -v '^?? '            # must be empty — untracked build artifacts are expected
git -C "$W" rev-list --count origin/pr-<k>-<slug>..HEAD    # must be 0 — nothing unpushed
tools/worktrees/remove.sh "$W"                             # git worktree remove --force + prune, and its Bazel output base
```

The script stops the worktree's Bazel server and deletes its output base after the worktree, never a shared cache; while
a Bazel command still builds there it refuses (exit 3) and removes nothing — wait for it and run it again
(`references/worktrees.md` § _Delete a temporary worktree as soon as its branch is pushed_). (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.)

If anything is uncommitted or unpushed, do not remove: push it, or use `/abandon-worktree`. **Never
delete the branch** — it is the PR, and successors are based on it. Mark the ledger row `done`, then
run the dispatch again.

A **stopped** node keeps its worktree: it holds the diagnosis context, and the developer's answer
to its ⛔ row resumes it there. Say where it is.
