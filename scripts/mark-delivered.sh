#!/usr/bin/env bash
# Marks a milestone's deliverable "Delivered <date>" in its release document's table (doc-6, Doc updates).
# Usage: mark-delivered.sh "<Release>: <Deliverable>" <YYYY-MM-DD>
# Prints the commit subject when the document changed, and nothing when it was already marked.
set -euo pipefail

milestone=${1:?milestone title}
date=${2:?date}

[[ $milestone =~ ^([^:]+):\ (.+)$ ]] || { echo "not a milestone title: $milestone" >&2; exit 1; }
release=${BASH_REMATCH[1]}
deliverable=${BASH_REMATCH[2]}
[[ $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || { echo "not a date: $date" >&2; exit 1; }

file=$(grep -lx "title: $release release" backlog/docs/roadmap/*.md || true)
[[ -n $file && $(wc -l <<<"$file") -eq 1 ]] || { echo "no single release document for $release" >&2; exit 1; }
id=$(sed -n 's/^id: //p' "$file" | head -1)

body=$(perl -0777 -pe 's/\A---\n.*?\n---\n//s' "$file")
row=$(DELIVERABLE=$deliverable perl -ne 'print if /^\|\s*\d+\s*\|\s*\Q$ENV{DELIVERABLE}\E\s*\|/' <<<"$body")
[[ -n $row ]] || { echo "$release release has no deliverable $deliverable" >&2; exit 1; }
[[ $row =~ \|\ *Delivered[^|]*\|$ ]] && exit 0

updated=$(DELIVERABLE=$deliverable STATUS="Delivered $date" perl -pe '
  s/^(\|\s*\d+\s*\|\s*\Q$ENV{DELIVERABLE}\E\s*\|.*\|)[^|]*\|$/$1 $ENV{STATUS} |/
' <<<"$body")
backlog doc update "$id" --content "$updated" >/dev/null
echo "LUME-0: mark $milestone Delivered"
