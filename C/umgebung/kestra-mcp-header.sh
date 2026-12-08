#!/bin/sh
# Gibt den Authorization-Header für Kestras MCP-Endpunkt aus (headersHelper in C/.mcp.json).
# Liest die lokale Anmeldung von kestra-starten.sh; nichts davon liegt im Repo.
set -eu
f=${XDG_CACHE_HOME:-"$HOME/.cache"}/${KESTRA_CONTAINER:-kestra-hyperframes}/kestra.netrc
printf '{"Authorization":"Basic %s"}\n' "$(awk '{printf "%s:%s", $4, $6}' "$f" | base64 | tr -d '\n')"
