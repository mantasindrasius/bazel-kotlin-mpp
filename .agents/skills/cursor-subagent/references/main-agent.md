# Main agent

## 1. Make the host ready

**`#coder`** → the `coder-remote` skill warms the workspace first (pick, `ensure`, worktree), then
`$CA ensure <ws>` — it installs the Cursor agent there when missing.

**Local** → `$CA ensure local`, and on a stop guide the user. Never install or log in for them: it is
their machine and their account. Suggest the `!` prefix so the output lands in the conversation, ask
with `AskUserQuestion` when it is available, and re-run `ensure` after the answer.

| Exit                            | Tell the user                                                                                                                                                                     |
| ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **19** no Cursor agent CLI      | _"The Cursor agent CLI isn't installed. Run `! curl https://cursor.com/install -fsS \| bash`, then tell me."_ (It installs `agent` into `~/.local/bin`, which must be on `PATH`.) |
| **10** not logged in            | _"The Cursor agent isn't logged in. Run `! agent login` (with `NO_OPEN_BROWSER=1` it prints a URL to open), then tell me."_ `agent status` shows the result                       |
| **20** no `jq`                  | _"Run `! brew install jq`."_                                                                                                                                                      |
| **12** no Composer or GLM model | the account cannot use either family. Report it; do not pick another model unasked                                                                                                |

**Which model for every turn** (from `$CA ensure`, passed to `$CA run --model …`):

| Modifier                             | Model                                                                                     |
| ------------------------------------ | ----------------------------------------------------------------------------------------- |
| `#composer` / `#cursor-subagent`     | `COMPOSER_MODEL` — the newest `composer-*` in `agent --list-models` (e.g. `composer-2.5`) |
| `#glm` and `#coder` (implies `#glm`) | `GLM_MODEL` — `glm-5p3-flash` (`agent --model glm-5p3-flash`)                             |

**Under `/yolo-pr-stack` and `/yolo` the chosen model is mandatory** for the run. Never swap families
without the developer naming a different modifier.

## 2. Preflight stays here

Run the invoked command's own preflight first — the branch, a clean tree, the PR state, stack
detection (`.agents/skills/tdd/references/green-stack-gate.md` § _Step 0_, `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_ — a dirty start). A preflight stop is reported as the command
reports it; no driver starts.

**Only the user's own work.** The Cursor agent runs with `--force`: it executes every shell
command without approval, with the reach of the account it runs under — the same reach this session
has when it does the stage itself, and print mode has nobody to approve commands. So the worktree's
content must be the user's own: a branch they created or planned in this session, or a PR whose
author is them (`gh pr view <PR> --json author --jq .author.login` equals `gh api user --jq .login`).
A PR or branch authored by anyone else is not offloaded — run the command without the tag, or ask.

**The worktree.** Standalone, the stage runs in this session's worktree. Under `/yolo-pr-stack` each
node gets its own worktree as usual (`.agents/skills/pr-stack/references/yolo-pipeline-stages.md` § _0 — Ephemeral worktree_; remote: `coder-remote.sh worktree`).
**While a driver runs, the main agent does not edit, commit, check out or rebase in that worktree** —
the Cursor agent owns it until the driver reports.

## 3. Brief the driver

Spawn one Claude Code subagent per stage with [references/driver-brief.md](driver-brief.md)
as its prompt: placeholders filled, the row consent block and the stage's prompt pasted in. The driver writes no code, so it runs on the **smallest allowed subagent** — **Sonnet · low** on Claude Code, **GLM · low** on Cursor (only the GLM and Composer model families may be used there; `-flash` variants preferred) — passed explicitly; anything more is
wasted, and a smaller tier misjudges "done". Announce it in one line before the Agent call:

```
▶ #3301 [G] /green → glm-5p3-flash on local, driven by sonnet · low — #glm
```

**Names.** One `<name>` per Cursor session, reused only to continue it, unique on the host:
`<command>-<branch>-<yyyymmddHHMM>` standalone (`green-pr-3-foo-202610141130`); under `/yolo`,
`G` is `yolo-<branch>-G`, and `W` and `F` share `yolo-<branch>-W`; under `/yolo-pr-stack`,
`yolo-<slug>-n<k>-G` and `yolo-<slug>-n<k>-W`.

## 4. Own restarts

- **`🔴 stopped`** is a ⛔ row, already committed and pushed: report it in the end-of-turn summary
  with the row's reason and options, and end the turn. Never answer it for the developer.
- **`RUN_EXIT=16`** is the driver's to resume. **`🔴 transport-lost`** (Coder only) is the main
  agent's: `coder-remote` skill: `.agents/skills/coder-remote/references/main-agent-steps.md` § _4. Own every restart_.
- After a context reset, re-derive each stage from `$CA summary <host> <name>`. Never re-run a turn
  whose session is still running.
- **A driver that returns mid-stage** — an interim message ("still waiting", "waiting on its own
  background work") with no Report — has lost its loop, not its stage. Hold the wait yourself: one
  background Bash call that repeats `$CA wait <host> <name> 170` until it prints `WAIT=turn-ended`,
  then `SendMessage` the driver to continue from step 5 of its loop. Never start a second driver or a
  second turn for that `<name>`.

## 5. Verify, then carry on

A driver's ✅ is a claim. Before the next stage, or before reporting: the head SHA is the one the
driver reported, pushed where the done condition says so, and the tree is clean of tracked changes.
After a standalone G, re-run the changeset's planned tests once in the worktree. Then continue the
invoked command at the step after the offloaded stage (its report, `/yolo`'s next row or its post-wrap step, the next
pipeline stage).
