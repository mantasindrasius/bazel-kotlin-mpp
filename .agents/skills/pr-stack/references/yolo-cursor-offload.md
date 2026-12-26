# `/yolo-pr-stack` — models on Cursor and the Cursor agent offload

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

### Models on Cursor

The Haiku / Sonnet / Opus tables in `references/yolo-sizing.md` § _Sizing every subagent — model and effort, always stated_ are the **Claude Code** choice. On **Cursor**, the
family constraint governs (`references/yolo-sizing.md`, _Model families_): only GLM and Composer may be used. The
default pipeline keeps the size ladder — **Haiku-sized stages run Composer, Sonnet- and
Opus-sized stages run GLM** (`inherit`) — with the rubric's effort levels passed through, so the
complexity score still chooses depth; announce each start with the family, the effort and the
reason. In **cursor agent offload** (`#composer` or `#glm`) every stage's work runs on the chosen executor model regardless of
score (the driver is GLM · low on Cursor), effort `n/a` for the agent itself. Stage **F**
continues `[W]`'s agent, so it keeps whatever `[W]` ran. Binding to the worktree, the stage order
and the halts are identical on both harnesses. Record the family actually used in the ledger as
the model for G, W and F.

### Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

When the user asks for it — `#cursor-subagent` (or `#composer`), `#glm`, `#coder`, or in words ("let
Composer do it", "offload to GLM", "run it on coder") — every implementation stage is done by the Cursor agent
(`agent -p`), driven by a subagent, through the profile's **offload skill**
(`.agents/profile/tooling.md` § _Implementation offload_). Read it first; if the profile names none
(`None — implement in session`), the tags are reported unavailable rather than silently ignored.
`#coder` adds the **host**: the stages
run on a remote workspace through the profile's **remote-workspace skill**
(`.agents/profile/tooling.md` § _Remote workspaces_),
and `#coder` implies `#glm`. **Only the implementation rows are offloaded: `[G]`
the Green row, `[W]` the Wrap row and `[F]`'s post-wrap `/fix-pr`.** Planning stays with the
orchestrator's own model: the interview, the decomposition question, pass 1, all of pass 2
(changesets, PRDs, the red commits with their failing tests, the 6e guardrail verification), the
sweep node's planning and the TODO gate — and so do Approve and Land, as in `/yolo`. A node reaches the Cursor agent only after its planning rows are ✅, exactly as the default pipeline starts. The dispatch
rules, the ledger and the halts are unchanged: every stage takes the skill's **row consent**, so a
halt comes back as the node's ⛔ row, written, committed and pushed by the Cursor agent. What changes is who runs each implementation stage, and where:

|                       | Default                                         | `#composer` or `#glm` (host `local`)                                                                                                                                                                                          | `#coder` (host `<ws>`, implies `#glm`)                                                                                                                                                                       |
| --------------------- | ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Step 0 worktree       | `git worktree add` beside the planning worktree | the same                                                                                                                                                                                                                      | the orchestrator creates the worktree on the workspace and runs its warm-up (`yarn install`, package builds) with the remote-workspace skill's commands (`.agents/profile/tooling.md` § _Remote workspaces_) |
| Who edits code        | the stage subagent                              | the Cursor agent, in the node's worktree                                                                                                                                                                                      | the Cursor agent on the workspace                                                                                                                                                                            |
| Stage subagent        | does the stage, model by the rubric             | a **driver**: the smallest allowed subagent (effort passed explicitly), briefed per the offload skill's driver brief and the stage's prompt from it                                                                           | the same                                                                                                                                                                                                     |
| Model doing the work  | the G/W rubric                                  | **`#composer`**: `COMPOSER_MODEL` from `ensure`. **`#glm`**: `glm-5p3-flash`. The rubric does not apply and there is no retry one step up                                                                                     | **`glm-5p3-flash`** (`GLM_MODEL`)                                                                                                                                                                            |
| `[F]` continues `[W]` | `SendMessage` to `[W]`'s agent                  | `SendMessage` to `[W]`'s **driver**, which resumes `[W]`'s **Cursor session** (`--resume <SESSION_ID>`, same name `yolo-<slug>-n<k>-W`) — the same conversation on both sides. `[G]` is its own session, `yolo-<slug>-n<k>-G` | the same                                                                                                                                                                                                     |
| Step 3 removal        | `tools/worktrees/remove.sh`, with the Bazel output base (Local edit — worktree deletion clears its Bazel output base: `.agents/profile/local-edits.md`.) | the same                                                                                                                                                                                                                      | the remote-workspace skill's worktree-removal command                                                                                                                                                        |

**The orchestrator readies the host before the first dispatch**, and says the host and executor model
(`COMPOSER_MODEL` or `GLM_MODEL`) in the decomposition question next to the concurrency cap — the
offload skill's and the remote-workspace skill's own readying procedures say how
(`.agents/profile/tooling.md` § _Implementation offload_, § _Remote workspaces_). The cap still applies on
both: the workspace has the disk for more, but every green PR still makes the layers above it stale.

**Restarts are the orchestrator's.** A host stop or reboot kills a turn; the driver's next `wait`
reports `RUN_EXIT=16` and it resumes the session itself. On a remote workspace the agent runs in tmux, so a
dropped connection costs nothing, and a driver that reports `🔴 transport-lost` (the workspace is
down) is _paused_, not stopped: its ledger row keeps its stage with `:paused`. The orchestrator re-readies
the host once for the outage, re-verifies each paused worktree with the remote-workspace skill's
checks, and
`SendMessage`s each paused driver to resume its session. A transport loss never counts against the
round cap or the turn cap, and never escalates.

Add per row in the ledger: host, worktree path, and per stage the run name and Cursor `SESSION_ID`.
The stream lives on the host in the location the offload skill names, so after a context reset
its summary procedure re-derives a stage's state. A `🔴 stopped` node keeps its
worktree, local or remote.
