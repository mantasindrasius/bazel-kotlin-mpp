# Restructure prerequisite of `/green`

## Step 0.5 — Execute the Changeset's Restructure Prerequisite, BEFORE any implementation

Read this changeset's `## Prerequisites` section. If it has a **Restructure Prerequisite** block,
that restructure runs **now** — before the red review in step 1 and before a single line of
implementation. Implementing on top of a structure you are about to change means writing the code
twice and handing the reviewer a diff that is a behaviour change and a mechanical move at once.

If the changeset has no `## Prerequisites` section, or the section names no restructure, skip to
step 1.

1. **Read the restructure changeset** the block names (`Type: Refactor`, in `docs/<area>/1-WIP/`) and
   load the `code-restructuring` skill (`.agents/skills/code-restructuring/SKILL.md`). Run
   `/code-restructuring` against it.
2. **Baseline carve-out — the one thing that differs from a standalone restructure.**
   `code-restructuring` step 1 treats a red baseline as a stop, and this branch is red on purpose:
   `/plan-red` wrote failing tests here. The baseline is therefore **green everywhere except this
   changeset's own planned red tests**, which the restructure changeset's `## Baseline` lists by
   name as known-red. Anything red that is _not_ on that list is still a stop — halt the row ⛔ with
   the failures in Result, and do not restructure on top of it.
3. **The restructure rewrites this changeset's red tests too.** Their imports and paths move with
   everything else, mechanically, through the language service. After the apply, re-run them and
   confirm **each still fails for the same reason it failed before**. A planned red test that went
   _green_ during a restructure was not fixed — it was broken, or it was never testing this
   changeset's behaviour. Halt the row ⛔ either way, naming the test.
4. **It implements nothing.** If a seam turns out to need this changeset's behaviour to exist first,
   that is a planning error, not a licence to slide implementation into the restructure. Halt the
   row ⛔ and name the Plan row in Result — the options are a re-sequence of the prerequisite or a
   re-plan.
5. **Its own commit**, before any implementation commit, with the restructure changeset's
   before/after baseline numbers in the message body. Never fold it into an implementation commit.
6. **Delete the code issues it resolved** — `git rm` each `<package-dir>/docs/code-issues/` file the
   block named, in this commit, with the new measurement in the commit message.
   **Delete the spent plan in the same commit** — `git rm -r <source-package-dir>/restructure/<slug>/`,
   or `rm -r` when it was never committed — and
   clear `.restructure/`. A plan is a build input; it does not stay on the branch after its apply
   (`code-restructuring` step 8).
7. Check the box in the changeset's `## Prerequisites` and in the `## TODO` checklist
   (`Restructure prerequisite`).

On a **stack branch**, this runs after step 0's rebase and gate, and only for a restructure this PR
**owns**. A restructure declared under `## Inherited Restructure — expect rewrite` belongs to another
node: you inherit its result through `/pr-stack-rebase`, you never execute it from here.
