#!/bin/sh
# Universal Font Installer - Linux and macOS installer (v0.2.0, pre-release)
#
# Bangla-First. Secure by Design. One Command Installation.
#  - Installs fonts for the CURRENT USER only. No sudo.
#  - Every font is downloaded over HTTPS from a pinned upstream URL and verified
#    by size, file header and SHA-256 BEFORE it is installed.
#  - Only fonts installed by this tool are ever removed (manifest.tsv).
#  - No telemetry. Plain, readable POSIX shell (works in sh, bash and zsh).
#
# Optional environment variables: UFI_CHOICE (1-8), UFI_YES=1, UFI_DRYRUN=1,
# UFI_REF (git tag), UFI_BASEURL (URL or local folder, for testing).
#
# Everything lives inside functions and main() runs last, so a partially
# downloaded script can never run half a command when piped into a shell.

VERSION="0.2.0"
REPO="Hasnat26/Universal-Font-Installer"
REF="${UFI_REF:-v0.2.0}"
BASEURL="${UFI_BASEURL:-https://raw.githubusercontent.com/$REPO/$REF}"
AUTO="${UFI_YES:-0}"
DRYRUN="${UFI_DRYRUN:-0}"
CHOICE="${UFI_CHOICE:-}"
TAB=$(printf '\t')
INSTALLED=0; SKIPPED=0; FAILED=0; REMOVED=0; FAM_NEW=0
TMP=""

say()  { printf '%s\n' "$*"; }
warn() { printf '%s\n' "$*" >&2; }
err()  { printf 'ERROR: %s\n' "$*" >&2; }

cleanup() { [ -n "$TMP" ] && rm -rf "$TMP"; }

setup_env() {
  case "$REPO" in
    *"USER""NAME"*) err "This copy still contains the placeholder username. Run the set-username tool first."; exit 1 ;;
  esac
  OS=$(uname -s 2>/dev/null)
  case "$OS" in
    Linux)  FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/UniversalFontInstaller" ;;
    Darwin) FONT_DIR="$HOME/Library/Fonts" ;;
    *) err "Unsupported system: $OS (use install.ps1 on Windows)."; exit 1 ;;
  esac
  DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/UniversalFontInstaller"
  MANIFEST="$DATA_DIR/manifest.tsv"
  mkdir -p "$DATA_DIR" || { err "cannot create $DATA_DIR"; exit 1; }
  [ -f "$MANIFEST" ] || : > "$MANIFEST"
  TMP=$(mktemp -d 2>/dev/null || mktemp -d -t ufi) || { err "cannot create a temporary folder"; exit 1; }
  PLAN="$TMP/plan.tsv"
  CATALOG="$TMP/fonts.tsv"
}

have() { command -v "$1" >/dev/null 2>&1; }

allowed_url() {
  case "$1" in
    https://raw.githubusercontent.com/*|https://github.com/*|https://release-assets.githubusercontent.com/*) return 0 ;;
  esac
  return 1
}

fetch() { # url dest
  allowed_url "$1" || { err "blocked untrusted or non-HTTPS URL: $1"; return 1; }
  if have curl; then
    curl -fsSL --proto '=https' --tlsv1.2 --max-redirs 3 --retry 3 -o "$2" "$1" </dev/null
  elif have wget; then
    wget -q --https-only --tries=3 -O "$2" "$1" </dev/null
  else
    err "curl or wget is required."; return 1
  fi
}

sha256_of() {
  if have sha256sum; then sha256sum "$1" | awk '{print $1}'
  elif have shasum; then shasum -a 256 "$1" | awk '{print $1}'
  elif have openssl; then openssl dgst -sha256 "$1" | awk '{print $NF}'
  else err "no SHA-256 tool found (sha256sum, shasum or openssl)"; return 1
  fi
}

load_catalog() {
  case "$BASEURL" in
    http://*) err "refusing a non-HTTPS catalog URL"; exit 1 ;;
    https://*) fetch "$BASEURL/core/fonts.tsv" "$CATALOG" || { err "could not download the font catalog"; exit 1; } ;;
    *) cp "$BASEURL/core/fonts.tsv" "$CATALOG" || { err "could not read $BASEURL/core/fonts.tsv"; exit 1; } ;;
  esac
}

