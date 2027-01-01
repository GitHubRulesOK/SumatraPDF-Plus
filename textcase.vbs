' This script is a Case Changer designed to change a small input such as a single line of text 
' Options include to UPPER, to lower, Sentence or Title Case and the result is added to the clipboard for paste
' It can be used Stand Alone from console or via a desktop ShortCut with or without arguments
' For example to ask what to do with hello world run TextCase.vbs "hello world" and select option 2
' then the clipbord will have ﻿`Hello World` but option 3 will be ﻿`HELLO WORLD` or 1= `﻿Hello world` (and 4 = `﻿hello world` )

' The expected input above is a "Quoted string" but with SumatraPDF that can be a "$${selection}"
' For example SelectionHandlers [
'	[
'		Exe = C:\Users\WDAGUtilityAccount\Downloads\TextCase.vbs sentence "$${selection}"


Option Explicit
Dim sh, mode, txt, result, obj
Set sh = CreateObject("WScript.Shell")

' Read command-line arguments if supplied
If WScript.Arguments.Count >= 2 Then
    mode = LCase(WScript.Arguments(0))
    txt = WScript.Arguments(1)
ElseIf WScript.Arguments.Count = 1 Then
    ' One argument means text was supplied, ask for case
    txt = WScript.Arguments(0)
    mode = ""
Else
    ' No arguments: ask for text
    txt = InputBox("Enter or paste the text to convert:", _
                   "Text Case Changer")
    If txt = "" Then WScript.Quit
    mode = ""
End If

' Ask for case only when not supplied
If mode = "" Then
    mode = InputBox( _
        "Choose conversion:" & vbCrLf & vbCrLf & _
        "1 = Sentence case" & vbCrLf & _
        "2 = Title Case" & vbCrLf & _
        "3 = UPPERCASE" & vbCrLf & _
        "4 = lowercase", _
        "Text Case Changer", "1")
End If

Select Case LCase(mode)
    Case "1", "sentence" : result = SentenceCase(txt)
    Case "2", "title"    : result = TitleCase(txt)
    Case "3", "upper"    : result = UCase(txt)
    Case "4", "lower"    : result = LCase(txt)
    Case Else
        WScript.Echo "Unknown case option."
        WScript.Quit 1
End Select

' Remove line breaks from output
result = Replace(Replace(Replace(result, vbCrLf, " "), vbCr, " "), vbLf, " ")

' Copy result to clipboard without displaying console
Dim fso, tempFile, ts
Set fso = CreateObject("Scripting.FileSystemObject")
tempFile = sh.ExpandEnvironmentStrings("%TEMP%") & "\CaseChange.txt"
Set ts = fso.CreateTextFile(tempFile, True, True)
ts.Write result
ts.Close
sh.Run "cmd.exe /c clip.exe < """ & tempFile & """", 0, True
fso.DeleteFile tempFile
MsgBox "Converted text copied to clipboard:" & vbCrLf & vbCrLf & result, vbInformation, "Text Case Changer"

Function IsLetter(ch)
    Dim n
    n = Asc(LCase(ch))
    IsLetter = (n >= 97 And n <= 122)
End Function

Function IsAlphaNumeric(ch)
    Dim n
    n = Asc(UCase(ch))
    IsAlphaNumeric = ((n >= 65 And n <= 90) Or (n >= 48 And n <= 57))
End Function

Function SentenceCase(s)
    Dim i, ch, r, cap
    s = LCase(s) : r = "" : cap = True
    For i = 1 To Len(s)
        ch = Mid(s, i, 1)
        If cap And IsLetter(ch) Then
            r = r & UCase(ch)
            cap = False
        Else
            r = r & ch
        End If
        If ch = "." Or ch = "!" Or ch = "?" Then cap = True
    Next
    SentenceCase = r
End Function

Function TitleCase(s)
    Dim i, ch, r, cap
    s = LCase(s) : r = "" : cap = True
    For i = 1 To Len(s)
        ch = Mid(s, i, 1)
        If cap And IsLetter(ch) Then
            r = r & UCase(ch)
        Else
            r = r & ch
        End If
        cap = Not IsAlphaNumeric(ch)
    Next
    TitleCase = r
End Function
