# Troubleshooting

| Problem | Fix |
|---|---|
| "This copy still contains the placeholder username" | Run `tools\set-username.ps1 -Username <your-github-name>` once after copying the project. |
| Script blocked on Windows | `powershell -ExecutionPolicy Bypass -File .\install.ps1` |
| Fonts not visible in Word | Fully close and reopen Word. Check with menu option 6. |
| Variable font shows only one weight | Use a static family (Hind Siliguri, Lato) in Word. |
| "SHA-256 mismatch" | The download was altered or corrupted. Nothing was installed. Retry; if it persists, open an issue. |
| "could not remove ... in use" | Close apps or sign out, then run uninstall again. |
| Linux: font not listed | `fc-cache -f` then `fc-list | grep -i <name>` |
