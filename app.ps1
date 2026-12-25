Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$WorkDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$InDir      = Join-Path $WorkDir "01_放入素材"
$OutDir     = Join-Path $WorkDir "02_输出结果"
$DoneDir    = Join-Path $WorkDir "03_已处理归档"
$TmpDir     = Join-Path $WorkDir "_tmp_clip"
$ConfigPath = Join-Path $WorkDir "config.json"
New-Item -ItemType Directory -Force -Path $InDir, $OutDir, $DoneDir, $TmpDir | Out-Null

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="AI 验收工具箱 · Terminal UI" Height="680" Width="820"
        WindowStartupLocation="CenterScreen" Background="#121418" Foreground="#E6EAF0"
        FontFamily="Microsoft YaHei UI" AllowDrop="True">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Background" Value="#222630"/>
            <Setter Property="Foreground" Value="#DCE2EC"/>
            <Setter Property="BorderBrush" Value="#343B4B"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="9,5"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#2E3545"/>
                                <Setter Property="BorderBrush" Value="#5B8DEF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="115"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- 0. 顶栏 -->
        <DockPanel Grid.Row="0" Margin="0,0,0,10">
            <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                <TextBlock Text="AI 验收工具箱" FontSize="18" FontWeight="Bold" Foreground="#FFFFFF" VerticalAlignment="Center"/>
                <TextBlock Name="TxtStatus" Text="· 就绪" FontSize="12" Foreground="#6EE7B7" Margin="10,2,0,0" VerticalAlignment="Center"/>
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
                <CheckBox Name="ChkTop" Content="置顶" IsChecked="False" Foreground="#9BA4B5" VerticalAlignment="Center" Margin="0,0,10,0" FontSize="12"/>
                <Button Name="BtnInstallFFmpeg" Content="装 FFmpeg" Visibility="Collapsed" Background="#3B1D24" BorderBrush="#EF4444" Foreground="#FCA5A5" Margin="0,0,6,0"/>
                <Button Name="BtnGrabLatest" Content="抓最新录屏" Background="#1D2E2A" BorderBrush="#2E6F5E" Foreground="#6EE7B7" Margin="0,0,6,0"/>
                <Button Name="BtnRecallOut" Content="成品" Margin="0,0,6,0"/>
                <Button Name="BtnOpenIn" Content="素材" Margin="0,0,6,0"/>
                <Button Name="BtnOpenOut" Content="输出" Background="#1E3354" BorderBrush="#3B66A8" Margin="0,0,6,0"/>
                <Button Name="BtnClear" Content="清空" Margin="0,0,6,0"/>
                <Button Name="BtnSettings" Content="设置" Background="#1E293B" BorderBrush="#475569" Foreground="#CBD5E1" Margin="0,0,6,0"/>
                <Button Name="BtnHelp" Content="说明 ?" Background="#2A2438" BorderBrush="#6D54A8" Foreground="#DDD6FE"/>
            </StackPanel>
        </DockPanel>

        <!-- 1. 场景卡片栏（点击即可锁定/解锁该场景） -->
        <UniformGrid Grid.Row="1" Columns="5" Margin="0,0,0,10">
            <Button Name="BtnScene1" Margin="0,0,6,0" Padding="6,7" Background="#1A2230" BorderBrush="#2E4263">
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Text="1 · 录屏浓缩" FontWeight="Bold" FontSize="12" Foreground="#93C5FD" HorizontalAlignment="Center"/>
                    <TextBlock Name="TxtScene1Sub" Text="默认 10fps / 去静止" FontSize="10" Foreground="#7C8BA1" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                </StackPanel>
            </Button>
            <Button Name="BtnScene2" Margin="0,0,6,0" Padding="6,7" Background="#242018" BorderBrush="#594823">
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Text="2 · 动效切片" FontWeight="Bold" FontSize="12" Foreground="#FCD34D" HorizontalAlignment="Center"/>
                    <TextBlock Text="原帧率 + 帧号" FontSize="10" Foreground="#9E9275" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                </StackPanel>
            </Button>
            <Button Name="BtnScene3" Margin="0,0,6,0" Padding="6,7" Background="#201C2B" BorderBrush="#4C3B73">
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Text="3 · A/B 拼图" FontWeight="Bold" FontSize="12" Foreground="#C4B5FD" HorizontalAlignment="Center"/>
                    <TextBlock Text="多图横向对比" FontSize="10" Foreground="#8F84A8" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                </StackPanel>
            </Button>
            <Button Name="BtnScene4" Margin="0,0,6,0" Padding="6,7" Background="#182622" BorderBrush="#2A5C4D">
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Text="4 · 代码打包" FontWeight="Bold" FontSize="12" Foreground="#6EE7B7" HorizontalAlignment="Center"/>
                    <TextBlock Text="合并单份 .md" FontSize="10" Foreground="#739E90" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                </StackPanel>
            </Button>
            <Button Name="BtnScene5" Margin="0" Padding="6,7" Background="#291C22" BorderBrush="#6B344B">
                <StackPanel HorizontalAlignment="Center">
                    <TextBlock Text="5 · 极速抽音" FontWeight="Bold" FontSize="12" Foreground="#F9A8D4" HorizontalAlignment="Center"/>
                    <TextBlock Text="压成轻量 MP3" FontSize="10" Foreground="#A37A8E" HorizontalAlignment="Center" Margin="0,2,0,0"/>
                </StackPanel>
            </Button>
        </UniformGrid>

        <!-- 2. 可折叠面板区：说明 & 自定义默认设置（互斥展开） -->
        <StackPanel Grid.Row="2">
            <Border Name="PnlHelp" Visibility="Collapsed" Background="#171A22" BorderBrush="#4C3B73" BorderThickness="1" CornerRadius="6" Padding="12,10" Margin="0,0,0,10">
                <StackPanel>
                    <DockPanel Margin="0,0,0,6">
                        <TextBlock Text="使用说明书（点上方场景卡片可锁定模式，再点解锁）" FontWeight="Bold" FontSize="12" Foreground="#FFFFFF"/>
                        <TextBlock Text="敲 ? 或点右上角「说明 ?」随时收起" DockPanel.Dock="Right" FontSize="11" Foreground="#8E96A4"/>
                    </DockPanel>
                    <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="12" Foreground="#93C5FD" TextWrapping="Wrap"
                               Text="■ [1 录屏浓缩]  1 (按默认设置，初始10fps去静止)  |  1 15 (指定帧率)  |  1 raw (不去静止)  |  1 mic (保留语音吐槽)"/>
                    <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="12" Foreground="#FCD34D" Margin="0,4,0,0" TextWrapping="Wrap"
                               Text="■ [2 动效切片]  2 (回车后分步问起止时间)  |  2 12 20 (直接切12~20秒)  |  2 00:01:05 00:01:20"/>
                    <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="12" Foreground="#C4B5FD" Margin="0,4,0,0" TextWrapping="Wrap"
                               Text="■ [3 A/B拼图]   拖入或 Ctrl+V 粘贴 2 张以上截图，敲 3 或直接空回车横向拼接并印文件名"/>
                    <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="12" Foreground="#6EE7B7" Margin="0,4,0,0" TextWrapping="Wrap"
                               Text="■ [4 代码打包]  拖入代码文件或项目文件夹，敲 4 自动过滤 node_modules/.git 合并为 .md 并复制"/>
                    <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="12" Foreground="#F9A8D4" Margin="0,4,0,0" TextWrapping="Wrap"
                               Text="■ [5 极速抽音]  拖入音视频，敲 5 提取单声道轻量 MP3 喂给 AI 听节奏或转文字"/>
                    <Border Background="#111319" CornerRadius="4" Padding="8,5" Margin="0,6,0,0">
                        <TextBlock FontFamily="Consolas, Microsoft YaHei UI" FontSize="11.5" Foreground="#E2E8F0" TextWrapping="Wrap"
                                   Text="★ 省事技巧：点右上角「设置」自定义默认帧率/去静止/语音（自动存 config.json） | 末尾加 -- 吐槽内容 自动拼进剪贴板 | Esc 急停 | cls 清屏"/>
                    </Border>
                </StackPanel>
            </Border>

            <Border Name="PnlSettings" Visibility="Collapsed" Background="#171B24" BorderBrush="#3B66A8" BorderThickness="1" CornerRadius="6" Padding="12,10" Margin="0,0,0,10">
                <StackPanel>
                    <DockPanel Margin="0,0,0,8">
                        <TextBlock Text="默认偏好设置（保存至本地 config.json，GUI 与 CLI 共用）" FontWeight="Bold" FontSize="12" Foreground="#FFFFFF"/>
                        <TextBlock Text="敲 cfg 或点「设置」收起" DockPanel.Dock="Right" FontSize="11" Foreground="#8E96A4"/>
                    </DockPanel>
                    <WrapPanel VerticalAlignment="Center">
                        <TextBlock Text="录屏默认帧率(fps):" Foreground="#CBD5E1" FontSize="12" VerticalAlignment="Center" Margin="0,0,6,6"/>
                        <TextBox Name="TxtCfgFps" Width="52" Text="10" Background="#0F131A" Foreground="#FFFFFF" BorderBrush="#3B485E" BorderThickness="1" Padding="5,2" FontSize="12" Margin="0,0,16,6" VerticalContentAlignment="Center"/>
                        <CheckBox Name="ChkCfgDec" Content="默认去除静止帧" IsChecked="True" Foreground="#CBD5E1" FontSize="12" VerticalAlignment="Center" Margin="0,0,16,6"/>
                        <CheckBox Name="ChkCfgMic" Content="默认保留语音(自动关去静止)" IsChecked="False" Foreground="#CBD5E1" FontSize="12" VerticalAlignment="Center" Margin="0,0,16,6"/>
                        <TextBlock Text="切片默认结束:" Foreground="#CBD5E1" FontSize="12" VerticalAlignment="Center" Margin="0,0,6,6"/>
                        <TextBox Name="TxtCfgSliceEnd" Width="76" Text="00:00:15" Background="#0F131A" Foreground="#FFFFFF" BorderBrush="#3B485E" BorderThickness="1" Padding="5,2" FontSize="12" Margin="0,0,14,6" VerticalContentAlignment="Center"/>
                        <Button Name="BtnSaveCfg" Content="保存生效" Background="#1D4ED8" BorderBrush="#3B82F6" Foreground="#FFFFFF" Padding="10,3" FontSize="12" Margin="0,0,6,6"/>
                        <Button Name="BtnResetCfg" Content="恢复默认" Padding="8,3" FontSize="12" Margin="0,0,0,6"/>
                    </WrapPanel>
                </StackPanel>
            </Border>
        </StackPanel>

        <!-- 3. 待处理队列 -->
        <Border Name="BdrQueue" Grid.Row="3" Background="#181B22" BorderBrush="#343B4B" BorderThickness="1" CornerRadius="6" Padding="8,6" Margin="0,0,0,10">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <TextBlock Name="TxtQueueTitle" Grid.Row="0" Text="待处理队列 (0) — 拖入文件或 Ctrl+V 粘贴截图（双击/Del移除单条，留空读素材目录）" FontSize="11" Foreground="#8E96A4" Margin="0,0,0,4"/>
                <ListBox Name="LstFiles" Grid.Row="1" Background="#121418" Foreground="#D8DEE9" BorderThickness="0" FontSize="12" FontFamily="Consolas, Microsoft YaHei UI"/>
                <TextBlock Name="TxtQueueEmpty" Grid.Row="1" Text="拖入视频 / 截图 / 代码文件夹到窗口，或按 Ctrl+V 粘贴截图（也可点右上角「抓最新录屏」）"
                           FontSize="12" Foreground="#525B6C" HorizontalAlignment="Center" VerticalAlignment="Center" IsHitTestVisible="False"/>
            </Grid>
        </Border>

        <!-- 4. 内嵌 CMD 终端 -->
        <Border Grid.Row="4" Background="#0B0D11" BorderBrush="#2A303E" BorderThickness="1" CornerRadius="6" Padding="2" Margin="0,0,0,10">
            <TextBox Name="TxtConsole" Background="#0B0D11" Foreground="#D1FAE5" BorderThickness="0"
                     FontFamily="Consolas, Microsoft YaHei UI" FontSize="13" IsReadOnly="True"
                     VerticalScrollBarVisibility="Auto" TextWrapping="Wrap" Padding="8"/>
        </Border>

        <!-- 5. 最新成品拖出栏（支持多文件一起拖出 + 手动关闭 + 随时召回） -->
        <Border Name="PnlLastOut" Grid.Row="5" Visibility="Collapsed" Background="#16263A" BorderBrush="#3B82F6" BorderThickness="1" CornerRadius="6" Padding="10,6" Margin="0,0,0,10">
            <DockPanel>
                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                    <Button Name="BtnCopyPrompt" Content="复制提示词" Visibility="Collapsed" Background="#1D2E2A" BorderBrush="#2E6F5E" Foreground="#6EE7B7" Padding="8,3" FontSize="11" Margin="6,0,0,0"/>
                    <Button Name="BtnPreviewOut" Content="预览" Padding="8,3" FontSize="11" Margin="6,0,0,0"/>
                    <Button Name="BtnLocateOut" Content="定位" Padding="8,3" FontSize="11" Margin="6,0,0,0"/>
                    <Button Name="BtnCloseOut" Content="×" Padding="8,2" FontSize="12" FontWeight="Bold" Foreground="#FCA5A5" Background="#2B1D24" BorderBrush="#7F1D1D" Margin="6,0,0,0"/>
                </StackPanel>
                <Border Name="DragOutArea" Background="Transparent" Cursor="Hand" VerticalAlignment="Center">
                    <TextBlock Name="TxtLastOut" Text="按住此处直接拖给 AI" Foreground="#93C5FD" FontSize="12" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                </Border>
            </DockPanel>
        </Border>

        <!-- 6. 底部命令行输入栏 -->
        <Border Grid.Row="6" Background="#181C24" BorderBrush="#4B6EAF" BorderThickness="1.5" CornerRadius="6" Padding="10,6">
            <DockPanel>
                <TextBlock Name="TxtPrompt" DockPanel.Dock="Left" Text="CMD &gt;" FontFamily="Consolas, Microsoft YaHei UI" FontSize="13" FontWeight="Bold" Foreground="#60A5FA" VerticalAlignment="Center" Margin="0,0,8,0"/>
                <Button Name="BtnRun" DockPanel.Dock="Right" Content="执行 ↵" Background="#2563EB" BorderBrush="#3B82F6" Foreground="#FFFFFF" FontWeight="Bold" Padding="12,4" FontSize="12" Margin="8,0,0,0"/>
                <Grid>
                    <TextBlock Name="TxtCmdHint" Text="拖入文件后直接点右侧「执行」或敲回车自动处理 | 输入 ? 查看全部参数"
                               FontFamily="Consolas, Microsoft YaHei UI" FontSize="12.5" Foreground="#5B6577"
                               VerticalAlignment="Center" Margin="2,0,0,0" IsHitTestVisible="False"/>
                    <TextBox Name="TxtCmd" Background="Transparent" Foreground="#FFFFFF" CaretBrush="#60A5FA" BorderThickness="0"
                             FontFamily="Consolas, Microsoft YaHei UI" FontSize="14" VerticalContentAlignment="Center"/>
                </Grid>
            </DockPanel>
        </Border>
    </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$BdrQueue      = $window.FindName("BdrQueue")
