# PR titles

## PR titles — the delivered state, the stack slug, and the position

A PR's title is not a label on a work-in-progress branch. On squash merge it **becomes the commit
message on `master`**, permanently, and that is the only form most people will ever read. Two
consequences follow, and both have already bitten this repo:

```
4c428f7bc feat(example-server): proto-derived tool schemas — machinery and red tests (1/6) (#2134)
177658c04 feat(example-training): M1c stubs + red tests — LoRA + SFT backends (#2062)
1c8a87d95 feat(example-training): M1b stubs + red tests — embedding + linear probe (#2061)
```

Those PRs shipped working features. `master`'s history says they shipped stubs, because nobody
retitled between planning and merge. **A merged PR's title cannot be fixed** — retitling the PR
afterwards changes the PR page and leaves the commit untouched.

### The format

```
<type>(<package>): <what this PR delivers> (#<stack-slug> K/N)
```

Example, for a six-PR stack whose slug is `tool-surface`:

```
feat(example-server): capability-aware operation and shape catalogue (#tool-surface 3/6)
fix(example-server): wire file access and report detections from prepare_file (#tool-surface 4/6)
```

**Type and scope stay exactly the repo's existing conventional-commit form.** The scope is the
package and nothing else, so anything that parses it — CI checks, changelog tooling, release notes —
sees what it has always seen. All stack metadata lives in one trailing group instead.

**`<type>` follows the node's kind**, so the stack reads as the mix of work it actually is:
`feat` (Feature) · `fix` (Bug fix) · `refactor` (Refactor / restructure) · `chore` (infra,
toolchain, mechanical migration — `refactor` when the migration moves code rather than
configuration) · `test` (test rebalance, test-style migration). A `feat` on a behaviour-preserving node lands a false
changelog entry on `master`, permanently.

**`#<stack-slug>`** identifies which stack a PR belongs to. Several stacks are usually open at once
in this repo, all touching the same packages; without it, `feat(example-server): …` on two open
PRs says nothing about whether they are related, sequenced, or independent. The slug is:

- **short** — one or two words, kebab-case, no date and no ticket number;
- **associative** — it should mean something to somebody skimming a PR list six weeks later.
  `tool-surface`, `connect-transport`, `model-acquisition` are good; `stack-3`, `mh-refactor`,
  `phase-two` are not;
- **chosen once, at planning**, and **never changed** — it is how the stack is recognised, so
  renaming it mid-flight loses the association it exists to create;
- **recorded in every changeset's `## Stack Context`**, which is where a later command reads it from.
  There is no shared manifest, so the slug lives in each PR's own row like everything else.

**In a PR streak the group carries the stack letter.** A node of a streak
(`.agents/skills/pr-streak/SKILL.md` § _Titles_) uses the **streak** slug, `K` its node number across
the whole streak, `N` the streak's node count, and — on a stacked node only — its stack's letter right
after `K`: `(#agent-tools 6b/9)` is `n6`, stack `b`; a one-off node of the same streak is
`(#agent-tools 3/9)`. Renumbering a streak retitles every open PR of the streak, in every unit.
(Local edit — PR streaks: `.agents/profile/local-edits.md`.)

**`K/N` closes the group**, always last **in the PR title**. It is what tells a reviewer that #2139
is the fourth of six and cannot merge before three others — which a base-branch name does not say,
and a GitHub stack widget does not say in a notification e-mail.

**On `master` it is not last, and that is expected.** GitHub's squash merge appends ` (#<pr>)` to the
subject, so the commit lands as:

```
feat(example-server): capability-aware operation and shape catalogue (#tool-surface 3/6) (#2138)
```

Two groups, and they say different things: `(#tool-surface 3/6)` is the stack and the position,
`(#2138)` is the pull request GitHub merged. Do not try to pre-empt the second by leaving it out of
the first, and do not treat its presence as the format having been broken.

