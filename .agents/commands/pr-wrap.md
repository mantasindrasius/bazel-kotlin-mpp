---
description: Comprehensive PR preparation - validate, refactor, validate cycle; apply every cleanup and file split, solve in place every code issue this PR added, decide each open TODO and list the decisions in the summary; halts the Wrap row instead of asking
---

## PR Wrap

Follow the step contract in `.agents/skills/pr-lifecycle/SKILL.md` § _Step contract_. Run the `/pr-wrap` procedure, in order:

1. `.agents/skills/code-cleaning/references/pr-wrap.md` § _PR Wrap - Prepare Changes for Pull Request_, § _Workflow row_, § _Cursor agent offload_, § _Stack Branches_, § _Prerequisites_, § _Steps (Execute in Order)_
2. `.agents/skills/code-cleaning/references/pr-wrap.md` step § 0 (stack rebase), § 1 (validate changes), § 2 (validate tests), § 3 (production readiness)
3. `.agents/skills/code-cleaning/references/pr-wrap-file-length.md` step § 4 (file length gate)
4. `.agents/skills/code-cleaning/references/pr-wrap.md` step § 5 (code quality), § 5.5 (review bar self-review), § 6 (final validation), § 7 (linting and type checking)
5. `.agents/skills/code-cleaning/references/pr-wrap-reconcile.md` step § 7.4 (migration score), § 7.5 (deferred-work prerequisites), § 7.6 (TODOs and code issues this PR added); `.agents/skills/code-cleaning/references/pr-wrap-review-bot-policy.md` step § 7.7 (review bot policy)
6. `.agents/skills/code-cleaning/references/pr-wrap-docs-and-ready.md` step § 8 (wrap the docs), § 9 (open the PR ready), § _Correct the title before marking ready_, § 9.5 (readiness check), § 10 (summary)
7. `.agents/skills/code-cleaning/references/pr-wrap.md` § _Output Format_, § _Rules_
