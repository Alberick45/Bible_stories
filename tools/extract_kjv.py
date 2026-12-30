"""Extracts every verse of KJV-Bible.pdf into tools/data/kjv.json as {book: {chapter: {verse: text}}}.
Run from the repo root (needs the pypdf package):  py tools/extract_kjv.py
Lists any gap in the verse numbers and checks the last verse of each book."""
import json, re
import pypdf

head = re.compile(r"^((?:[1-3] )?[A-Z][a-z]+(?: of [A-Z][a-z]+)?) (\d+)$")
verse = re.compile(r"^(\d+)\. ?(.*)$")

books = {}
book, c, v = None, 0, 0
for page in pypdf.PdfReader("KJV-Bible.pdf").pages:
    for raw in (page.extract_text() or "").split("\n"):
        line = raw.strip()
        if re.fullmatch(r"\d\.\d{3}", line) or line.startswith(("Powered by TCPDF", "More ebooks")):  # page furniture
            continue
        if not line or line.isdigit():
            continue
        m = head.match(line)
        # a chapter heading is the next chapter of this book, or chapter 1 of a new one
        if m and (int(m.group(2)) == 1 and m.group(1) not in books or m.group(1) == book and int(m.group(2)) == c + 1):
            book, c, v = m.group(1), int(m.group(2)), 0
            books.setdefault(book, {})[c] = {}
            continue
        if book is None or re.fullmatch(r"[A-Z0-9 ]{3,}", line):
            continue          # running page headers and title pages
        m = verse.match(line)
        if m and int(m.group(1)) == v + 1:
            v += 1
            books[book][c][v] = m.group(2).strip()
        elif v:
            books[book][c][v] = (books[book][c][v] + " " + line).strip()

gaps = [f"{b} {n}" for b, chs in books.items() for n, vs in chs.items() if not vs]
print(len(books), "books;", sum(len(vs) for chs in books.values() for vs in chs.values()), "verses;", "empty chapters:", gaps[:10])
for b, n, last in [("Genesis", 50, 26), ("Exodus", 40, 38), ("Leviticus", 27, 34), ("Numbers", 36, 13), ("Deuteronomy", 34, 12),
                   ("Joshua", 24, 33), ("Judges", 21, 25), ("Ruth", 4, 22), ("1 Samuel", 31, 13), ("2 Samuel", 24, 25),
                   ("1 Kings", 22, 53), ("2 Kings", 25, 30), ("1 Chronicles", 29, 30), ("2 Chronicles", 36, 23),
                   ("Ezra", 10, 44), ("Nehemiah", 13, 31), ("Esther", 10, 3), ("Job", 42, 17)]:
    have = len(books.get(b, {}).get(n, {}))
    if have != last:
        print("CHECK", b, n, "has", have, "of", last, "verses")
json.dump(books, open("tools/data/kjv.json", "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
