param([switch]$Verify, [switch]$VerifyLive)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (!(Test-Path -LiteralPath $compiler)) {
        $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
    }
    & $compiler /nologo /target:winexe /platform:anycpu /optimize+ /out:LinkCheck.exe /reference:System.Windows.Forms.dll /resource:LinkCheck.ps1,LinkCheck.ps1 /resource:LinkCheck.Worker.ps1,LinkCheck.Worker.ps1 PortableLauncher.cs
    if ($LASTEXITCODE -ne 0) { throw 'Portable build failed.' }
    if ($Verify -or $VerifyLive) {
        $argument = if ($VerifyLive) { '--verify-live' } else { '--verify' }
        $test = Start-Process -FilePath (Join-Path $PSScriptRoot 'LinkCheck.exe') -ArgumentList $argument -Wait -PassThru -WindowStyle Hidden
        if ($test.ExitCode -ne 0) { throw "Portable verification failed: $($test.ExitCode)" }
    }
} finally { Pop-Location }
