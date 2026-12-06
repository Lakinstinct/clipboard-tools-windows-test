#Requires AutoHotkey v2.0
#SingleInstance Force
#Include ..\src\Json.ahk
#Include ..\src\Settings.ahk
#Include ..\src\Store.ahk
#Include ..\src\Matcher.ahk
#Include ..\src\Ranker.ahk
; Unit tests for the pure logic. Writes results to tests\unit-results.txt, exit code = failures.

passed := 0, failed := 0, report := ""
Check(name, cond) {
    global passed, failed, report
    if cond {
        passed++, report .= "PASS " name "`n"
    } else {
        failed++, report .= "FAIL " name "`n"
    }
}
Throws(fn) {
    try fn()
    catch
        return true
    return false
}

; --- JSON
d := Json.Parse('{"a":[1,2.5,"x\n\u00e9"],"b":{"c":true,"d":null}}')
Check("json parse array", d["a"].Length = 3 && d["a"][2] = 2.5)
Check("json escapes", d["a"][3] = "x`n" Chr(0xE9))
Check("json bool/null", d["b"]["c"] = 1 && d["b"]["d"] = "")
Check("json roundtrip", Json.Parse(Json.Stringify(d))["a"][3] = "x`n" Chr(0xE9))
Check("json rejects trailing", Throws(() => Json.Parse('{"a":1} x')))
Check("json rejects bad", Throws(() => Json.Parse('{"a":}')))
Check("json BOM ok", Json.Parse(Chr(0xFEFF) '[1]')[1] = 1)

Check("compact json", Json.Stringify(Map("a", [1, "b"]), "", "") = '{"a":[1,"b"]}')

; --- store
dir := A_Temp "\pp-unit-" A_TickCount
s := Store(dir)
s.Load()
Check("seed created", FileExist(dir "\notes.json") && s.notes.Length = 3)
FileDelete(dir "\notes.json")
FileAppend('{"notes":[' .
    '{"id":"a","title":"Deploy cmd","text":"npm run deploy -- --prod","tags":["dev","shell"]},' .
    '{"id":"b","text":"Thanks for your email, I will reply soon.","tags":["email"]},' .
    '{"id":"c","title":"Staging URL","text":"https://staging.example.com","tags":["link"],"apps":["chrome.exe"]},' .
    '{"id":"d","title":"Ünïcode","text":"Grüße aus Köln","tags":["de"]}]}', dir "\notes.json", "UTF-8")
s.Load()
Check("load 4 notes", s.notes.Length = 4)
ctx := Map("exe", "notepad.exe", "title", "Untitled")
chrome := Map("exe", "chrome.exe", "title", "Google")

r := Ranker.Rank(s, "DEPLOY", ctx)
Check("case-insensitive", r.Length = 1 && r[1]["id"] = "a")
r := Ranker.Rank(s, "reply soon", ctx)
Check("multi-word anywhere in text", r.Length = 1 && r[1]["id"] = "b")
r := Ranker.Rank(s, "prod", ctx)
Check("match inside a word", r.Length = 1 && r[1]["id"] = "a")
r := Ranker.Rank(s, "shell", ctx)
Check("match on tag", r.Length = 1 && r[1]["id"] = "a")
r := Ranker.Rank(s, "staging", ctx)
Check("app-only note hidden elsewhere", r.Length = 0)
r := Ranker.Rank(s, "staging", chrome)
Check("app-only note shown in its app", r.Length = 1 && r[1]["id"] = "c")
r := Ranker.Rank(s, "köln", ctx)
Check("unicode match", r.Length = 1 && r[1]["id"] = "d")
r := Ranker.Rank(s, "zzzz", ctx)
Check("no match is empty", r.Length = 0)
r := Ranker.Rank(s, "e", ctx, 2)
Check("limit respected", r.Length <= 2)
Check("regex chars are literal", Ranker.Rank(s, "a.c(", ctx).Length = 0)

; --- ranking by use
s2 := Store(dir)
s2.Load()
FileDelete(dir "\notes.json")
FileAppend('{"notes":[{"id":"x","text":"hello world one"},{"id":"y","text":"hello world two"}]}', dir "\notes.json", "UTF-8")
s2.Load()
r := Ranker.Rank(s2, "hello", ctx)
Check("tie keeps file order", r[1]["id"] = "x")
s2.Record("y"), s2.Record("y")
r := Ranker.Rank(s2, "hello", ctx)
Check("used note ranks first", r[1]["id"] = "y")
s3 := Store(dir)
s3.Load()
Check("usage persists", s3.usage.Has("y") && s3.usage["y"]["uses"] = 2)

; --- validation: bad file keeps previous notes
FileDelete(dir "\notes.json")
FileAppend('{"notes":[{"id":"x","text":""}]}', dir "\notes.json", "UTF-8")
Check("empty text rejected", Throws(() => s2.Load()))
Check("notes survive failed reload", s2.notes.Length = 2)
FileDelete(dir "\notes.json")
FileAppend('{"notes":[{"id":"x","text":"a"},{"id":"x","text":"b"}]}', dir "\notes.json", "UTF-8")
Check("duplicate id rejected", Throws(() => s2.Load()))

; --- settings
cfg := Settings.Load(dir "\settings.json")
Check("settings defaults written", cfg["maxResults"] = 5 && FileExist(dir "\settings.json"))
FileDelete(dir "\settings.json")
FileAppend('{"maxResults":99,"minChars":"x","theme":"dark"}', dir "\settings.json", "UTF-8")
cfg := Settings.Load(dir "\settings.json")
Check("settings clamp and fallback", cfg["maxResults"] = 10 && cfg["minChars"] = 2 && cfg["theme"] = "dark")

try DirDelete(dir, 1)
FileAppend("passed=" passed " failed=" failed "`n" report, A_ScriptDir "\unit-results.txt", "UTF-8")
ExitApp(failed)
