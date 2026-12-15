#!/bin/sh
set -eu
cd "$(dirname "$0")"
case "${1:-build}" in
  build|update) action="${1:-build}" ;;
  *) printf 'Usage: %s [build|update]\n' "$0" >&2; exit 2 ;;
esac
LOCKDIR=/tmp/math-sprint-lean-build.lock
while ! mkdir "$LOCKDIR" 2>/dev/null; do sleep 5; done
raw=
trap 'if [ -n "$raw" ]; then rm -f "$raw"; fi; rmdir "$LOCKDIR"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
raw=$(mktemp)
rc=0
lake "$action" > "$raw" 2>&1 || rc=$?
if [ "$action" = update ]; then log=update.log; else log=build.log; fi
# Do not retain machine-specific paths in the repository log.
sed -E 's@/(Users|home)/[^[:space:]:]*@<local-path>@g' "$raw" > "$log"
cat "$log"
exit "$rc"
