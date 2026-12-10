---
name: open-pr
description: Commit the current branch's work and open a GitHub pull request with Eventify's PR template filled in.
disable-model-invocation: true
allowed-tools: Bash(git status *), Bash(git diff *), Bash(git add *), Bash(git commit *), Bash(git branch --show-current), Bash(scripts/check), Read
---

# Open a pull request

1. Confirm the branch is not `main` (`git branch --show-current`). If it is, stop and ask for a branch name.
2. Run `scripts/check`. If it fails, stop and report the failures.
3. Review `git status` and `git diff`. Stage only files belonging to this change; never stage secrets or `.claude/.state/`.
4. Commit with a conventional message (`feat:`, `fix:`, `chore:`, `docs:`, `test:`) ending with the co-author trailer from the session's attribution instructions.
5. Push with `git push -u origin HEAD`. Push and PR creation are deliberately not pre-approved: the user confirms each.
6. Create the PR with `gh pr create`, filling `.github/pull_request_template.md`:
   - "What and why" from the commits and the task.
   - Tick only the testing boxes that were actually done.
   - "Agent involvement": be specific and honest about what Claude wrote and what the user changed.
7. Reply with the PR URL.
