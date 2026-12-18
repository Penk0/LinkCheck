# PingCheck

Portable Windows app for checking game latency and choosing a streaming bitrate before you go live. Previously named LinkCheck.

## Download

[Download PingCheck.exe](https://github.com/Penk0/LinkCheck/raw/refs/heads/main/PingCheck.exe)

Open the executable directly on Windows 10 or 11. No installer or additional runtime download is required on a standard Windows installation (the app uses Windows PowerShell 5.1 and .NET Framework). If Windows application control restricts unsigned executables, the source archive also includes **PingCheck starten.cmd** for environments where Windows PowerShell scripts are permitted.

## Updates

Version 1.3 introduces an integrated updater. If you have an earlier LinkCheck version, download PingCheck.exe once. Subsequently, click **Updates prüfen** in the top-right corner of the app. PingCheck checks the public GitHub repository, verifies the downloaded executable against the published SHA-256 checksum and product version, and asks whether to install it. On confirmation, it closes, replaces the existing executable and restarts. If replacement or restart fails, the updater attempts to preserve or restore the original executable.

The executable must be stored in a folder where your user account can write. The app does not require an installer or administrator privileges.

## Features

- Import installed Steam titles, search and sort your library, and test one or several games.
- Switch between list view with thumbnails and a responsive cover-card grid. PingCheck uses locally cached Steam artwork first and requests Steam CDN cover art if needed. Games without available artwork display a placeholder.
- Open the game editor when needed with **+ Spiel hinzufügen**, or the edit button beside a game.
- Automatically detect the last ROB RUN gameplay server from the local game log.
- Use an optional custom ping target or a clearly labeled general internet ping when a game-specific target is unavailable.
- Measure latency, jitter and responses to eight ICMP requests.
- Check upload with three Cloudflare measurements and receive an OBS video bitrate recommendation. The calculation reserves 1,500 kbit/s for gameplay and voice chat, 160 kbit/s for audio, and 20% for connection fluctuations.

The app is currently in German. Games are saved in the local Windows user profile under PingCheck. Existing LinkCheck game lists are loaded automatically when a PingCheck list has not yet been saved. The single-file executable temporarily extracts its bundled scripts while running.

## Build from source

On Windows, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-Portable.ps1
```

The build produces `PingCheck.exe` and `update.json` in the project directory. Publish both files together in the same commit when releasing an update. Add `-Verify` to run the portable UI checks, or `-VerifyLive` to also run real ping and upload tests and updater UI checks. A live upload test may transfer up to 25 MB of synthetic test data.

The PowerShell interface can also be verified directly with:

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\PingCheck.ps1 -Verify
```
