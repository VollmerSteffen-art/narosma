# Architecture

Narosma is a small native macOS shell around one HTML page.

| File | Job |
|---|---|
| `Resources/Web/index.html` | The whole self-check: questions, calculation, plan. Plain HTML/CSS/JS, no libraries. Also runs in any browser (then it saves to `localStorage`). |
| `Sources/Narosma/NarosmaApp.swift` | App entry, one window, menu item "Plan drucken" (⌘P). |
| `Sources/Narosma/WebController.swift` | Owns the `WKWebView`, the bridge page ↔ app, printing (A4, 2.54 cm margins), confirm dialogs, opens web links in the normal browser. |
| `Sources/Narosma/Storage.swift` | Reads/writes `~/Library/Application Support/Narosma/stand.json`. Only valid JSON is written. |
| `Sources/Narosma/SelfTest.swift` | Automated check, only active with `NAROSMA_SELFTEST=<folder>` (see `scripts/selftest.sh`). |

## Bridge

- App → page: before the page script runs, the app injects `window.NAROSMA_APP = true` and `window.NAROSMA_START = <saved state or null>`.
- Page → app: `window.webkit.messageHandlers.narosma.postMessage({art: ...})` with `art` = `sichern` (save, `daten` = JSON text), `drucken` (print), `kopieren` (copy `text` to the clipboard).

## Calculation

Time per area = times per week × minutes per time ÷ 60. Only user input, no built-in savings figures.
Ranking score = hours × similarity factor (1 / 0.6 / 0.25) × data factor (1 / 0.7 / 0.4). The factors only sort the list, they are not shown as savings.

## Build

`scripts/build_app.sh` builds a universal binary (arm64 + x86_64), copies `Resources/Web`, signs ad hoc. `scripts/build_dmg.sh` packs `build/Narosma.dmg` (fixed name for the download link). `scripts/build_icon.sh` redraws the icon from `scripts/make_icon.swift`.
