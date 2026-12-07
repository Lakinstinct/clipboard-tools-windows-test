# PromptPocket

A floating snippet popup for Windows. Type anywhere; a rounded card follows the
caret with your matching notes, links and prompts; Tab pastes the top match.

Two parts, built in parallel and merged:

| Part | Tech | Owns |
| --- | --- | --- |
| Engine (plan A) | AutoHotkey v2 | keyboard, caret tracking, matching, per-app rules, clipboard save/restore, paste |
| Popup UI + shell (plan B, this repo) | HTML/CSS/JS in a C# WinForms + WebView2 shell | rendering, window, theme |

The contract between them is [docs/INTERFACE.md](docs/INTERFACE.md): NDJSON on
the engine's stdout one way, `WM_COPYDATA` the other. Free tools only.

## Layout

- `ui/` - popup web UI (Cadence design language, system light/dark, no network)
- `shell/` - `PromptPocket.exe`: frameless, non-activating, always-on-top
  transparent WebView2 window that hosts `ui/` and bridges the engine
- `docs/` - interface contract, decisions
- `.github/workflows/` - Windows CI: build, scripted demo run, screenshots + video

## Build

```
dotnet publish shell/PromptPocket.Shell.csproj -c Release -r win-x64 --self-contained true -o out
xcopy ui out\ui /E /I
```

Requires .NET 8 SDK and the WebView2 runtime (preinstalled on Windows 10/11).

## Run

```
PromptPocket.exe --engine path\to\PromptPocketEngine.exe   # normal
PromptPocket.exe --demo                                     # scripted demo, no engine
```

## Test

CI (`.github/workflows/ci.yml`) builds the shell on `windows-latest`, runs the
demo, captures screenshots and an mp4 of the popup, and asserts the event log
shows the expected sequence. Real-keyboard paste is verified on a physical PC
(numbered steps in docs, coming with the engine merge).

## Design

Cadence design language (tokens from the Cadence UI demo): warm neutrals,
orange brand accent (#C4421B light / #FF7A4D dark), 24px card radius, layered
soft shadows, Inter/Nunito/Geist Mono stacks. Light/dark follows the system.

## Status (milestone log, newest first)

### M4 - Notepad integration test + placement flip (Dec 7, 2026) - pushed
- driver/NotepadDemo: stands in for the plan-A engine in CI. Launches real
  Notepad, types real keystrokes (SendKeys), reads the live caret via Win32
  GetGUIThreadInfo, emits engine-contract NDJSON on stdout.
- Shell placement: popup parks at the caret's bottom-left, stays inside the
  working area, flips above the text line near the screen bottom so it never
  covers what is being typed.
- CI runs the shell with the harness and captures Notepad + popup frames.
- Proven (CI run 47736865713, green): real Notepad on the runner, "git" typed
  by real keystrokes, status bar shows Ln 1 Col 4; live caret read worked;
  popup rendered below the text line, over Notepad but not covering the typed
  text; frames notepad_*.png in the run artifacts.
- Not proven: runner keystrokes are synthesized (SendKeys), not a physical
  keyboard session - that proof still needs a real PC.

### M3 - Cadence design system (Dec 6, 2026) - pushed
- Tempo mascot with its real canvas animation, 7 poses (wave, plain, sleepy,
  celebrate, point, cool, chat), from the Cadence web demo bundle.
- Waving Tempo on the full-list view, sleeping Tempo in the empty state.
- Inter / Nunito / Geist Mono bundled as local woff2; Cadence 150ms motion on
  rows/chips; NOTICE with licenses (Cadence Apache-2.0, React MIT, fonts OFL,
  Lucide ISC).
- Proven: rendered + pixel-verified in headless Chromium, light and dark;
  animation verified by frame diff; all 7 poses render.
- Not proven: inside the real WebView2 shell on Windows.

### M2 - WebView2 shell + contract + CI (Dec 6, 2026) - pushed
- shell/: C# WinForms + WebView2, frameless non-activating topmost transparent
  window, per-monitor DPI aware; NDJSON from engine stdout, WM_COPYDATA back;
  --demo scripted session for CI. docs/INTERFACE.md is the agreed contract.
  .github/workflows/ci.yml builds on windows-latest and captures a demo video.
- Proven: compiles clean (dotnet build Release, net8.0-windows).
- Not proven: exe never run on Windows; CI first run in progress.

### M1 - Popup web UI (Dec 6, 2026) - pushed
- ui/: Cadence tokens, search field, rows with icon/title/body/tag chips,
  selection highlight, match highlight, empty state, footer hints, system
  light/dark, no network requests.
- Proven: rendered and visually verified in headless Chromium.

## Credits

Tempo mascot and the Cadence design language come from
[Cadence](https://github.com/ashwingopalsamy/Cadence) (Apache-2.0). Fonts:
Inter, Nunito, Geist Mono (all OFL). Icons: Lucide (ISC). See NOTICE.
