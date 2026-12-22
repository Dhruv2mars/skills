---
name: codex-loop
description: Review a change with GPT-6.3 Astra in a loop and fix what it finds. Use when the user says "codex loop", or when full-send or full-stop calls for it.
---

# codex-loop

> For Entire origins and enrolled mirrors, use the [Entire workflow](../file-pr/entire.md) in place of GitHub operations below.

Use one independent reviewer at a time. Check the reasoning and evidence behind each finding. Fix real problems within scope and explain disagreements.

## Budget

- Default: 3 rounds total. Round 1 is full. Later rounds check only
  changed code and open findings.
- Extend to 5 only for security, permissions, auth, data loss, or state/concurrency, while a blocker stays open with evidence. Or when the user asks.
- Stop early if only nits remain on the current behavior diff. Declined nits and comment,
  doc, or format-only fixes need no new round.
- From round 3 on, only blockers extend the loop. Track remaining `should` findings as follow-ups and explain deferrals.
- If your fixes introduce further material findings, reconsider the approach. Ask `council` once for advice if needed. Review a rewrite with the original scope within the remaining budget.
- Reviewers must not start subagents or other reviewers.
- Keep a ledger: id, severity, outcome, usage if returned. Never guess it.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated
changes. Limit review to the change paths if they separate cleanly.
Otherwise stop and ask.

Find the base with [base.sh](base.sh): run it by its path in this skill's
folder (`<skill dir>/base.sh`), from the change's clone. It
fetches `origin` quietly and prints one SHA. Put only that output in the
brief's `Base:`, never text copied from `git fetch` or other output.

- Entire: use the shared workflow to confirm the change head and base branch. Run `<skill dir>/base.sh origin/<baseRefName>`.
- GitHub: `gh pr view <n> --json baseRefName,headRefOid`. Check out the branch
  only if clean. Confirm `HEAD` is the PR head, or ahead only by this
  change. Base: `<skill dir>/base.sh origin/<baseRefName>`.
- Local: `<skill dir>/base.sh origin/<default-branch>`. No remote:
  `base.sh` with a base the user names, or `HEAD` for uncommitted changes
  only.

The change is base to working tree in those paths, with untracked files.
Keep the diff scope consistent across rounds. State intent and out-of-scope in 1-2
sentences. Run covering checks. Do not send code this change breaks. Note
missing or pre-failing checks in the brief.

## 2. Start Codex

