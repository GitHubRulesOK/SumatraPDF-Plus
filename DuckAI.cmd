/*&cls&echo off
REM IMPORTANT DO NOT remove the c# comment marker above (/*) even though CMD will grumble that it is not a command
C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc /nologo /target:winexe /platform:x86 "%~0"

Echo If no error messages shown above, then this cmd should have built "%~dpn0.exe"
if exist "%~dpn0.exe" echo "%~dpn0.exe" is now present so needs copy to a SumatraPDF settings folder.
pause

REM IMPORTANT We use exit cmd before the NOTE:s
exit /b

This Open Source is from https://github.com/GitHubRulesOK/SumatraPDF-Plus/raw/refs/heads/master/DuckAI.cmd

This file is a means to provide a WinForm Dialog for online DuckAI with a range of prepared prompts and maintain a persistance
 betwen sessions. At present it only stores theose IDs in a LastInFirstOut (LIFO) file using one entry, so no session manager.
 BEWARE a new manual entry could overwite a prior saved one so you may need to monitor that, as it was a last minute addition.

NOTE: On Windows 7, system fonts may be configured above 100%. This can make the compact form appear overcrowded.
      Adjust the compensation factor below if necessary. SEE BELOW  // User-adjustable font scale. 
      Designed to be built as one common Windows 7+ x32/x64 exe that can be used with installed or portable SumatraPDF
      via  ExternalViewers i.e. including versions 2.3 and above, that support the command line (Win XP not tested).
      Also note that on 7 the Edge window size could be larger by a similar factor so may need values to be adjusted.

NOTE: If no filename is supplied, DuckAI Text Workbench opens at the top-left of the screen with an empty source
      box for manual entry. A filename can be supplied as the first argument to load a UTF-8 text file.
      Use -r or -right as the first argument to position the window at the top-right. The filename then becomes argument 2.

NOTE: This is a standalone (SA), portable application. It keeps a working Edge user-data profile in a subdirectory of the EXE folder.
      Do not place it in an installed or protected folder. A per-user LocalAppData folder, such as the SumatraPDF folder, is suitable.

NOTE: On 1st run, the application creates an Edge user-data profile. Even with --no-first-run, Edge may use current profile login data
      without prompting. When 1st launching DuckAI, you can use Edge customization to adjust the profile. Avoid adding 3rd-party enhancers.

NOTE: Continuing a Duck.ai conversation: Use -id=Any-saved-numeric-CHAT-ID to prepopulate the Chat ID field with an
      existing conversation’s ID. The ID lets you continue that conversation when you send a fresh prompt and or data.
      You can also edit or clear it in the form once you open the Edge view. Omit command line -id= to leave the field blank.
      The chatID is not easily seen when first run. It can be found in the Edge Window by press CTRL + U which opens a new tab
      and the chatID= is at the end of address bar. So the part AFTER= can be copied and pasted back to the Form then close that tab.
      An example may look like  view-source:https://duck.ai/?chatID=a20ae961-4eb0-4882-94e0-64d120bb4eda
      To reduce memory use, when reopening the conversation with the EXE, you can close the Duck.ai window when you’re done temporarily.
      When chatID is stored in LIFO.txt, the next call opens a fresh window and resumes the conversation using the saved chatID.

Examples: (-r is a short form of -right to move the starting position, -p is a desired prompt number, -id is explained above)
      DuckAI.exe
      DuckAI.exe selection.txt
      DuckAI.exe -right -p1 selection.txt
      DuckAI.exe -id=YOUR_CHAT_ID
      DuckAI.exe -r -id=YOUR_CHAT_ID selection.txt

      For SumatraPDF 3.7 Edit this into your Advance Settings you can add -r or -p# as desired but -id is unlikely for one icon

ExternalViewers [ 
really applies only for pre 3.7. So not prefered but commandline = the DuckAI.exe using a text file as "%1" or copy and paste via clipboard

OR

SelectionHandler [
	[
		Name = Send selection to DuckAI/ChatGPT
		Exe = "c:\path to this compiled\DuckAI.exe"  "$${selectionfile}"
		Key = d
		SelectToolbarNameOrSvg = <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" fill="none"><path d="M0 0h24v24H0z"/><path stroke="currentColor" d="M9.5 3.5a2.5 2.5 0 0 1 5 0 2.5 2.5 0 0 0 3.5 2 1 1 0 0 1 2.5 4.5 2.5 2.5 0 0 0 0 4 1 1 0 0 1-2.5 4.5 2.5 2.5 0 0 0-3.5 2 1 1 0 0 1-5 0 2.5 2.5 0 0 0-3.5-2A1 1 0 0 1 3.5 14a2.5 2.5 0 0 0 0-4A1 1 0 0 1 6 5.5a2.5 2.5 0 0 0 3.5-2M9 12a3 3 0 0 1 6 0 3 3 0 0 1-6 0"/></svg>
	]
]

Important do not remove this next line as it marks the start of the executable code
*/
using System; using System.IO; using System.ComponentModel; using System.Diagnostics; using System.Drawing; using System.Drawing.Drawing2D;
using System.Runtime.InteropServices; using System.Globalization; using System.Text; using System.Threading; using System.Windows.Forms; 

