# Entire workflow

Use this reference whenever the origin is `entire://` or the clone is enrolled in the GitHub mirror. It replaces GitHub-specific steps in the calling skill. Its authorization, review requirements and stopping point still apply. Check syntax for the installed CLI with `entire agent-help trail <command>`.

## Select the target

- Check `git remote get-url origin` and `git remote get-url --push github` when that remote exists. A push URL of `DISABLED-use-git-ship-or-git-mirror` identifies an enrolled clone. Push with `git ship` there. GitHub is a read-only CI mirror. For setup, use `github-mirror`.
- Treat a PR as a change on an Entire Trail. A Trail can span repositories. Use `entire trail show` for the current branch and `entire trail list --project <forge>/<project> --json` to look for existing work. Check the base, branch, head and repository. Keep the Trail number distinct from the change selector `<repo>/<number>`. Use the full URL returned by Entire.
- Reuse an existing change. If the work belongs on an existing Trail, use `entire trail link`. Ask if the target is genuinely ambiguous. For new work, publish the feature branch and use `entire trail create`. Check for a partial success before retrying. Never create a second Trail just because linking failed.

## Publish and review

- Use the Trail title and intent for the PR title and description. Read the current intent before using `entire trail update --intent`. Preserve unrelated changes, attachments and other contributors' text. Keep branch-specific proof and reviewer credit clearly scoped to that change.
- For approved images, use `entire trail attachment add <file> --trail <selector>`. Put the returned Markdown on its own line in the intent. Check the result with `entire trail show`. Images may be PNG, JPEG, GIF or WebP up to 10 MiB. For video, attach representative frames and report the local recording. Never send private media to a public mirror.
- Use `entire trail finding list` for review feedback. Use `finding add`, `reply`, `resolve` or `dismiss` under `entire trail` as authorized. Give evidence. Trail comments are for people. Check existing findings, approvals and checks before watching. Keep unresolved findings across pushes until verified.
- Follow the selected change with `entire trail watch <repo>/<number>` when needed. It streams until merge or close. Read events as they arrive and recheck the live head, gates and approvals before deciding. Stop the watcher you started when handing off or finished. Do not wait for a merge event to decide whether to merge. Never run GitHub PR commands on the mirror.

## Finish

When readiness is authorized, use [trail-ready.sh](../full-send/trail-ready.sh) from the task clone after verifying the selected branch. Report its exact state. An open change without an approval gate remains open. Confirm required checks, reviews, base freshness and mergeability on Entire for the latest head.

For full stop, leave the change unmerged with auto-merge off. For an authorized merge, check the scope of any stack first. Stop if merging would include unapproved work. Use `entire trail merge <repo>/<number>`, confirm the merged state on Entire and run `git mirror` in enrolled clones. Never bypass a gate or turn on auto-merge without an explicit request.
