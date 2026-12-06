# WE CUT Desktop

Windows x64 edition of WE CUT, based on [Android commit b3efb6f](https://github.com/wesamhassa/-we-cut/commit/b3efb6fb7f20d53aabbaf8d49f952a2e84a6a946). This repository has its own Windows runner, installer, update feed, and CI.

## Install

Download the `WE-CUT-Desktop-Setup-x64` artifact from a successful [Windows Desktop workflow run](https://github.com/wesamhassa/we-cut-desktop/actions/workflows/windows.yml). Extract the ZIP and run `WE-CUT-Desktop-Setup-x64.exe`. The unsigned, per-user installer requires Windows 10 22H2 or Windows 11 on x64. Setup downloads and verifies pinned archives for [FFmpeg](https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/tag/autobuild-2026-12-05-12-43) and [the official LGPL libmpv build](https://github.com/mpv-player/mpv/releases/tag/v0.42.0), so installation requires an internet connection. Local editing works offline after setup.

## Windows behavior

| Feature | Windows behavior |
| --- | --- |
| Audio and video | The existing editing panels use FFmpeg and FFprobe for trimming, audio effects, conversion, combining audio and video, Arabic overlays, subtitle rendering, and export. Noto Naskh Arabic and Roboto are bundled for subtitle rendering. |
| Preview and microphone | Video preview uses Windows Media Foundation and installed Windows codecs. Audio preview uses the Media Kit backend for just_audio. FFmpeg can convert source media to MP4 (H.264/AAC) or WAV for preview. Windows microphone access must be enabled for recording. |
| Import, export, and sharing | Use the file picker or drop one audio/video file onto the home screen. Choose a Windows export folder, including a folder synced by a cloud client. Sharing uses the Windows share sheet and its available targets. |
| Transcription and assistant | Local TXT/SRT/VTT import and editing remain available. Whisper transcription needs the configured HTTPS speech server and token. The AI assistant needs the selected provider’s API key and a connection. |
| Android integrations | Android Share to WE CUT and the Android cloud-provider picker are replaced by drag-and-drop and the Windows folder picker. Phone pairing and remote control were absent from the source commit. Image selection is available for publishing thumbnails. A general still-image slideshow or image timeline is outside the source feature set. |

## Develop and build

Install [Flutter 3.44.0 and Visual Studio with Desktop development with C++](https://docs.flutter.dev/platform-integration/windows/setup), PowerShell 7, and Inno Setup 6.7 or newer. For development, make `ffmpeg.exe` and `ffprobe.exe` available on PATH or set `WE_CUT_FFMPEG_DIR` to the directory containing them. Use an FFmpeg build with libx264, libass, libmp3lame, libopus, libvorbis, and libvpx. When running the app directly from Flutter, set `WE_CUT_LIBMPV` to the absolute path of the extracted `libmpv-2.dll`.

```powershell
./scripts/Get-Fonts.ps1
flutter pub get
flutter analyze --no-fatal-infos
flutter build windows --release
./scripts/Build-Installer.ps1
./scripts/Test-Installer.ps1
```

The installer and its SHA-256 file are written to `build/installer/`. GitHub Actions runs the existing Dart checks, installs the generated EXE to a temporary folder, and exercises audio trimming, loading and seeking in the audio preview, waveform extraction, subtitle burn-in, merging silent clips, and extracting audio. Installer artifacts are uploaded after these checks.

On a Windows desktop with media playback available, run `./scripts/Test-Installer.ps1 -VerifyNativePreview` to also test loading and seeking in the Windows video player. Run this installer test under a test Windows account.

To prepare a release, run [Windows desktop](https://github.com/wesamhassa/we-cut-desktop/actions/workflows/windows.yml) on `main` with **Prepare a draft GitHub release from this verified build** enabled. You can supply a successful push run ID for the same commit to reuse the exact EXE that passed CI. The workflow checks the checksum and attaches the installer and checksum file to a draft. The app's update checker sees the release after publication.
