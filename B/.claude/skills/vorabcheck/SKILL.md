---
name: vorabcheck
description: Kurzer Vorab-Check für Phase B vor einer Demo oder Übung. Prüft lesend, ob Storybook läuft und ob Storybook MCP, Playwright MCP, Context7, Figma MCP und Herdr erreichbar sind. Nur auf ausdrücklichen Aufruf mit /vorabcheck.
disable-model-invocation: true
allowed-tools: Bash(claude --version), Bash(claude mcp list), Bash(docker context show), Bash(docker ps *), Bash(./storybook.sh status), Bash(hc --version), Bash(hc ls), ToolSearch, mcp__storybook__docs-list, mcp__playwright__browser_navigate, mcp__playwright__browser_snapshot, mcp__context7__resolve-library-id, mcp__plugin_figma_figma__whoami
---

Prüfe die Punkte der Reihe nach, jeden einmal. Ändere nichts, starte nichts neu, installiere nichts. Gib am Ende eine Tabelle aus: **Punkt · Ergebnis · ✔/✘ · Was tun**, und darunter einen Satz, ob die Phase bereit ist.

1. **Docker:** `docker context show` ergibt `orbstack`; `docker ps --filter name=storybook-vorlage` zeigt den Container. Läuft er nicht: `./storybook.sh vorschau` vorschlagen (nur nach Zustimmung ausführen).
2. **Storybook:** `./storybook.sh status` meldet „Storybook 200“ und „MCP mit docs-show-story“.
3. **MCP-Server dieser Phase:** `claude mcp list`. Erwartet „Connected“ für `storybook`, `context7`, `playwright` und `plugin:figma:figma`. Bei „Pending approval“: Claude Code neu starten und „Use this MCP server“ wählen.
4. **Storybook MCP:** Werkzeug `docs-list` aufrufen; nenne die Zahl der dokumentierten Komponenten (0 ist bei einer leeren Vorlage richtig).
5. **Playwright MCP:** `browser_navigate` auf `http://host.docker.internal:6006/`, dann `browser_snapshot`. Erwartet: Storybook-Oberfläche mit Seitenleiste.
6. **Context7:** `resolve-library-id` mit „storybook“; nenne die erste ID.
7. **Figma MCP:** `whoami` per ToolSearch laden und aufrufen (fehlt in `claude -p` immer).
8. **Herdr:** `hc --version` (erprobt 0.1.23) und `hc ls`; nenne laufende Sessions.
