# The script

Every step goes through `.agents/skills/cursor-subagent/scripts/cursor-agent.sh` (call it `$CA`,
and use its absolute path, since a subagent's shell does not keep a `cd`). `<host>` is `local` or a
Coder workspace name. Never hand-roll `agent -p` lines.

**Take `$CA` from an up-to-date checkout** — the main session's worktree on `master`, never the node's
worktree: a stack branch can predate the script (or the `#glm` model line). When no worktree is on a
current `master`, export both skills, since the script sources `coder-remote/scripts/coder-transport.sh`:
`git archive origin/master .agents/skills/cursor-subagent .agents/skills/coder-remote | tar -x -C <scratchpad>/skills`.

| Command                                                          | Who          | What                                                                                                                                                                         |
| ---------------------------------------------------------------- | ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ensure <host>`                                                  | main         | `jq` (plus `tmux`, `flock` on a workspace); the Cursor agent (installed on a workspace, never on this machine); its login; prints `COMPOSER_MODEL`, `GLM_MODEL`, `READY=yes` |
| `run --host --name --dir --prompt-file --model [--resume <sid>]` | driver       | start a turn detached and **return at once** (`TURN=<n>`, `WATCH=…`)                                                                                                         |
| `wait <host> <name> [secs=170]`                                  | driver       | block until the turn ends (`WAIT=turn-ended`, `RUN_EXIT=`) or `secs` pass (`WAIT=still-running`)                                                                             |
| `progress <host> <name> [n]`                                     | driver       | the current turn's last n tool calls and messages                                                                                                                            |
| `summary <host> <name>`                                          | driver, main | `SESSION_ID`, `TURNS`, `LAST_TURN_STATE` (`finished · error · interrupted · running`), `RESULT`, `RESULT_EMPTY`, `LAST_THOUGHT`                                              |
| `cancel <host> <name>`                                           | driver, main | kill the current turn and its children (`RUN_EXIT=130`)                                                                                                                      |
| `exec <host> <dir> <cmd…>`                                       | driver       | a shell command in a dir on the host — the driver uses it only to read state                                                                                                 |

Exit codes the caller must act on: **10** Cursor not logged in · **12** install failed on a
workspace, or the account has no Composer model · **13** workspace not reachable (Coder only) ·
**14** busy — a turn of that `<name>` is still running, or another agent holds the worktree · **17**
workspace not provisioned (`coder-remote.sh setup`) · **19** Cursor agent CLI not installed on this
machine · **20** `jq` missing on this machine. `RUN_EXIT=16` is a turn killed by a host stop or reboot:
resume its session.

**How a turn lives.** Every turn of a `<name>` appends to `~/.composer-runs/<name>/stream.jsonl` on
the host, between `composer-agent` `turn-start` and `turn-end` markers. **One `<name>` is one Cursor
session**, continued with `--resume`, and that stream is what drivers judge from and what the main
agent re-reads after a context reset. On this machine a turn is a detached process in its own
process group, so it outlives the Claude Code session that started it; watch it with
`tail -f ~/.composer-runs/<name>/stream.jsonl`. On a Coder workspace it runs in tmux, because a
dropped `coder ssh` must not stop it (`coder-remote` skill). A session carries a long conversation:
an 8-turn test resumed one session throughout and recalled facts from turns 1–5 at turn 7 without
re-reading anything.
