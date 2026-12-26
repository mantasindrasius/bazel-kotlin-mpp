# `/split-pr-to-stack` — register, changesets, titles, epic

## Step 6: Register the stack — MANDATORY

The stack is not delivered until GitHub knows the new order. `gh stack add` / additive `link` will
**append B2 on top of the current top**, which is wrong. Recreate with an explicit **linear**
bottom-to-top list: A (if in this stack), B1, B2, then the chain `C D …`. **Never** put sibling
heads in that list.

**Immediately before `unstack` / `init` / `sync` / `submit`:** re-read `git worktree list`. The
pin-set from Step 1d (trunk, A, B1, B2, every chain member) must all be free, **including this
worktree** — check out a non-pin-set ref (detached `origin/<trunk>` is fine) first. Do not unstack
while any of them is pinned.

**PRs do not exist yet** (typical no-PR split, or B2 not yet opened):

```bash
gh stack init <A-if-it-is-in-this-stack> <B1> <B2> <C> <D> ... --base <trunk-of-this-stack>
gh stack view                    # confirm A → B1 → B2 → C → D, no ⚠
gh stack submit --auto           # creates missing PRs as DRAFTS; never --open
```

`--base` is the trunk **below** the bottom PR of this stack (usually `master`). If A is itself an
open PR in an existing stack, A belongs **in the `init` list**, not as `--base`. Do not start a
second stack whose bottom is A while A already lives in another stack — adopt the predecessor's
stack so there is one chain.

**PRs already exist** and the stack is **already registered**:

`submit` / `link` are **additive** (new PRs go on top; they will not insert B2 between B and C).
**Ask** to recreate the stack object. Explain: the PRs stay open; only the stack grouping is
rebuilt. `gh stack unstack` without `--local` removes the GitHub stack object — that is the point,
and it needs explicit consent (`references/landing.md` § _Golden rules for landing_, rule 7). Then:

```bash
gh stack unstack                 # after consent AND after the pin-set is free
gh stack init <A...> <B1> <B2> <C> <D> ... --base <trunk>
gh stack view
gh stack sync                    # all PRs exist: restack + link, does not flip draft state
# If B2 still has no PR, use `gh stack submit --auto` instead of sync.
```

If the user **refuses** to unstack: still complete Step 5 (PR bases are what reviewers see) and
report that the GitHub stack object still has the old grouping. Do not pretend the stack is
registered in the new order.

**PRs already exist** but there was **no** registered stack: `gh stack init` … then `gh stack sync`
(or `submit --auto` if B2 has no PR yet). No unstack. Same pin-set rule.

Confirm:

```
✓ Stack created on GitHub with N PRs
```

Then `gh stack view` — order is `A → B1 → B2 → [C → D → …]`, every row `○` or `◎`, **no ⚠**.

Verify each PR shows **only its own files**:

```bash
gh pr view <N> --json number,isDraft,baseRefName,changedFiles \
  --jq '"#\(.number) draft=\(.isDraft) base=\(.baseRefName) files=\(.changedFiles)"'
```

B1's base is A, B2's base is B1, C's base is B2, D's base is C. A file count on C that includes B2's
work means C was not retargeted. A file count on D that includes C means D was not rebased onto the
new C (or was wrongly retargeted onto B2).

## Step 7: Update changesets (when they exist)

There is no shared `STACK-*.md`. Each PR's own changeset carries `## Stack Context`.

- **B1** (existing changeset, if any): successor is now B2 (not C). Add `## Successor PRs` linking
  **forward** to B2's docs. Owned API surface = the B1 slice.
- **B2**: new (or split-out) changeset, started per the `pr-lifecycle` skill § _Start a changeset_, with
  `## Stack Context` (base B1, successor C or `none`) and `## Inherited Dependencies — do not
  implement here`. Do **not** link back to B1's docs (forward-only rule). Its `[wf]` rows are a copy
  of B's, each TODO kept with the half whose slice it belongs to, each status set by what B2's slice holds (`pr-lifecycle` skill § _Step contract_, step 2); its Wrap row
  readies draft `#<N>`. B1 keeps B's rows, re-checked against its slice the same way.
