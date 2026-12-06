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

## Credits

Tempo mascot and the Cadence design language come from
[Cadence](https://github.com/ashwingopalsamy/Cadence) (Apache-2.0). Fonts:
Inter, Nunito, Geist Mono (all OFL). Icons: Lucide (ISC). See NOTICE.
