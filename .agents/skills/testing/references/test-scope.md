# Test scope — which tests a local run executes

A local test run executes **the PR's tests**, never more by default. Package-wide and repo-wide
runs are exceptions, and the full run of an exceptional change belongs to CI, not to the agent.

Falcon runs every package's every tier on every push. A local full run repeats that work, blocks
the session for minutes to an hour, and proves nothing CI will not prove anyway.

## The PR's tests

The selection is the union of:

1. **The test files the PR added or changed.**
2. **The tests that exercise the production files the PR changed**, in every tier they live in —
   an e2e test that drives a changed endpoint, tool or RPC counts as much as a unit test that
   imports the changed module. For e2e and it tests, find them by the name of the endpoint, tool or
   RPC (`grep -rl`), because they do not import the module.
3. **The suites the changeset names** — `## Verification`, and the planned red tests.

```bash
base=$(gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || echo master)
mb=$(git merge-base "origin/$base" HEAD)
git diff --name-only "$mb" -- <pkg-dir>          # what the PR changed in this package
git ls-files -o --exclude-standard -- <pkg-dir>  # and what is not committed yet
```

Run the selection through the package's own toolchain. Do the setup the tier script does first
(for example `nx run @wix/<pkg>:gen:protos`) — copy it from the script, do not skip it.

| Runner      | `<runner>` — run named test files                              | `<name filter>` — one test by name               | Tests related to changed files                                                                                        |
| ----------- | -------------------------------------------------------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------- |
| vitest      | `vitest run --config <tier config>`                            | `-t "<test name>"`                               | `vitest run --config <tier config> --changed "$mb"`, or `vitest related --run --config <tier config> <source files…>` |
| pytest      | `uv run pytest`                                                | `-k "<test name>"`, or `<file>::<test function>` | none — name the files                                                                                                 |
| node --test | `node --test`                                                  | `--test-name-pattern="<test name>"`              | none — name the files                                                                                                 |
| cargo       | none — the profile's Rust test command, never `cargo` directly | `<test name>` as the argument                    | none — filter by name                                                                                                 |

Commands elsewhere in `.agents/` write the profile's single-test-file command;
put the package's runner from this table in place of `<runner>`.

**`--changed` and `related` follow imports only.** They do not find item 2's e2e and it tests that
reach the changed code by endpoint, tool or RPC name. Run those files too, by name:
The profile's single-test-file command (`.agents/profile/commands.md` § _Run one test file_) takes the name-matched files.

**Do not append files to a tier script whose command already names a directory.**
the profile's single-test-file command for `tests/unit/test_x.py` expands to
`pytest tests/unit … tests/unit/test_x.py`, which runs the whole `tests/unit` directory.
For the same reason, `yarn test <file>` is not "one file": at the root it is `nx run-many` over every
package, and in a package whose `test` chains its tiers (`yarn test:unit && yarn test:it && …`) the
file reaches only the last tier while the others run in full. Call the runner directly.

Name the selection in the step's summary — the files and why each is in — so that a reader can see
what did **not** run locally.

## Package-wide and repo-wide runs

`yarn test`, `yarn test:unit`, `yarn test:it` and `yarn test:e2e` at the repo root run **every
package** (`nx run-many`). the profile's test-tiers commands (`.agents/profile/commands.md` § _Test tiers_) run **every tier of one package**.
Neither is the PR's tests. Use them only in one of these cases:

| Case                                                                                                                                                      | Example                                                                                                                                                                                   | Where it runs                                                                                                                                                      |
| --------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Explicit intent** — the command or skill exists to measure the whole suite                                                                              | `/green-100`'s coverage gate; a standalone `/analyze-code-issues`; the full-coverage TODO under `/pr-wrap` 7.6a when the changeset plans it; `/depart-project`; the developer asks for it | locally, as that command says                                                                                                                                      |
| **Exceptional change** — the changeset declares a large-surface refactor or redesign: many modules or packages, a shared contract, a cross-cutting rename | a redesign across packages; a transport replaced                                                                                                                                          | **CI.** Locally run the PR's tests; push, and read the full result from CI (the profile's CI-tracing procedure, `.agents/profile/tooling.md` § _CI build tracing_) |

A step that wants the full result of an exceptional change and has no CI run yet records
`full suite — pending CI @ <sha>` and moves on. It does not start the full run locally.

## `/code-restructuring` decides its own scope

A behaviour-preserving move must prove that nothing changed, and how far "anything" reaches depends
on the plan. So `/code-restructuring` step 1 picks the scope from the plan's blast radius — the
moved files and their importers for a local move, up to whole packages or CI's full run for a
restructure across packages — and records the choice and the reason in `## Baseline`.

## Baselines

A step that needs a green baseline before it changes code (`/plan-red` step 7, a migration's State A) runs the **same selection** on the
unchanged code: the tests of the files it is about to change, and the suites it is about to add
to. A pre-existing failure outside that selection is CI's to report, not the baseline's.

## A CI failure outside the selection

When Falcon reports a failure in a test the selection did not include, reproduce **that test**
locally (`/fix-pr` step 3), then add it to the selection for the rest of the PR.
