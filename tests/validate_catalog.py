#!/usr/bin/env python3
"""Validate catalog/*.json. Standard library only.

Usage:
  python tests/validate_catalog.py                  # structure and policy checks
  python tests/validate_catalog.py --verify-hashes  # also download every file and verify SHA-256
"""
import glob, hashlib, json, os, re, sys, urllib.parse, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ALLOWED_HOSTS = {"raw.githubusercontent.com", "github.com", "release-assets.githubusercontent.com"}
ALLOWED_LICENSES = {"OFL-1.1", "Apache-2.0", "MIT", "CC0-1.0"}
CATEGORIES = {"bangla-unicode", "bangla-design", "bangla-legacy", "english-essential"}
FILENAME = re.compile(r"^[A-Za-z0-9._-]+\.(ttf|otf)$")
SHA = re.compile(r"^[0-9a-f]{64}$")
COMMIT_IN_URL = re.compile(r"/[0-9a-f]{40}/")
MAX = 25 * 1024 * 1024
errors = []

def err(msg):
    errors.append(msg)

def check_font(cat_name, font, seen_ids, seen_files):
    fid = font.get("id", "<missing id>")
    where = f"{cat_name}:{fid}"
    for key in ("id", "family", "category", "encoding", "license", "status", "files"):
        if key not in font:
            err(f"{where}: missing '{key}'")
    if fid in seen_ids:
        err(f"{where}: duplicate id")
    seen_ids.add(fid)
    if font.get("category") != cat_name or font.get("category") not in CATEGORIES:
        err(f"{where}: category mismatch")
    status = font.get("status")
    files = font.get("files", [])
    if status == "pending-audit":
        if files:
            err(f"{where}: pending-audit fonts must not list files")
        if font.get("recommended"):
            err(f"{where}: pending-audit fonts cannot be recommended")
        return
    if status != "verified":
        err(f"{where}: status must be 'verified' or 'pending-audit'")
        return
    if font.get("license") not in ALLOWED_LICENSES:
        err(f"{where}: license '{font.get('license')}' is not in the allowed list")
    if not str(font.get("license_url", "")).startswith("https://"):
        err(f"{where}: license_url must be https")
    if not files:
        err(f"{where}: verified font has no files")
    for f in files:
        fw = f"{where}/{f.get('filename')}"
        if not FILENAME.match(f.get("filename", "")):
            err(f"{fw}: unsafe or invalid filename")
        if f.get("filename") in seen_files:
            err(f"{fw}: filename used twice")
        seen_files.add(f.get("filename"))
        if not f.get("display_name"):
            err(f"{fw}: missing display_name")
        if not SHA.match(f.get("sha256", "")):
            err(f"{fw}: sha256 must be 64 lowercase hex characters")
        size = f.get("size_bytes")
        if not isinstance(size, int) or size <= 0 or size > MAX:
            err(f"{fw}: invalid size_bytes")
        u = urllib.parse.urlparse(f.get("url", ""))
        if u.scheme != "https" or u.hostname not in ALLOWED_HOSTS:
            err(f"{fw}: url must be https on an allowed host")
        if u.hostname == "raw.githubusercontent.com" and not COMMIT_IN_URL.search(u.path):
            err(f"{fw}: raw GitHub URLs must be pinned to a full commit SHA, not a branch")

def verify_hashes(catalogs):
    for name, cat in catalogs:
        for font in cat["fonts"]:
            for f in font.get("files", []):
                with urllib.request.urlopen(f["url"], timeout=120) as r:
                    data = r.read()
                if len(data) != f["size_bytes"]:
                    err(f"{name}:{font['id']}/{f['filename']}: size {len(data)} != {f['size_bytes']}")
                if hashlib.sha256(data).hexdigest() != f["sha256"]:
                    err(f"{name}:{font['id']}/{f['filename']}: SHA-256 mismatch")
                if data[:4] not in (b"\x00\x01\x00\x00", b"OTTO", b"true"):
                    err(f"{name}:{font['id']}/{f['filename']}: not a TrueType/OpenType file")
                print(f"verified {f['filename']}")

def main():
    catalogs = []
    seen_ids, seen_files = set(), set()
    paths = sorted(glob.glob(os.path.join(ROOT, "catalog", "*.json")))
    if not paths:
        err("no catalog files found")
    for p in paths:
        name = os.path.splitext(os.path.basename(p))[0]
        with open(p, "rb") as fh:
            raw = fh.read()
        if raw.startswith(b"\xef\xbb\xbf"):
            err(f"{name}: file must not start with a UTF-8 BOM")
        cat = json.loads(raw.decode("utf-8"))
        if cat.get("schema_version") != 1 or cat.get("catalog") != name:
            err(f"{name}: bad schema_version or catalog name")
        for font in cat.get("fonts", []):
            check_font(name, font, seen_ids, seen_files)
        catalogs.append((name, cat))
    if "--verify-hashes" in sys.argv:
        verify_hashes(catalogs)
    # Scripts must stay ASCII-only so Windows PowerShell 5.1 reads them correctly.
    for ps in glob.glob(os.path.join(ROOT, "*.ps1")) + glob.glob(os.path.join(ROOT, "tools", "*.ps1")):
        data = open(ps, "rb").read()
        if any(b > 127 for b in data):
            err(f"{os.path.basename(ps)}: contains non-ASCII characters")
    if errors:
        print("\nFAILED:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    total = sum(len(c["fonts"]) for _, c in catalogs)
    print(f"OK: {len(catalogs)} catalogs, {total} font entries.")

if __name__ == "__main__":
    main()
