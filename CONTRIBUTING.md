# Contributing

Thank you for helping. The rule that matters most: **a small verified catalog beats a large unverified one.**

## Adding a font (checklist)

1. Find the **official upstream source** (author's repository or Google Fonts repository).
2. Confirm the **license allows redistribution** (SIL OFL 1.1, Apache-2.0, MIT or CC0). If unclear, open an issue with the "font-license" template and do not add files.
3. Link files with a **commit-pinned** URL (full 40-character SHA for GitHub raw links).
4. Download the file yourself and compute `sha256` and `size_bytes`.
5. Add the entry to the right `catalog/*.json` file (copy an existing entry), `status: "verified"`.
6. Run `python tests/build_tsv.py` (regenerates `core/fonts.tsv`) and `python tests/validate_catalog.py --verify-hashes`, then open a pull request.

Fonts you cannot verify may be added as `"status": "pending-audit"` with an empty `files` list.

## Scripts

- Keep `.ps1` files ASCII-only (Windows PowerShell 5.1 reads BOM-less UTF-8 as ANSI).
- No new runtime dependencies. The installer must work with what Windows already has.
- Never add telemetry.

## Reporting bugs

Include your Windows version, PowerShell version (`$PSVersionTable`), and the full output.
