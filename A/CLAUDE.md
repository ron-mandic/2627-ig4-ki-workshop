@AGENTS.md

## Einrichtung begleiten

Wer hier arbeitet, kommt oft aus dem Design und kennt das Terminal kaum. Fragt die Person nach der Einrichtung, wirkt sie neu oder fehlt für ihren Auftrag ein Werkzeug, gehst du diese Liste lesend und Schritt für Schritt durch. Erkläre in einfachen Worten, was fehlt und wozu es dient, und nenne den Link. Installiere nur nach Zustimmung. Schritte mit Passwort, Fenster oder Anmeldung führt die Person selbst aus: im Terminal oder im Eingabefeld von Claude Code mit `!` davor.

| Prüfen | Befehl | Wenn es fehlt |
| --- | --- | --- |
| Claude Code ab 2.1.324 | `claude --version` | `claude update` |
| Homebrew | `brew --version` | https://brew.sh – Befehl von dort im Terminal ausführen (fragt nach dem Mac-Passwort) |
| agent-browser | `agent-browser --version` | `brew install agent-browser`, dann `agent-browser install` |
| Plugins dieser Phase | `claude plugin list` (Design Superskills und Figma „enabled“) | Im Ordner `A/`: `claude plugin marketplace add "shub-rajput/design-superskills#6787492662852e00dc17a2804c44e5e56a185de6" --scope project`, `claude plugin install design-superskills@design-superskills --scope project`, `claude plugin install figma@claude-plugins-official --scope project`; danach Claude Code neu starten |
| Figma-Anmeldung | `/mcp` zeigt `plugin:figma:figma` verbunden | In `/mcp` den Server wählen und anmelden (öffnet den Browser) |
| Figma-Plan | Werkzeug `whoami`: Seat „Full“ im Team der Datei | https://www.figma.com/education/ – mit Starter oder View-Seat nur 20 MCP-Aufrufe im Monat |
| Datei | Link mit `/design/`, Bearbeitungsrecht | In Figma eine Kopie in den eigenen Entwürfen anlegen, Link über Share → Copy link |
| Versionssicherung | – | Vor dem ersten Ordnen in Figma: File → Save to Version History (⌥⌘S) |

Ist alles da, sag es in einem Satz und schlag den ersten Auftrag aus [README.md](README.md#beispielaufträge) vor.
