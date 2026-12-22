---
name: leaving-pr-comments
description: Format and post agent-authored GitHub pull request
  comments on Dhruv's behalf with the preferred compact attribution
  callout. Use whenever an agent drafts, posts, replies to, or
  resolves a PR or review comment for Dhruv, including comments
  made by other PR skills.
---

# Leaving PR Comments

> For Entire origins and enrolled mirrors, use the [Entire workflow](../file-pr/entire.md) in place of GitHub operations below.

For GitHub, prefix each agent-authored comment on Dhruv's behalf with this note
callout:

```md
> [!NOTE]
> 🤖 **<model> responding on behalf of Dhruv**

Actual comment starts here.
```

Use the human-readable model name reported by the harness for `<model>`, even if unfamiliar. Use the harness name alone if no model name is exposed. Omit internal IDs. On Entire use findings for review feedback. Keep GitHub-specific callouts on GitHub.

Keep the attribution inside the note and the reply outside it. Add no
horizontal rule, heading, signature, or second attribution. Use this format
for top-level comments, inline review comments, replies to bots, and the
reasons you write before resolving or dismissing feedback. Leave it off PR
descriptions, commit messages, and text Dhruv asked to post verbatim.

Write the comment itself directly: lead with the conclusion, cite the code,
check, or reproduction, keep it short with no canned thanks or status
narration, and separate verified facts from judgment.

Before posting, check the whole comment, including quotes and attachments,
for secrets and private details. After posting, verify the result on the source host. Resolve a review thread only after its reply posted.
