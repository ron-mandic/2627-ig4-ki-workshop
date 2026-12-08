---
name: vorabcheck
description: Kurzer Vorab-Check für Phase C vor einer Demo oder Übung. Prüft lesend, ob Kestra mit HyperFrames läuft und ob Kestra MCP, Kestra-Doku, Context7 und Playwright MCP erreichbar sind. Nur auf ausdrücklichen Aufruf mit /vorabcheck.
disable-model-invocation: true
allowed-tools: Bash(claude --version), Bash(claude mcp list), Bash(docker context show), Bash(docker ps *), Bash(docker exec kestra-hyperframes hyperframes --version), Bash(curl -s -o /dev/null -w * http://127.0.0.1:8080/*), ToolSearch, mcp__kestra-docs__task_schema, mcp__context7__resolve-library-id, mcp__playwright__browser_navigate, mcp__playwright__browser_snapshot
---

Prüfe die Punkte der Reihe nach, jeden einmal. Ändere nichts, starte nichts, installiere nichts, und gib keine Zugangsdaten aus. Gib am Ende eine Tabelle aus: **Punkt · Ergebnis · ✔/✘ · Was tun**, und darunter einen Satz, ob die Phase bereit ist.

1. **Docker:** `docker context show` ergibt `orbstack`; `docker ps --filter name=kestra-hyperframes` zeigt den Container. Läuft er nicht: `umgebung/kestra-starten.sh` vorschlagen (nur nach Zustimmung; fehlt das Image, dauert der erste Bau etwa 3 Minuten).
2. **Kestra-Oberfläche:** `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/ui/` ergibt 200.
3. **HyperFrames:** `docker exec kestra-hyperframes hyperframes --version` (erprobt 0.9.86).
4. **MCP-Server dieser Phase:** `claude mcp list`. Erwartet „Connected“ für `kestra`, `kestra-docs`, `context7` und `playwright`. Bei „Pending approval“: Claude Code neu starten und „Use this MCP server“ wählen. Werkzeuge von `kestra` gibt es erst, wenn ein Flow einen `McpToolTrigger` hat; nenne ihre Zahl (0 ist bei einer leeren Vorlage richtig).
5. **Kestra-Doku:** `task_schema` mit `cls: io.kestra.plugin.core.flow.WorkingDirectory`; nenne zwei Eigenschaften aus dem Schema.
6. **Context7:** `resolve-library-id` mit „gsap“; nenne die erste ID.
7. **Playwright MCP:** `browser_navigate` auf `http://host.docker.internal:8080/ui/login`, dann `browser_snapshot`. Erwartet: Anmeldeseite von Kestra (nicht anmelden). Läuft auch Storybook aus B, zusätzlich `http://host.docker.internal:6006/`.
