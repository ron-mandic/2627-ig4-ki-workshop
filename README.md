# IG4-Workshop · Komplexe Workflows

Vorlage für drei Agenten-Workflows an deinem eigenen Entwurfsmaterial: **ordnen** (A), **dokumentieren** (B), **als Film ausgeben** (C). Du brauchst Claude Code und deine Figma-Datei; jede Phase bringt ihre Einstellungen mit, und Claude sagt dir auf Nachfrage, was noch fehlt.

| Phase | Ordner | Auf der Website | Werkzeuge |
| --- | --- | --- | --- |
| A · Material ordnen | [A/](A/README.md) | [#material-ordnen](https://ig4.aid-lab.hfg-gmuend.de/#material-ordnen) | Figma MCP, Design Superskills, agent-browser |
| B · Dokumentation vorbereiten | [B/](B/README.md) | [#dokumentation-vorbereiten](https://ig4.aid-lab.hfg-gmuend.de/#dokumentation-vorbereiten) | Herdr, Storybook mit Storybook MCP, Figma MCP, Playwright MCP, Context7 |
| C · Motion und Medien ausgeben | [C/](C/README.md) | [#motion-und-medien-ausgeben](https://ig4.aid-lab.hfg-gmuend.de/#motion-und-medien-ausgeben) | Kestra mit Flows als MCP-Werkzeugen, Kestra-Doku-MCP, Context7, Playwright MCP, HyperFrames |

Jede Phase funktioniert auch für sich. Für den Einstieg reicht Phase A.

## 1 · Projekt holen

- **Ohne Git:** oben auf dieser Seite **Code → Download ZIP**, entpacken, zum Beispiel nach `Dokumente/ig4-ki-workshop`.
- **Mit GitHub-Konto:** **Use this template → Create a new repository**, dann dein neues Repo klonen.
- **Mit Git:** `git clone https://github.com/ron-mandic/2627-ig4-ki-workshop.git`

## 2 · Programme installieren

Vorausgesetzt wird **Claude Code** mit Abo (Pro, Max) oder Team-Zugang, Version 2.1.324 oder neuer: `claude --version`, sonst `claude update` ([Doku](https://code.claude.com/docs)).

| Programm | Für | So kommst du dran |
| --- | --- | --- |
| Figma-Konto, am besten mit Education-Plan | A, B | [figma.com/education](https://www.figma.com/education/), für Studierende kostenlos. Mit dem Starter-Plan sind nur 20 MCP-Aufrufe im Monat möglich, mit Education 200 am Tag. Die [Desktop-App](https://www.figma.com/downloads/) ist optional. |
| Homebrew | A | [brew.sh](https://brew.sh): den Befehl von dort ins Terminal kopieren. Er fragt nach deinem Mac-Passwort und installiert dabei die Command Line Tools von Apple. |
| agent-browser | A | `brew install agent-browser`, danach `agent-browser install` ([Website](https://agent-browser.dev)) |
| OrbStack | B, C | [orbstack.dev/download](https://orbstack.dev/download) (DMG) oder `brew install --cask orbstack`; danach einmal öffnen und im Terminal `docker context use orbstack` |
| Herdr Core | B | Befehle in [B/README.md](B/README.md#installation) |

**Am einfachsten:** Starte Claude Code im Phasenordner und schreib *„Prüf bitte, ob für diese Phase alles eingerichtet ist.“* Claude geht die Liste mit dir durch, erklärt jeden Schritt und installiert nur, was du bestätigst.

Getestet auf macOS (Apple Silicon). Windows ist nicht getestet: A sollte gehen, wenn agent-browser per `npm i -g agent-browser` kommt; B und C brauchen [Docker Desktop](https://www.docker.com/products/docker-desktop/) mit WSL.

## 3 · Deine Figma-Datei

1. Bekommst du eine geteilte Datei, öffne sie in Figma und lege dir eine **Kopie in deinen Entwürfen** an ([Duplicate](https://help.figma.com/hc/en-us/articles/360038511293-Duplicate-files)). Mit der Kopie hast du Bearbeitungsrechte und störst niemanden.
2. Link kopieren: **Share → Copy link**. Er muss `/design/` enthalten.
3. Bevor du ordnen lässt: **File → Save to Version History** (⌥⌘S). So kommst du jederzeit zurück.

## 4 · Starten

```sh
cd ~/Documents/ig4-ki-workshop/A      # dein Pfad zum Ordner A
claude
```

Beim ersten Start fragt Claude Code, ob du dem Ordner vertraust (ja), und nach dem MCP-Server der Phase („Use this MCP server“). Dann nennst du im ersten Auftrag deinen Link:

> Hier ist mein Figma-Link: … Die Seite ist unsortiert. Lies sie nur und schlag Sektionen und Desktop/Mobile-Paare vor, noch nichts ändern.

Weitere Beispielaufträge stehen in der README jeder Phase.

## Gut zu wissen

- **Nichts passiert ohne Auftrag.** Die Hinweise in `AGENTS.md` und `CLAUDE.md` sind Voreinstellungen; verbindlich ist, was du schreibst.
- **Figma geht nur interaktiv.** Mit `claude -p` fehlen die Figma-Werkzeuge.
- **Freigaben** wie „nicht wieder fragen“ speichert Claude Code in `.claude/settings.local.json` an der Wurzel; sie gelten dann für alle Phasen.
- **Eigenes Material** (Skill-Ergebnisse in `A/`, Bilder und Flows in `C/projekt/`) ist per `.gitignore` vom Repo ausgenommen.
- **Doku-Server:** B und C fragen Bibliotheksdoku über [Context7](https://context7.com) ab, C zusätzlich die [Kestra-Doku](https://kestra.io/docs). Beide laufen ohne Konto; die Fragen gehen an diese Dienste, dein Material nicht.
- **Codex** liest die `AGENTS.md`, bekommt aber keine Werkzeuge; Plugins und MCP-Server sind nur für Claude Code eingerichtet.
- Installationsgrundsätze für alle Phasen: [AGENTS.md](AGENTS.md#installation).

## Lizenz

[MIT](LICENSE)