public class TextWorkbench : Form
{
    // =================================
    // USER SETTINGS: EDIT THESE TO SUIT
    // =================================
    // User-adjustable font scale.
    // 100F = no compensation, normal (100%)        80F  = compensates for Windows 125% fonts
    // 66.7F = compensates for Windows 150% fonts   50F  = compensates for Windows 200% fonts
    const float FontScale = 100F;

    // Default prompt selection:
    // "0" = No preset selected OR "1" to "9" = Select corresponding preset
    const string DefaultPrompt = "0";

    // Prompt definitions: Note the pre-built instruction strings can include \n for newlines.
    // Number, Display name, Actual instruction
    static readonly string[,] Prompts =
    {
        { "0", "Select a prompt from 1 - 9", "" },
        { "1", "Translate into English", "You are a professional translator. Please translate the supplied text into English.\n\nSupplied text:\n" },
        { "2", "Improve the English", "Please correct grammar, spelling and punctuation whilst preserving the original meaning.\n\nText to improve:\n" },
        { "3", "Explain meaning", "Explain the meaning of the supplied word or expression. If it has more than one possible meaning, briefly explain the alternatives.\n\nWord or expression:\n" },
        { "4", "Summarise", "Please provide a concise summary of the supplied text, retaining all important information.\n\nText to summarise:\n" },
        { "5", "Rewrite professionally", "Please rewrite the supplied text in clear, professional English without changing its meaning.\n\nText to rewrite:\n" },
        { "6", "Simplify", "Please rewrite the supplied text in plain English, suitable for an ordinary reader.\n\nText to simplify:\n" },
        { "7", "Proofread only", "Please correct spelling, grammar and punctuation without unnecessarily changing the original wording.\n\nText to proofread:\n" },
        { "8", "Answer a question", "Please answer the following question or respond to the supplied text:\n\n" },
        { "9", "Custom instruction", "Please follow this instruction:\n" }
    };
    // =================================
    // END OF USER SETTINGS: EDIT Above
    // =================================
    static readonly string chatIdFile = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "LIFO.txt");
    const int GWL_STYLE = -16;
    const int WS_THICKFRAME = 0x00040000;
    const int WS_MAXIMIZEBOX = 0x00010000;
    Panel titleBar; Button closeButton; ComboBox promptChoice; TextBox chatIdInput; TextBox prompt; TextBox source;
    [DllImport("user32.dll")] static extern bool ReleaseCapture();
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr hWnd, int Msg, int wParam, int lParam);
    [DllImport("user32.dll", EntryPoint = "GetWindowLong")] static extern int GetWindowLong(IntPtr hWnd, int index);
    [DllImport("user32.dll", EntryPoint = "SetWindowLong")] static extern int SetWindowLong(IntPtr hWnd, int index, int value);

    Font ScaledFont(string family, float size, FontStyle style = FontStyle.Regular)
    {
        return new Font(family, size * FontScale / 100F, style);
    }

    protected override CreateParams CreateParams
    {
        get { CreateParams cp = base.CreateParams; cp.Style |= WS_THICKFRAME | WS_MAXIMIZEBOX; return cp; }
    }

    void DragWindow(object sender, MouseEventArgs e)
    {
        if (e.Button == MouseButtons.Left) { ReleaseCapture(); SendMessage(Handle, 0xA1, 2, 0); }
    }

    public void SetPromptSelection(int index)
    {
        if (promptChoice != null && index >= 0 && index < promptChoice.Items.Count) { promptChoice.SelectedIndex = index; }
    }

    public TextWorkbench(string filename, bool right, string initialChatId)
    {

        Text = "Text Workbench";
        FormBorderStyle = FormBorderStyle.None; this.Font = ScaledFont("Segoe UI", 10F, FontStyle.Regular);
        this.BackColor = Color.FromArgb(32, 32, 32); this.ForeColor = Color.White; // general colours
        Width = 600; Height = 300; // will be topleft or top right otherwise we would need an ini or cli positioning
        Location = new Point(right ? Screen.PrimaryScreen.WorkingArea.Right - Width : 0, 0); 
        TopMost = true; StartPosition = FormStartPosition.Manual;

        titleBar = new Panel();
        titleBar.Dock = DockStyle.Top;
        titleBar.Height = 30; titleBar.Width = ClientSize.Width;  //important ensures close button is inside client

        Label heading = new Label();
        heading.Text = "Text Workbench"; heading.Font = ScaledFont("Segoe UI", 12F);
        heading.Location = new Point(10, 4);
        heading.AutoSize = true;
        heading.MouseDown += DragWindow; // only the text area

        closeButton = new Button();
        closeButton.Text = "X"; closeButton.Font = ScaledFont("Segoe UI", 12F, FontStyle.Bold);
        closeButton.BackColor = Color.FromArgb(64, 64, 64); closeButton.ForeColor = Color.Red;
        closeButton.FlatStyle = FlatStyle.Flat; closeButton.FlatAppearance.BorderSize = 0;
        closeButton.Size = new Size(30, 30); closeButton.Location = new Point(ClientSize.Width - 30, 0);
        closeButton.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        closeButton.MouseEnter += delegate { closeButton.BackColor = Color.Red; closeButton.ForeColor = Color.White;};
        closeButton.MouseLeave += delegate { closeButton.BackColor = Color.FromArgb(64, 64, 64); closeButton.ForeColor = Color.Red;};
        closeButton.Click += delegate { Close(); };

        titleBar.Controls.Add(heading); titleBar.Controls.Add(closeButton); 
        titleBar.MouseDown += DragWindow; // only the blank area

        Label chatIdLabel = new Label();
        chatIdLabel.Dock = DockStyle.Top;
        chatIdLabel.Text = "Chat ID (optional) Hint: See documentation for using Crtl + U to copy && paste"; chatIdLabel.Padding = new Padding(10, 2, 0, 0);
        chatIdLabel.Height = 22;
        chatIdInput = new TextBox();
        chatIdInput.Dock = DockStyle.Top;
        chatIdInput.BackColor = Color.FromArgb(200, 200, 200); chatIdInput.ForeColor = Color.Blue;
        chatIdInput.Height = 20;
        chatIdInput.Text = initialChatId ?? "";

        // ================
        // PROMPT SELECTION
        // ================
        Label promptLabel = new Label();
        promptLabel.Dock = DockStyle.Top; promptLabel.Height = 22;
        promptLabel.Text = "Choose a prompt (or type your own instruction below)"; promptLabel.Padding = new Padding(10, 2, 0, 0);
        promptLabel.BorderStyle = BorderStyle.FixedSingle;
        // Prompt dropdown
        promptChoice = new ComboBox();
        promptChoice.Dock = DockStyle.Top;
        promptChoice.Height = 20;
        promptChoice.DropDownStyle = ComboBoxStyle.DropDownList;
        promptChoice.BackColor = Color.FromArgb(200, 200, 200);
        promptChoice.ForeColor = Color.Blue;
        promptChoice.Font = ScaledFont("Segoe UI", 10F);
        // Populate dropdown from the USER prompt definitions
        for (int i = 0; i < Prompts.GetLength(0); i++)
        {
            promptChoice.Items.Add(
                "[" + Prompts[i, 0] + "] " + Prompts[i, 1]
            );
        }
        prompt = new TextBox();
        prompt.Dock = DockStyle.Top;
        prompt.Height = 40; prompt.Multiline = true;
        prompt.ScrollBars = ScrollBars.Vertical;
        prompt.BackColor = Color.FromArgb(200, 200, 200); prompt.ForeColor = Color.Blue;

        // Selecting a preset loads its instruction.
        // The user can subsequently edit the instruction freely.
        promptChoice.SelectedIndexChanged += delegate
        {
            int index = promptChoice.SelectedIndex;
            if (index >= 0) prompt.Text = Prompts[index, 2];
        };
        // Initial selection
        int defaultIndex = 0;
        for (int i = 0; i < Prompts.GetLength(0); i++)
        {
            if (Prompts[i, 0] == DefaultPrompt) { defaultIndex = i; break; }
        }
        promptChoice.SelectedIndex = defaultIndex;

        Label sourceLabel = new Label();
        sourceLabel.Dock = DockStyle.Top; sourceLabel.Height = 22;
        sourceLabel.Text = "Supplied / Selected text"; sourceLabel.Padding = new Padding(10, 2, 0, 0);
        sourceLabel.BorderStyle = BorderStyle.FixedSingle;
//---split---
        source = new TextBox();
        source.Dock = DockStyle.Fill;
        source.ScrollBars = ScrollBars.Both; // hmm these will be light in somme cases so may as well be a light box dark text
        source.BackColor = Color.FromArgb(200, 200, 200); source.ForeColor = Color.Blue;
        source.Multiline = true; source.AcceptsReturn = true; source.AcceptsTab = true; source.ReadOnly = false; source.Enabled = true;

        Button copy = new Button();
        copy.Dock = DockStyle.Bottom;
        copy.Text = "[Optional] Click copies above to clipboard. If not set by a file on start, you can type / paste text.";
        copy.Height = 26; copy.BackColor = Color.FromArgb(74, 64, 64);
        copy.FlatStyle = FlatStyle.Flat; copy.FlatAppearance.BorderSize = 0;
        copy.Cursor = Cursors.Hand;
        copy.Click += delegate { if (!String.IsNullOrEmpty(source.Text)) Clipboard.SetText(source.Text); };

        Button sendButton = new Button();
        sendButton.Dock = DockStyle.Bottom;
        sendButton.Text = "[Click to Send] Prompt and selected text to Duck(duck)AI in Edge";
        sendButton.Height = 26; sendButton.BackColor = Color.FromArgb(74, 64, 64);
        sendButton.FlatStyle = FlatStyle.Flat; sendButton.FlatAppearance.BorderSize = 0;
        sendButton.Cursor = Cursors.Hand;
        sendButton.Click += delegate
        {
            string text = prompt.Text + source.Text;
// WAS                           Path.Combine(Path.GetTempPath(), but we want for portable use to be local to exe
            string edgeProfile = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "TextWorkbenchEdge");
            int edgeX = right ? Screen.PrimaryScreen.WorkingArea.Right - 600 : 0;
            string currentChatId = chatIdInput.Text.Trim();
// ADDED
            if (!String.IsNullOrWhiteSpace(currentChatId)) File.WriteAllText(chatIdFile, currentChatId, Encoding.UTF8);
            string chatPart = string.IsNullOrWhiteSpace(currentChatId) ? "" : "chatID=" + Uri.EscapeDataString(currentChatId) + "&";
            string url = "https://duck.ai/?" + chatPart + "q=" + Uri.EscapeDataString(text);
            string edgeArgs = "--user-data-dir=\"" + edgeProfile + "\" " + "--no-first-run " + "--window-position=" + edgeX + ",300 " + "--window-size=600,500 " + "--app=\"" + url + "\"";
// DEBUG    MessageBox.Show("currentChatId= [" + currentChatId + "]\n\nURL:\n" + url);
            System.Diagnostics.Process.Start(
                new System.Diagnostics.ProcessStartInfo { FileName = "msedge.exe", Arguments = edgeArgs, UseShellExecute = true });
        };

        // TOP order is stated as .ADD upwards from the middle (fill)
        Controls.Add(source); Controls.Add(sourceLabel); Controls.Add(prompt); Controls.Add(promptChoice); Controls.Add(promptLabel);
        Controls.Add(chatIdInput); Controls.Add(chatIdLabel); Controls.Add(titleBar);
        // Bottom downwards
        Controls.Add(copy); Controls.Add(sendButton);

        if (!String.IsNullOrEmpty(filename) &&  File.Exists(filename))
        {
            source.Text = File.ReadAllText( filename, Encoding.UTF8) .Replace("\r\n", "\n") .Replace("\r", "\n") .Replace("\n", "\r\n");
        }
    }

    [STAThread]
    public static void Main(string[] args)
    {
        Application.EnableVisualStyles(); Application.SetCompatibleTextRenderingDefault(false);
        bool right = false; string selectedPrompt = DefaultPrompt; string filename = ""; string chatId = "";

        foreach (string arg in args)
        {
            if (arg.Equals("-r", StringComparison.OrdinalIgnoreCase) || arg.Equals("-right", StringComparison.OrdinalIgnoreCase))
            {
               right = true;
            }
            else if (arg.Length == 3 && arg.Substring(0, 2).Equals("-p", StringComparison.OrdinalIgnoreCase) && arg[2] >= '0' && arg[2] <= '9')
            {
                selectedPrompt = arg.Substring(2);
            }
            else if (arg.StartsWith("-id=", StringComparison.OrdinalIgnoreCase))
            {
                chatId = arg.Substring(4).Trim();
            }
            else if (!arg.StartsWith("-"))
            {
                filename = arg;
            }
        }
        if (String.IsNullOrWhiteSpace(chatId) && File.Exists(chatIdFile))
        {
            chatId = File.ReadAllText(chatIdFile, Encoding.UTF8).Trim();
        }

// DEBUG    MessageBox.Show("Main received chatId=[" + chatId + "]");
    TextWorkbench workbench = new TextWorkbench(filename, right, chatId);
    // Apply command-line prompt selection
    for (int i = 0; i < Prompts.GetLength(0); i++)
    {
        if (Prompts[i, 0] == selectedPrompt) { workbench.SetPromptSelection(i); break; }
    }
        Application.Run(workbench);
    }
}
