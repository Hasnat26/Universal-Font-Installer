# Changelog

## [Unreleased]

### Added
- Manual release workflow (ZIP and checksums)
- License question issue template
- Word compatibility sample documents

### Changed
- Redesigned English README with banner, demo and font preview; removed the Bangla README

## [0.2.0] - Unreleased (pre-release)

### Added
- Linux (`install.sh`) and macOS (`install.zsh`) installers with the same menu, verification, rollback and manifest-based uninstall
- `core/fonts.tsv` (generated from the catalog) so shell installers need no JSON parser
- Lifecycle tests on Linux and macOS runners; docs for Windows, Linux, macOS, security architecture, troubleshooting
- `.gitattributes` to keep shell scripts on LF line endings

### Fixed
- The installer's placeholder check also fired after `set-username` had run, blocking every install
- zsh deleted the temporary folder early (EXIT trap fired when a function returned)


## [0.1.0] - Unreleased (pre-release)

### Added
- Windows installer and uninstaller (user-level, SHA-256 verified, rollback, manifest-based uninstall)
- Catalog: 3 Bangla Unicode, 6 Bangla design, 5 English fonts verified; others listed as `pending-audit`
- Catalog validator and GitHub Actions workflow (including a real Windows smoke test)
- README, SECURITY.md, CONTRIBUTING.md

### Not yet
- Linux and macOS installers
- Release workflow with published checksums
