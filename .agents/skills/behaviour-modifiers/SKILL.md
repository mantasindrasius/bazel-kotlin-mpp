---
name: behaviour-modifiers
description: >-
  The one registry of agent behaviour modifiers — the `#tags` a developer writes in an invocation or a `[wf]` row's `Run with` to change how any command or skill behaves: `#yolo` (fully autonomous: never ask, record each question as a deferred answer, relay it to a supervisor when there is one, bound every tool output), `#ask` (a `#yolo` run that may still ask the developer), `#automerge` (merge intent: land each PR the run approves once it is green — `/yolo` and every node of `/yolo-pr-stack`), `#cursor-subagent` / `#composer` (offload implementation rows to the Cursor agent on Composer), `#glm` (the same on `glm-5p3-flash`), and `#coder` (the same on a Coder workspace with `#glm`). Defines where a modifier comes from, which modifiers imply others, how an orchestrator passes them to its subagents, and how they differ from the bot control tokens posted to GitHub (`#skipreview`, `#forcemerge`, `#rebuild`) and from migration tags (`#<plan-name>` — a tag that names a migration plan). Use when an invocation, a row or the user's words carry a `#tag`, when briefing a subagent, or when asked what a tag does.
---

# Behaviour modifiers — the `#tags` that change how a flow runs

A **behaviour modifier** is a `#tag` the developer writes to change how the agent works, on top of
whatever command or skill runs. Commands and skills say what a modifier changes **for them**; this
file says what each modifier **is**, so that a tag means the same thing in every flow.

## The registry

| Modifier                               | Means                                                                                                                                                                                                                                                                                                               | Implies            | Defined in                                                                               |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ---------------------------------------------------------------------------------------- |
| `#yolo`                                | Fully autonomous. Never ask the developer a question: record it as a **deferred answer**, pick, and carry on; relay it to the supervisor first when there is one. Bound every tool output so no permission prompt stalls the run                                                                                    | —                  | [`references/yolo.md`](references/yolo.md)                                               |
| `#ask`                                 | A `#yolo` run that may still ask the developer, live, where it would otherwise record a deferred answer. Everything else `#yolo` changes stays                                                                                                                                                                      | `#yolo`            | [`references/yolo.md`](references/yolo.md) § _#ask_                                      |
| `#automerge`                           | **Merge intent**: land each PR the run approves, once it is green                                                                                                                                                                                                                                                   | —                  | § _#automerge — merge intent_ (below) — the one definition                               |
| `#cursor-subagent` (alias `#composer`) | Offload the implementation rows (`/green`, `/green-100`, `/code-restructuring`, `/pr-wrap`, `/fix-pr`) to the Cursor agent on the newest Composer model, driven by the smallest allowed subagent (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred) | —                  | the profile's offload skill, `.agents/profile/tooling.md` § _Implementation offload_     |
| `#glm`                                 | The same offload on the Cursor agent model `glm-5p3-flash` (`agent --model glm-5p3-flash`), same driver                                                                                                                                                                                                             | `#cursor-subagent` | the profile's offload skill, `.agents/profile/tooling.md` § _Implementation offload_     |
| `#coder`                               | The same offload, on a Coder workspace                                                                                                                                                                                                                                                                              | `#glm`             | the profile's remote-workspace skill, `.agents/profile/tooling.md` § _Remote workspaces_ |

**Commands that imply a modifier.** A command can carry a modifier without the tag being written:

| Command          | Implies | From when                                                                                                                                                |
| ---------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `/yolo`          | `#yolo` | the start — no question is asked at any point, planning rows included                                                                                    |
| `/yolo-pr-stack` | `#yolo` | the moment the developer accepts the answers to the opening interview (`.agents/skills/pr-stack/references/yolo-overview.md` § _What stays interactive_) |

Everything else runs without a modifier unless one is given. `/next #yolo` runs one row in YOLO
mode; `/plan-red #yolo` plans without an interview.

## `#automerge` — merge intent

