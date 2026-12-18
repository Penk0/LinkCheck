using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("LinkCheck")]
[assembly: AssemblyProduct("LinkCheck")]
[assembly: AssemblyDescription("Gaming and streaming connection checks")]
[assembly: AssemblyVersion("1.2.0.0")]
[assembly: AssemblyFileVersion("1.2.0.0")]

internal static class Program
{
    [STAThread]
    public static int Main(string[] args)
    {
        bool verify = Array.IndexOf(args, "--verify") >= 0;
        bool verifyLive = Array.IndexOf(args, "--verify-live") >= 0;
        bool testing = verify || verifyLive;
        string folder = Path.Combine(Path.GetTempPath(), "LinkCheck-" + Guid.NewGuid().ToString("N"));
        try
        {
            Directory.CreateDirectory(folder);
            Extract("LinkCheck.ps1", folder);
            Extract("LinkCheck.Worker.ps1", folder);

            string shell = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows),
                @"System32\WindowsPowerShell\v1.0\powershell.exe");
            string options = "-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" +
                Path.Combine(folder, "LinkCheck.ps1") + "\"";
            if (testing) options += " -Verify";
            if (verifyLive) options += " -VerifyLive";
            var start = new ProcessStartInfo(shell, options)
            {
                UseShellExecute = false,
                CreateNoWindow = true,
                WorkingDirectory = folder,
                RedirectStandardOutput = testing,
                RedirectStandardError = testing
            };
            using (Process child = Process.Start(start))
            {
                if (testing)
                {
                    child.OutputDataReceived += delegate(object sender, DataReceivedEventArgs eventArgs) {
                        if (eventArgs.Data != null) Console.WriteLine(eventArgs.Data);
                    };
                    child.ErrorDataReceived += delegate(object sender, DataReceivedEventArgs eventArgs) {
                        if (eventArgs.Data != null) Console.Error.WriteLine(eventArgs.Data);
                    };
                    child.BeginOutputReadLine();
                    child.BeginErrorReadLine();
                }
                child.WaitForExit();
                return child.ExitCode;
            }
        }
        catch (Exception error)
        {
            if (testing) Console.Error.WriteLine(error);
            else MessageBox.Show(error.Message, "LinkCheck", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        finally
        {
            try { if (Directory.Exists(folder)) Directory.Delete(folder, true); }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }
    }

    private static void Extract(string name, string directory)
    {
        using (Stream source = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using (FileStream destination = File.Create(Path.Combine(directory, name)))
        {
            source.CopyTo(destination);
        }
    }
}
