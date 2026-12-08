#!/bin/sh
# Startet einen Kestra-Lauf mit optionalen Inputs und wartet auf das Ergebnis.
# Aufruf: umgebung/lauf-starten.sh <namespace> <flow-id> [input=wert ...]
# Beispiel: umgebung/lauf-starten.sh projekt film standzeit=4.0
set -eu
if [ $# -lt 2 ]; then printf 'Aufruf: %s <namespace> <flow-id> [input=wert ...]\n' "$0" >&2; exit 2; fi
namespace=$1
id=$2
shift 2
instance=${KESTRA_CONTAINER:-kestra-hyperframes}
port=${KESTRA_PORT:-8080}
credentials=${XDG_CACHE_HOME:-"$HOME/.cache"}/$instance/kestra.netrc
api="http://127.0.0.1:$port/api/v1/main"
json() { python3 -I -c "import json,sys; d=json.load(sys.stdin); print($1)"; }

anzahl=$#
for input in "$@"; do set -- "$@" -F "$input"; done
shift "$anzahl"

beginn=$(date +%s)
lauf=$(curl -fsS --max-time 25 --netrc-file "$credentials" -X POST "$api/executions/$namespace/$id" "$@" | json 'd["id"]')
printf 'Lauf %s · http://127.0.0.1:%s/ui/main/executions/%s/%s/%s/overview\n' "$lauf" "$port" "$namespace" "$id" "$lauf"
state=CREATED
for attempt in $(seq 1 600); do
  state=$(curl -fsS --max-time 5 --netrc-file "$credentials" "$api/executions/$lauf" 2>/dev/null | json 'd["state"]["current"]' 2>/dev/null) || { sleep 1; continue; }
  case "$state" in
    SUCCESS|FAILED|KILLED|WARNING|CANCELLED) break ;;
  esac
  sleep 1
done
printf 'Status %s nach %s s\n' "$state" "$(( $(date +%s) - beginn ))"
[ "$state" = SUCCESS ]
