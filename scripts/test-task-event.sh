#!/usr/bin/env bash
# Tests task-event.sh.
set -euo pipefail

event() { "$(dirname "$0")/task-event.sh" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
expect() { [[ $2 == "$3" ]] || fail "$1: expected '$3', got '$2'"; }

expect "draft opens" "$(event lume-api lume-12/add-wines cellar/catalogue opened true false)" "LUME-12 started"
expect "normal PR opens" "$(event lume-api lume-12/add-wines cellar/catalogue opened false false)" "LUME-12 ready"
expect "ready for review" "$(event lume-api lume-12/add-wines cellar/catalogue ready_for_review false false)" "LUME-12 ready"
expect "merged" "$(event lume-api lume-12/add-wines cellar/catalogue closed false true)" "LUME-12 merged"
expect "closed unmerged" "$(event lume-api lume-12/add-wines cellar/catalogue closed false false)" ""
expect "other action" "$(event lume-api lume-12/add-wines cellar/catalogue synchronize false false)" ""

expect "code repo into main" "$(event lume-api lume-12/add-wines main closed false true)" ""
expect "lume-backlog into main" "$(event lume-backlog lume-4/send main closed false true)" "LUME-4 merged"
expect "lume-backlog elsewhere" "$(event lume-backlog lume-4/send cellar/catalogue opened true false)" ""

expect "not a task branch" "$(event lume-api renovate/all-minor-patch main opened false false)" ""
expect "no description" "$(event lume-api lume-12/ cellar/catalogue opened true false)" ""
expect "task 0" "$(event lume-api lume-0/fix cellar/catalogue opened true false)" ""
expect "upper case" "$(event lume-api LUME-12/add-wines cellar/catalogue opened true false)" ""

echo "task-event.sh: all passed"
