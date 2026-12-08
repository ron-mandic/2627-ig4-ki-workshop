# C · Motion und Medien ausgeben

> Aus vorbereiteten Bildern und Clips in einem wiederholbaren Ablauf einen bearbeitbaren Film erzeugen.

Ein **Kestra**-Flow liest deine Eingaben (etwa ein Standbild und einen kurzen Clip) und ruft **HyperFrames** auf. HyperFrames rendert eine HTML-Komposition zu MP4. Die Komposition bleibt editierbar, der Flow wiederholbar: Ein zweiter Lauf mit einem geänderten Parameter, etwa der Standzeit eines Shots, zeigt den Unterschied im Film.

## Du brauchst

- **Claude Code** mit Abo (Pro, Max) oder Team-Zugang.
- **OrbStack** (siehe Wurzel-README). Kestra, HyperFrames, Headless-Chrome und FFmpeg laufen zusammen in einem Container für arm64 und amd64 (beide gebaut). Docker Desktop, auch unter Windows mit WSL, sollte gehen, ist aber nicht geprüft. Node.js auf dem Rechner ist nicht nötig.

## Installation

```sh
cd C
umgebung/kestra-starten.sh       # baut beim ersten Mal das Image (etwa 3 Minuten, braucht Netz) und startet Kestra
```

Danach läuft Kestra unter http://127.0.0.1:8080. Beim ersten `claude` in diesem Ordner fragt Claude Code, ob du dem Ordner vertraust, und danach nach dem MCP-Server `kestra` aus [.mcp.json](.mcp.json); beides bestätigen. Den Header mit der Anmeldung liefert [umgebung/kestra-mcp-header.sh](umgebung/kestra-mcp-header.sh) aus der lokalen netrc. Dazu kommen zwei Doku-Server ohne Anmeldung: `kestra-docs` (Task-Schemas, Blueprints, Flow-Prüfung mit `validate_flow`) und `context7` (Doku zu Bibliotheken wie GSAP oder Playwright). Dazu `playwright`, ein Browser im Container: Der Agent sieht sich damit Stories aus B an, bevor er sie aufnimmt (`http://host.docker.internal:6006/iframe.html?id=<story-id>&viewMode=story`). Das Image lädt `kestra-starten.sh` beim ersten Mal mit (etwa 1,2 GB, mit B geteilt). Die Anmeldung steht in `~/.cache/kestra-hyperframes/kestra.netrc` (`login`, `password`). Port, Containername und Benutzer lassen sich per `KESTRA_PORT`, `KESTRA_CONTAINER` und `KESTRA_USER` ändern; der Benutzer gilt nur, bevor die netrc existiert, und ein anderer Port gehört auch in [.mcp.json](.mcp.json). Rendern braucht kein Netz.

Erprobter Stand ([Dockerfile](umgebung/Dockerfile)); Kestra per Digest, Node.js und FFmpeg per SHA-256, npm-Pakete per Lockfile festgelegt, apt-Pakete und der Headless-Chrome-Download von Playwright nicht: Kestra `v2.0.15-slim` (UI 2.0), HyperFrames 0.9.86 mit playwright-core 1.61.1 (chrome-headless-shell 149), Node.js 22.23.5, FFmpeg 8.0.1. `python3 -I umgebung/hyperframes/alter-pruefen.py umgebung/hyperframes/package-lock.json /tmp/alter.json` prüft das Alter aller Pakete im Lockfile.

## Ordner

| Ordner | Im Container | Inhalt |
| --- | --- | --- |
| `projekt/` | `/projekt`, nur lesend | Deine Eingaben, Kompositionen und Flows |
| `ausgaben/` | `/ausgabe` | Filme der Läufe, nicht versioniert |

## Flows und Läufe

```sh
umgebung/kestra-starten.sh projekt/flows/film.yml           # Flow hochladen oder aktualisieren
umgebung/lauf-starten.sh <namespace> <flow-id> standzeit=4.0 # Lauf mit Input starten und abwarten

# HyperFrames direkt, ohne Kestra (Komposition anlegen, prüfen, Probe rendern)
docker run --rm --entrypoint "" -v "$PWD/projekt:/projekt" -w /projekt kestra-hyperframes:0.9.86 \
  hyperframes init film --example blank --non-interactive --skip-skills
```

Bausteine, die ohne Zusatz-Plugins in Kestra vorhanden sind: `io.kestra.plugin.core.flow.WorkingDirectory` (Tasks teilen ein Verzeichnis), `io.kestra.plugin.scripts.shell.Commands` mit `taskRunner: io.kestra.plugin.core.runner.Process` (läuft im selben Container, `hyperframes` und `ffmpeg` sind im Pfad) und `io.kestra.plugin.core.execution.Labels`. Eine Logzeile `::{"outputs":{"schluessel":wert}}::` macht Werte als `{{ outputs.<task>.vars.<schluessel> }}` verfügbar. HyperFrames: `hyperframes render <ordner> --output film.mp4 --fps 30 --strict`, `hyperframes timeline <ordner> --json`, `hyperframes timeline apply <json> --dir <ordner>`, `hyperframes lint` und `hyperframes docs`.

