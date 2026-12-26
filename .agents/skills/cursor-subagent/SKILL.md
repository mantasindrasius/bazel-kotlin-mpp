---
name: cursor-subagent
description: >-
  Offload a command's implementation work to the Cursor agent CLI (`agent -p`, stream-json, `--resume` to keep one conversation) on Composer (`#composer`) or `glm-5p3-flash` (`#glm`), with the smallest allowed subagent as its driver (Sonnet · low on Claude Code; GLM · low on Cursor — on Cursor only the GLM and Composer model families may be used, and `-flash` variants are preferred wherever a family offers them): it starts turns, follows and judges the agent's stream, and resumes until the stage is really done. Applies to the implementation commands — `/green`, `/green-100`, `/code-restructuring`, `/pr-wrap`, `/fix-pr`, the rows `/yolo` runs, and `/yolo-pr-stack`'s `[G]`/`[W]`/`[F]` stages. Planning always stays with the session's own model. Runs on this machine by default; on a Coder workspace with `#coder` (the `coder-remote` skill supplies the host; `#coder` implies `#glm`). The main agent checks the Cursor agent is installed and logged in and guides the user through both when not. Use ONLY when the user asks for it — `#cursor-subagent` (or `#composer`), `#glm`, `#coder`, or words like "let Composer do it" / "offload to Cursor". Never choose it on your own.
---

# `cursor-subagent` — Cursor `agent -p` does the stage, a driver subagent watches it

```
main agent (this session)                  driver subagent                  host: local | <ws>
─────────────────────────                  ───────────────                  ──────────────────
$CA ensure <host> · fix logins ───►                                         Cursor agent CLI, logged in
brief (references/driver-brief.md) ───►    run ──────────────────────────►  agent -p in <WORKTREE>
                                                                              └─► ~/.composer-runs/<name>/stream.jsonl
                                           wait · progress · summary ◄───
                                           not done? run --resume <sid>
◄── ✅ done | 🔴 stop (⛔ row) ───────────
report the halt in the end-of-turn summary
```

The session's own model keeps everything that decides _what_ to build. The Cursor agent gets a stage whose
plan and failing tests already exist, and does the typing. The driver writes no code: it starts turns,
reads the stream, verifies what the agent claims against git and the PR, and resumes the same Cursor
session until the stage's done condition holds.

## The tags

| Tag                                 | Host                                     | Executor model                                       |
| ----------------------------------- | ---------------------------------------- | ---------------------------------------------------- |
| `#cursor-subagent` (or `#composer`) | this machine (`local`)                   | newest Composer (`COMPOSER_MODEL` from `$CA ensure`) |
| `#glm`                              | this machine (`local`)                   | `glm-5p3-flash` (`GLM_MODEL` from `$CA ensure`)      |
| `#coder`                            | a Coder workspace (`coder-remote` skill) | `glm-5p3-flash` — `#coder` implies `#glm`            |

Opt-in only: the tag or the user's words. A tagged request never lapses into doing the stage locally
on the session's own model because the offload is hard — stop and say why instead. **On Cursor** the
session already runs Composer, so `#cursor-subagent` changes nothing there; run the command as it
runs on Cursor.

## What is offloaded, per command

| Command                                         | Stages Composer runs                                   | Stays with the main agent                                                                                                                                                       |
| ----------------------------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `/green` · `/green-100` · `/code-restructuring` | G                                                      | preflight; a final re-run of the changeset's tests                                                                                                                              |
| `/pr-wrap`                                      | W                                                      | preflight; reporting a ⛔ Wrap row                                                                                                                                              |
| `/fix-pr`                                       | F (a fresh session)                                    | preflight; reporting a ⛔ halt (a retrigger, a third red push) — post-wrap, so no row                                                                                           |
| `/yolo`                                         | each implementation row: G, W, F (W and F one session) | preflight, re-reading the changeset between rows, planning rows, any stack cascade a split needs, the post-wrap Approve (`#skipreview`) and Land (`#automerge` / `merge-async`) |
| `/yolo-pr-stack`                                | every node's G, W, F                                   | all of planning, dispatch, the ledger, the sweep plan, the TODO gate (`.agents/skills/pr-stack/references/yolo-cursor-offload.md` § _Cursor agent offload_)                     |

