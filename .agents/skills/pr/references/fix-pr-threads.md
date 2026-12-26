# /fix-pr — review threads: reactions, collection, triage

Steps 2 and 4 of the `/fix-pr` procedure (`.agents/skills/pr/references/fix-pr.md`).

## The reaction protocol

The reactions are the status protocol reviewers see, so they are not optional decoration:

| Reaction    | Meaning                            | When                                                  |
| ----------- | ---------------------------------- | ----------------------------------------------------- |
| 👍 `+1`     | Agree — a fix is coming            | Immediately after triage, **before** starting the fix |
| 🚀 `rocket` | The fix for this comment is pushed | After the push succeeds, on each addressed comment    |

A comment can accumulate 👍 then 🚀 (agreed, then fixed). A 👍 is a promise — never 👍 a comment and
then silently drop the fix; if implementation proves the comment wrong after all, reply saying so.

**There is no negative reaction. Disagreement is a reply, always.** A 👎 is a bare verdict with no
reasoning attached: the reviewer cannot tell whether the claim was factually wrong, out of scope,
or simply misread, and it reads as dismissal from an author who owes an explanation. Everything a
thumbs-down would signal belongs in prose the reviewer can check and argue with — so a disagreement
or a decline gets a reply carrying the reasoning, and no reaction at all. Never post `-1` to any reactions
endpoint.

## Step 2: Collect workstream A — review **threads**, not lone comments

A review comment is not a lone note. Humans reply to bots, react to replies, and refine the ask.
**Collect the whole discussion on every thread**, then triage the thread as one object. Fetch
enough comments to cover the conversation (paginate if `first:50` truncates).

Gather **all three** comment surfaces:

1. **Review threads** (inline code comments) — GraphQL gives resolution state, the REST
   `databaseId` needed for reactions, timestamps, every reply, and **who** reacted (not only
   `viewerHasReacted`):
   ```bash
   gh api graphql -F owner='{owner}' -F name='{repo}' -F pr=<N> -f query='
     query($owner:String!,$name:String!,$pr:Int!){
       repository(owner:$owner,name:$name){ pullRequest(number:$pr){
         reviewThreads(first:100){ nodes{
           isResolved isOutdated path line
           comments(first:50){ nodes{
             databaseId url createdAt updatedAt author{login} body
             reactionGroups{
               content viewerHasReacted
               users(first:20){ nodes{login} }
             }
           }}
         }}
       }}
     }'
   ```
2. **Review summary bodies** — `gh pr view <N> --json reviews`. These do **not** support
   reactions; a verdict on one is expressed as a reply comment instead. Still read any later
   conversation comments that quote or answer that summary.
3. **PR-level conversation comments** — `gh api repos/$repo/issues/<N>/comments` (each has an
   `id` usable with the issue-comment reactions endpoint). GitHub issue comments are a flat
   timeline: a later comment that quotes, `@`-mentions, or clearly answers an earlier one is part
   of that discussion — treat them as one thread when triaging.

### Triage the thread, not the first comment

Sort each thread's comments by `createdAt`. The **latest substantive human ask** is the claim to
validate, read in the context of everything that preceded it. Concretely:

- A later human reply can retract, refine, contradict, or accept the opening comment. An opening
  "please extract this" followed by "actually, leave it, I misread" is a **not-a-defect**, not an
  agree-and-extract.
- A human reply to a **bot** comment (codebot-review, this command's earlier evidence reply, a
  CI bot that is actually asking something) is live review. Do not ignore it because the parent
  was automated.
- A human **reaction** on any comment in the thread is part of the discussion: 👍 on our evidence
  reply is agreement with the reply; 👎 or 👀 on our 🚀 is "look again"; 👍 on the original ask
  from a second reviewer is a second voice on the same claim. Name who reacted in the triage
  table.
- A thread we already 🚀'd, or that the PR author already replied to, is **not** done if a human
  replied or reacted **after** that last author/bot action. Re-triage the whole discussion.
- `isResolved: true` is skippable only when **no human comment or reaction landed after the
  resolution**. A resolved thread that got a new human reply is live — note the earlier
  resolution in the table and triage anyway. Note skipped (truly quiet) resolved threads in the
  report rather than dropping them silently.
- **Outdated threads still count**: the concern may survive the code that moved. Triage them
  against the current code. `isOutdated` means the anchor moved, not that the discussion is void.
