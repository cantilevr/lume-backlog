#!/usr/bin/env bash
set -euo pipefail
labels=$(backlog config get labels | jq -R 'split(", ")')
repos=$(jq 'map(select(startswith("lume-")))' <<<"$labels")
tasks=$(backlog task list --json)
problems=$(jq -r --argjson labels "$labels" --argjson repos "$repos" '
  .tasks[] | select(.archived | not) | . as $t |
  [
    (if .type == null then "no type" else empty end),
    (if [.labels[] | select(IN($repos[]))] | length != 1 then "needs exactly one repo label" else empty end),
    (if .acceptanceCriteriaCount < 1 or .acceptanceCriteriaCount > 5 then "needs 1 to 5 acceptance criteria" else empty end),
    (if .type == "feature" and .milestone == null then "a feature needs a milestone" else empty end),
    (.labels[] | select("lume-\(.)" as $r | $t.labels | index($r)) | "label \(.) only repeats its repo"),
    (.labels[] | select(. as $l | $labels | index($l) | not) | "unknown label \(.)")
  ][] | "\($t.id): \(.)"' <<<"$tasks")
unbranched=$(jq -r '.tasks[] | select((.archived | not) and .milestone == null and (.labels | index("lume-backlog") | not) and .status == "To Do") | .id' <<<"$tasks")
for id in $unbranched; do
  backlog task view "$id" --json | jq -e '.task.description // "" | test("(^|\n)Integration branch: (`(chore|bug|docs|spike)/[a-z0-9-]+`|(chore|bug|docs|spike)/[a-z0-9-]+) *(\n|$)")' >/dev/null ||
    problems+=$'\n'"$id: a task with no milestone names its integration branch: Integration branch: <type>/<what-it-does>"
done
problems=${problems#$'\n'}
if [ -n "$problems" ]; then
  echo "$problems" >&2
  exit 1
fi
