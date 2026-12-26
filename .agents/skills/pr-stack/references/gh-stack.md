# The `gh stack` tooling and the registered stack object

## Required tooling — the `gh stack` extension

GitHub supports stacked PRs officially through the **`gh stack`** CLI extension
([docs](https://gh.io/stacks)). It is **required** for every stack workflow here, because it is what
turns a chain of branches into a stack GitHub actually knows about.

**Preflight — run this before any stack operation:**

```bash
gh extension list | grep -q 'github/gh-stack' && gh stack --version
```

If it is **absent, do not proceed and do not fall back to `gh pr create`.** Stop and ask the user to
install it:

```bash
gh extension install github/gh-stack
```

Ask rather than installing unprompted — installing a CLI extension changes the user's tooling, and
adding external dependencies is theirs to approve. Once they confirm, re-run the preflight and
continue.

### The commands that matter

| Command                                | What it does                                                                                                                                                                                                                                                      |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `gh stack init [branches...]`          | Create a stack. Existing branches are **adopted** bottom-to-top; missing ones are created. `--base` sets the trunk (default: the repo default branch).                                                                                                            |
| `gh stack submit`                      | Push all branches, **create PRs** for branches without one, update bases for existing PRs, and create/update the **stack object on GitHub**. Interactive by default; `--auto` skips the editor.                                                                   |
| `gh stack sync`                        | Fetch, fast-forward trunk, **cascade-rebase** each branch onto its parent, push atomically (`--force-with-lease --atomic`), sync PR state, and **link open PRs into a stack on GitHub** (≥2 PRs). Never opens PRs.                                                |
| `gh stack view`                        | Show the stack and each PR's status. `--short`, `--json`.                                                                                                                                                                                                         |
| `gh stack rebase [branch]`             | Cascading rebase only. `--no-trunk` skips fetching/rebasing trunk — the escape hatch when trunk is pinned by another worktree.                                                                                                                                    |
| `gh stack checkout <PR#\|URL\|branch>` | Check out a stack. Given a PR number it will **discover the stack from the GitHub API** and set it up locally — the way to resume after worktrees are deleted.                                                                                                    |
| `gh stack switch` / `up` / `down`      | Move between branches in the stack.                                                                                                                                                                                                                               |
| `gh stack modify`                      | Interactive restructure (drop / fold / insert / reorder / rename). **Cannot split a branch into two.** Run `gh stack submit` afterwards. Agents: do not drive this TUI; use `/split-pr-to-stack` to split, or `unstack` + `init` (with consent) to rebuild order. |
| `gh stack add <branch>`                | Add a new branch on **top** of the stack. Wrong for inserting a layer under an existing successor.                                                                                                                                                                |
| `gh stack unstack`                     | **Destructive** — removes the stack locally _and on GitHub_. `--local` keeps the remote stack. Never run without explicit user consent.                                                                                                                           |

**`submit` vs `sync` — pick deliberately.** Both register the stack object. `submit` is the
create-PRs path and can change draft state: `--open` marks **new _and existing_** PRs ready for
review. `sync` documents that it "never opens pull requests — it only links PRs that already exist".
So:

- PRs do **not** exist yet → `gh stack submit` (`--auto` for non-interactive; new PRs are created as
  drafts unless `--open` is passed).
- PRs **already** exist and you only want them registered/restacked → `gh stack sync`. Safer: it
  cannot flip a draft to ready for review.

`submit` / `link` are **additive**: a new PR is appended on **top** of the existing GitHub stack.
That will not insert a layer between B and C. Splitting B in `A → B → C` needs `/split-pr-to-stack`
(recreate the stack object with an explicit bottom-to-top `init` list after consent to `unstack`).

### `gh stack view` status icons

```
✓  PR merged      ◎  PR queued      ○  PR open      ⚠  Needs rebase
```

`gh stack view` is the cheapest correctness check on a stack. Read it before and after every stack
operation, and treat any `⚠` as a defect to fix before landing anything.

## A stack is a GitHub object, not just a chain of bases

Setting each PR's base to its predecessor gets you one thing — GitHub computes each PR's diff against
its base, so **reviewers see only that PR's own delta**. That alone is most of the review benefit,
and it is why stacking beats one giant branch.

But base branches alone are _not_ a stack as far as GitHub is concerned. There is no grouping, no
ordering, and no stack-aware handling of merges. **A stack is only registered once `gh stack submit`
or `gh stack sync` has created the stack object** — the confirmation reads:

```
✓ Stack created on GitHub with N PRs
```

**A stack is not considered planned or delivered until that line has appeared.** PRs opened with a
bare `gh pr create` are an unregistered chain and must be adopted (`gh stack init` → `gh stack sync`)
before the stack is complete.

What GitHub still does **not** do for you, registered or not:

- Enforce merge order — nothing stops merging PR₃ before PR₁.
- Make a successor's CI meaningful for `master`. Checks build the head merged into **its own base**,
  so green CI on PRₖ says nothing about `master` until PRₖ is retargeted onto it.
