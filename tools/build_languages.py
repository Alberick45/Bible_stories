"""Builds godot/data/lang/<code>.json: every narration line and scripture verse of the game, keyed by its English (KJV)
text, with the same verses taken word for word from a published Bible. Nothing here is translated by us.

Get the "VPL" zips into a folder outside the project, then:   py -I tools/build_languages.py <that folder>
  https://ebible.org/Scriptures/fraLSG_vpl.zip     Louis Segond 1910            (public domain)
  https://ebible.org/Scriptures/spaRV1909_vpl.zip  Reina-Valera 1909            (public domain)
  https://ebible.org/Scriptures/porbrbsl_vpl.zip   Biblia Portuguesa Mundial    (public domain)
  https://ebible.org/Scriptures/twiasante_vpl.zip  Biblica Open Asante Twi      (CC BY-SA 4.0, (c) Biblica, Inc.)
Run it again after story.json changes.
"""
import bisect, json, os, re, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCES = {"fr": "fraLSG", "es": "spaRV1909", "pt": "porbrbsl", "tw": "twiasante"}
# eBible's book codes, in the order of kjv.json
CODES = ("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SOL ISA JER LAM EZE DAN HOS JOE AMO "
         "OBA JON MIC NAH HAB ZEP HAG ZEC MAL MAT MAR LUK JOH ACT ROM 1CO 2CO GAL EPH PHI COL 1TH 2TH 1TI 2TI TIT PHM HEB JAM 1PE "
         "2PE 1JO 2JO 3JO JUD REV").split()

def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)

kjv = load(os.path.join(ROOT, "tools", "data", "kjv.json"))
story = load(os.path.join(ROOT, "godot", "data", "story.json"))
books = list(kjv)
assert len(books) == len(CODES) == 66

def norm(t):
    return re.sub(r"[^a-z]", "", t.lower())

# the whole KJV as one run of letters, remembering where every verse begins
starts, where, parts, size = [], [], [], 0
for b in books:
    for ch in kjv[b]:
        for v, t in kjv[b][ch].items():
            n = norm(t)
            starts.append(size)
            where.append((b, int(ch), int(v)))
            parts.append(n)
            size += len(n)
whole = "".join(parts)

def whole_quote(text, title, ref):
    """The KJV verses a line quotes, or None. Where the same words appear twice, the chapter's own book and verse win."""
    n = norm(text)
    if len(n) < 8:
        return None
    hits, i = [], whole.find(n)
    while i >= 0 and len(hits) < 40:
        a = bisect.bisect_right(starts, i) - 1
        z = bisect.bisect_right(starts, i + len(n) - 1) - 1
        hits.append(where[a:z + 1])
        i = whole.find(n, i + 1)
    if not hits:
        return None
    at = re.search(r"(\d+):(\d+)", ref or "")
    def score(h):
        b, c, v = h[0]
        return (bool(at) and c == int(at[1]) and v == int(at[2])) * 4 + (b in title or b.rstrip("s") in title) * 2
    return max(hits, key=score)

def verses_of(text, title, ref):
    """As above, and for a line that skips words or changes a few: the verses its longer phrases come from, when they
    lie together in one chapter and cover at least half of the line."""
    got = whole_quote(text, title, ref)
    if got:
        return got
    pieces = [p for p in re.split(r"\.\.\.|…|[.;:?!\"“”,]", text) if len(norm(p)) >= 14]
    by_chapter = {}
    for p in pieces:
        for b, c, v in whole_quote(p, title, ref) or []:
            vs, covered = by_chapter.setdefault((b, c), (set(), []))
            vs.add(v)
            if p not in covered:
                covered.append(p)
    if not by_chapter:
        return None
    (b, c), (vs, covered) = max(by_chapter.items(), key=lambda kv: (sum(len(norm(p)) for p in kv[1][1]), kv[0][0] in title))
    if sum(len(norm(p)) for p in covered) < len(norm(text)) * 0.5 or len(vs) > 6:
        return None
    return [(b, c, v) for v in sorted(vs)]

