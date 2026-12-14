<#
  Replaces the USERNAME placeholder with your GitHub username in all project files.
  Usage (run from the repository root):
      powershell -ExecutionPolicy Bypass -File .\tools\set-username.ps1 -Username yourname
#>
param([Parameter(Mandatory = $true)][string]$Username)
if ($Username -notmatch '^[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?$') { throw 'Invalid GitHub username.' }
$utf8 = New-Object System.Text.UTF8Encoding($false)
$root = (Get-Location).Path
$count = 0
Get-ChildItem -Recurse -File -Include *.md,*.ps1,*.json,*.yml,*.sh,*.zsh,*.py |
  Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.Name -ne 'set-username.ps1' } |
  ForEach-Object {
    $text = [IO.File]::ReadAllText($_.FullName)
    if ($text.Contains('USERNAME')) {
      [IO.File]::WriteAllText($_.FullName, $text.Replace('USERNAME', $Username), $utf8)
      $count++
    }
  }
Write-Host "Updated $count file(s). Username set to '$Username'."
