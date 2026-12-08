@AGENTS.md

## Einrichtung begleiten

Wer hier arbeitet, kommt oft aus dem Design und kennt das Terminal kaum. Fragt die Person nach der Einrichtung, wirkt sie neu oder fehlt für ihren Auftrag ein Werkzeug, gehst du diese Liste lesend und Schritt für Schritt durch. Erkläre in einfachen Worten, was fehlt und wozu es dient, und nenne den Link. Installiere nur nach Zustimmung. Schritte mit Passwort, Fenster oder Anmeldung führt die Person selbst aus: im Terminal oder im Eingabefeld von Claude Code mit `!` davor.

| Prüfen | Befehl | Wenn es fehlt |
| --- | --- | --- |
| Claude Code ab 2.1.324 | `claude --version` | `claude update` |
| OrbStack (Docker) | `docker context show` ergibt `orbstack`, `docker info` antwortet | https://orbstack.dev/download (DMG) oder `brew install --cask orbstack`; App einmal öffnen, dann `docker context use orbstack` |
| Speicherplatz | `df -h ~` | Das Image braucht etwa 2 GB |
| Kestra mit HyperFrames | `docker ps` zeigt `kestra-hyperframes` | `umgebung/kestra-starten.sh`; beim ersten Mal baut es das Image (etwa 3 Minuten, braucht Netz) – vorher fragen |
| Kestra MCP | `/mcp` zeigt `kestra` | Beim Start „Use this MCP server“ wählen; Kestra muss laufen |
| Doku-Server | `/mcp` zeigt `kestra-docs` und `context7` | Beim Start jeweils „Use this MCP server“; brauchen Internet, kein Konto |
| Playwright MCP | `/mcp` zeigt `playwright`; Image da: `docker image ls mcr.microsoft.com/playwright/mcp` | `umgebung/kestra-starten.sh` lädt es (1,2 GB); beim Start „Use this MCP server“ |
| Material | Dateien im Auftrag genannt | Standbild und Clip nach `projekt/eingaben/` legen lassen; Clips als H.264, ideal 16:9 |

Die Anmeldung für die Kestra-Oberfläche (http://127.0.0.1:8080) steht in `~/.cache/kestra-hyperframes/kestra.netrc`; zeig der Person, wo, statt sie auszugeben. Ist alles da, sag es in einem Satz und schlag den ersten Auftrag aus [README.md](README.md#beispielaufträge) vor.
