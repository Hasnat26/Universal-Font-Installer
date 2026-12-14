# Linux

Needs `curl` (or `wget`), `awk`, and `sha256sum` (or `shasum`/`openssl`). No sudo, no Python.

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.sh | bash
```

- Fonts go to `~/.local/share/fonts/UniversalFontInstaller/` and `fc-cache` is refreshed.
- The manifest is `~/.local/share/UniversalFontInstaller/manifest.tsv`.
- Check that a font is visible: `fc-list | grep -i "Hind Siliguri"`.
- Automation: `UFI_CHOICE=5 UFI_YES=1 sh install.sh`.
