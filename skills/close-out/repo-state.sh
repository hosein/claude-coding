#!/usr/bin/env bash
# The close-out sync report: one line per git repo, saying how it stands against its upstream and what is left
# uncommitted, untracked, stashed, or on a branch that isn't pushed. Fetches first. A failed fetch is reported as
# unknown, never as in sync. Changes nothing beyond the fetch.
#
#   repo-state.sh <repo-dir>...
#
# Exit status: 0 when every repo is in sync and clean, 1 otherwise, 2 on bad usage.
set -uo pipefail

[ $# -ge 1 ] || { awk 'NR > 1 && !/^#/ { exit } NR > 1' "$0" >&2; exit 2; }
status=0
for d in "$@"; do
  name=$(basename "$(realpath "$d")")
  if ! git -C "$d" rev-parse --git-dir > /dev/null 2>&1; then
    echo "- $name: not a git repo ($d)"; status=1; continue
  fi
  branch=$(git -C "$d" symbolic-ref --short -q HEAD || echo "detached HEAD")
  fetched=1
  timeout 20 git -C "$d" fetch --quiet 2> /dev/null || fetched=0

  if ! git -C "$d" rev-parse -q --verify '@{u}' > /dev/null 2>&1; then
    state="no upstream"
  else
    read -r behind ahead < <(git -C "$d" rev-list --left-right --count '@{u}...HEAD')
    if [ "$behind" -gt 0 ] && [ "$ahead" -gt 0 ]; then state="DIVERGED: $ahead ahead, $behind behind"
    elif [ "$behind" -gt 0 ]; then state="$behind behind"
    elif [ "$ahead" -gt 0 ]; then state="$ahead unpushed"
    else state="in sync"
    fi
  fi
  [ $fetched = 1 ] || state="FETCH FAILED, remote unknown; last known: $state"

  extras=()
  changed=$(git -C "$d" status --porcelain --untracked-files=no | wc -l)
  untracked=$(git -C "$d" status --porcelain --untracked-files=all | grep -c '^??')
  stashes=$(git -C "$d" stash list | wc -l)
  [ "$changed" -gt 0 ] && extras+=("$changed uncommitted")
  [ "$untracked" -gt 0 ] && extras+=("$untracked untracked")
  [ "$stashes" -gt 0 ] && extras+=("$stashes stashed")
  # Work stranded on another local branch: ahead of its upstream, or never pushed at all.
  others=$(git -C "$d" for-each-ref --format='%(refname:short)|%(upstream)|%(upstream:track)' refs/heads |
    awk -F'|' -v cur="$branch" '$1 != cur && ($2 == "" || $3 ~ /ahead/) { print $1 }' | paste -sd, -)
  [ -n "$others" ] && extras+=("unpushed branches: ${others//,/, }")

  line="- $name ($branch): $state"
  [ ${#extras[@]} -gt 0 ] && line="$line; $(IFS=';'; echo "${extras[*]}" | sed 's/;/; /g')"
  echo "$line"
  [ "$state" = "in sync" ] && [ ${#extras[@]} = 0 ] || status=1
done
exit $status
