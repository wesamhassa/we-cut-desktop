param([switch]$VerifyNativePreview)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $root 'build/installer/WE-CUT-Desktop-Setup-x64.exe'
$installDir = Join-Path ($env:RUNNER_TEMP ?? $env:TEMP) "wecut-test-$([guid]::NewGuid())"
$log = "$installDir.log"
$env:WE_CUT_SMOKE_LOG = "$installDir-app.log"

function Invoke-CheckedProcess($Path, $Arguments, $Timeout) {
    $process = Start-Process -FilePath $Path -ArgumentList $Arguments -WorkingDirectory (Split-Path -Parent $Path) -WindowStyle Hidden -PassThru
    if (!$process.WaitForExit($Timeout * 1000)) {
        $process.Kill($true)
        throw "$Path timed out after $Timeout seconds."
    }
    if ($process.ExitCode -ne 0) { throw "$Path exited with code $($process.ExitCode)." }
}

try {
    Invoke-CheckedProcess $installer "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR=`"$installDir`" /LOG=`"$log`"" 420
    $mode = if ($VerifyNativePreview) { '--smoke-test-preview' } else { '--smoke-test' }
    Invoke-CheckedProcess (Join-Path $installDir 'we_cut.exe') $mode 110
    Write-Host 'Verified startup, audio trim, audio preview loading and seeking, waveform, subtitle rendering, video merge, and audio extraction.'
    if ($VerifyNativePreview) { Write-Host 'Verified native video preview loading and seeking.' }
} catch {
    if (Test-Path $log) { Get-Content $log -Tail 50 }
    if (Test-Path $env:WE_CUT_SMOKE_LOG) { Get-Content $env:WE_CUT_SMOKE_LOG }
    throw
} finally {
    $uninstaller = Join-Path $installDir 'unins000.exe'
    if (Test-Path $uninstaller) {
        Invoke-CheckedProcess $uninstaller '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' 60
    }
}
