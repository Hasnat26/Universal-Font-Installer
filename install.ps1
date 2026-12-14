<#
  Universal Font Installer - Windows installer (v0.1.0, pre-release)

  Bangla-First. Secure by Design. One Command Installation.

  - Installs fonts for the CURRENT USER only. No administrator rights needed.
  - Every font is downloaded over HTTPS from a pinned upstream URL and verified
    by size, file header and SHA-256 BEFORE it is installed.
  - Only fonts installed by this tool are ever removed (see manifest.json).
  - No telemetry. No tracking. This file is plain, readable PowerShell.

  This file is intentionally ASCII-only so Windows PowerShell 5.1 reads it correctly.

  Optional environment variables (useful for automation and testing):
    UFI_CHOICE   Menu option to run without prompting (1-8)
    UFI_YES      Set to 1 to skip confirmation prompts
    UFI_DRYRUN   Set to 1 to show the plan without installing anything
    UFI_REF      Git tag/branch to read the catalog from (default: v0.1.0)
    UFI_BASEURL  Read catalog from another URL or a local folder (testing)
#>

function Invoke-UniversalFontInstaller {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    $Version      = '0.1.0'
    $Repo         = 'Hasnat26/Universal-Font-Installer'
    $Ref          = if ($env:UFI_REF) { $env:UFI_REF } else { 'v0.1.0' }
    $BaseUrl      = if ($env:UFI_BASEURL) { $env:UFI_BASEURL.TrimEnd('/', '\') } else { "https://raw.githubusercontent.com/$Repo/$Ref" }
    $Auto         = ($env:UFI_YES -eq '1')
    $DryRun       = ($env:UFI_DRYRUN -eq '1')
    $Choice       = $env:UFI_CHOICE
    $FontDir      = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $DataDir      = Join-Path $env:LOCALAPPDATA 'UniversalFontInstaller'
    $ManifestPath = Join-Path $DataDir 'manifest.json'
    $RegPath      = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    $AllowedHosts = @('raw.githubusercontent.com', 'github.com', 'release-assets.githubusercontent.com')
    $MaxFontBytes = 25MB
    $CatalogNames = @('bangla-unicode', 'bangla-design', 'bangla-legacy', 'english-essential')
    $State        = @{ Installed = 0; Skipped = 0; Failed = 0; Removed = 0 }

    # ---------------------------------------------------------------- helpers
    function Write-Msg([string]$Text, [string]$Color = 'Gray') {
        Write-Host $Text -ForegroundColor $Color
    }

    function Confirm-Action([string]$Prompt) {
        if ($Auto) { return $true }
        $a = Read-Host "$Prompt [Y/n]"
        return ($a -eq '' -or $a -match '^(y|yes)$')
    }

    function Assert-Environment {
        if ($env:OS -ne 'Windows_NT') {
            throw 'This installer is for Windows. Use install.sh (Linux) or install.zsh (macOS).'
        }
        if ($PSVersionTable.PSVersion.Major -lt 5) {
            throw 'Windows PowerShell 5.1 or newer is required.'
        }
        if ([Environment]::OSVersion.Version.Build -lt 17763) {
            throw 'Per-user font installation needs Windows 10 version 1809 (build 17763) or newer.'
        }
        if ($Repo -like ('*' + 'USER' + 'NAME' + '*')) {
            throw 'This copy still contains the placeholder username. Run tools\set-username.ps1 first.'
        }
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        } catch { }
    }

    function Initialize-Native {
        try {
            if (-not ([System.Management.Automation.PSTypeName]'UFI.Native').Type) {
                $sig = @(
                    '[DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern int AddFontResource(string lpFileName);',
                    '[DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern bool RemoveFontResource(string lpFileName);',
                    '[DllImport("user32.dll", CharSet=CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, IntPtr lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);'
                ) -join "`n"
                Add-Type -Namespace UFI -Name Native -MemberDefinition $sig
            }
        } catch {
            Write-Msg "Note: could not load font-refresh helpers ($($_.Exception.Message)). Fonts may need a sign-out to appear." 'Yellow'
        }
    }

    function Add-FontResourceSafe([string]$Path) {
        try { [void][UFI.Native]::AddFontResource($Path) } catch { }
    }

    function Remove-FontResourceSafe([string]$Path) {
        try { [void][UFI.Native]::RemoveFontResource($Path) } catch { }
    }

    function Send-FontChange {
        try {
            $res = [UIntPtr]::Zero
            [void][UFI.Native]::SendMessageTimeout([IntPtr]0xFFFF, 0x1D, [UIntPtr]::Zero, [IntPtr]::Zero, 2, 1000, [ref]$res)
        } catch { }
    }

    function Test-AllowedUrl([string]$Url) {
        $u = [Uri]$Url
        if ($u.Scheme -ne 'https') { throw "Blocked non-HTTPS URL: $Url" }
        if ($AllowedHosts -notcontains $u.Host.ToLowerInvariant()) { throw "Blocked untrusted host: $($u.Host)" }
    }

    function Get-CatalogText([string]$Relative) {
        if ($BaseUrl -match '^https?://') {
            $url = "$BaseUrl/$Relative"
            Test-AllowedUrl $url
            $r = Invoke-WebRequest -Uri $url -UseBasicParsing -MaximumRedirection 3
            if ($r.Content -is [byte[]]) { return [Text.Encoding]::UTF8.GetString($r.Content) }
            return [string]$r.Content
        }
        return [IO.File]::ReadAllText((Join-Path $BaseUrl $Relative))
    }

    function Get-Catalog([string]$Name) {
        $text = Get-CatalogText "catalog/$Name.json"
        $cat = $text | ConvertFrom-Json
        if ($cat.schema_version -ne 1) { throw "Unsupported catalog schema in $Name" }
        return $cat
    }

    function Get-AllFonts {
        $all = @()
        foreach ($n in $CatalogNames) { $all += @((Get-Catalog $n).fonts) }
        return $all
    }

    # -------------------------------------------------------------- manifest
    function Read-Manifest {
        if (-not (Test-Path -LiteralPath $ManifestPath)) { return @() }
        $m = [IO.File]::ReadAllText($ManifestPath) | ConvertFrom-Json
        if ($null -eq $m -or $null -eq $m.entries) { return @() }
        return @($m.entries)
    }

    function Save-Manifest($Entries) {
        if (-not (Test-Path -LiteralPath $DataDir)) { New-Item -ItemType Directory -Path $DataDir -Force | Out-Null }
        $obj = [ordered]@{ tool = 'Universal Font Installer'; version = $Version; entries = @($Entries) }
        $json = ConvertTo-Json -InputObject $obj -Depth 6
        $tmp = "$ManifestPath.tmp"
        [IO.File]::WriteAllText($tmp, $json, (New-Object Text.UTF8Encoding($false)))
        Move-Item -LiteralPath $tmp -Destination $ManifestPath -Force
    }

    # ------------------------------------------------------------ validation
    function Assert-FontFile([string]$Path, $FileEntry) {
        $len = (Get-Item -LiteralPath $Path).Length
        if ($len -le 0 -or $len -gt $MaxFontBytes) { throw "Unexpected file size ($len bytes)" }
        if ($len -ne [int64]$FileEntry.size_bytes) { throw "Size mismatch: expected $($FileEntry.size_bytes), got $len" }
        $fs = [IO.File]::OpenRead($Path)
        try {
            $h = New-Object byte[] 4
            [void]$fs.Read($h, 0, 4)
        } finally { $fs.Dispose() }
        $magic = ($h | ForEach-Object { $_.ToString('x2') }) -join ''
        if (@('00010000', '74727565', '4f54544f') -notcontains $magic) {
            throw "Not a TrueType/OpenType font (header $magic)"
        }
        $hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
        if ($hash -ine $FileEntry.sha256) { throw "SHA-256 mismatch: expected $($FileEntry.sha256), got $hash" }
    }

    function Receive-File([string]$Url, [string]$Destination) {
        Test-AllowedUrl $Url
        $lastError = $null
        foreach ($attempt in 1..3) {
            try {
                Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing -MaximumRedirection 3
                return
            } catch {
                $lastError = $_
                Start-Sleep -Seconds (2 * $attempt)
            }
        }
        throw "Download failed: $($lastError.Exception.Message)"
    }

    function Undo-FileInstall($Rec) {
        try { Remove-ItemProperty -Path $RegPath -Name $Rec.RegName -ErrorAction SilentlyContinue } catch { }
        Remove-FontResourceSafe $Rec.Target
        try { if (Test-Path -LiteralPath $Rec.Target) { Remove-Item -LiteralPath $Rec.Target -Force } } catch { }
        if ($Rec.Backup -and (Test-Path -LiteralPath $Rec.Backup)) {
            try {
                Move-Item -LiteralPath $Rec.Backup -Destination $Rec.Target -Force
                Set-ItemProperty -Path $RegPath -Name $Rec.RegName -Value $Rec.Target -Type String
                Add-FontResourceSafe $Rec.Target
            } catch { }
        }
    }

    # --------------------------------------------------------------- install
    function Install-FontFamily($Font, [string]$TmpDir, $ManagedNow) {
        $undo = @()
        $records = @()
        try {
            foreach ($f in @($Font.files)) {
                if ($f.filename -notmatch '^[A-Za-z0-9._-]+\.(ttf|otf)$') { throw "Unsafe file name: $($f.filename)" }
                $target = Join-Path $FontDir $f.filename
                $sysCopy = Join-Path $env:WINDIR ('Fonts\' + $f.filename)
                if (Test-Path -LiteralPath $sysCopy) {
                    Write-Msg "  skip (already installed system-wide): $($f.filename)" 'Yellow'
                    $State.Skipped++
                    continue
                }
                $managed = @($ManagedNow | Where-Object { $_.filename -eq $f.filename })
                $replace = $false
                if (Test-Path -LiteralPath $target) {
                    $cur = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
                    if ($cur -ieq $f.sha256) {
                        Write-Msg "  skip (already installed): $($f.filename)" 'Yellow'
                        $State.Skipped++
                        continue
                    }
                    if ($managed.Count -eq 0) {
                        Write-Msg "  skip (a different file with this name exists and is not managed by this tool): $($f.filename)" 'Yellow'
                        $State.Skipped++
                        continue
                    }
                    $replace = $true
                }

                Write-Msg "  downloading $($f.filename) ..."
                $tmp = Join-Path $TmpDir $f.filename
                Receive-File $f.url $tmp
                Assert-FontFile $tmp $f

                if (-not (Test-Path -LiteralPath $FontDir)) { New-Item -ItemType Directory -Path $FontDir -Force | Out-Null }
                if (-not (Test-Path -Path $RegPath)) { New-Item -Path $RegPath -Force | Out-Null }

                $backup = $null
                if ($replace) {
                    Remove-FontResourceSafe $target
                    $backup = Join-Path $TmpDir ($f.filename + '.old')
                    Move-Item -LiteralPath $target -Destination $backup -Force
                }
                $rec = @{ Target = $target; RegName = $f.display_name; Backup = $backup }
                $undo += $rec
                Copy-Item -LiteralPath $tmp -Destination $target -Force
                Set-ItemProperty -Path $RegPath -Name $f.display_name -Value $target -Type String
                Add-FontResourceSafe $target

                $records += [pscustomobject]@{
                    id           = $Font.id
                    family       = $Font.family
                    filename     = $f.filename
                    display_name = $f.display_name
                    path         = $target
                    sha256       = $f.sha256
                    license      = $Font.license
                    catalog_ref  = $Ref
                    installed_at = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
                }
                Write-Msg "  installed $($f.filename)" 'Green'
                $State.Installed++
            }
        } catch {
            for ($i = $undo.Count - 1; $i -ge 0; $i--) { Undo-FileInstall $undo[$i] }
            $State.Installed -= $records.Count
            throw
        }
        return $records
    }

    function Invoke-Install($Fonts) {
        $fonts = @($Fonts | Where-Object { $_.status -eq 'verified' -and @($_.files).Count -gt 0 })
        if ($fonts.Count -eq 0) {
            Write-Msg 'No verified fonts are available in this selection yet.' 'Yellow'
            return
        }
        Write-Msg ''
        Write-Msg 'Fonts to install:' 'Cyan'
        $total = 0
        foreach ($f in $fonts) {
            $size = 0
            foreach ($x in @($f.files)) { $size += [int64]$x.size_bytes }
            $total += $size
            Write-Msg ("  - {0}  ({1} file(s), {2:N1} MB, {3})" -f $f.family, @($f.files).Count, ($size / 1MB), $f.license)
        }
        Write-Msg ("Total download: {0:N1} MB. Installed for the current user only." -f ($total / 1MB))
        if ($DryRun) { Write-Msg 'Dry run: nothing was downloaded or installed.' 'Yellow'; return }
        if (-not (Confirm-Action 'Continue?')) { Write-Msg 'Cancelled.'; return }

        Initialize-Native
        $tmpDir = Join-Path ([IO.Path]::GetTempPath()) ('ufi-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
        try {
            foreach ($font in $fonts) {
                Write-Msg ''
                Write-Msg "$($font.family)" 'Cyan'
                try {
                    $managedNow = @(Read-Manifest)
                    $recs = @(Install-FontFamily $font $tmpDir $managedNow)
                    if ($recs.Count -gt 0) {
                        $names = @($recs | ForEach-Object { $_.filename })
                        $merged = @($managedNow | Where-Object { $names -notcontains $_.filename }) + $recs
                        Save-Manifest $merged
                    }
                } catch {
                    $State.Failed++
                    Write-Msg "  FAILED and rolled back: $($_.Exception.Message)" 'Red'
                }
            }
        } finally {
            Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        Send-FontChange
        Write-Msg ''
        Write-Msg ("Done. Installed: {0}  Skipped: {1}  Failed: {2}" -f $State.Installed, $State.Skipped, $State.Failed) 'Green'
        if ($State.Installed -gt 0) { Write-Msg 'Restart Word and other open apps to see the new fonts.' }
    }

    # ----------------------------------------------------------------- check
    function Invoke-Check {
        $m = @(Read-Manifest)
        if ($m.Count -eq 0) { Write-Msg 'No fonts have been installed by this tool yet.' 'Yellow'; return }
        $props = $null
        if (Test-Path -Path $RegPath) { $props = Get-ItemProperty -Path $RegPath }
        $bad = 0
        foreach ($e in $m) {
            $problem = $null
            if (-not (Test-Path -LiteralPath $e.path)) {
                $problem = 'file missing'
            } elseif ((Get-FileHash -LiteralPath $e.path -Algorithm SHA256).Hash -ine $e.sha256) {
                $problem = 'hash differs from catalog record'
            } else {
                $p = $null
                if ($props) { $p = $props.PSObject.Properties[$e.display_name] }
                if ($null -eq $p -or $p.Value -ne $e.path) { $problem = 'not registered' }
            }
            if ($problem) { $bad++; Write-Msg ("  [PROBLEM] {0}: {1}" -f $e.filename, $problem) 'Red' }
            else { Write-Msg ("  [OK]      {0}" -f $e.filename) 'Green' }
        }
        Write-Msg ''
        Write-Msg ("{0} font file(s) checked, {1} problem(s)." -f $m.Count, $bad)
        $State.Failed += $bad
    }

    # ---------------------------------------------------------------- update
    function Invoke-Update {
        $m = @(Read-Manifest)
        if ($m.Count -eq 0) { Write-Msg 'No managed fonts to update.' 'Yellow'; return }
        $stale = @()
        foreach ($font in (Get-AllFonts)) {
            if ($font.status -ne 'verified') { continue }
            foreach ($f in @($font.files)) {
                $old = @($m | Where-Object { $_.filename -eq $f.filename })
                if ($old.Count -gt 0 -and $old[0].sha256 -ine $f.sha256) { $stale += $font; break }
            }
        }
        if ($stale.Count -eq 0) { Write-Msg 'All managed fonts are up to date.' 'Green'; return }
        Invoke-Install $stale
    }

    # ------------------------------------------------------------- uninstall
    function Invoke-Uninstall {
        $m = @(Read-Manifest)
        if ($m.Count -eq 0) { Write-Msg 'Nothing to uninstall: no fonts were installed by this tool.' 'Yellow'; return }
        Write-Msg "This removes ONLY the $($m.Count) font file(s) installed by Universal Font Installer." 'Cyan'
        if ($DryRun) { Write-Msg 'Dry run: nothing was removed.' 'Yellow'; return }
        if (-not (Confirm-Action 'Remove them?')) { Write-Msg 'Cancelled.'; return }
        Initialize-Native
        $root = [IO.Path]::GetFullPath($FontDir).TrimEnd('\') + '\'
        $keep = @()
        foreach ($e in $m) {
            try {
                $full = [IO.Path]::GetFullPath([string]$e.path)
                if (-not $full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
                    throw 'path is outside the user font folder; refusing to delete'
                }
                Remove-FontResourceSafe $full
                if (Test-Path -Path $RegPath) {
                    $p = (Get-ItemProperty -Path $RegPath).PSObject.Properties[$e.display_name]
                    if ($null -ne $p -and $p.Value -eq $e.path) { Remove-ItemProperty -Path $RegPath -Name $e.display_name }
                }
                if (Test-Path -LiteralPath $full) { Remove-Item -LiteralPath $full -Force }
                $State.Removed++
                Write-Msg "  removed $($e.filename)" 'Green'
            } catch {
                $State.Failed++
                $keep += $e
                Write-Msg "  could not remove $($e.filename): $($_.Exception.Message). It may be in use; close apps or sign out and retry." 'Red'
            }
        }
        Save-Manifest $keep
        Send-FontChange
        Write-Msg ("Removed {0} file(s)." -f $State.Removed) 'Green'
    }

    # ------------------------------------------------------------------ menu
    function Show-Menu {
        Write-Host ''
        Write-Host '========================================='
        Write-Host '       UNIVERSAL FONT INSTALLER'
        Write-Host ("       v{0} (pre-release)" -f $Version)
        Write-Host '========================================='
        Write-Host ''
        Write-Host '  1. Essential Bangla Unicode Fonts'
        Write-Host '  2. Bangla Design & Creative Fonts'
        Write-Host '  3. Legacy Bangla / Bijoy Fonts'
        Write-Host '  4. Essential English Fonts'
        Write-Host '  5. Install All Recommended Fonts'
        Write-Host '  6. Check Installed Fonts'
        Write-Host '  7. Update Fonts'
        Write-Host '  8. Uninstall Managed Fonts'
        Write-Host ''
        Write-Host '  0. Exit'
        Write-Host ''
    }

    function Invoke-Choice([string]$C) {
        switch ($C) {
            '1' { Invoke-Install (Get-Catalog 'bangla-unicode').fonts }
            '2' { Invoke-Install (Get-Catalog 'bangla-design').fonts }
            '3' {
                Write-Msg 'These fonts support legacy Bangla documents. Installing the font alone does not convert ANSI text into Unicode.' 'Yellow'
                Invoke-Install (Get-Catalog 'bangla-legacy').fonts
            }
            '4' { Invoke-Install (Get-Catalog 'english-essential').fonts }
            '5' {
                $rec = @()
                foreach ($n in @('bangla-unicode', 'english-essential')) {
                    $rec += @((Get-Catalog $n).fonts | Where-Object { $_.recommended -eq $true })
                }
                Invoke-Install $rec
            }
            '6' { Invoke-Check }
            '7' { Invoke-Update }
            '8' { Invoke-Uninstall }
            default { Write-Msg 'Invalid option.' 'Yellow' }
        }
    }

    # ------------------------------------------------------------------ main
    Assert-Environment
    if ($Choice) {
        Invoke-Choice $Choice
        if ($State.Failed -gt 0) { throw "$($State.Failed) problem(s) occurred." }
        return
    }
    while ($true) {
        Show-Menu
        $c = Read-Host 'Select an option'
        if ($c -eq '0') { break }
        try { Invoke-Choice $c } catch { Write-Msg "Error: $($_.Exception.Message)" 'Red' }
    }
}

Invoke-UniversalFontInstaller
