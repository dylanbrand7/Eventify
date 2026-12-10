---
name: refresh-setup
description: Review and update Eventify's Claude Code setup against current best practice — audit instruction files, read Claude Code and Xcode release notes, propose changes, log them in .claude/CHANGELOG.md. Run monthly and after major Claude Code or Xcode releases.
disable-model-invocation: true
---

# Refresh the agentic setup

Work on a branch named `chore/refresh-setup-<yyyy-mm>`.

1. **Audit.** Run `/doctor prompt-audit` (Claude Code v2.1.283+) and note every finding for `CLAUDE.md`, `.claude/rules`, `.claude/skills`, `.claude/agents`.
2. **What changed upstream.** Read the entries since the last date in `.claude/CHANGELOG.md`:
   - Claude Code changelog: https://code.claude.com/docs/en/changelog.md
   - Xcode release notes: https://developer.apple.com/documentation/xcode-release-notes.md (use the `apple-docs-researcher` agent)
   Note anything that makes a hook, rule, skill, agent, permission or frontmatter field obsolete, or offers a better building block.
3. **Measure cost.** Run `/context` in a fresh session and record the always-loaded size of `CLAUDE.md` + unscoped rules. `CLAUDE.md` must stay under 200 lines.
4. **Prune.** Remove instructions Claude follows without being told, or that the code now makes obvious. Move anything that must always happen into a hook or permission rule.
5. **Check sources.** Re-verify limits and terms in `.claude/skills/sources-reference/references/` whose "checked" date is over 6 months old.
6. **Propose, don't apply.** Show the user a short list of proposed changes with reasons. Apply only the approved ones.
7. **Log.** Add a dated entry to `.claude/CHANGELOG.md`: what changed, why, and the source (audit finding, release note, PR experience).
8. Run `scripts/check`, then `/open-pr`.