- **C**: **Base** becomes B2. Do not add a back-link to B1/B2 docs.
- **D, …**: base unchanged (still the previous chain member). No back-links.

**Both halves need a `### Green wave`** — a split is where a wave most often changes, because the
whole point of most splits is that the bottom slice is startable and the top one is not:

- **B1** keeps B's wave when its own slice needs no predecessor behaviour. If B was above wave 1
  _because of work that went into B2_, B1 drops to the wave its remaining needs allow — usually
  wave 1, and that is the throughput the split bought.
- **B2** sits one wave above whatever behaviour it now needs from B1, and lists B1 under the
  dependency edges. If B2 needs nothing from B1 at _behaviour_ level, both stay in the same wave and
  say so — same wave, one above the other in the line, is normal after a flattening.
- Each changeset states **its own** wave only, and `Concurrent with:` / `Blocks:` are updated on the
  PR that owns the row. `m` (the wave count) changes only if the split created a new wave.
- **Written in node numbers** (`n1 … nN`), as everywhere else. A split **inserts a node**, so every
  node above B2 shifts by one — the same shift their `K/N` titles get. Their wave rows are stale by
  that amount; each PR owns its own row, so report which need re-checking rather than editing them
  from here. Where the dependency is on what an already-open slice actually **contains**, write the
  PR number alongside the node: `n3 (#2403)`. See the `pr-stack` skill § _Node numbers_.
- Keep each half's wave consistent with its `Greenable independently?` line: wave 1 ⇔ `yes`.

A split does **not** re-derive the whole stack's line — the branches already exist. If it leaves a
wave no longer led by its blockers, report that to the user rather than silently reordering.

If there is no changeset, do not invent a full `/plan-pr-stack`. Report the gap; the GitHub stack
object is the topology source of truth.

Commit changeset updates on the branch that owns them, then push. Never `--no-verify`.

## Step 8: Retitle B1 and B2, and renumber the whole stack — MANDATORY

A split changes `K` for everything above B and `N` for everything in the stack, so every title's
trailing `(#<slug> K/N)` is now wrong. A stale position is read as fact, so this is not optional.
See `references/pr-titles.md` § _PR titles_.

1. **Read the slug** from any changeset's `## Stack Context`. It was chosen at planning and does not
   change when a stack is split — B1 and B2 belong to the same stack B did.
2. **B1 keeps its PR number and gets a new subject**: it now delivers only the bottom slice, and its
   old title described the whole of B. Rewrite it to what B1 actually ships.
3. **B2 gets a title for the top slice**, same slug, position `K+1`.
4. **Renumber every other open PR** in the stack — subject unchanged, trailing group only.

```bash
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
gh api -X PATCH "repos/$repo/pulls/<pr>" \
  -f title="<type>(<pkg>): <subject> (#<slug> <K>/<newN>)" --jq '"#\(.number) → \(.title)"'
```

Use `gh api`, not `gh pr edit --title` (Projects-classic GraphQL fault in some GitHub organizations).
**Skip merged PRs.** Their titles are already commits on `master`; editing the PR page only suggests
history was corrected when it was not.

Subjects must state the delivery **as shipped** — never `red`, `stubs`, `WIP`, `phase N`. Everything
after `: ` must be ≤ 100 characters including the trailing group.

## Step 8b: Revise the stack's epic — MANDATORY

Before syncing: (1) **B2's changeset** gets the same `## Stack Context → Epic` link as B1's — commit
and push it (a new commit, never an amend) rather than leaving it in the worktree; (2) **B2's PR
description** gets a `## Stack` block with `**Kind:**` — `issue sync` takes each node's kind from
it and refuses the whole sync for a PR without one; (3) B2's branch must be `pr-<k>-<slug>` (see
Step 2) or the sync cannot see it.

