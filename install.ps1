<#
.SYNOPSIS
Installs bouze on Windows (x64) from GitHub Releases, or updates it in place.

.DESCRIPTION
Downloads the Windows release archive (bouze-<version>-win-x64.zip), verifies its SHA-256 checksum
against SHA256SUMS.txt, extracts to <install dir>\<version>, links <install dir>\bin to the current
version via a directory junction, and adds <install dir>\bin to the user's PATH.

  irm https://github.com/sebastienros/bouze/releases/latest/download/install.ps1 | iex
  & ([scriptblock]::Create((irm https://github.com/sebastienros/bouze/releases/latest/download/install.ps1))) -Version 0.1.0

.PARAMETER Version
Install this version (e.g. 0.1.0 or v0.1.0; default: latest release).

.PARAMETER InstallDir
Where to install (default: $env:BOUZE_INSTALL_DIR, or %LOCALAPPDATA%\bouze).

.PARAMETER NoModifyPath
Do not add <install dir>\bin to the user's PATH.

.PARAMETER BaseUrl
Download archives and SHA256SUMS.txt from this URL instead of GitHub Releases.

.PARAMETER Uninstall
Remove bouze and what the installer added to the user's PATH.
#>
[CmdletBinding()]
param(
    [string] $Version,
    [string] $InstallDir,
    [switch] $NoModifyPath,
    [string] $BaseUrl,
    [switch] $Uninstall
)

$BouzeRepo = 'sebastienros/bouze'

function Test-BouzeWindows {
    return ($PSVersionTable.PSEdition -eq 'Desktop') -or ((Test-Path variable:IsWindows) -and $IsWindows)
}

function Get-BouzeRid {
    if (-not (Test-BouzeWindows)) {
        throw 'install.ps1 is for Windows: use install.sh on Linux and macOS'
    }
    $arch = $null
    try {
        $arch = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' -ErrorAction Stop).PROCESSOR_ARCHITECTURE
    }
    catch {
        $arch = $env:PROCESSOR_ARCHITECTURE
    }
    switch ($arch) {
        'AMD64' { return 'win-x64' }
        default { throw "unsupported architecture $($arch): bouze ships prebuilt Windows binaries for x64 (win-x64)" }
    }
}

function Invoke-BouzeDownload([string] $Uri, [string] $OutFile) {
    $attempt = 0
    while ($true) {
        try {
            Invoke-WebRequest -Uri $Uri -OutFile $OutFile -UseBasicParsing
            return
        }
        catch {
            $status = $null
            if ($_.Exception.PSObject.Properties['Response'] -and $_.Exception.Response) {
                $status = [int] $_.Exception.Response.StatusCode
            }
            $attempt++
            if (($status -ge 400 -and $status -lt 500) -or $attempt -ge 3) { throw }
            Start-Sleep -Seconds $attempt
        }
    }
}

function Resolve-BouzeLatestVersion([string] $Repo) {
    $latestUrl = "https://github.com/$Repo/releases/latest"
    $location = ''
    $req = [System.Net.HttpWebRequest]::Create($latestUrl)
    $req.AllowAutoRedirect = $false
    $req.UserAgent = 'bouze-installer'
    try {
        $resp = $req.GetResponse()
        try {
            $location = [string] $resp.Headers['Location']
            if (-not $location -and $resp.ResponseUri) {
                $location = $resp.ResponseUri.AbsoluteUri
            }
        }
        finally {
            $resp.Dispose()
        }
    }
    catch [System.Net.WebException] {
        if ($_.Exception.Response) {
            try {
                $location = [string] $_.Exception.Response.Headers['Location']
            }
            finally {
                $_.Exception.Response.Dispose()
            }
        }
        else {
            throw
        }
    }
    $tag = ''
    if ($location -match '/releases/tag/([^/?#]+)') {
        $tag = $Matches[1]
    }
    if ($tag.StartsWith('v')) { $tag = $tag.Substring(1) }
    if (-not $tag) {
        throw "cannot determine the latest bouze release from $latestUrl (pass -Version <version>)"
    }
    return $tag
}

function Get-BouzeUserPath {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $false)
    if (-not $key) { return '' }
    try {
        $val = $key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        if ($null -eq $val) { return '' }
        return [string] $val
    }
    finally {
        $key.Dispose()
    }
}

function Set-BouzeUserPath([string] $Value) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    if (-not $key) {
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment')
    }
    try {
        $key.SetValue('Path', $Value, [Microsoft.Win32.RegistryValueKind]::ExpandString)
    }
    finally {
        $key.Dispose()
    }
}

function Test-BouzePathContains([string] $PathValue, [string] $Entry) {
    if (-not $PathValue) { return $false }
    $needle = $Entry.TrimEnd('\')
    foreach ($part in $PathValue.Split(';')) {
        if ($part -and ($part.TrimEnd('\') -ieq $needle)) { return $true }
    }
    return $false
}

function Add-BouzePath([string] $Bin) {
    $userPath = Get-BouzeUserPath
    if (Test-BouzePathContains $userPath $Bin) { return }
    if ($NoModifyPath) {
        Write-Host "Add $Bin to PATH to run bouze."
        return
    }
    $trimmed = $userPath.Trim(';')
    Set-BouzeUserPath ($(if ($trimmed) { "$Bin;$trimmed" } else { $Bin }))
    Write-Host "Added $Bin to the user's PATH: open a new terminal to run bouze."
}

function Remove-BouzePath([string] $Bin) {
    $userPath = Get-BouzeUserPath
    if (-not (Test-BouzePathContains $userPath $Bin)) { return }
    $needle = $Bin.TrimEnd('\')
    $kept = @($userPath.Split(';') | Where-Object { $_ -and ($_.TrimEnd('\') -ine $needle) })
    Set-BouzeUserPath ($kept -join ';')
    Write-Host "Removed $Bin from the user's PATH."
}

function Get-BouzeLinkTarget([string] $Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $item = Get-Item -LiteralPath $Path -Force
    if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $null }
    $target = @($item.Target | Select-Object -First 1)
    if ($target -and $target[0]) {
        return Split-Path -Leaf ([string] $target[0]).TrimEnd('\', '/')
    }
    return ''
}

function Remove-BouzeLink([string] $Path) {
    if (Test-Path -LiteralPath $Path) {
        [IO.Directory]::Delete($Path, $false)
    }
}

function Set-BouzeLink([string] $Path, [string] $Target) {
    if (Test-Path -LiteralPath $Path) {
        $item = Get-Item -LiteralPath $Path -Force
        if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "$Path exists and is not a link the installer made"
        }
        Remove-BouzeLink $Path
    }
    New-Item -ItemType Junction -Path $Path -Target $Target | Out-Null
}

function Get-BouzeVersionFolders([string] $Root, [string] $Executable) {
    if (-not (Test-Path -LiteralPath $Root)) { return @() }
    $names = New-Object System.Collections.Generic.List[string]
    foreach ($dir in (Get-ChildItem -LiteralPath $Root -Directory -Force)) {
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if (Test-Path -LiteralPath (Join-Path $dir.FullName $Executable)) {
            $names.Add($dir.Name)
        }
    }
    return $names.ToArray()
}

function Install-Bouze {
    Set-StrictMode -Version 2
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    if (-not (Test-BouzeWindows)) {
        throw 'install.ps1 is for Windows: use install.sh on Linux and macOS'
    }

    $executable = 'bouze.exe'
    $root = $InstallDir
    if (-not $root) { $root = $env:BOUZE_INSTALL_DIR }
    if (-not $root) { $root = Join-Path $env:LOCALAPPDATA 'bouze' }
    $root = [IO.Path]::GetFullPath($root)
    $bin = Join-Path $root 'bin'

    if ($Uninstall) {
        if (Test-Path -LiteralPath $root) {
            if ($null -ne (Get-BouzeLinkTarget $bin)) { Remove-BouzeLink $bin }
            foreach ($name in (Get-BouzeVersionFolders $root $executable)) {
                Remove-Item -LiteralPath (Join-Path $root $name) -Recurse -Force
            }
            if (@(Get-ChildItem -LiteralPath $root -Force).Count -eq 0) {
                Remove-Item -LiteralPath $root
            }
            else {
                Write-Host "Kept $root, which has other files."
            }
        }
        Remove-BouzePath $bin
        Write-Host "bouze was uninstalled from $root."
        return
    }

    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }

    $rid = Get-BouzeRid

    if ($Version) {
        $foundVersion = if ($Version.StartsWith('v')) { $Version.Substring(1) } else { $Version }
    }
    else {
        if ($BaseUrl) { throw '-Version is required when -BaseUrl is set' }
        $foundVersion = Resolve-BouzeLatestVersion $BouzeRepo
    }

    if ($BaseUrl) {
        $downloadBase = $BaseUrl.TrimEnd('/')
    }
    else {
        $downloadBase = "https://github.com/$BouzeRepo/releases/download/v$foundVersion"
    }

    $archiveName = "bouze-$foundVersion-$rid.zip"
    $target = Join-Path $root $foundVersion
    $installed = $false
    if (Test-Path -LiteralPath (Join-Path $target $executable)) {
        & (Join-Path $target $executable) --version *> $null
        $installed = $LASTEXITCODE -eq 0
    }

    if ($installed) {
        Write-Host "bouze $foundVersion ($rid) is already installed."
    }
    else {
        Write-Host "Downloading bouze $foundVersion ($rid)..."
        $temp = Join-Path ([IO.Path]::GetTempPath()) ("bouze-" + [Guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path $temp | Out-Null
        try {
            $archivePath = Join-Path $temp $archiveName
            $sumsPath = Join-Path $temp 'SHA256SUMS.txt'
            try {
                Invoke-BouzeDownload "$downloadBase/$archiveName" $archivePath
            }
            catch {
                throw "cannot download $downloadBase/$($archiveName): $($_.Exception.Message)"
            }
            try {
                Invoke-BouzeDownload "$downloadBase/SHA256SUMS.txt" $sumsPath
            }
            catch {
                throw "cannot download $downloadBase/SHA256SUMS.txt: $($_.Exception.Message)"
            }

            $expectedSha = $null
            foreach ($line in (Get-Content -LiteralPath $sumsPath)) {
                if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
                    if ($Matches[2] -eq $archiveName) {
                        $expectedSha = $Matches[1].ToLowerInvariant()
                        break
                    }
                }
            }
            if (-not $expectedSha) {
                throw "no SHA-256 entry for $archiveName in SHA256SUMS.txt"
            }
            $actualSha = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actualSha -ne $expectedSha) {
                throw "SHA-256 mismatch for $($archiveName): expected $expectedSha, got $actualSha"
            }

            $extracted = Join-Path $temp 'extract'
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            try {
                [IO.Compression.ZipFile]::ExtractToDirectory($archivePath, $extracted)
            }
            catch {
                throw "cannot extract $($archiveName): $($_.Exception.Message)"
            }

            $tool = Get-ChildItem -LiteralPath $extracted -Recurse -File -Filter $executable -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $tool) {
                throw "archive $archiveName does not contain a $executable executable"
            }
            & $tool.FullName --version *> $null
            if ($LASTEXITCODE -ne 0) {
                throw "the downloaded bouze does not run ($($tool.FullName) --version failed)"
            }

            New-Item -ItemType Directory -Force -Path $root | Out-Null
            foreach ($path in @($target, "$target.tmp")) {
                if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
            }
            Copy-Item -LiteralPath $tool.Directory.FullName -Destination "$target.tmp" -Recurse
            Rename-Item -LiteralPath "$target.tmp" -NewName $foundVersion
        }
        finally {
            Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    $previous = Get-BouzeLinkTarget $bin
    if ($previous -ne $foundVersion) {
        Set-BouzeLink $bin $target
        foreach ($name in (Get-BouzeVersionFolders $root $executable)) {
            if ($name -ne $foundVersion -and $name -ne $previous) {
                Remove-Item -LiteralPath (Join-Path $root $name) -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    $reported = & (Join-Path $bin $executable) --version
    Write-Host "$reported is installed in $target, linked from $bin."
    Add-BouzePath $bin
}

Install-Bouze
