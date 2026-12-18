using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("PingCheck")]
[assembly: AssemblyProduct("PingCheck")]
[assembly: AssemblyDescription("Gaming and streaming connection checks")]
[assembly: AssemblyVersion("1.3.0.0")]
[assembly: AssemblyFileVersion("1.3.0.0")]

internal static class Program
{
    [STAThread]
    public static int Main(string[] args)
    {
        bool verify = Array.IndexOf(args, "--verify") >= 0;
        bool verifyLive = Array.IndexOf(args, "--verify-live") >= 0;
        bool testing = verify || verifyLive;
        string folder = Path.Combine(Path.GetTempPath(), "PingCheck-" + Guid.NewGuid().ToString("N"));
        bool updateHandoff = false;
        try
        {
            Directory.CreateDirectory(folder);
            Extract("PingCheck.ps1", folder);
            Extract("PingCheck.Worker.ps1", folder);
            Extract("PingCheck.Update.ps1", folder);

            string shell = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows),
                @"System32\WindowsPowerShell\v1.0\powershell.exe");
            string options = "-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" +
                Path.Combine(folder, "PingCheck.ps1") + "\"";
            string portablePath = Assembly.GetExecutingAssembly().Location;
            options += " -PortablePath " + Quote(portablePath);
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
                if (child.ExitCode == 42 && !testing)
                {
                    StartUpdater(shell, folder, portablePath);
                    updateHandoff = true;
                    return 0;
                }
                return child.ExitCode;
            }
        }
        catch (Exception error)
        {
            if (testing) Console.Error.WriteLine(error);
            else MessageBox.Show(error.Message, "PingCheck", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        finally
        {
            try { if (!updateHandoff && Directory.Exists(folder)) Directory.Delete(folder, true); }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }
    }

    private static string Quote(string value)
    {
        return "\"" + value + "\"";
    }

    private static void StartUpdater(string shell, string folder, string portablePath)
    {
        string candidate = Path.Combine(folder, "PingCheck.update.exe");
        string[] receipt = File.ReadAllLines(candidate + ".receipt");
        Version version;
        if (receipt.Length != 2 || !Version.TryParse(receipt[0], out version) ||
            !System.Text.RegularExpressions.Regex.IsMatch(receipt[1], "^[a-fA-F0-9]{64}$"))
            throw new InvalidDataException("Invalid update receipt.");

        string options = "-NoLogo -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File " +
            Quote(Path.Combine(folder, "PingCheck.Update.ps1")) +
            " -Mode Install -Candidate " + Quote(candidate) +
            " -Destination " + Quote(portablePath) +
            " -Version " + Quote(receipt[0]) + " -Sha256 " + Quote(receipt[1]) +
            " -ParentPid " + Process.GetCurrentProcess().Id + " -Cleanup";
        var start = new ProcessStartInfo(shell, options)
        {
            UseShellExecute = false,
            CreateNoWindow = true,
            WorkingDirectory = Path.GetTempPath()
        };
        using (Process updater = Process.Start(start))
        {
            if (updater == null) throw new InvalidOperationException("The update could not be started.");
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
