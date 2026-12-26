# Cursor agent offload of `/green` and `/green-100`

## Cursor agent offload (`#cursor-subagent`, `#glm`, `#coder`)

With `#cursor-subagent` (or `#composer`), `#glm`, or `#coder` in the request, this command's work is done by the Cursor
agent (`agent -p`), driven by the smallest allowed subagent (Sonnet · low on Claude Code; GLM · low on Cursor — only GLM/Composer families there, `-flash` variants preferred) — the
profile's offload skill (`.agents/profile/tooling.md` § _Implementation offload_), stage G, with the
skill's **row consent**. `#composer` uses `COMPOSER_MODEL`; `#glm` uses `glm-5p3-flash`; `#coder` runs on a Coder workspace (`coder-remote` skill) and implies `#glm`. The main agent readies the host (guiding the user through a missing Cursor agent
CLI or login), runs the preflight, briefs the driver, reports a halt — the row's ⛔, written, committed and pushed by the Cursor agent — in its
end-of-turn summary, and verifies the result. Every step of the command's procedure still runs; only who types changes.
Only on request — never chosen on the agent's own initiative. Every modifier this command honours,
`#yolo` included, is defined once in the `behaviour-modifiers` skill
(`.agents/skills/behaviour-modifiers/SKILL.md`).

For `/green-100`, the stage runs with `.agents/skills/tdd/references/green-100.md` in place of `.agents/skills/tdd/references/green.md`, and the coverage gate (Phase B) is part of the stage.
