---
name: file-pr
description: File a concise pull request. Use when the user asks to file, open, or create a PR.
---

# File PR

> For Entire origins and enrolled mirrors, use the [Entire workflow](entire.md) in place of GitHub operations below.

File or update a change only when authorized by the request or calling workflow. Reuse the existing PR or Trail for this branch when present. Review the
diff locally against the intended base to make sure its contents match the
goal.

PR titles usually become commit messages, so follow the repository's title
conventions. Look at recently merged PRs and Git history for examples. Prefer a
concise, human-readable title that explains why the change matters:

BAD
> ❌ perf(server): negotiate permessage-deflate on the websocket

GOOD
> ✅ perf(server): cut websocket frame size by 70%+ with gzipping

Open the description with a simple explanation of the problem based on the
user's original prompt, then briefly explain the solution. Do not lead with an
implementation inventory:

BAD
> ❌ Removed implicit workspace carry-over from every "new thread" entry point (cmd+n / cmd+shift+o, sidebar v1/v2 buttons, command palette). New threads inherit only the project from context; branch, worktree, and env mode always come from the configured defaults. Deleted buildContextualThreadOptions, startNewThreadInProjectFromContext, and the v1 sidebar's seed-context machinery.

GOOD
> ✅ My "new worktree" default was ignored when starting new threads on existing worktrees. Super unintuitive. Now your preferences always apply.

Prefer a concise description, usually under 150 words. Include the context a reviewer needs. Write plain paragraphs, not a `## Summary` / `## Test plan` template.
Leave out how the work was organized: who owns the PR, which hub or thread
asked for it, run IDs, and checklists.

After the problem and the fix:

- Say how you proved the change in a line or two, with the numbers that matter.
  Link a CI run instead of listing every check. If you removed a temporary repro, include its before/after result and say `Tests kept: none` when applicable.
- Name anything you knowingly left alone under "Not in this PR" or "Known and
  left alone".
- For UI changes, add a screenshot or recording with the `file-upload` skill,
  with a "Before:" one when it helps.
- Close with how the PR was made: "Created with <model> in <harness> via T3
  Code." Use the human-readable model name reported by the harness, even if unfamiliar. Include models of delegates who wrote changes. If no name is exposed, credit the harness alone. Omit internal IDs and omit "via T3 Code" outside T3. Replace default attribution. When `codex-loop` has run, put its verified round count, actual reviewers and verdicts just above the closing line. Keep that line last.

Before you submit, check the title, description, quotes, and attachments for
secrets and private details.

Write the real description before you open the PR. Never open one with a
placeholder body. On Entire use the shared workflow above and preserve the approval gates. On GitHub open a reviewable PR so review bots run. If
`gh pr create` fails because the GraphQL rate limit is used up, open it
through REST: `gh api repos/<owner>/<repo>/pulls -f title=... -f head=...
-f base=... -F body=@<file>`. REST does not upload `--attach` media, so for a
body with attachments wait for the rate limit to reset instead. If the user also asked to babysit it, continue
with the `babysit-pr` skill.
