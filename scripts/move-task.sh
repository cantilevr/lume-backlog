#!/usr/bin/env bash
# Moves a task to the status its pull request's stage gives (doc-6, Task status).
# Usage: move-task.sh LUME-<n> pushed|opened|merged
# Prints the commit subject when the task changed, and nothing when it was already there or further on.
set -euo pipefail

task=${1:?task}
stage=${2:?stage}

[[ $task =~ ^LUME-[1-9][0-9]*$ ]] || { echo "not a task id: $task" >&2; exit 1; }

case $stage in
  pushed) status="In Progress" ;;
  opened) status="In Review" ;;
  merged) status="Done" ;;
  *) echo "unknown stage: $stage" >&2; exit 1 ;;
esac

rank() {
  case $1 in
    "To Do") echo 0 ;;
    "In Progress") echo 1 ;;
    "In Review") echo 2 ;;
    "Done") echo 3 ;;
    *) echo "unknown status: $1" >&2; exit 1 ;;
  esac
}

json=$(backlog task view "$task" --json) || { echo "no task $task" >&2; exit 1; }
current=$(jq -r .task.status <<<"$json")

# Events can arrive out of order (a push and its pull request opening moments apart), so a task never
# moves back.
if (( $(rank "$current") >= $(rank "$status") )); then
  exit 0
fi

args=(--status "$status")
if [[ $status == Done ]]; then
  while read -r i; do args+=(--check-ac "$i"); done < <(jq -r '.task.acceptanceCriteria[] | select(.checked | not) | .index' <<<"$json")
  while read -r i; do args+=(--check-dod "$i"); done < <(jq -r '.task.definitionOfDone[] | select(.checked | not) | .index' <<<"$json")
fi

backlog task edit "$task" "${args[@]}" >/dev/null
echo "$task: move to $status"
