# /fix-pr — checks: collection, diagnosis, and the CI exit condition

Steps 3 and 6 of the `/fix-pr` procedure (`.agents/skills/pr/references/fix-pr.md`).

## Step 3: Collect workstream B — checks, without waiting for the full run

```bash
gh pr checks <N>        # TSV: name<TAB>pass|fail|pending — exits non-zero while pending; expected
```

- **Failed checks** enter the fix queue immediately.
- **Pending checks do not block the loop.** Fix what is already actionable (failed checks, agreed
  comments) and re-read `gh pr checks` between units of work. New failures join the queue **as
  they appear** — a check that fails at minute 3 gets diagnosed while its siblings still run.
  Only when the queue is empty and checks are still pending does polling become the foreground
  activity — use the existing script with a short budget per wait, never one blocking 30-minute
  call:
  ```bash
  POLL_ATTEMPTS=4 POLL_SLEEP=45 scripts/poll-falcon-pr-check.sh <N>   # exit 2 = still pending, re-check queue
  ```

**Diagnosing a failed check.** For a CI check, follow the profile's CI-tracing skill
(`.agents/profile/tooling.md` § _CI build tracing_) and read its known failure
patterns before interpreting anything. Classify each failure:

| Class                                                                                                                  | Action                                                                                                                                                            |
| ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Change-caused** (this PR broke it)                                                                                   | Fix queue — treat like an agreed review comment                                                                                                                   |
| **Wix Standards / CI Police**                                                                                          | Fix queue; use the wix-standards server via `@mcp-s/cli` (`wix-standards__get_results` / `wix-standards__describe_rule`) to see the exact rule                    |
| **Flaky / infra / known timeout** (e.g. `test:sled`, rustup ETXTBSY — check `docs/<area>/kb/` and the skill's catalog) | Report with evidence. When it blocks a green run, **halt ⛔** naming the check and the retrigger — never retrigger, cancel, or start a flakiness build unprompted |

Reproduce a change-caused failure locally before fixing — run **the failing test itself**, or
`type-check` in the affected package, never the package's or the repo's whole suite
(`.agents/skills/testing/references/test-scope.md`) — fixing from log text alone is guessing. In a fresh worktree remember
a targeted package build first (the profile's build command (`.agents/profile/commands.md` § _Build a package_) — missing dist/protogen artifacts
masquerade as code bugs).

## Step 6: Exit condition — CI finished on the head SHA

This command is done only when CI has finished **on the current head SHA** and the bots have had their
say on it. Until then the loop keeps going, and this command's turn stays open.

**6a. Wait for the checks to register before you wait for them to finish.** Right after a push the
rollup has not picked up the new run yet, so "zero pending" is true before CI has even started. Pin
the SHA and wait for its check runs to exist:

```bash
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
BRANCH=$(git branch --show-current)
SHA=$(git rev-parse HEAD)
[ "$SHA" = "$(git rev-parse "origin/$BRANCH")" ] || { echo "local HEAD not pushed" >&2; exit 1; }
gh api "repos/$repo/commits/$SHA/check-runs" \
  --jq '.check_runs[] | select(.name | test("Falcon|codebot";"i")) | {name,status,conclusion}'
```

Poll that until **Falcon** and **codebot-review** both exist on `$SHA` and have left
`queued`/`in_progress`, with Step 3's short budgets between units of work. When the fix queue is
empty and only waiting remains, run the poll in the background if the harness would time out a
foreground call, **and keep this command's turn open on it**. A running poll is not a reason to end
the turn. Silence never means "probably fine".

**6b. Every push restarts 6a.** A fix pushed in the loop gets a new `$SHA`. Re-pin it and wait
again. A result from the previous SHA says nothing about this one.

**6c. Final sweep once CI is terminal.** codebot-review posts its inline comments when it
completes, which can be after the last fix round's triage. Once both checks are terminal on `$SHA`,
run Step 2 (collect every thread) **once more**. Anything new goes back into the loop. It is
done when a sweep finds nothing new on a terminal, green `$SHA`.
