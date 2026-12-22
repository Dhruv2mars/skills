---
name: council
description: Consult Fable 5.2, Opus 5.6 and GPT-6.3 Astra when Dhruv requests council. Give independent advice or run a bounded implementation review, according to the request.
---

# Council

For Entire origins and enrolled mirrors, follow the [Entire workflow](../file-pr/entire.md) for all hosting operations.

## Choose the scope

- **Advice** covers opinions, design, brainstorming and a second opinion requested by `codex-loop`. Use [sharpen](../sharpen/SKILL.md)'s four questions to prepare the brief. Preserve Dhruv's relevant wording and later constraints. Distinguish assumptions from requirements. Ask each member to challenge the framing, recommend an approach, explain the trade-offs and strongest objection, and identify any experiment that could settle a disputed choice. Return a synthesis with disagreements and your own judgment after one read-only round. No edits, publishing, scoring or consensus loop.
- **Implementation review** covers an actual change. Reviewers stay read-only. For review alone, report findings and stop. Only fix and re-review when the task also authorizes implementation. In that case address verified outstanding issues and run relevant checks before requesting review.

## Members

Start independent delegates for all three, including a fresh Opus delegate when Opus is the lead. Give each the same evidence and brief without showing them the other responses. Respect explicit member or effort choices.

| Delegate | Effort |
| --- | --- |
| Claude Fable 5.2 | high |
| Claude Opus 5.6 | high |
| GPT-6.3 Astra | light or medium |

Use high for both Claude members. For Astra, choose medium for complex or long-running work when warranted. Follow the [review setup](../codex-loop/SKILL.md#2-start-codex) for Astra's effort values and quota preflight. Check quota before each round. If quota runs out, record the limit, cancel and verify any paused Astra run, then continue with Fable and Opus. Mark Astra as `out`. Never duplicate Fable as a stand-in. Report any other unavailable member or unsupported effort without substituting. Missing responses and timeouts never count as approval.

## Dispatch

Run `codex-loop/codex-ready.sh` before starting Astra on any route, every round. In T3, use `orchestrator_capabilities` to select supported providers, model IDs and effort options. Launch the members in parallel with `delegate_task`, role `review`, mode `async` and each effort in `target.options`. Use a unique request ID for each launch, keep task IDs and follow the returned wait instructions. Outside T3 use available native delegates and the read-only Codex CLI fallback from `codex-loop` for Astra after preflight.

Include the request and relevant context in each brief. No edits, commits, pushes, PR comments or further delegation by members. Review each answer against the evidence. Leave files unchanged while a member reviews them. Wait for all required responses before closing the round. A result explicitly marked nonblocking by Dhruv may arrive later as feedback only.

## Implementation review

Use only the scope, review brief and round rules from [codex-loop](../codex-loop/SKILL.md), adding `SCORE: <n>/10` for each member. The panel is the review. Do not launch an extra reviewer. Judge findings independently. A majority or a numerical score cannot override a verified blocker.

Never add tests or helpers just to raise a score. Judge direct proof against the repo’s testing requirements.

For authorized fixes, apply the agreed changes and verify them. One pass by the panel counts as one round. Recheck only affected behavior and open findings with the available members. Follow codex-loop's round limits, evidence requirements and escalation rules. Its single-reviewer rule does not apply here. Never invoke another council recursively. Stop when the current change is covered and only nits or follow-ups remain. If stuck, use the calling workflow's escalation rules and report unresolved disagreement.

Report the actual members, verdicts, rounds and scores in the final reply. When authorized to update a PR or Trail, put the results above the closing attribution in its description or intent. Use `no score` for a missing score, `out` for quota, and `unavailable` for an unavailable member. Omit scores for nonblocking feedback. Never invent a verdict.

| Delegate | Round 1 |
| --- | --- |
| Claude Fable 5.2 | <score> |
| Claude Opus 5.6 | <score> |
| GPT-6.3 Astra | <score> |
