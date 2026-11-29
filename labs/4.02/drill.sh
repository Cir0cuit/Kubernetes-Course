#!/usr/bin/env bash
# drill.sh - time a practice drill and keep a log of your results (module 4.02).
# Usage:
#   drill.sh start <drill-name>        start the clock (name: letters, digits, dashes)
#   drill.sh stop <pass|fail> [note]   stop the clock and log the result
#   drill.sh status                    show the drill that is running
#   drill.sh report                    one line per drill: attempts, passes, best and last time
# Log file: ${DRILL_HOME:-$HOME/.k8s-drills}/log.csv  (columns: date,drill,seconds,result,note)
set -euo pipefail

DIR="${DRILL_HOME:-$HOME/.k8s-drills}"
LOG="$DIR/log.csv"
CUR="$DIR/current"
mkdir -p "$DIR"
[ -f "$LOG" ] || echo "date,drill,seconds,result,note" > "$LOG"

fmt() { printf '%dm%02ds' $(( $1 / 60 )) $(( $1 % 60 )); }

case "${1:-}" in
  start)
    name="${2:?usage: drill.sh start <drill-name>}"
    if ! [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]]; then
      echo "Use only letters, digits, dots and dashes in the drill name." >&2; exit 1
    fi
    if [ -f "$CUR" ]; then
      echo "A drill is already running: $(cut -d' ' -f2 "$CUR"). Stop it first." >&2; exit 1
    fi
    echo "$(date +%s) $name" > "$CUR"
    echo "Started '$name' at $(date +%H:%M:%S). Go!"
    ;;
  stop)
    result="${2:?usage: drill.sh stop <pass|fail> [note]}"
    case "$result" in pass|fail) ;; *) echo "Result must be pass or fail." >&2; exit 1 ;; esac
    [ -f "$CUR" ] || { echo "No drill is running." >&2; exit 1; }
    read -r t0 name < "$CUR"
    secs=$(( $(date +%s) - t0 ))
    note="$(printf '%s' "${3:-}" | tr ',\n' '; ')"
    echo "$(date +%F),$name,$secs,$result,$note" >> "$LOG"
    rm -f "$CUR"
    echo "Logged '$name': $(fmt "$secs"), $result."
    ;;
  status)
    if [ -f "$CUR" ]; then
      read -r t0 name < "$CUR"
      echo "Running: '$name' for $(fmt $(( $(date +%s) - t0 )))."
    else
      echo "No drill is running."
    fi
    ;;
  report)
    awk -F, '
      NR > 1 {
        n[$2]++
        if ($4 == "pass") { p[$2]++; if (!($2 in best) || $3 + 0 < best[$2]) best[$2] = $3 + 0 }
        last[$2] = $3 + 0; lres[$2] = $4; ldate[$2] = $1
      }
      END {
        printf "%-30s %8s %6s %8s %8s %-6s %s\n", "DRILL", "ATTEMPTS", "PASSES", "BEST", "LAST", "RESULT", "DATE"
        for (k in n) {
          b = (k in best) ? sprintf("%dm%02ds", int(best[k] / 60), best[k] % 60) : "-"
          l = sprintf("%dm%02ds", int(last[k] / 60), last[k] % 60)
          printf "%-30s %8d %6d %8s %8s %-6s %s\n", k, n[k], p[k] + 0, b, l, lres[k], ldate[k]
        }
      }' "$LOG" | { IFS= read -r header; echo "$header"; sort; }
    ;;
  *)
    sed -n '2,8p' "$0"; exit 1
    ;;
esac
