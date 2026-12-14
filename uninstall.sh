#!/bin/sh
# Universal Font Installer - uninstaller. Removes ONLY fonts this tool installed.
if [ -f "$(dirname "$0")/install.sh" ] 2>/dev/null; then
  UFI_CHOICE=8 exec sh "$(dirname "$0")/install.sh"
fi
REF="${UFI_REF:-v0.2.0}"
curl -fsSL "https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/$REF/install.sh" | UFI_CHOICE=8 sh
