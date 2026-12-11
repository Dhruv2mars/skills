<!-- codex-loop step 2 and council "Start them" at 774018b, before the codex-ready.sh preflight. -->

In T3, call `orchestrator_capabilities`. Select GPT-6.3 Astra at low
reasoning effort unless Dhruv specifies otherwise. Use the reported model ID
and set the effort in `target.options`. Record provider, model, and effort
only if exposed. Use `delegate_task` every round (`role: "review"`,
`mode: "async"`). Save `taskId`. New `clientRequestId` per round.
`childThreadId` is storage, not the next target. Do not use
`t3_thread_send`, `create_threads`, or `t3_thread_launch` for review.

Fall back only when T3 is unavailable or its calls fail. Inside Codex, use a
native Codex subagent if it supports the selected model and effort, and keep its ID.
Otherwise, use the Codex CLI. Round 1:
`codex exec -m <codex-model> -c model_reasoning_effort=low -s read-only -C <repo> --json "<brief>"`. Save
the `thread_id` from the first JSON event. Later rounds:
`codex exec resume <thread_id> -c model_reasoning_effort=low -c sandbox_mode="read-only" "<brief>"`.
Use the requested effort in both commands if Dhruv overrides the default. If no
route runs Codex at the selected effort, report the blocker.

Start one only if budget remains and a blocker or should is open, behavior code changed, or approval does not cover the current behavior diff. If behavior code changes after approval (for example a bot or CI fix), run one round scoped to that change, even past budget. Use a fresh `delegate_task` in T3, or follow up the saved native ID. Send the round 1 brief, the ledger (`fixed:` / `disagree:` / `declined:` + evidence), the same base diff, and the change since last round. Tell Codex: open ids and changed code only. Mark each old id `resolved` or `still open: <reason>`.

In T3, call `orchestrator_capabilities` and find each model. A model may be
offered by only one provider instance (Fable can sit on a second Claude
profile); use the instance that lists it. Start both in parallel with
`delegate_task` (`role: "review"`, `mode: "async"`), each member's effort in
`target.options`, a new `clientRequestId` each round, and keep every `taskId`.
In Claude Code, T3 tools are deferred: load them with ToolSearch first.

Without T3, use native subagents for the models your harness runs (keep each
subagent's ID), and `codex-loop`'s Codex CLI fallback for Astra, with
`-c model_reasoning_effort=low`. Give each member the effort listed above.
