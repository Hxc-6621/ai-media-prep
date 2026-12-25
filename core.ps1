[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$WorkDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$InDir      = Join-Path $WorkDir "01_放入素材"
$OutDir     = Join-Path $WorkDir "02_输出结果"
$DoneDir    = Join-Path $WorkDir "03_已处理归档"
$ConfigPath = Join-Path $WorkDir "config.json"

New-Item -ItemType Directory -Force -Path $InDir, $OutDir, $DoneDir | Out-Null

$script:Config = [ordered]@{
    default_fps       = 10
    default_decimate  = $true
    default_mic       = $false
    default_slice_end = "00:00:15"
    topmost           = $false
}

function Load-Config {
    if (Test-Path -LiteralPath $ConfigPath) {
        try {
            $raw = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -ne $raw.default_fps -and ([int]$raw.default_fps -ge 1) -and ([int]$raw.default_fps -le 120)) {
                $script:Config.default_fps = [int]$raw.default_fps
            }
            if ($null -ne $raw.default_decimate) { $script:Config.default_decimate = [bool]$raw.default_decimate }
            if ($null -ne $raw.default_mic)      { $script:Config.default_mic      = [bool]$raw.default_mic }
            if ($raw.default_slice_end -and ($raw.default_slice_end -match '^(\d+(\.\d+)?|\d{1,2}:\d{2}(:\d{2})?(\.\d+)?)$')) {
                $script:Config.default_slice_end = [string]$raw.default_slice_end
            }
            if ($null -ne $raw.topmost) { $script:Config.topmost = [bool]$raw.topmost }
        } catch {}
    }
}

function Save-Config {
    try {
        Set-Content -LiteralPath $ConfigPath -Value ($script:Config | ConvertTo-Json -Depth 3) -Encoding UTF8
        return $true
    } catch { return $false }
}

Load-Config

function Get-MediaFiles($exts) {
    return @(Get-ChildItem -LiteralPath $InDir -File | Where-Object { $exts -contains $_.Extension.ToLower() })
}

function Test-FFmpegReady {
    if (Get-Command ffmpeg -ErrorAction SilentlyContinue) { return $true }
    Write-Host "`n[缺少依赖] 未检测到 ffmpeg。请先在终端安装：winget install Gyan.FFmpeg（安装后重开窗口）" -ForegroundColor Red
    return $false
}