Every stage takes the same **row consent** (`driver-brief.md`): step commands never ask, so the
Cursor agent follows the command's file, and where the command halts its `## Workflow` row it writes
the row ⛔ (reason and options in **Result**), commits and pushes the changeset, and ends with
`STATUS: stopped` — stage F (`/fix-pr`, post-wrap) has no row, so it only reports the ⛔ and ends
`STATUS: stopped`. The main agent reports that halt in its end-of-turn summary; the developer answers
by re-invoking the command. Under `/yolo-pr-stack`, stage W adds one override: a file other stack PRs
also modify is not split (`.agents/skills/pr-stack/references/yolo-pipeline-stages.md` § _Stage W — the Wrap row_).

Never offloaded: the interview, PRDs, changesets, red commits, the 6e guardrail verification, stack
landing (`/merge-pr-stack`, `/squash-pr`). Anything that needs the developer comes back as a ⛔ halt;
a stage that turns out to need a planning decision halts the same way, and the decision comes back here.

## Steps

| When                                                                                                                           | Read and run                                                                                                                                                                                                        |
| ------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Using `$CA`: the subcommands, exit codes and where its streams land                                                            | `.agents/skills/cursor-subagent/references/script.md` § _The script_                                                                                                                                                |
| The main agent runs the offload: make the host ready, preflight, brief the driver, own restarts, verify                        | `.agents/skills/cursor-subagent/references/main-agent.md` § _Main agent_ — then § _1. Make the host ready_, § _2. Preflight stays here_, § _3. Brief the driver_, § _4. Own restarts_, § _5. Verify, then carry on_ |
| Briefing a driver, or sending a stage prompt to the Cursor agent (the driver loop, report format, row consent, stages G, W, F) | `.agents/skills/cursor-subagent/references/driver-brief.md` § _Driver brief — paste into the subagent prompt, placeholders filled_                                                                                  |

## Rules

- **Opt-in only**: `#cursor-subagent`, `#composer`, `#glm`, `#coder`, or the user's words.
- **Executor model per modifier** — `#composer` → `COMPOSER_MODEL`; `#glm` / `#coder` → `GLM_MODEL`
  (`glm-5p3-flash`). Both come from `$CA ensure`.
- **Planning never leaves the session.** Composer gets stages with a plan and red tests, nothing else.
- **The user's machine and accounts are the user's**: guide installs and logins, never run them.
- **Only the user's own branches and PRs.** The agent runs every command unapproved
  (`--force`); never point it at a worktree holding someone else's code.
- **One `<name>` per Cursor session**, continued with `--resume`. A stage that continues another
  (`F` after `W`) uses the same name and session.
- **One agent per worktree.** The main agent stays out of a worktree a driver is running in; `run`
  refuses a second agent there with 14.
- **Verify, don't trust**: "done" means git and the PR checks say so. A dry run caught the agent
  claiming `STATUS: done` with half the task left.
- **Kill only what you started.** Stop a turn with `$CA cancel <host> <name>` — it ends that name's
  own process group or tmux session `cmp-<name>`, nothing else. Never `tmux kill-server`, never
  `tmux kill-session` on a session you did not create, never `pkill`/`killall` by pattern, and never
  a process, terminal or tmux session that belongs to the user or to another agent — not even in
  cleanup. Not sure it is yours? Leave it and ask.
- Never `--no-verify`, never amend, never force-push. The same rules as local work, and every stage
  prompt gives them to the Cursor agent.

## Related

`coder-remote` skill (the `#coder` host) · `/yolo-pr-stack` (`.agents/skills/pr-stack/references/yolo-cursor-offload.md` § _Cursor agent offload_) · `/yolo`
(`.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_, the halts every stage honours) · `pr-stack` skill (worktree and branch rules)