### The subject states what the PR delivers, in its finished state

Write the title for the reader of `git log` on `master`, who will never know a planning phase
happened. It names the capability as shipped:

| Instead of                             | Write                                                                             |
| -------------------------------------- | --------------------------------------------------------------------------------- |
| `…: machinery and red tests (1/6)`     | `…: derive tool argument schemas from proto descriptors (#tool-surface 1/6)`      |
| `…: stubs + red tests — LoRA backends` | `…: LoRA and SFT training backends (#training-backends 3/5)`                      |
| `pr 4 production wiring`               | `…: wire file access and report detections from prepare_file (#tool-surface 4/6)` |
| `…: catalogue honesty (3/6)`           | `…: capability-aware operation and shape catalogue (#tool-surface 3/6)`           |

**Never** put a TDD phase or process artifact in a title: `red`, `green`, `stubs`, `failing tests`,
`WIP`, `phase 1`, `M1c`. Those describe where the work was when the branch was cut, not what the
branch delivers. **Never** let a title be a branch slug (`pr 4 production wiring`) — that happens
when a tool derives one and nobody replaces it.

The changeset's own Summary section is usually the best source: it already says what changes, in one
or two sentences, in delivered terms.

### The subject cap is real, and squash merge spends part of it

`.husky/commit-msg` enforces `^(feat|fix|…)(\(.+\))?: .{1,100}$`. Everything after `: ` must be
**≤ 100 characters, including the trailing `(#slug K/N)`** (or `(#slug sweep)` for a sweep node) —
and GitHub then appends ` (#<pr>)` on squash merge, so the commit that lands is roughly **8
characters longer** than the title you set. Budget for it. `.github/workflows/docs-wip-wrap-check.yml`
enforces the title rules on every ready PR (including title edits), and you can run the exact same
check locally before setting a title:

```bash
the profile's PR-title check (`.agents/profile/commands.md` § *PR readiness checks*), given `--title "$title" --stack "$slug $K/$N"` if it takes them
```

### Who sets and who fixes a title

| Moment                     | Command                                  | Obligation                                                                                                                                                                                    |
| -------------------------- | ---------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| PR created during planning | `/plan-pr-stack`, `/add-to-pr-stack`     | Set the full format immediately. The subject states the _planned_ delivery — write it as shipped, not as "stubs for".                                                                         |
| A layer is added or split  | `/add-to-pr-stack`, `/split-pr-to-stack` | **Renumber every PR in the stack** (see below).                                                                                                                                               |
| Before ready for review    | `/pr-wrap`                               | **Re-read the title and correct it** to what the branch actually delivered. Scope drifts during green; the title written at planning is a guess, and this is the last moment it can be fixed. |

`/pr-wrap`'s check is the load-bearing one. Everything else is a default that a green phase may have
invalidated.

### Renumbering when the stack changes shape

`K/N` is only true for one stack shape. Adding a layer changes `N` for **every** PR; splitting one
changes `K` for everything above it. A stale `2/6` on a seven-PR stack is worse than no number,
because it is read as fact.

So the commands that change the shape own the renumber, and must do it in the same run:

```bash
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
# For each PR in the stack, bottom-up, with its new K and the new N. Subject unchanged —
# only the trailing group moves.
gh api -X PATCH "repos/$repo/pulls/<pr>" \
  -f title="feat(<pkg>): <unchanged subject> (#<slug> <K>/<N>)" --jq '"#\(.number) → \(.title)"'
```

Use `gh api`, **not** `gh pr edit --title`: in some GitHub organizations the latter fails with
_"Projects (classic) is being deprecated"_ — the same GraphQL fault that affects `gh pr edit --base`
(`references/landing.md` § _Golden rules for landing_, rule 5).

**Do not renumber a merged PR.** Its title is already on `master` and the PR page no longer matters;
editing it creates the false impression that history was corrected. Leave it, and let `N` refer to
the stack as planned.
