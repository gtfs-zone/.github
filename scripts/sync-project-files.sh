#!/bin/sh
# Copies docs/project-files/{CODE_OF_CONDUCT,GOVERNANCE,MAINTAINERS}.md into
# each repo and writes docs/project-files/contributing-shared.md between the
# project-files markers of its CONTRIBUTING.md. With --check, rewrites nothing
# and exits 1 on any difference.
#
#   scripts/sync-project-files.sh [--check] <repo-dir>...
set -eu

START='<!-- project-files:start -->'
END='<!-- project-files:end -->'
FILES_DIR="$(cd "$(dirname "$0")/.." && pwd)/docs/project-files"
SHARED="$FILES_DIR/contributing-shared.md"
COPIED="CODE_OF_CONDUCT.md GOVERNANCE.md MAINTAINERS.md"

check=0
if [ "${1:-}" = "--check" ]; then
  check=1
  shift
fi
[ $# -gt 0 ] || { echo "usage: $0 [--check] <repo-dir>..." >&2; exit 2; }

status=0

# Replaces $2 with $1 when they differ, or reports the difference under --check.
apply() {
  new=$1
  file=$2
  if [ -f "$file" ] && cmp -s "$new" "$file"; then
    echo "[sync-project-files] $file: up to date"
  elif [ "$check" = 1 ]; then
    echo "[sync-project-files] $file: differs from docs/project-files" >&2
    diff -u "$file" "$new" >&2 || true
    status=1
  else
    cat "$new" > "$file"
    echo "[sync-project-files] $file: rewritten"
  fi
}

for repo in "$@"; do
  for name in $COPIED; do
    apply "$FILES_DIR/$name" "$repo/$name"
  done

  file="$repo/CONTRIBUTING.md"
  if [ ! -f "$file" ]; then
    echo "[sync-project-files] $file: missing" >&2
    status=1
    continue
  fi
  starts=$(grep -cxF "$START" "$file" || true)
  ends=$(grep -cxF "$END" "$file" || true)
  if [ "$starts" != 1 ] || [ "$ends" != 1 ]; then
    echo "[sync-project-files] $file: needs exactly one '$START' and one '$END' line" >&2
    status=1
    continue
  fi

  # Everything up to the start marker, the shared text, everything from the end marker.
  tmp=$(mktemp)
  awk -v start="$START" -v end="$END" -v shared="$SHARED" '
    $0 == start { print; while ((getline line < shared) > 0) print line; skip = 1; next }
    $0 == end   { skip = 0 }
    !skip       { print }
  ' "$file" > "$tmp"
  apply "$tmp" "$file"
  rm "$tmp"
done
exit $status
