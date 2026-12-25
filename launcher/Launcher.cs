using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("AI 验收工具箱")]
[assembly: AssemblyDescription("AI 本地素材预处理工具箱启动器 (ai-media-prep)")]
[assembly: AssemblyProduct("ai-media-prep")]
[assembly: AssemblyCopyright("Copyright (c) 2026 Hxc-6621")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        string baseDir = AppDomain.CurrentDomain.BaseDirectory;
        string scriptPath = Path.Combine(baseDir, "app.ps1");

        if (!File.Exists(scriptPath))
        {
            MessageBox.Show(
                "未找到主程序脚本 app.ps1：\n" + scriptPath + "\n\n请确认完整解压了安装包。",
                "AI 验收工具箱",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error
            );
            return;
        }

        try
        {
            var psi = new ProcessStartInfo
            {
                FileName = "powershell.exe",
                Arguments = "-STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"" + scriptPath + "\"",
                WorkingDirectory = baseDir,
                UseShellExecute = false,
                CreateNoWindow = true
            };
            Process.Start(psi);
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "启动失败：" + ex.Message,
                "AI 验收工具箱",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error
            );
        }
    }
}
