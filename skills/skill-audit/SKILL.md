---
name: skill-audit
description: Guided audit of the skills, agents and MCP servers a session loads: finds the costly, duplicated, unused or drifted ones and walks through keep, disable or remove, with undo. Use when asked to tidy, audit or list installed skills, or when the context a session starts with is too large.
---

# skill-audit

Nothing is removed without a yes, and every removal can be undone.

1. **Say what will happen**: an inventory (read-only), an overview, then decisions group by group.
2. **Inventory.** `node tools/context-audit.mjs --json` lists what a session loads at start, by source and bytes.
   `node tools/skill-lock.mjs check` lists locked outside skills that drifted. Start no MCP server for this.
3. **Overview**, largest first: source, bytes (tokens ≈ bytes / 4), and one flag: `costly` (a top-5 source),
   `duplicate` (two skills with one purpose; name both), `drifted` (lock mismatch), `broken` (no `SKILL.md`, no
   description, a dead path in it).
4. **Decide group by group**, one question per group: keep, disable or remove. Recommend one and give the reason.
   A skill the project's own files name (`CLAUDE.md`, hooks, other skills) is kept unless the person insists.
5. **Apply.** Move a removed skill to `.claude/skills-removed/<date>/<name>` (the undo is moving it back). Disable
   an MCP server in the person's own config, never in a file that came with the clone. A drifted locked skill:
   show the diff, then `skill-lock.mjs update` or restore, as they choose.
6. **Verify.** Run the audit again and report bytes before and after, and how to undo each change.

Harness files (`hooks/**`, `.claude/settings*.json`, the harness skills) are a maintainer's to change:
`hooks/protect-guard.mjs` refuses them.
