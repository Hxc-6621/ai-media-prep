[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

$repo = "Hxc-6621/ai-media-prep"
$installDir = Join-Path $env:LOCALAPPDATA "ai-media-prep"
$tmpZip = Join-Path $env:TEMP ("ai-media-prep-" + [Guid]::NewGuid().ToString("N") + ".zip")

Write-Host "正在安装 ai-media-prep（AI 验收工具箱）..." -ForegroundColor Cyan

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers @{ "User-Agent" = "ai-media-prep-installer" }
    $asset = $release.assets | Where-Object { $_.name -like "*.zip" } | Select-Object -First 1
    if (-not $asset) { throw "未在最新 Release 中找到 Zip 安装包。" }

    Write-Host "下载版本 $($release.tag_name)：$($asset.name) ..." -ForegroundColor Gray
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $tmpZip -UseBasicParsing

    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
    Expand-Archive -Path $tmpZip -DestinationPath $installDir -Force
    Get-ChildItem -LiteralPath $installDir -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

    # 创建桌面快捷方式（优先指向原生 .exe 启动器，已解除安全标记无弹窗）
    $desktop = [Environment]::GetFolderPath("Desktop")
    $lnkPath = Join-Path $desktop "AI验收工具箱.lnk"
    $exePath = Join-Path $installDir "AI验收工具箱.exe"
    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($lnkPath)
    if (Test-Path -LiteralPath $exePath) {
        $sc.TargetPath = $exePath
        $sc.Arguments = ""
    } else {
        $sc.TargetPath = "powershell.exe"
        $sc.Arguments = "-STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$installDir\app.ps1`""
        $sc.WindowStyle = 7
    }
    $sc.WorkingDirectory = $installDir
    $sc.Description = "AI 验收工具箱 (ai-media-prep)"
    $sc.IconLocation = "$env:SystemRoot\System32\shell32.dll,115"
    $sc.Save()

    Write-Host ""
    Write-Host "[安装完成] 安装路径：$installDir" -ForegroundColor Green
    Write-Host "[快捷方式] 已在桌面创建「AI验收工具箱」，直接双击即可使用！" -ForegroundColor Green

    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        Write-Host "[提示] 暂未检测到 ffmpeg，首次打开工具后可点右上角「装 FFmpeg」一键安装。" -ForegroundColor Yellow
    }
} finally {
    if (Test-Path -LiteralPath $tmpZip) { Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue }
}
