# PromptPocket engine (plan A)

Floating clipboard for Windows, AutoHotkey v2 (free). As you type, a popup under the caret shows matching notes; Tab pastes, arrows pick, Esc closes. Work in progress, branch `plan-a-engine`.

## Layout
`PromptPocket.ahk` entry, `src/` modules, `tests/` unit + end-to-end (Notepad, real keys), `docs/INTERFACE.md` UI contract (headless events + WM_COPYDATA commands), `sample/` test notes.

## Status (updated at each milestone)
Proven on GitHub's Windows runner (real Notepad, injected keys):
- Unit tests: 28 of 28 pass (JSON, store validation, match anywhere/case-insensitive, per-app rules, usage ranking, settings).
- Engine starts, popup trigger fires while typing in Notepad, clipboard restored after paste, pause/resume hotkey works, no popup when nothing matches.
- Screen recording is produced (artifact `results`, e2e.mp4).

Failing / not proven:
- Tab / Down / Esc handling while the popup is visible (typed Tab lands in Notepad instead of pasting). Under investigation. Paste, selection and dismiss are therefore NOT proven.
- Popup placement relative to caret: not measured yet.
- Real physical keyboard session, SmartScreen, password-field skip in browsers: not tested.

## Run
`AutoHotkey64.exe PromptPocket.ahk` (data in `%APPDATA%\PromptPocket`: notes.json, settings.json, usage.json).
