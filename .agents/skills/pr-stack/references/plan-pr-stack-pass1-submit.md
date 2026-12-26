# `/plan-pr-stack` — pass 1: submit each PR, then the checkpoint

Part of the `/plan-pr-stack` procedure. A step named here but held elsewhere: `references/plan-pr-stack-overview.md` § _Step map_.

#### 4d — Push and create the GitHub PR immediately, without waiting for the rest of the stack

The new **branch** must be on the remote as soon as this step finishes. Do **not** wait until later
layers are planned.

- **Push this branch first** — this does not need other stack branches free:
  ```bash
  git push -u origin HEAD
  ```
- **Do not run bare `gh pr create`.** `gh stack submit` is what creates the PR _and_ registers (or
  extends) the stack object. Creating PRs individually produces an unregistered chain.
- `gh stack submit` is stack-wide: it may try to push every stack branch. Before calling it:
  ```bash
  git fetch origin
  git worktree list    # if a predecessor appears in [brackets], it is pinned — skip fetch for it
  for pred in pr-1-<slug> … pr-<k-1>-<slug>; do
    git worktree list | grep -q "\[$pred\]" && continue
    git fetch origin "$pred":"$pred" 2>/dev/null || true
  done
  ```
  If a predecessor **is** pinned, do **not** `git fetch origin "$pred":"$pred"` (git will refuse).
  Try `gh stack submit` anyway — existing PRs are locked and should not be rewritten. If submit
  fails because that predecessor is pinned or a `--force-with-lease` is rejected: **halt** this node's Plan row ⛔.
  Do not `--force`. Do not `gh stack sync` / `gh stack rebase` from here. The pinned predecessor
  will also block pass 2 — ask for that worktree to be freed until this command's completion gate
  has run. The current branch is already on the remote from `git push -u origin HEAD`.
- Create this PR (and add it to the stack on GitHub):
  ```bash
  gh stack submit --auto        # non-interactive; NEW PRs are created as DRAFTS
  ```
  - `--auto` skips the editor, so `gh stack submit` leaves a title derived from the branch or the
    commit. **Replace it immediately** — a squash merge turns it into the commit message on
    `master`, permanently. Use the format from `pr-stack/references/pr-titles.md` § _PR titles_:

    ```
    <type>(<package>): <what this PR delivers> (#<stack-slug> K/N)
    ```

    The subject states the delivery **as shipped**, never the planning phase — no `red`, `stubs`,
    `failing tests`, `WIP`, `phase N`, `plan`. Everything after `: ` must be ≤ 100 characters
    including the trailing group.

    **`<type>` follows this node's kind**, not the stack's purpose: `feat` (Feature) · `fix` (Bug
    fix) · `refactor` (Refactor / restructure, and a migration that moves code) · `chore` (infra,
    toolchain, configuration migration) · `test` (test rebalance, test-style migration). A squash merge turns this into a
    `master` commit message permanently, so a `feat` on a behaviour-preserving node lands a false
    changelog entry that nobody can correct afterwards.

    ```bash
    repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
    gh api -X PATCH "repos/$repo/pulls/<N>" \
      -f title="<type>(<package>): <delivery> (#<slug> <K>/<N>)" \
      -F body=@<planned-body-file> --jq '"#\(.number) → \(.title)"'
    ```

    Use `gh api`, **not** `gh pr edit`: in some GitHub organizations it fails with _"Projects (classic) is being
    deprecated"_. Pass the body from a file (`-F body=@…`) so newlines and backticks survive. The
    body may say the PR is at its planning stage — the **title** may not.

  - **The body MUST carry this PR's green wave and the stack graph**, so an implementer sees them
    without opening the changeset. A reader who has to open five documents to learn whether they can
    start is a reader who starts anyway and finds out the hard way. Put it near the top:

    ```markdown
    ## Stack

    `#<slug>` — node **n<k>**, PR **<K> of <N>** · base `pr-<k-1>-<slug>` · [stack on GitHub](url)

    **Kind:** <Feature | Bug fix | Refactor | Migration | Infra | Test rebalance | Test style> —
    behaviour-<adds|changes|preserves> · `/green` here is `<`/green`|`/code-restructuring`>`
    **Verification:** V<n> — <the method, in one line> · `<the command a reviewer re-runs>`

    **Wave <k> of <m>** — <`startable now` for wave 1, or `waits on n<j>` for the behaviour it needs>
    **Concurrent with:** n<x>, n<y> — the rest of this wave
    **Blocks:** n<z> (<what it needs from this node>) · or `nothing`

        n1 → n2, n4, n5      n2 → n3      n5 → n6
        real dependency edges; the branch line is the waves concatenated, blockers first
    ```

    **The `Kind` and `Verification` lines are why the block exists at all for a mixed stack.** An
    implementer who opens a Refactor node expecting stubs and failing tests, or runs `/green` on a
    node whose green is `/code-restructuring`, has been told the wrong thing by the stack's shape.
    Both lines mirror the changeset (header `**Type**` and `## Verification`); the changeset is the
    committed home, this is the GitHub view.

    **Node numbers, not PR numbers.** The grouping was settled in Step 1 before any PR existed, and
    it is written the same way here and in the changeset — so nothing in this block is a slot
    waiting to be back-filled after submit, and pass 2 has nothing to renumber. Each node maps to a
    branch (`n4` → `pr-4-<slug>`) and to a position (`n4` → `4/N`), both of which a reader can
    resolve from `gh stack view`. Use a PR number only to point at the **composition of an
    already-open PR**, and then write it alongside the node: `n3 (#2403)`.

    The `**Wave <k> of <m>**` line and the changeset's `### Green wave` say the same thing. When
    Step 6g refines the wave, **edit this body in the same step** — a PR description promising
    "startable now" that the changeset has since demoted is worse than no wave line at all.

  - **Never pass `--open`** — it marks new _and existing_ PRs ready for review.
  - The first submit may create only PR₁ (no stack object yet; GitHub registers a stack at ≥2 PRs).
    That draft is still a real PR. Subsequent submits add the new PR to the existing stack
    (`✓ Stack created on GitHub with N PRs` / the stack grows).
