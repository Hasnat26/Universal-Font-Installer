<#
  Universal Font Installer - Windows uninstaller
  Removes ONLY fonts that were installed by Universal Font Installer
  (recorded in %LOCALAPPDATA%\UniversalFontInstaller\manifest.json).
  ASCII-only on purpose.
#>
$env:UFI_CHOICE = '8'
try {
    $local = $null
    if ($PSScriptRoot) { $local = Join-Path $PSScriptRoot 'install.ps1' }
    if ($local -and (Test-Path -LiteralPath $local)) {
        & $local
    } else {
        $ref = if ($env:UFI_REF) { $env:UFI_REF } else { 'v0.1.0' }
        Invoke-Expression (Invoke-RestMethod "https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/$ref/install.ps1")
    }
} finally {
    Remove-Item Env:\UFI_CHOICE -ErrorAction SilentlyContinue
}
