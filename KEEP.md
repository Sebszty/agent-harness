# KEEP

Findings worth keeping across sessions, one line each with its source. A line opens with when it applies
("Before you …" or "When …"), so a session can tell from the task which lines to read on. `factory/agent.sh keep #<n>` appends the
Memories agent's suggestions here; a run record cites a line it used under "## Memories" (`tools/runs.mjs used`).

## Findings
- Before you run the whole suite: use `tools/prepush.sh`, not `node --test` over every *.test.mjs: the red/green fixtures in `evals/fixtures/redgreen/` fail by design. (runs/2026-12-14-state-check-diagram-changelog.md)
- Before you check an old file version in a clone: commit first; `git checkout -- <file>` silently drops the uncommitted edit you meant to test. (runs/2026-12-14-state-check-diagram-changelog.md)
- When you add a hook, tool, schedule, skill or worker: it needs a README Components row, a place in the Architecture diagram and a CHANGELOG line in the same commit. (runs/2026-12-14-state-check-diagram-changelog.md)
