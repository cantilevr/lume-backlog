#!/usr/bin/env bash
# Prints the branch a new doc pull request stacks on: the newest open doc pull request that no other is
# based on, or main when none is open.
# Usage: docs-top.sh
set -euo pipefail

gh pr list --state open --limit 200 --json number,headRefName,baseRefName --jq '
  [.[] | select(.headRefName | startswith("docs/"))] as $docs
  | [$docs[] | select(.headRefName as $head | all($docs[]; .baseRefName != $head))]
  | max_by(.number) | .headRefName // "main"'
