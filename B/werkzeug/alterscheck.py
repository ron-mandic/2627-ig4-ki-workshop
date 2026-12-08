#!/usr/bin/env python3
"""Alterscheck der direkten npm-Abhängigkeiten gegen die Registry-Zeitstempel.

Mindestalter 14 Tage für jede direkte Abhängigkeit; Version in package.json und Lockfile müssen
übereinstimmen. Liest die Registry ohne Puffergrenze, auch große Packuments wie `storybook`.
Aufruf: python3 -I alterscheck.py <projektordner>
"""
from datetime import datetime, timezone
import json
from pathlib import Path
import sys
import urllib.parse
import urllib.request

MIN_ALTER_TAGE = 14
projekt = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
paket = json.loads((projekt / "package.json").read_text(encoding="utf-8"))
lock = json.loads((projekt / "package-lock.json").read_text(encoding="utf-8"))
jetzt = datetime.now(timezone.utc)
fehler = 0

for gruppe in ("dependencies", "devDependencies"):
    for name, angabe in sorted(paket.get(gruppe, {}).items()):
        version = lock["packages"].get(f"node_modules/{name}", {}).get("version")
        if version != angabe:
            print(f"BLOCKER  {name}: package.json {angabe}, Lockfile {version}")
            fehler += 1
            continue
        adresse = "https://registry.npmjs.org/" + urllib.parse.quote(name, safe="@")
        try:
            with urllib.request.urlopen(adresse, timeout=60) as antwort:
                veroeffentlicht = json.load(antwort)["time"][version]
        except Exception as ausnahme:  # noqa: BLE001 – jeder Fehler gilt als ungeprüft
            print(f"BLOCKER  {name}@{version}: nicht geprüft ({ausnahme})")
            fehler += 1
            continue
        alter = (jetzt - datetime.fromisoformat(veroeffentlicht.replace("Z", "+00:00"))).days
        ok = alter >= MIN_ALTER_TAGE
        fehler += 0 if ok else 1
        print(f"{'ok      ' if ok else 'ZU FRISCH'} {name}@{version} · veröffentlicht {veroeffentlicht[:10]} · {alter} Tage")

print(f"Stichtag {jetzt:%Y-%m-%d} · Mindestalter {MIN_ALTER_TAGE} Tage · {'bestanden' if not fehler else f'{fehler} Blocker'}")
sys.exit(1 if fehler else 0)