Use GPT-6.3 Astra at light effort by default, or medium for complex or long-running reviews. Respect explicit selections. In T3, check `orchestrator_capabilities` for the provider, model ID and accepted effort values. Set effort in `target.options`. Use the provider’s value for light (`low` where that is the listed equivalent). Record only verified settings. Run `codex-ready.sh` (see Preflight) before each round, then
use `delegate_task` every round (`role: "review"`,
`mode: "async"`). Save `taskId`. New `clientRequestId` per round.
`childThreadId` is storage, not the next target. Do not use
`t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

Preflight: run [codex-ready.sh](codex-ready.sh) by its path in this skill's
folder before every Codex start, on any route. It spends no quota: it reads
the last usage-limit notice recorded on this machine. `codex: ready` means
start Codex. `codex: out until <time>` means run that round on the stand-in,
Claude Fable 5.2 at high effort, with the same brief; do not ask Dhruv.
Name the stand-in in the ledger, the report, and the `Reviewed with` line.
When a Codex start fails with "You've hit your usage limit", pipe its error
text (or its `t3_thread_read`) into `<skill dir>/codex-ready.sh --record`, so
later rounds and other threads see it. A stand-in round counts toward the same budget and agreement criteria. Attribute its verdict to Fable. If Codex is known to
be back early (credits bought), delete its state file,
`${CODEX_READY_STATE:-~/.local/state/codex-ready/until}`.

Always use T3 when it is available. If T3 tools are not listed, try one
direct capability call. In Claude Code, T3 tools are deferred: load them with
ToolSearch
(`select:mcp__t3-code__orchestrator_capabilities,mcp__t3-code__delegate_task`)
first.

Fall back only when T3 is unavailable or its calls fail. Run
`codex-ready.sh` first on this route too. Inside Codex, use a
native Codex subagent if it supports the selected model and effort, and keep its ID.
Otherwise use the Codex CLI. On this installation substitute `low` for light or `medium` for medium in both commands. Round 1:
`codex exec -m gpt-6.3-astra -c model_reasoning_effort=<effort> -s read-only -C <repo> --json "<brief>"`. Save
the `thread_id` from the first JSON event. Later rounds:
`codex exec resume <thread_id> -c model_reasoning_effort=<effort> -c sandbox_mode="read-only" "<brief>"`.
Use the requested effort in both commands if Dhruv overrides the default. If no
route runs Codex at the selected effort, report the blocker.

Do not edit scoped files while review runs. Wait for the notice. Do not
poll or start a second reviewer. Timeout, error, or no reply is not
approval. A review that fails on the usage limit is paused, not dead: T3
resumes it after the reset, so another start is a duplicate. Record the
notice with `codex-ready.sh --record`, `task_cancel` the paused task, verify
it stopped, and restart the round on the stand-in. On any other failure,
cancel, verify stop, restart with the ledger.

Round 1 brief (T3 children get no history):

```
Flag redundant tests. For a missing test, name a realistic regression and explain why current checks and supplied proof fall short. Respect required repo coverage.
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Request: <Dhruv's relevant words and later constraints, with secrets removed>
Repo: <abs path> Base: <base.sh output> Intent: <intent> Out of scope: <scope> Checks: <results> Proof: <runtime evidence, or none>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
If available, use $thermo-nuclear-review for correctness and security, and
$thermo-nuclear-code-quality-review for maintainability, on this diff only
(SKILL.md files under ~/.agents/skills/ if not loaded). This brief's scope,
labels, and reply format override theirs.
Judge whether the proof shows the requested behavior, including realistic failure cases.
Read surrounding code. Find bugs, broken callers and mismatches between the request, stated intent and implementation.
Evaluate impact, likelihood and evidence. A rare failure can still be a blocker.
Blocker = broken core behavior or serious risk, including data loss and security.
Should = material defect or maintainability regression introduced by this change.
Nit = optional polish. Include evidence and state any uncertainty.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Answer findings

Consider the reviewer's reasoning and proposed fix. Verify each claim against the code, tests or a reproduction. Grade it independently by impact and likelihood. Use your verified grade for the budget and escalation.

- Fix confirmed issues at their cause within scope. Add focused coverage where needed.
- Support disagreements with evidence and track unresolved risks.
- Explain declined nits and separate follow-ups from blockers.

Update the ledger and rerun affected checks. Check `git diff --shortstat <base>` for scope creep.

## 4. Next round

Start one only if budget remains and a blocker or should is open, behavior code changed, or approval does not cover the current behavior diff. If behavior code changes after approval (for example a bot or CI fix), run one round scoped to that change, even past budget. Run `codex-ready.sh` again, then use a fresh `delegate_task` in T3, or follow up the saved native ID. Send the round 1 brief, the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base diff, and the change since last round. Limit follow-up review to open IDs and changed code unless the approach was rewritten. Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Agreement requires review of the current behavior diff, no unresolved blocker or required fix and no outstanding concern of your own. Only nits and documented follow-ups may remain. Stuck: an item stays disputed after two replies,
or budget ends. Show both sides in 2-3 lines each. The user decides.
Budget end is not approval. An extra round past budget that does not end in
agreement is stuck too. When `full-send` or `full-stop` called this skill, ask
with that skill's "Asking Dhruv" rules, never in plain chat; the same goes for
"stop and ask" in Scope.

Do not push or rebase during the loop. Push after agreement only if the user asked
to push, ship, or update the PR, or a calling skill (`full-send`,
`full-stop`) allows it. When authorized to update the PR or Trail, put the review record above the closing model credit. Update it after later rounds.

`Reviewed with codex-loop: <N> rounds. <actual reviewer(s) and their verdicts>. <remaining concerns or follow-ups>.`

Distinguish your decision from each reviewer’s actual verdict. A declined nit does not turn CHANGES into APPROVE. Report rounds, verified models and efforts, changes, diff size before and after, outcomes with reasons, available usage and whether you pushed.
