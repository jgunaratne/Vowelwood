#!/usr/bin/env python3
"""Packs the word list into Packages/VowelwoodCore/Sources/VowelwoodCore/Resources/words.dawg.

The file is little-endian UInt32 values. Value 0 is the index of the first edge
of the root. Every other value is one edge:

  bits 0-4   letter (0 = A)
  bit  5     last edge of its group
  bit  6     a word ends here
  bit  7     ...and it is a common word (used by Easy and Medium)
  bit  8     ...and the computer must not play it
  bits 9-31  index of the first edge of the next group, or 0

Sources: tools/enable1.txt (ENABLE, public domain), a few newer short words,
and tools/common.txt (SCOWL american-english) to mark common words.
"""
import pathlib
import re
import struct

HERE = pathlib.Path(__file__).parent
OUT = HERE.parent / "Packages/VowelwoodCore/Sources/VowelwoodCore/Resources/words.dawg"
NEWER = """qi qis za zas ki kis fe fes oi ew te tes gi gis da das po pos
zen zens emoji emojis blog blogs email emails selfie selfies vlog vlogs wiki
wikis app apps""".split()
# Abbreviations that ENABLE lists as words. Short forms that people say as words
# of their own, such as AD, LAB and APP, stay.
ABBREVIATIONS = set("ok oks emf emfs sec secs gox goxes".split())
# Words spelled like a Roman numeral are left out, with their plurals. MIX stays:
# nobody reads it as 1009.
NUMERAL = re.compile("(?=.)m{0,3}(cm|cd|d?c{0,3})(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})")
NUMERAL_EXCEPTIONS = {"mix"}
# Slurs the computer never plays. People can still play them, as in the word list.
AVOID_STEMS = ("nigger", "faggot", "kike", "spic", "chink", "wetback", "dyke",
               "gook", "wop", "cunt", "retard", "coon", "darkey", "darkie", "darky", "fag", "abo", "yid", "dago", "gyp", "jew")
AVOID_ENDINGS = ("", "s", "es", "y", "ies", "ed", "ing", "ry", "ries")


def main():
    words = {w.strip() for w in (HERE / "enable1.txt").read_text().split()}
    words = {w for w in words | set(NEWER) if w.isalpha() and w.islower() and 2 <= len(w) <= 15}
    numerals = {w for w in words if NUMERAL.fullmatch(w)} - NUMERAL_EXCEPTIONS
    removed = (numerals | {w + "s" for w in numerals} | ABBREVIATIONS) & words
    words -= removed
    print("Left out:", " ".join(sorted(removed)))
    common = set((HERE / "common.txt").read_text().split())
    avoid = {a + b for a in AVOID_STEMS for b in AVOID_ENDINGS}

    root = {}
    for w in words:
        node = root
        for c in w[:-1]:
            node = node.setdefault(c, [0, {}])[1]
        entry = node.setdefault(w[-1], [0, {}])
        entry[0] = 64 | (128 if w in common else 0) | (256 if w in avoid else 0)

    edges, seen = [0], {}

    def pack(node):
        """Returns the index of the group for node, sharing identical groups."""
        if not node:
            return 0
        key = tuple((c, node[c][0], pack(node[c][1])) for c in sorted(node))
        if key not in seen:
            seen[key] = len(edges)
            for i, (c, flags, child) in enumerate(key):
                edges.append(ord(c) - 97 | (32 if i == len(key) - 1 else 0) | flags | child << 9)
        return seen[key]

    edges[0] = pack(root)
    OUT.write_bytes(struct.pack(f"<{len(edges)}I", *edges))

    # Read it back and compare with the list.
    found = set()

    def walk(i, prefix):
        while i:
            e = edges[i]
            w = prefix + chr(97 + (e & 31))
            if e & 64:
                found.add(w)
            walk(e >> 9, w)
            if e & 32:
                break
            i += 1

    walk(edges[0], "")
    assert found == words
    print(f"{len(words)} words ({len(words & common)} common), {OUT.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
