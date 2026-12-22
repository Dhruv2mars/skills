# skills

My agent skills for Claude Code and Codex.

<sub>Developed on <a href="https://entire.com/et/dhruv2mars/skills">Entire</a>. The GitHub copy is a read-only mirror for CI; open issues and changes on Entire.</sub>

| Skill | What it does |
| --- | --- |
| `full-send` | On "full send", the agent finishes the work, files the PR, gets it reviewed by Codex and the review bots, gets CI green, and merges it. |
| `full-stop` | Same as `full-send`, but it stops before merging so I can merge. |
| `codex-loop` | GPT-6.3 Astra reviews at light or medium effort with a default budget of 3 rounds. `codex-ready.sh` checks Codex's usage limit first; Fable 5.2 at high stands in while it is out. |
| `council` | Fable 5.2, Opus 5.6 and GPT-6.3 Astra give independent advice, or review a change in bounded rounds. |
| `catch-up` | On “catch up” or “catch me up”, rebase and summarize active work or close obsolete work from this thread and settle it. |
| `takeover` | Continues someone else's PR, branch, or agent thread. |
| `modernize` | Rebases an old PR and decides if it should still exist. |
| `file-pr` | Opens a short PR. |
| `file-upload` | Captures before/after screenshots and recordings and attaches them to an Entire Trail or a GitHub PR. |
| `babysit-pr` | Watches a PR through CI and review until it can merge. |
| `leaving-pr-comments` | Formats the PR comments an agent posts for me. |
| `thermo-nuclear-review` | Codex's checklist for bugs, breaking changes, and security issues during `codex-loop`. |
| `thermo-nuclear-code-quality-review` | Codex's checklist for maintainability during `codex-loop`. |
| `postplan` | Publishes an HTML page to Postplan and returns the link. |
| `npm-release` | Releases an npm package that ships binaries through GitHub Releases. |
| `github-mirror` | Puts an Entire repo on its public GitHub mirror, with free Actions CI reported back to Entire trails. |
| `ci-gh` | Makes CI on GitHub Actions as fast as possible. |
| `unslop` | Cuts AI tells from any writing. |
| `reframe` | Teaches the terminology behind a rough idea and rewrites the prompt using it. |
| `sharpen` | Refines a prompt with expert methods, primary evidence and ways to check the result. |
| `reflect` | Finds lasting lessons in a conversation and proposes updates to existing skills. |
| `correct` | Turns recurring mistakes into enforceable checks and verifies them against past failures. |
| `no-prose` | Audits agent instructions, replaces enforceable rules with checks and tests which guidance helps. |
| `retrospective` | Uses all three to propose improvements for one project without changing it. |
| `create-verification-skill` | Builds a project-local skill that drives the real app and captures proof, with a map of its main features. |
| `maintain-verification-skill` | Checks that skill against the source and the running app, and fixes what has drifted. |

## Install

```sh
git clone https://github.com/Dhruv2mars/skills ~/dev/github/skills
for s in ~/dev/github/skills/*/; do ln -sfn "$s" ~/.agents/skills/; done   # Codex
```

Codex gets every skill. Claude Code gets all of them except `npm-release` and
the thermo pair, which only Codex uses. Link them through `~/.agents/skills`,
into every Claude config dir you run (`~/.claude`, and any `CLAUDE_CONFIG_DIR`
profile such as `~/.claude-work`):

```sh
for s in full-send full-stop codex-loop council catch-up takeover modernize file-pr file-upload babysit-pr leaving-pr-comments postplan github-mirror ci-gh unslop reframe sharpen reflect correct no-prose retrospective create-verification-skill maintain-verification-skill; do
  ln -sfn ~/.agents/skills/$s ~/.claude/skills/$s
done
```

Another macOS user on the same machine can link straight to this checkout
instead of cloning it, so it never goes stale.

Run `git pull` to update every linked skill.

In a clone you push from, run `.github/install-pre-push.sh` once. It adds a
pre-push hook, after Entire's own, that refuses a commit failing the checks CI
runs (`.github/run-checks.sh`; actionlint runs only in CI).

## Credit

- `unslop`, `reframe`, `sharpen`, `reflect`, `correct`, `no-prose`, `create-verification-skill` and `maintain-verification-skill` come from Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack/skills). `reframe` and `sharpen` match [`aa9d1df`](https://github.com/cursor/plugins/commit/aa9d1dfec8a1e0a24e6cd71fb4f85d8ce66e75cb) with model invocation enabled. The verification pair follows [`559923e`](https://github.com/cursor/plugins/commit/559923e0c8236ab1ca43d0ccf56a634248053548), adapted for any harness.
- `full-send`, `full-stop`, `codex-loop`, `takeover`, `file-pr`, `babysit-pr`, and `leaving-pr-comments` are rebuilt from skills Theo Browne ([@t3dotgg](https://github.com/t3dotgg)) showed on stream. `catch-up`, `council` and `modernize` come from his [tstack](https://github.com/t3dotgg/tstack). Reviewed shared skills against tstack through [`b4260d8`](https://github.com/t3dotgg/tstack/commit/b4260d8) (2026-12-14); diff `skills/` from there to catch up. `file-upload` started from his idea and was redesigned.
- The thermo-nuclear pair comes from Cursor's [cursor/plugins](https://github.com/cursor/plugins/tree/main/thermos/skills). Reviewed through [`5102244`](https://github.com/cursor/plugins/commit/5102244) (2026-05-28).
