# macOS

Uses the tools macOS already ships (`curl`, `awk`, `shasum`, `zsh`). No Homebrew, no sudo.

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.zsh | zsh
```

- Fonts go to `~/Library/Fonts`. Restart apps (Word, Pages) to see them.
- The manifest is `~/.local/share/UniversalFontInstaller/manifest.tsv`.
- Status: tested automatically on a GitHub macOS runner, not yet on a physical Mac. Please report issues.
