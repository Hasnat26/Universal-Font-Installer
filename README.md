# Universal Font Installer

**Bangla-First. Secure by Design. One Command Installation.**

[বাংলা README](README.bn.md) · `v0.2.0` (pre-release) · Windows · Linux · macOS · License: MIT

> **Pre-release.** All three installers are tested automatically on real Windows, Linux and macOS runners in GitHub Actions. macOS has not yet been tested on a physical Mac.

## Why

- Bangla DOCX files (including AI-generated ones) break on computers that lack the right fonts.
- Useful Bangla fonts for office documents, posters and slides are hard to find safely.
- Downloading fonts from random sites is risky.

This tool installs **verified** fonts from **official upstream sources**, **checked by SHA-256**, for the **current user only** (no administrator rights).

## Quick install (Windows)

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 | iex
```

### Safer: download, review, then run (recommended)

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

A menu lets you install Bangla Unicode, design or English fonts, install everything recommended, check, update, or uninstall. Uninstall removes **only** fonts this tool installed.

### Linux

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.sh | bash
```

### macOS

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.zsh | zsh
```

Same menu on every platform. No sudo, Python or Node.js needed. Details in [docs/](docs/).

## Catalog

| Category | Verified fonts |
|---|---|
| Bangla Unicode | Noto Sans Bengali, Noto Serif Bengali, Hind Siliguri |
| Bangla design | Anek Bangla, Baloo Da 2, Galada, Atma, Mina, Tiro Bangla |
| English essentials | Inter, Roboto, Open Sans, Lato, Montserrat |
| Legacy (Bijoy/ANSI) | none yet: licenses must be audited first |

Fonts marked `pending-audit` (SolaimanLipi, Kalpurush, Siyam Rupali, Nikosh, SutonnyMJ, ...) are listed but never downloaded until redistribution rights are confirmed.

## Honest limitations

- Installing a font does not fix every DOCX problem: encoding, embedded fonts and Word rendering matter too.
- Installing a legacy ANSI font does not convert ANSI text to Unicode. Conversion is out of scope.
- Avro and Bijoy are keyboard/input software, not fonts. This tool installs no keyboards.
- Several catalog fonts are variable fonts; Word may expose only named instances.

## Security

HTTPS only, SHA-256 + size + header checks, commit-pinned URLs, user-level install, rollback on failure, no telemetry. See [SECURITY.md](SECURITY.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). A font enters the catalog only with a verified source, license and SHA-256.

## License

Installer code: [MIT](LICENSE). Fonts are not in this repository; each keeps its own license (mostly SIL OFL 1.1).