- Verify this PR:
  ```bash
  gh pr view --json number,url,isDraft,baseRefName,changedFiles \
    --jq '"#\(.number) draft=\(.isDraft) base=\(.baseRefName) files=\(.changedFiles)"'
  ```
  It must be `draft=true`, based on its predecessor (PR₁ on `$TRUNK`), and show **only its own
  files** — in pass 1 that is its PRD, changeset and discovery companion, nothing else. A file
  count that includes a predecessor's docs means the base is wrong.
- **Note this PR's number and URL** for Step 6g — it is written into this PR's own changeset in
  pass 2, not committed now (a docs-only third commit would break the two-commit shape).
- **Do not keep a worktree for this branch.** This worktree will `gh stack add` the next layer.
  In pass 1, after this submit, this worktree does not come back to this branch; pass 2 returns to
  it **exactly once**, in stack order.

### Step 5: Pass 1 checkpoint — the whole stack is visible for the first time

Every planned PR is now a one-commit draft on GitHub. Before pass 2 touches any branch:

1. **Confirm a clean tree and that the top branch is pushed:**
   ```bash
   git status --porcelain | grep -v '^?? '        # must be empty
   git rev-list --count origin/$(git branch --show-current)..HEAD   # must be 0
   ```
2. **Confirm the stack (or the chain, if only PR₁ exists so far):**
   ```bash
   gh stack view
   ```
   For n ≥ 2, require the stack-created confirmation (quoted in Step 9) and **no `⚠` at all** — pass 1
   only ever appended a layer on top of the current tip, so nothing can be stale yet. A `⚠` here means
   somebody committed to a stack branch from elsewhere; halt that node's guardrail row ⛔ before pass 2 rewrites anything.
