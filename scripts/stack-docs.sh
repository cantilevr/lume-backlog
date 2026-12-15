#!/usr/bin/env bash
# Adds a doc pull request to the GitHub stack of the doc pull request it is based on; one based on main
# starts no stack. gh stack link only grows a stack when given every pull request already in it, so the
# whole chain of open ones, from the one based on main up to this one, is linked.
# Usage: stack-docs.sh <base branch> <branch>
set -euo pipefail

base=${1:?base branch}
branch=${2:?branch}
[ "$base" != main ] || exit 0

gh extension install github/gh-stack >/dev/null 2>&1 || true

chain=()
head=$branch
while [ "$head" != main ]; do
  pr=$(gh pr list --head "$head" --state open --json number,baseRefName --jq '.[0] // empty | "\(.number) \(.baseRefName)"')
  [ -n "$pr" ] || break
  read -r number head <<<"$pr"
  chain=("$number" ${chain[@]+"${chain[@]}"})
done
gh stack link "${chain[@]}"
