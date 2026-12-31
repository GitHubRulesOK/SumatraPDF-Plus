/*&cls&echo off
REM IMPORTANT DO NOT remove the c# comment marker above (/*) even though CMD will grumble that it is not a command
cd /d "%~dp0"
C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc /nologo /target:winexe /platform:x86 "%~0"

Echo If no error messages shown above, then this cmd should have built "%~dpn0.exe"
if exist "%~dpn0.exe" echo "%~dpn0.exe" is now present so needs a config.ini with settings and a sample.pdf in same folder.

if exist "%~dpn0.exe" (
if not exist "%~dp0config.ini" echo [Versions]>config.ini && echo 3.7.pre-rel installed="c:\program files\sumatrapdf\sumatrapdf.exe">>config.ini
)
if not exist "%~dp0sample.pdf" echo please add a sample.pdf to "%~dp0"
pause

REM IMPORTANT We use exit cmd before the NOTE:s
exit /b

NOTE:
This Open Source is from https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/tabbedtestbed.cmd

This file is a means to demonstrate a WinForm Tabbed Dialog for showing how sumatraPDF can be embeded from
version 1.4 (2011) to NG (2027) and is usually used with several versions to compare their abilities/behaviours.
Note DDE interoperations will not be available whilst SumatraPDF is in plugin (partial restricted) mode.
 
It expects a companion file with the different paths pointing to usually portable exe's such as (in reverse order)

[Versions]
3.7-NewGen latest=L:\SumatraPDF\NG\2027-01-01\rel\SumatraPDF.exe
3.7.pre-rel latest=L:\SumatraPDF\Latest\x32\SumatraPDF.exe
3.6.17059x32 previous=L:\SumatraPDF\17059\SumatraPDF-prerel-32.exe

History:
Was intended for use in Firefox 32 bit browsers from 2011 but also seen used in File Commanders based on Lister.WLX
Support for  Browsers was not continued past version 2.5.2 but some like PaleMoon even in 2027 can use 32 bit or 64 bit
plugin mode see https://github.com/GitHubRulesOK/SumatraPDF-Plus/tree/master/2.5%20Legacy%20Browser%20Plugin
Notable changes may be noticed after SumatraPDF versions 3.2 and 3.5.

Important do not remove this next line as it marks the start of the executable code
*/
using System; using System.Collections.Generic; using System.Diagnostics; using System.IO; using System.Runtime.InteropServices; using System.Windows.Forms;

class TabbedSumatraHost : Form
{
    private const string IniPath = "config.ini";
    private Dictionary<string, string> versionPaths = new Dictionary<string, string>();
    private TabControl tabControl;
    private Panel sidebar;

    // Native Win32 declarations
    [DllImport("user32.dll", SetLastError = true)]
    static extern IntPtr CreateWindowEx(int dwExStyle, string lpClassName, string lpWindowName, int dwStyle,
        int x, int y, int nWidth, int nHeight, IntPtr hWndParent, IntPtr hMenu, IntPtr hInstance, IntPtr lpParam);

