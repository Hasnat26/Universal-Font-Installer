#!/bin/sh
# Full install > check > re-install (must skip) > update > uninstall cycle for the Linux/macOS installer.
# usage: sh tests/shell_lifecycle.sh <interpreter> <script>   e.g.  sh tests/shell_lifecycle.sh zsh install.zsh
set -eu
interp="$1"; script="$2"
export UFI_BASEURL="$(pwd)" UFI_YES=1
export HOME="$(mktemp -d)"; unset XDG_DATA_HOME || true
manifest="$HOME/.local/share/UniversalFontInstaller/manifest.tsv"
run() { UFI_CHOICE="$1" "$interp" "$script"; }
rows() { echo $(( $(wc -l < "$manifest") + 0 )); }

run 5
[ "$(rows)" -gt 0 ] || { echo "FAIL: nothing installed"; exit 1; }
run 6
out=$(run 5)
echo "$out" | grep -q "Installed: 0" || { echo "FAIL: second install did not skip everything"; exit 1; }
run 7
run 8
[ "$(rows)" -eq 0 ] || { echo "FAIL: manifest not empty after uninstall"; exit 1; }
echo "LIFECYCLE OK ($interp $script)"
