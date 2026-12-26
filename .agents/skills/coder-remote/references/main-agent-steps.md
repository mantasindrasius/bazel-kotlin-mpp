# Main agent — warm up, brief, restart

## 1. Pick and warm the workspace

Every developer has their own workspaces, or none yet, so never assume a workspace name.

1. `$CR list`. Use the workspace the user named. Otherwise use their `ec2-monorepo` workspace
   (that template carries the monorepo toolchain), whatever its status. With more than one
   candidate, ask — starting a workspace costs money.
   **None, or only other templates** → follow
   [references/workspace-setup.md](workspace-setup.md): local prerequisites, how the user
   creates an `ec2-monorepo` workspace and which parameters to pick, then `setup`. A brand-new
   workspace always goes through `$CR setup <ws>` before anything else.
2. `$CR ensure <ws>`. It starts the workspace when it is stopped, which takes about two minutes.
   - **Exit 17, not provisioned** (no repo checkout, missing tools) → `$CR setup <ws>`, which clones
     the repo and installs what is missing; then `ensure` again. `setup` can also stop with
     **18**: GitHub rejects the workspace's SSH key. Relay the step from
     [references/workspace-setup.md](workspace-setup.md) § 4.
   - **Exit 11, `gh` not logged in** → stop and tell the user: _"`gh` on `<ws>` is not logged in.
     Please run `coder ssh <ws>`, then `gh auth login`, and tell me when it's done."_ Use
     `AskUserQuestion` when it's available. Re-run `ensure` after the answer. Never log in for them,
     and never copy credentials onto the workspace.
   - **Exit 12** → report the error. Do not try another workspace without asking.
3. `$CA ensure <ws>`. It installs the Cursor agent on the workspace when it is missing, checks its
   login and prints `GLM_MODEL` (and `COMPOSER_MODEL` when available).
   - **Exit 10, Cursor not logged in** → the same as 11, with `agent login`
     (`NO_OPEN_BROWSER=1 agent login` prints a URL to open locally).
4. A long run outlives the workspace's autostop (8 h TTL). Push the deadline out with
   `coder schedule extend <ws> 8h`, and again whenever a long pipeline is still running.

## Capacity before adding work

Before adding a **new** task, remote worktree or Composer run, run `$CR capacity <ws>` and read its
`CAPACITY=` line — never hand-roll `uptime`/`free`/`df`/`tmux ls` over `coder ssh`. The verdict:

- **`ADD`** — load1 < 6, available RAM > 8 GB, free disk > 20 GB and fewer than 5 live `cmp-*`
  runs. Admit **one** new unit, then measure again; a pending warm-up counts as a run.
- **`HOLD`** — anything between. Queue the addition; `REASONS` names the thresholds missed.
- **`PAUSE-NEWEST`** — load1 > 12 or available RAM < 3 GB. The newest run's **owner** pauses it;
  never kill a process or stop the workspace from here.

Resuming the same conversation, a fix-pr round, a push or a wrap turn is not an addition, so only the
five-run cap applies to it. `LIVE_RUNS` counts sessions that exist; reserved, not-yet-started
admissions are the coordinator's to add.

## 2. A worktree per unit of work

> **TODO(bazel-workspace)** — this repository is Bazel + Rust, with no `scripts/setup-worktree.sh`
> and no `yarn install`. Warm up with the profile's build command only, once it exists. (Local edit — Coder: `.agents/profile/local-edits.md`.)

```bash
$CR worktree <ws> <branch> <name>        # e.g. name = yolo-<slug>-n<k>
$CR exec <ws> <WORKTREE> './scripts/setup-worktree.sh && yarn install && <the profile's build command>'   # each package in scope; never a full-repo build — see .agents/profile/commands.md § Build a package
```

`scripts/setup-worktree.sh` clones every workspace `node_modules` from the main checkout
(`~/Code/<repo>`), so `yarn install` applies only the differences. If the main checkout was never
installed, nothing is cloned and `yarn install` does the full install. A path it cannot copy is
reported and left for `yarn install`; the script still exits 0. The workspace disk is ext4, which
has no reflink, but the repo's Yarn `nmMode: hardlinks-global` makes every `node_modules` file a
hardlink into `~/.yarn/berry/store`, and the script hardlinks from a source installed that way (on
coderplex, also ext4: 70 s clone + 142 s install and 2.1 GB, against 458 s and 12.7 GB for a
classic install). A branch
from before the script existed has no `scripts/setup-worktree.sh`; warm it up with
`yarn install` plus the profile's build command (`.agents/profile/commands.md` § _Build a package_).

Run the warm-up with `run_in_background: true`, since an install plus builds can exceed the
10-minute Bash cap: `yarn install` alone took about 4 minutes in a fresh worktree. Without it the
Cursor agent cannot commit, because the husky hooks run `yarn lint`. A warm-up failure is the main
agent's to diagnose, never the driver's. **Exit 15** (branch pinned) means someone is already working
on that branch remotely: stop that unit and do not force it. The branch must be **pushed** before
`worktree`, because the workspace sees only `origin`.

## 3. Brief the driver

As the `cursor-subagent` skill (`.agents/skills/cursor-subagent/references/main-agent.md` § _3. Brief the driver_), with `<host>` = `<ws>` and `<WORKTREE>` = the path
`worktree` printed.

## 4. Own every restart

A driver that gets exit **13** stops and reports `🔴 transport-lost` with its `<name>` and
`SESSION_ID`. The workspace has stopped: autostop, a spot reclaim, a failed build. Then:

1. `$CR ensure <ws>` restarts it, then `$CA ensure <ws>`. Handle 10/11 as above.
2. `$CR worktree <ws> <branch> <name>` — the worktree survives a stop, and this re-verifies it.
   Re-run the warm-up only if `node_modules` or the build output is gone.
3. `SendMessage` the **same** driver: _"Workspace `<ws>` is back. Run `wait` for `<name>`, then
   resume per the brief."_ Its `wait` returns `RUN_EXIT=16`, and the brief tells it how to resume.
   Never spawn a new driver for an interruption. Load the tool with
   `ToolSearch("select:SendMessage")` if it is not loaded.

Several drivers report the same outage: restart once, then message each of them. A dropped
connection while the workspace stays up is **not** a restart. The agent keeps running in tmux, and
the driver's next `wait` simply picks it up.

After a context reset, re-derive each unit from `$CA summary <ws> <name>` and `tmux ls` on the
workspace. Only the `cmp-<name>` sessions of this run's names are yours; every other session in that
list is the user's or another agent's — read it, never touch it. Never re-run a turn whose session is
still running.

## 5. Finish

When a unit is done, run `$CR remove-worktree <ws> <dir>`. It refuses when anything tracked is dirty
or unpushed, so push first, or keep the worktree and say where it is. It stops the worktree's Bazel
server and deletes its output base with it (`OUTPUT_BASE_REMOVED=`), never the shared disk cache or
the repository cache. (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.) Never delete the branch. The
stream under `~/.composer-runs/<name>/` stays as the record. When other work is queued, leave the
workspace running. Otherwise tell the user it is still running, and stop it with
`coder stop <ws> --yes` only when they ask. A stop ends **every** session on the workspace — the
user's own SSH shells and tmux sessions, and other agents' turns, not only this run's. So before
stopping, list what else is running (`$CR exec <ws> ~ 'tmux ls 2>/dev/null; who'`), name anything
that is not this run's `cmp-<name>` sessions to the user, and stop only on their answer.
