# Deferred work — rules

The rules every write to a record follows.

- **Full planned scope is the deliverable.** A TODO for planned scope needs a named blocker, refuted
  alternatives, and recorded developer consent. Without those, finish the work.
- **One file per item, and one item per file.** Never add a _second item_ to an existing file — that
  is the shared append-point this layout removes. It is **not** a rule against editing a record:
  updating an item's **own** file is required, and a code issue's `Measurement history` and
  `Verified by hand` sections are explicitly append-only across runs. New item → new file; new
  information about an existing item → edit that item's file.
- **No index**, in either record. The listing is the index.
- **State _why_, not only _what_.** The blocker paragraph is what the next planner's Step 2b acts on;
  a TODO without one is unusable and should not be written.
- **Verify a code issue by hand before treating it as a prerequisite.** Every analyzer has blind
  spots; an unverified finding is a lead.
- **Re-analysis reconciles; it never duplicates.** One open code-issue file per symbol, ever.
- **Missing-tests is never a delete.** Those symbols are referenced from production.
- **Step 2b is mandatory in planning**, and every relevant item gets a verdict in the changeset's
  `## Prerequisites` — including the ones you decide not to fix.
- **A restructure prerequisite runs before green, in its own commit, and implements nothing.**
- **A ground-softening restructure is suggested, never decided.** Justify it by a named difficulty in
  the change at hand, measure its blast radius before proposing, and record the observation if the
  developer declines.
- **Never absorb a large restructure into a feature change or a feature stack node.**
- **Delete a record when it is fully resolved; never mark it `Resolved`.** The fix commit carries
  the `git rm`, so the record cannot outlive its item. A leftover `Resolved` file is a defect: it
  reads as open work to every scan. (Open-items queries that exclude `Status:** Resolved` stay
  correct, because no file carries the token any more.)
- **Record a partial fix as partial.** The record stays open, gains the improved numbers, and has its
  _What is left_ / _What would close it_ narrowed to the remainder. A partial fix deleted as
  if resolved hides the remainder from the next Step 2b — worse than not recording it at all.
- **`/green` writes the outcome into the changeset, not only into the record.** The changeset's
  `## Prerequisites` → `Outcome` column is the only place the mapping from a change to the records it
  touched exists, and the changeset is deleted at wrap — which is why `/pr-wrap` gates on it and
  `/wrap-context-docs` reads it before deleting.
- **Wrap deletes the records the changeset resolved, and only those.** Unlike
  `docs/<area>/1-WIP/`, which wrap empties, these files are package documentation: a wrap removes
  exactly the ones its Outcome column marks ✅ Resolved and leaves every other record alone.
- **A deferred answer is closed only by the developer's answer**, given when asked
  (`/review-deferred-answers`, or an interactive plan's interview). The record is deleted whatever
  the answer: confirmed, or overridden, in which case the code left to change becomes an
  `Overridden answer` TODO in the same commit. No command deletes one on its own judgment, except a
  superseded one, and wrap leaves them alone.
- **These records are the one thing `/analyze-code-issues`, `/green` and a `#yolo` run may write
  into `<package>/docs/` (and, for a Product deferred answer, `docs/<area>/deferred-answers/`)
  directly.** Everything else under a package's `docs/` goes through the changeset
  workflow in `docs/<area>/1-WIP/` (AGENTS.md's rule). A record is not prose about how the code works —
  it is a standing measurement with its own reconciliation contract, and routing it through a
  changeset would tie a record's life to a changeset's instead of to its item's.
- **A comment that cites a deleted record is read through git.** Source comments, `AGENTS.md` files and
  changesets name records by path, and a resolved record's path stops resolving. That is expected:
  `git log --diff-filter=D -- <path>` finds the commit that deleted it and its message says what closed
  it. Do not resurrect a record to satisfy a citation.
- **Refer to a record by its path in backticks, not a Markdown link.** Both trees are versioned
  together now, so a link would resolve — but a code issue is _renamed_ when the symbol it names
  moves, and a link would rot silently where a backticked path reads as the identifier it is.