$LstFiles      = $window.FindName("LstFiles")
$TxtQueueTitle = $window.FindName("TxtQueueTitle")
$TxtQueueEmpty = $window.FindName("TxtQueueEmpty")
$TxtConsole    = $window.FindName("TxtConsole")
$TxtPrompt     = $window.FindName("TxtPrompt")
$TxtCmd        = $window.FindName("TxtCmd")
$TxtCmdHint    = $window.FindName("TxtCmdHint")
$BtnRun        = $window.FindName("BtnRun")
$BtnInstallFF  = $window.FindName("BtnInstallFFmpeg")
$BtnCopyPrompt = $window.FindName("BtnCopyPrompt")
$TxtStatus     = $window.FindName("TxtStatus")
$ChkTop         = $window.FindName("ChkTop")
$PnlHelp        = $window.FindName("PnlHelp")
$PnlSettings    = $window.FindName("PnlSettings")
$BtnSettings    = $window.FindName("BtnSettings")
$TxtScene1Sub   = $window.FindName("TxtScene1Sub")
$TxtCfgFps      = $window.FindName("TxtCfgFps")
$ChkCfgDec      = $window.FindName("ChkCfgDec")
$ChkCfgMic      = $window.FindName("ChkCfgMic")
$TxtCfgSliceEnd = $window.FindName("TxtCfgSliceEnd")
$BtnSaveCfg     = $window.FindName("BtnSaveCfg")
$BtnResetCfg    = $window.FindName("BtnResetCfg")
$PnlLastOut     = $window.FindName("PnlLastOut")
$DragOutArea   = $window.FindName("DragOutArea")
$TxtLastOut    = $window.FindName("TxtLastOut")

