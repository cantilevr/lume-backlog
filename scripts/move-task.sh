#!/usr/bin/env bash
# Brings a task up to date with its pull request (doc-6, Task status): moves it to the status the stage
# gives, and copies the description's "Plan" and "Implementation notes" sections onto it.
# Usage: move-task.sh LUME-<n> started|ready|merged <description-file> <pull-request-url>
# Prints the commit subject when the task changed, and nothing when it did not.
set -euo pipefail

task=${1:?task}
stage=${2:?stage}
description=${3:?description file}
url=${4:?pull request url}

[[ $task =~ ^LUME-[1-9][0-9]*$ ]] || { echo "not a task id: $task" >&2; exit 1; }
[[ -f $description ]] || { echo "no description file: $description" >&2; exit 1; }

case $stage in
  started) status="In Progress" ;;
  ready) status="In Review" ;;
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

# The body of a level-two section, without the template's HTML comments; empty when there is none.
section() {
  perl -0777 -ne '
    s/\r//g; s/<!--.*?-->//gs;
    if (/^##[ \t]+\Q'"$1"'\E[ \t]*\n(.*?)(?=^##[ \t]|\z)/ms) { $s = $1; $s =~ s/^\s+|\s+$//g; print $s }
  ' "$description"
}

json=$(backlog task view "$task" --json) || { echo "no task $task" >&2; exit 1; }
current=$(jq -r .task.status <<<"$json")
text() { jq -c '.task | [.implementationPlan, .implementationNotes, .finalSummary]' <<<"$1"; }

args=()
plan=$(section "Plan")
notes=$(section "Implementation notes")
[[ -n $plan ]] && args+=(--plan "$plan")
[[ -n $notes ]] && args+=(--notes "$notes")

# Events can arrive out of order, so a task never moves back; its text is still copied.
moves=false
if (( $(rank "$current") < $(rank "$status") )); then
  moves=true
  args+=(--status "$status")
fi
if [[ $status == Done ]]; then
  args+=(--final-summary "$url")
  if $moves; then
    while read -r i; do args+=(--check-ac "$i"); done < <(jq -r '.task.acceptanceCriteria[] | select(.checked | not) | .index' <<<"$json")
    while read -r i; do args+=(--check-dod "$i"); done < <(jq -r '.task.definitionOfDone[] | select(.checked | not) | .index' <<<"$json")
  fi
fi

(( ${#args[@]} )) || exit 0
backlog task edit "$task" "${args[@]}" >/dev/null

if $moves; then
  echo "$task: move to $status"
elif [[ $(text "$(backlog task view "$task" --json)") != "$(text "$json")" ]]; then
  echo "$task: update the plan and notes"
fi
