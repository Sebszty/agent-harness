#!/bin/sh
# schedules/harness-improve.sh queues the proposal only after APPROVE_CMD exits 0 and prints Approve.
# A throwaway project with stub claude, eval and queue; prints one line per case: "<case>: queue=<calls> marker=<0|1>".
here=$(cd "$(dirname "$0")/../../.." && pwd)
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
printf '#!/bin/sh\necho "1. Add: a rule"\n' > "$d/claude"
printf '#!/bin/sh\necho Approve\n' > "$d/yes"
printf '#!/bin/sh\necho Skip\n' > "$d/skip"
printf '#!/bin/sh\necho Approve\nexit 3\n' > "$d/timeout"
chmod +x "$d/claude" "$d/yes" "$d/skip" "$d/timeout"

run() {  # $1 = case name, $2 = APPROVE_CMD or empty
  p="$d/p-$1"
  mkdir -p "$p/tools"
  echo 'process.exit(0)' > "$p/tools/eval.mjs"
  cat > "$p/tools/queue.mjs" <<'EOF'
import { appendFileSync, mkdirSync, writeFileSync } from 'node:fs';
const [verb, key] = process.argv.slice(2);
appendFileSync('queue-calls', verb + ' ');
if (verb === 'add') { mkdirSync(`tasks/${key}`, { recursive: true }); writeFileSync(`tasks/${key}/STATUS`, 'started\n'); }
EOF
  HOME="$d/home-$1" HARNESS_PROJECT="$p" CLAUDE_BIN="$d/claude" APPROVE_CMD="$2" bash "$here/schedules/harness-improve.sh"
  echo "$1: exit=$? queue=$(cat "$p/queue-calls" 2>/dev/null | sed 's/ $//') marker=$(ls "$p"/log/queue/maintainer-HR-* 2>/dev/null | wc -l | tr -d ' ')"
}
run unset ""
run skip "$d/skip"
run timeout "$d/timeout"
run approve "$d/yes"
