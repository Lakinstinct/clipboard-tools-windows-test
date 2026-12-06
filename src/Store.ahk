#Requires AutoHotkey v2.0
; Notes store. notes.json is user-edited (never rewritten by the engine after seeding).
; Usage counters live in usage.json, written atomically.
;
; notes.json: {"version":1,"notes":[{"id":"x","title":"opt","text":"pasted text","tags":["a"],"apps":["chrome.exe"]}]}

class Store {
    __New(dir) {
        this.dir := dir
        this.notesPath := dir "\notes.json"
        this.usagePath := dir "\usage.json"
        this.notes := []
        this.usage := Map()
        this.stamp := ""
    }

    Load() {
        DirCreate(this.dir)
        if !FileExist(this.notesPath)
            FileAppend(Store.SeedJson(), this.notesPath, "UTF-8")
        doc := Json.Parse(FileRead(this.notesPath, "UTF-8"))
        if !(doc is Map) || !doc.Has("notes") || !(doc["notes"] is Array)
            throw Error('notes.json needs {"notes":[...]}')
        list := [], seen := Map()
        for i, raw in doc["notes"] {
            if !(raw is Map) || !raw.Has("text") || Trim(String(raw["text"])) = ""
                throw Error("note #" i " has no text")
            id := raw.Has("id") ? String(raw["id"]) : "n" i
            if seen.Has(id)
                throw Error("duplicate note id '" id "'")
            seen[id] := 1
            list.Push(Map(
                "id", id,
                "title", raw.Has("title") ? String(raw["title"]) : "",
                "text", String(raw["text"]),
                "tags", Store.StrList(raw, "tags"),
                "apps", Store.StrList(raw, "apps")))
        }
        this.notes := list           ; only replaced when the whole file is valid
        this.LoadUsage()
        this.stamp := FileGetTime(this.notesPath, "M")
    }

    static StrList(raw, key) {
        out := []
        if raw.Has(key) && raw[key] is Array
            for v in raw[key]
                if Trim(String(v)) != ""
                    out.Push(Trim(String(v)))
        return out
    }

    LoadUsage() {
        this.usage := Map()
        if !FileExist(this.usagePath)
            return
        try {
            doc := Json.Parse(FileRead(this.usagePath, "UTF-8"))
            for id, u in doc
                if u is Map && u.Has("uses") && u.Has("last")
                    this.usage[id] := Map("uses", Integer(u["uses"]), "last", String(u["last"]))
        } catch {
            ; corrupt usage file: keep a copy and start fresh, never block the user
            try FileMove(this.usagePath, this.usagePath ".bad", 1)
            this.usage := Map()
        }
    }

    Record(id) {
        u := this.usage.Has(id) ? this.usage[id] : Map("uses", 0, "last", A_Now)
        u["uses"] += 1
        u["last"] := A_Now
        this.usage[id] := u
        tmp := this.usagePath ".tmp"
        try FileDelete(tmp)
        FileAppend(Json.Stringify(this.usage), tmp, "UTF-8")
        FileMove(tmp, this.usagePath, 1)
    }

    ; true when notes.json changed on disk since last load
    Changed() => FileExist(this.notesPath) && FileGetTime(this.notesPath, "M") != this.stamp

    Find(id) {
        for n in this.notes
            if n["id"] = id
                return n
        return ""
    }

    static SeedJson() => '
    (
{
  "version": 1,
  "notes": [
    { "id": "welcome", "title": "Welcome", "text": "Edit notes.json to add your own snippets.", "tags": ["help"] },
    { "id": "sig", "title": "Email signature", "text": "Best regards,\nLakshan", "tags": ["email", "signature"] },
    { "id": "gh", "title": "GitHub profile", "text": "https://github.com/", "tags": ["link", "github"], "apps": ["chrome.exe", "msedge.exe", "firefox.exe"] }
  ]
}
    )'
}
