# Phase A · Material ordnen

Ziel: Material in einem Figma-Board sortieren und ergänzen, das im Auftrag verlinkt ist. Werkzeuge: Figma-Plugin (`plugin:figma:figma`), Design Superskills, agent-browser.

## Ablauf

1. **Link übernehmen.** Er muss `/design/` enthalten; `node-id` aus der URL mit `:` statt `-` verwenden. Ohne Link oder mit FigJam-Link (`/board/`) nachfragen.
2. **Erst lesen.** `create_session`, dann `get_metadata` gezielt für die verlinkte Sektion oder Seite. Kurz sagen, welche Elemente du einbeziehst, welche Gruppen du erkennst und was du ändern willst. Bei mehrdeutigem Auftrag auf Bestätigung warten.
3. **Vor dem ersten Schreibzugriff** an die Versionssicherung erinnern (*File → Save to Version History*, ⌥⌘S). Die API kann das nicht.
4. **Rahmen schaffen, falls nötig.** `design-organize` arbeitet nur in einer Sektion oder einem Frame, nicht auf einer rohen Seite. Liegt alles lose auf dem Canvas, schlage zuerst dunkle Sektionen vor (etwa Screens, Moodboard, Wireframes) und eine Umbenennung nach `Gruppe > Name` (Paare: `Seite > Desktop`, `Seite > Mobile`). Zeig die Tabelle, setze sie nach Bestätigung mit `use_figma` um (Skills `figma:figma-use` und `figma:figma-generate-design`) und behalte relative Positionen bei.
5. **Ordnen** mit `design-superskills:design-organize`, je Sektion. Website-Screenshots mit `design-superskills:design-research` und agent-browser, Quelle (URL, Datum) an jedes Bild. Notizen mit `design-superskills:design-annotations`.
6. **Nach Schreibschritten** mit `get_screenshot` prüfen, sparsam: Starter-, View- und Collab-Seats haben nur 20 MCP-Aufrufe im Monat.
7. **Abschluss:** Link auf die geänderte Sektion, was wohin kam, welche Zuordnungen offen sind.

## Werkzeuge

- Das Plugin stellt die Figma-Werkzeuge als `mcp__plugin_figma_figma__*` bereit. Verlangt ein Skill `mcp__figma__use_figma`, nimm `mcp__plugin_figma_figma__use_figma`. Kein `claude mcp add`.
- Vor `use_figma` den Skill `figma:figma-use` laden.
- Für große Bilder `download_assets` mit `defaultScale` 2 statt `get_screenshot`; URLs sofort speichern.

## Grenzen

- Nur die verlinkte Datei und Sektion ändern. Lose Fotos, Skizzen, Farbflächen und einzelne UI-Bausteine bleiben liegen, wenn der Auftrag nichts anderes sagt.
- Bei mehreren plausiblen Zuordnungen nicht raten: offen lassen und nachfragen.
- `agent-browser --headed` öffnet ein sichtbares Fenster. Nur nach Rückfrage verwenden, etwa wenn eine Seite den Browser ohne Fenster blockt.
- `design-research` schreibt ohne eigene Rückfrage in die Datei. Nenne vorher Zielsektion und Anzahl der Bilder und warte auf Bestätigung.
- Lokale Galerien (`python3 -m http.server`, `open`) und `gh issue create` aus `dev-handoff` nur, wenn der Auftrag es verlangt; sonst Markdown unter `dev-handoff-issues/`.
- Lokale Ergebnisse der Skills (`screenshots/`, `research/`, `first-drafts/`, `dev-handoff-issues/`) entstehen in `A/` und sind Arbeitsstand dieses Auftrags, kein Vorlagenmaterial.
