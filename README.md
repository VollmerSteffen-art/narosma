# Narosma

**Wo geht in Ihrem Betrieb Zeit verloren? Selbst prüfen, selbst verbessern. Kostenlos.**

Narosma ist ein kostenloses Programm für den Mac. Es fragt zehn typische Büroarbeiten ab, zum Beispiel Mails, Telefon, Termine, Angebote, Rechnungen, Dokumente und Fristen. Sie schätzen, wie oft das vorkommt und wie lange es dauert. Narosma zeigt daraus, wie viel Zeit heute darin steckt, womit Sie am besten anfangen und welche Schritte Sie selbst umsetzen können.

Jeder Bereich hat drei Stufen:

1. **Ohne Technik:** Ordnung schaffen, Muster finden, Regeln festlegen.
2. **Mit Programmen, die Sie meist schon haben:** Vorlagen, Kalender, Ordner, Erinnerungen.
3. **KI oder Automatisierung:** erst, wenn 1 und 2 laufen. Mit fertigen Textvorlagen für ein KI-Programm Ihrer Wahl.

Narosma ist ein Projekt von [Flurakio](https://flurakio.de): Programme, mit KI entwickelt, kostenlos für alle, Code offen.

## Herunterladen

Die neueste Version gibt es unter **Releases** auf dieser Seite: Datei `Narosma.dmg`.

1. `Narosma.dmg` öffnen und Narosma in den Ordner „Programme“ ziehen.
2. **Erster Start:** Narosma ist nicht bei Apple beglaubigt (das kostet eine Jahresgebühr, Narosma soll kostenlos bleiben). macOS fragt deshalb beim ersten Öffnen nach:
   - Narosma einmal öffnen, die Meldung mit „Fertig“ schließen.
   - Systemeinstellungen → Datenschutz & Sicherheit → ganz unten bei Narosma „Dennoch öffnen“ klicken.
   - Danach startet Narosma ganz normal.

Voraussetzung: macOS 13 (Ventura) oder neuer, Apple Silicon oder Intel.

## Was Narosma kann (Version 0.1)

- Zehn Bereiche abfragen: wie oft, wie lange, wie ähnlich die Fälle sind, ob die Angaben schon digital vorliegen
- Zeit pro Woche und pro Jahr, auf Wunsch in Euro (mit Ihrem eigenen Stundensatz)
- Rangliste: womit anfangen
- Plan für die drei wichtigsten Bereiche zum Abhaken, Fortschritt bleibt gespeichert
- Textvorlagen für KI-Programme zum Kopieren, mit Hinweis zum Datenschutz
- Plan drucken oder als PDF sichern (Ablage → Plan drucken, ⌘P)
- Nach vier Wochen erneut prüfen: Narosma zeigt den Unterschied zum letzten Check
- Heller und dunkler Modus

**Wichtig:** Alle Zahlen kommen aus Ihren eigenen Schätzungen. Narosma verspricht keine Ersparnis. Es ersetzt keine Rechts-, Steuer- oder Datenschutzberatung.

## Datenschutz

Narosma läuft nur auf Ihrem Mac und sendet nichts ins Internet. Kein Konto, keine Werbung, keine Statistik. Ihre Angaben liegen in `~/Library/Application Support/Narosma/stand.json`.

## Selbst bauen

Braucht Xcode (kostenlos im Mac App Store).

```
./scripts/build_app.sh     # build/Narosma.app
./scripts/build_dmg.sh     # build/Narosma.dmg
./scripts/selftest.sh      # automatischer Test mit Beispielwerten, schreibt plan.pdf in einen Testordner
```

Aufbau des Codes: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Lizenz

MIT, siehe [LICENSE](LICENSE). Sie dürfen Narosma frei nutzen, verändern und weitergeben.

---

## English

Narosma is a free, open source self-check for small businesses on macOS. It asks about ten common office tasks (email, phone, appointments, quotes, invoices, documents, deadlines and more), calculates how much time they take from your own estimates, ranks where to start and gives a three-level plan with concrete steps you can do yourself. Everything stays on your Mac. The interface is German. MIT licensed.

Build: `./scripts/build_app.sh`, then `./scripts/build_dmg.sh` (needs Xcode).