## Flows als Werkzeuge für Agenten (MCP)

Kestra 2.0 stellt Flows als MCP-Werkzeuge bereit: Jeder Flow mit einem `McpToolTrigger` erscheint im Server `kestra` als Werkzeug, seine Inputs werden zu Parametern, seine Outputs zur Antwort. Läufe tragen das Label `system.from: mcp`.

```yaml
triggers:
  - id: als_werkzeug
    type: io.kestra.plugin.core.trigger.McpToolTrigger
    toolName: film
    title: Film rendern
    toolDescription: Rendert den Film mit der angegebenen Standzeit für den ersten Shot.
```

Beim **Schreiben** helfen die Doku-Werkzeuge: `task_schema` zeigt alle Eigenschaften eines Task-Typs, `search_blueprints` fertige Beispielflows, `validate_flow` prüft die YAML-Datei vor dem Hochladen. Sie beschreiben die neueste Kestra-Version; `search_docs` nimmt `version: "2.0"`, und im Zweifel gilt das Schema der eigenen Instanz unter `http://127.0.0.1:8080/api/v1/plugins/<Task-Typ>`.

So kann Claude in C (oder in jeder Sitzung, die den Server einträgt) einen Lauf direkt auslösen: „Render den Film mit 4 s Standzeit.“ **Flows schreiben** kann der Agent über MCP in 2.0 nicht; er legt die YAML-Datei an und lädt sie mit `umgebung/kestra-starten.sh` hoch. Der Plattform-MCP-Server mit Werkzeugen zum Erstellen, Prüfen und Wiederholen von Flows kommt erst mit Kestra 2.1.

## Stories aus B aufnehmen

Unter OrbStack erreicht der Kestra-Container das Storybook aus B unter `http://host.docker.internal:6006`, auch wenn der Port nur auf 127.0.0.1 freigegeben ist. Ein Task mit `playwright-core` aus dem Image nimmt eine Story auf:

```js
import { createRequire } from "node:module";
const { chromium } = createRequire("/opt/hyperframes/package.json")("playwright-core");
const browser = await chromium.launch({ executablePath: "/usr/local/bin/chrome-headless-shell" });
const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
await page.goto("http://host.docker.internal:6006/iframe.html?id=<story-id>&viewMode=story");
await page.waitForSelector("#storybook-root > *");
await page.locator("#storybook-root").screenshot({ path: "shot.png" });
await browser.close();
```

`hyperframes capture` lehnt lokale Adressen ab und eignet sich dafür nicht. Die Story-IDs stehen in `http://127.0.0.1:6006/index.json`.

## Beispielaufträge

> Hier sind mein Standbild `projekt/eingaben/standbild.png` und mein Clip `projekt/eingaben/clip.mp4`. Bau eine HyperFrames-Komposition: erst das Standbild 2 s, dann der Clip. Dazu einen Kestra-Flow mit der Standzeit als Input. Lade ihn hoch und starte einen Lauf.

> Starte denselben Flow noch einmal mit 4 s Standzeit und zeig mir, wo sich die beiden Filme unterscheiden.

> Nimm aus dem laufenden Storybook die Stories `<story-id-1>` und `<story-id-2>` auf, setz sie in einen Geräterahmen mit langsamer Kamerafahrt und mach den Flow als MCP-Werkzeug verfügbar.

## Stolpersteine

- **Eingaben:** Clips als H.264, ideal 16:9, mindestens so lang wie der Shot in der Komposition. Für ein Bild im anderen Format `object-fit: contain` mit der Randfarbe des Bildes als Hintergrund.
- **Schriften** ins Projekt legen und per `@font-face` einbinden. Sonst lädt HyperFrames sie von Google Fonts nach, das ist langsamer und braucht Netz. GSAP per CDN-URL funktioniert auch offline, HyperFrames bringt eine Kopie mit.
- **Shots flach halten:** Ein Bild in einem getimten Abschnitt wird selbst zum Clip mit 3 s Dauer. `hyperframes lint` meldet das.
- **`timeline apply`** erwartet Werte als Strings (`"duration":"4"`). Vor einem Clip mit relativem `data-start` braucht `trim` `"overwrite":true`.
- **Logs:** HyperFrames schreibt Fortschritt auf stderr, Kestra zeigt das als ERROR. In Flows `2>&1` anhängen.
- **Kestra 2.0:** Nach *Execute* springt die Oberfläche in die Gantt-Ansicht mit gekürzten Tasknamen. Der Graph liegt unter *Overview*; die vierte Schaltfläche unten links stellt ihn senkrecht, aber nur bis zum Neuladen.
- Gleiche Eingaben ergeben bytegleiche Filme. Für einen Vergleich also nur den einen Parameter ändern.
- **HyperFrames-Skills** für Claude Code gibt es als Plugin `hyperframes@hyperframes`. Sie rufen die CLI aber auf dem Rechner per `npx` auf, und aktuelle Fassungen verlangen HyperFrames ab 0.10.17. Hier läuft die CLI deshalb nur im Container; die Skills sind nicht eingerichtet. Wer sie will, pinnt sie wie in A auf den Tag `v0.9.86` und hält die CLI-Aufrufe im Container.
