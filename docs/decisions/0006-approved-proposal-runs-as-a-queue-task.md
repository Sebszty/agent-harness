# 6. An approved review proposal runs as a queue task that may edit its own guards

Status: accepted
Date: 2026-12-18

## Context
[ADR 4](0004-review-agent-proposes-only.md) keeps the review agent read-only, so every proposal waited for a
person to apply it by hand. Applying one almost always adds a case to `evals/harness.jsonl`, and
`hooks/protect-guard.mjs` refuses agents every edit of `hooks/**` and `evals/**`. `HARNESS_MAINTAINER=1` would
open that, and with it the queue state and receipts.

## Decision
`schedules/harness-improve.sh` runs the review, then asks a person (`APPROVE_CMD`). Only on `Approve` it queues
the proposal as task `HR-<yyyymmdd>` (`tools/queue.mjs`) and writes `log/queue/maintainer-HR-<yyyymmdd>` in the
main checkout. `protect-guard.mjs` reads that file: the task's worktree may edit its own `hooks/**`, `evals/**`,
harness skills and checker tools. Still refused there: `protect-guard.mjs`, `outward-guard.mjs`,
`outward-tools.json`, settings, and everything in the main checkout. The review itself stays read-only.

## Consequences
+ One yes starts the work; the gates (`queue done`, review card, a person's `accept`) run from the main checkout,
  which the task cannot edit. Nothing is merged or pushed.
+ An agent cannot write the marker: `log/queue/**` is protected.
− The task's agent can weaken a guard copy in its worktree; the person reading the review card is the check.
− Changes to the two session guards and to settings stay a person's work.
