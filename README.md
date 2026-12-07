# PromptPocket engine (plan A)

Floating clipboard for Windows, AutoHotkey v2 (free). As you type, a popup under the caret shows matching notes; Tab pastes, arrows pick, Esc closes. Work in progress, branch `plan-a-engine`.

## Layout
`PromptPocket.ahk` entry, `src/` modules, `tests/` unit + end-to-end (Notepad, real keys), `docs/INTERFACE.md` UI contract (headless events + WM_COPYDATA commands), `sample/` test notes.

## Status (updated at each milestone)
Proven on GitHub's Windows runner (real Notepad, injected keys):
- Unit tests: 28 of 28 pass (JSON, store validation, match anywhere/case-insensitive, per-app rules, usage ranking, settings).
- Engine starts, popup trigger fires while typing in Notepad, clipboard restored after paste, pause/resume hotkey works, no popup when nothing matches.
- Screen recording is produced (artifact `results`, e2e.mp4).

Also proven in the last run (e2e 13 of 14, the 14th was a wrong log match in the test, fixed): Tab pastes and replaces the typed text, Down picks the second match, Esc dismisses without pasting.
Note: the test driver sends keys at SendLevel 1; AutoHotkey-generated input at level 0 cannot trigger another script's hook hotkeys, which is a test-harness fact, not a real-keyboard fact.

Latest CI (run 47739177831): unit 28/28, e2e 14/14 green. In the recording the popup sits below the typed line and does not cover it; the engine logs caret and popup rectangles and checks no overlap.
Known gap: the reported caret x stayed at the line start (64) while typing in Notepad, so the popup is anchored to the line start, not the caret column. Fix pending.

Not proven:
- Popup placement relative to caret (not measured yet; plan B owns placement).
- Real physical keyboard session, SmartScreen, password-field skip in browsers.

## Run
`AutoHotkey64.exe PromptPocket.ahk` (data in `%APPDATA%\PromptPocket`: notes.json, settings.json, usage.json).
