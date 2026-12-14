# Windows

Requires Windows 10 version 1809 (build 17763) or newer and Windows PowerShell 5.1 or PowerShell 7. No administrator rights.

- Fonts go to `%LOCALAPPDATA%\Microsoft\Windows\Fonts` and are registered under `HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts`.
- The list of installed files is `%LOCALAPPDATA%\UniversalFontInstaller\manifest.json`. Uninstall removes only these.
- Automation: set `UFI_CHOICE` (1-8), `UFI_YES=1`, `UFI_DRYRUN=1` before running `install.ps1`.
- If scripts are blocked, run: `powershell -ExecutionPolicy Bypass -File .\install.ps1`.
