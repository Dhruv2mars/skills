---
name: full-send
description: Take work to a merged PR end to end, with no one watching. Use whenever a message says "full send" anywhere in it, typed by Dhruv or written in a brief by another agent, including short follow-ups like "full send this pr".
---

# Full Send

> On a repo whose `origin` is `entire://...` there is no GitHub: a PR is an Entire Trail. Use the Trail mapping in the global "Entire" instructions in place of every `gh` and PR step below.

If the user triggered this, it's because they are not watching this thread, and
they want you to complete the work end-to-end autonomously. Your updates and
your final message go unread until long after you stop. You own the work from
its current state to a merged PR.

If the user did not explicitly request "full send" in some clear way, do not
assume full autonomy. If they did, everything below applies.

## Authority

You may commit, push, rebase, fix conflicts, and use `--force-with-lease` on
this task's branch. Open or update a real PR, mark a draft ready, and keep its
description current. On an Entire trail, mark it ready only with
[trail-ready.sh](trail-ready.sh), run from the task's clone; it skips repos
without an approval gate. Merge the PR once the ready check passes. Preserve
unrelated work and stay within scope.

Never push to the default branch, force-push any other branch, or bypass
branch protection.

### Testing permission

A "full send" request is permission to use the test methods that "Proof"
needs, without asking first. If a project file or other instruction says to
ask before a test method, or to leave testing to the user, this request
replaces that rule for this task. That includes ask-first rules for computer
use, browser automation, simulators and devices, running the app or a dev
server, screenshots, and visual checks. List the method you used in the
report.

Rules about how to test still apply: the right command, fixture, browser, or
computer-use model. This permission only removes the ask-first step. It covers
only the tests this task needs, does not extend to the steps under "Asking
Dhruv", and does not bypass a harness or system approval prompt.

## Steps

1. **Finish the change.** Complete the goal from the request with the smallest
   change that works. Fix the case that happened, not every case that could.
   If you are on the default branch, create a branch first. Commit as you go
   and push the branch at each milestone, so a resumed thread can pick the
   work up if this one dies.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **File the PR** with the `file-pr` skill. Rebase onto the latest default
   branch first. Add one short line to the description that says how you proved
   the change.
4. **Get it reviewed.** Run the `codex-loop` skill and watch the PR with the
   `babysit-pr` skill at the same time, so Codex and the repo's AI review bots
   review in parallel. See "Review".
5. **Merge** when the ready check passes. See "Ready check and merge".
6. **Report.** See "Report".

If the goal needs several PRs, run steps 2 to 5 for each one, and report them
all.

Stay active from step 1 to step 6. If you end your turn while checks, bots or
Codex are pending, the work stops, because nobody will prompt you again. Before
you end a turn, make sure the next event you need will wake you. See
`babysit-pr`. Never end a turn on "I'll merge once X": merge in the turn
where the check passes.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. Use the harness's own
  browser (T3's `preview_*` tools), or Helium through computer use. Never use
  Chrome, headless Chrome, or Playwright. Attach screenshots with the
  `file-upload` skill.

Clean up only what you created, by exact path. When you cannot find a way to
prove a change, you do not have full confidence. Ask Dhruv.

## Review

Run the `codex-loop` skill on the PR, and keep watching the PR with `babysit-pr`
while it runs. `codex-loop` owns the review: the rounds, when to push, the
`Reviewed with codex-loop` line, and when a later change needs another round.
This skill counts as permission to push once Codex agrees.

While a Codex round runs, collect bot findings and CI results, but do not edit,
push, or rebase. Between rounds, fix real bot findings and CI failures along
with Codex's findings, so Codex reviews those fixes too. After the loop, keep
babysitting until the bots and checks settle on the latest commit.

A repo may have no review bots, or its bots may skip the PR (for example
"does not receive automatic reviews"). Treat those bots as absent. Codex is the
reviewer then.

## Delegating

When you hand any of this work to another agent or thread, start its brief with
"Full send. Use the full-send skill." word for word, then give the goal, scope,
and context. Do not restate, narrow, or extend this skill's rules in the brief.
Codex review briefs from `codex-loop` are the exception: they stay review-only and
use `codex-loop`'s own brief.

## Asking Dhruv

A question in a normal message goes unseen, and the thread looks done. To ask
Dhruv something, use the harness's question tool so the thread shows that it is
waiting: `AskUserQuestion` in Claude Code, `request_user_input_async` or
`request_user_input` in Codex. Put all the context in the question: the PR
link, what blocks you, and the options with your recommendation first. After
an async question, end your turn and wait for the reply.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The ready check cannot pass, and you cannot fix that yourself.
- Codex and you still disagree on a blocker or should when the loop stops.
- The next step is outside "Authority": deleting data, touching production
  when the request is not itself production work, changing things outside the
  repo, or closing a PR.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or it refuses or errors, take the safe path:
leave the PR open and unmerged, call `unwatch_pull_request`, and start your final
message with the question.

## Ready check and merge

Check the live PR on GitHub, not your local state. Merge only when all of these
are true on the latest pushed commit. If any of them fails, go back to the
steps: fix it, prove the fix, push, and review again.

- Your proof covers every change in the diff, and the description says how
  you proved it. Screenshots or recordings are attached for UI changes. The
  description matches the final diff, and the PR is ready, not a draft. On an
  Entire trail, `trail-ready.sh` printed `trail: ready` or
  `trail: open, no approval gate`; quote that line wherever you describe the
  trail's state, and never call a trail without an approval gate ready.
- Codex agreed on the current behavior diff (see `codex-loop`), and the
  description has the `Reviewed with codex-loop` line.
- Required checks are green. Every failure is fixed, or proven to be an
  infrastructure flake by a passing rerun.
- Review bots that actually reviewed have finished, and each finding is fixed
  or dismissed with a written reason.
- No human review still requests changes.
- The branch is up to date with the default branch, and GitHub reports it as
  mergeable.

Merge with the method the repo uses. Check the allowed methods and recent merged
PRs. If the repo uses a merge queue or auto-merge, stay until GitHub reports the
PR as merged. Never use `--admin` or other bypasses. A bot that only asks for a
human review is not a blocker when you have full confidence; note it in the
report. After the merge, call `unwatch_pull_request` and stop working.

## Report

Keep it short:

- PR link and merge commit.
- Proof, in a line or two.
- Codex: rounds and verdict. Bots and checks: one line each.
- Decisions made for Dhruv, as bullets, or "none".
