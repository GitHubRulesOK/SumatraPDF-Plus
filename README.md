# SumatraPDF-Plus
Additional Scripts or standalone user compiled applications to HotFix or provide user requested enhancements to SumatraPDF (see below).  

It is my personal compendium so decide which bits you do not require and delete accordingly.
Many scripts may not behave the same due to 3.7 Official has vast improvements, but some may even still be needed for 2.3 (2013) or later when calling external apps via menu entries was introduced. 

2026 with 3.7+ we can even run customisation scripting many other ways including command line or embedded Web pages. 

Be aware due to the unusual uses some scripts employ they may raise "False Positives" in Anti-Virus scanners.
You can read most of the contents as Open Source plain text before download.

The intended structure was this "Top Level" folder with SumatraPDF.exe and friends (**A portable version** of 3.6.1 or **3.7 pre-release** is recommended)
Then a middle level of scripts and a lower level of folders with dependencies.

![Folders.png](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/Folders.png)  

Some simply interact with Windows Functions like open the current file in Edge (Perhaps for "Dual" file review or Read Aloud with online natural Voices. However most web interaction is now included in SumatraPDF 3.7 such as add PDF "inking", or Read Aloud)  
You can assign it to a single "Key", so here it opens the file (by DEFAULT) on the left when I press the `T` key.
```
ExternalViewers [
	[
		CommandLine = c:\windows\system32\cmd.exe /r start="msedge.exe" --app="%1#page=%p"
		Name = Edge-i&t
		Filter = *.pdf
		Key = t
	]
]
```
To force Edge to the right you have to consider adding the MSEdge commands with a new profile folder (only slow for the first run).
that could be something like this example:
```
CommandLine = c:\windows\system32\cmd.exe /r start=msedge --app="https://example.com" --user-data-dir="%temp%\temp" --window-position=750,0 --window-size=750,200
```

![Edge-It.png Image](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/Edge-It.png)

Purpose 
------- 
A collection of temporary fixes to provide some Feature Requests from either

SumatraPDF issues https://github.com/sumatrapdfreader/sumatrapdf/issues  
or the User Forum https://forum.sumatrapdfreader.org/  
As / If / When any features are implimented in official / pre-releases they may be removed here.
for example there is now a command `CmdRemoveDeletedFilesFromHistory` that replaces https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/purgeHistory.vbs

See the Plus folder for current offerings as this top level is only shows those related to portable settings.  
There are several ways to add scripts to SumatraPDF but the easiest is via simple CMD files in a subfolder.  
```
	[
		CommandLine = ".\plus\exportpng.cmd" "%1" page=1-N
		Name = Export all pages to &Png
		Filter = *.*
		Key = P
	]
```
The older scripted needs are now likely found in 3.6+ so most older ones have been removed.

 Plus Functions list
--------------------
2021-2025
Slowly migrated some updated "Addins" from https://github.com/GitHubRulesOK/MyNotes/tree/master/AppNotes/SumatraPDF/Addins
2025 /2026 
Multiple additions and updates. This folder has those related to SumatraPDF.exe command line or its settings.txt file, the plus folder contains those generally called internally.  

 Addition **NEW
---

# [DuckAI.cmd](https://github.com/GitHubRulesOK/SumatraPDF-Plus/edit/master/DuckAI.cmd)
Allows free use of online AI without Login but with continuity when you add chatIDs (all the power of ChatGPT basic and others without an account)


PicColo###.hta (was replaced by an exe. However that was in turn replaced by internal functions, thus these are due to be downrated).
---
A range of small coloured instruments :-)
Some preset the settings colors and some act on selections.  

