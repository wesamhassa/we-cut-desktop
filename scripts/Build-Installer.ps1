$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$release = Join-Path $root 'build/windows/x64/runner/Release'
if (!(Test-Path (Join-Path $release 'we_cut.exe') -PathType Leaf)) {
    throw 'Run flutter build windows --release first.'
}

$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
$redist = Get-ChildItem (Join-Path $vs 'VC/Redist/MSVC') -Directory |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
    Sort-Object { [version]$_.Name } -Descending |
    Select-Object -First 1
$crt = Get-ChildItem (Join-Path $redist.FullName 'x64') -Directory -Filter 'Microsoft.VC*.CRT' |
    Select-Object -First 1
if (!$crt) { throw 'Visual C++ x64 redistributable DLLs are missing from Visual Studio.' }
Get-ChildItem $crt.FullName -Filter '*.dll' -File | Copy-Item -Destination $release

$versionLine = Select-String -Path (Join-Path $root 'pubspec.yaml') -Pattern '^version:\s*(\d+\.\d+\.\d+)'
if (!$versionLine) { throw 'Could not read the application version.' }
$version = $versionLine.Matches[0].Groups[1].Value
$iscc = $env:WE_CUT_ISCC
if (!$iscc) {
    $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    $iscc = if ($command) { $command.Source } else {
        Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6/ISCC.exe'
    }
}
& $iscc "/DBuildDir=$release" "/DAppVersion=$version" (Join-Path $root 'installer/we-cut-desktop.iss')
if ($LASTEXITCODE -ne 0) { throw "Inno Setup exited with code $LASTEXITCODE." }
$installer = Join-Path $root 'build/installer/WE-CUT-Desktop-Setup-x64.exe'
$hash = Get-FileHash $installer
[IO.File]::WriteAllText(
    "$installer.sha256",
    "$($hash.Hash.ToLowerInvariant())  $(Split-Path -Leaf $installer)`n",
    [Text.Encoding]::ASCII
)
$hash
