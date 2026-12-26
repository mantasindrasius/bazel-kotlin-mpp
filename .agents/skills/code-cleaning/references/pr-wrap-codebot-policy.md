### 7.7. Codebot policy — review `REVIEW.md`, `RISK.md` and `.codebot/config.json`

Codebot reads three repo files on every review: `.codebot/config.json` (the auto-approve policy:
accepted risk per path), `RISK.md` (corrections to its risk level, per path) and `REVIEW.md` (what
to report, what not to, which rules to cite). They name paths and repeat rules from `AGENTS.md`, so
a PR that moves, adds or removes those goes stale. A stale path matches nothing and fails silently:
an area that needs a person gets auto-approved.

**Every wrap runs item 4** — reading both files against the diff is cheap, and guidance goes stale
without any path changing. Items 1–3 and 5 run only when the diff adds, deletes or renames a file,
adds a deploy file (`Dockerfile`, `templates/*.erb`, `.falconrc.json`), or touches the root
`AGENTS.md` or one of the three files.

Run `.agents/skills/coding/references/changed-files.md` § _Identify the changed files_ to resolve
`$mb`, then, **in the same shell call** (a later call starts without `$mb`):

```bash
git diff "$mb"..HEAD --name-status --diff-filter=ADR | head -200   # added, deleted, renamed
# every override pattern must still match a tracked file
jq -r '.autoApprove.overrides[].paths[]' .codebot/config.json | while read -r p; do
  [ -n "$(git ls-files ":(glob)$p" | head -1)" ] || echo "STALE override: $p"
done
```

Check, and fix in this PR:

1. **No stale path.** Every override pattern printed nothing above. Every path or glob in `RISK.md`
   and `REVIEW.md` still matches a tracked file (`git ls-files ":(glob)<pattern>"`). A moved
   package carries its entries to the new path; a deleted one takes its entries with it.
2. **New sensitive surface covered.** A package or directory this PR added that handles money,
   identity or permissions, personal data, or secrets gets an override with `acceptedRisk: none`
   and a `RISK.md` **CRITICAL** entry saying why. A new deploy file outside the existing globs gets
   `low` and a `RISK.md` **HIGH** entry. A new low-stakes area that is never deployed (docs,
   tooling, prototypes) may get a `RISK.md` **LOW** entry.
3. **Rules still match.** When the PR changes a rule in the root `AGENTS.md` that the root
   `REVIEW.md` restates under its _Repository rules worth citing_ heading, update `REVIEW.md` to say
   the same thing.
4. **Guidance still true.** Read `REVIEW.md` and `RISK.md` against what this PR changed, not only
   their paths: a lifecycle, directory role, trust boundary or _Do not report_ entry the PR made
   untrue is corrected here, and a Codebot dismissal reason this PR's `/fix-pr` proposed as a
   `REVIEW.md` entry is added once the developer agreed in the thread.
5. **Config still valid.** `jq -e . .codebot/config.json` passes — plain JSON, no comments — and
   it uses only the keys of Codebot's schema (`wix-private/codebot`,
   `packages/codebot-config/src/repository-config.ts`). An unknown key fails every review.

An edit to `.codebot/`, `RISK.md` or `REVIEW.md` means Codebot will not auto-approve this PR. That is by design
for a policy change. Say so in the summary. Never weaken an override (raise its `acceptedRisk`, or
delete it while its area still exists) without a ⛔ halt for the developer's decision.

Report one line: `✅ policy current` · `✏️ <n> entries updated (<what>)` · `✅ guidance current — paths not checked (no path or rule change)`.
