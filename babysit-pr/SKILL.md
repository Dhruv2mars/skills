---
name: babysit-pr
description: Monitor a pull request through review and CI. Use when the user asks to monitor,
  watch, or babysit a PR.
---

# Babysit PR

> For Entire origins and enrolled mirrors, use the [Entire workflow](../file-pr/entire.md) in place of GitHub operations below.

Check which reviewers and automated checks actually ran on this change. When a repo has them, they're helpful, even if not always right.

For Entire, use the shared watch instructions above. For GitHub, if your harness offers tools to monitor a PR, use them so you can respond when
comments arrive. First handle the comments and checks already on the PR, since
the watcher only reports new ones. Then, in T3 Code, call `watch_pull_request`
and end your turn. T3 Code wakes you when a check fails, the required checks
pass, someone else comments or reviews, or the branch conflicts. Do not poll
for those events there. Call
`unwatch_pull_request` before you hand the work back. If you cannot watch (a
subagent cannot, because its parent owns the PR) or the harness has no
watcher, poll the PR yourself within the turn: `gh pr checks <n> --watch`,
then read new comments.

"Stopped watching, could not read it" usually means the GitHub GraphQL rate
limit is used up. Check `gh api rate_limit --jq .resources.graphql`; if
`remaining` is near 0, do not watch again before `reset`, and never retry in
a tight loop. The REST limit is separate: read the PR with
`gh api repos/<owner>/<repo>/pulls/<n>` and checks with
`gh api repos/<owner>/<repo>/commits/<sha>/check-runs` meanwhile.

The watcher only wakes you for those events. It will not wake you for
anything else: an optional check or bot that passes without commenting, a
rerun you can only start once a run finishes, a deploy after merge, a run that
had already finished when you started watching. Before you end a turn, check
that the next thing you need is one of those events. If it is not,
wait for it yourself in the same turn, for example with
`gh run watch <id> --exit-status`, or with a background command your harness
wakes you for (Claude Code: `run_in_background` or Monitor). Never end a turn
on "I'll do X once Y" unless Y is an event the watcher reports.

Use CI results for the latest head. Carry open feedback forward until you verify the fix, explain why it no longer applies or dismiss it with evidence. Check each finding against the current code. Fix real failures within scope. Prove each fix and keep permanent tests only when required or when they cover a realistic regression existing checks miss. A passing retry alone cannot prove a flake. Check the failure logs and cause before calling it infrastructure.

Keep an eye on changes to the target base and rebase when needed and authorized. During a review round, collect feedback without editing, rebasing or pushing. `watch_pull_request`
reports conflicts only, so check for BEHIND yourself before you call the PR
ready. Right before a merge, `git fetch` and check the PR again: never merge
when it is BEHIND or DIRTY, or when base commits that landed after the last
green run touch this PR's files. If an overlapping PR
makes this one obsolete, stop monitoring, report it to the user, and ask before
closing the PR unless closure was explicitly authorized.

When authorized to reply, explain dismissals with evidence before resolving feedback. Follow `leaving-pr-comments` for responses.

Screenshots and videos help as well. Use the `file-upload` skill when needed.

Do not let review feedback expand the PR beyond the user's original goal.
Review loops grow a PR one cheap-looking fix at a time. Judge findings by evidence, likelihood and impact. Handle serious rare cases. Explain scope decisions and record unrelated improvements separately.

If nothing has changed, stay quiet rather than posting filler comments. Stop when required reviews and checks are complete on the current head and unresolved feedback has been addressed or escalated. A bot
that only asks for a human review is not a code finding. A bot notice with no
findings (for example "does not receive automatic reviews") is not a review:
treat that bot as absent. Merge only with explicit authority and after all gates pass. Otherwise report the actual state, including outstanding blockers and the status of each check and reviewer.
