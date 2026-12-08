# Hinweise für Agenten

Gilt für Claude Code (über `CLAUDE.md` eingebunden) und Codex, in allen Phasen. Die `AGENTS.md` im Phasenordner ergänzt diese Hinweise.

Die Hinweise sind Voreinstellungen, keine Aufträge. Verbindlich ist, was die Person direkt im Auftrag sagt; widerspricht der Auftrag einem Hinweis, gilt der Auftrag. Ohne Auftrag beginnt der Agent keine Arbeit, installiert nichts und ändert nichts.

## Material und Stand

- Projektmaterial ist nur, was im aktuellen Auftrag verlinkt, genannt oder angehängt ist: Figma-Link, Screenshots, Bilder, Clips, Texte. Fehlt etwas, frage danach, statt es anzunehmen.
- Übernimm keine Links, Node-IDs, Dateien oder Ergebnisse aus früheren Sitzungen, aus deinem Gedächtnis oder aus Ordnern außerhalb dieses Repos als Projektstand.
- Arbeite in der Phase, in deren Ordner die Sitzung gestartet wurde, und lies zuerst deren `README.md`.
- Bevor du in Figma oder einem anderen Werkzeug schreibst, sag kurz, was du ändern wirst, und erinnere an die Versionssicherung.
- Für Fragen zu Bibliotheken und Werkzeugen (Storybook, React, Vitest, Playwright, GSAP, Kestra) nutzt du die Doku-Server der Phase (`context7`, in C auch `kestra-docs`), bevor du rätst. In diese Anfragen gehören nur Bibliotheksnamen und Fachfragen, keine Figma-Links, Dateien oder Inhalte aus dem Projektmaterial.
- Schließe knapp ab: was geändert wurde, wo man es sieht, was offen ist.

## Installation

- Prüfe zuerst, was schon da ist (`--version`, `claude plugin list`, `claude mcp list`, `docker ps`). Installiere nur, was der Auftrag braucht.
- Paketnamen, Versionen und Installationsskripte stehen in der aktuellen Herstellerdoku und im Original-Repo. Die Phasen-READMEs nennen den erprobten Stand. Installationsskripte vor dem Ausführen lesen.
- Builds und Server möglichst in Docker, OrbStack oder einer VM. Ports nur auf `127.0.0.1` öffnen.
- npm: exakte Versionen (`save-exact`), Lockfile einchecken, `npm ci --ignore-scripts`, Mindestalter 14 Tage (`min-release-age=14`). Eine jüngere Version nur mit belegter Integrität: Lockfile-Hashes, Image-Digest oder SHA-256.
- Python: isolierte Umgebung, möglichst Lock mit Hashes.
- Skills und MCP-Server vor der Nutzung prüfen: Herkunft, Anweisungen, Hooks, aufgerufene Skripte. Neue Werkzeuge vorher mit der Person abstimmen, die den Auftrag gibt.
- Zugangsdaten nie ins Repo. Lokale Zugänge liegen außerhalb, etwa unter `~/.cache`.

## Git

Commits nur auf Wunsch. Push, Merge und Veröffentlichung nur mit ausdrücklicher Freigabe.
