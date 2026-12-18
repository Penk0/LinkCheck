param(
    [Parameter(Mandatory)][ValidateSet('Ping','Upload')][string]$Mode,
    [object[]]$Games,
    [string]$UploadUrl = 'https://speed.cloudflare.com/__up',
    [string]$RobRunLogDirectory = (Join-Path ([Environment]::GetFolderPath('UserProfile')) 'AppData\LocalLow\Kefir\ROB RUN')
)

$ErrorActionPreference = 'Stop'
function Find-RobRunHost([string]$Directory) {
    # Only a completed connection to the gameplay peer identifies a match server.
    $pattern = '^\s*\[Network\] ConnectUpdater\.PeerConnect complete id=battle address=(?<ip>(?:[0-9]{1,3}\.){3}[0-9]{1,3}):[0-9]{1,5}(?=\s|$)'
    foreach ($name in @('Player.log','Player-prev.log')) {
        $path = Join-Path $Directory $name
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        $last = $null
        try {
            foreach ($line in Get-Content -LiteralPath $path -Encoding UTF8 -ReadCount 1) {
                if ($line -notmatch $pattern) { continue }
                $address = $null
                if ([Net.IPAddress]::TryParse($Matches.ip, [ref]$address) -and $address.ToString() -eq $Matches.ip) {
                    $last = $address.ToString()
                }
            }
        } catch {
            continue
        }
        if ($last) { return $last }
    }
}

function Measure-Ping([string]$Target) {
    $times = @()
    $problem = ''
    $ping = New-Object System.Net.NetworkInformation.Ping
    try {
        for ($i = 0; $i -lt 8; $i++) {
            $reply = $ping.Send($Target, 1000)
            if ($reply.Status -eq 'Success') { $times += [double]$reply.RoundtripTime }
            if ($i -lt 7) { Start-Sleep -Milliseconds 250 }
        }
    } catch {
        $problem = $_.Exception.GetBaseException().Message
    } finally {
        $ping.Dispose()
    }
    $average = $null
    $jitter = $null
    if ($times.Count) {
        $average = ($times | Measure-Object -Average).Average
    }
    if ($times.Count -gt 1) {
        $changes = for ($i = 1; $i -lt $times.Count; $i++) {
            [Math]::Abs($times[$i] - $times[$i-1])
        }
        $jitter = ($changes | Measure-Object -Average).Average
    }
    [pscustomobject]@{
        Average = $average; Jitter = $jitter; Replies = $times.Count; Error = $problem
    }
}

if ($Mode -eq 'Ping') {
    $reference = $null
    foreach ($game in $Games) {
        $source = 'Manual'
        $target = $game.host
        if (!$target -and ($game.name -replace '\s', '') -eq 'RobRun') {
            $target = Find-RobRunHost $RobRunLogDirectory
            $source = 'RobRun'
        }
        $gamePing = $null
        if ($target) {
            $gamePing = Measure-Ping $target
        }
        $referencePing = $null
        if (!$gamePing -or (!$gamePing.Replies -and $source -eq 'RobRun')) {
            if (!$reference) { $reference = Measure-Ping '1.1.1.1' }
            $referencePing = $reference
        }
        [pscustomobject]@{
            Id = $game.id; Target = $target; Source = $source
            GamePing = $gamePing; ReferencePing = $referencePing
        }
    }
    return
}
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$client = New-Object System.Net.Http.HttpClient
$client.Timeout = [TimeSpan]::FromSeconds(15)
function Measure-Upload([byte[]]$Payload) {
    $body = [System.Net.Http.ByteArrayContent]::new($Payload)
    $body.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new('application/octet-stream')
    $timer = [Diagnostics.Stopwatch]::StartNew()
    try {
        $reply = $client.PostAsync($UploadUrl, $body).GetAwaiter().GetResult()
        try {
            $timer.Stop()
            $null = $reply.EnsureSuccessStatusCode()
            return ($Payload.Length * 8 / 1e6 / $timer.Elapsed.TotalSeconds)
        } finally {
            $reply.Dispose()
        }
    } finally {
        $body.Dispose()
    }
}

try {
    $probe = Measure-Upload ([byte[]]::new(131072))
    $sampleSize = [int][Math]::Max(131072, [Math]::Min(8000000, $probe * 250000))
    $payload = [byte[]]::new($sampleSize)
    $samples = @(Measure-Upload $payload; Measure-Upload $payload; Measure-Upload $payload)
    [pscustomobject]@{
        Median = ($samples | Sort-Object)[1]
        Minimum = ($samples | Measure-Object -Minimum).Minimum
    }
} finally {
    $client.Dispose()
}
