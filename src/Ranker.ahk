#Requires AutoHotkey v2.0
; Combines match score, per-app rules, usage frequency and recency.

class Ranker {
    ; ctx: Map("exe", "chrome.exe", "title", "window title")
    static AppMatches(note, ctx) {
        for a in note["apps"] {
            if InStr(ctx["exe"], a) || InStr(ctx["title"], a)
                return true
        }
        return false
    }

    static Rank(store, query, ctx, limit := 5) {
        tokens := Matcher.Tokens(query)
        scored := []
        for idx, n in store.notes {
            appRule := n["apps"].Length > 0
            appHit := appRule && Ranker.AppMatches(n, ctx)
            if appRule && !appHit
                continue                       ; tagged for other apps only
            if tokens.Length {
                base := Matcher.Score(n, tokens)
                if !base
                    continue
            } else
                base := 1                      ; empty query: browse by usage and app
            s := base + Ranker.UsageBoost(store, n["id"]) + (appHit ? 30 : 0) - idx * 0.001
            scored.Push(Map("note", n, "score", s))
        }
        ; stable insertion sort, highest first (lists are small)
        loop scored.Length - 1 {
            i := A_Index + 1, cur := scored[i], j := i - 1
            while j >= 1 && scored[j]["score"] < cur["score"] {
                scored[j + 1] := scored[j]
                j--
            }
            scored[j + 1] := cur
        }
        out := []
        for r in scored {
            if out.Length >= limit
                break
            n := r["note"]
            out.Push(Map("id", n["id"], "title", n["title"], "text", n["text"],
                "tags", n["tags"], "apps", n["apps"], "score", Round(r["score"], 2)))
        }
        return out
    }

    static UsageBoost(store, id) {
        if !store.usage.Has(id)
            return 0
        u := store.usage[id]
        age := Max(0, DateDiff(A_Now, u["last"], "Seconds")) / 86400
        return Min(Ln(u["uses"] + 1) * 6, 24) + 10 * Exp(-age / 14)
    }
}
