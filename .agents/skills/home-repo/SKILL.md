---
name: home-repo
description: >-
  The Home Repo pattern (Matt Pocock, aihero.dev): this repo is the home — sessions start here and
  reach sibling repos on demand. `.worktrees/` is the landing zone where sibling repos are cloned
  (it is gitignored, so foreign checkouts never pollute the tree). Resolves a colloquial repo name
  ("hotels") to its real slug (`wix-private/hotels`) by inference first — landing-zone checkout,
  local clones, known-org guess — then falls back to GitHub search under the org. Use when the user
  names a repo casually, asks to open, clone or work in another repo, or says `/home-repo` to
  inventory what has landed and re-sync the pointer registry.
user-invocable: true
---

# Home Repo — sibling repos land in `.worktrees/`

This repo is the **home repo**: it holds the shared skills, the steering docs and the tooling.
Sibling repos (departed projects, or repos that never lived here) are **not**
pointed at by absolute paths nobody updates — they **land** in `.worktrees/`, which is gitignored
and already the place checked-out copies of things live.

The skill has three jobs: **resolve** a colloquial name to a real repo, **land** the repo in
`.worktrees/`, and **record** the pointer so the next session skips the resolution.

## 1. Resolve

Given a colloquial name (the user's word for a repo: `hotels`, `the pdf one`, `rust-toolchain`),
walk this ladder and stop at the first hit:

| #   | Check                     | How                                                                                                                                                                                                                                                                                        |
| --- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1   | **Pointer registry**      | `## Other Repos` in the root `AGENTS.md` — a confirmed mapping is authoritative, use it                                                                                                                                                                                                    |
| 2   | **Already landed**        | an existing checkout under `.worktrees/` whose directory name matches the colloquial name or the resolved slug (`git -C .worktrees/<name> remote -v` to confirm)                                                                                                                           |
| 3   | **Local clone elsewhere** | `~/Code/<name>`, `~/Code/<org>/<name>` and any path named in the registry — reuse the existing clone's remote rather than re-deriving the slug                                                                                                                                             |
| 4   | **Known-org guess**       | `<colloquial>` → `<org>/<colloquial>`, the organization the profile's sibling-repos pointer names (`.agents/profile/layout.md` § _Sibling repos_); verify cheaply with `gh repo view <org>/<name> --json name,description,visibility` (or `git ls-remote git@github.com:<org>/<name>.git`) |
| 5   | **Search under the org**  | the inference fallback, when the guess misses or the name is fuzzy                                                                                                                                                                                                                         |

The known org comes from the profile's sibling-repos pointer, which names where this
repository's siblings live; without it, search broadly instead of guessing. Extend it from registry
entries and remotes you see; never hard-code an org list in this skill.

**Step 5 — search under `wix-private` when inference was not successful:**

```bash
gh search repos "<name>" --owner wix-private --json name,description,visibility,updatedAt
# if the search index is stale or empty:
gh repo list wix-private --json name,description,updatedAt --limit 200 | <filter locally>
```

Match on name first, then description. One unambiguous hit → use it. Several hits → present them
numbered with their descriptions and last-commit dates, and let the user pick; do not guess a
plural. Zero hits → say the name resolved to nothing under the org, ask for the slug or a
different org, and stop.

## 2. Land

- Clone with the SSH protocol into `.worktrees/<name>`:
  `git clone git@github.com:wix-private/<name>.git .worktrees/<name>`
- If the directory name is taken by one of this repo's own worktrees, land as
  `.worktrees/<org>-<name>` and record **that** path in the registry.
- An existing clone (Steps 2–3) is the landing: do not re-clone beside it. `git -C … fetch` when
  freshness matters, not as a habit.
- The landed repo is a **checkout, not a workspace**: it keeps its own AGENTS.md, remote, history
  and issue tracker. Read its AGENTS.md before changing it. Cross-repo features are planned from
  the session started here; edits happen in the landed repo, on its own branch.
- Several agents working one landed repo: a worktree per feature inside that clone — the same
  discipline this repo's `.worktrees/` already follows.

## 3. Record

When a resolution is confirmed (used, or the user picked it), append one line to `## Other Repos`
in the root `AGENTS.md` if not already there:

```md
## Other Repos

hotels (guest-facing app, wix-private): wix-private/hotels — lands at .worktrees/hotels
```

`<colloquial> (<what it is, owner>): <owner>/<slug> — lands at <path>`. The registry is a cache of
confirmed resolutions, not an inventory: add a line when a name resolves, fix a line when it
rotates, and never add a repo "for later" that no session has needed.

## Rules

- **Infer before you search, search before you ask, ask before you guess.** The ladder exists so a
  colloquial name costs the user nothing — but a wrong repo is worse than a question.
- **Only `.worktrees/` is a landing zone.** Never clone a sibling repo into the repo tree, into
  `~/Code` unprompted, or into another repo's checkout.
- **Deleting a landed checkout is an ASK** (repo rule: ask before deleting files) — another session
  may hold work there.
- **Pushing from a landed repo is the user's call** — clone, branch, commit, and report; never push.
- **Secrets stay where they are.** A landed repo's `.env` is its own; nothing migrates back here.
- **Session-start is unchanged.** This skill adds navigation for sibling repos; it does not move
  where sessions begin or how this repo's own worktree flow (`abandon-worktree`, `pr-stack`) runs.

## Related

**Skills**: the profile's sibling-repos pointer (`.agents/profile/layout.md` § _Sibling repos_) — the outbound direction: moving a
project out of here into its own `wix-private` repo, whose clone this skill then lands;
[`pr-stack`](../pr-stack/SKILL.md) — stacked-PR work, which the landed repo's own branch flow
follows.
**External**: [The Home Repo Pattern](https://www.aihero.dev/the-home-repo-pattern) — the source
pattern; note its differences: his pointers name bare local paths and his scale advice (per-area
pointer files past ~20 repos) starts **above** this repo's size, so the flat registry here is
enough.
