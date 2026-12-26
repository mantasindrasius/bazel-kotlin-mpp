# Merge gate — pr-gate

Before posting `#skipreview`, merging, or reporting a PR as ready to land, ask the gate instead of
re-checking by hand — the profile's PR-readiness check (`.agents/profile/commands.md`
§ _PR readiness checks_), which reads the PR's mergeability, checks and open threads in one call.
If the profile names none, re-check by hand the same items this section lists.

```bash
<the profile's PR-readiness check> <N>                 # MERGEABLE | BLOCKED + reasons, one line
<the profile's PR-readiness check> <N> --pre-approval  # same, minus the missing approval: may #skipreview go out?
<the profile's PR-readiness check> <N> --json
```

Everything is read on the PR's **current head SHA**: every check (required and optional — pending,
failed and skipped are named), the review bot (its check at head, its summary written for head, open
finding ids **and** unresolved review bot threads — the summary can list none while a P1 thread is
open), every other unresolved review thread, the review decision, `mergeable` and the merge state,
draft and open state; commits behind base are reported. Exit 0 is `MERGEABLE`, 1 `BLOCKED`, 2 an
error (the head moved mid-read — rerun). A `BLOCKED` verdict is the work queue, not a reason to
merge anyway. `check:pr-ready` stays the **pre-review** gate (`/fix-pr` Step 7).
