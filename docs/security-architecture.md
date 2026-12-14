# Security architecture

See [SECURITY.md](../SECURITY.md) for the policy. Design summary:

1. **Catalog** (`catalog/*.json`) is the single source of truth: source, license, pinned URL, SHA-256, size per file.
2. `core/fonts.tsv` is generated from the catalog for the shell installers (no JSON parser needed). CI fails if it drifts.
3. **Download:** HTTPS only, host allow-list, no redirects to other hosts.
4. **Verify before install:** size, TrueType/OpenType header, SHA-256. Any failure aborts the font and rolls it back.
5. **Install:** user-level folders only; never overwrites a file the tool does not own.
6. **Uninstall:** manifest-driven, refuses paths outside the font folder.
7. **CI:** catalog policy checks, weekly re-download of all fonts, real Windows/Linux/macOS lifecycle tests.