The split adds node B2, changes B1's scope and moves every later `K/N`. If the stack has an epic
issue (label `stack-epic`, linked from each PR's `## Stack` block), update its fenced DAG block
in this run, per `references/epic.md` § _The epic must be correct, and every command that changes the stack revises it_: the new node, B1→B2 and B2→C line
edges, **each dependency edge that pointed at or from B re-pointed to whichever slice actually
carries the dependency**, and every renumbered title. Run `issue sync <slug>`, then verify the waves
derived from the block still match the PRs' `Wave k of m`. Report the epic URL and what changed. No
epic on a stack that should have one: say so and offer `/plan-pr-stack`'s 3b — never skip silently.

## Output

```markdown
## Split PR → stack complete

### Topology

A (`<A>`) → B1 (`<B>`, PR #<n1>) → B2 (`<B2>`, PR #<n2>) → C (`<C>`, PR #<n3>) → D (`<D>`, PR #<n4>)

### GitHub

- Stack registered: yes/no — `gh stack view` (quote the created-with-N-PRs line)
- B1 is the original PR (kept): #<n1>
- B2 opened with base B1: <url>
- Direct successor retargeted onto B2: C
- Chain rebased onto new parents (bases unchanged below C): <D, …>
- Siblings left outside this stack: <none | list>
- Each PR `changedFiles` is its own slice: ✅/❌

### Invariant

- `git diff orig_B B2` empty: ✅
- No ⚠ in `gh stack view`: ✅

### Backups (FROZEN)

- `backup/<B>-<ts>` @ <sha>
- chain backups…

### Docs

- B1 / B2 / C Stack Context updated (base, successor, **green wave**): ✅ / none existed
- whether the split moved either half into a different green wave, and whether each wave is still
  led by its blockers

### Open

- Each half's remaining work is its own changeset's `## Workflow`; worktrees only for PRs being implemented
- Successors that were force-pushed may need `#skipreview` if an approval was dismissed
- Further slices: `/split-pr-to-stack` again on B1 or B2 (this command is two layers only)
```

## Recovery

```bash
git checkout backup/<B>-<ts>
# restore B, delete the failed B2 if needed
git branch -D <B2>
```

Do **not** delete B2 while any open PR still bases on it (C may). Retarget those PRs back to B
first. This command should not delete B at all.

## Rules

- **`gh stack` is required.** Never substitute a chain of `gh pr create --base` for a stack.
- **Never `--open`** on `gh stack submit` here; new PRs are drafts. Existing draft state stays.
- **Never `gh stack add`** to insert in the middle. **Never `gh stack modify`** (TUI, cannot split).
- **Never `gh stack unstack`** without explicit consent, and never while the pin-set is pinned.
- **Never delete a branch** an open PR still bases on.
- Keep B's existing PR as B1; create B2; retarget **only** the direct stack successor onto B2;
  rebase the rest of the chain onto their existing parents' new tips.
- **Stop on siblings** — two PRs with the same base are not one `init` list.
- **Exactly two layers** per invocation. Fetch remote heads before `rev-parse` / `checkout`.
- B2's tree **equals** original B before any successor rebase.
- Resolve A — never silently use `master`.
- Free trunk, A, B1, B2, and the whole chain before `unstack` / `init` / `sync`.
- Never `--no-verify`, never plain `--force` (use `--force-with-lease`).
- Do not add the `tmp/split-pr-stack-*.md` document to git.

## Related

**Commands**: `/split-branch` (sibling branches, not a stack), `/plan-pr-stack` (plan a stack from
scratch), `/add-to-pr-stack` (new draft PR on the tail, do not split), `/follow-up-branch` (branch
only on top, do not split), `/pr-stack-rebase`, `/repoint`, `/merge`, `/pr`
**Skill**: `pr-stack` (`.agents/skills/pr-stack/SKILL.md`)
**GitHub docs**: <https://gh.io/stacks>
