#!/usr/bin/env bash
# Fast-forwards the main of every lume repo with the integration branch, except lume-backlog, to that
# branch: a milestone's, or a task's own (doc-6, Land and promote; Tasks with no milestone). Every repo is
# checked before any moves, and nothing moves while a doc pull request is open in lume-backlog (doc-6, Doc
# updates), or while the branch's head in a repo with a release workflow is not released (doc-6, Rebuilds).
# Usage: land-milestone.sh milestone "<Release>: <Deliverable>" true|false
#        land-milestone.sh branch <type>/<what-it-does> true|false
# Needs OWNER, and GH_TOKEN for a token that may push to each main. Prints a markdown report.
set -euo pipefail

kind=${1:?milestone or branch}
target=${2:?milestone title or branch}
dry_run=${3:?dry run: true or false}
owner=${OWNER:?OWNER}

[[ $dry_run == true || $dry_run == false ]] || { echo "dry run is true or false, not $dry_run" >&2; exit 1; }

case $kind in
  branch)
    [[ $target =~ ^(chore|bug|docs|spike)/[a-z0-9-]+$ ]] || { echo "not a <type>/<what-it-does> branch: $target" >&2; exit 1; }
    branch=$target
    ;;
  milestone)
    branch=$(tr '[:upper:]' '[:lower:]' <<<"$target" | sed 's|: |/|; s| |-|g')
    [[ $branch =~ ^[a-z0-9-]+/[a-z0-9-]+$ && $target == *": "* ]] || { echo "not a milestone title: $target" >&2; exit 1; }
    ;;
  *) echo "milestone or branch, not $kind" >&2; exit 1 ;;
esac

stop() {
  echo
  echo "**Stopped:** $1"
  echo "stopped: $1" >&2
  exit 1
}

short() { echo "${1:0:7}"; }

has_release_workflow() {
  local error
  error=$(gh api "repos/$owner/$1/contents/.github/workflows/release.yml?ref=$2" --silent 2>&1) && return 0
  [[ $error == *"HTTP 404"* ]] && return 1
  stop "$1: could not read its release workflow: $error"
}

# Released when a v* tag is on the head, or when every commit back to the nearest tagged ancestor is the
# merge commit of a pull request labelled no-release; a rebased commit belongs to no pull request.
released() {
  local repo=$1 head=$2 tagged commits sha no_release failed
  failed="$repo: a GitHub API call failed; the log has its error"
  tagged=$(gh api --paginate "repos/$owner/$repo/tags" -q '.[] | select(.name | startswith("v")) | .commit.sha') || stop "$failed"
  commits=$(gh api "repos/$owner/$repo/commits?sha=$head&per_page=100" -q '.[].sha') || stop "$failed"
  for sha in $commits; do
    grep -qx "$sha" <<<"$tagged" && return 0
    no_release=$(gh api "repos/$owner/$repo/commits/$sha/pulls" \
      -q ".[] | select(.merge_commit_sha == \"$sha\" and .merged_at != null and any(.labels[]; .name == \"no-release\")) | .number") || stop "$failed"
    [[ -n $no_release ]] || return 1
  done
  return 1
}

trap 'echo; echo "**Stopped:** a GitHub API call failed; the log has its error"' ERR

repos=$(gh api --paginate "orgs/$owner/repos" \
  -q '.[] | select(.archived | not) | .name | select(startswith("lume-") and . != "lume-backlog")' |
  sort | awk '$0 == "lume-infra" { last = $0; next } { print } END { if (last) print last }')

open_docs=$(gh pr list -R "$owner/lume-backlog" --state open --limit 200 --json number,headRefName,url \
  -q '.[] | select(.headRefName | startswith("docs/")) | "- \(.url)"')
if [[ -n $open_docs ]]; then
  echo "Doc pull requests still open in lume-backlog; merge or close them first:"
  echo
  echo "$open_docs"
  stop "doc pull requests are open"
fi
running=$(for status in queued in_progress; do
  gh run list -R "$owner/lume-backlog" --workflow task-status.yml --status "$status" --json url -q '.[] | "- \(.url)"'
done)
if [[ -n $running ]]; then
  echo "Task status runs, which open the doc pull requests, are still running; wait for them:"
  echo
  echo "$running"
  stop "task status runs are still running"
fi

if $dry_run; then
  echo "## Land $target (\`$branch\`): dry run, nothing changes"
else
  echo "## Land $target (\`$branch\`)"
fi
echo
echo "| Repo | main | Action |"
echo "|---|---|---|"

moves=()
unreleased=()
found=0
for repo in $repos; do
  to=$(gh api "repos/$owner/$repo/git/matching-refs/heads/$branch" -q ".[] | select(.ref == \"refs/heads/$branch\") | .object.sha")
  if [[ -z $to ]]; then
    echo "| $repo | | skip: no \`$branch\` |"
    continue
  fi
  found=$((found + 1))
  from=$(gh api "repos/$owner/$repo/git/ref/heads/main" -q .object.sha)
  comparison=$(gh api "repos/$owner/$repo/compare/$from...$to" -q '"\(.status) \(.ahead_by)"')
  read -r status ahead <<<"$comparison"
  case $status in
    identical | behind) echo "| $repo | $(short "$from") | skip: main already has \`$branch\` |" ;;
    ahead)
      (( ahead == 1 )) && commits="1 commit" || commits="$ahead commits"
      if has_release_workflow "$repo" "$to" && ! released "$repo" "$to"; then
        echo "| $repo | $(short "$from") → $(short "$to") | refuse: $(short "$to") has no release |"
        unreleased+=("$repo")
        continue
      fi
      echo "| $repo | $(short "$from") → $(short "$to") | fast-forward, $commits |"
      moves+=("$repo $from $to")
      ;;
    diverged) stop "$repo: main and \`$branch\` have diverged; rebase it onto main first" ;;
    *) stop "$repo: unexpected comparison $status" ;;
  esac
done

# The workflow marks a milestone's deliverable Delivered only when some repo has its branch.
[[ -z ${GITHUB_OUTPUT:-} ]] || echo "found=$found" >>"$GITHUB_OUTPUT"

if (( ${#unreleased[@]} > 0 )); then
  names=$(printf '%s, ' "${unreleased[@]}")
  names=${names%, }
  echo
  echo "\`$branch\`'s head has no release in $names; rebuild it there with the release workflow (doc-6, Rebuilds), then land again."
  stop "\`$branch\` is not released in $names"
fi

if $dry_run; then
  echo
  echo "Dry run: nothing moved."
  exit 0
fi
if (( ${#moves[@]} == 0 )); then
  echo
  echo "Nothing to move."
  exit 0
fi

echo
for move in "${moves[@]}"; do
  read -r repo from to <<<"$move"
  if ! refusal=$(gh api --method PATCH "repos/$owner/$repo/git/refs/heads/main" -f "sha=$to" -F force=false --silent 2>&1); then
    stop "$repo: main did not fast-forward to $(short "$to"): $refusal"
  fi
  echo "- $repo: main moved to $(short "$to")"
done
