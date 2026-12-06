# PromptPocket engine <-> popup UI contract (v0.1, agreed Dec 6, 2026)

Two processes:

- **Engine** (AutoHotkey v2, plan A): owns the keyboard, caret tracking,
  matching, clipboard save/restore, and the paste.
- **Shell** (this repo, C# WinForms + WebView2, plan B): renders the popup and
  owns the window. Never touches the keyboard or clipboard.

## Transport

- Shell launches the engine as a child process: `PromptPocketEngine.exe --headless`
  (or `AutoHotkey64.exe PromptPocket.ahk --headless` during development).
- **Engine -> shell**: newline-delimited JSON on the engine's stdout (UTF-8).
- **Shell -> engine**: `WM_COPYDATA` to the engine's hidden window titled
  `PromptPocketEngine`; payload is one JSON line, UTF-16, null-terminated.
  Fallback when the window is not found: the shell appends lines to
  `%TEMP%\PromptPocket\commands.ndjson` and the engine tails it.
- **UI <-> shell** (internal): `chrome.webview.postMessage` both directions.

## Engine -> shell events

```json
{"event":"results","query":"git","selected":1,"x":412,"y":688,"items":[Item, ...]}
{"event":"hide"}
{"event":"theme","mode":"light|dark|system"}
{"event":"quit"}
```

- `results` both shows and updates. The shell shows the window on the first
  `results` after a `hide`, moves it on every one.
- `x`,`y`: caret bottom-left in **physical screen pixels**. Both processes are
  per-monitor DPI aware, so no conversion on either side.
- `selected`: 1-based index into `items`.
- `items`: at most 5 are rendered; more are accepted and scrolled.
- `theme`: default is `system`; the UI follows `prefers-color-scheme` live
  until a `theme` event pins a mode.

### Item

```json
{"id":"s1","title":"git amend last commit","body":"git commit --amend --no-edit",
 "tags":["git","shell"],"apps":["WindowsTerminal","Code"],"score":0.98,"icon":"text"}
```

- `id` (required, stable string), `title` (required), `body` (paste payload or
  preview, may be empty), `tags` (0+), `apps` (0+, window-title hints from the
  engine's per-app rules; display only), `score` (0..1, ordering is the
  engine's call), `icon` (optional: `text|link|prompt|note`; the UI infers one
  from body/tags when absent).

## Shell -> engine events (UI-originated)

```json
{"event":"ready"}
{"event":"pick","id":"s1"}
{"event":"nav","index":2}
{"event":"close"}
```

- `ready`: UI loaded; the engine may start sending events.
- `pick`: mouse click on a row. Keyboard picks arrive differently: the engine
  owns the keyboard, so it already knows.
- `nav`: mouse hover changed the selection (1-based).
- `close`: user asked to dismiss from the UI (reserved; Esc is engine-owned).

## Internal shell events (not forwarded)

```json
{"event":"size","w":600,"h":286}
```

UI -> shell only; the shell sizes the window to the rendered card including its
shadow margin.

## Focus and window rules

- Popup window styles: `WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_TOPMOST`,
  `ShowWithoutActivation`. Typing never leaves the target app.
- Rounded card + soft shadow come from a transparent WebView2 background; the
  window is larger than the card and the margin is click-through.
- The engine performs the actual paste after a `pick` (keyboard) or after
  sending a synthetic pick on mouse `pick`; it restores the user's clipboard
  afterwards.

## Sample session

```
engine -> {"event":"results","query":"","selected":1,"x":412,"y":688,"items":[...5 items...]}
ui      -> {"event":"ready"}                       (once, at startup)
ui      -> {"event":"size","w":600,"h":466}        (shell-internal)
engine -> {"event":"results","query":"git","selected":1,"x":412,"y":688,"items":[...2 items...]}
ui      -> {"event":"nav","index":2}               (mouse hover)
ui      -> {"event":"pick","id":"s2"}              (mouse click; engine pastes)
engine -> {"event":"hide"}
```
