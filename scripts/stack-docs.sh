#!/usr/bin/env bash
# Adds a doc pull request to the GitHub stack of the doc pull request it is based on; one based on main
# starts no stack. gh stack link only grows a stack when given every pull request already in it, so the
# whole chain, from the one based on main up to this one, is linked.
# Usage: stack-docs.sh <base branch> <branch>
set -euo pipefail

base=${1:?base branch}
branch=${2:?branch}
[ "$base" != main ] || exit 0

gh extension install github/gh-stack >/dev/null 2>&1 || true

chain=()
head=$branch
while [ "$head" != main ]; do
  read -r number head < <(gh pr view "$head" --json number,baseRefName --jq '"\(.number) \(.baseRefName)"')
  chain=("$number" ${chain[@]+"${chain[@]}"})
done
gh stack link "${chain[@]}"
