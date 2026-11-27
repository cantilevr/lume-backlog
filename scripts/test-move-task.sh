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

url=https://github.com/cantilevr/lume-api/pull/7
pr="$work/description.md"
describe() { printf '%s' "$1" >"$pr"; }
move() { "$repo/scripts/move-task.sh" "$1" "$2" "$pr" "$url"; }
field() { backlog task view LUME-1 --json | jq -r "$1"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
expect() { [[ $2 == "$3" ]] || fail "$1: expected '$3', got '$2'"; }

# The PR template's sections, with their comments and nothing written yet.
describe "$(cat "$repo/.github/pull_request_template.md")"
expect "started from the template" "$(move LUME-1 started)" "LUME-1: move to In Progress"
expect "status after started" "$(field .task.status)" "In Progress"
expect "no plan from the template" "$(field .task.implementationPlan)" "null"
expect "started again" "$(move LUME-1 started)" ""

describe $'## Plan\r\n\r\n<!-- the plan -->\r\n1. Parse\r\n\r\n### Detail\r\n- keep it short\r\n\r\n## Implementation notes\r\n\r\n## Acceptance criteria\r\n\r\n- #1 ...\r\n'
expect "plan written" "$(move LUME-1 started)" "LUME-1: update the plan and notes"
expect "plan copied" "$(field .task.implementationPlan)" $'1. Parse\n\n### Detail\n- keep it short'
expect "empty notes left alone" "$(field .task.implementationNotes)" "null"

describe $'## Plan\n\n1. Parse\n\n### Detail\n- keep it short\n\n## Implementation notes\n\nParsing needed perl.\n'
expect "ready" "$(move LUME-1 ready)" "LUME-1: move to In Review"
expect "status after ready" "$(field .task.status)" "In Review"
expect "notes copied" "$(field .task.implementationNotes)" "Parsing needed perl."
expect "started after ready" "$(move LUME-1 started)" ""
expect "status kept" "$(field .task.status)" "In Review"
expect "nothing ticked before Done" "$(field '[.task.acceptanceCriteria[], .task.definitionOfDone[]] | map(.checked) | any')" "false"

describe $'## Implementation notes\n\nParsing needed perl.\n'
expect "missing plan left alone" "$(move LUME-1 ready)" ""
expect "plan kept" "$(field .task.implementationPlan)" $'1. Parse\n\n### Detail\n- keep it short'

describe $'## Plan\n\n1. Parse it\n\n## Implementation notes\n\nParsing needed perl.\n'
expect "merged" "$(move LUME-1 merged)" "LUME-1: move to Done"
expect "status after merged" "$(field .task.status)" "Done"
expect "all ticked" "$(field '[.task.acceptanceCriteria[], .task.definitionOfDone[]] | map(.checked) | all')" "true"
expect "final plan copied" "$(field .task.implementationPlan)" "1. Parse it"
expect "summary links the PR" "$(field .task.finalSummary)" "$url"
expect "merged again" "$(move LUME-1 merged)" ""
expect "ready after merged" "$(move LUME-1 ready)" ""

move LUME-1 pushed 2>/dev/null && fail "an unknown stage was accepted"
move lume-1 started 2>/dev/null && fail "a malformed id was accepted"
move LUME-9 started 2>/dev/null && fail "a missing task was accepted"
"$repo/scripts/move-task.sh" LUME-1 started "$work/none.md" "$url" 2>/dev/null && fail "a missing description was accepted"

echo "move-task.sh: all passed"
