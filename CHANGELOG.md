# Changelog

All notable changes to `ai-media-prep` will be documented in this file.

## [1.0.1] - 2026-12-25

### Added
- `launcher/Launcher.cs`: Open-source native Windows `.exe` launcher (`AI验收工具箱.exe`, compiled automatically in CI/Release with zero external SDK dependency) replacing `.vbs` for Windows 11 forward compatibility.
- `install.ps1`: One-line PowerShell installer that downloads the latest Release, unblocks files, and creates a Desktop shortcut (avoids browser MOTW security prompt).
- GitHub Actions CI (`ci.yml`) and automated tagged Release workflow with `SHA256SUMS.txt` (`release.yml`).
- Issue templates for bug reports and feature requests.

## [1.0.0] - 2026-12-25

### Added
- WPF Desktop GUI (`app.ps1`) and CLI edition (`core.ps1`) with 5 preprocessing modes: UI screen recording compression, high-FPS animation slicing, A/B screenshot stitching, project code bundling, and fast audio extraction.
- Bottom dual-state **Run / Abort** button, dynamic input hints, empty-queue guidance, drag-and-drop highlight, live elapsed timer, one-click prompt copy button, and one-click FFmpeg installer with automatic `PATH` refresh.
- `llms.txt` agent entrypoint and bilingual documentation (`README.md`, `README_EN.md`).

### Fixed
- Resolved FFmpeg stderr pipe deadlock via async `ReadToEndAsync()`.
- Terminated background FFmpeg child processes cleanly on window close.
- Fixed `.mp3` smart-enter vs Mode 5 extension mismatch.
- Prevented silent filename overwrites across Modes 1–5 and added timestamp ranges to Mode 2 slice filenames.
- Scoped Mode 4 ignored-directory matching to relative paths and dynamically sized Markdown code fences.
- Added input validation for FPS/timestamps, `try/catch` guards around clipboard access, and partial-failure queue retention.
