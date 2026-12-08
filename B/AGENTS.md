# Phase B · Dokumentation vorbereiten

Ziel: Zustände eines Entwurfs in Storybook festhalten und Abweichungen zwischen Bild und dokumentiertem Zustand an die zuständige Session zurückgeben. Werkzeuge: Storybook mit Storybook MCP (Server `storybook`), Figma MCP (Plugin-Server `plugin:figma:figma`) zum Lesen verlinkter Frames, Herdr (`hc`).

## Rollen

Wer welche Rolle hat, steht im Auftrag oder im Session-Namen.

- **Medien** erzeugt oder korrigiert Bilder aus dem Material im Auftrag. Bei einem Befund ändert sie nur die genannte Stelle und antwortet mit Stelle, altem und neuem Wert.
- **Doku** legt Stories in `storybook/src/` an, eine pro benanntem Zustand, und vergleicht Bild und Story. Einen Befund schickt sie mit `hc send <session> "…"`: Zustand, Stelle im Bild, Ist-Wert, Sollwert aus der Story.

## Regeln

- Prüfe zuerst `./storybook.sh status`. Läuft Storybook nicht, sag es und starte es nur, wenn du die Doku-Rolle hast oder der Auftrag es verlangt (`./storybook.sh vorschau` lässt ein laufendes Storybook stehen; `neustart` nie ungefragt, er beendet es für alle Sessions).
- Schreibe die erwartete Wirkung jeder Story als JSDoc-Kommentar direkt über den Story-Export. Nur den liefert `docs-show-story` aus.
- Neue Komponenten und Stories liegen in `storybook/src/` (`*.stories.jsx`). Bilder importierst du dort aus dem Material im Auftrag.
- Ist ein Figma-Link genannt, liest du Frames mit `get_design_context`, `get_screenshot` und `get_metadata` (vorher `create_session`). In Figma schreibst du in dieser Phase nur, wenn der Auftrag es verlangt. Dev Notes aus Figma übernimmst du wörtlich in den JSDoc-Kommentar der passenden Story und nennst den Node-Link.
- Story, Bild und Befund nennen denselben Stand oder dieselbe Version, damit der Abgleich nachvollziehbar bleibt.
- Neue npm-Pakete nur nach Rückfrage, dann exakt gepinnt, mit Lockfile und `./storybook.sh installieren`.
- Stories im Browser ansehen oder bedienen: Playwright MCP mit `http://host.docker.internal:6006/iframe.html?id=<story-id>&viewMode=story` (der Browser läuft im Container). Fürs Ablegen von Bildern für C den Screenshot-Befehl aus der README verwenden.
- Auf Sessions warten: `hc get <name> --json` abfragen, nicht `hc wait` nach einem Startauftrag per Argument.
