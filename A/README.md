# A · Material ordnen

> Referenzen, Beobachtungen und vorhandene Entwurfsstände sortieren, bevor der nächste Schritt beginnt.

Claude Code liest dein Figma-Board über **Figma MCP**, ordnet die Frames mit dem Skill `design-organize` aus **Design Superskills** und legt auf Wunsch Website-Screenshots als Referenz dazu (`design-research` mit **agent-browser**).

## Du brauchst

- **Claude Code** mit Abo (Pro, Max) oder Team-Zugang, mindestens Version 2.1.324 (erprobt: 2.1.332).
- **Figma** mit Bearbeitungsrecht an der Datei. MCP-Kontingent laut Figma: Full Seat (etwa im Education-Plan) 200 Aufrufe am Tag und 10 pro Minute; Starter-Teams sowie View- und Collab-Seats 20 im Monat. Ob Schreiben erlaubt ist, zeigt erst der erste Schreibzugriff. [Rate Limits und Zugang](https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/)
- **agent-browser** für Screenshots von Websites.

## Installation

Einmal pro Rechner beziehungsweise Klon. Die Plugins gelten danach nur, wenn Claude Code in diesem Ordner startet.

```sh
# agent-browser, erprobt mit 0.45.0
brew install agent-browser          # installiert die aktuelle Homebrew-Version; fest: npm i -g agent-browser@0.45.0 (führt Install-Skripte aus)
agent-browser install               # lädt den Browser
agent-browser --version

# Plugins für diesen Ordner: Design Superskills auf dem erprobten Stand 2.1.2, Figma aus dem offiziellen Marketplace
cd A
claude plugin marketplace add "shub-rajput/design-superskills#6787492662852e00dc17a2804c44e5e56a185de6" --scope project
claude plugin install design-superskills@design-superskills --scope project
claude plugin install figma@claude-plugins-official --scope project
claude plugin list                  # beide „enabled“
```

Beim ersten `claude` in diesem Ordner fragt Claude Code, ob du dem Ordner vertraust, und danach nach dem MCP-Server `agent-browser` aus [.mcp.json](.mcp.json). Zustimmen. Danach zeigt `/mcp` die Server `plugin:figma:figma` (beim ersten Mal mit Figma-Anmeldung) und `agent-browser`. Der Hinweis von Design Superskills beim Start, dass agent-browser fehlt, verschwindet, sobald es installiert ist.

## Board vorbereiten

- **Version sichern:** in Figma *File → Save to Version History* (⌥⌘S). Über die API geht das nicht, und für einen zweiten Versuch stellst du diese Version wieder her, statt von Hand aufzuräumen.
- **Link:** Er muss `/design/` enthalten und am besten auf die Sektion zeigen (Rechtsklick → *Copy link to selection*). FigJam-Links (`/board/`) gehen nicht.
- **Sektion:** `design-organize` ordnet innerhalb einer Sektion oder eines Frames, nicht auf einer rohen Seite. Liegt alles lose auf dem Canvas, lässt du den Agenten zuerst dunkle Sektionen vorschlagen und anlegen (siehe Beispielaufträge). Die Labels werden weiß. Keine losen Texte oder kleinen Instanzen (bis 450 px) direkt in die Sektion legen, der Skill hält sie für Labels oder Notizen.
- **Ebenennamen** wie `Skizze > Ablauf` oder `Wireframe > Detail`: Der Teil vor `>` wird zur Gruppe. Elemente sollten etwa 720 px breit sein, sonst überlappen lange Labels.

## Beispielaufträge

> Hier ist mein Figma-Link: … Die Seite ist unsortiert. Lies sie nur und liste alle Elemente nach Typ (Desktop-Screen, Mobile-Screen, Wireframe, Moodboard-Bild, Text, Farbfläche). Schlag Sektionen und Desktop/Mobile-Paare vor, noch nichts ändern.

> Leg die vorgeschlagenen Sektionen an und benenne die Ebenen nach `Gruppe > Name`. Danach sortiere jede Sektion mit design-organize und beschrifte die Gruppen.

> Hier ist mein Figma-Link: … Sortiere alle Frames in dieser Sektion nach Inhalt und Layout und beschrifte die Gruppen.

> Hier ist mein Figma-Link: … Leg von https://… und https://… je einen Screenshot der Startseite als Referenz in die Sektion „Moodboard“ und schreib die Quelle an jedes Bild.

> Hier ist mein Figma-Link: … Stell Desktop- und Handyversion derselben Seite nebeneinander und schlag für jedes Paar einen Seitennamen vor. Zeig mir erst, welche Frames du einbeziehen würdest.

## Stolpersteine

- Das Figma-Plugin liefert seine Werkzeuge als `mcp__plugin_figma_figma__*`. Design Superskills fragt in Schritt 0 nach `mcp__figma__use_figma`. Gemeint ist dasselbe Werkzeug, ein zusätzliches `claude mcp add` ist nicht nötig.
- `get_screenshot` rendert höchstens in Originalgröße. Für große Bilder `download_assets` mit Skalierung 2 nutzen und die kurzlebige URL sofort speichern.
- Manche Websites blocken den Browser ohne Fenster per Bot-Prüfung. Mit `--headed` laden sie, das öffnet aber ein sichtbares Fenster.
- `design-research` legt Bilder ohne weitere Rückfrage an. Zielsektion und Quellen deshalb im Auftrag nennen. URL und Datum an den Bildern stehen nur dort, wenn du sie verlangst.
- Mehrere Skills legen lokale Ordner in `A/` an (`screenshots/`, `research/`, `first-drafts/`, `dev-handoff-issues/`) und starten für Galerien einen lokalen Webserver mit Browserfenster. Willst du das nicht, sag es im Auftrag.
- `design-annotations` legt Notizen als „Dev Note“ an, `dev-handoff` sucht „Developer Note“. Für eine Übergabe die Notizen im Auftrag ausdrücklich nennen.
- Nicht-interaktiv (`claude -p`) fehlen die Werkzeuge des Figma-Plugins, interaktiv sind sie da. Für Figma-Arbeit Claude Code im Terminal starten (oder über Herdr, Installation in [B](../B/README.md#installation)).
- Die Skills führen viele Shell-Befehle aus. Der Auto-Modus (Shift+Tab) erspart Einzelfreigaben.
- Freigaben wie „nicht wieder fragen“ landen in `.claude/settings.local.json` an der Repo-Wurzel und gelten dann für alle Phasen.