- **Idempotency**: `viewerHasReacted: true` for a given content means this run (or a previous one)
  already posted that reaction — never react twice. A comment already carrying our 🚀 is done
  **only if** no later human reply or reaction exists on that thread; otherwise the rocket is
  historical and the new ask is in the queue.
- Pure-automation noise (CI status bots, danger summaries) is not a review comment — ignore it.
  A **Falcon failure comment** is workstream B input, not a review comment. **codebot-review
  comments are review comments** — include them and every human reply/reaction on them.

The user naming a thread explicitly forces it into the queue even when quiet.

## Step 4: Triage **threads** — one verdict per discussion

Read the referenced code and evaluate each **thread** on its merits — the latest substantive human
ask, in the context of the rest of the discussion, including human replies to bots and human
reactions on any comment. **Challenge, don't defer**: a reviewer being the author of the opening
comment does not make it correct, a bot's P0/P1/P2 label is a guess rather than a mandate, a
later 👍 from a second reviewer does not make it mandatory, and the developer being the PR author
does not make the code correct. Verdicts:

| Verdict          | Criteria                                                                                                                                                                                    | Action                                                                                                                                                          |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Agree**        | The comment identifies a real defect, risk, or clear improvement in scope for this PR, worth its fix today                                                                                  | 👍 now; fix in Step 5                                                                                                                                           |
| **Disagree**     | The comment is factually wrong, or the change would make things worse / violates a repo boundary                                                                                            | Post a reply carrying the evidence. **No reaction**, and report it in the summary                                                                               |
| **Decline**      | The claim holds, but the fix costs more than the risk is worth today (rare combination of events, already healed by a sweep/timeout/retry, or guards a caller/path that does not exist yet) | Post a reply with the reasoning (what the failure needs, what heals it, what would make it worth fixing). **No reaction**, and report it with the disagreements |
| **Question**     | The comment asks for information, not a change                                                                                                                                              | Reply with the answer; no reaction, no fix                                                                                                                      |
| **Out of scope** | Valid, but belongs to another PR/stack layer or a follow-up                                                                                                                                 | Reply saying where it belongs (name the layer or offer `/tech-backlog`); no 👍 — that would promise a fix here                                                  |

Post the 👍 reactions as soon as triage lands (this is the "I've seen it, fix coming" signal):

```bash
gh api -X POST repos/$repo/pulls/comments/<databaseId>/reactions -f content='+1'   # review comment
gh api -X POST repos/$repo/issues/comments/<id>/reactions       -f content='+1'   # PR-level comment
```

**Disagreements and declines are posted directly as soon as the verdict is reached, and then reported.** The
reply argues with a teammate in public under the user's GitHub identity, so every one must appear
in the report, quoted or linked — silence about a disagreement is the failure mode, not the
disagreement. Post the reply, and **only** the reply:

```bash
# the drafted reply goes into a scratch file — drafted text and anything quoted from the
# reviewer's comment never gets interpolated inline into shell source
{ printf "🤖 **%s's agent:**\n\n" "$(gh api user -q .login)"; cat tmp/reply-text.md; } > tmp/reply.md
gh api -X POST "repos/$repo/pulls/<N>/comments/<databaseId>/replies" -F body=@tmp/reply.md   # into the thread
```

Every reply and comment this command posts carries that agent prefix — never a control token such
as `#skipreview`, which is posted bare (`.agents/skills/pr/references/agent-comments.md` § _Comments posted on the user's behalf_).

A disagreement reply states what was checked and how, so the reviewer can verify or push back:
name the version, file:line or command that settles it, and say plainly what is not being changed.
A claim contradicted by a passing test should say which test and what it asserts.

On a **Codebot** thread, say the reason in the reply's first sentence (wrong, fixed elsewhere,
out of scope, decided) — Codebot classifies replies and acts only on a clear one. Cite the recorded
decision or owning stack node by path. When the reason is not specific to this PR and the root
`REVIEW.md` does not cover it yet, propose the `REVIEW.md` entry in the report — do not edit it here.

(For a PR-level comment, reply with `gh pr comment <N> --body-file tmp/reply.md` quoting the
comment, and react on the issue-comment endpoint.)

Present the full triage table (thread → latest human ask → verdict → planned action, plus any
human replies/reactions that changed the reading) before moving to fixes.
