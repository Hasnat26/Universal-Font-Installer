#!/usr/bin/env python3
"""Generate core/fonts.tsv (used by the Linux/macOS installers) from catalog/*.json.

  python tests/build_tsv.py          # write core/fonts.tsv
  python tests/build_tsv.py --check  # fail if core/fonts.tsv is out of date
"""
import glob, json, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "core", "fonts.tsv")

def build():
    lines = ["# category\tid\tfamily\tlicense\trecommended\tfilename\tdisplay_name\turl\tsha256\tsize_bytes",
             "# GENERATED from catalog/*.json by tests/build_tsv.py - do not edit by hand"]
    for p in sorted(glob.glob(os.path.join(ROOT, "catalog", "*.json"))):
        cat = json.load(open(p, encoding="utf-8"))
        for f in cat["fonts"]:
            if f["status"] != "verified":
                continue
            for x in f["files"]:
                row = [f["category"], f["id"], f["family"], f["license"], "1" if f.get("recommended") else "0",
                       x["filename"], x["display_name"], x["url"], x["sha256"], str(x["size_bytes"])]
                assert all("\t" not in c and c for c in row), row
                lines.append("\t".join(row))
    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    text = build()
    if "--check" in sys.argv:
        cur = open(OUT, encoding="utf-8", newline="").read() if os.path.exists(OUT) else ""
        if cur.replace("\r\n", "\n") != text:
            print("core/fonts.tsv is out of date. Run: python tests/build_tsv.py"); sys.exit(1)
        print("core/fonts.tsv is in sync.")
    else:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        open(OUT, "w", encoding="utf-8", newline="\n").write(text)
        print("wrote", OUT, text.count("\n") - 2, "file rows")
