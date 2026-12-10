# Claude Code setup changelog

Changes to `CLAUDE.md` and `.claude/`, newest first. Each entry says what changed, why, and where the reason came from. Updated by `/refresh-setup` and by any PR that changes the setup.

## 2026-12-10: Fixes from the first `code-reviewer` pass

Source: the `code-reviewer` subagent's review of PR #1 (10 findings; 8 fixed, 1 stale, 1 kept as is).

- **Secrets:** `Read(...)` deny rules don't stop `cat` through Bash. `protect-files.sh` now also runs on `Bash` and blocks any command naming a secret file. Docs reworded to match.
- **Permissions narrowed:** `SIM_DESTINATION=*` only for `scripts/check` and `scripts/ui-test`; `git branch` limited to `--show-current` and `--list`; `git switch -c` allowed, other switches prompt; `git commit --amend` and `git branch -D` ask; `--force-with-lease`, `+refspec` pushes and `rm -r`/`rm -fr` denied.
- **`/open-pr`:** `allowed-tools` listed explicitly instead of `Bash(git *)`, which had pre-approved `git push`.
- **Samples:** the hook now blocks only overwriting an existing recording, so `add-event-source` can save new ones.
- **Stop gate:** reads `stop_hook_active` to count consecutive blocks, and clears the dirty flag when it gives up, so it can't loop on later turns.
- **`scripts/check`:** fails if the app test run executed zero tests, and names the destination actually used. ANSI stripping uses `perl` (BSD `sed` has no `\x1b`).
- **CI:** `permissions: contents: read`. The first run showed `macos-26` has only Xcode 26.x, so jobs now use GitHub's `xcode-27` runner label (Xcode 27 image, GA October 2026).
- Kept: the personal `DEVELOPMENT_TEAM` ID in the project. It isn't a secret, it was set in Xcode by the user, and it's needed for signing.

## 2026-12-09: Initial setup (Phase 0)

Checked against code.claude.com/docs (memory, skills, sub-agents, hooks, permissions) on this date.

**Added**
- `CLAUDE.md` (~75 lines): commands, layout, MV and concurrency rules, iOS 18 availability rule, gotchas.
- Path-scoped rules: `swiftui-views`, `stores`, `networking`, `persistence`, `planning-ai`, `testing`, `accessibility-l10n`. All have `paths:` so none load until matching files are touched.
- Skills: `sources-reference` and `design-system` (reference, Claude-only); `add-event-source` and `new-feature` (procedures); `open-pr`, `release-check`, `refresh-setup` (`disable-model-invocation: true` because they have side effects or are expensive).
- Subagents: `code-reviewer` (sonnet), `test-runner` (haiku), `a11y-auditor` (sonnet), `apple-docs-researcher` (haiku).
- Hooks: `protect-files` (PreToolUse), `format-swift` (PostToolUse, marks the turn dirty), `stop-gate` (Stop, runs `scripts/check` when Swift changed, gives up after 3 attempts).
- Permissions: allow scripts, swift, read-only git, commits; ask for push, PR creation, merge, reset, rebase; deny reading secrets, force push, `rm -rf`, `sudo`.

**Decided against (for now)**
- `.mcp.json` with Xcode's MCP bridge (`xcrun mcpbridge`): needs Xcode running and a per-machine setting, and Apple's own docs for it weren't confirmed. Trial during Phase 1; add only if it beats the `scripts/*` + `xcodebuild` path.
- Output styles: the built-in styles are enough.
- Nested `CLAUDE.md` files: path-scoped rules cover every area so far.
- Subagent tool lists use plain `Bash` rather than `Bash(pattern)`; the docs only confirm tool names in the `tools` field. Project permissions still apply.

**Adjusted after creating the Xcode project**
- Xcode 27.2 saved the project as `Eventify.xcodeproj/project.xcproj`, a readable text format, not `project.pbxproj`. `protect-files.sh` and `CLAUDE.md` now cover `*.xcproj`. Project settings still change only in Xcode.

**To verify**
- GitHub's `macos-26` runner image has Xcode 27 (CI fails loudly if not).
- `Bash(pattern)` support in subagent `tools`, to narrow `test-runner` and `code-reviewer` further.
