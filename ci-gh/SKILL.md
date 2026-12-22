---
name: ci-gh
description: Speed up GitHub Actions CI while preserving coverage and required checks.
---

# GitHub Actions CI

Target a PR result in under one minute at the median and under two minutes at p95. For Entire repositories with a GitHub mirror, follow `github-mirror` first.

Keep all checks and tests before merge. Fix flaky tests at the cause. Never hide failures with retries, skipped tests, longer timeouts or `continue-on-error`.

## Measure and improve

1. Sample enough comparable runs to identify the critical path. Separate queue, setup and execution time. Inspect job logs and slow tests. Record the sample size and baseline.
2. Address the measured bottleneck. Options include cancelling superseded PR runs, caching dependencies, sharing build artifacts, balancing test shards, or fixing unnecessary waits. Account for added setup, runner costs and cache correctness.
3. Keep changes in scope. Justify test removal, tool or runner changes and local hooks separately. Get approval if they exceed the request. Compare replacement tools side by side for missed failures.
4. Verify the same checks still run and catch failures. For sharding, check the complete test inventory for gaps and duplicates. Compare equivalent runs before and after. Report median, p95, remaining bottlenecks and limits on the evidence. Mark unavailable measurements explicitly.
