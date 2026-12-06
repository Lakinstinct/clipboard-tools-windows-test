#Requires AutoHotkey v2.0
; usage: type.ahk <scenario>
scenario := A_Args.Length ? A_Args[1] : "hints"
Run "notepad.exe"
WinWait "ahk_exe notepad.exe",, 15
WinActivate "ahk_exe notepad.exe"
Sleep 3000
SetKeyDelay 140, 40
slow(s) {
    SendEvent s
}
if (scenario = "hints") {
    slow("Please summ")
    Sleep 3500
    SendEvent "{Tab}"
    Sleep 2500
    SendEvent "^{Space}"
    Sleep 2500
    slow("`nemail")
    Sleep 3500
    SendEvent "^{Space}"
    Sleep 2500
    slow("`ngithub")
    Sleep 3500
    slow("`nprompt")
    Sleep 3500
    slow("`ngrammer")
    Sleep 3500
} else if (scenario = "th") {
    slow("Please summ")
    Sleep 3500
    SendEvent "{Tab}"
    Sleep 2500
    slow("`nemail")
    Sleep 3500
    SendEvent "{Tab}"
    Sleep 2500
    slow("`ngithub")
    Sleep 3500
    slow("`nprompt")
    Sleep 3500
    slow("`ngrammer")
    Sleep 3500
} else {
    slow(":mail")
    Sleep 3500
    SendEvent "{Enter}"
    Sleep 2500
    slow("`n:git")
    Sleep 3500
    SendEvent "{Enter}"
    Sleep 2500
}
; save what notepad shows
A_Clipboard := ""
SendEvent "^a^c"
ClipWait 3
FileAppend A_Clipboard, A_WorkingDir "\result_text.txt"