verify_font() { # file size sha
  vsize=$(wc -c < "$1" | tr -d ' ')
  if [ "$vsize" -le 0 ] || [ "$vsize" -gt 26214400 ]; then err "unexpected file size ($vsize bytes)"; return 1; fi
  if [ "$vsize" != "$2" ]; then err "size mismatch: expected $2, got $vsize"; return 1; fi
  vmagic=$(od -An -tx1 -N4 "$1" | tr -d ' \n')
  case "$vmagic" in 00010000|74727565|4f54544f) ;; *) err "not a TrueType/OpenType font (header $vmagic)"; return 1 ;; esac
  vhash=$(sha256_of "$1") || return 1
  if [ "$vhash" != "$3" ]; then err "SHA-256 mismatch: expected $3, got $vhash"; return 1; fi
  return 0
}

system_has() { # filename
  for sd in /usr/share/fonts /usr/local/share/fonts /Library/Fonts /System/Library/Fonts; do
    [ -d "$sd" ] || continue
    if [ -n "$(find "$sd" -name "$1" 2>/dev/null | head -n 1)" ]; then return 0; fi
  done
  return 1
}

is_managed() { # filename
  awk -F'\t' -v f="$1" '$2==f{found=1} END{exit !found}' "$MANIFEST"
}

confirm() {
  [ "$AUTO" = "1" ] && return 0
  printf '%s [Y/n]: ' "$1" >&2
  ans=""
  if [ -r /dev/tty ]; then read -r ans < /dev/tty || ans=""; else read -r ans || ans=""; fi
  case "$ans" in ""|y|Y|yes|YES|Yes) return 0 ;; *) return 1 ;; esac
}

refresh_cache() {
  if [ "$OS" = "Linux" ] && have fc-cache; then fc-cache -f "$FONT_DIR" >/dev/null 2>&1; fi
}

make_plan() { # comma-separated categories, recommended-only (0/1)
  awk -F'\t' -v cats=",$1," -v rec="$2" '/^#/{next} index(cats, "," $1 ",") && (rec==0 || $5=="1")' "$CATALOG" > "$PLAN"
}

do_one_file() {
  case "$fn" in ""|*[!A-Za-z0-9._-]*) err "unsafe file name: $fn"; return 1 ;; esac
  case "$fn" in *.ttf|*.otf) ;; *) err "unexpected file type: $fn"; return 1 ;; esac
  target="$FONT_DIR/$fn"
  if system_has "$fn"; then say "  skip (already installed system-wide): $fn"; SKIPPED=$((SKIPPED+1)); return 0; fi
  replace=0
  if [ -e "$target" ]; then
    cur=$(sha256_of "$target") || return 1
    if [ "$cur" = "$sha" ]; then say "  skip (already installed): $fn"; SKIPPED=$((SKIPPED+1)); return 0; fi
    if is_managed "$fn"; then replace=1
    else say "  skip (a different file with this name exists and is not managed by this tool): $fn"; SKIPPED=$((SKIPPED+1)); return 0
    fi
  fi
  say "  downloading $fn ..."
  tmpf="$TMP/$fn"
  fetch "$url" "$tmpf" || { err "download failed: $fn"; return 1; }
  verify_font "$tmpf" "$size" "$sha" || return 1
  mkdir -p "$FONT_DIR" || { err "cannot create $FONT_DIR"; return 1; }
  bak="-"
  if [ "$replace" = "1" ]; then
    bak="$TMP/$fn.old"
    mv -f "$target" "$bak" || { err "cannot replace $fn"; return 1; }
  fi
  printf '%s\t%s\n' "$target" "$bak" >> "$TMP/undo.list"
  cp -f "$tmpf" "$target" || { err "copy failed: $fn"; return 1; }
  chmod 644 "$target" 2>/dev/null
  printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$fn" "$target" "$sha" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$TMP/new.rows"
  say "  installed $fn"
  INSTALLED=$((INSTALLED+1)); FAM_NEW=$((FAM_NEW+1))
  return 0
}