$SceneBtns = @{
    "1" = @{ Btn = $window.FindName("BtnScene1"); Name = "录屏浓缩"; Bg = "#1A2230"; Bd = "#2E4263"; ActiveBg = "#1E3A5F"; ActiveBd = "#60A5FA" }
    "2" = @{ Btn = $window.FindName("BtnScene2"); Name = "动效切片"; Bg = "#242018"; Bd = "#594823"; ActiveBg = "#423315"; ActiveBd = "#FCD34D" }
    "3" = @{ Btn = $window.FindName("BtnScene3"); Name = "A/B拼图";  Bg = "#201C2B"; Bd = "#4C3B73"; ActiveBg = "#352654"; ActiveBd = "#C4B5FD" }
    "4" = @{ Btn = $window.FindName("BtnScene4"); Name = "代码打包"; Bg = "#182622"; Bd = "#2A5C4D"; ActiveBg = "#1A4538"; ActiveBd = "#6EE7B7" }
    "5" = @{ Btn = $window.FindName("BtnScene5"); Name = "极速抽音"; Bg = "#291C22"; Bd = "#6B344B"; ActiveBg = "#4A2135"; ActiveBd = "#F9A8D4" }
}

$script:Queue         = New-Object System.Collections.Generic.List[string]
$script:JobQueue      = New-Object System.Collections.Queue
$script:History       = New-Object System.Collections.Generic.List[string]
$script:HistIdx       = -1
$script:CurrentProc   = $null
$script:ErrReadTask   = $null
$script:CurrentJob    = $null
$script:OnAllDone     = $null
$script:IsBusy        = $false
$script:State         = "IDLE"
$script:LockedScene   = $null
$script:PendingVid    = $null
$script:PendingNote   = ""
$script:BatchOutFiles = New-Object System.Collections.Generic.List[string]
$script:SucceededSrcs = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
$script:FailedCount   = 0
$script:ReadyOutFiles = @()
$script:LastPrompt    = ""
$script:HadSuccess    = $false
$script:ClipSeq       = 0
$script:LoadingConfig = $false
$script:Config        = [ordered]@{
    default_fps       = 10
    default_decimate  = $true
    default_mic       = $false
    default_slice_end = "00:00:15"
    topmost           = $false
}

function Sync-ConfigUI {
    $script:LoadingConfig = $true
    try {
        $TxtCfgFps.Text      = [string]$script:Config.default_fps
        $ChkCfgDec.IsChecked = [bool]$script:Config.default_decimate
        $ChkCfgMic.IsChecked = [bool]$script:Config.default_mic
        $TxtCfgSliceEnd.Text = [string]$script:Config.default_slice_end
        $ChkTop.IsChecked    = [bool]$script:Config.topmost
        $window.Topmost      = [bool]$script:Config.topmost
        $modeLbl = if ($script:Config.default_mic) { "留语音" } elseif ($script:Config.default_decimate) { "去静止" } else { "不去静止" }
        $TxtScene1Sub.Text   = "默认 $($script:Config.default_fps)fps / $modeLbl"
    } finally {
        $script:LoadingConfig = $false
    }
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
            if ($raw.default_slice_end -and (Test-TimestampArg ([string]$raw.default_slice_end))) {
                $script:Config.default_slice_end = [string]$raw.default_slice_end
            }
            if ($null -ne $raw.topmost) { $script:Config.topmost = [bool]$raw.topmost }
        } catch {
            Out-Line "[配置警告] 读取 config.json 失败，已回退默认配置。"
        }
    }
    Sync-ConfigUI
}

function Save-Config {
    try {
        $json = $script:Config | ConvertTo-Json -Depth 3
        Set-Content -LiteralPath $ConfigPath -Value $json -Encoding UTF8
        return $true
    } catch {
        Out-Line "[配置警告] 保存 config.json 失败：$($_.Exception.Message)"
        return $false
    }
}

function Out-Line([string]$msg) {
    $ts = Get-Date -Format "HH:mm:ss"
    $TxtConsole.AppendText("[$ts] $msg`r`n")
    $TxtConsole.ScrollToEnd()
}

function Format-Size([long]$bytes) {
    if ($bytes -ge 1MB) { return "{0:N2} MB" -f ($bytes / 1MB) }
    return "{0:N0} KB" -f ($bytes / 1KB)
}

function Set-ClipboardSafe([string]$text, [string]$okMsg = "") {
    $script:LastPrompt = $text
    if ($BtnCopyPrompt) {
        $BtnCopyPrompt.Visibility = if ([string]::IsNullOrEmpty($text)) { [System.Windows.Visibility]::Collapsed } else { [System.Windows.Visibility]::Visible }
    }
    for ($attempt = 1; $attempt -le 2; $attempt++) {
        try {
            [Windows.Clipboard]::SetText($text)
            if ($okMsg) { Out-Line $okMsg }
            return $true
        } catch {
            if ($attempt -eq 1) { Start-Sleep -Milliseconds 80 }
            else { Out-Line "[剪贴板警告] 剪贴板暂时被其他程序占用，可点「复制提示词」重试或查看输出目录。" }
        }
    }
    return $false
}

function Test-TimestampArg([string]$val) {
    return ($val -match '^(\d+(\.\d+)?|\d{1,2}:\d{2}(:\d{2})?(\.\d+)?)$')
}

function Get-UniqueOutPath([string]$dir, [string]$stem, [string]$ext, [System.Collections.Generic.HashSet[string]]$reserved) {
    $candidate = Join-Path $dir "$stem$ext"
    $idx = 2
    while ((Test-Path -LiteralPath $candidate) -or ($reserved -and $reserved.Contains($candidate.ToLowerInvariant()))) {
        $candidate = Join-Path $dir "${stem}_${idx}${ext}"
        $idx++
    }
    if ($reserved) { [void]$reserved.Add($candidate.ToLowerInvariant()) }
    return $candidate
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

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath    = [Environment]::GetEnvironmentVariable("Path", "User")
    $combined    = @($machinePath, $userPath) | Where-Object { $_ }
    if ($combined.Count -gt 0) { $env:Path = $combined -join ";" }
}

function Set-RunButtonBusy([bool]$busy) {
    if ($busy) {
        $BtnRun.Content     = "急停 Esc"
        $BtnRun.Background  = "#991B1B"
        $BtnRun.BorderBrush = "#EF4444"
    } else {
        $BtnRun.Content     = "执行 ↵"
        $BtnRun.Background  = "#2563EB"
        $BtnRun.BorderBrush = "#3B82F6"
    }
}

function Test-FFmpegReady {
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        Refresh-ProcessPath
    }
    if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
        $BtnInstallFF.Visibility = [System.Windows.Visibility]::Collapsed
        return $true
    }
    $BtnInstallFF.Visibility = [System.Windows.Visibility]::Visible
    Out-Line "[缺少依赖] 未检测到 ffmpeg。可点右上角「装 FFmpeg」一键安装（装完无需重启窗口）"
    $TxtStatus.Text = "· 缺少 ffmpeg"
    $TxtStatus.Foreground = "#F87171"
    return $false
}

