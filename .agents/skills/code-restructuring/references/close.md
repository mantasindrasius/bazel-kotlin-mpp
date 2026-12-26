# Step 8 — close the changeset

## 8. Close the changeset, then wrap it

Write the after-numbers into the changeset beside the baseline, **delete the code issues this run
resolved** — `git rm` each `<package-dir>/docs/code-issues/` file the changeset named, with the new
measurement in the commit message — tick the Restructure row's TODOs, and record what
the run actually did — a seam refused, a facade added, a member the vocabulary could not reach, and
**every visibility widening the run reported**, with the doc comments it falsified now corrected. The
applied tree is allowed to differ from the step-4 proposal, so **re-check the Wrap row's TODOs against
what landed, not against what you proposed.**

**Delete the spent plan in the same commit.** `git rm -r <source-package-dir>/restructure/<changeset-slug>/`
(the plan, and the directory with it) when a halted run committed it, `rm -r` when it was never
committed, and clear the run state (`rm -rf .restructure/` — gitignored,
but a journal left behind translates the _next_ plan's coordinates a second time). Record in the
changeset's `## Plan` section the operation count and the commit that applied it — not the path, which
no longer exists. Confirm nothing is left:

```bash
git ls-files '*/restructure/*/plan.jsonl'    # must print nothing
```

Close the Restructure row ✅ with the comparison and commit it with the apply. The wrap is the
changeset's Wrap row: its `/wrap-context-docs` runs at the moment the PR is set ready for review — not
while it is a draft, not after merge. For a restructure it executes a deliberately small wrap:

- **The changelog entry, always.** A new release-note file in each affected package's
  `docs/<area>/changelog/YYYY-MM-DD-short-description.md` — or the package README's history where the package has no `docs/` — naming what
  moved, stating that behaviour is unchanged, and carrying the baseline-vs-after numbers that back the
  claim. This is the audit trail, and for most restructures it is the whole wrap.
- **Dev docs only where the restructure made them false**, per the Wrap row's TODOs, rewritten to State
  B: the new layout stated plainly, with no "moved from" and no "previously".
- **Nothing else.** `/wrap-context-docs` otherwise merges a changeset's State B across the package
  docs; here most of State B _is_ State A. Rewriting architecture prose that is still accurate is churn
  a reviewer has to read and cannot verify against anything.
- **No PRD and no feature-doc changelog under `docs/<area>/`.** Those describe behaviour, which did not
  change. The exception is a package whose product _is_ its structure — a public API surface, a
  restructuring tool — where the surface moving is itself the user-visible change.
