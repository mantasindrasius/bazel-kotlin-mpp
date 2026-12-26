---
name: tdd
description: 'Drive test-first implementation using failing acceptance tests, red/green cycles, bug reproduction, and exploratory green investigations. Use when implementation is underway or the user asks for test-first execution, red-green-refactor work, acceptance-test-first delivery, or a failing-test-based bug fix workflow.'
---

# Test-Driven Development (TDD)

This skill guides you through the Test-Driven Development workflow using the strict red-green-refactor cycle. It is the single entry point for TDD execution and replaces the narrower red/green execution prompts as a standalone skill.

Use `plan-tdd-one-shot` when the user wants a detailed rollout plan before implementation starts.

**Workflow rows.** The red and green phases run as `## Workflow` rows (`/red`, `/plan-red`,
`/green`, `/green-100`, `/green-attack`) under `.agents/skills/pr-lifecycle/SKILL.md`; where
this skill says _halt_, it means that skill's halt.

The `test-writer` and `tdd-implementer` behaviours are folded into this skill. On Cursor those
subagents still exist (`.cursor/agents/`) and remain the preferred way to run the red and green
phases there; elsewhere this skill carries the same behaviour directly.

## Core TDD Principles

**CRITICAL**: Never skip, remove, or workaround tests that are hard to overcome. If a test is challenging:

1. Stop and analyze why the test is difficult
2. If quality code cannot get past it, halt the row: the challenge goes in Result, the options in
   the summary's _Needs you_
3. The developer's answer arrives on re-invocation — act on it then
4. Never make tests pass through false positives or negatives

## The cycle

Red, then green, then refactor. Never skip a phase, and start the next cycle with new failing tests:

- **Red** — write failing tests that define the behaviour, fluent, and verify they fail for the right reasons.
- **Green** — implement the minimal production-quality code that makes them pass.
- **Refactor** — clean up while every test stays green.

## Running Tests

Run the tests of the change — the test you are writing, the tests of the files you change — in
the package, through its own runner (`.agents/skills/testing/references/test-scope.md`):

```bash
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)
the profile's single-test-file command (`.agents/profile/commands.md` § *Run one test file*)  # every test related to the change
```

Never the root `yarn test` / `yarn test:<tier>`: they run every package in the repo, which is CI's job.

**Run tests frequently** during each phase to verify state.

## Branches

Read and run the reference that matches the work in hand:

| When                                                                                                                           | Read and run                                                                                                                                                                                                                                  |
| ------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Choosing where to start, or running the red, green, green-attack or refactor phase, its phase transitions or its quality gates | `.agents/skills/tdd/references/phases.md` § _TDD Cycle_                                                                                                                                                                                       |
| A test is hard to make pass                                                                                                    | `.agents/skills/tdd/references/difficult-tests.md` § _Step 1_ to § _Step 4_                                                                                                                                                                   |
| Judging test quality, what to cover, or how to name a test file                                                                | `.agents/skills/tdd/references/testing-standards.md`                                                                                                                                                                                          |
| Wanting a worked red, green, refactor example                                                                                  | `.agents/skills/tdd/references/example-workflow.md` § _Example Workflow_                                                                                                                                                                      |
| Running the red phase as a command                                                                                             | `.agents/commands/red.md` (procedure: `.agents/skills/tdd/references/red.md`)                                                                                                                                                                 |
| Running the green phase as a command                                                                                           | `.agents/commands/green.md` (procedure: `.agents/skills/tdd/references/green.md`)                                                                                                                                                             |
| Running green with a 100 % coverage gate                                                                                       | `.agents/commands/green-100.md` (procedure: `.agents/skills/tdd/references/green-100.md`)                                                                                                                                                     |
| Exploring a green implementation without forcing passage                                                                       | `.agents/commands/green-attack.md` (procedure: `.agents/skills/tdd/references/green-attack.md`)                                                                                                                                               |
| Reproducing a reported bug with a failing test                                                                                 | `.agents/commands/reproduce.md` (procedure: `.agents/skills/tdd/references/reproduce.md`)                                                                                                                                                     |
| Building a prototype                                                                                                           | `.agents/commands/prototype.md` (procedure: `.agents/skills/tdd/references/prototype.md`)                                                                                                                                                     |
| Needing the complete workflow, testing practices or per-tier test guidelines                                                   | `.agents/skills/tdd/references/tdd.md`, `.agents/skills/tdd/references/testing-practices.md`, `.agents/skills/tdd/references/unit-test.md`, `.agents/skills/tdd/references/integration-test.md`, `.agents/skills/tdd/references/prod-test.md` |
| Detailed one-shot TDD planning                                                                                                 | `.agents/skills/plan-tdd-one-shot/SKILL.md`                                                                                                                                                                                                   |
| The `## Workflow` table, its presets and the step contract                                                                     | `.agents/skills/pr-lifecycle/SKILL.md`                                                                                                                                                                                                        |
| The green phase cannot finish planned scope, or the changeset names a restructure prerequisite                                 | `.agents/skills/deferred-work/SKILL.md`                                                                                                                                                                                                       |
