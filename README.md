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

Latest CI (run 47741496925): unit 28/28, e2e green. Includes: popup below the typed line without covering it (overlap check), headless stdout delivers the event for the last keystroke within ~30 ms (earlier one-keystroke lag was stdout buffering, now unbuffered), and the popup re-reads the caret ~50 ms after each keystroke (Notepad moves its caret after the key arrives; measured x moved 64 -> 96 after "DEPL").
Caveat: while typing quickly the first `show` event can carry a stale caret x; a follow-up `caret` event corrects it.

Not proven:
- Popup placement relative to caret (not measured yet; plan B owns placement).
- Real physical keyboard session, SmartScreen, password-field skip in browsers.

## Run
`AutoHotkey64.exe PromptPocket.ahk` (data in `%APPDATA%\PromptPocket`: notes.json, settings.json, usage.json).