function Get-DrawtextFontPrefix([string]$fontPath) {
    if (Test-Path -LiteralPath $fontPath) {
        $escaped = $fontPath.Replace('\', '/').Replace(':', '\:')
        return "fontfile='$escaped':"
    }
    return ""
}

function Test-TimestampArg([string]$val) {
    return ($val -match '^(\d+(\.\d+)?|\d{1,2}:\d{2}(:\d{2})?(\.\d+)?)$')
}

function Get-UniqueOutPath([string]$dir, [string]$stem, [string]$ext) {
    $candidate = Join-Path $dir "$stem$ext"
    $idx = 2
    while (Test-Path -LiteralPath $candidate) {
        $candidate = Join-Path $dir "${stem}_${idx}${ext}"
        $idx++
    }
    return $candidate
}

function Set-ClipboardSafe([string]$text) {
    try {
        Set-Clipboard -Value $text
        return $true
    } catch {
        Write-Host "[剪贴板警告] 剪贴板暂时被占用，请直接从输出目录查看结果。" -ForegroundColor Yellow
        return $false
    }
}

function Get-CodeFence([string]$content) {
    $len = 3
    if ($content) {
        $matches = [regex]::Matches($content, '`{3,}')
        foreach ($m in $matches) {
            if ($m.Length -ge $len) { $len = $m.Length + 1 }
        }
    }
    return ('`' * $len)
}

function Split-Note([string]$raw) {
    $text = if ($null -eq $raw) { "" } else { $raw.Trim() }
    if ($text -match '^(.*?)\s+--\s+(.+)$') {
        return @{ Cmd = $matches[1].Trim(); Note = $matches[2].Trim() }
    } elseif ($text -match '^--\s+(.+)$') {
        return @{ Cmd = ""; Note = $matches[1].Trim() }
    }
    return @{ Cmd = $text; Note = "" }
}

while ($true) {
    Clear-Host
    Write-Host "=====================================================" -ForegroundColor Cyan
    Write-Host "          AI 验收工具箱 · CLI 终端版" -ForegroundColor Cyan
    Write-Host "=====================================================" -ForegroundColor Cyan
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        Write-Host "  [警告] 未检测到 ffmpeg（功能 1/2/3/5 需要）：winget install Gyan.FFmpeg" -ForegroundColor Yellow
        Write-Host "-----------------------------------------------------"
    }
    $defMode = if ($script:Config.default_mic) { "留语音" } elseif ($script:Config.default_decimate) { "去静止" } else { "不去静止" }
    Write-Host "  [1] UI 录屏浓缩 (当前默认 $($script:Config.default_fps)fps $defMode；支持如: 1 15 / 1 raw / 1 mic)"
    Write-Host "  [2] 动效局部精审切片 (原帧率 + 帧号水印；支持如: 2 12 20)"
    Write-Host "  [3] 多图 A/B 对比拼图 (横向拼接 + 印文件名)"
    Write-Host "  [4] 项目代码一键打包 (保留相对路径，过滤锁文件，合并为 .md)"
    Write-Host "  [5] 音视频极速抽音 (压成单声道轻量 MP3 喂 AI)"
    Write-Host "-----------------------------------------------------"
    Write-Host "  提示：末尾加「-- 吐槽说明」会自动拼入剪贴板提示词" -ForegroundColor DarkGray
    Write-Host "  [A] 打开「01_放入素材」   [B] 打开「02_输出结果」   [C] 默认设置   [0] 退出"
    Write-Host "=====================================================" -ForegroundColor Cyan

    $rawInput = Read-Host "请输入功能编号或带参数指令并回车"
    $parsed   = Split-Note $rawInput
    $cmd      = $parsed.Cmd
    $note     = $parsed.Note
    if ([string]::IsNullOrWhiteSpace($cmd)) { continue }

    $parts = $cmd -split "\s+"
    $op    = $parts[0].ToUpper()

    switch ($op) {
        "1" {
            if (-not (Test-FFmpegReady)) { Pause; continue }
            $videos = Get-MediaFiles @(".mp4", ".mov", ".mkv", ".webm", ".avi")
            if ($videos.Count -eq 0) { Write-Host "`n[提示] 01_放入素材 里没有视频。" -ForegroundColor Yellow; Pause; continue }

            $fps = [int]$script:Config.default_fps
            $useDec = [bool]$script:Config.default_decimate
            $useMic = [bool]$script:Config.default_mic
            if ($useMic) { $useDec = $false }
            if ($parts.Count -ge 2 -and ($parts[1] -match '^\d+$')) { $fps = [int]$parts[1] }
            if ($fps -lt 1 -or $fps -gt 120) { Write-Host "`n[参数错误] 帧率需在 1~120 之间（如：1 10 或 1 15）。" -ForegroundColor Red; Pause; continue }
            if ($parts -contains "raw" -or $parts -contains "full") { $useDec = $false }
            if ($parts -contains "dec") { $useDec = $true; $useMic = $false }
            if ($parts -contains "mute") { $useMic = $false }
            if ($parts -contains "mic") { $useMic = $true; $useDec = $false }

            $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\arial.ttf"
            $okCount = 0
            foreach ($v in $videos) {
                $stem = if ($useMic) { "$($v.BaseName)_forAI_${fps}fps_mic" } else { "$($v.BaseName)_forAI_${fps}fps" }
                $outMp4 = Get-UniqueOutPath $OutDir $stem ".mp4"
                $vf = "fps=$fps,scale='min(1920\,iw)':-2:flags=lanczos,drawtext=${fontPrefix}text='%{pts\:hms}':x=16:y=16:fontsize=28:fontcolor=white:box=1:boxcolor=black@0.7"
                if ($useDec) { $vf += ",mpdecimate=hi=64*6:lo=64*3:frac=0.02,setpts=N/($fps*TB)" }
                Write-Host "`n[正在浓缩] $($v.Name) (${fps}fps) ..." -ForegroundColor Green
                if ($useMic) {
                    & ffmpeg -y -hide_banner -v warning -stats -i $v.FullName -vf $vf -c:a aac -ac 1 -ar 16000 -b:a 48k -r $fps -c:v libx264 -preset veryfast -tune stillimage -crf 26 -pix_fmt yuv420p $outMp4
                } else {
                    & ffmpeg -y -hide_banner -v warning -stats -i $v.FullName -vf $vf -an -r $fps -c:v libx264 -preset veryfast -tune stillimage -crf 26 -pix_fmt yuv420p $outMp4
                }
                if ($LASTEXITCODE -eq 0) {
                    Move-Item -LiteralPath $v.FullName -Destination $DoneDir -Force
                    $okCount++
                }
            }
            if ($okCount -gt 0) {
                $voiceDesc = if ($useMic) { "带本人语音吐槽，请重点结合语音内容排查" } else { "无声" }
                $prompt = "这是一段网页 UI 与交互验收录屏（${fps}fps 浓缩，左上角为原片时间戳，${voiceDesc}）。`n请完整观看并按「原片时间戳 ｜ 问题模块 ｜ 具体问题与修改建议」输出表格，不要客套。`n重点排查：1. 窄屏/缩放布局挤压或裁切；2. 弹窗/悬浮标遮挡；3. 鼠标轨迹、点击反馈与视觉错位。"
                if ($note) { $prompt += "`n重点关注/吐槽：`n- $note" }
                Set-Content -Path (Join-Path $OutDir "验收提示词.txt") -Value $prompt -Encoding UTF8
                Set-ClipboardSafe $prompt | Out-Null
                Write-Host "`n[完成] 已导出 $okCount 个浓缩视频，提示词已复制到剪贴板！" -ForegroundColor Cyan
                Start-Process $OutDir
            }
            Pause
        }

        "2" {
            if (-not (Test-FFmpegReady)) { Pause; continue }
            $videos = Get-MediaFiles @(".mp4", ".mov", ".mkv", ".webm", ".avi")
            if ($videos.Count -eq 0) { Write-Host "`n[提示] 01_放入素材 里没有视频。" -ForegroundColor Yellow; Pause; continue }
            $v = $videos[0]
            Write-Host "`n当前选中视频：$($v.Name)" -ForegroundColor Green
            if ($parts.Count -ge 3) {
                $start = $parts[1]
                $end   = $parts[2]
            } else {
                $start = Read-Host "输入开始时间 (如 12 或 00:01:12，直接回车默认 00:00:00)"
                $end   = Read-Host "输入结束时间 (如 20 或 00:01:20，直接回车默认 $($script:Config.default_slice_end))"
                if ([string]::IsNullOrWhiteSpace($start)) { $start = "00:00:00" }
                if ([string]::IsNullOrWhiteSpace($end))   { $end   = $script:Config.default_slice_end }
            }
            if (-not (Test-TimestampArg $start) -or -not (Test-TimestampArg $end)) {
                Write-Host "`n[参数错误] 起止时间格式无效（示例：12 20 或 00:01:05 00:01:20）。" -ForegroundColor Red
                Pause; continue
            }
            $safeRange = ("{0}-{1}" -f $start, $end).Replace(":", ".")
            $outSlice = Get-UniqueOutPath $OutDir "$($v.BaseName)_精审切片_$safeRange" ".mp4"
            $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\arial.ttf"
            $vf = "scale='min(1920\,iw)':-2,drawtext=${fontPrefix}text='%{pts\:hms} (F%{n})':x=16:y=16:fontsize=28:fontcolor=yellow:box=1:boxcolor=black@0.7"
            & ffmpeg -y -hide_banner -v warning -stats -ss $start -to $end -i $v.FullName -vf $vf -c:v libx264 -preset fast -crf 20 -c:a aac $outSlice
            if ($LASTEXITCODE -eq 0) {
                $prompt = "这是原帧率局部精审切片（左上角为时间戳与帧号）。请重点检查动效丝滑度、缓动曲线是否生硬、有无掉帧闪烁或转场穿帮，直接报具体时间和修改建议。"
                if ($note) { $prompt += "`n重点关注/吐槽：`n- $note" }
                Set-ClipboardSafe $prompt | Out-Null
                Write-Host "`n[完成] 切片已导出，提示词已复制！" -ForegroundColor Cyan
                Start-Process $OutDir
            }
            Pause
        }

        "3" {
            if (-not (Test-FFmpegReady)) { Pause; continue }
            $imgs = Get-MediaFiles @(".png", ".jpg", ".jpeg", ".webp") | Sort-Object Name
            if ($imgs.Count -lt 2) { Write-Host "`n[提示] 请至少放 2 张截图到 01_放入素材。" -ForegroundColor Yellow; Pause; continue }
            $inputs = @()
            $filters = @()
            $stackLabels = ""
            $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\msyh.ttc"
            for ($i = 0; $i -lt $imgs.Count; $i++) {
                $inputs += @("-i", $imgs[$i].FullName)
                $safeName = $imgs[$i].BaseName -replace "[:'\\\[\];%]", ""
                $filters += "[$i`:v]scale=-2:1080,setsar=1,drawtext=${fontPrefix}text='$safeName':x=20:y=20:fontsize=36:fontcolor=white:box=1:boxcolor=black@0.7[v$i]"
                $stackLabels += "[v$i]"
            }
            $filterComplex = ($filters -join ";") + ";${stackLabels}hstack=inputs=$($imgs.Count)"
            $stamp = Get-Date -Format "HHmmss"
            $outImg = Get-UniqueOutPath $OutDir "AB对比_$stamp" ".jpg"
            & ffmpeg -y -hide_banner -v warning @inputs -filter_complex $filterComplex $outImg
            if ($LASTEXITCODE -eq 0) {
                $prompt = "这是一张多版本 A/B 对比拼图（每张图左上角为文件名）。请直接对比它们在排版、视觉层级、细节修复上的差异，指出哪个更好以及残留问题。"
                if ($note) { $prompt += "`n重点对比/吐槽：`n- $note" }
                Set-ClipboardSafe $prompt | Out-Null
                Write-Host "`n[完成] 对比图已导出，提示词已复制！" -ForegroundColor Cyan
                Start-Process $OutDir
            }
            Pause
        }

        "4" {
            $allowExt = @(".html",".css",".js",".ts",".jsx",".tsx",".py",".json",".md",".ps1",".bat",".cmd",".vue",".svelte")
            $ignoreDir = "(^|\\)(node_modules|\.git|dist|build|\.next|venv|__pycache__)\\"
            $ignoreFiles = @("package-lock.json", "pnpm-lock.yaml", "yarn.lock", "bun.lockb")
            $maxBytes = 512KB
            $inRootLen = $InDir.TrimEnd('\').Length
            $files = @(Get-ChildItem -LiteralPath $InDir -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
                $relPath = $_.FullName.Substring($inRootLen + 1)
                ($allowExt -contains $_.Extension.ToLower()) -and
                ($relPath -notmatch $ignoreDir) -and
                ($ignoreFiles -notcontains $_.Name.ToLower()) -and
                ($_.Name -notmatch '\.min\.(js|css)$')
            })
            if ($files.Count -eq 0) { Write-Host "`n[提示] 01_放入素材 里没有找到代码文件或项目文件夹。" -ForegroundColor Yellow; Pause; continue }

            $sb = New-Object System.Text.StringBuilder
            if ($note) {
                [void]$sb.AppendLine("需求/问题说明：$note")
                [void]$sb.AppendLine("")
            }
            $packed = 0
            $skipped = 0
            $readErrors = 0
            foreach ($f in $files) {
                if ($f.Length -gt $maxBytes) { $skipped++; continue }
                $rel = $f.FullName.Substring($inRootLen + 1).Replace('\', '/')
                $ext = $f.Extension.TrimStart(".")
                try {
                    $content = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 -ErrorAction Stop
                } catch {
                    $readErrors++
                    Write-Host "[跳过] 无法读取 $rel：$($_.Exception.Message)" -ForegroundColor Yellow
                    continue
                }
                if ($null -eq $content) { $content = "" }
                $fence = Get-CodeFence $content
                [void]$sb.AppendLine("### 文件: $rel")
                [void]$sb.AppendLine("$fence$ext")
                [void]$sb.AppendLine($content)
                [void]$sb.AppendLine($fence)
                [void]$sb.AppendLine("")
                $packed++
            }
            if ($packed -eq 0) { Write-Host "`n[提示] 所有代码文件均超过 512KB 或读取失败，未打包。" -ForegroundColor Yellow; Pause; continue }

            $stamp = Get-Date -Format "HHmmss"
            $outMd = Get-UniqueOutPath $OutDir "代码打包_$stamp" ".md"
            $finalText = $sb.ToString()
            Set-Content -Path $outMd -Value $finalText -Encoding UTF8
            Set-ClipboardSafe $finalText | Out-Null
            $skipMsg = if ($skipped -gt 0) { "（已跳过 $skipped 个 >512KB 大文件）" } else { "" }
            $errMsg  = if ($readErrors -gt 0) { "（$readErrors 个读取失败）" } else { "" }
            Write-Host "`n[完成] 共打包 $packed 个文件$skipMsg$errMsg，已保存为 .md 并复制到剪贴板！" -ForegroundColor Cyan
            Start-Process $OutDir
            Pause
        }

        "5" {
            if (-not (Test-FFmpegReady)) { Pause; continue }
            $medias = Get-MediaFiles @(".mp4", ".mov", ".mkv", ".webm", ".wav", ".m4a", ".flac", ".mp3")
            if ($medias.Count -eq 0) { Write-Host "`n[提示] 01_放入素材 里没有音视频文件。" -ForegroundColor Yellow; Pause; continue }
            $okCount = 0
            foreach ($m in $medias) {
                $outMp3 = Get-UniqueOutPath $OutDir "$($m.BaseName)_音频" ".mp3"
                Write-Host "`n[正在抽音] $($m.Name) ..." -ForegroundColor Green
                & ffmpeg -y -hide_banner -v warning -stats -i $m.FullName -vn -ac 1 -ar 16000 -b:a 64k $outMp3
                if ($LASTEXITCODE -eq 0) { $okCount++ }
            }
            if ($okCount -gt 0) {
                Write-Host "`n[完成] 已导出 $okCount 个轻量 MP3 到 02_输出结果！" -ForegroundColor Cyan
                Start-Process $OutDir
            }
            Pause
        }

        "A" { Start-Process $InDir }
        "B" { Start-Process $OutDir }
        "C" {
            Write-Host "`n--- 当前默认设置（保存于 config.json）---" -ForegroundColor Cyan
            $newFps = Read-Host "录屏默认帧率 1~120（当前 $($script:Config.default_fps)，回车保持不变）"
            if (-not [string]::IsNullOrWhiteSpace($newFps)) {
                if ($newFps -match '^\d+$' -and [int]$newFps -ge 1 -and [int]$newFps -le 120) { $script:Config.default_fps = [int]$newFps }
                else { Write-Host "[忽略] 帧率无效，保持原值。" -ForegroundColor Yellow }
            }
            $newDec = Read-Host "默认去除静止帧 y/n（当前 $(if ($script:Config.default_decimate) {'y'} else {'n'})，回车保持不变）"
            if ($newDec -match '^[yYnN]$') { $script:Config.default_decimate = ($newDec -match '^[yY]$') }
            $newMic = Read-Host "默认保留人声吐槽 y/n（当前 $(if ($script:Config.default_mic) {'y'} else {'n'})，回车保持不变）"
            if ($newMic -match '^[yYnN]$') {
                $script:Config.default_mic = ($newMic -match '^[yY]$')
                if ($script:Config.default_mic) { $script:Config.default_decimate = $false }
            }
            $newSlice = Read-Host "切片默认结束时间（当前 $($script:Config.default_slice_end)，回车保持不变）"
            if (-not [string]::IsNullOrWhiteSpace($newSlice)) {
                if (Test-TimestampArg $newSlice.Trim()) { $script:Config.default_slice_end = $newSlice.Trim() }
                else { Write-Host "[忽略] 时间格式无效，保持原值。" -ForegroundColor Yellow }
            }
            if (Save-Config) { Write-Host "[已保存] 新默认配置已写入 config.json！" -ForegroundColor Green }
            Pause
        }
        "0" { break }
        default { Write-Host "无效选项，请重新输入。" -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
}
