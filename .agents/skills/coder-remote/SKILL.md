---
name: coder-remote
description: >-
  Run implementation work on a Coder workspace instead of this machine — `#coder` means remote execution. List and start workspaces, provision a new one (tools, GitHub SSH, repo clone; `references/workspace-setup.md` guides a developer with none through creating it), create worktrees there with `yarn install` + builds, and own every restart. What runs in a remote worktree is the `cursor-subagent` skill's Cursor `agent -p` on `glm-5p3-flash`, driven by Claude Code subagents — `#coder` implies `#glm` (and thus `#cursor-subagent`); on the workspace the agent runs in tmux so a dropped connection never stops it. Only implementation is offloaded — `/green` → `/pr-wrap` → `/fix-pr` (the implementation rows `/yolo` runs; in `/yolo-pr-stack`, its `[G]`, `[W]` and `[F]` stages); planning always stays local. Use ONLY when the user asks for it — words like "on coder", "remotely", "on my coder machine", or the `#coder` tag. Never choose it on your own.
---

# Coder Remote — a Coder workspace as the host for Cursor subagents

There is room for several worktrees on a Coder workspace, and this laptop's disk and CPU stay free.
Claude Code stays local and orchestrates. **`#coder` is the host; the executor is the
`cursor-subagent` skill** (`.agents/skills/cursor-subagent/SKILL.md`); `#coder` implies `#glm` —
read it too: it owns the driver brief, the stage prompts, the turn commands and the row consent.
This skill owns the workspace.

> **TODO(bazel-workspace)** — this repository is Bazel + Rust. The yarn steps here (the yarn shim
> that `setup` and `ensure` check, `yarn install` in the warm-up) are the pack's JavaScript defaults
> and do not apply. Until the Bazel workspace lands, the warm-up is only the profile's build command
> (`.agents/profile/commands.md` § _Build a package_). The workspace deployment and host are in
> `.agents/profile/tooling.md` § _Coder deployment_ and § _Remote workspaces_. (Local edit — Coder: `.agents/profile/local-edits.md`.)

```
main agent (local)                                   driver subagent (local)          Coder workspace
──────────────────                                   ───────────────────────          ───────────────
$CR ensure <ws>   start · tools · yarn · gh ──────►                                   ~/Code/<repo>             main checkout
$CR worktree <ws> <branch> <name> · warm-up ──────►                                   ~/Code/<repo>/.worktrees/<name>
$CA ensure <ws>   Cursor agent · login · model ───►
brief (cursor-subagent driver-brief.md) ────────►  $CA run --host <ws> ──────────►  tmux cmp-<name>: agent -p (glm-5p3-flash)
                                                                                        └─ pipe-pane ─► ~/.composer-runs/<name>/stream.jsonl
                                                     wait · progress · summary ◄──
◄──── 🔴 transport-lost (name, session) ──────────── stop; never start anything
$CR ensure <ws> → SendMessage "resume" ───────────►  wait → RUN_EXIT=16 → run --resume <sid>
```

## What runs where

| Local — the session's own model (the orchestrator)                                                                                                                                                            | Coder — Cursor `agent -p` on `glm-5p3-flash` |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------- |
| Everything that decides _what_ to build: the interview, the decomposition question, every changeset/PRD, the red commits (failing tests), the 6e guardrail verification, the sweep node's plan, the TODO gate | `/green` (or `/code-restructuring`)          |
| Warm-up, worktrees, restarts, logins, every judgement about whether a stage is done (the drivers)                                                                                                             | `/pr-wrap`                                   |
| Reporting every ⛔ halt — anything that needs the developer comes back as a halted row, or a ⛔ in the report for the row-less `/fix-pr`                                                                      | `/fix-pr` and its rounds                     |

**When it applies.** Only when the user asks for it, in words or with `#coder`. It never replaces
local work on the agent's own initiative, and a `#coder` request never lapses into running the stage
locally because the remote is hard — stop and say why instead.

**Why tmux, only here.** A remote turn must survive a dropped `coder ssh`, a closed laptop and a local
context reset, so the agent runs in a detached tmux session `cmp-<name>` on the workspace and tmux
writes the pane's output to the stream. Only a **workspace stop** kills a turn, because tmux dies with
the machine; the next `wait` reports **`RUN_EXIT=16`** and the session is continued with `--resume`.
The Cursor chat itself lives on the workspace disk and survives the stop. Watch a turn live with
`coder ssh <ws> -- tmux attach -r -t cmp-<name>` (read-only).

## The script

Workspace steps go through `.agents/skills/coder-remote/scripts/coder-remote.sh` (call it `$CR`);
turns go through `cursor-subagent`'s `cursor-agent.sh` (`$CA`) with the workspace name as its
host. Use absolute paths, since a subagent's shell does not keep a `cd`. Never hand-roll
`coder ssh …` lines. The shared transport (`scripts/coder-transport.sh`) handles what bit during the
build-out:

- The remote script travels base64-encoded in argv, because `coder ssh` never closes a piped stdin
  (so `bash -s` hangs).
- `coder ssh` turns LF into CRLF, and reports every remote failure as its own exit 1. The transport
  strips the CRs and recovers the real exit status.
- `coder ssh` starts a stopped workspace by itself. The transport passes `--disable-autostart`, so
  only `$CR ensure` starts one.
- A login shell rewrites the exit status through `~/.bash_logout`. The transport `exec`s a plain bash
  under the login environment instead.
- Short calls retry through a network blip while the workspace is up, so a `13` means the workspace
  really is down.