rollback_family() {
  while IFS="$TAB" read -r ut ub; do
    rm -f "$ut"
    if [ "$ub" != "-" ] && [ -e "$ub" ]; then mv -f "$ub" "$ut"; fi
  done < "$TMP/undo.list"
  INSTALLED=$((INSTALLED-FAM_NEW))
}

install_family() { # id
  fid="$1"; FAM_NEW=0; famok=1
  : > "$TMP/undo.list"; : > "$TMP/new.rows"
  while IFS="$TAB" read -r pcat id pfam plic prec fn pdn url sha size; do
    [ "$id" = "$fid" ] || continue
    if ! do_one_file; then famok=0; break; fi
  done < "$PLAN"
  if [ "$famok" = "1" ]; then
    if [ -s "$TMP/new.rows" ]; then
      awk -F'\t' 'NR==FNR{n[$2]=1; next} !($2 in n)' "$TMP/new.rows" "$MANIFEST" > "$TMP/manifest.new"
      cat "$TMP/new.rows" >> "$TMP/manifest.new"
      mv -f "$TMP/manifest.new" "$MANIFEST"
    fi
  else
    rollback_family
    FAILED=$((FAILED+1))
    warn "  FAILED and rolled back: $fid"
  fi
}

run_plan() {
  if [ ! -s "$PLAN" ]; then say "No verified fonts are available in this selection yet."; return 0; fi
  say ""; say "Fonts to install:"
  awk -F'\t' '{n[$2]++; s[$2]+=$10; f[$2]=$3; l[$2]=$4; if(!($2 in o)){o[$2]=++k; ord[k]=$2}}
    END{for(i=1;i<=k;i++){id=ord[i]; printf "  - %s  (%d file(s), %.1f MB, %s)\n", f[id], n[id], s[id]/1048576, l[id]}}' "$PLAN"
  total=$(awk -F'\t' '{s+=$10} END{printf "%.1f", s/1048576}' "$PLAN")
  say "Total download: $total MB. Installed for the current user only."
  if [ "$DRYRUN" = "1" ]; then say "Dry run: nothing was downloaded or installed."; return 0; fi
  confirm "Continue?" || { say "Cancelled."; return 0; }
  awk -F'\t' '!s[$2]++{print $2}' "$PLAN" > "$TMP/ids.txt"
  while IFS= read -r oneid; do
    say ""; say "$(awk -F'\t' -v i="$oneid" '$2==i{print $3; exit}' "$PLAN")"
    install_family "$oneid"
  done < "$TMP/ids.txt"
  refresh_cache
  say ""; say "Done. Installed: $INSTALLED  Skipped: $SKIPPED  Failed: $FAILED"
  [ "$INSTALLED" -gt 0 ] && say "Restart your apps to see the new fonts."
  return 0
}

do_check() {
  if [ ! -s "$MANIFEST" ]; then say "No fonts have been installed by this tool yet."; return 0; fi
  nfiles=0; nbad=0
  while IFS="$TAB" read -r mid mfn mpath msha mts; do
    nfiles=$((nfiles+1)); problem=""
    if [ ! -f "$mpath" ]; then problem="file missing"
    elif [ "$(sha256_of "$mpath")" != "$msha" ]; then problem="hash differs from catalog record"
    elif [ "$OS" = "Linux" ] && have fc-list && ! fc-list 2>/dev/null | grep -F "$mpath" >/dev/null 2>&1; then problem="not visible to fontconfig (run: fc-cache -f)"
    fi
    if [ -n "$problem" ]; then nbad=$((nbad+1)); say "  [PROBLEM] $mfn: $problem"; else say "  [OK]      $mfn"; fi
  done < "$MANIFEST"
  say ""; say "$nfiles font file(s) checked, $nbad problem(s)."
  FAILED=$((FAILED+nbad))
}

