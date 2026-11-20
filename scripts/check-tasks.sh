#!/usr/bin/env bash
set -euo pipefail
labels=$(backlog config get labels | jq -R 'split(", ")')
problems=$(backlog task list --json | jq -r --argjson labels "$labels" '
  .tasks[] | select(.archived | not) | . as $t |
  [
    (if .type == null then "no type" else empty end),
    (if .project == null then "no project" else empty end),
    (if .acceptanceCriteriaCount < 1 or .acceptanceCriteriaCount > 5 then "needs 1 to 5 acceptance criteria" else empty end),
    (if .type == "feature" and .milestone == null then "a feature needs a milestone" else empty end),
    (if .priority != null and .type != "bug" then "only a bug has a priority" else empty end),
    (.labels[] | select(. as $l | $labels | index($l) | not) | "unknown label \(.)")
  ][] | "\($t.id): \(.)"')
if [ -n "$problems" ]; then
  echo "$problems" >&2
  exit 1
fi
