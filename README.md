<div align="center">

<img src="assets/social/social-preview.png" alt="Universal Font Installer: Bangla (Bengali) font installer for Windows, Linux and macOS" width="100%">

# Universal Font Installer — Bangla (Bengali) Fonts in One Command

**Fix missing Bangla fonts in Word and DOCX files on Windows, Linux and macOS.**

[![CI](https://github.com/Hasnat26/Universal-Font-Installer/actions/workflows/validate-catalog.yml/badge.svg)](https://github.com/Hasnat26/Universal-Font-Installer/actions/workflows/validate-catalog.yml)
[![Release](https://img.shields.io/github/v/release/Hasnat26/Universal-Font-Installer?include_prereleases)](https://github.com/Hasnat26/Universal-Font-Installer/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
![Platforms](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS-blue)
[![Open fonts](https://img.shields.io/badge/Catalog-14%20open%20font%20families-168a78)](#fonts)

[Install](#install) · [Fonts](#fonts) · [Features](#features) · [Security](#security) · [FAQ](#faq) · [Contribute](#contributing)

</div>

## বাংলায় সংক্ষেপে

Word বা DOCX ফাইলে বাংলা লেখা ভেঙে যায় বা ফন্ট পাওয়া যায় না? এই টুল এক কমান্ডে Windows, Linux আর macOS-এ বাংলা ফন্ট ইনস্টল করে।
ক্যাটালগে বাংলা আর ইংরেজি মিলিয়ে ১৪টি ওপেন-লাইসেন্স ফন্ট পরিবার আছে, যেমন Noto Sans Bengali আর Hind Siliguri।
প্রতিটি ফন্ট তার নিজের উৎস থেকে HTTPS আর SHA-256 যাচাই করে নামানো হয়। কমান্ডগুলো নিচের Install অংশে আছে।

## Install

**Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 | iex
```

**Linux**

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.sh | bash
```

**macOS**

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.zsh | zsh
```

Pick **5** in the menu for the recommended set, then restart your apps.

<details>
<summary>Prefer to read the script before running it?</summary>

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

</details>

<div align="center"><img src="assets/demo.gif" alt="Terminal demo: installing Bangla and English fonts" width="760"><br><sub>Replay of real output from the Linux installer.</sub></div>

## Why

- A Bangla document looks broken or reflows on a computer that lacks its fonts.
- Good Bangla fonts are scattered, and random download sites are risky.
- Installing fonts one by one is slow.

## Features

- **One command** on Windows, Linux and macOS
- **Verified downloads:** HTTPS, SHA-256, size and file-header checks
- **No admin or sudo:** installs for the current user only
- **Clean uninstall:** removes only what this tool installed
- **Safe failures:** rolls back a failed install
- **No telemetry**, no Python or Node.js needed

## Fonts

14 open-licensed font families:

| Category | Fonts |
|---|---|
| Bangla Unicode | Noto Sans Bengali, Noto Serif Bengali, Hind Siliguri |
| Bangla design | Anek Bangla, Baloo Da 2, Galada, Atma, Mina, Tiro Bangla |
| English | Inter, Roboto, Open Sans, Lato, Montserrat |

<img src="assets/fonts-preview.png" alt="Preview of all Bangla and English fonts in the catalog" width="100%">

## Security

Every file is pinned by commit URL and SHA-256. Scripts are plain text you can read. See [SECURITY.md](SECURITY.md) and the [security design](docs/security-architecture.md).

## FAQ

**Will this fix every broken Bangla DOCX?**
No. It fixes missing-font cases. Encoding, embedded fonts and Word rendering also matter.

**Does it support Bijoy, SutonnyMJ, SolaimanLipi or Kalpurush?**
Not yet. These stay out until their redistribution rights are confirmed. Installing a legacy font would not convert ANSI text to Unicode anyway.

**Does it install Avro or Bijoy keyboards?**
No. It installs fonts only.

**Word does not show the new font. What now?**
Close every Word window and reopen it. See [troubleshooting](docs/troubleshooting.md).

**Is it stable?**
This is a pre-release. It is tested automatically on GitHub's Windows, Linux and macOS runners, but not yet on a physical Mac.

## Documentation

[Windows](docs/windows.md) · [Linux](docs/linux.md) · [macOS](docs/macos.md) · [Font licensing](docs/font-licensing.md) · [Troubleshooting](docs/troubleshooting.md)

## Contributing

Bug reports, font suggestions and license checks are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

If this tool saved your document, a ⭐ helps others find it.

## License

Installer code: [MIT](LICENSE). Fonts are downloaded from upstream and keep their own licenses (mostly SIL OFL 1.1). See [NOTICE.md](NOTICE.md).
