# LinkCheck

Portable Windows app for checking game latency and choosing a streaming bitrate before you go live.

## Download

[Download LinkCheck.exe](https://github.com/Penk0/LinkCheck/raw/refs/heads/main/LinkCheck.exe)

Open the executable directly on Windows 10 or 11. No installation or additional runtime download is required on a standard Windows installation (the app uses Windows PowerShell 5.1 and .NET Framework). The executable is unsigned, and Windows application control may block it on managed devices. Where executable execution is restricted, the repository also includes the original PowerShell launcher. Download the source archive, extract it, and use **LinkCheck starten.cmd** if your Windows policy permits it.

## Features

- Import installed Steam titles, search and sort your library, and test one or several games.
- Switch between list view with thumbnails and a cover-card grid. LinkCheck uses locally cached Steam artwork first and requests Steam CDN cover art if needed. Games without available artwork display a placeholder.
- Automatically detect the last ROB RUN gameplay server from the local game log.
- Use an optional custom ping target or a clearly labeled general internet ping when a game-specific target is unavailable.
- Measure latency, jitter and responses to eight ICMP requests.
- Check upload with three Cloudflare measurements and receive an OBS video bitrate recommendation. The calculation reserves 1,500 kbit/s for gameplay and voice chat, 160 kbit/s for audio, and 20% for connection fluctuations.

The app is currently in German. It saves your games in your local Windows user profile. The single-file executable temporarily extracts its bundled scripts while running.

## Build from source

On Windows, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-Portable.ps1
```

The build produces `LinkCheck.exe` in the project directory. Add `-Verify` to run the portable UI checks, or `-VerifyLive` to also run real ping and upload tests. A live upload test may transfer up to 25 MB of synthetic test data.

The PowerShell interface can also be verified directly with:

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\LinkCheck.ps1 -Verify
```
