/*&cls&@echo off&Title SumatraGET
cd /d "%~dp0" & echo Compiling SumatraHTA.exe and SumatraGET.exe
set "CSC=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" echo Compiler not found & pause & exit /b
rem the folowing variation is no longer essential but the pair are easy to generate for comparative testing
"%CSC%" /nologo /target:winexe /platform:x86 /out:"SumatraHTA.exe" "%~dpnx0"
"%CSC%" /nologo /target:exe    /platform:x86 /out:"SumatraGET.exe" "%~dpnx0"
REM IMPORTANT we pause and exit here
pause & exit /b

NOTES:
This Hybrid file was a companion to SumatraDDE.hta's it compiles a pair of support files but only
SumatraHTA.exe was used by Measure.hta. That has now been replaced by a new one exe soloution.

The console version SumatraGET.exe is more for testing / cmd use. Thus now the prefered output.
A typical query may be "SumatraGET.exe [GetFileState()][GetMousePos][GetSelection()]" this works well for PDF,
however the latest way ePub data is output may not be as per expectations thus page numbers may be less use.

This version has been updated to use Unicode so a reply can now include UTF symbols and accents.
If SummatraPDF is not in serving mode you will only see "DdeConnect failed."

Tested output
sumatraget  [GetSelection()]
path: L:\SumatraPDF\NG\26-12-09\wasm\Stellenanzeige.-.careers.teamviewer.com.pdf
rect: 1 187.00 89.00 208.00 7.00
text: RESEARCH & DEVELOPMENT · LINZ · HYBRID

*/
using System;
using System.Runtime.InteropServices;
using System.Text;

class GetPos
{
    const int APPCLASS_STANDARD = 0x00000000;
    const int APPCMD_CLIENTONLY = 0x00000010;
    const int XTYP_REQUEST = 0x20B0;
    const int XCLASS_DATA  = 0x2000;
    const int CF_UNICODETEXT = 13;
    const int TIMEOUT = 5000;
    // ---------------- DDEML ----------------
    delegate IntPtr DdeCallback(int uType, int uFmt, IntPtr hConv, IntPtr hsz1, IntPtr hsz2, IntPtr hData, IntPtr dwData1, IntPtr dwData2);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int DdeInitializeW(out IntPtr pidInst, DdeCallback pfnCallback, int afCmd, int ulRes);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr DdeCreateStringHandleW(IntPtr idInst, string psz, int iCodePage);
    [DllImport("user32.dll")] static extern IntPtr DdeConnect(IntPtr idInst, IntPtr hszService, IntPtr hszTopic, IntPtr pCC);
    [DllImport("user32.dll")] static extern IntPtr DdeClientTransaction(byte[] pData, int cbData, IntPtr hConv, IntPtr hszItem, int wFmt, int wType, int dwTimeout, out int pdwResult);
    [DllImport("user32.dll")] static extern int DdeGetData(IntPtr hData, byte[] pDst, int cbMax, int cbOff);
    [DllImport("user32.dll")] static extern bool DdeDisconnect(IntPtr hConv);
    [DllImport("user32.dll")] static extern bool DdeFreeStringHandle(IntPtr idInst, IntPtr hsz);
    [DllImport("user32.dll")] static extern bool DdeUninitialize(IntPtr idInst);
    // ---------------------------------------------------------
    static IntPtr DdeCallbackProc(int uType, int uFmt, IntPtr hConv, IntPtr hsz1, IntPtr hsz2, IntPtr hData, IntPtr dwData1, IntPtr dwData2)
    {
        return IntPtr.Zero; // NO need ? to handle any callbacks for a simple client.
    }
    static void Main(string[] args)
    {
        // defaults to [GetMousePos], but any known string is accepted. Currently [GetFileState()] and/or [GetSelection()]
        string item = args.Length > 0 ? args[0] : "[GetMousePos]";
        IntPtr inst;
        int ret = DdeInitializeW( out inst, DdeCallbackProc, APPCLASS_STANDARD | APPCMD_CLIENTONLY, 0);
        if (ret != 0) { Console.WriteLine("DdeInitialize failed: " + ret); return; }
        IntPtr hszService = DdeCreateStringHandleW(inst, "SUMATRA", 1200);
        IntPtr hszTopic   = DdeCreateStringHandleW(inst, "control", 1200);
        IntPtr hszItem    = DdeCreateStringHandleW(inst, item, 1200);
        IntPtr hConv = DdeConnect(inst, hszService, hszTopic, IntPtr.Zero);
        if (hConv == IntPtr.Zero)
        {
            Console.WriteLine("DdeConnect failed.");
            Cleanup(inst, hszService, hszTopic, hszItem);
            return;
        }
        int result;
        IntPtr hData = DdeClientTransaction( null, 0, hConv, hszItem, CF_UNICODETEXT, XTYP_REQUEST, TIMEOUT, out result);
        if (hData == IntPtr.Zero)
        {
            Console.WriteLine("Request failed.");
            DdeDisconnect(hConv);
            Cleanup(inst, hszService, hszTopic, hszItem);
            return;
        }
        int size = DdeGetData(hData, null, 0, 0);
        byte[] buffer = new byte[size];
        DdeGetData(hData, buffer, size, 0);
        string reply = Encoding.Unicode.GetString(buffer).TrimEnd('\0');
        Console.WriteLine(reply);
        DdeDisconnect(hConv);
        Cleanup(inst, hszService, hszTopic, hszItem);
    }

    static void Cleanup(IntPtr inst, IntPtr hszService, IntPtr hszTopic, IntPtr hszItem)
    {
        DdeFreeStringHandle(inst, hszService);
        DdeFreeStringHandle(inst, hszTopic);
        DdeFreeStringHandle(inst, hszItem);
        DdeUninitialize(inst);
    }
}
