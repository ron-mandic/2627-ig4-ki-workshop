#!/bin/sh
# Startet Kestra mit HyperFrames (baut das Image beim ersten Mal) und lädt optional Flows hoch.
# Aufruf: umgebung/kestra-starten.sh [flow.yml ...]
# Der Container sieht C/projekt unter /projekt (nur lesend) und schreibt nach C/ausgaben unter /ausgabe.
# Zugang und Datenbank liegen außerhalb des Repos. Port nur auf 127.0.0.1.
# Docker-Kontext: OrbStack, falls vorhanden; sonst der aktuelle. DOCKER_CONTEXT setzt einen anderen.
set -eu
umask 077
if [ -z "${DOCKER_CONTEXT:-}" ] && docker context inspect orbstack >/dev/null 2>&1; then export DOCKER_CONTEXT=orbstack; fi
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
phase=$(CDPATH= cd -- "$here/.." && pwd)
instance=${KESTRA_CONTAINER:-kestra-hyperframes}
image=${KESTRA_IMAGE:-kestra-hyperframes:0.9.86}
port=${KESTRA_PORT:-8080}
cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/$instance
credentials="$cache/kestra.netrc"
mkdir -p "$cache" "$phase/projekt" "$phase/ausgaben"

if ! docker image inspect "$image" >/dev/null 2>&1; then
  printf 'Baue %s (einmalig, etwa 3 Minuten, braucht Netz) …\n' "$image"
  docker build -t "$image" "$here"
fi
# Playwright MCP für C/.mcp.json, einmal vorab geladen (etwa 1,2 GB, mit B geteilt)
mcp_image=mcr.microsoft.com/playwright/mcp@sha256:2dfc17e08e8db54678ec965ce9ffb4100be0aa68135774d761bac9035ceb6668
if ! docker image inspect "$mcp_image" >/dev/null 2>&1; then
  printf 'Lade Playwright MCP (einmalig, etwa 1,2 GB) …\n'
  docker pull -q "$mcp_image" >/dev/null
fi
if [ ! -f "$credentials" ]; then
  printf 'machine 127.0.0.1 login %s password %s\n' "${KESTRA_USER:-kestra@example.com}" "Kestra-$(openssl rand -hex 18)-aA7" > "$credentials"
fi
if ! docker container inspect "$instance" >/dev/null 2>&1; then
  docker run --rm --user 0 --entrypoint /bin/sh \
    --mount "type=volume,source=$instance-db,target=/app/data" \
    --mount "type=volume,source=$instance-storage,target=/app/storage" \
    "$image" -c 'chown 1000:1000 /app/data /app/storage'
  login=$(awk '{print $4}' "$credentials")
  password=$(awk '{print $6}' "$credentials")
  KESTRA_CONFIGURATION="kestra:
  tutorial-flows:
    enabled: false
  server:
    basic-auth:
      username: $login
      password: $password" \
  docker run -d --restart unless-stopped --name "$instance" -p "127.0.0.1:$port:8080" \
    --mount "type=bind,source=$phase/projekt,target=/projekt,readonly" \
    --mount "type=bind,source=$phase/ausgaben,target=/ausgabe" \
    --mount "type=volume,source=$instance-db,target=/app/data" \
    --mount "type=volume,source=$instance-storage,target=/app/storage" \
    -e KESTRA_CONFIGURATION "$image" server local >/dev/null
elif [ "$(docker inspect -f '{{.State.Running}}' "$instance")" != true ]; then
  docker start "$instance" >/dev/null
fi

api="http://127.0.0.1:$port/api/v1/main"
for attempt in $(seq 1 90); do
  if curl -fsS --netrc-file "$credentials" "$api/flows/search?size=1" >/dev/null 2>&1; then
    break
  fi
  if [ "$attempt" -eq 90 ]; then printf 'Kestra ist noch nicht erreichbar.\n' >&2; exit 1; fi
  if [ "$(docker inspect -f '{{.State.Running}}' "$instance")" != true ]; then docker logs --tail 35 "$instance" >&2; exit 1; fi
  sleep 1
done

wert() { sed -n "s/^$1:[[:space:]]*//p" "$2" | head -1 | tr -d "\"'\r"; }
for flow in "$@"; do
  namespace=$(wert namespace "$flow")
  id=$(wert id "$flow")
  if [ -z "$namespace" ] || [ -z "$id" ]; then printf '%s: id oder namespace fehlt\n' "$flow" >&2; exit 1; fi
  endpoint="$api/flows/$namespace/$id"
  method=PUT
  if ! curl -fsS --netrc-file "$credentials" "$endpoint" >/dev/null 2>&1; then
    endpoint="$api/flows"
    method=POST
  fi
  curl -fsS --netrc-file "$credentials" -X "$method" -H 'Content-Type: application/x-yaml' \
    --data-binary "@$flow" "$endpoint" >/dev/null
  printf 'Flow %s.%s · http://127.0.0.1:%s/ui/main/flows/edit/%s/%s/overview\n' "$namespace" "$id" "$port" "$namespace" "$id"
done
printf 'Kestra · http://127.0.0.1:%s · Zugang in %s\n' "$port" "$credentials"