do_update() {
  if [ ! -s "$MANIFEST" ]; then say "No managed fonts to update."; return 0; fi
  awk -F'\t' 'NR==FNR{if(!/^#/){cur[$6]=$9}; next} ($2 in cur) && cur[$2]!=$4 {print $2}' "$CATALOG" "$MANIFEST" > "$TMP/stale.txt"
  if [ ! -s "$TMP/stale.txt" ]; then say "All managed fonts are up to date."; return 0; fi
  # families that contain at least one stale file
  awk -F'\t' 'NR==FNR{st[$1]=1; next} /^#/{next} ($6 in st){fam[$2]=1} END{for(k in fam) print k}' "$TMP/stale.txt" "$CATALOG" > "$TMP/stale_ids.txt"
  awk -F'\t' 'NR==FNR{ids[$1]=1; next} /^#/{next} ($2 in ids)' "$TMP/stale_ids.txt" "$CATALOG" > "$PLAN"
  run_plan
}

do_uninstall() {
  if [ ! -s "$MANIFEST" ]; then say "Nothing to uninstall: no fonts were installed by this tool."; return 0; fi
  n=$(wc -l < "$MANIFEST" | tr -d ' ')
  say "This removes ONLY the $n font file(s) installed by Universal Font Installer."
  if [ "$DRYRUN" = "1" ]; then say "Dry run: nothing was removed."; return 0; fi
  confirm "Remove them?" || { say "Cancelled."; return 0; }
  : > "$TMP/keep.tsv"
  while IFS="$TAB" read -r uid ufn upath usha uts; do
    case "$upath" in
      "$FONT_DIR"/*) ;;
      *) FAILED=$((FAILED+1)); warn "  refusing to delete $ufn: path is outside the font folder"
         printf '%s\t%s\t%s\t%s\t%s\n' "$uid" "$ufn" "$upath" "$usha" "$uts" >> "$TMP/keep.tsv"; continue ;;
    esac
    if rm -f "$upath"; then REMOVED=$((REMOVED+1)); say "  removed $ufn"
    else FAILED=$((FAILED+1)); warn "  could not remove $ufn"
         printf '%s\t%s\t%s\t%s\t%s\n' "$uid" "$ufn" "$upath" "$usha" "$uts" >> "$TMP/keep.tsv"
    fi
  done < "$MANIFEST"
  mv -f "$TMP/keep.tsv" "$MANIFEST"
  if [ "$OS" = "Linux" ]; then rmdir "$FONT_DIR" 2>/dev/null; fi
  refresh_cache
  say "Removed $REMOVED file(s)."
}

show_menu() {
  say ""
  say "========================================="
  say "       UNIVERSAL FONT INSTALLER"
  say "       v$VERSION (pre-release)"
  say "========================================="
  say ""
  say "  1. Essential Bangla Unicode Fonts"
  say "  2. Bangla Design & Creative Fonts"
  say "  3. Legacy Bangla / Bijoy Fonts"
  say "  4. Essential English Fonts"
  say "  5. Install All Recommended Fonts"
  say "  6. Check Installed Fonts"
  say "  7. Update Fonts"
  say "  8. Uninstall Managed Fonts"
  say ""
  say "  0. Exit"
  say ""
}

run_choice() {
  case "$1" in
    1) make_plan "bangla-unicode" 0; run_plan ;;
    2) make_plan "bangla-design" 0; run_plan ;;
    3) say "These fonts support legacy Bangla documents. Installing the font alone does not convert ANSI text into Unicode."
       make_plan "bangla-legacy" 0; run_plan ;;
    4) make_plan "english-essential" 0; run_plan ;;
    5) make_plan "bangla-unicode,english-essential" 1; run_plan ;;
    6) do_check ;;
    7) do_update ;;
    8) do_uninstall ;;
    *) say "Invalid option." ;;
  esac
}

main() {
  # zsh fires EXIT traps when the enclosing function returns, so the trap lives in main (it returns last).
  trap cleanup EXIT
  trap 'exit 130' INT TERM
  setup_env
  load_catalog
  if [ -n "$CHOICE" ]; then
    run_choice "$CHOICE"
    if [ "$FAILED" -gt 0 ]; then err "$FAILED problem(s) occurred."; exit 1; fi
    exit 0
  fi
  while :; do
    show_menu
    printf 'Select an option: ' >&2
    c=""
    if [ -r /dev/tty ]; then read -r c < /dev/tty || break; else read -r c || break; fi
    [ "$c" = "0" ] && break
    run_choice "$c"
  done
}

main "$@"
