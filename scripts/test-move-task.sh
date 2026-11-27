#!/usr/bin/env bash
# Tests move-task.sh against a throwaway backlog with this repo's config.
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
git init -q
mkdir backlog
cp "$repo/backlog/config.yml" backlog/
backlog task create Sample --type chore --project lume-backlog --ac one --ac two >/dev/null

move() { "$repo/scripts/move-task.sh" "$@"; }
field() { backlog task view LUME-1 --json | jq -r "$1"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
expect() { [[ $2 == "$3" ]] || fail "$1: expected '$3', got '$2'"; }

expect "pushed" "$(move LUME-1 pushed)" "LUME-1: move to In Progress"
expect "status after pushed" "$(field .task.status)" "In Progress"
expect "pushed again" "$(move LUME-1 pushed)" ""

expect "opened" "$(move LUME-1 opened)" "LUME-1: move to In Review"
expect "status after opened" "$(field .task.status)" "In Review"
expect "pushed after opened" "$(move LUME-1 pushed)" ""
expect "status kept" "$(field .task.status)" "In Review"
expect "nothing ticked before Done" "$(field '[.task.acceptanceCriteria[], .task.definitionOfDone[]] | map(.checked) | any')" "false"

expect "merged" "$(move LUME-1 merged)" "LUME-1: move to Done"
expect "status after merged" "$(field .task.status)" "Done"
expect "all ticked" "$(field '[.task.acceptanceCriteria[], .task.definitionOfDone[]] | map(.checked) | all')" "true"
expect "opened after merged" "$(move LUME-1 opened)" ""

move LUME-1 closed 2>/dev/null && fail "an unknown stage was accepted"
move lume-1 pushed 2>/dev/null && fail "a malformed id was accepted"
move LUME-9 pushed 2>/dev/null && fail "a missing task was accepted"

echo "move-task.sh: all passed"
