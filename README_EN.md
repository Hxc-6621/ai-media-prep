# ai-media-prep

[简体中文](./README.md) | **English** | **For AI Agents:** [`llms.txt`](./llms.txt)

A lightweight **local Windows media preprocessing toolbox** built with PowerShell and FFmpeg. It compresses bulky screen recordings, stitches A/B screenshots, slices high-FPS animation clips, bundles source code into Markdown, and extracts lightweight MP3 audio — ready to feed into multimodal AI / VLMs with ready-to-paste review prompts.

Zero installation, 100% local execution, no cloud uploads.

> **Author's note**: "Super smooth to use — one click to grab your latest screen recording right from the UI, and once it's done you can drag the result straight wherever you want."

### One-Line Install (Recommended — Desktop Shortcut, No MOTW Prompt)

```powershell
irm https://raw.githubusercontent.com/Hxc-6621/ai-media-prep/main/install.ps1 | iex
```

> Or download `ai-media-prep-*.zip` (with `SHA256SUMS.txt`) from [Latest Releases](https://github.com/Hxc-6621/ai-media-prep/releases/latest), unzip, and double-click `AI验收工具箱.exe`.

---

## Demo

> One-click **Grab Latest Recording** → 10fps compress (`6.26 MB → 171 KB` in 0.9s) → drag the output straight to your desktop or AI chat:

![ai-media-prep demo](./assets/demo.gif)

---

## Features

| Mode | Purpose | Output |
| :--- | :--- | :--- |
| **1 · Screen Recording Compression** | Shrink large UI recordings for fast, low-token AI review | Default **10fps + static frame removal (`mpdecimate`) + original timestamp overlay**; customizable defaults in `config.json`, plus `raw` and `mic` overrides |
| **2 · Animation Precision Slice** | Inspect short transitions or jank at full framerate | Original FPS clip between start/end timestamps + **timestamp & frame number `(F123)` overlay** |
| **3 · A/B Image Stitch** | Compare multiple UI screenshots side by side | Horizontally stacked image (`1080p` height) with each filename stamped at top-left |
| **4 · Codebase Bundler** | Send a small project or folder to an LLM in one paste | Single `.md` file preserving relative paths; auto-skips `node_modules`, `.git`, lockfiles, minified assets, and files > 512 KB |
| **5 · Fast Audio Extract** | Transcribe or review speech without uploading video | Mono 16kHz 64kbps lightweight `.mp3` |

---

## Two Interfaces Included

- **Desktop GUI (Recommended)**: Double-click `AI验收工具箱.exe` (included in Release zips; open-source C# launcher in [`launcher/Launcher.cs`](./launcher/Launcher.cs) running `app.ps1`; `AI验收工具箱.vbs` kept for legacy fallback)
  - Dark terminal-styled WPF app with drag-and-drop highlight, `Ctrl+V` clipboard screenshot paste, one-click latest screen recording grab, scene lock, Run/Abort button with dynamic input hints, live elapsed timer, drag-out result bar with one-click prompt copy, and one-click FFmpeg install (auto-refreshes `PATH` without restart).
- **CLI Menu**: Double-click `启动工具箱.cmd` (runs `core.ps1`)
  - Minimal console interface without WPF dependency. Supports the same FPS / `raw` / `mic` / `-- note` syntax.

> **If Windows flags a browser-downloaded zip**: Use the one-line PowerShell installer above, or right-click the `.zip` → Properties → check **Unblock** before extracting, or launch directly from PowerShell:
> ```powershell
> powershell -STA -NoProfile -ExecutionPolicy Bypass -File .\app.ps1
> ```

---

## Requirements

- **OS**: Windows 10 / 11 (built-in PowerShell 5.1 or PowerShell 7+)
- **Dependency**: [FFmpeg](https://ffmpeg.org/) (required for modes 1, 2, 3, and 5; mode 4 needs no FFmpeg)

Install FFmpeg via winget:

```powershell
winget install Gyan.FFmpeg
```

Restart the terminal or relaunch the app after installation.

---

## Quick Command Reference

- **Empty Enter (GUI)**: Auto-detects queued file type (video → `1`, 2+ images → `3`, code/folder → `4`, audio → `5`).
- **Compress recording**: `1` (uses saved defaults: initial 10fps, decimated, muted — customize via **设置 / `cfg`**) | `1 15` (custom 15fps) | `1 raw` (no decimation) | `1 mic` (keep audio, no decimation).
- **Slice animation**: `2 12 20` or `2 00:01:05 00:01:20`.
- **Append custom review notes**: Add `-- your note` to any command to inject it into the generated clipboard prompt, e.g.:
  ```text
  1 10 -- focus on modal overlap around 00:18
  ```

---

## Disclaimer & License

- This tool runs strictly locally using PowerShell and FFmpeg and performs **no network uploads**.
- Please **back up important source files** before batch processing. Provided "AS IS" without warranty of any kind; the author is not liable for data loss or issues caused by local usage or third-party dependencies.
- Licensed under the [MIT License](./LICENSE).
