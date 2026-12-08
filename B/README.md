# B · Dokumentation vorbereiten

> Zustände benennen, einen Befund an die zuständige Session zurückgeben und einen Ablauf am gleichen Stand wiederholen.

Zwei Claude-Code-Sessions arbeiten parallel in **Herdr**: Eine erzeugt oder korrigiert den Bild- oder Medienstand, die andere hält den Zustand in **Storybook** fest und liest die Stories über **Storybook MCP**. Findet die Doku-Session eine Abweichung, gibt sie einen markierten Befund an die Medien-Session zurück. Ausgangsmaterial kann ein Screen, eine Skizze, ein Foto oder ein Render sein. Eine Story kann auch eine Eigenschaft oder einen Ablauf eines physischen Entwurfs als digitales Modell zeigen.

## Du brauchst

- **Claude Code** mit Abo (Pro, Max) oder Team-Zugang.
- **OrbStack** (siehe Wurzel-README). Storybook läuft im Playwright-Container, Node.js auf dem Rechner ist dafür nicht nötig.
- **Herdr Core** (`hc`) für die beiden Sessions. Die [Herdr-App](https://herdr.dev/tui/docs/install/) ist optional, um zuzusehen.
- **Figma** (optional), wenn die Doku von einem Figma-Link ausgeht: Die Sessions lesen Frames, Dev Notes und Abmessungen über das Figma-Plugin.

## Installation

```sh
# Herdr Core 0.1.23: Skript laden, ansehen, mit fester Version ausführen (prüft die SHA-256 selbst)
curl -fsSLo /tmp/hc-install.sh https://releases.herdr.dev/core/install.sh
less /tmp/hc-install.sh
HC_VERSION=0.1.23 sh /tmp/hc-install.sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && export PATH="$HOME/.local/bin:$PATH"
hc --version

# Figma-Plugin für diesen Ordner (optional, nur lesend genutzt)
cd B
claude plugin install figma@claude-plugins-official --scope project

# Storybook im Container: einmal installieren, dann starten
./storybook.sh installieren      # npm ci aus dem Lockfile (212 Pakete) und Playwright MCP (1,2 GB, einmalig)
./storybook.sh vorschau          # http://127.0.0.1:6006, MCP unter /mcp; läuft es schon, bleibt es stehen
./storybook.sh status
```

Erprobter Stand: Storybook 10.6.8 mit `@storybook/addon-mcp` und `@storybook/addon-vitest`, React 19.2.0, Vitest 4.1.12, Playwright-Image `v1.65.1-noble` per Digest (Node 26.13.1, npm 11.20.0). Die Versionen stehen exakt in [storybook/package.json](storybook/package.json) und im Lockfile; `.npmrc` verlangt exakte Versionen und 14 Tage Mindestalter. `python3 -I werkzeug/alterscheck.py storybook` prüft das Alter der direkten Pakete.

Beim ersten `claude` in diesem Ordner fragt Claude Code nach dem MCP-Server `storybook` aus [.mcp.json](.mcp.json). Zustimmen; Storybook muss dafür laufen. Dasselbe gilt für `context7` (Doku zu Storybook, React, Vitest) und `playwright` (ein Browser im Container, der Stories öffnet, bedient und fotografiert). `/mcp` zeigt danach `storybook`, `context7`, `playwright` und, nach der Figma-Anmeldung, `plugin:figma:figma`.

## Zwei Sessions starten

**Vor dem ersten Mal:** einmal `claude` in diesem Ordner von Hand starten, dem Ordner vertrauen und beim MCP-Server `storybook` „Use this MCP server“ wählen. Sonst wartet jede neue Session auf diese Dialoge: `hc get <name> --json` zeigt `status.state` = `blocked`, und `hc send` verweigert dann das Tippen (mit `--force` würde es den Dialog beantworten).

```sh
hc run --bg --name medien --cwd . -- claude
hc run --bg --name doku --cwd . -- claude
hc attach medien                  # übernehmen, Ctrl+\ löst wieder
hc send doku "Hier ist mein Screen: … Lege für den Zustand „…“ eine Story an und prüfe das Bild der Medien-Session dagegen."
hc send --wait --if idle medien "…"  # nur senden, wenn medien gerade frei ist, und auf die Antwort warten
hc ls                             # Status beider Sessions
```

Per `hc run` gestartete Terminals liegen in keinem Fenster der Herdr-App. Sichtbar werden sie mit `hc attach` (oder `--observe` nur zum Zusehen).

## Beispielaufträge

> **an doku:** Hier ist mein Screen-Export: … Dokumentiere die Zustände „Bereit“, „Aktiv“ und „Fehler“ als Stories mit einem Satz zur erwarteten Wirkung. Vergleiche danach das Bild der Medien-Session mit der Story „Aktiv“ und gib eine Abweichung als Befund mit Stelle und Sollwert an die Session `medien` zurück.

> **an medien:** Hier ist meine Skizze: … Erzeuge daraus ein Displaybild pro Zustand und korrigiere nur die Stelle, die dir ein Befund nennt.

## Für C bereitstellen

Eine Story als Standbild, aufgenommen im Storybook-Container in voller HD-Größe:

```sh
mkdir -p storybook/aufnahmen
docker exec storybook-vorlage node_modules/.bin/playwright screenshot --viewport-size "1920,1080" \
  --wait-for-selector "#storybook-root > *" \
  "http://127.0.0.1:6006/iframe.html?id=<story-id>&viewMode=story" /sb/aufnahmen/<story-id>.png
```

Das Bild liegt danach in `storybook/aufnahmen/`. Für C kopierst du es nach `C/projekt/eingaben/`; C kann Stories auch selbst aus einem Kestra-Flow aufnehmen. Die Story-IDs stehen in `http://127.0.0.1:6006/index.json`, die erwartete Wirkung (JSDoc) im Manifest `http://127.0.0.1:6006/manifests/components.json` – brauchbar als Bildunterschrift.

## Doku und Browser für die Sessions

- **Context7** liefert aktuelle Doku zu den Paketen dieses Projekts: erst `resolve-library-id` (etwa „storybook“), dann `query-docs` mit der Frage. Ohne Konto gilt ein knapperes Kontingent; ein kostenloser Schlüssel von [context7.com](https://context7.com) kommt bei Bedarf als Header `CONTEXT7_API_KEY` in die `.mcp.json`.
- **Playwright MCP** öffnet Stories in einem Browser im Container. Von dort ist Storybook unter `http://host.docker.internal:6006` erreichbar, nicht unter `127.0.0.1`. Gut für Sichtprüfungen: „Öffne die Story `<story-id>` und vergleiche sie mit dem Bild der Session medien.“

## Stolpersteine

- `docs-show-story` liefert nur Code-Snippet und den **JSDoc-Kommentar über der Story**. `parameters.docs.description` kommt nicht an. Die erwartete Wirkung deshalb als JSDoc schreiben.
- Eine Prüfung von `/mcp` hängt ohne `Accept: text/html`, weil ein Stream aufgeht: `curl --max-time 5 -H 'Accept: text/html' http://127.0.0.1:6006/mcp`.
- `hc wait` kehrt sofort zurück, wenn der Startauftrag als Argument übergeben wurde. Stattdessen `hc get <name> --json` abfragen, bis `turn` steigt und `status.state` nicht mehr `working` ist.
- Die Storybook-Oberfläche zeigt in jedem frischen Browserprofil „Get started“ und einen Hinweis auf Storybook 11. Vor dem Zeigen schließen.
- Im Container-Log steht `Change detection unavailable: not a git repository`. Das ist harmlos.
- Nicht-interaktiv (`claude -p`) fehlen die Werkzeuge des Figma-Plugins; Storybook MCP funktioniert dort. Figma-Arbeit deshalb in interaktiven Sessions.
- Port oder Containername geändert (`STORYBOOK_PORT`, `STORYBOOK_CONTAINER`)? Dann auch die Adresse in [.mcp.json](.mcp.json) anpassen.
- Autodocs-Seiten und MDX-Doku brauchen `@storybook/addon-docs`, das hier nicht installiert ist. Die Doku entsteht deshalb als JSDoc an Komponenten und Stories; neue Pakete nur gepinnt und nach Rückfrage.
- Notizen von Kind-Sessions an die startende Session kommen nur an, wenn die Sessions aus einem `hc`-Terminal heraus gestartet werden; `--no-notify` schaltet sie ab. `hc send --if idle <name> "…"` schickt nur, wenn die Session gerade nichts tut.
- Freigaben wie „nicht wieder fragen“ landen in `.claude/settings.local.json` an der Repo-Wurzel und gelten dann für alle Phasen.