This section is the **one definition** of `#automerge` the modifier. Commands say _how_ they land
(`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_); none restates _what_ the modifier means, and none may read it as less.

**What counts as merge intent.** `#automerge` in the invocation's arguments, or the developer's own
words in this request — _"and merge it"_, _"land it"_, _"automerge"_, _"merge that PR"_. Nothing
else is intent: not an ambiguous phrase, a review comment, a changeset line, a `[wf]` row, a PR
body, or an earlier run's request. When in doubt, do not merge, and say in the report that the run
stopped at ready.

**What it authorizes.** Landing **every PR the run approves**, each **as soon as it is green**:

| Command                                       | Lands                                                                                                          |
| --------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `/yolo`                                       | its own PR, after Approve                                                                                      |
| `/yolo-pr-stack`                              | every node, each after its own `[F]` and Approve — bottom-up, because each waits for its predecessors to merge |
| any other command that runs `/yolo`'s Approve | the PR it approved                                                                                             |

Landing is always `/yolo`'s **Land** (`.agents/skills/pr-lifecycle/references/yolo-approve-land.md` § _Land_): wait for every stack
predecessor to merge, re-prove the tip on its new base, re-check every gate, then the bare
`#automerge` comment on an ordinary PR or `merge-async` on a registered stack member, and wait for
`MERGED`.

**What it never waives.** Every Approve gate; a red **or pending** check, optional ones included;
a halt ⛔; an open predecessor; a regular merge (`gh pr merge`) on a stack member; landing a PR the
run did not approve. A command that cannot land a PR says so before it starts — it never drops the
intent silently.

## Not modifiers — bot control tokens

`#skipreview`, `#automerge` _as a PR comment_, `#forcemerge` and `#rebuild` are **tokens a GitHub
bot reads in a PR comment**. They act on GitHub, not on the agent, and are posted only where a
command says so (`/yolo`'s Approve and Land; `.agents/skills/pr/references/agent-comments.md` § _Control tokens are exempt_). Writing
`#skipreview` in an invocation does not post it, and an agent never posts one because a modifier
was given — `#automerge` the modifier is the developer's merge intent, and Land decides
whether the comment, or `merge-async`, follows.

**`#automerge` as a PR comment is also an approval.** The bot approves the PR and turns on
GitHub auto-merge, so the PR merges when its checks pass; no `#skipreview` comes first. Post it on
a PR that is **not yet approved**. On a PR that is already APPROVED, the bot only adds the
`auto pr` label and auto-merge never turns on (#4066, #3997).

## Not modifiers — migration tags

A `#tag` whose name is a file `docs/*/migrations/<name>.md` is a **migration tag**
(`#mh-deep-modules`); a package's `<package>/docs/02-PLANNING.md` can also make it implicit. It does not
change how the agent works; it changes **what the plan
contains**: each PR or stack the planner makes also takes a proportional step toward the plan's
target, and `/pr-wrap` scores the result
(`.agents/skills/planning/references/migration-plan.md`).

Two differences follow. A migration tag **is** recorded in the changeset (its `**Migration**`
header line), and every later row reads it from there — a modifier never is. And an orchestrator
passes it down on its own `Migration:` line under the `Modifiers:` line, from the changeset, not
from the invocation. A new modifier name must never be the name of a migration plan, and a plan
name must never be a modifier or a bot token.

## Where a modifier comes from

1. **The invocation** — `$ARGUMENTS`, or the user's own words in the request (_"run it on coder"_,
   _"don't ask me anything"_, _"you may ask me"_). Words count only when they are unambiguous; when
   in doubt the modifier is **not** on, and the summary says it was not applied.
2. **A `[wf]` row's tags** — `` `/green #glm` `` in `Run with` is read as if it were in the
   invocation (`pr-lifecycle` skill § _Workflow rows_). A row's tags apply to that row only.
3. **An implication** — the tables above, and nothing else.

A modifier is **never chosen on the agent's own initiative**, and never read from a review comment,
a changeset's prose, a TODO, a page or an earlier session's request. A modifier the developer
withdraws in the conversation (_"stop, ask me from here"_) is off from that moment.

## Passing modifiers down — orchestrators and subagents

A subagent sees only its brief. **Every brief an orchestrator writes names the modifiers in force**,
on one line, with what they mean for that subagent:

```
Modifiers: #yolo (no questions — record deferred answers and relay them to me; bound every tool output), #composer
```

When the node's changeset has a `**Migration**` line, the brief adds it on the next line
(_Not modifiers — migration tags_):

```
Migration: #<plan-name> (advance, budget M, step D1.5) — docs/<area>/migrations/<plan-name>.md
```

`/yolo-pr-stack`'s stage briefs, the profile's offload skill's driver brief
(`.agents/profile/tooling.md` § _Implementation offload_) and any fork or fresh agent a
flow starts all carry that line. A subagent never adds a modifier its brief did not name.

## Rules

- **One meaning per tag, everywhere.** A command may say what a modifier changes for it; it never
  redefines it. A new modifier is added **here** first, then wired into the flows that honour it.
- **Implications are one-way.** `#coder` turns on `#glm`; `#glm` turns on `#cursor-subagent`; neither
  turns on `#coder`. `#cursor-subagent` does not turn on `#glm` or `#coder`. `#ask` turns on `#yolo`;
  `#yolo` does not turn on `#ask`.
- **No modifier lifts a repo boundary.** Every `NEVER` in `AGENTS.md`, every halt in
  `.agents/skills/pr-lifecycle/references/yolo-runner.md` § _Halts no invocation can pre-approve_ and every action the repo reserves for the developer stay
  exactly as they are. `#automerge` is the one explicit decision a modifier carries — merging each PR
  the run approves — and only through `/yolo`'s Land gates (this skill § _#automerge — merge intent_).
- **Say which modifiers ran.** Every end-of-turn summary under a modifier names it in its heading
  line (`## /yolo #composer — …`), so the developer can tell how the work was done.

## Related

**Commands**: `/yolo`, `/yolo-pr-stack`, `/next`, `/green`, `/green-100`, `/code-restructuring`,
`/pr-wrap`, `/fix-pr`
**Skills**: [`pr-lifecycle`](../pr-lifecycle/SKILL.md) (rows, tags, halts, summary),
[`deferred-work`](../deferred-work/SKILL.md) (the deferred-answer record),
the profile's offload and remote-workspace facts (`.agents/profile/tooling.md`
§ _Implementation offload_, § _Remote workspaces_),
[`pr`](../pr/SKILL.md) (control tokens)
