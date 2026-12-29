#!/bin/bash
# Usage: publish-results.sh <name> <file-or-folder>... — replaces branch generals-ios-results-<name>.
set -euo pipefail
NAME="$1"; shift
DIR="$(mktemp -d)"
for item in "$@"; do [ -e "$item" ] && cp -R "$item" "$DIR/"; done
cd "$DIR"
git init -q -b results
git add -A
git -c user.name="github-actions[bot]" -c user.email="github-actions[bot]@users.noreply.github.com" \
  commit -q --allow-empty -m "Results of $GITHUB_SHA ($JOB_STATUS)"
git push -q --force "https://x-access-token:${GITHUB_TOKEN}@github.com/${GITHUB_REPOSITORY}.git" "results:generals-ios-results-$NAME"