    [DllImport("user32.dll", SetLastError = true)]
    static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll", SetLastError = true)]
    static extern bool UpdateWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    static extern IntPtr DefWindowProc(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll")]
    static extern ushort RegisterClass(ref WNDCLASS lpWndClass);

    [DllImport("user32.dll")]
    static extern bool IsWindow(IntPtr hWnd);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr GetModuleHandle(string lpModuleName);

    [StructLayout(LayoutKind.Sequential)]
    struct WNDCLASS
    {
        public uint style;
        public IntPtr lpfnWndProc;
        public int cbClsExtra;
        public int cbWndExtra;
        public IntPtr hInstance;
        public IntPtr hIcon;
        public IntPtr hCursor;
        public IntPtr hbrBackground;
        public string lpszMenuName;
        public string lpszClassName;
    }

    const int WS_CHILD = 0x40000000;
    const int WS_VISIBLE = 0x10000000;
    const int WS_CLIPCHILDREN = 0x02000000;
    const int CS_DBLCLKS = 0x0008;
    const int SW_SHOW = 5;
    const string WindowClass = "SumatraHostWindow";

    delegate IntPtr WndProcDelegate(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);

    static IntPtr WndProc(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam)
    {
        return DefWindowProc(hWnd, msg, wParam, lParam);
    }

    public TabbedSumatraHost()
    {
        this.Text = "Tabbed SumatraPDF Host";
        this.Width = 1000;
        this.Height = 700;
        sidebar = new Panel { Dock = DockStyle.Left, Width = 120 };
        tabControl = new TabControl { Dock = DockStyle.Fill };

        this.Controls.Add(tabControl);
        this.Controls.Add(sidebar);
this.FormClosing += new FormClosingEventHandler(OnFormClosing);

        RegisterNativeWindowClass();
        LoadVersionPaths();
        AddVersionButtons();
    }

private void OnFormClosing(object sender, FormClosingEventArgs e)
{
    if (!File.Exists("sessions.ini")) return;

    string[] lines = File.ReadAllLines("sessions.ini");
    for (int i = 0; i < lines.Length; i++)
    {
        if (lines[i].Trim().Equals("Closed=false", StringComparison.OrdinalIgnoreCase))
        {
            lines[i] = "Closed=true";
        }
    }
    File.WriteAllLines("sessions.ini", lines);
}

    private void LoadVersionPaths()
    {
        if (!File.Exists(IniPath)) return;

        foreach (string line in File.ReadAllLines(IniPath))
        {
            string trimmed = line.Trim();
            if (trimmed.StartsWith("[") || string.IsNullOrWhiteSpace(trimmed)) continue;
            int separator = trimmed.IndexOf('=');
            if (separator < 1) continue;
            string version = trimmed.Substring(0, separator).Trim();
            string exePath = trimmed.Substring(separator + 1).Trim();
            // Remove any surrounding quotation marks
            exePath = exePath.Trim('"');
            if (!string.IsNullOrWhiteSpace(version) && !string.IsNullOrWhiteSpace(exePath))
            {
                versionPaths[version] = exePath;
            }
        }
    }

    private void AddVersionButtons()
    {
        foreach (var kvp in versionPaths)
        {
            Button btn = new Button
            {
                Text = kvp.Key,
                Dock = DockStyle.Top,
                Height = 40
            };
            btn.Click += (s, e) => AddTab(kvp.Key, kvp.Value);
            sidebar.Controls.Add(btn);
        }
    }

private Dictionary<TabPage, Process> tabProcesses = new Dictionary<TabPage, Process>();


private void AddTab(string version, string relativeExePath)
{
    string exePath = Path.IsPathRooted(relativeExePath)
        ? relativeExePath : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, relativeExePath);
    string filePath = @"Sample.pdf";
    if (!File.Exists(exePath)) { MessageBox.Show("Executable not found:\n" + exePath); return; }
    var tabPage = new TabPage(version + ": " + Path.GetFileName(filePath));
    tabControl.TabPages.Add(tabPage);
    tabControl.SelectedTab = tabPage;
    tabPage.CreateControl();

    IntPtr hwndHost = CreateWindowEx(0, WindowClass, null,
        WS_CHILD | WS_VISIBLE | WS_CLIPCHILDREN,
        0, 0, tabPage.Width, tabPage.Height,
        tabPage.Handle, IntPtr.Zero, GetModuleHandle(null), IntPtr.Zero);

    if (!IsWindow(hwndHost))
    {
        MessageBox.Show("Failed to create native host window.");
        return;
    }

    ShowWindow(hwndHost, SW_SHOW);
    UpdateWindow(hwndHost);

    int hwndInt = hwndHost.ToInt32();
    string cmdArgs = "/c start \"\" \"" + exePath + "\" -plugin " + hwndInt + " \"" + filePath + "\"";

    try
    {
        ProcessStartInfo psi = new ProcessStartInfo
        {
            FileName = "cmd.exe",
            Arguments = cmdArgs,
            UseShellExecute = false,
            CreateNoWindow = true,
            WindowStyle = ProcessWindowStyle.Hidden
        };

        Process process = Process.Start(psi);
        tabProcesses[tabPage] = process;

        string sessionId = "Session_" + DateTime.Now.Ticks;
string logEntry =
    "[" + sessionId + "]\n" +
    "Version=" + version + "\n" +
    "exePath=" + exePath + "\n" +
    "PID=" + process.Id + "\n" +
    "HWND=" + hwndInt + "\n" +
    "File=" + filePath + "\n" +
    "Started=" + DateTime.Now.ToString("yyyy-MM-dd HH:mm") + "\n" +
    "Closed=false\n";

        File.AppendAllText("sessions.ini", logEntry);

        Button closeBtn = new Button { Text = "Close Tab", Dock = DockStyle.Bottom };
        closeBtn.Click += (s, e) => CloseTab(tabPage);
        tabPage.Controls.Add(closeBtn);
    }
    catch (Exception ex)
    {
        MessageBox.Show("Launch failed: " + ex.Message);
    }
}

private void CloseTab(TabPage tab)
{
Process proc;
if (tabProcesses.TryGetValue(tab, out proc))
{
        try
        {
            if (!proc.HasExited)
                proc.Kill();

            UpdateSessionClosed(proc.Id);
        }
        catch (Exception ex)
        {
            MessageBox.Show("Error closing tab: " + ex.Message);
        }

        tabProcesses.Remove(tab);
        tabControl.TabPages.Remove(tab);
    }
}

private void UpdateSessionClosed(int pid)
{
    string[] lines = File.ReadAllLines("sessions.ini");
    for (int i = 0; i < lines.Length; i++)
    {
        if (lines[i].StartsWith("PID=" + pid))
        {
            for (int j = i; j < lines.Length; j++)
            {
                if (lines[j].StartsWith("Closed="))
                {
                    lines[j] = "Closed=true";
                    break;
                }
            }
            break;
        }
    }
    File.WriteAllLines("sessions.ini", lines);
}


    private void RegisterNativeWindowClass()
    {
        IntPtr hInstance = GetModuleHandle(null);

        WNDCLASS wc = new WNDCLASS();
        wc.style = CS_DBLCLKS;
        wc.lpfnWndProc = Marshal.GetFunctionPointerForDelegate(new WndProcDelegate(WndProc));
        wc.cbClsExtra = 0;
        wc.cbWndExtra = 0;
        wc.hInstance = hInstance;
        wc.hCursor = IntPtr.Zero;
        wc.hbrBackground = IntPtr.Zero;
        wc.lpszMenuName = null;
        wc.lpszClassName = WindowClass;

        RegisterClass(ref wc);
if (File.Exists("sessions.ini"))
{
    string[] lines = File.ReadAllLines("sessions.ini");
    foreach (string line in lines)
    {
        if (line.StartsWith("Closed=false"))
        {
            MessageBox.Show("Orphaned session detected:\n" + line);
        }
    }
}
    }

    [STAThread]
    static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new TabbedSumatraHost());
    }
}
