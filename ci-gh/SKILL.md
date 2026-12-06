---
name: ci-gh
description: Make CI on GitHub Actions as fast as possible.
---

# ci-gh

Make this repo's CI as fast as possible without letting it lie. Target: a PR gets its result in
under 1 minute at the median and under 2 at p95.

## Rules

- Everything runs before merge. Nothing waits until after main.
- No retries, no `continue-on-error`, no skipped tests, no bigger timeouts. Fix flaky tests.
- Never check less. Checks can move between jobs, not disappear.
- Entire repos with a GitHub mirror: read `github-mirror` first.

## Steps

1. **Measure.** Pull the last 150 runs with `gh api`. For each job, split time into waiting,
   setup and running (p50 and p95). Read logs to see if compiling or testing is slow, and which
   test files are slowest. Fix the biggest one first.
2. **Budget every job.** Set a time limit per job and fail the job when it goes over.
3. **Cut waiting.** Cancel old runs when a new push lands (not on main). Use fewer macOS jobs.
4. **Cut setup.** Clone with `filter: blob:none`. Cache the toolchain and installed
   dependencies, seeded from main.
5. **Run in parallel.** Lint, typecheck, build and tests run as separate jobs at the same time.
   Put the small checks in one job. One pipeline per OS, so Linux doesn't wait on Windows.
6. **Build once.** Build once per OS, upload it, and have every other job download it.
7. **Fix slow tests.** Find the cause first (disk syncs, sleeps, one write per item, process
   spawns). Split any test file over 20 seconds. Then split tests across machines by their past
   run times, and check that every test ran exactly once.
8. **Delete useless tests.** Agents write tests that repeat others or only check implementation
   details. Delete those and ban the pattern in AGENTS.md. Keep tests for auth, privacy,
   migrations and concurrency.
9. **Add local hooks.** Use hk. Pre-commit formats and lints staged files. Pre-push runs the CI
   checks on what changed. Under 9 seconds.
10. **Only run tests the diff touches locally.** CI always runs everything. Break something on
    purpose that the selection would miss, and check that CI still fails.

Before switching any tool, run old and new side by side and make sure the new one misses
nothing.

## TypeScript example (from Pontus Abrahamsson)

To get even more context, have subagents look at all CI-related posts in the x-archive Executor app.

- `bun install` instead of npm, yarn or pnpm
- `bun check` instead of `tsc`
- `bun lint` or oxlint instead of ESLint
- `bun fmt` instead of Prettier
- `bun test` instead of Vitest or Jest
- `bun test --changed=<merge-base>` for local runs

## Report

Show before and after times from real runs, and what's still over the target and why, by
visualizing it.
