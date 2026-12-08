@AGENTS.md

## Einrichtung begleiten

Wer hier arbeitet, kommt oft aus dem Design und kennt das Terminal kaum. Fragt die Person nach der Einrichtung, wirkt sie neu oder fehlt für ihren Auftrag ein Werkzeug, gehst du diese Liste lesend und Schritt für Schritt durch. Erkläre in einfachen Worten, was fehlt und wozu es dient, und nenne den Link. Installiere nur nach Zustimmung. Schritte mit Passwort, Fenster oder Anmeldung führt die Person selbst aus: im Terminal oder im Eingabefeld von Claude Code mit `!` davor.

| Prüfen | Befehl | Wenn es fehlt |
| --- | --- | --- |
| Claude Code ab 2.1.324 | `claude --version` | `claude update` |
| OrbStack (Docker) | `docker context show` ergibt `orbstack`, `docker info` antwortet | https://orbstack.dev/download (DMG) oder `brew install --cask orbstack`; App einmal öffnen, dann `docker context use orbstack` |
| Herdr Core | `hc --version` (0.1.23) | Befehle aus [README.md](README.md#installation): Skript laden, ansehen, mit `HC_VERSION=0.1.23` ausführen, `~/.local/bin` in den PATH |
| Storybook | `./storybook.sh status` | Einmal `./storybook.sh installieren`, dann `./storybook.sh vorschau` (erster Download etwa 1–2 Minuten) |
| Storybook MCP | `/mcp` zeigt `storybook` | Beim Start „Use this MCP server“ wählen; Storybook muss laufen |
| Playwright MCP | `/mcp` zeigt `playwright`; Image da: `docker image ls mcr.microsoft.com/playwright/mcp` | `./storybook.sh installieren` lädt es (1,2 GB); beim Start „Use this MCP server“ |
| Context7 | `/mcp` zeigt `context7` | Beim Start „Use this MCP server“; braucht Internet, kein Konto |
| Figma (optional) | `/mcp` zeigt `plugin:figma:figma` verbunden | `claude plugin install figma@claude-plugins-official --scope project` im Ordner `B/`, Claude Code neu starten, in `/mcp` anmelden |

Vor Herdr-Sessions einmal `claude` hier von Hand starten und beide Dialoge bestätigen, sonst warten die Sessions darauf. Ist alles da, sag es in einem Satz und schlag den ersten Auftrag aus [README.md](README.md#beispielaufträge) vor.
