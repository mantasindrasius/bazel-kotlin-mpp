# Comments posted on the user's behalf

A comment or reply an agent posts goes out under the user's GitHub identity, so a reader cannot
tell it from one the user typed. Every such comment — review-thread replies, PR-level comments,
issue comments, review bodies — starts with this prefix line, then a blank line, then the message:

```markdown
🤖 **<login>'s agent:**

<message>
```

`<login>` is the user's GitHub login (`gh api user -q .login`). Write the prefix into the scratch
body file, never into shell source:

```bash
{ printf "🤖 **%s's agent:**\n\n" "$(gh api user -q .login)"; cat tmp/reply-text.md; } > tmp/reply.md
```

## Control tokens are exempt

`#skipreview`, `#automerge`, `#rebuild` and any other comment a bot
parses as a command are posted with **exactly** that body — a prefix would stop the bot from
recognising it. Reactions, PR titles and PR descriptions are not comments and take no prefix.
