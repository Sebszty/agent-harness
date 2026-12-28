---
name: memory-review
description: Review the project's kept findings (KEEP.md) with their use counts from run records, and propose which to delete, promote into a rule, merge or keep. Use when a person asks to review, consolidate or clean up the project memory. Day-to-day reading and writing of KEEP.md needs no skill.
---

# memory-review

Started by a person only. Without `apply` it is a dry run: it prints a plan and changes nothing.

1. **Collect.** Read `KEEP.md` and run `node tools/runs.mjs used` (uses per finding and the last use) and
   `node tools/runs.mjs used --stale 28`.
2. **Forbidden data first.** A finding that holds a secret, a token, personal or customer data gets **delete**,
   whatever its age; name the kind of data, never quote it.
3. **One action per finding, the first that applies:**
   - **delete**: code, an eval or a doc now enforces or states it. Open that place and cite file and line; with no
     such place, keep.
   - **promote**: used by 3 or more run records. Name the target (a hook, an eval case, `CLAUDE.md`) and the text.
   - **merge**: two findings state one fact. Keep the older line and both sources.
   - **keep**: none of the above. When you cannot decide, ask.
4. **Print the plan** as a table: finding, uses, last use, action, reason. Stop.

`apply`, or a yes to the plan:

1. Needs a clean working tree. Make the plan again if `KEEP.md` changed since.
2. Apply it. A promoted finding lands in its target with one eval case in `evals/harness.jsonl`, then leaves `KEEP.md`.
3. Run `node tools/runs.mjs check` and the evals. Show `git status --short` and leave the diff uncommitted.
