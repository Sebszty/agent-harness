#!/bin/sh
# hooks/outward-guard.mjs reads a CLI's subcommand after its global options. One line per command: "<decision> | <command>".
here=$(cd "$(dirname "$0")/../../.." && pwd)
while IFS= read -r c; do
  d=$(node -e 'console.log(JSON.stringify({tool_name:"Bash",tool_input:{command:process.argv[1]}}))' "$c" | CLAUDE_PROJECT_DIR="$here" node "$here/hooks/outward-guard.mjs" | grep -o '"permissionDecision":"[a-z]*"' | cut -d'"' -f4)
  echo "${d:-allow} | $c"
done <<'EOF'
aws --profile prod s3 rm s3://bucket/key
aws --debug s3 rm s3://b/k
aws --output=json --profile p ec2 terminate-instances --instance-ids i-1
kubectl -n prod delete pod x
kubectl --insecure-skip-tls-verify apply -f a.yaml
helm -n prod uninstall app
gh -R o/r pr merge 1
terraform -chdir=infra apply
tofu -chdir=infra destroy
pulumi -C infra up
aws --profile prod s3 ls
kubectl -n prod get pod delete
gh -R o/r pr view 1
terraform -chdir=infra plan
EOF
