#!/usr/bin/env bash
# Replaces a document's content with a file's, through the backlog CLI, so its metadata stays right.
# Usage: save-doc.sh doc-<n> <content-file>
set -euo pipefail

id=${1:?document id}
content=${2:?content file}
[[ $id =~ ^doc-[1-9][0-9]*$ ]] || { echo "not a document id: $id" >&2; exit 1; }
[[ -f $content ]] || { echo "no content file: $content" >&2; exit 1; }

backlog doc update "$id" --content "$(<"$content")" >/dev/null
