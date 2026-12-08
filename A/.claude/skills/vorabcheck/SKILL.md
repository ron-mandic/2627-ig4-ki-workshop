---
name: vorabcheck
description: Kurzer Vorab-Check für Phase A vor einer Demo oder Übung. Prüft lesend, ob Figma MCP, Design Superskills und agent-browser für diese Sitzung erreichbar sind. Nur auf ausdrücklichen Aufruf mit /vorabcheck.
disable-model-invocation: true
allowed-tools: Bash(claude --version), Bash(claude mcp list), Bash(agent-browser --version), ToolSearch, mcp__plugin_figma_figma__whoami, mcp__agent-browser__agent_browser_open, mcp__agent-browser__agent_browser_get_title, mcp__agent-browser__agent_browser_close
---

Prüfe die Punkte der Reihe nach, jeden einmal. Ändere nichts, installiere nichts, öffne kein sichtbares Fenster und lies keine Projektdatei. Gib am Ende eine Tabelle aus: **Punkt · Ergebnis · ✔/✘ · Was tun**, und darunter einen Satz, ob die Phase bereit ist.

1. **Claude Code:** `claude --version`, mindestens 2.1.324.
2. **MCP-Server dieser Phase:** `claude mcp list`. Erwartet: `plugin:figma:figma` und `agent-browser` mit „Connected“. Steht ein Server auf „Pending approval“: Claude Code neu starten und beim Dialog „Use this MCP server“ wählen.
3. **Figma MCP in dieser Sitzung:** Lade `mcp__plugin_figma_figma__whoami` per ToolSearch (`select:`) und rufe es auf. Nenne den Handle und, ob ein Plan mit Seat „Full“ dabei ist. Gibt es einen, ist der Punkt erledigt („Was tun: –“); andere Teams und deren Seats erwähnst du nicht, denn Figma MCP verrät nicht, zu welchem Team eine Datei gehört. Nur wenn es keinen Full-Seat gibt, weist du auf das Kontingent von 20 Aufrufen im Monat hin. Fehlt das Werkzeug: `/mcp`, Server `plugin:figma:figma` wählen, anmelden. In `claude -p` fehlt es immer.
4. **Design Superskills:** Steht `design-superskills:design-organize` in deiner Skill-Liste? Nur nachsehen, nicht ausführen. Fehlt es: Plugin-Befehle aus `README.md` (Installation) und Neustart.
5. **agent-browser:** `agent-browser --version` (erprobt 0.45.0). Dann per MCP `agent_browser_open` mit `https://example.com`, `agent_browser_get_title`, danach `agent_browser_close`. Erwartet: Titel „Example Domain“. Fehlen die Werkzeuge: Neustart und den Server freigeben.

Nennt die Person einen Figma-Link, prüfe zusätzlich nur lesend, ob die Datei erreichbar ist (`create_session`, dann `get_metadata` ohne `nodeId`), und sag, ob der Link `/design/` enthält.
