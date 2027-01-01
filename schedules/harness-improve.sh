#!/bin/bash
# Harness improvement with one human gate, run by cron (see harness-improve.cron). Decision: docs/decisions/0006.
# 1. schedules/harness-review.sh writes the read-only proposal tasks/harness-review/<date>.md.
# 2. APPROVE_CMD asks a person. It is called with the question and the options Approve and Skip, and must exit 0 and
#    print Approve (workers/phone/decide.sh does). Unset, any other answer or a timeout: the run ends with the proposal only.
# 3. The proposal becomes the queue task HR-<yyyymmdd> (tools/queue.mjs add, ready, pick): an agent applies it in
#    .worktrees/HR-<yyyymmdd>. log/queue/maintainer-HR-<yyyymmdd> is the person's yes on disk: hooks/protect-guard.mjs
#    lets that one worktree edit its own guards and evals. The task ends as a review card; a person accepts and merges.
# Nothing is pushed. Log: ~/logs/harness-review/<date>.log (shared with the review).

set -u
PROJECT="${HARNESS_PROJECT:-$(cd "$(dirname "$0")/.." && pwd)}"
DAY=$(date +%F)
KEY="HR-$(date +%Y%m%d)"
LOG="$HOME/logs/harness-review/$DAY.log"
PROPOSAL="$PROJECT/tasks/harness-review/$DAY.md"

[ -n "${AGENT_ENV_FILE:-}" ] && [ -r "$AGENT_ENV_FILE" ] && . "$AGENT_ENV_FILE"
export PATH="/usr/local/bin:/usr/bin:/bin"

note() { [ -n "${NOTIFY_CMD:-}" ] && $NOTIFY_CMD "harness improve: $1" >> "$LOG" 2>&1; return 0; }
fail() { echo "== FAILED: $1" >> "$LOG"; note "Failed: $1"; exit 1; }

HARNESS_PROJECT="$PROJECT" bash "$(dirname "$0")/harness-review.sh" || exit 1
cd "$PROJECT" || fail "project folder missing"
[ -s "$PROPOSAL" ] || fail "no proposal at $PROPOSAL"

if [ -z "${APPROVE_CMD:-}" ]; then echo "== no APPROVE_CMD: proposal only" >> "$LOG"; exit 0; fi
answer=$($APPROVE_CMD "Harness review $DAY is ready: $PROPOSAL. Start an agent that applies it on branch task/$KEY?" Approve Skip 2>> "$LOG")
rc=$?
if [ $rc -ne 0 ] || [ "$answer" != "Approve" ]; then
  echo "== not approved (exit $rc, answer '$answer'): proposal only" >> "$LOG"; exit 0
fi

export QUEUE_BY=harness-improve
node tools/queue.mjs add "$KEY" "Apply harness review $DAY" \
  --goal "Apply the proposal in $PROPOSAL: add each rule it lists under Add with its eval case, do each merge or removal it lists, and fix each failing eval it names. Each new eval case must fail without its change (node tools/eval-red.mjs)." \
  --edits "CLAUDE.md,README.md,install.sh,templates/**,skills/**,.claude/skills/**,hooks/**,tools/**,evals/**,schedules/**,docs/**,workers/**,factory/**" \
  --verify "node tools/eval.mjs evals/harness.jsonl && node tools/eval-red.mjs" >> "$LOG" 2>&1 || fail "queue add $KEY refused"
node tools/queue.mjs ready "$KEY" >> "$LOG" 2>&1 || fail "queue ready $KEY refused"
mkdir -p log/queue && : > "log/queue/maintainer-$KEY" || fail "cannot write log/queue/maintainer-$KEY"
node tools/queue.mjs pick >> "$LOG" 2>&1 || fail "queue pick failed"
note "Approved: $KEY is $(cat "tasks/$KEY/STATUS" 2>/dev/null || echo unknown); review it with: node tools/queue.mjs review"
echo "== approved, $KEY queued" >> "$LOG"
