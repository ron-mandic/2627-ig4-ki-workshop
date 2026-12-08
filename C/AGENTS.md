# Phase C · Motion und Medien ausgeben

Ziel: Aus Bildern und Clips aus dem Auftrag mit Kestra und HyperFrames einen editierbaren, wiederholbaren Filmentwurf erzeugen. Werkzeuge: Kestra (REST über die Skripte in `umgebung/`, Flows mit `McpToolTrigger` als MCP-Werkzeuge im Server `kestra`), HyperFrames-CLI im Container.

## Ablauf

1. Prüfe, ob Kestra läuft (`docker --context orbstack ps`). Falls nicht: `umgebung/kestra-starten.sh`. Fehlt das Image, vorher fragen: der erste Bau dauert etwa 3 Minuten und braucht Netz.
2. Eingaben nur aus dem Auftrag. Kopiere sie nach `projekt/eingaben/` und halte ihre SHA-256 fest (`shasum -a 256`), damit Vergleichsläufe nachweisbar dieselben Eingaben nutzen.
3. Lege die Komposition unter `projekt/<name>/` an, mit `hyperframes init` (Befehl in der README) oder von Hand nach `hyperframes docs`. Die `AGENTS.md`/`CLAUDE.md`, die `init` anlegt, beschreiben die Komposition; wo sie `npx` oder Skills auf dem Rechner verlangen, gilt diese Datei: Die CLI läuft nur im Container.
4. Lege den Flow unter `projekt/flows/<name>.yml` an. Er liest aus `/projekt`, rendert in einem `WorkingDirectory` und kopiert das Ergebnis nach `/ausgabe/<execution.id>/`. Parameter, die sich zwischen Läufen ändern, sind Flow-Inputs.
5. Hochladen mit `umgebung/kestra-starten.sh projekt/flows/<name>.yml`, Lauf mit `umgebung/lauf-starten.sh <namespace> <id> name=wert`.
6. Abschluss: Link auf den Lauf, Pfad des Films in `ausgaben/`, Länge und Schnittzeitpunkte (`ffprobe`), Prüfsummen der Eingaben.

## Regeln

- Für einen Vergleich nur den einen Parameter ändern. Eingaben und Komposition bleiben gleich.
- Die HyperFrames-CLI läuft nur im Container (`docker exec kestra-hyperframes hyperframes …` oder `docker run` aus der README), nicht per `npx` auf dem Rechner.
- Einen Flow als MCP-Werkzeug (`McpToolTrigger`) nur anlegen, wenn der Auftrag es verlangt; `toolDescription` sagt klar, was der Lauf erzeugt.
- Stories aus B nimmst du mit Playwright im Container über `http://host.docker.internal:6006` auf (Baustein in der README), nicht mit `hyperframes capture`.
- `/projekt` ist im Container nur lesbar. Änderungen an der Komposition im Lauf passieren in einer Kopie im `WorkingDirectory`.
- Keine neuen Assets (Bilder, Clips, Ton) erzeugen oder herunterladen, wenn der Auftrag das nicht verlangt.
- Neue npm-Pakete oder ein anderes Kestra-Image nur nach Rückfrage, dann per Lockfile beziehungsweise Digest gepinnt.