| Command                                         | Who           | What                                                                                                                                                                                                                                                                       |
| ----------------------------------------------- | ------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `list`                                          | main          | workspaces with template and status                                                                                                                                                                                                                                        |
| `setup <ws>`                                    | main          | provision a new workspace's internals: tools (incl. tmux, jq, flock), GitHub SSH, repo clone, yarn shim, git identity, `gh` login check — idempotent                                                                                                                       |
| `ensure <ws>`                                   | main          | start if stopped/failed; check the repo and tools; repair the yarn shim; check the `gh` login; print `REPO`, `READY=yes`                                                                                                                                                   |
| `worktree <ws> <branch> <name> [--from <base>]` | main          | check out (or fast-forward) a pushed `<branch>` in `~/Code/<repo>/.worktrees/<name>`; with `--from`, cut a **new** branch from `origin/<base>` with no upstream (a bare `git push` can then never land on `<base>`); print `WORKTREE`, `HEAD`                              |
| `exec <ws> <dir> <cmd…>`                        | main          | a shell command in a remote dir (the warm-up)                                                                                                                                                                                                                              |
| `remove-worktree <ws> <dir>`                    | main          | remove it once no process runs in it (14 — an agent turn, the user's shell, a Bazel command still building, anything), nothing tracked is dirty, and nothing is unpushed; its Bazel output base goes with it, after its server is stopped (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.) |
| `capacity [<ws>]`                               | main, drivers | read-only: `LOAD1`, `CPUS`, `MEM_AVAILABLE_GB`, `DISK_FREE_GB`, `LIVE_RUNS` (tmux `cmp-*`), `VERDICT`, `REASONS` and a one-line `CAPACITY=`; default workspace `remote-dev` — `.agents/skills/coder-remote/references/main-agent-steps.md` § _Capacity before adding work_ |

Exit codes the caller must act on: **11** `gh` not logged in · **12** workspace or provisioning
failure · **13** workspace not reachable (it stopped) · **15** branch checked out in another remote
worktree · **14** a process still runs in the worktree (`remove-worktree`) · **17** workspace not provisioned — run `setup` · **18** GitHub rejects the workspace's SSH
key — the user must add it. `$CA ensure <ws>` adds **10** (Cursor not logged in on the workspace).

Paths default to the remote home: the main checkout is `~/Code/<repo>` (`setup` clones it there
from the local checkout's `origin`), worktrees go under `~/Code/<repo>/.worktrees/` (gitignored), and
streams under `~/.composer-runs/<name>/`. `CODER_REMOTE_REPO` and `CODER_REMOTE_WORKTREES` override
the first two for a workspace laid out differently.

## Steps

The main agent runs these, in order; read and run `.agents/skills/coder-remote/references/main-agent-steps.md` § _Main agent — warm up, brief, restart_, then:

| Step                                                        | Read and run                                                                                                                     |
| ----------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| 1. Pick and warm the workspace; capacity before adding work | `.agents/skills/coder-remote/references/main-agent-steps.md` § _1. Pick and warm the workspace_, § _Capacity before adding work_ |
| 2. A worktree per unit of work                              | `.agents/skills/coder-remote/references/main-agent-steps.md` § _2. A worktree per unit of work_                                  |
| 3. Brief the driver                                         | `.agents/skills/coder-remote/references/main-agent-steps.md` § _3. Brief the driver_                                             |
| 4. Own every restart                                        | `.agents/skills/coder-remote/references/main-agent-steps.md` § _4. Own every restart_                                            |
| 5. Finish                                                   | `.agents/skills/coder-remote/references/main-agent-steps.md` § _5. Finish_                                                       |
| Provisioning a new workspace from scratch                   | `.agents/skills/coder-remote/references/workspace-setup.md` § _Workspace setup — from no Coder machine to a ready one_           |

## Rules

- **Opt-in only**: the user's words or `#coder`.
- **`#coder` implies `#glm`**: `glm-5p3-flash` for every remote turn — `GLM_MODEL` from `$CA ensure <ws>`.
- **The main agent owns the workspace**: start, restart, extend, provisioning, logins, worktrees.
  A driver never runs anything in `coder-remote.sh`, `coder start` or `coder stop`, and never works
  around a `13`.
- **Logins are the user's**: on exit 10 or 11, stop and ask them to SSH in and log in.
- **Kill only what you started.** A turn ends through `cursor-agent.sh cancel <ws> <name>`, which
  kills only its own tmux session `cmp-<name>`. Never `tmux kill-server`, never another tmux session
  or terminal on the workspace or on this machine — the user's, another agent's or another run's —
  and never `pkill`/`killall` by pattern. The two workspace-wide actions that end other sessions too
  need the user: `coder stop` (only when they ask, after naming what else runs there), and removing
  a worktree anything still runs in (`remove-worktree` refuses with 14 and lists the processes —
  never work around it, never kill them). The one listed process a run may end itself is the
  `restructure serve` its own restructure commands started in that worktree (with its language
  servers): `restructure daemon stop` from inside the worktree stops it cleanly; otherwise it exits
  after 15 idle minutes.
- Never `--no-verify`, never amend, never force-push.

## Related

`cursor-subagent` skill (the executor, the driver brief, the stage prompts) · `/yolo-pr-stack`
(`.agents/skills/pr-stack/references/yolo-cursor-offload.md` § _Cursor agent offload_) · `/yolo` (`.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Cursor agent offload_) · `pr-stack` skill (worktree and branch rules)