function Get-DrawtextFontPrefix([string]$fontPath) {
    if (Test-Path -LiteralPath $fontPath) {
        $escaped = $fontPath.Replace('\', '/').Replace(':', '\:')
        return "fontfile='$escaped':"
    }
    return ""
}

function Refresh-Prompt {
    if ($script:State -eq "WAIT_SLICE") {
        $TxtPrompt.Text = "起止时间 >"
        $TxtPrompt.Foreground = "#FCD34D"
        $TxtCmdHint.Text = "输入两个时间如 12 20（直接回车默认 0~$($script:Config.default_slice_end)，输入 q 取消）"
    } elseif ($script:LockedScene) {
        $n = $SceneBtns[$script:LockedScene].Name
        $TxtPrompt.Text = "[锁$($script:LockedScene)·$n] >"
        $TxtPrompt.Foreground = $SceneBtns[$script:LockedScene].ActiveBd
        $defMode = if ($script:Config.default_mic) { "留语音" } elseif ($script:Config.default_decimate) { "去静止" } else { "不去静止" }
        $TxtCmdHint.Text = switch ($script:LockedScene) {
            "1" { "直接回车 $($script:Config.default_fps)fps $defMode | 可输: 15 / raw / mic / 直接打吐槽文字" }
            "2" { "输入起止时间如 12 20 或 00:01:05 00:01:20（留空回车按提示输入）" }
            "3" { "拖入或 Ctrl+V 粘贴 >=2 张截图，直接回车拼图（可直接打对比重点）" }
            "4" { "拖入代码文件或项目文件夹，直接回车打包为 .md（可直接打需求说明）" }
            "5" { "拖入音视频文件，直接回车提取轻量单声道 MP3" }
            default { "直接回车执行，或输入吐槽说明" }
        }
    } else {
        $TxtPrompt.Text = "CMD >"
        $TxtPrompt.Foreground = "#60A5FA"
        $TxtCmdHint.Text = "拖入文件后直接点右侧「执行」或敲回车自动处理 | 点「设置」自定义默认参数"
    }
    $TxtCmdHint.Visibility = if ([string]::IsNullOrEmpty($TxtCmd.Text)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
}

function Toggle-SceneLock([string]$sceneId) {
    if ($script:LockedScene -eq $sceneId) {
        $script:LockedScene = $null
        Out-Line "[解锁] 已退出场景锁定"
    } else {
        $script:LockedScene = $sceneId
        Out-Line "[锁定] 已锁定场景 [$sceneId · $($SceneBtns[$sceneId].Name)] —— 拖入文件后可直接打吐槽回车，再点卡片解锁"
    }
    foreach ($k in $SceneBtns.Keys) {
        $cfg = $SceneBtns[$k]
        if ($k -eq $script:LockedScene) {
            $cfg.Btn.Background = $cfg.ActiveBg
            $cfg.Btn.BorderBrush = $cfg.ActiveBd
            $cfg.Btn.BorderThickness = "2"
        } else {
            $cfg.Btn.Background = $cfg.Bg
            $cfg.Btn.BorderBrush = $cfg.Bd
            $cfg.Btn.BorderThickness = "1"
        }
    }
    Refresh-Prompt
    $TxtCmd.Focus() | Out-Null
}

function Update-QueueTitle {
    $TxtQueueTitle.Text = "待处理队列 ($($script:Queue.Count)) — 拖入文件或 Ctrl+V 粘贴截图（双击/Del移除单条，留空读素材目录）"
    $TxtQueueEmpty.Visibility = if ($script:Queue.Count -eq 0) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
}

function Show-DragOutBar([string[]]$files) {
    $valid = @($files | Where-Object { $_ -and (Test-Path -LiteralPath $_) })
    if ($valid.Count -eq 0) { return }
    $script:ReadyOutFiles = $valid
    if ($valid.Count -eq 1) {
        $fi = Get-Item -LiteralPath $valid[0]
        $TxtLastOut.Text = "⠿ 按住直接拖给 AI： $($fi.Name)  ($(Format-Size $fi.Length))"
    } else {
        $totalSz = ($valid | ForEach-Object { (Get-Item -LiteralPath $_).Length } | Measure-Object -Sum).Sum
        $TxtLastOut.Text = "⠿ 按住一起拖给 AI： 共 $($valid.Count) 个成品  (合计 $(Format-Size $totalSz))"
    }
    $PnlLastOut.Visibility = [System.Windows.Visibility]::Visible
}

function Add-ToQueue([string]$path) {
    if (-not $script:Queue.Contains($path)) {
        $script:Queue.Add($path)
        $LstFiles.Items.Add($path) | Out-Null
        Update-QueueTitle
        return $true
    }
    return $false
}

function Remove-SelectedQueueItem {
    $idx = $LstFiles.SelectedIndex
    if ($idx -ge 0 -and $idx -lt $script:Queue.Count) {
        $name = Split-Path -Leaf $script:Queue[$idx]
        $script:Queue.RemoveAt($idx)
        $LstFiles.Items.RemoveAt($idx)
        Update-QueueTitle
        Out-Line "[移除] $name"
    }
}

function Clear-QueueAfterBatch([bool]$clearAll) {
    if ($script:Queue.Count -eq 0) { return }
    if ($clearAll) {
        $script:Queue.Clear()
        $LstFiles.Items.Clear()
        Update-QueueTitle
        Out-Line "[队列] 已自动清空，防止下次误重跑"
        return
    }
    $removed = 0
    for ($i = $script:Queue.Count - 1; $i -ge 0; $i--) {
        if ($script:SucceededSrcs.Contains($script:Queue[$i])) {
            $script:Queue.RemoveAt($i)
            $LstFiles.Items.RemoveAt($i)
            $removed++
        }
    }
    if ($removed -gt 0) {
        Update-QueueTitle
        Out-Line "[队列] 已移除 $removed 个成功项，保留 $($script:Queue.Count) 个未完成/失败项方便重试"
    }
}

function Abort-CurrentJobs([bool]$silent = $false) {
    if (-not $script:IsBusy -and $script:CurrentProc -eq $null) { return }
    $timer.Stop()
    if ($script:CurrentProc -ne $null) {
        try {
            if (-not $script:CurrentProc.HasExited) { $script:CurrentProc.Kill() }
            $script:CurrentProc.Dispose()
        } catch {}
        $script:CurrentProc = $null
    }
    $script:ErrReadTask = $null
    $script:JobQueue.Clear()
    $script:BatchOutFiles.Clear()
    $script:SucceededSrcs.Clear()
    $script:FailedCount = 0
    $script:IsBusy = $false
    $script:OnAllDone = $null
    $script:HadSuccess = $false
    if (-not $silent) {
        Set-RunButtonBusy $false
        $TxtStatus.Text = "· 已急停"
        $TxtStatus.Foreground = "#F87171"
        Out-Line "[急停] 已强行中止当前任务并清空剩余队列"
    }
}

function Find-LatestVideo {
    $vidDir  = [Environment]::GetFolderPath("MyVideos")
    $deskDir = [Environment]::GetFolderPath("Desktop")
    $searchDirs = @(
        (Join-Path $vidDir "屏幕录制"),
        (Join-Path $vidDir "Screen Recordings"),
        (Join-Path $vidDir "Captures"),
        $vidDir,
        $deskDir,
        $InDir
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -Unique

    $exts = @(".mp4", ".mov", ".mkv", ".webm", ".avi")
    $cands = foreach ($d in $searchDirs) {
        Get-ChildItem -LiteralPath $d -File -ErrorAction SilentlyContinue | Where-Object {
            ($exts -contains $_.Extension.ToLower()) -and ($_.BaseName -notmatch '_forAI_|_精审切片')
        }
    }
    return ($cands | Sort-Object LastWriteTime -Descending | Select-Object -First 1)
}

function Get-TargetPaths($exts, [bool]$allowDir = $false) {
    $src = if ($script:Queue.Count -gt 0) { @($script:Queue) } else {
        @(Get-ChildItem -Path $InDir | Select-Object -ExpandProperty FullName)
    }
    $res = @()
    foreach ($p in $src) {
        if (-not (Test-Path -LiteralPath $p)) { continue }
        $item = Get-Item -LiteralPath $p
        if ($item.PSIsContainer) {
            if ($allowDir) { $res += $item.FullName }
        } elseif ($exts -contains $item.Extension.ToLower()) {
            $res += $item.FullName
        }
    }
    return $res
}

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(200)
$timer.Add_Tick({
    if ($script:CurrentProc -ne $null) {
        if ($script:CurrentProc.HasExited) {
            $code = $script:CurrentProc.ExitCode
            $err  = ""
            if ($script:ErrReadTask -ne $null) {
                try {
                    if ($script:ErrReadTask.Wait(2000)) {
                        $err = $script:ErrReadTask.Result.Trim()
                    }
                } catch {}
                $script:ErrReadTask = $null
            }
            $job  = $script:CurrentJob
            $elapsed = ((Get-Date) - $job.StartTime).TotalSeconds.ToString("0.0")
            $script:CurrentProc.Dispose()
            $script:CurrentProc = $null
            if ($code -eq 0) {
                $script:HadSuccess = $true
                if ($job.SourcePaths) {
                    foreach ($sp in $job.SourcePaths) { [void]$script:SucceededSrcs.Add($sp) }
                }
                $stat = "耗时 ${elapsed}s"
                if ($job.OutFile -and (Test-Path -LiteralPath $job.OutFile)) {
                    if (-not $script:BatchOutFiles.Contains($job.OutFile)) {
                        $script:BatchOutFiles.Add($job.OutFile)
                    }
                    $outSz = Format-Size (Get-Item -LiteralPath $job.OutFile).Length
                    if ($job.InBytes -gt 0) {
                        $inSz = Format-Size $job.InBytes
                        $stat = "$inSz -> $outSz | $stat"
                    } else {
                        $stat = "$outSz | $stat"
                    }
                }
                Out-Line "[完成] $($job.Label) ($stat)"
                if ($job.ArchiveFrom -and (Test-Path -LiteralPath $job.ArchiveFrom)) {
                    Move-Item -LiteralPath $job.ArchiveFrom -Destination $DoneDir -Force
                }
            } else {
                $script:FailedCount++
                Out-Line "[失败] $($job.Label) (退出码 $code)"
                if ($err) { Out-Line "  └─ FFmpeg: $err" }
            }
        } else {
            if ($script:CurrentJob -and $script:CurrentJob.StartTime) {
                $sec = [int]((Get-Date) - $script:CurrentJob.StartTime).TotalSeconds
                $TxtStatus.Text = "· 处理中 (${sec}s): $($script:CurrentJob.Label)"
            }
            return
        }
    }

    if ($script:JobQueue.Count -gt 0) {
        $job = $script:JobQueue.Dequeue()
        $job.StartTime = Get-Date
        $script:CurrentJob = $job
        $script:IsBusy = $true
        Set-RunButtonBusy $true
        $TxtStatus.Text = "· 处理中 (0s): $($job.Label)"
        $TxtStatus.Foreground = "#FBBF24"
        Out-Line "[执行] $($job.Label) ..."
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "ffmpeg"
        $psi.Arguments = $job.Args
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardError = $true
        $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
        try {
            $script:CurrentProc = [System.Diagnostics.Process]::Start($psi)
            $script:ErrReadTask = $script:CurrentProc.StandardError.ReadToEndAsync()
        } catch {
            Out-Line "[启动失败] 无法调用 ffmpeg：$($_.Exception.Message)"
            Out-Line "  └─ 可点右上角「装 FFmpeg」一键安装"
            $script:CurrentProc = $null
            $script:ErrReadTask = $null
            $script:JobQueue.Clear()
            $script:BatchOutFiles.Clear()
            $script:SucceededSrcs.Clear()
            $script:FailedCount = 0
            $script:IsBusy = $false
            Set-RunButtonBusy $false
            $script:OnAllDone = $null
            $script:HadSuccess = $false
            $timer.Stop()
            $BtnInstallFF.Visibility = [System.Windows.Visibility]::Visible
            $TxtStatus.Text = "· 缺少 ffmpeg"
            $TxtStatus.Foreground = "#F87171"
        }
    } else {
        $timer.Stop()
        $script:IsBusy = $false
        Set-RunButtonBusy $false
        $TxtStatus.Text = "· 就绪"
        $TxtStatus.Foreground = "#6EE7B7"
        if ($script:HadSuccess) {
            Clear-QueueAfterBatch ($script:FailedCount -eq 0)
            if ($script:OnAllDone) { & $script:OnAllDone }
            Show-DragOutBar @($script:BatchOutFiles)
        }
        $script:BatchOutFiles.Clear()
        $script:SucceededSrcs.Clear()
        $script:FailedCount = 0
        $script:OnAllDone = $null
        $script:HadSuccess = $false
    }
})

function Run-Slice([string]$vidPath, [string]$s, [string]$e, [string]$note) {
    if (-not (Test-FFmpegReady)) { return }
    if (-not (Test-TimestampArg $s) -or -not (Test-TimestampArg $e)) {
        Out-Line "[参数错误] 起止时间格式无效（示例：12 20 或 00:01:05 00:01:20）"
        return
    }
    $fi = Get-Item -LiteralPath $vidPath
    $safeRange = ("{0}-{1}" -f $s, $e).Replace(":", ".")
    $reserved = New-Object System.Collections.Generic.HashSet[string]
    $outSlice = Get-UniqueOutPath $OutDir "$($fi.BaseName)_精审切片_$safeRange" ".mp4" $reserved
    $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\arial.ttf"
    $vf = "scale='min(1920\,iw)':-2,drawtext=${fontPrefix}text='%{pts\:hms} (F%{n})':x=16:y=16:fontsize=28:fontcolor=yellow:box=1:boxcolor=black@0.7"
    $args = "-y -hide_banner -v error -ss $s -to $e -i `"$($fi.FullName)`" -vf `"$vf`" -c:v libx264 -preset fast -crf 20 -c:a aac `"$outSlice`""
    $script:JobQueue.Enqueue(@{ Label = "[2·动效切片 原帧率+帧号 $s~$e MP4] $($fi.Name)"; Args = $args; ArchiveFrom = $null; OutFile = $outSlice; InBytes = $fi.Length; SourcePaths = @($vidPath) })
    $script:OnAllDone = {
        $prompt = "这是原帧率局部精审切片（左上角为时间戳与帧号）。请重点检查动效丝滑度、缓动曲线是否生硬、有无掉帧闪烁或转场穿帮，直接报具体时间和修改建议。"
        if ($note) { $prompt += "`n重点关注/吐槽：`n- $note" }
        Set-ClipboardSafe $prompt "[剪贴板] 动效精审提示词已复制！" | Out-Null
    }.GetNewClosure()
    $timer.Start()
}

function Invoke-CommandLine([string]$raw) {
    $cmd = $raw.Trim()

    # 快捷帮助/设置/清屏优先响应
    if ($cmd -in @("?", "？", "h", "help")) {
        $PnlSettings.Visibility = [System.Windows.Visibility]::Collapsed
        $PnlHelp.Visibility = if ($PnlHelp.Visibility -eq "Visible") { "Collapsed" } else { "Visible" }
        return
    }
    if ($cmd -in @("cfg", "config", "set")) {
        $PnlHelp.Visibility = [System.Windows.Visibility]::Collapsed
        $PnlSettings.Visibility = if ($PnlSettings.Visibility -eq "Visible") { "Collapsed" } else { "Visible" }
        return
    }
    if ($cmd -eq "cls") { $TxtConsole.Clear(); return }

    $note = ""
    if ($cmd -match '^(.*?)\s+--\s+(.+)$') {
        $cmd  = $matches[1].Trim()
        $note = $matches[2].Trim()
    } elseif ($cmd -match '^--\s+(.+)$') {
        $cmd  = ""
        $note = $matches[1].Trim()
    }

    if ($script:State -eq "WAIT_SLICE") {
        if ($cmd -eq "q" -or $cmd -eq "Q") {
            Out-Line "已取消切片。"
            $script:PendingNote = ""
            $script:State = "IDLE"
            Refresh-Prompt
            return
        }
        if ($cmd -eq "") { $s = "00:00:00"; $e = $script:Config.default_slice_end }
        else {
            $p = $cmd -split "\s+"
            if ($p.Count -lt 2) { Out-Line "[提示] 请输入两个时间（空格分隔，如 12 20），或输入 q 取消。"; return }
            $s = $p[0]; $e = $p[1]
        }
        $finalNote = if ($note) { $note } else { $script:PendingNote }
        $vid = $script:PendingVid
        $script:PendingVid = $null
        $script:PendingNote = ""
        $script:State = "IDLE"
        Refresh-Prompt
        Run-Slice $vid $s $e $finalNote
        return
    }

    if ($script:IsBusy) { Out-Line "[忙碌] 正在处理任务，按 Esc 可随时急停。"; return }

    # 场景锁定模式下的智能补全：直接打吐槽文字回车即可
    if ($script:LockedScene -and ($cmd -notmatch '^[1-5](\s|$)')) {
        $ls = $script:LockedScene
        if ($cmd -eq "") {
            $cmd = $ls
        } elseif ($ls -eq "1" -and ($cmd -match '^(\d+|raw|full|mic)(\s|$)')) {
            $cmd = "1 $cmd"
        } elseif ($ls -eq "2" -and ($cmd -match '^\d+(:|\s)')) {
            $cmd = "2 $cmd"
        } else {
            # 当作吐槽文字直接塞进当前锁定场景
            $note = if ($note) { "$cmd $note" } else { $cmd }
            $cmd = $ls
        }
    }

    # 未锁定时：智能空回车
    if ($cmd -eq "") {
        if ($script:Queue.Count -eq 0) { return }
        if ((@(Get-TargetPaths @(".mp4",".mov",".mkv",".webm",".avi"))).Count -gt 0) {
            Out-Line "[智能回车] 识别为视频 -> 执行 [1] $($script:Config.default_fps)fps 浓缩"
            $cmd = "1"
        } elseif ((@(Get-TargetPaths @(".png",".jpg",".jpeg",".webp"))).Count -ge 2) {
            Out-Line "[智能回车] 识别为多图 -> 执行 [3] A/B 拼图"
            $cmd = "3"
        } elseif ((@(Get-TargetPaths @(".wav",".m4a",".flac",".mp3"))).Count -gt 0) {
            Out-Line "[智能回车] 识别为音频 -> 执行 [5] 极速抽音"
            $cmd = "5"
        } elseif ((@(Get-TargetPaths @(".html",".css",".js",".ts",".jsx",".tsx",".py",".json",".md",".ps1",".bat",".cmd",".vue",".svelte") $true)).Count -gt 0) {
            Out-Line "[智能回车] 识别为代码/项目 -> 执行 [4] 代码打包"
            $cmd = "4"
        } else {
            Out-Line "[提示] 无法自动匹配队列内容，请点击上方场景卡片或输入 1~5。"
            return
        }
    }

    $parts = $cmd -split "\s+"
    $op = $parts[0].ToLower()

    switch ($op) {
        "1" {
            if (-not (Test-FFmpegReady)) { return }
            $videos = @(Get-TargetPaths @(".mp4",".mov",".mkv",".webm",".avi"))
            if ($videos.Count -eq 0) { Out-Line "[提示] 请拖入视频、点「抓最新录屏」，或放入「01_放入素材」"; return }
            $fps = [int]$script:Config.default_fps
            $useDec = [bool]$script:Config.default_decimate
            $useMic = [bool]$script:Config.default_mic
            if ($useMic) { $useDec = $false }
            if ($parts.Count -ge 2 -and ($parts[1] -match '^\d+$')) { $fps = [int]$parts[1] }
            if ($fps -lt 1 -or $fps -gt 120) { Out-Line "[参数错误] 帧率需在 1~120 之间（如：1 10 或 1 15）"; return }
            if ($parts -contains "raw" -or $parts -contains "full") { $useDec = $false }
            if ($parts -contains "dec") { $useDec = $true; $useMic = $false }
            if ($parts -contains "mute") { $useMic = $false }
            if ($parts -contains "mic") { $useMic = $true; $useDec = $false }
            $fromInDir = ($script:Queue.Count -eq 0)
            $modeTag = if ($useMic) { "1·录屏 ${fps}fps 留语音(不去静止) MP4" } elseif ($useDec) { "1·录屏 ${fps}fps 去静止 无声 MP4" } else { "1·录屏 ${fps}fps 不去静止 无声 MP4" }
            $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\arial.ttf"
            $reserved = New-Object System.Collections.Generic.HashSet[string]

            foreach ($v in $videos) {
                $fi = Get-Item -LiteralPath $v
                $stem = if ($useMic) { "$($fi.BaseName)_forAI_${fps}fps_mic" } else { "$($fi.BaseName)_forAI_${fps}fps" }
                $outMp4 = Get-UniqueOutPath $OutDir $stem ".mp4" $reserved
                $vf = "fps=$fps,scale='min(1920\,iw)':-2:flags=lanczos,drawtext=${fontPrefix}text='%{pts\:hms}':x=16:y=16:fontsize=28:fontcolor=white:box=1:boxcolor=black@0.7"
                if ($useDec) { $vf += ",mpdecimate=hi=64*6:lo=64*3:frac=0.02,setpts=N/($fps*TB)" }
                $audioArg = if ($useMic) { "-c:a aac -ac 1 -ar 16000 -b:a 48k" } else { "-an" }
                $args = "-y -hide_banner -v error -i `"$v`" -vf `"$vf`" $audioArg -r $fps -c:v libx264 -preset veryfast -tune stillimage -crf 26 -pix_fmt yuv420p `"$outMp4`""
                $script:JobQueue.Enqueue(@{ Label = "[$modeTag] $($fi.Name)"; Args = $args; ArchiveFrom = $(if ($fromInDir) { $v } else { $null }); OutFile = $outMp4; InBytes = $fi.Length; SourcePaths = @($v) })
            }
            $script:OnAllDone = {
                $voiceDesc = if ($useMic) { "带本人语音吐槽，请重点结合语音内容排查" } else { "无声" }
                $prompt = "这是一段网页 UI 与交互验收录屏（${fps}fps 浓缩，左上角为原片时间戳，${voiceDesc}）。`n请完整观看并按「原片时间戳 ｜ 问题模块 ｜ 具体问题与修改建议」输出表格，不要客套。`n重点排查：1. 窄屏/缩放布局挤压或裁切；2. 弹窗/悬浮标遮挡；3. 鼠标轨迹、点击反馈与视觉错位。"
                if ($note) { $prompt += "`n重点关注/吐槽：`n- $note" }
                Set-Content -Path (Join-Path $OutDir "验收提示词.txt") -Value $prompt -Encoding UTF8
                Set-ClipboardSafe $prompt "[剪贴板] 验收提示词已复制！" | Out-Null
            }.GetNewClosure()
            $timer.Start()
        }

        "2" {
            $videos = @(Get-TargetPaths @(".mp4",".mov",".mkv",".webm",".avi"))
            if ($videos.Count -eq 0) { Out-Line "[提示] 请拖入视频、点「抓最新录屏」，或放入「01_放入素材」"; return }
            $vid = $videos[0]
            if ($parts.Count -ge 3) {
                Run-Slice $vid $parts[1] $parts[2] $note
            } else {
                $script:PendingVid = $vid
                $script:PendingNote = $note
                Out-Line "[切片] 已选中: $(Split-Path -Leaf $vid)"
                Out-Line "  └─ 请输入起止时间（如 12 20 或 12 20 -- 看弹窗；回车默认 0~15秒；q 取消）"
                $script:State = "WAIT_SLICE"
                Refresh-Prompt
            }
        }

        "3" {
            if (-not (Test-FFmpegReady)) { return }
            $imgs = @(Get-TargetPaths @(".png",".jpg",".jpeg",".webp") | Sort-Object)
            if ($imgs.Count -lt 2) { Out-Line "[提示] 请至少准备 2 张图片（拖入或直接 Ctrl+V 粘贴截图）"; return }
            $inArgs = ""; $filters = @(); $labels = ""
            $fontPrefix = Get-DrawtextFontPrefix "C:\Windows\Fonts\msyh.ttc"
            for ($i = 0; $i -lt $imgs.Count; $i++) {
                $inArgs += "-i `"$($imgs[$i])`" "
                $safe = (Get-Item -LiteralPath $imgs[$i]).BaseName -replace "[:'\\\[\];%]", ""
                $filters += "[$i`:v]scale=-2:1080,setsar=1,drawtext=${fontPrefix}text='$safe':x=20:y=20:fontsize=36:fontcolor=white:box=1:boxcolor=black@0.7[v$i]"
                $labels += "[v$i]"
            }
            $fc = ($filters -join ";") + ";${labels}hstack=inputs=$($imgs.Count)"
            $reserved = New-Object System.Collections.Generic.HashSet[string]
            $outImg = Get-UniqueOutPath $OutDir ("AB对比_" + (Get-Date -Format "HHmmss")) ".jpg" $reserved
            $args = "-y -hide_banner -v error $inArgs -filter_complex `"$fc`" `"$outImg`""
            $script:JobQueue.Enqueue(@{ Label = "[3·A/B拼图 横向$($imgs.Count)张 JPG] 对比图"; Args = $args; ArchiveFrom = $null; OutFile = $outImg; InBytes = 0; SourcePaths = $imgs })
            $script:OnAllDone = {
                $prompt = "这是一张多版本 A/B 对比拼图（左上角为文件名）。请直接对比它们在排版、视觉层级、细节修复上的差异，指出哪个更好以及残留问题。"
                if ($note) { $prompt += "`n重点对比/吐槽：`n- $note" }
                Set-ClipboardSafe $prompt "[剪贴板] 对比提示词已复制！" | Out-Null
            }.GetNewClosure()
            $timer.Start()
        }

        "4" {
            $allow = @(".html",".css",".js",".ts",".jsx",".tsx",".py",".json",".md",".ps1",".bat",".cmd",".vue",".svelte")
            $targets = @(Get-TargetPaths $allow $true)
            if ($targets.Count -eq 0) { Out-Line "[提示] 请拖入代码文件或项目文件夹"; return }
            $ignoreDir = "(^|\\)(node_modules|\.git|dist|build|\.next|venv|__pycache__)\\"
            $ignoreFiles = @("package-lock.json", "pnpm-lock.yaml", "yarn.lock", "bun.lockb")
            $maxBytes = 512KB
            $entries = @()
            $skipped = 0
            $readErrors = 0
            foreach ($t in $targets) {
                $item = Get-Item -LiteralPath $t
                if ($item.PSIsContainer) {
                    $rootName = $item.Name
                    $rootLen = $item.FullName.TrimEnd('\').Length
                    $found = Get-ChildItem -LiteralPath $t -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
                        $relPath = $_.FullName.Substring($rootLen + 1)
                        ($allow -contains $_.Extension.ToLower()) -and
                        ($relPath -notmatch $ignoreDir) -and
                        ($ignoreFiles -notcontains $_.Name.ToLower()) -and
                        ($_.Name -notmatch '\.min\.(js|css)$')
                    }
                    foreach ($f in $found) {
                        if ($f.Length -gt $maxBytes) { $skipped++; continue }
                        $rel = "$rootName\" + $f.FullName.Substring($rootLen + 1)
                        $entries += @{ File = $f; Display = $rel.Replace('\', '/') }
                    }
                } else {
                    if (($ignoreFiles -contains $item.Name.ToLower()) -or ($item.Name -match '\.min\.(js|css)$')) { $skipped++; continue }
                    if ($item.Length -gt $maxBytes) { $skipped++; continue }
                    $entries += @{ File = $item; Display = $item.Name }
                }
            }
            if ($entries.Count -eq 0) { Out-Line "[提示] 未找到可打包的代码文件（已自动跳过锁文件、压缩文件与 >512KB 大文件）"; return }
            $sb = New-Object System.Text.StringBuilder
            if ($note) {
                [void]$sb.AppendLine("需求/问题说明：$note")
                [void]$sb.AppendLine("")
            }
            $packed = 0
            foreach ($ent in $entries) {
                $f = $ent.File
                $ext = $f.Extension.TrimStart(".")
                try {
                    $content = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 -ErrorAction Stop
                } catch {
                    $readErrors++
                    Out-Line "[跳过] 无法读取 $($ent.Display)：$($_.Exception.Message)"
                    continue
                }
                if ($null -eq $content) { $content = "" }
                $fence = Get-CodeFence $content
                [void]$sb.AppendLine("### 文件: $($ent.Display)")
                [void]$sb.AppendLine("$fence$ext")
                [void]$sb.AppendLine($content)
                [void]$sb.AppendLine($fence)
                [void]$sb.AppendLine("")
                $packed++
            }
            if ($packed -eq 0) { Out-Line "[提示] 所有候选代码文件均读取失败，未生成打包文件。"; return }
            $reserved = New-Object System.Collections.Generic.HashSet[string]
            $outMd = Get-UniqueOutPath $OutDir ("代码打包_" + (Get-Date -Format "HHmmss")) ".md" $reserved
            $txt = $sb.ToString()
            Set-Content -Path $outMd -Value $txt -Encoding UTF8
            $clipOk = Set-ClipboardSafe $txt
            $skipMsg = if ($skipped -gt 0) { "，已跳过 $skipped 个过滤/超大文件" } else { "" }
            $errMsg  = if ($readErrors -gt 0) { "，$readErrors 个读取失败" } else { "" }
            $clipMsg = if ($clipOk) { "，已进剪贴板" } else { "" }
            Out-Line "[完成] [4·代码打包 共${packed}个文件 MD] $(Split-Path -Leaf $outMd) ($(Format-Size (Get-Item -LiteralPath $outMd).Length)$skipMsg$errMsg$clipMsg)"
            Clear-QueueAfterBatch $true
            Show-DragOutBar @($outMd)
        }

        "5" {
            if (-not (Test-FFmpegReady)) { return }
            $medias = @(Get-TargetPaths @(".mp4",".mov",".mkv",".webm",".wav",".m4a",".flac",".mp3"))
            if ($medias.Count -eq 0) { Out-Line "[提示] 请拖入音视频文件"; return }
            $reserved = New-Object System.Collections.Generic.HashSet[string]
            foreach ($m in $medias) {
                $fi = Get-Item -LiteralPath $m
                $outMp3 = Get-UniqueOutPath $OutDir "$($fi.BaseName)_音频" ".mp3" $reserved
                $args = "-y -hide_banner -v error -i `"$m`" -vn -ac 1 -ar 16000 -b:a 64k `"$outMp3`""
                $script:JobQueue.Enqueue(@{ Label = "[5·极速抽音 单声道64k MP3] $($fi.Name)"; Args = $args; ArchiveFrom = $null; OutFile = $outMp3; InBytes = $fi.Length; SourcePaths = @($m) })
            }
            $script:OnAllDone = { Out-Line "[完成] 轻量 MP3 已导出" }
            $timer.Start()
        }

        default { Out-Line "[未知指令] '$cmd' —— 请输入 1~5，或点右上角「说明 ?」查看参数" }
    }
}

# 绑定 5 个场景卡片点击锁定
foreach ($k in $SceneBtns.Keys) {
    $sceneKey = $k
    $SceneBtns[$k].Btn.Add_Click({ Toggle-SceneLock $sceneKey }.GetNewClosure())
}

# 全局快捷键：Esc 急停 + Ctrl+V 粘贴截图/文件
$window.Add_PreviewKeyDown({
    param($s, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::Escape -and $script:IsBusy) {
        Abort-CurrentJobs
        $e.Handled = $true
        return
    }
    if ($e.Key -eq [System.Windows.Input.Key]::V -and ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control)) {
        try {
            if ([Windows.Clipboard]::ContainsImage()) {
                $img = [Windows.Clipboard]::GetImage()
                if ($img) {
                    $script:ClipSeq++
                    $outPng = Join-Path $TmpDir ("截图_{0}_{1}.png" -f $script:ClipSeq, (Get-Date -Format "HHmmss"))
                    $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
                    $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($img))
                    $fs = [System.IO.File]::OpenWrite($outPng)
                    try { $enc.Save($fs) } finally { $fs.Close() }
                    Add-ToQueue $outPng | Out-Null
                    Out-Line "[粘贴截图] 已入队: $(Split-Path -Leaf $outPng)（凑齐2张直接按回车拼图）"
                    $e.Handled = $true
                }
            } elseif ([Windows.Clipboard]::ContainsFileDropList()) {
                $files = [Windows.Clipboard]::GetFileDropList()
                $added = 0
                foreach ($f in $files) { if (Add-ToQueue $f) { $added++ } }
                if ($added -gt 0) { Out-Line "[粘贴文件] 新增 $added 项到队列" }
                $e.Handled = $true
            }
        } catch {
            Out-Line "[剪贴板警告] 读取剪贴板失败，请稍后重试。"
        }
    }
})

# 成品拖出栏（支持多文件一起拖出）
$DragOutArea.Add_MouseLeftButtonDown({
    if ($script:ReadyOutFiles.Count -gt 0) {
        $dataObj = New-Object System.Windows.DataObject([Windows.DataFormats]::FileDrop, [string[]]@($script:ReadyOutFiles))
        [Windows.DragDrop]::DoDragDrop($DragOutArea, $dataObj, [Windows.DragDropEffects]::Copy) | Out-Null
    }
})
$BtnCopyPrompt.Add_Click({
    if ($script:LastPrompt) {
        Set-ClipboardSafe $script:LastPrompt "[剪贴板] 已重新复制最新提示词！" | Out-Null
    } else {
        Out-Line "[提示] 本次会话暂无可复制的提示词。"
    }
    $TxtCmd.Focus() | Out-Null
})
$BtnInstallFF.Add_Click({
    Out-Line "[安装] 正在打开终端执行 winget install Gyan.FFmpeg，完成后直接在本窗口重试即可（无需重启）..."
    Start-Process "powershell.exe" -ArgumentList "-NoExit -Command `"winget install --id Gyan.FFmpeg -e`""
    $TxtCmd.Focus() | Out-Null
})
$BtnRun.Add_Click({
    if ($script:IsBusy) {
        Abort-CurrentJobs
        $TxtCmd.Focus() | Out-Null
        return
    }
    $line = $TxtCmd.Text
    $TxtCmd.Clear()
    if ($line.Trim() -ne "") {
        $script:History.Add($line)
        $script:HistIdx = $script:History.Count
    }
    Out-Line "$($TxtPrompt.Text) $line"
    Invoke-CommandLine $line
    $TxtCmd.Focus() | Out-Null
})
$TxtCmd.Add_TextChanged({
    $TxtCmdHint.Visibility = if ([string]::IsNullOrEmpty($TxtCmd.Text)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
})

$window.FindName("BtnPreviewOut").Add_Click({
    if ($script:ReadyOutFiles.Count -gt 0 -and (Test-Path -LiteralPath $script:ReadyOutFiles[0])) { Start-Process $script:ReadyOutFiles[0] }
})
$window.FindName("BtnLocateOut").Add_Click({
    if ($script:ReadyOutFiles.Count -gt 0 -and (Test-Path -LiteralPath $script:ReadyOutFiles[0])) {
        Start-Process "explorer.exe" -ArgumentList "/select,`"$($script:ReadyOutFiles[0])`""
    }
})
$window.FindName("BtnCloseOut").Add_Click({
    $PnlLastOut.Visibility = [System.Windows.Visibility]::Collapsed
    $TxtCmd.Focus() | Out-Null
})

# 顶栏按钮
$window.FindName("BtnHelp").Add_Click({
    $PnlSettings.Visibility = [System.Windows.Visibility]::Collapsed
    $PnlHelp.Visibility = if ($PnlHelp.Visibility -eq "Visible") { "Collapsed" } else { "Visible" }
    $TxtCmd.Focus() | Out-Null
})
$BtnSettings.Add_Click({
    $PnlHelp.Visibility = [System.Windows.Visibility]::Collapsed
    $PnlSettings.Visibility = if ($PnlSettings.Visibility -eq "Visible") { "Collapsed" } else { "Visible" }
    if ($PnlSettings.Visibility -eq "Visible") { Sync-ConfigUI }
    $TxtCmd.Focus() | Out-Null
})
$BtnSaveCfg.Add_Click({
    $fpsText = $TxtCfgFps.Text.Trim()
    if ($fpsText -notmatch '^\d+$' -or ([int]$fpsText -lt 1) -or ([int]$fpsText -gt 120)) {
        Out-Line "[设置错误] 默认帧率需为 1~120 的整数。"
        return
    }
    $sliceEnd = $TxtCfgSliceEnd.Text.Trim()
    if (-not (Test-TimestampArg $sliceEnd)) {
        Out-Line "[设置错误] 切片默认结束时间格式无效（示例：15 或 00:00:15）。"
        return
    }
    $script:Config.default_fps       = [int]$fpsText
    $script:Config.default_mic       = [bool]$ChkCfgMic.IsChecked
    $script:Config.default_decimate  = if ($script:Config.default_mic) { $false } else { [bool]$ChkCfgDec.IsChecked }
    $script:Config.default_slice_end = $sliceEnd
    Sync-ConfigUI
    Refresh-Prompt
    if (Save-Config) {
        Out-Line "[设置已保存] 默认 $($script:Config.default_fps)fps | 去静止=$($script:Config.default_decimate) | 语音=$($script:Config.default_mic) | 切片结束=$($script:Config.default_slice_end)"
        $PnlSettings.Visibility = [System.Windows.Visibility]::Collapsed
    }
    $TxtCmd.Focus() | Out-Null
})
$BtnResetCfg.Add_Click({
    $script:Config.default_fps       = 10
    $script:Config.default_decimate  = $true
    $script:Config.default_mic       = $false
    $script:Config.default_slice_end = "00:00:15"
    $script:Config.topmost           = $false
    Sync-ConfigUI
    Refresh-Prompt
    if (Save-Config) { Out-Line "[设置] 已恢复默认配置（10fps / 去静止 / 无声 / 切片 00:00:15）。" }
    $TxtCmd.Focus() | Out-Null
})
$window.FindName("BtnGrabLatest").Add_Click({
    $latest = Find-LatestVideo
    if (-not $latest) { Out-Line "[提示] 未在 视频/屏幕录制、桌面 或 素材目录 找到视频文件。"; return }
    $script:Queue.Clear(); $LstFiles.Items.Clear()
    Add-ToQueue $latest.FullName | Out-Null
    Out-Line "[抓最新录屏] 已入队: $($latest.Name) ($(Format-Size $latest.Length))，直接回车执行"
    $TxtCmd.Focus() | Out-Null
})
$window.FindName("BtnRecallOut").Add_Click({
    if ($script:ReadyOutFiles.Count -gt 0) {
        $PnlLastOut.Visibility = if ($PnlLastOut.Visibility -eq "Visible") { "Collapsed" } else { "Visible" }
    } else {
        Out-Line "[提示] 本次会话暂无成品，点「输出」可查看历史文件。"
    }
    $TxtCmd.Focus() | Out-Null
})
$window.FindName("BtnOpenIn").Add_Click({ Start-Process $InDir; $TxtCmd.Focus() | Out-Null })
$window.FindName("BtnOpenOut").Add_Click({ Start-Process $OutDir; $TxtCmd.Focus() | Out-Null })
$window.FindName("BtnClear").Add_Click({ $script:Queue.Clear(); $LstFiles.Items.Clear(); Update-QueueTitle; Out-Line "队列已清空"; $TxtCmd.Focus() | Out-Null })

$window.Add_PreviewDragEnter({
    param($s, $e)
    if ($e.Data.GetDataPresent([Windows.DataFormats]::FileDrop)) {
        $BdrQueue.BorderBrush = "#60A5FA"
        $BdrQueue.BorderThickness = "2"
    }
})
$window.Add_PreviewDragLeave({
    $BdrQueue.BorderBrush = "#343B4B"
    $BdrQueue.BorderThickness = "1"
})
$window.Add_Drop({
    param($s, $e)
    $BdrQueue.BorderBrush = "#343B4B"
    $BdrQueue.BorderThickness = "1"
    if ($e.Data.GetDataPresent([Windows.DataFormats]::FileDrop)) {
        $files = $e.Data.GetData([Windows.DataFormats]::FileDrop)
        $added = 0
        foreach ($f in $files) { if (Add-ToQueue $f) { $added++ } }
        Out-Line "[入队] 新增 $added 项，点「执行」或按回车开始处理"
        $TxtCmd.Focus() | Out-Null
    }
})

$LstFiles.Add_MouseDoubleClick({ Remove-SelectedQueueItem; $TxtCmd.Focus() | Out-Null })
$LstFiles.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::Delete) { Remove-SelectedQueueItem; $e.Handled = $true }
})

