#!/usr/bin/env python3
"""Turn a plain-text edition into Resources/scripture.tsv (book, chapter, verse, text).

Usage: import_text.py [input.txt]
With no input it downloads Project Gutenberg eBook 17 as PREVIEW TEXT ONLY:
that file has wording newer than 1920, so it must be replaced before release.
"""
import http.client
import pathlib
import re
import sys
import time
import urllib.request

BOOKS = ["1 Nephi", "2 Nephi", "Jacob", "Enos", "Jarom", "Omni", "Words of Mormon",
         "Mosiah", "Alma", "Helaman", "3 Nephi", "4 Nephi", "Mormon", "Ether", "Moroni"]
NUMBERED = re.compile(r"(?<![\d:])(\d{1,3}):(\d{1,2})(?![\d:]) ")
NAMES = "|".join(sorted(BOOKS, key=len, reverse=True))
HEADING = re.compile(r"^(?:THE BOOK OF |THE )?(%s)( Chapter \d+)?$" % NAMES, re.IGNORECASE)
# Title pages between books; their text must not stick to the previous verse.
TITLE = re.compile(r"^(THE (FIRST|SECOND|THIRD|FOURTH) BOOK OF NEPHI|(THIRD|FOURTH) NEPHI|THIRD BOOK OF NEPHI|THE BOOK OF [A-Z ]+|THE WORDS OF MORMON)\b")
PREFIX = re.compile(r"^(%s) (?=\d+:\d+ )" % NAMES)
INLINE_PREFIX = re.compile(r"(?<=[.;:!?] )(%s) (?=\d+:\d+)" % NAMES)
CANONICAL = {b.upper(): b for b in BOOKS}


def parse(raw):
    body = raw.split("*** START OF", 1)[-1].split("*** END OF", 1)[0]
    verses, book, current, buffer = {}, None, None, []

    def flush():
        if current and buffer:
            text = " ".join(" ".join(buffer).split())
            verses.setdefault(current, text)
        buffer.clear()

    for line in body.splitlines():
        line = line.strip()
        prefix = PREFIX.match(line)
        if prefix:
            flush()
            book, current = prefix.group(1), None
            line = line[prefix.end():]
        heading = HEADING.match(line)
        if not heading and TITLE.match(line):
            flush()
            book, current = None, None
            continue
        if heading:
            flush()
            book, current = CANONICAL[heading.group(1).upper()], None
            continue
        if not line:
            continue
        if book is None:
            continue
        pieces = NUMBERED.split(INLINE_PREFIX.sub("", line) + " ")
        if current:
            buffer.append(pieces[0])
        for i in range(1, len(pieces), 3):
            flush()
            current = (book, int(pieces[i]), int(pieces[i + 1]))
            buffer.append(pieces[i + 2])
    flush()
    return verses


SOURCES = [
    "https://www.gutenberg.org/cache/epub/17/pg17.txt",
    "https://gutenberg.pglaf.org/cache/epub/17/pg17.txt",
]


def download():
    """The text, trying each source a few times: build machines sometimes fail to look one up."""
    error = None
    for attempt in range(3):
        for url in SOURCES:
            try:
                with urllib.request.urlopen(url, timeout=60) as response:
                    return response.read().decode("utf-8-sig")
            except (OSError, http.client.HTTPException) as failure:
                error = failure
                print(f"{url}: {failure}", file=sys.stderr, flush=True)
        time.sleep(20 * (attempt + 1))
    sys.exit(f"Could not download the text: {error}")


def main():
    if len(sys.argv) > 1:
        raw = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8-sig")
    else:
        raw = download()
    verses = parse(raw)
    missing = [b for b in BOOKS if not any(k[0] == b for k in verses)]
    if missing or len(verses) < 6000:
        sys.exit(f"Only {len(verses)} verses; missing books: {missing}")
    out = pathlib.Path(__file__).resolve().parent.parent / "Resources" / "scripture.tsv"
    out.parent.mkdir(exist_ok=True)
    order = sorted(verses, key=lambda k: (BOOKS.index(k[0]), k[1], k[2]))
    out.write_text("".join(f"{b}\t{c}\t{v}\t{verses[(b, c, v)]}\n" for b, c, v in order), encoding="utf-8")
    print(f"Wrote {len(order)} verses to {out}")


if __name__ == "__main__":
    main()
