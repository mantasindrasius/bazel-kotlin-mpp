# Stack branch pre-run for `/green` and `/green-attack`

Shared by both commands. `/green` reads it as written; the variant for `/green-attack` closes the file.

## Step 0 — If This PR Is Part of a Stack: Pre-run (HARD GATE)

Detect **before** reviewing tests or writing code. Bind every check to **this branch**. A
`Stack Context` in some other PR's changeset does not make this branch stacked. An empty
`git branch --show-current` (detached HEAD) is **not** a match — do not grep with it.

```bash
BRANCH=$(git branch --show-current)
# 1. Registered stack that includes this branch (fails if this branch is not in a stack)
gh stack view 2>/dev/null | grep -F "$BRANCH"
# 2. This branch's own changeset: same file has ## Stack Context AND this branch name
#    (skip when BRANCH is empty)
if [ -n "$BRANCH" ]; then
  grep -l "## Stack Context" docs/<area>/1-WIP/*.md 2>/dev/null \
    | xargs grep -l --fixed-strings "$BRANCH" 2>/dev/null
fi
# 3. This branch's open PR is based on another stack branch (not trunk)
gh pr view --json baseRefName --jq .baseRefName 2>/dev/null
```

**Stack branch** if (1) lists `$BRANCH`, or (2) returns a file, or (3) returns a base that is not
`master` / `main` / the repo default trunk. Load the `pr-stack` skill
(`.agents/skills/pr-stack/SKILL.md`) and run **0a then 0b before step 1**.

If none of those hit, skip this section — this is an ordinary branch.

Do **not** `grep -l "Inherited Dependencies"` or `grep -l "Stack Context"` across `1-WIP` without
requiring this branch's name in the same file.

### Step 0a — Rebase first with `/pr-stack-rebase`

Run **`/pr-stack-rebase`** (this branch only) and follow `.agents/commands/pr-stack-rebase.md`.
A ⚠-free `gh stack view` is **not** a skip: this PR must be fully in sync with the latest pushed
ancestor implementation before it starts greening. If the branch is already on the latest base tip
and `origin/<base>..HEAD` is this PR's commits only, that command verify-and-publishes (no rewrite, but it
pushes the branch if the remote lacks this state); that still counts as having run it. **Greening
starts only after the rebased state is on the remote** (`/pr-stack-rebase` Step 4b).

Do **not** start implementation on a stale parent. Do **not** run `gh stack sync` /
`gh stack rebase` from this worktree.

### Step 0b — Ancestor-functionality gate (MUST halt if unmet)

After the rebase, check that **functionality this PR depends on from ancestor PRs is implemented**.
A stacked branch inherits predecessors' **code**, including their stubs. Compiling against a stub is
not the same as depending on its behaviour.

1. Read this PR's changeset: `## Inherited Dependencies — do not implement here` and
   `## Stack Context` → **`### Green wave`** and **Greenable independently?**. The wave is the quick
   read — `**Wave:** 1 of m` means this PR was planned as startable now; any higher wave names the
   predecessor behaviour it waits on. It is a _plan_, though, and this gate is the _fact_: if the
   two disagree, the tree wins and the wave is wrong. Correct it in this PR's changeset.
2. After rebase, inspect each predecessor-owned symbol this PR uses in the current tree. A symbol
   is **still unimplemented** when its body is a planning stub: `NotImplementedError`, a typed
   placeholder, or `TODO(pr-<ancestor>)`.
3. This PR **depends on that functionality** when any of the following is true:
   - The changeset says **Greenable independently? no — blocked by n\<j\>** (node numbers, not PR
     numbers — see the `pr-stack` skill § _Node numbers_; `n<j>` is branch `pr-<j>-<slug>`) and that
     node still owns those stubs.
   - This PR's tests drive the **real** predecessor object (not a test double) and would need its
     behaviour — not merely its signature — to pass.
   - The Inherited Dependencies table describes a runtime call that needs the ancestor's real
     behaviour, not compile-only use of the type.
4. Compile-only use is **not** a dependency on implementation: coding against the stub's signature,
   or injecting a double at the test seam, is how an independently greenable PR proceeds while the
   ancestor is still a stub. Those cases pass this gate.
5. If this PR **does** depend on ancestor functionality that is still a stub: **halt the row ⛔. Do
   not implement anything.** Result and the summary's _Needs you_ state:
   - which symbols are still stubs, with file:line;
   - which ancestor PR owns each (number, URL, branch);
   - why this PR needs the real behaviour (which tests / greenability line);
   - that you will **not** implement a predecessor-owned symbol from here.

   The options, for example: a) wait for that ancestor's Green row to land and re-invoke; b) inject
   doubles and proceed as independently greenable; c) drop or rescope the blocked tests; or another
   instruction the developer gives on re-invocation. Do not pick for them. Do not silently continue.

An undeclared dependency is the same halt: if the changeset says independently greenable but the
tests actually require ancestor behaviour that is still stubbed, halt ⛔ — do not start greening
against a lie.

## Step 0 in /green-attack

`/green-attack` runs this same step 0, 0a and 0b before its step 1, with these differences:

- Detect before running tests or exploring.
- Exploration, not greening, starts only after the rebased state is on the remote (`/pr-stack-rebase` Step 4b). Never explore on a stale parent, and never run `gh stack sync` / `gh stack rebase` from this worktree.
- The 0b halt reads: halt ⛔. Do not explore or implement anything. The rest of the halt (what Result and _Needs you_ state, the options) is unchanged.
- Never implement a predecessor-owned symbol during exploration, even when filling the stub looks like the fastest way to learn.
