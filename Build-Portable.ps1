param([switch]$Verify, [switch]$VerifyLive)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    foreach ($source in @('PingCheck.ps1','PingCheck.Worker.ps1','PingCheck.Update.ps1')) {
        $parseErrors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $source),[ref]$null,[ref]$parseErrors)
        if ($parseErrors.Count) { throw "Syntax error in ${source}: $($parseErrors[0].Message)" }
    }
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (!(Test-Path -LiteralPath $compiler)) {
        $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
    }
    & $compiler /nologo /target:winexe /platform:anycpu /optimize+ /out:PingCheck.exe /reference:System.Windows.Forms.dll /resource:PingCheck.ps1,PingCheck.ps1 /resource:PingCheck.Worker.ps1,PingCheck.Worker.ps1 /resource:PingCheck.Update.ps1,PingCheck.Update.ps1 PortableLauncher.cs
    if ($LASTEXITCODE -ne 0) { throw 'Portable build failed.' }
    $binary = Get-Item -LiteralPath 'PingCheck.exe'
    $manifest = [ordered]@{
        version = $binary.VersionInfo.FileVersion
        sha256 = (Get-FileHash -LiteralPath $binary.FullName -Algorithm SHA256).Hash
    }
    [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'update.json'), ($manifest | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    if ($Verify -or $VerifyLive) {
        $argument = if ($VerifyLive) { '--verify-live' } else { '--verify' }
        $test = Start-Process -FilePath (Join-Path $PSScriptRoot 'PingCheck.exe') -ArgumentList $argument -Wait -PassThru -WindowStyle Hidden
        if ($test.ExitCode -ne 0) { throw "Portable verification failed: $($test.ExitCode)" }
    }
} finally { Pop-Location }