def read_bible(folder, name):
    z = zipfile.ZipFile(os.path.join(folder, name + "_vpl.zip"))
    text = z.read(next(f for f in z.namelist() if f.endswith("_vpl.txt"))).decode("utf-8-sig")
    out = {}
    for line in text.splitlines():
        m = re.match(r"(\w{3}) (\d+):(\d+)\s*(.*)", line)
        if m:
            out.setdefault(m[1], {}).setdefault(int(m[2]), {})[int(m[3])] = m[4].strip()
    return out

def renumber(bible, code, book):
    """Where each KJV verse of a book sits in another Bible's numbering (Psalm titles, moved chapter breaks)."""
    theirs = bible[CODES[books.index(book)]]
    ours = {int(c): len(v) for c, v in kjv[book].items()}
    out = {}
    differing = [c for c in ours if len(theirs.get(c, {})) != ours[c]]
    for c, total in ours.items():
        have = theirs.get(c, {})
        for v in range(1, total + 1):
            out[(c, v)] = [(c, v)]
        if book == "Psalms" and len(have) > total:          # the psalm's title is counted as a verse or two
            for v in range(1, total + 1):
                out[(c, v)] = [(c, v + len(have) - total)]
        elif len(have) > total and c + 1 not in differing and c - 1 not in differing:
            out[(c, total)] = [(c, k) for k in range(total, len(have) + 1)]
    if book != "Psalms":          # a chapter break in a different place: count straight through the chapters concerned
        group = []
        for c in sorted(differing) + [None]:
            if group and (c is None or c != group[-1] + 1):
                a = [(g, v) for g in group for v in range(1, ours[g] + 1)]
                b = [(g, v) for g in group for v in sorted(theirs.get(g, {}))]
                if len(group) > 1 and len(a) == len(b):
                    out.update({x: [y] for x, y in zip(a, b)})
                group = []
            if c is not None:
                group.append(c)
    if code == "pt" and book == "Romans":          # the closing praise is printed at the end of chapter 14
        for v in (25, 26, 27):
            out[(16, v)] = [(14, v - 1)]
    return out

def main(folder):
    lines = []          # (english, chapter title, reference)
    for cid in story["order"]:
        title = story["titles"].get(cid, "") + " " + story["scripture"].get(cid, {}).get("label", "")
        for beat in story["chapters"][cid]:
            if beat["type"] == "narrative":
                lines.append((beat["text"], title, beat.get("ref")))
        for verse in story["scripture"].get(cid, {}).get("verses", []):
            lines.append((verse["t"], title, verse.get("v")))
    found = {}
    for text, title, ref in lines:
        if text not in found:
            found[text] = verses_of(text, title, ref)
    os.makedirs(os.path.join(ROOT, "godot", "data", "lang"), exist_ok=True)
    for code, name in SOURCES.items():
        bible = read_bible(folder, name)
        maps, out = {}, {}
        for text, verses in found.items():
            if verses is None:
                continue
            got = []
            for b, c, v in verses:
                if b not in maps:
                    maps[b] = renumber(bible, code, b)
                book = bible[CODES[books.index(b)]]
                for tc, tv in maps[b][(c, v)]:
                    t = book.get(tc, {}).get(tv, "")
                    if t and t not in got:
                        got.append(t)
            if got:
                said = " ".join(got)
                if code == "pt":
                    said = re.sub(r" +([,.])", r"\1", said)          # spaces left where footnotes were taken out
                out[text] = said
        path = os.path.join(ROOT, "godot", "data", "lang", code + ".json")
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(out, f, ensure_ascii=False, indent=0, sort_keys=True)
        print(code, len(out), "of", len(found), "lines,", os.path.getsize(path) // 1024, "KB")
    missing = [t for t, v in found.items() if v is None]
    print("left in English:", len(missing))
    for t in missing[:12]:
        print("  ", t[:100])

if __name__ == "__main__":
    main(sys.argv[1])
