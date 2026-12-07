# Clavo engine interface (v0.1, draft)

The app's user-facing name is Clavo. Identifiers in this contract keep their build names for now: the hidden engine window `PromptPocketEngine`, the entry `PromptPocket.ahk`, the data dir `%APPDATA%\PromptPocket`.

The engine owns typing capture, caret position, ranking, clipboard save/restore and the paste.
A UI only renders. Launch headless: `AutoHotkey64.exe PromptPocket.ahk --headless --data <dir>`.

## Engine -> UI (stdout, one JSON object per line, UTF-8)
- `{"event":"ready","notes":N,"version":"0.1.0"}`
- `{"event":"results","query":"depl","selected":1,"x":812,"y":440,"items":[{"id","title","body","tags":[],"apps":[],"score"}]}`
  Sent on show and on every update. Stdout is unbuffered: the event for a keystroke is on stdout within ~30 ms. x,y = caret bottom-left, physical screen pixels (engine is per-monitor DPI aware).
- `{"event":"caret","caretX":96,"caretY":121,"caretSrc":"gti"}` sent ~50 ms after a `results` event when the caret moved (the target app moves its caret after the key arrives, so the x,y in `results` can be stale). Same coordinate meaning as `results` x,y. Move the popup; items and selection are unchanged.
- `{"event":"hide"}`, `{"event":"select","selected":2,"id":"..."}`, `{"event":"paste","id":"...","erased":4}`
- `{"event":"dismiss"}`, `{"event":"paused"}`, `{"event":"resumed"}`, `{"event":"reloaded","notes":N}`
- `{"event":"theme","mode":"system|light|dark"}` (reply to `ready` command)
- `{"event":"error","message":"..."}`

## UI -> engine (WM_COPYDATA to the hidden window titled `PromptPocketEngine`, payload = one JSON line, UTF-16)
Use `DetectHiddenWindows`-equivalent: FindWindow(NULL, "PromptPocketEngine") works for hidden top-level windows.
- `{"cmd":"ready"}`, `{"cmd":"pick","id":"..."}` (mouse click), `{"cmd":"nav","index":2}` (1-based), `{"cmd":"close"}`
- `{"cmd":"pause"}`, `{"cmd":"resume"}`, `{"cmd":"reload"}`, `{"cmd":"quit"}`

## Rules for the UI window
Non-activating (WS_EX_NOACTIVATE, TOOLWINDOW, TOPMOST). Focus must stay in the target app.
Keys (Tab/Shift+Tab accept, Up/Down, Esc) are handled by the engine, not the UI.

## CLI
`PromptPocket.ahk --data <dir> --search "text" [--app chrome.exe]` prints ranked JSON and exits.

## Data
`notes.json` (user edited), `usage.json` (engine written, atomic), `settings.json` (defaults written on first run).
