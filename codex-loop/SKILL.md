---
name: codex-loop
description: Review a change with GPT-6.3 Astra in a loop and fix what it finds. Use when the user says "codex loop", or when full-send or full-stop calls for it.
---

# codex-loop

> On a repo whose `origin` is `entire://...` there is no GitHub: a PR is an Entire Trail. Use the Trail mapping in the global "Entire" instructions in place of every `gh` and PR step below.

This is a workflow for making your code changes more correct before (or sometimes after) filing a pull request. tl;dr - use GPT-6.3 Astra to review your code in a loop.

Make the most minimal possible changes to appease the Codex reviewers. Be careful of scope creep and don't be scared to push back.

## Budget

- Default: 3 rounds total. Round 1 is full. Later rounds check only
  changed code and open findings.
- Extend to 5 only for security, permissions, auth, data loss, or state/concurrency, while a blocker stays open with evidence. Or when the user asks.
- Stop early if a round returns only nits. Declined nits and comment,
  doc, or format-only fixes need no new round.
- Rising bar: from round 3 on, only blockers keep the loop going. Any
  open should becomes a follow-up, not an open finding, in steps 4 and 5. Codex
  always finds something; that alone is not a reason to continue.
- Step back: if a round finds findings that still count under the rising
  bar in code your earlier fixes added, and budget remains, stop patching.
  Rethink the approach and rewrite it smaller; if you have no better one,
  ask `council` once for an approach, not a review. The rewrite takes the
  next round, with the round 1 scope.
- One reviewer only. Codex must not start subagents or reviewers.
- Keep a ledger: id, severity, outcome, usage if returned. Never guess it.

## 1. Scope

Run `git status --short`. Do not stash, discard, or include unrelated
changes. Limit review to the change paths if they separate cleanly.
Otherwise stop and ask.

Find the base with [base.sh](base.sh): run it by its path in this skill's
folder (`<skill dir>/base.sh`), from the change's clone. It
fetches `origin` quietly and prints one SHA. Put only that output in the
brief's `Base:`, never text copied from `git fetch` or other output.

- PR: `gh pr view <n> --json baseRefName,headRefOid`. Check out the branch
  only if clean. Confirm `HEAD` is the PR head, or ahead only by this
  change. Base: `<skill dir>/base.sh origin/<baseRefName>`.
- Local: `<skill dir>/base.sh origin/<default-branch>`. No remote:
  `base.sh` with a base the user names, or `HEAD` for uncommitted changes
  only.

The change is base to working tree in those paths, with untracked files.
Use one diff command all rounds. State intent and out-of-scope in 1-2
sentences. Run covering checks. Do not send code this change breaks. Note
missing or pre-failing checks in the brief.

## 2. Start Codex

In T3, call `orchestrator_capabilities`. Select GPT-6.3 Astra at low
reasoning effort unless Dhruv specifies otherwise. Use the reported model ID
and set the effort in `target.options`. Record provider, model, and effort
only if exposed. Run `codex-ready.sh` (see Preflight) before each round, then
use `delegate_task` every round (`role: "review"`,
`mode: "async"`). Save `taskId`. New `clientRequestId` per round.
`childThreadId` is storage, not the next target. Do not use
`t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

Preflight: run [codex-ready.sh](codex-ready.sh) by its path in this skill's
folder before every Codex start, on any route. It spends no quota: it reads
the last usage-limit notice recorded on this machine. `codex: ready` means
start Codex. `codex: out until <time>` means run that round on the stand-in,
Claude Fable 5.2 at medium effort, with the same brief; do not ask Dhruv.
Name the stand-in in the ledger, the report, and the `Reviewed with` line.
When a Codex start fails with "You've hit your usage limit", pipe its error
text (or its `t3_thread_read`) into `<skill dir>/codex-ready.sh --record`, so
later rounds and other threads see it. A stand-in round counts as a Codex
round for the budget, agreement, and the verdict line. If Codex is known to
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
Otherwise, use the Codex CLI. Round 1:
`codex exec -m <codex-model> -c model_reasoning_effort=low -s read-only -C <repo> --json "<brief>"`. Save
the `thread_id` from the first JSON event. Later rounds:
`codex exec resume <thread_id> -c model_reasoning_effort=low -c sandbox_mode="read-only" "<brief>"`.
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
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path> Base: <base.sh output> Intent: <intent> Out of scope: <scope> Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked).
Use $thermo-nuclear-review for correctness and security, and
$thermo-nuclear-code-quality-review for maintainability, on this diff only
(SKILL.md files under ~/.agents/skills/ if not loaded). This brief's scope,
labels, and reply format override theirs.
Read surrounding code. Find bugs, broken callers, mismatch with intent.
Skip style unless it hides a bug. Hold to the smallest change. Flag code,
tests, or guards the intent does not need. Other paths, rare cases, small
perf, extra compat: nits. Quality: flag what this diff makes worse (tangled
branches, a file pushed past 1k lines, a duplicated helper, a needless
wrapper). A simpler way to write this same change is a should. Restructuring
code the change does not need is a nit.
blocker = intended case wrong, or a security hole. should = real bug callers
will hit, in intent, or a quality regression above. nit = rest.
Reply:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion> (stable ids)
```

## 3. Answer findings

Codex hunts; you judge. It finds real problems but cannot tell a rock from a
diamond, so ignore its severity, reasoning, and suggested fix. Treat each
finding as a pointer: read the code and decide yourself whether it is real,
how much it matters, and what the fix is. Another path, rare case, or small
cost is a nit, whatever label it came with. Every severity this skill acts on
(budget, next round, stop) is your grade, not Codex's.

- Agree: smallest fix. Prefer delete or narrow over new lock, cache,
  helper, or option. Fix the case that happened. Add one focused test
  that fails without the fix, if intent needs it.
- Disagree: say why, with evidence (file:line, test, output).
- Out of scope or nit: decline in one line. List as follow-up.

Update the ledger. Re-run checks and `git diff --shortstat <base>`. If
review grew the diff, cut first. Do not agree just to end the loop.

## 4. Next round

Start one only if budget remains and a blocker or should is open, behavior code changed, or approval does not cover the current behavior diff. If behavior code changes after approval (for example a bot or CI fix), run one round scoped to that change, even past budget. Run `codex-ready.sh` again, then use a fresh `delegate_task` in T3, or follow up the saved native ID. Send the round 1 brief, the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base diff, and the change since last round. Tell Codex: open ids and changed code only. Mark each old id `resolved` or `still open: <reason>`.

## 5. Stop and ship

Agreed: APPROVE, or only nits and follow-ups left, on the current behavior diff, no blocker or should open,
no concern of your own. Stuck: an item stays disputed after two replies,
or budget ends. Show both sides in 2-3 lines each. The user decides.
Budget end is not approval. An extra round past budget that does not end in
agreement is stuck too. When `full-send` or `full-stop` called this skill, ask
with that skill's "Asking Dhruv" rules, never in plain chat; the same goes for
"stop and ask" in Scope.

Do not push or rebase during the loop. Push after agreement only if the user asked
to push, ship, or update the PR, or a calling skill (`full-send`,
`full-stop`) allows it. When the change has a PR and you agreed, add this line
to its description above the model blurb, with `gh pr edit` if there is
nothing to push: `Reviewed with codex-loop: <N> rounds with <model>. Codex verdict: approved`
Add `on <effort>` only if verified. Update N after any later round.

Report: rounds, model, what Codex changed, diff size before/after, fixed and
declined findings with reasons, usage if exposed (else say not), pushed or not.
