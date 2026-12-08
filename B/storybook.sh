#!/usr/bin/env bash
# Storybook mit Storybook MCP im Playwright-Container. Stories liegen in storybook/src.
# Aufruf: ./storybook.sh <schritt>   (ohne Schritt: Übersicht)
# Docker-Kontext: OrbStack, falls vorhanden; sonst der aktuelle. DOCKER_CONTEXT setzt einen anderen.
set -euo pipefail
if [ -z "${DOCKER_CONTEXT:-}" ] && docker context inspect orbstack >/dev/null 2>&1; then export DOCKER_CONTEXT=orbstack; fi

B="$(cd "$(dirname "$0")" && pwd)"
SB="$B/storybook"
IMAGE="mcr.microsoft.com/playwright:v1.65.1-noble@sha256:1507cbfc550a63a6b7396791ca4f00df17beb56342d2447b3f106c306f525579"
# Playwright MCP 0.0.86 für .mcp.json (Server „playwright“), einmal vorab geladen, damit der erste MCP-Start nicht am Download hängt
MCP_IMAGE="mcr.microsoft.com/playwright/mcp@sha256:2dfc17e08e8db54678ec965ce9ffb4100be0aa68135774d761bac9035ceb6668"
CONTAINER="${STORYBOOK_CONTAINER:-storybook-vorlage}"
VOLUME="$CONTAINER-node-modules"
PORT="${STORYBOOK_PORT:-6006}"
URL="http://127.0.0.1:$PORT"

mounts() { printf '%s\n' -v "$SB:/sb" -v "$VOLUME:/sb/node_modules" -w /sb -e STORYBOOK_DISABLE_TELEMETRY=1 -e NO_COLOR=1 -e TZ=Europe/Berlin; }
im_container() { local m=(); while IFS= read -r z; do m+=("$z"); done < <(mounts); docker run --rm "${m[@]}" "$IMAGE" "$@"; }
schritt() { printf '\n\033[1m▸ %s\033[0m\n' "$*"; }
stories() { curl -fsS "$URL/index.json" 2>/dev/null | python3 -I -c 'import json,sys; e=json.load(sys.stdin)["entries"]; [print("  Story", k) for k in e] or print("  Noch keine Story in storybook/src")' 2>/dev/null; }
laeuft() { [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null)" = true ] && curl -fsS -o /dev/null "$URL/index.json" 2>/dev/null; }
mcp_bereit() { curl -fsS --max-time 5 -H 'Accept: text/html' "$URL/mcp" 2>/dev/null | grep -q docs-show-story; }

case "${1:-}" in
  installieren)
    schritt "npm ci --ignore-scripts aus dem gepinnten Lockfile in das Volume $VOLUME"
    shasum -a 256 "$SB/package-lock.json"
    docker volume create "$VOLUME" >/dev/null
    im_container npm ci --ignore-scripts --no-audit --no-fund
    schritt "Playwright MCP laden (etwa 1,2 GB, einmalig)"
    docker pull -q "$MCP_IMAGE" >/dev/null && echo "  Playwright MCP 0.0.86 bereit"
    ;;

  vorschau|neustart)
    if [ "$1" = vorschau ] && laeuft; then echo "Storybook läuft bereits: $URL (neu starten: ./storybook.sh neustart)"; stories || true; exit 0; fi
    docker volume inspect "$VOLUME" >/dev/null 2>&1 || { echo "Volume $VOLUME fehlt. Zuerst einmalig: ./storybook.sh installieren"; exit 1; }
    schritt "Storybook mit MCP auf $URL (Container $CONTAINER)"
    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
    m=(); while IFS= read -r z; do m+=("$z"); done < <(mounts)
    docker run -d --init --restart unless-stopped --name "$CONTAINER" -p "127.0.0.1:$PORT:$PORT" "${m[@]}" "$IMAGE" \
      node_modules/.bin/storybook dev --host 0.0.0.0 -p "$PORT" --ci >/dev/null
    for _ in $(seq 1 90); do curl -fsS "$URL/index.json" >/dev/null 2>&1 && break; sleep 1; done
    stories || echo "  Storybook antwortet noch nicht, gleich ./storybook.sh status"
    mcp_bereit && echo "  MCP: $URL/mcp" || echo "  MCP noch nicht erreichbar, gleich ./storybook.sh status"
    echo "  Storybook: $URL"
    ;;

  test)
    schritt "Story-Tests (Play-Funktionen) mit Vitest im Container"
    im_container node_modules/.bin/vitest run --project storybook --passWithNoTests
    ;;

  status)
    docker ps -a --filter "name=^${CONTAINER}$" --format 'Container {{.Names}} · {{.Status}} · {{.Ports}}' | grep . || echo "Container $CONTAINER fehlt"
    curl -fsS -o /dev/null -w "Storybook %{http_code} auf $URL\n" "$URL/index.json" 2>/dev/null || echo "Storybook auf $URL nicht erreichbar"
    mcp_bereit && echo "MCP mit docs-show-story auf $URL/mcp" || echo "MCP nicht erreichbar"
    stories || true
    ;;

  stopp)
    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
    echo "Container $CONTAINER entfernt. Volume $VOLUME und Dateien bleiben."
    ;;

  *)
    cat <<HILFE
Storybook mit Storybook MCP (Port $PORT), Stories aus storybook/src
  einmalig   installieren
  starten    vorschau · neustart · status · test
  beenden    stopp
HILFE
    ;;
esac
