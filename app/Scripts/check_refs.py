#!/usr/bin/env python3
"""Every verse the app quotes by reference must exist in the bundled text. Run after import_text.py."""
import pathlib, re, sys

app = pathlib.Path(__file__).resolve().parent.parent
have = set()
for line in (app / 'Resources/scripture.tsv').read_text(encoding='utf-8').splitlines():
    book, chapter, verse = line.split('\t')[:3]
    have.add(f'{book} {chapter}:{verse}')

wanted = re.findall(r'"((?:[1-4] )?[A-Z][A-Za-z ]+ \d+:\d+)"', (app / 'Shared/VerseOfDay.swift').read_text())
events = (app / 'AtlasCore/Sources/AtlasCore/Timeline.swift').read_text()
wanted += [f'{b} {c}:{v}' for b, c, v in re.findall(r'book: "([^"]+)", chapter: (\d+), keyVerse: (\d+)', events)]

missing = sorted(set(wanted) - have)
if missing or len(wanted) < 30:
    sys.exit(f'missing verses: {missing} (checked {len(wanted)})')
print(f'{len(wanted)} quoted verses found')
