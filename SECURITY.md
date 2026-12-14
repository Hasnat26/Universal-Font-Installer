# Security Policy

## Reporting a vulnerability

Please report security problems **privately** using GitHub's "Report a vulnerability" button (Security tab > Advisories). Do not open a public issue for vulnerabilities. We aim to acknowledge reports within 7 days.

## Security model

| Control | How it works |
|---|---|
| Trusted sources only | Catalog URLs must be HTTPS on an allow-listed host. GitHub raw URLs must be pinned to a full commit SHA, never a branch. |
| Integrity | Every font file is checked for exact size, TrueType/OpenType header and SHA-256 before installation. Any mismatch aborts that font. |
| Fonts are untrusted input | A `.ttf` extension proves nothing, so content is validated, not just the name. |
| Least privilege | Installs to the current user's font folder. No administrator rights. |
| Rollback | A failed font is removed again, restoring any previous file. |
| Safe uninstall | Only files recorded in the manifest are removed, and only inside the user font folder. |
| Privacy | No telemetry, analytics or network calls other than downloading catalog and fonts. |
| Transparency | Plain, readable scripts. No obfuscation. Scripts are ASCII-only (checked in CI). |
| Continuous checks | CI validates the catalog, re-downloads every font to re-verify hashes weekly, and smoke-tests the installer on a real Windows runner. |

## Trust anchor and limits

The catalog (including hashes) lives in this repository, so you are trusting this repository's maintainers and GitHub. Piping a remote script into `iex` runs whatever the URL serves. To reduce risk:

- Use the version-pinned URL (a tag such as `v0.1.0`), not `main`.
- Prefer the "download, review, then run" method in the README.
- Checksums for each tagged release are published with the release (planned for the release workflow).

This pre-release has not had an independent security audit.

## Font licensing

The MIT license covers installer code only. Each font keeps its own license. A font is added to the catalog only after its source, license and redistribution rights are verified.
