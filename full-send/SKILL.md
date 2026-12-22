---
name: full-send
description: Take work through review and merge when Dhruv explicitly requests "full send" or another agent transfers ownership of that entire request. Skip scoped subtasks and mere mentions.
---

# Full Send

> For Entire origins and enrolled mirrors, use the [Entire workflow](../file-pr/entire.md) in place of GitHub operations below.

Apply this workflow only to Dhruv’s explicit "full send" request or a handoff of that whole request. A scoped subtask carries no delivery authority.

Own the task through merge. Work autonomously within the approved scope.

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

Filesystem stress tests, loops creating or deleting thousands of files, and other workloads that could saturate fseventsd still require Dhruv's explicit approval.

Rules about how to test still apply: the right command, fixture, browser, or
computer-use model. This permission only removes the ask-first step. It covers
only the tests this task needs, does not extend to the steps under "Asking
Dhruv", and does not bypass a harness or system approval prompt.

## Steps

For nontrivial work, use [sharpen](../sharpen/SKILL.md)'s four questions to plan the work and its proof. Test uncertain technical choices when a small experiment can settle them. Stay within scope and proceed without returning a rewritten prompt.

1. **Finish the change.** Complete the requested outcome. Address the underlying
   cause where applicable and avoid unnecessary complexity or scope creep.
   If you are on the default branch, create a branch first. Choose useful recovery points for commits and pushes. Respect the review restrictions below.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **File the PR** with the `file-pr` skill. Update against the latest intended base first, preserving any stack. Recheck affected behavior if the base changes. Add one short line to the description that says how you proved
   the change.
4. **Get it reviewed.** Run the `codex-loop` skill and watch the PR with the
   `babysit-pr` skill at the same time, so the reviewer and the repo's AI review bots
   review in parallel. See "Review".
5. **Merge** when the ready check passes. See "Ready check and merge".
6. **Report.** See "Report".

If the goal needs several PRs, run steps 2 to 5 for each one, and report them
all.

Stay active from step 1 to step 6. If you end your turn while checks, bots or
review are pending, the work stops, because nobody will prompt you again. Before
you end a turn, make sure the next event you need will wake you. See
`babysit-pr`. Never end a turn on "I'll merge once X": merge in the turn
where the check passes.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- For bugs, reproduce the failure before and after the fix when feasible. Otherwise use the strongest available evidence and explain the gap.
- For new behavior, demonstrate that the acceptance criteria hold.
- When the project has a verification skill, use it to exercise the affected
  behavior and keep its evidence. If your change alters that behavior, update
  its feature file in the same PR. If the project has none, build one only when
  the task calls for it.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Prove the failure before and the fix after when reproducible. Save the
  evidence before removing temporary repros. Follow repo test requirements.
  Otherwise keep a focused regression test only for a realistic failure
  existing checks miss.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. Use only the browser and
  computer-use routes your global instructions allow on this machine; that
  covers the harness's own browser (T3's `preview_*` tools), headless browsers
  and Playwright too. Attach screenshots with the `file-upload` skill.

Clean up only what you created, by exact path. When you cannot find a way to
prove a change, you do not have full confidence. Ask Dhruv.

## Review

Run the `codex-loop` skill on the PR, and keep watching the PR with `babysit-pr`
while it runs. `codex-loop` owns the review: the rounds, when to push, the
`Reviewed with codex-loop` line, and when a later change needs another round.
Push after the review reaches agreement on the current behavior.

While a review round runs, collect bot findings and CI results, but do not edit,
push, or rebase. Between rounds, fix real bot findings and CI failures along
with reviewer findings. Include those fixes in the next review. After the loop, keep
babysitting until the bots and checks settle on the latest commit.

A repo may have no review bots, or its bots may skip the PR (for example
"does not receive automatic reviews"). Treat those bots as absent. The independent review is still required.

## Delegating

Only when transferring the whole task, start the new brief with "Full send. Use the full-send skill." Include the original request, scope and current progress. The new owner takes over the remaining workflow.

For a subtask, give the delegate its objective, scope and success criteria. Omit the handoff prefix. The delegate returns its work and evidence to you. You retain responsibility for integration, verification and delivery. Keep `codex-loop` briefs review-only.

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
- You and the reviewer still disagree on a blocker or should when the loop stops.
- The next step is outside "Authority": deleting data, touching production
  when the request is not itself production work, changing things outside the
  repo, or closing a PR.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or it refuses or errors, take the safe path:
leave the PR open and unmerged, stop any watcher you started, and start your final
message with the question.

## Ready check and merge

Check the live change on its source host. Merge only when all of these
are true on the latest pushed commit. If any of them fails, go back to the
steps: fix it, prove the fix, push, and review again.

- Your proof covers every change in the diff, and the description says how
  you proved it. UI changes include visible proof on the source host. The
  description matches the final diff, and the PR is ready, not a draft. On an
  Entire trail, `trail-ready.sh` printed `trail: ready` or
  `trail: open, no approval gate (not marked ready)`; quote that line wherever you describe the
  trail's state, and never call a trail without an approval gate ready.
- The current behavior diff passed `codex-loop` review, and the
  description has the `Reviewed with codex-loop` line.
- Required checks are green. Fix failures or show evidence of an external cause and a passing rerun. A passing retry alone cannot establish the cause.
- Review bots that actually reviewed have finished, and each finding is fixed
  or dismissed with a written reason.
- Required approvals are present and no human review still requests changes.
- The branch is up to date with the intended base, and the source host reports it as
  mergeable.

Merge on the source host using the repo's permitted method. Respect merge queues and required human approvals. Never bypass protection or enable auto-merge without explicit authority. If a bot only suggests a human review, mention it in the report. Confirm the merge on the host, complete any required mirror sync and stop your watcher.

## Report

Keep it short:

- PR link and merge commit.
- Proof, in a line or two.
- Review: actual reviewers, rounds and verdicts. Bots and checks: one line each.
- Decisions made for Dhruv, as bullets, or "none".
