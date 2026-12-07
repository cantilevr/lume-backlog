#!/usr/bin/env bash
# Prints a level-two section of a pull request description, without the template's HTML comments and
# trimmed; nothing when there is no such section.
# Usage: section.sh "<heading>" <description-file>
set -euo pipefail

heading=${1:?heading}
description=${2:?description file}
[[ -f $description ]] || { echo "no description file: $description" >&2; exit 1; }

HEADING=$heading perl -0777 -ne '
  s/\r//g; s/<!--.*?-->//gs;
  if (/^##[ \t]+\Q$ENV{HEADING}\E[ \t]*\n(.*?)(?=^##[ \t]|\z)/ms) { $s = $1; $s =~ s/^\s+|\s+$//g; print $s }
' "$description"
