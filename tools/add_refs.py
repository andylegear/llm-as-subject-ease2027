"""Append BibTeX entries from the verified background base to references.bib, skipping keys already present.

Usage: python tools/add_refs.py key1 key2 ...
"""
import re
import sys
from pathlib import Path

PAPER = Path(__file__).resolve().parents[1]
SOURCE = PAPER.parent / "manusResearch" / "output_prompt1" / "REFERENCES.bib"
TARGET = PAPER / "references.bib"

# Known metadata errors in the source base, verified against the publisher.
FIXES = {"ko2015practical": [(r"year\s*=\s*\{2013\}", "year      = {2015}")]}


def entries(text):
    for block in re.split(r"\n(?=@)", text):
        m = re.match(r"\s*@\w+\{([^,]+),", block)
        if m:
            yield m.group(1).strip(), block.strip()


existing = TARGET.read_text(encoding="utf-8") if TARGET.exists() else ""
have = {k for k, _ in entries(existing)}
source = dict(entries(SOURCE.read_text(encoding="utf-8")))

added = []
for key in sys.argv[1:]:
    if key in have:
        continue
    if key not in source:
        print(f"NOT FOUND: {key}")
        continue
    block = source[key]
    for pattern, repl in FIXES.get(key, []):
        block = re.sub(pattern, repl, block)
    existing = existing.rstrip() + "\n\n" + block + "\n"
    added.append(key)

TARGET.write_text(existing.lstrip(), encoding="utf-8")
print("added:", ", ".join(added) or "none")
