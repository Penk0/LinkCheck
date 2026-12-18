param(
    [Parameter(Mandatory)][ValidateSet('Prepare','Install')][string]$Mode,
    [string]$CurrentVersion,
    [string]$Candidate,
    [string]$ManifestPath,
    [string]$ArtifactPath,
    [string]$Version,
    [string]$Sha256,
    [string]$Destination,
    [int]$ParentPid,
    [switch]$NoRestart,
    [switch]$VerifyRestart,
    [switch]$Cleanup
)

$ErrorActionPreference = 'Stop'
$manifestUrl = 'https://raw.githubusercontent.com/Penk0/LinkCheck/main/update.json'
$artifactUrl = 'https://raw.githubusercontent.com/Penk0/LinkCheck/main/PingCheck.exe'

function Assert-UpdateMetadata([string]$VersionText,[string]$Hash) {
    $parsed = $null
    if (![version]::TryParse($VersionText,[ref]$parsed) -or $parsed.Revision -lt 0 -or $Hash -notmatch '^[a-fA-F0-9]{64}$') {
        throw 'Ungültige Update-Metadaten.'
    }
}

function Assert-UpdateFile([string]$File,[string]$VersionText,[string]$Hash) {
    Assert-UpdateMetadata $VersionText $Hash
    $info = Get-Item -LiteralPath $File
    if ($info.Length -lt 4096 -or $info.Length -gt 50MB) { throw 'Ungültige Update-Dateigröße.' }
    if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $Hash) { throw 'Update-Prüfsumme stimmt nicht überein.' }
    $metadata = [Diagnostics.FileVersionInfo]::GetVersionInfo($info.FullName)
    if ($metadata.ProductName -ne 'PingCheck' -or [version]$metadata.FileVersion -ne [version]$VersionText) {
        throw 'Update-Dateiversion oder Produktname stimmt nicht überein.'
    }
}

if ($Mode -eq 'Prepare') {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $manifest = if ($ManifestPath) {
        Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    } else {
        (Invoke-WebRequest -UseBasicParsing -Uri "$($manifestUrl)?check=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" -TimeoutSec 20).Content | ConvertFrom-Json
    }
    Assert-UpdateMetadata $manifest.version $manifest.sha256
    if ([version]$manifest.version -le [version]$CurrentVersion) {
        [pscustomobject]@{ Available = $false; Version = $manifest.version }
        return
    }
    $pending = "$Candidate.part"
    $receipt = "$Candidate.receipt"
    try {
        if (Test-Path -LiteralPath $receipt) { [IO.File]::Delete($receipt) }
        if ($ArtifactPath) { [IO.File]::Copy($ArtifactPath,$pending,$true) }
        else { Invoke-WebRequest -UseBasicParsing -Uri "$($artifactUrl)?sha=$($manifest.sha256)" -OutFile $pending -TimeoutSec 30 }
        Assert-UpdateFile $pending $manifest.version $manifest.sha256
        if (Test-Path -LiteralPath $Candidate) { [IO.File]::Replace($pending,$Candidate,[NullString]::Value) }
        else { [IO.File]::Move($pending,$Candidate) }
        [IO.File]::WriteAllLines($receipt,[string[]]@($manifest.version,$manifest.sha256))
        [pscustomobject]@{ Available = $true; Version = $manifest.version }
    } finally {
        if (Test-Path -LiteralPath $pending) { [IO.File]::Delete($pending) }
    }
    return
}

$parentFolder = Split-Path -Parent $Candidate
$replacement = "$Destination.update-$([guid]::NewGuid().ToString('N'))"
$backup = "$Destination.backup-$([guid]::NewGuid().ToString('N'))"
$replaced = $false
try {
    Assert-UpdateFile $Candidate $Version $Sha256
    if ($ParentPid -gt 0) {
        $parent = Get-Process -Id $ParentPid -ErrorAction SilentlyContinue
        if ($parent -and !$parent.WaitForExit(30000)) { throw 'PingCheck konnte nicht beendet werden.' }
    }
    if (!(Test-Path -LiteralPath $Destination -PathType Leaf)) { throw 'Die vorhandene PingCheck-EXE wurde nicht gefunden.' }
    $installed = [Diagnostics.FileVersionInfo]::GetVersionInfo($Destination)
    if ([version]$installed.FileVersion -ge [version]$Version) { throw 'Die installierte Version ist bereits aktuell.' }
    [IO.File]::Copy($Candidate,$replacement,$false)
    Assert-UpdateFile $replacement $Version $Sha256
    [IO.File]::Replace($replacement,$Destination,$backup)
    $replaced = $true
    if (!$NoRestart) {
        $startArgs = @{ FilePath = $Destination; WorkingDirectory = (Split-Path -Parent $Destination); PassThru = $true }
        if ($VerifyRestart) { $startArgs.ArgumentList = '--verify' }
        $newApp = Start-Process @startArgs
        if ($VerifyRestart) {
            if (!$newApp.WaitForExit(30000) -or $newApp.ExitCode -ne 0) { throw 'Die neue PingCheck-Version hat die Startprüfung nicht bestanden.' }
        } elseif ($newApp.WaitForExit(3000) -and $newApp.ExitCode -ne 0) {
            throw 'Die neue PingCheck-Version konnte nicht starten.'
        }
    }
    $replaced = $false
    try { [IO.File]::Delete($backup) } catch { }
    'Update erfolgreich installiert.'
} catch {
    $reason = $_.Exception.Message
    if ($replaced -and (Test-Path -LiteralPath $backup)) {
        try {
            [IO.File]::Replace($backup,$Destination,[NullString]::Value)
            $replaced = $false
        } catch { $reason += " Sicherung: $backup" }
    }
    if (!$NoRestart -and !$VerifyRestart) {
        Add-Type -AssemblyName System.Windows.Forms
        [void][Windows.Forms.MessageBox]::Show("Update fehlgeschlagen: $reason",'PingCheck')
    }
    throw $reason
} finally {
    if (Test-Path -LiteralPath $replacement) { [IO.File]::Delete($replacement) }
    if ($Cleanup) {
        foreach ($name in @('PingCheck.ps1','PingCheck.Worker.ps1','PingCheck.Update.ps1','PingCheck.update.exe','PingCheck.update.exe.receipt')) {
            $file = Join-Path $parentFolder $name
            if (Test-Path -LiteralPath $file) {
                try { [IO.File]::Delete($file) } catch { }
            }
        }
        try { [IO.Directory]::Delete($parentFolder,$false) } catch { }
    }
}
