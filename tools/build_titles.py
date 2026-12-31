"""Builds godot/data/lang/titles.json, {english: [fr, es, pt, tw]}, for chapter headings, references and book names.
The headings are ours (tools/data/titles.txt); the book names come from the same published Bibles as the scripture.

Put the USFM zips in a folder outside the project (https://ebible.org/Scriptures/<id>_usfm.zip), then:
    py -I tools/build_titles.py <that folder>
"""
import json, os, re, sys, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIBLES = ["fraLSG", "spaRV1909", "porbrbsl", "twiasante"]

def read(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()

story = json.loads(read("godot/data/story.json"))
books = list(json.loads(read("tools/data/kjv.json")))
block = read("godot/scripts/game_state.gd")
block = block[block.index("const CHAPTER_TITLES"):]
written = dict(re.findall(r'"(\w+)": "([^"]+)"', block[:block.index("}")]))
headings = [written.get(c, story["titles"].get(c, c)).split(" — ") for c in story["order"]]

def book_names(folder, bible):
    """{English book name: theirs}, from each book file's table-of-contents line."""
    z = zipfile.ZipFile(os.path.join(folder, bible + "_usfm.zip"))
    found = {}
    codes = ("GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS "
             "JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT "
             "PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV").split()
    assert len(codes) == len(books)
    for name in z.namelist():
        if name.endswith(".usfm"):
            head = z.read(name).decode("utf-8-sig")[:2000]
            code = re.search(r"\\id (\w{3})", head)
            toc = re.search(r"\\toc2 (.+)", head) or re.search(r"\\h (.+)", head)
            if code and toc and code[1] in codes:
                found[books[codes.index(code[1])]] = toc[1].strip()
    assert len(found) == len(books), (bible, sorted(set(books) - set(found)))
    return found

def main(folder):
    names = [book_names(folder, b) for b in BIBLES]
    ours = {}
    for line in read("tools/data/titles.txt").splitlines():
        if line and not line.startswith("#"):
            english, fr, es, pt = line.split("|")
            ours[english] = [fr, es, pt]
    english_names = sorted(books + ["Psalm"], key=len, reverse=True)
    pattern = re.compile(r"(?<![A-Za-z])(%s)(?![A-Za-z])" % "|".join(re.escape(n) for n in english_names))
    out = {}
    for n in books:
        out[n] = [names[i][n] for i in range(4)]
    for heading in headings:
        title = heading[0]
        if title not in ours:
            print("no translation for", title)
            continue
        out[title] = ours[title] + [title]          # Twi headings wait for a Twi speaker
        if len(heading) > 1:
            ref = heading[1]
            said = []
            for i in range(4):
                text = pattern.sub(lambda m: names[i]["Psalms" if m[1] == "Psalm" else m[1]], ref)
                said.append(text.replace(" and ", [" et ", " y ", " e ", " ne "][i]))
            out[ref] = said
    path = os.path.join(ROOT, "godot", "data", "lang", "titles.json")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(out, f, ensure_ascii=False, indent=0, sort_keys=True)
    print(len(out), "headings, references and book names")

if __name__ == "__main__":
    main(sys.argv[1])
