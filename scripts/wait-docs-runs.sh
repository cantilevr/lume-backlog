#!/usr/bin/env bash
# Waits until every task status and restack docs run that started before this one has finished, so doc
# pull requests are stacked and restacked one at a time, oldest first.
# Usage: wait-docs-runs.sh
set -euo pipefail

repo=${GITHUB_REPOSITORY:?}
run=${GITHUB_RUN_ID:?}
started=$(gh api "repos/$repo/actions/runs/$run" --jq .created_at)

older() {
  for workflow in task-status.yml restack-docs.yml; do
    gh api "repos/$repo/actions/workflows/$workflow/runs?per_page=100" --jq "
      .workflow_runs[]
      | select(.status != \"completed\" and .id != $run)
      | select(.created_at < \"$started\" or (.created_at == \"$started\" and .id < $run))
      | .html_url"
  done
}

for _ in $(seq 1 600); do
  waiting=$(older)
  if [ -z "$waiting" ]; then
    exit 0
  fi
  echo "waiting for $waiting"
  sleep 30
done
echo "gave up waiting for older runs after five hours" >&2
exit 1
