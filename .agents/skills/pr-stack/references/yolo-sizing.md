# `/yolo-pr-stack` — sizing every subagent

Part of the `/yolo-pr-stack` procedure. A section named here but held elsewhere: `references/yolo-overview.md` § _Section map_.

## Sizing every subagent — model and effort, always stated

**Every subagent this command starts gets an explicit `model` and an explicit `effort`.** No stage
runs on a default. The command's own instruction is what authorises passing `effort` on the Agent
call. The one exception is where effort cannot be set — an agent continued with `SendMessage` keeps the
effort it started with, and the Composer model on Cursor has no effort knob — and there the ledger and
the announcement say `inherited` or `n/a`, not nothing.

**Haiku may be set up to `xhigh`.** Effort is how a small node on a small model gets enough depth;
reach for a larger model only after the effort ladder is spent.

**Model families — the developer's constraint (2026-11-10):** on **Cursor, only the GLM and
Composer model families may be used** — never Claude, and no other vendor's family. The rubric's
tier names are family-agnostic sizes; on Cursor they map: **Haiku → Composer**, **Sonnet → GLM**
(the session's own family, passed as `inherit`), **Opus → GLM** (`inherit`). On Claude Code the
rubric's Claude names apply as written. Prefer `-flash` variants wherever a family offers them. Every announcement names the family and version actually used, and the
ledger records it.

**The input is the changeset's `**Complexity**: N/5` header line** (scored at planning, see
`pr-lifecycle/references/changeset.md` § Header Metadata, re-scored in the red commit). A changeset without one is scored
now from that rubric and the announcement says so. The orchestrator may move **one row** off the score
when the red commit contradicts it (far more failing tests, or more packages, than planned) — never
silently, and never more than one row.

Which column a row takes follows its place in the node's table: the **Green row** is `[G]`, the
**Wrap row** is `[W]`, and the post-wrap procedures — `/fix-pr` and `/yolo`'s Approve — are `[F]`;
they are not rows. A row the developer added is sized by its neighbours, and since Wrap is the last
row, it takes `[G]`'s.

| Complexity | `[G]` the Green row | `[W]` the Wrap row |
| ---------- | ------------------- | ------------------ |
| **1**      | Haiku · low         | Sonnet · low       |
| **2**      | Haiku · medium      | Sonnet · low       |
| **3**      | Haiku · high        | Sonnet · medium    |
| **4**      | Haiku · xhigh       | Opus · low         |
| **5**      | Sonnet · medium     | Opus · medium      |

- **`[G]` retry.** A stage that returns 🔴 because the model was out of its depth may be retried
  **once, one row up** (score 1 → 2 … 4 → Sonnet · medium). Sonnet · medium is the ceiling
  (on Cursor: the GLM tier). A node that
  seems to want more has a boundary problem: the stage stops and says so rather than escalating
  silently. Record both attempts.
- **`[W]` raise.** `[W]`'s effective score is the complexity **+1** (cap 5) when `[G]` needed its
  retry, a file this PR pushed has to be decomposed (over its limit — 500 production / 1000 test), or the code-issue gate found
  added issues. Opus · medium is the ceiling (on Cursor: the GLM tier).
- **`[F]` continues `[W]`'s agent**, so it keeps `[W]`'s model and effort. A fresh `[F]` (the original
  is gone — context exhausted, restart, or a reopened layer) uses `[W]`'s row for the node.
- **Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`) driver:** the smallest allowed subagent for the
  harness — Sonnet · low on Claude Code; GLM · low on Cursor (`-flash` variants preferred) — passed explicitly. The Cursor agent
  runs `#composer` → `COMPOSER_MODEL`, `#glm` / `#coder` → `glm-5p3-flash`, effort `n/a`.

### Announce the choice — every time a subagent starts

Before each Agent call, in the orchestrator's own text, **one line to the user** saying what was chosen
and why. One line per subagent, never batched, never skipped because several nodes dispatch at once.
It names the node, the stage, the model · effort, and the **reason** — the complexity score and the
signals behind it:

```
▶ n3 #2402 [G] row 3 /green → haiku · xhigh — complexity 4/5 (two packages, proto change); first attempt
▶ n1 #2401 [W] row 4 /pr-wrap → sonnet · medium — complexity 2/5 raised by 1: [G] needed its retry
↗ n3 #2402 [G] retry → sonnet · medium — haiku · xhigh stopped 🔴 out of its depth on the proto seam
▶ n3 #2402 [F] /fix-pr + Approve → continues [W]'s agent (sonnet · medium, effort inherited) — round 1
▶ n5 #2406 [G] row 3 /green → haiku · high — complexity 3/5 moved up one row: red commit has 14 failing tests, plan said 6
▶ n2 #2404 [W] row 4 /pr-wrap → sonnet · low — complexity 1/5; resuming at W, evidence: CI green on 3fa9c1e
```

The same model, effort and reason go in the ledger row. A user who disagrees can say so on the spot;
the next start uses their answer.