$ChkTop.Add_Checked({
    $window.Topmost = $true
    if (-not $script:LoadingConfig) { $script:Config.topmost = $true; Save-Config | Out-Null }
})
$ChkTop.Add_Unchecked({
    $window.Topmost = $false
    if (-not $script:LoadingConfig) { $script:Config.topmost = $false; Save-Config | Out-Null }
})

$TxtCmd.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::Return) {
        $line = $TxtCmd.Text
        $TxtCmd.Clear()
        if ($line.Trim() -ne "") {
            $script:History.Add($line)
            $script:HistIdx = $script:History.Count
        }
        Out-Line "$($TxtPrompt.Text) $line"
        Invoke-CommandLine $line
        $e.Handled = $true
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape) {
        $TxtCmd.Clear()
        if ($script:State -ne "IDLE") {
            $script:PendingNote = ""
            $script:State = "IDLE"
            Refresh-Prompt
            Out-Line "已取消当前交互。"
        }
        $e.Handled = $true
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Up) {
        if ($script:History.Count -gt 0 -and $script:HistIdx -gt 0) {
            $script:HistIdx--
            $TxtCmd.Text = $script:History[$script:HistIdx]
            $TxtCmd.CaretIndex = $TxtCmd.Text.Length
        }
        $e.Handled = $true
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Down) {
        if ($script:HistIdx -lt ($script:History.Count - 1)) {
            $script:HistIdx++
            $TxtCmd.Text = $script:History[$script:HistIdx]
            $TxtCmd.CaretIndex = $TxtCmd.Text.Length
        } else {
            $script:HistIdx = $script:History.Count
            $TxtCmd.Clear()
        }
        $e.Handled = $true
    }
})

# 关闭窗口时先终止后台 FFmpeg，再清理 _tmp_clip 临时截图
$window.Add_Closed({
    Abort-CurrentJobs $true
    if (Test-Path -LiteralPath $TmpDir) {
        Get-ChildItem -LiteralPath $TmpDir -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    }
})

$window.Add_Loaded({
    Load-Config
    Out-Line "就绪（当前录屏默认：$($script:Config.default_fps)fps）。拖入文件后点「执行」或回车即可自动处理；点右上角「设置」可改默认参数。"
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        Refresh-ProcessPath
    }
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        $BtnInstallFF.Visibility = [System.Windows.Visibility]::Visible
        Out-Line "[提示] 未检测到 ffmpeg（功能 1/2/3/5 需要）。可点右上角「装 FFmpeg」一键安装。"
        $TxtStatus.Text = "· 缺少 ffmpeg"
        $TxtStatus.Foreground = "#FBBF24"
    }
    Refresh-Prompt
    $TxtCmd.Focus() | Out-Null
})

$window.ShowDialog() | Out-Null