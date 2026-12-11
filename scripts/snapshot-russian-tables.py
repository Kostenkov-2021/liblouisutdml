#!/usr/bin/env python3
"""Snapshot the include closure of the Russian regression-test tables.

Usage: python3 scripts/snapshot-russian-tables.py /path/to/liblouis-3.40.0/tables
Run from the liblouisutdml source directory. Source files retain their licenses.
"""

import hashlib
from pathlib import Path
import shutil
import sys


def main():
    source = Path(sys.argv[1]).resolve(strict=True)
    target = Path("tests/russian_math/tables")
    target.mkdir(parents=True, exist_ok=True)
    pending = ["ru-litbrl.ctb", "unicode.dis", "braille-patterns.cti"]
    copied = set()
    while pending:
        name = pending.pop()
        if name in copied:
            continue
        path = (source / name).resolve(strict=True)
        if path.parent != source:
            raise ValueError(f"Table outside the source directory: {name}")
        shutil.copyfile(path, target / name)
        copied.add(name)
        for line in path.read_text(encoding="utf-8-sig").splitlines():
            fields = line.split("#", 1)[0].split()
            if fields and fields[0] == "include":
                pending.append(fields[1])
    manifest = "".join(
        f"{hashlib.sha256((target / name).read_bytes()).hexdigest()}  {name}\n"
        for name in sorted(copied)
    )
    (target / "SHA256SUMS").write_text(manifest, encoding="ascii")
    print("\n".join(sorted(copied)))


if __name__ == "__main__":
    main()