PicColo4.hta now allows for presets and uses SVG icons (the newest for SumatraPDF 3.6.1+)  
https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/PicColo4.hta  
Works by select an area, press a key, and on pick a colour it is then highlighted etc.
![PicColo361 Image](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/PicColo361.png)  
There are many ways to set the color related commands (apart from area highlight selection), so you can use duplicated copies for several different actions.  
To assign to a key and menu add to ExternalViewers a call, like this (using your own folder\filename).  
```
ExternalViewers [
	[
		CommandLine = "C:\...\SumatraPDF\17629\PicColo4.hta"
		Name = PicColo (Pick annot e.g. &HL and colour)
		Filter = *.pdf
		Key = h
	]
	[
		CommandLine = "C:\...\PDF\SumatraPDF\17629\PicColo2.hta"
...
    [
]
```
The earliest PicColo.hta was for SumatraPDF 3.3+. This MODE 1 is more limited as it could only SET the HL colour in the adjoining SumatraPDF-settings.txt file. So it is called via File Menu to use before a batch of highlights as there was no "hot key" then.
```
	[
		CommandLine = "C:\Users\  path to \SumatraPDF\3.3\PicColo1.hta"
		Name = PicColo (Set the &HL colour)
		Filter = *.pdf
	]
```
In 3.6 and later you can use a key to call it and change more than just "HighlightColor" e.g. "UnderlineColor" by edit copies of the HTA to change different keyword values.
```
	[
		CommandLine = "C:\Users\  path to \SumatraPDF\3.5\PicColo2.hta"
		Name = PicColo (Set the &HL colour)
		Filter = *.pdf
        Key = h
	]
```
In 3.4.6 you could use it to change "TextIconColor" and in 3.5 "StrikeOutColor"  or  "SquigglyColor" and could be adapted for 3.6+ for set annotation values such as "FreeTextSize"  

PutImage
---
This is a proof of concept that a native notepad text file can build a DDE query tool so as to DDE [GetMousePos] in SumatraPDF Reader.
It does use SumatraPDF-tool.exe to run a JavaScript that does the editing. However the method can be adapted to make multiple queries or like [Measure](https://github.com/GitHubRulesOK/SumatraPDF-Plus/tree/master/Plus#measure-new) provide a floating utility.  
![PutImage](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/PutImage.png)

PutText
---
This is basically an example of using a contents Text overlay similar to above Image Overlay method and using the same methods and scripting. This is NOT the same as annotation or OCG overlays as it adds a secondary text layer over ONE page. NOTE for overlay multiple page use the script file direct it will via script be more efficient for say a "DRAFT" watermark on all pages.


PutTxT
---
There is a new addition to PicColo for text as PutTxT.hta
![PuTTxT.png](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/PuTTxT.png)

SessionSavers  
---
![SessionSavers.png Image](https://github.com/GitHubRulesOK/SumatraPDF-Plus/blob/master/Images/SessionSavers.png)  
There are 2 variants  
- One saves the session as at a point in time for backup or replace however you wish it to be used  
- The  Dialog version saves current session as SumatraPDF-settings .txt into a folder named in the first box (It WILL overwrite so practice first)  
The way to use is place the cmd file alongside where your normal settings file is and double click builds an EXE that is the file to call with ExternalViewers.
```
ExternalViewers [
	[
		CommandLine = "C:\ path to \SumatraPDF\SessionSaver.exe"
		Name = Session &Saver
		Key = s
	]
	[
		CommandLine = "C:\ path to \SumatraPDF\SessionSaverDialog.exe"
		Name = Session Saver &Dialog
		Key = d
	]
]
```
Then a shortcut to each folder can be used for starting such as to open the session with all `Dog Grooming` documents
```
"C:\Program Files\SumatraPDF\SumatraPDF.exe" -appdata "%userprofile%\Documents\Dog Grooming"
```


Printerinfo
---
NOTE this version is based on [https://github.com JensBejer PrinterInformation](https://github.com/JensBejer/PrinterInformation).
This version is a self compiling cmd file for use on Windows 10+
Typical output
```
PrinterInfo.exe -papers fax
Paper definitions for the printer 'Fax' on 'F28B5B59-DF9B-4':
Paper Name                    Kind   Size in*in   Size mm*mm
Letter                         (1) (8.50x11.00) (215.90x279.40)
Letter Small                   (2) (8.50x11.00) (215.90x279.40)
Legal                          (5) (8.50x14.00) (215.90x355.60)
Statement                      (6) (5.50x8.50) (139.70x215.90)
Executive                      (7) (7.25x10.50) (184.15x266.70)
A4                             (9) (8.27x11.69) (210.06x296.93)
```
### UPDATE SumatraPDF pre-release 3.7.17807 or later has a new command (CmdListPrinters) with much more details but this is retained as simpler for a quick standalone check.

