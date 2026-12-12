#!/usr/bin/env bash
# Moves the open doc pull requests stacked on a closed one onto the branch it was based on, each keeping
# only its own commits, and the ones stacked on those after them.
# Usage: restack-docs.sh <closed branch> <its last commit> <the branch it was based on>
set -euo pipefail

closed=${1:?closed branch}
closed_tip=${2:?last commit of the closed branch}
base=${3:?branch the closed one was based on}

docs=$(gh pr list --state open --limit 200 --json number,headRefName,baseRefName \
  --jq '[.[] | select(.headRefName | startswith("docs/"))]')
failed=0

restack() {
  local parent=$1 parent_tip=$2 onto=$3 new_base=$4 number branch branch_base tip
  while IFS=$'\t' read -r -u 3 number branch branch_base; do
    git fetch --quiet origin "+refs/heads/$branch:refs/remotes/origin/$branch"
    tip=$(git rev-parse "origin/$branch")
    git merge-base --is-ancestor "$parent_tip" "$tip" || continue
    git switch --quiet --detach "$tip"
    if ! git rebase --quiet --onto "$onto" "$parent_tip"; then
      git rebase --abort
      gh pr comment "$number" --body "Restacking this onto \`$new_base\` conflicts: $RUN. Rebase it by hand, \`git rebase --onto origin/$new_base $parent_tip $branch\`, and set its base to \`$new_base\`."
      failed=1
      continue
    fi
    git push --quiet --force-with-lease="$branch:$tip" origin "HEAD:$branch"
    [ "$branch_base" = "$new_base" ] || gh pr edit "$number" --base "$new_base" >/dev/null
    echo "restacked $branch onto $new_base"
    restack "$branch" "$tip" "$(git rev-parse HEAD)" "$branch"
  done 3< <(jq -r --arg parent "$parent" --arg base "$new_base" \
    '.[] | select(.baseRefName == $parent or .baseRefName == $base) | "\(.number)\t\(.headRefName)\t\(.baseRefName)"' <<<"$docs")
}

git fetch --quiet origin "+refs/heads/$base:refs/remotes/origin/$base"
restack "$closed" "$closed_tip" "origin/$base" "$base"
exit "$failed"
