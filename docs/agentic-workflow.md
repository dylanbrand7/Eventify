# How Eventify is built with Claude Code

Eventify is a normal SwiftUI project with agentic coding built into its workflow. Not every line is written by Claude. When the app and the showcase conflict, the app wins.

## The principle

| Kind of instruction | Goes in | Why |
|---|---|---|
| Judgement calls ("prefer X", "when Y, consider Z") | `CLAUDE.md`, rules, skills | Claude needs context to decide |
| Things that must always or never happen | Hooks and permission rules | Guidance can be ignored; hooks and permissions can't |
| Anything Claude can learn by reading the code | Nowhere | Writing it down costs tokens every session and goes stale |

## The pieces

| Piece | Where | What it does here |
|---|---|---|
| `CLAUDE.md` | repo root | Always loaded. Exact commands, MV and concurrency rules, the iOS 18 availability rule, gotchas. Kept under 200 lines. |
| Rules | `.claude/rules/*.md` | Area guidance (views, stores, networking, persistence, AI planning, tests, accessibility). Each has `paths:`, so it loads only when Claude touches matching files. |
| Skills | `.claude/skills/*/SKILL.md` | On-demand reference (`sources-reference`, `design-system`) and repeatable procedures (`new-feature`, `add-event-source`). Side-effect workflows (`/open-pr`, `/release-check`, `/refresh-setup`) run only when a person types them. |
| Subagents | `.claude/agents/*.md` | Isolated workers that return summaries: `code-reviewer`, `test-runner` (haiku), `a11y-auditor`, `apple-docs-researcher` (haiku). |
| Hooks | `.claude/hooks/`, wired in `.claude/settings.json` | Block edits to Xcode-managed and secret files, overwrites of recorded samples, and any shell command that names a secret file; format every edited Swift file; refuse to finish a turn until `scripts/check` passes. |
| Permissions | `.claude/settings.json` | Safe build/test/git commands run without prompts; push, PR creation, amend and branch deletion ask; force-push and `rm -r` are denied; secret files are Read-denied. |
| One check | `scripts/check` | A single pass/fail command used by people, hooks, agents and CI. Prints `PASS` or at most 25 lines. |
| Changelog | `.claude/CHANGELOG.md` | Every setup change, with the reason. |

## Token efficiency

- **Pay only for relevant context.** Path-scoped rules and on-demand skills keep the always-loaded part small. The data-source reference is split per source, so Claude reads one file, not five.
- **Verbose work happens elsewhere.** Test runs, reviews and doc lookups go to subagents that return a few lines, often on a cheaper model.
- **Quiet tools.** Hooks and scripts print nothing on success and at most 25 lines on failure.
- **One check.** Claude doesn't guess which command to run or read pages of `xcodebuild` output.
- **Session habits.** `/clear` between unrelated tasks, `/compact <focus>` in long ones, and `/context` to see what's loaded.

## A day of work

1. Pick an issue and create a branch: `git switch -c feat/plan-my-day`.
2. For anything bigger than a small fix, start in **plan mode** and agree the plan.
3. Implement. Rules load automatically for the files being edited, each Swift edit is formatted, and the Stop gate keeps the branch green.
4. Ask the `code-reviewer` agent to review, and the `a11y-auditor` for UI changes.
5. Type `/open-pr`. The PR template records **agent involvement**: what Claude wrote, what was corrected, and whether the setup should change.
6. CI runs lint, build and tests. A person reviews and squash-merges.
7. `/clear` and move on.

## Seeing it in the history

- **Commits** written with Claude carry a `Co-Authored-By: Claude` trailer: `git log --grep "Co-Authored-By: Claude"`.
- **Pull requests** each have an "Agent involvement" section.
- **Setup changes** arrive as their own `chore:` PRs and are logged in `.claude/CHANGELOG.md`, so you can see how the setup evolved and why.

## Keeping the setup current

Run `/refresh-setup` monthly and after major Claude Code or Xcode releases. It runs `/doctor prompt-audit`, reads the Claude Code changelog and Xcode release notes, checks how much context the setup costs, prunes stale instructions, re-checks data-source terms, and logs every change.
