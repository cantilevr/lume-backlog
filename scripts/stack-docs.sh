#!/usr/bin/env bash
# Adds a doc pull request to the GitHub stack of the doc pull request it is based on; one based on main
# starts no stack.
# Usage: stack-docs.sh <base branch> <branch>
set -euo pipefail

base=${1:?base branch}
branch=${2:?branch}
[ "$base" != main ] || exit 0

gh extension install github/gh-stack >/dev/null 2>&1 || true
below=$(gh pr view "$base" --json number --jq .number)
above=$(gh pr view "$branch" --json number --jq .number)
gh stack link "$below" "$above"