3. **Revise every PR title — MANDATORY.** Each was set in its own 4d, when the stack was still
   being planned: `N` was a projection, scope moved between layers, and `gh stack submit --auto` may
   have left a branch-derived title on any PR whose retitle failed. Read them all now, as one list:

   ```bash
   # `gh stack view` prints each branch's COMMIT SUBJECT, not the PR title — they differ, and the
   # commit subject is not what merges. Take the PR numbers from it and read titles from the PRs.
   for n in $(gh stack view 2>/dev/null | grep -oE 'pull/[0-9]+' | grep -oE '[0-9]+'); do
     gh pr view "$n" --json number,title,state --jq '"#\(.number) [\(.state)] \(.title)"'
   done
   ```

   Check every one against `pr-stack/references/pr-titles.md` § _PR titles_:

   - format `<type>(<package>): <what it delivers> (#<stack-slug> K/N)`;
   - **`<type>` matches that node's kind** — `feat` / `fix` / `refactor` / `chore` / `test`. In a
     mixed stack this is the check most often wrong, because the stack's purpose pulls every title
     towards `feat`;
   - the **same slug** on all of them — a typo makes one PR look like a different stack;
   - `K` ascending from 1, `N` equal to the **final** count, not the count when that PR was created;
   - the subject states the delivery **as shipped** — no `red`, `stubs`, `failing tests`, `WIP`,
     `phase N`, `plan`, and never a branch slug like `pr 4 production wiring`;
   - subject ≤ 100 characters after `: `, including the trailing group.

   Fix every one that is wrong, in the same run:

   ```bash
   repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
   gh api -X PATCH "repos/$repo/pulls/<pr>" \
     -f title="<type>(<pkg>): <delivery> (#<slug> <K>/<N>)" --jq '"#\(.number) → \(.title)"'
   ```

   Use `gh api`, not `gh pr edit --title` (Projects-classic GraphQL fault in some GitHub organizations). A title
   left wrong becomes a commit message on `master` that nobody can correct afterwards.

   **3b. Open the stack's epic issue — the DAG's home (MANDATORY).** Every PR
   now exists, so the settled plan can be emitted whole (see
   `pr-stack/references/epic.md` § _Epic issues_). Build the CLI, then run
   the tool's create with the stack slug and trunk (`.agents/profile/tooling.md` § _Stack epic_)
   (that launches the Tauri app):

   ```bash
   the stack-epic tool's build, if it needs one (`.agents/profile/tooling.md` § *Stack epic*)
   the profile's stack-epic tool's create for `<slug>` on `<trunk>` (`.agents/profile/tooling.md` § *Stack epic*)
   ```

   — which creates the GitHub epic issue (whole-scope prose + the canonical
   DAG block in the format the stack-epic tool defines, node numbers, waves, line, edges —
   exactly the decomposition the user approved) and prints its URL. Then stamp
   that URL into every PR body's `## Stack` block with the same `gh api -X
   PATCH` from 4d, so every implementer sees the epic beside the wave lines.
   The same URL goes into every changeset's `## Stack Context → Epic` (pass 2, Step 6g — the
   changesets are already committed, so it rides in each PR's second commit).
   If the CLI cannot be built or `gh` is not authenticated, **stop** and ask
   the user — never hand-write the DAG block by hand into an issue (a
   hand-written block is the stale-copy problem the epic exists to prevent),
   and never continue planning without an epic URL stamped on every PR.
   `issue create` takes each node's title from its PR and its kind from the PR body's `**Kind:**`
   line (the `## Stack` block). When a PR is missing either, it refuses with exit 2 and names that
   PR. Fix the PR's title or body and run it again.

   **`issue create` emits line edges only — it cannot write a dependency edge.** A fresh epic is
   therefore a linear chain with no waves, whatever the plan says. Immediately after creating it,
   follow `pr-stack/references/epic.md` § _The epic must be correct, and every command that changes the stack revises it_: add one `kind: dependency` edge per plan
   edge that gates a wave (not stub-level ones — `level` is ignored by wave assignment) to the fenced block only, run `issue sync <slug>`,
   and verify that deriving the waves from the block reproduces the planned waves and line. Do not
   report pass 1 until it does. The prose and the PR-body wave lines are not a substitute: the stack-epic tool
   reads only the block.

4. **Delete the Step 2 whole-work discovery source** — every planned PR now has its
   `{slug}-initial-discovery.md`. Path:
   `docs/<area>/1-WIP/{YYYY-MM-DD}-{stack-work-name}-whole-work-initial-discovery.md`. It was never
   staged, so this is dropping an untracked file — wrap of PR₁ must never be the thing that removes
   it. If any PR still lacks a companion (planning aborted), **keep** the file and stop here.
5. **Report pass 1 to the user** — the final title list with PR numbers and URLs, the branch/base of
   each, and the **green waves** — wave by wave, the PRs in it and which of them are startable the
   moment the gate passes. State plainly that **no node's Green row is eligible yet**: the drafts are
   plans, and pass 2 is about to rewrite every branch above PR₁. Report each PR's **kind** and
   **verification rung** alongside its title — that is what tells the reader which of these drafts
   will carry stubs and failing tests and which will carry a plan and a baseline. Then continue into
   pass 2.
6. **Plan-page stack only — one publish for the whole stack.** Every draft PR now has its
   number: put `PR #<N> · draft` next to every planned item in a **single** deploy
   the profile's plan-source skill's publish procedure (`.agents/profile/tooling.md` § _Plan sources_), or, in manual mode, put the complete list of marks in
   the pass-1 report under **Needs the developer**. Each node's commit 2 ticks its guardrail-row
   plan-page TODO with the deployment id. A refused deploy halts nothing in the plan: switch to manual,
   say why in the report and in each `## Plan Page Tracker`.
