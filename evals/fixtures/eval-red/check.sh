#!/bin/sh
# tools/eval-red.mjs in a throwaway repo: base prints "old"; the change prints "new" and adds cases.
# Prints one line per case: "<case>: exit=<n> <last line>".
here=$(cd "$(dirname "$0")/../../.." && pwd)
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
cd "$d" || exit 1
git init -q -b main . && mkdir evals tools
echo 'echo old' > tools/t.sh
echo '{"id":"a","cmd":"sh tools/t.sh","expect":{"contains":["old"]}}' > evals/c.jsonl
git add -A && git -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false commit -qm base
run() { out=$(node "$here/tools/eval-red.mjs" --cases evals/c.jsonl "$@" 2>&1); echo "$c: exit=$? $(printf '%s\n' "$out" | tail -1)"; [ -n "$show" ] && printf '%s\n' "$out" | grep '^NOT RED'; show=; }
c=none; run
echo 'echo new' > tools/t.sh
echo '{"id":"b","cmd":"sh tools/t.sh","expect":{"contains":["new"]}}' >> evals/c.jsonl
c=red; run
echo '{"id":"c","cmd":"true","expect":{"exit":0}}' >> evals/c.jsonl
c=green; show=1; run
sed -i.bak 's/{"id":"c",/{"id":"c","pins":"existing",/' evals/c.jsonl && rm evals/c.jsonl.bak
c=pinned; run
c=nobase; run --base nope
ls "$d" | tr '\n' ' '
exit 0
