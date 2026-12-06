#IfWinActive, ahk_exe RobloxPlayerBeta.exe
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
Process Priority,, High

#NoEnv
#MaxHotkeysPerInterval 99000000
#HotkeyInterval 99000000
#KeyHistory 0
ListLines Off
SetBatchLines, -1
SetKeyDelay, -1, -1
SetMouseDelay, -1
SetWinDelay, -1
SetControlDelay, -1

DllCall("ntdll\ZwSetTimerResolution", "UInt", 5000, "UInt", 1, "UInt*", currentRes)

global IniFile := A_ScriptDir . "\RLBVulnereMacroPack.ini"
global IniFileSections := ["Oni"
	, "DSage"
	,"DoubleAction"
	, "Shinobi"
	, "Faceless"
	, "DSK"]
	
Classes := IniFileSections
ClassCount := Classes.MaxIndex()
ClassesText := ""
ClassesTabText := "General"
for ClassIndex, ClassName in Classes
{
	ClassesText .= ClassName
	ClassesTabText .= "|" . ClassName
	
	if (ClassIndex < ClassCount) then
		ClassesText .= " "
}

global OniSkills := {"RisingDragon": -1
	, "DemonFlip": -1
	, "LegBreaker": -1}

global DSageSkills := {}

global DoubleActionSkills := {"Sword": -1
	, "ActionSurge": -1}

global ShinobiSkills := {"Dagger": -1
	, "TDT": -1
	, "Lethality": -1}
	
global FacelessSkills := {"Dagger": -1
	, "ShadowFan": -1
	, "TDT": -1
	, "Lethality": -1}

global DSKSkills := {"Sword": -1
	, "DarkflameBurst": -1
	, "ActionSurge": -1
	, "ImpureCrystals": -1
	, "FallenLightning": -1
	, "DarkChargedBlow": -1}

for index, value in IniFileSections
{
	IniRead, %value%MacroHotkey, % IniFile, % value, %value%MacroHotkey
	IniRead, %value%VulnereSlot, % IniFile, % value, Vulnere
	IniRead, %value%MacroToggle, % IniFile, % value, %value%MacroToggle, 0
	for index2, value2 in %value%Skills
		IniRead, %value%%index2%Slot, % IniFile, % value, %index2%
}

IniRead, ShinobiKick, % IniFile, Shinobi, Kick, 0

IniRead, HideGuiOnStartup, % IniFile, General, HideGuiOnStartup, 0

global ActiveHotkeys := {}

if (HideGuiOnStartup != 1)
	CreateGui()
ApplyAllHotkeys()

return


^+!p::
CreateGui()
return


~*/::
    Suspend On
    Loop
        if (GetKeyState("Enter", "P") || GetKeyState("Escape", "P") || GetKeyState("LButton", "P"))
            break
    Suspend Off
return


CloseGui:
Gui, 1:Hide
return


ShowCombos:
Gui, Submit, NoHide

CombosText := "Oni: 4 Punch w/ 4 Vulneres (Hold)"
CombosText .= "`n" "DSage: Vulnere M1S (Holdable)"
CombosText .= "`n" "Double Action: Double Action w/ 4 Vulneres (Hold)"
CombosText .= "`n" "Shinobi: TDT Lethality w/ 2 Vulneres"
CombosText .= "`n" "Faceless: TDT Lethality Shadow Fan w/ 2 Vulneres"
CombosText .= "`n" "DSK: Action Surge Darkflame Burst Charged Blow w/ 2 Vulneres"

Msgbox % CombosText
return


UpdateGeneral:
Gui, Submit, NoHide
IniWrite, % HideGuiOnStartup, % IniFile, General, HideGuiOnStartup
return


UpdateKick:
Gui, Submit, NoHide
IniWrite, % ShinobiKick, % IniFile, Shinobi, Kick
return


UpdateHotbar:
Gui, Submit, NoHide

for index, value in IniFileSections
{
	if InStr(A_GuiControl, value) then
	{
		Class := value
		Move := StrReplace(A_GuiControl, value, "")
	}
}
Move := StrReplace(Move, "Slot", "")

IniWrite, % %A_GuiControl%, % IniFile, % Class, % Move
return


UpdateHotkeys:
Gui, Submit, NoHide

if InStr(A_GuiControl, "Hotkey") then
{
	Class := StrReplace(A_GuiControl, "MacroHotkey", "")
	IniWrite, % %A_GuiControl%, % IniFile, % Class, % Class "MacroHotkey"
}
else
if InStr(A_GuiControl, "Toggle") then
{
	Class := StrReplace(A_GuiControl, "MacroToggle", "")
	IniWrite, % %A_GuiControl%, % IniFile, % Class, % Class "MacroToggle"
}
ApplyHotkey(Class)
return


CreateGui() {
	global
	static TitleText, DummyText
	
	Gui1_Name := 1
	Gui_Width := 500
	Gui_Height := 125
	Gui_XPos := (A_ScreenWidth // 2) - (Gui_Width // 2)
	Gui_YPos := (A_ScreenHeight // 4)
	GuiMainColor := "111111"
	GuiTextColor := "E4F0F6"
	GuiFont := "MS Shell Dlg"
	
	Gui, %Gui1_Name%:Destroy
	Gui, %Gui1_Name%:New
	Gui, %Gui1_Name%:Color, c%GuiMainColor%
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s12, %GuiFont%
	Draw_Outline(Gui1_Name, 0, 0, Gui_Width, Gui_Height, GuiTextColor, 2)
	
	Gui, Add, Text, vDummyText x-1000 y-1000 w0 h0, Dummy Text
	
	Gui, %Gui1_Name%:Font, s10 norm, %GuiFont%
	Gui, %Gui1_Name%:Add, Tab, x0 y0 w%Gui_Width% h%Gui_Height% vGuiTab, % ClassesTabText
	
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	
	Gui, %Gui1_Name%:Tab, General
	Gui, %Gui1_Name%:Add, Text, x10 y30, Hide on startup: 
	StartupState := (HideGuiOnStartup = 1) ? 1 : 0
	Gui, %Gui1_Name%:Add, CheckBox, x120 y31 gUpdateGeneral vHideGuiOnStartup Checked%StartupState%,
	Gui, %Gui1_Name%:Add, Text, x10 y60, Open GUI hotkey: Ctrl + Shift + Alt + P
	Gui, %Gui1_Name%:Add, Button, x10 y85 gShowCombos, Show Combos
	
	for TabIndex, TabName in Classes
	{
		Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
		Gui, %Gui1_Name%:Tab, % TabName
		Gui, %Gui1_Name%:Add, Text, x10 y30, Macro Hotkey: 
		Gui, %Gui1_Name%:Add, Text, x10 y60, Enable Hotkey: 
		
		Gui, %Gui1_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
		if (%TabName%MacroHotkey != "ERROR") then
			Gui, %Gui1_Name%:Add, Edit, x110 y27 w40 gUpdateHotkeys v%TabName%MacroHotkey, % %TabName%MacroHotkey
		else
			Gui, %Gui1_Name%:Add, Edit, x110 y27 w40 gUpdateHotkeys v%TabName%MacroHotkey,
		
		ToggleState := (%TabName%MacroToggle = 1) ? 1 : 0
		Gui, %Gui1_Name%:Add, CheckBox, x110 y61 gUpdateHotkeys v%TabName%MacroToggle Checked%ToggleState%,
		
		Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
		VulnereText := "Vulnere: "
		VulnereTextWidth := GetTextWidth(VulnereText)
		Gui, %Gui1_Name%:Add, Text, x10 y90, %VulnereText%
		
		Gui, %Gui1_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
		if (%TabName%VulnereSlot != "ERROR") then
			Gui, %Gui1_Name%:Add, Edit, % "x" 10 + VulnereTextWidth " y90 w40 gUpdateHotbar v" TabName "VulnereSlot", % %TabName%VulnereSlot
		else
			Gui, %Gui1_Name%:Add, Edit, % "x" 10 + VulnereTextWidth " y90 w40 gUpdateHotbar v" TabName "VulnereSlot",
	}
	
	for TabIndex, TabName in Classes
	{
		HotbarXPos := 160
		HotbarYPos := 30
		Gui, %Gui1_Name%:Tab, % TabName
		for SkillName, SkillSlot in %TabName%Skills
		{
			Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
			SkillNameText := SkillName . ": "
			Gui, %Gui1_Name%:Add, Text, x%HotbarXPos% y%HotbarYPos%, %SkillNameText%
			Gui, %Gui1_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
			TextWidth := GetTextWidth(SkillNameText)
			if (%TabName%%SkillName%Slot != "ERROR") then
				Gui, %Gui1_Name%:Add, Edit, % "x" HotbarXPos + TextWidth " y" HotbarYPos " w" 40 " gUpdateHotbar" " v" TabName SkillName "Slot", % %TabName%%SkillName%Slot
			else
				Gui, %Gui1_Name%:Add, Edit, % "x" HotbarXPos + TextWidth " y" HotbarYPos " w" 40 " gUpdateHotbar" " v" TabName SkillName "Slot",
			HotbarYPos += 30
			if (HotbarYPos == 120) then
			{
				HotbarXPos += 175
				HotbarYPos := 30
			}
		}
	}
	
	
	Gui, %Gui1_Name%:Tab, Shinobi
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	KickText := "Kick: "
	KickTextWidth := GetTextWidth(KickText)
	Gui, %Gui1_Name%:Add, Text, x275 y30, %KickText%
	KickState := (ShinobiKick = 1) ? 1 : 0
	Gui, %Gui1_Name%:Add, CheckBox, % "x" 275 + KickTextWidth " y31 gUpdateKick vShinobiKick Checked" KickState,
	
	Gui, %Gui1_Name%:Tab
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 bold, %GuiFont%
	Gui, %Gui1_Name%:Add, Text, % "x" Gui_Width - 26 " y4 w22 h20 +Center +BackgroundTrans gCloseGui", X
	Gui, %Gui1_Name%:Font, norm
	
	OnMessage(0x201, "WM_LBUTTONDOWN")
	Gui, %Gui1_Name%:+AlwaysOnTop +ToolWindow -Caption
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui_Height " X" Gui_XPos " Y" Gui_YPos, Inv Dct Gui
	GuiControl, Focus, DummyText
}


GetTextWidth(Text, Font := "MS Shell Dlg", FontSize := 10, FontWeight := 400) {
    dc := DllCall("GetDC", "Ptr", 0, "Ptr")

    hFont := DllCall("CreateFont"
        , "Int", -FontSize
        , "Int", 0, "Int", 0, "Int", 0
        , "Int", FontWeight
        , "UInt", 0, "UInt", 0, "UInt", 0
        , "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 0
        , "Str", Font
        , "Ptr")

    oldFont := DllCall("SelectObject", "Ptr", dc, "Ptr", hFont, "Ptr")

    VarSetCapacity(size, 8, 0)

    DllCall("GetTextExtentPoint32"
        , "Ptr", dc
        , "Str", Text
        , "Int", StrLen(Text)
        , "Ptr", &size)

    TextWidth := NumGet(size, 0, "Int")

    DllCall("SelectObject", "Ptr", dc, "Ptr", oldFont)
    DllCall("DeleteObject", "Ptr", hFont)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", dc)

    return TextWidth
}


WM_LBUTTONDOWN(wParam, lParam, msg, hwnd) {
		if (A_GuiControl == "") then
			PostMessage, 0xA1, 2,,, A
}


SystemTime()
{
	SetBatchLines, -1
	Process Priority,, High
    freq := 0, tick := 0
    If (!freq)
        DllCall("QueryPerformanceFrequency", "Int64*", freq)
    DllCall("QueryPerformanceCounter", "Int64*", tick)
    Return tick / freq * 1000
}


HyperSleep(value)
{
	SetBatchLines, -1
	Process Priority,, High
    s_begin_time := SystemTime()
    freq := 0, t_current := 0
    DllCall("QueryPerformanceFrequency", "Int64*", freq)
    s_end_time := (s_begin_time + value) * freq / 1000 
    While, (t_current < s_end_time)
    {
        If (s_end_time - t_current) > 20000
        {
            DllCall("Winmm.dll\timeBeginPeriod", UInt, 1)
            DllCall("Sleep", "UInt", 1)
            DllCall("Winmm.dll\timeEndPeriod", UInt, 1)
            DllCall("QueryPerformanceCounter", "Int64*", t_current)
        }
        Else
            DllCall("QueryPerformanceCounter", "Int64*", t_current)
    }
}


HoldSleep(value)
{
	global MacroHoldKey
	
	if (!GetKeyState(MacroHoldKey, "P"))
		throw "released"
	
	holdBegin := SystemTime()
	while ((SystemTime() - holdBegin) < value)
	{
		if (!GetKeyState(MacroHoldKey, "P"))
			throw "released"
	}
}


CoreSleep(s)
{
    SetBatchLines, -1
    Process Priority,, High

    DllCall("QueryPerformanceFrequency", "Int64*", freq)
    DllCall("QueryPerformanceCounter", "Int64*", CounterBefore)
    
    While (((counterAfter - CounterBefore) / freq * 1000) < s)
        DllCall("QueryPerformanceCounter", "Int64*", CounterAfter)

    return ((counterAfter - CounterBefore) / freq * 1000) 
}


Draw_Outline(Gui_Name,x,y,w,h,Color:="Black",thickness:=1){
    x2:=X+W-thickness
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" W " h" thickness " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" thickness " h" H " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y+H-thickness " w" W " h" thickness " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X+W-thickness " y" Y " w" thickness " h" H " Background" Color     
}
Draw_Line(Gui_Name,x,y,w,h,color){
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" W " h" H " Background" Color 
}


ApplyAllHotkeys() {
	global Classes
	for i, c in Classes
		ApplyHotkey(c)
}

ApplyHotkey(Class) {
	global
	local hkKey, hkOn, hkOld, hkFn
	hkKey := Trim(%Class%MacroHotkey)
	hkOn := %Class%MacroToggle
	if (hkKey = "ERROR")
		hkKey := ""

	Hotkey, IfWinActive, ahk_exe RobloxPlayerBeta.exe

	hkOld := ActiveHotkeys[Class]
	if (hkOld != "")
	{
		Hotkey, % hkOld, Off, UseErrorLevel
		ActiveHotkeys[Class] := ""
	}

	if (hkOn && hkKey != "")
	{
		hkFn := Func("RunMacro").Bind(Class)
		Hotkey, % "*$" . hkKey, % hkFn, On UseErrorLevel
		if (!ErrorLevel)
			ActiveHotkeys[Class] := "*$" . hkKey
	}

	Hotkey, IfWinActive
}

RunMacro(Class) {
	fn := Func(Class . "Macro")
	if (IsObject(fn))
		fn.Call()
}


AutoClicker(Duration := 25) {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	startClicking := A_TickCount
	while ((A_TickCount - startClicking) < Duration)
	{
		SendInput, {blind}{click}
		HyperSleep(1)
	}
}

AutoClickerToggle:
SendInput, {blind}{click}
return


OniMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	MacroHoldKey := RegExReplace(A_ThisHotkey, "^[*$~^!+#<>]+")
	aborted := false
	
	try
	{
		HoldSleep(0)
		
		SendInput, % OniDemonFlipSlot OniVulnereSlot OniVulnereSlot
		
		SetTimer, AutoClickerToggle, 5
		
		HoldSleep(25)
		SendInput, {g down}
		HoldSleep(40)
		SendInput, {g up}
		SendInput, % OniVulnereSlot
		SendInput, {click}
		HoldSleep(25)
		SendInput, {click}
		HoldSleep(25)
		SetTimer, AutoClickerToggle, Off
		HoldSleep(5)
		SendInput, % OniDemonFlipSlot
		HoldSleep(25)
		SendInput, {r}
		HoldSleep(25)
		SetTimer, AutoClickerToggle, 5
		HoldSleep(400)
		SendInput, {g down}
		HoldSleep(40)
		SendInput, {g up}
		SendInput, % OniVulnereSlot
		SendInput, {click}
		HoldSleep(25)
		SendInput, {click}
		HoldSleep(10)
		SendInput, % OniVulnereSlot
		HoldSleep(485)
		SendInput, {g down}
		HoldSleep(40)
		SendInput, {g up}
		SendInput, % OniVulnereSlot
		SendInput, {click}
		HoldSleep(25)
		SendInput, {click}
		HoldSleep(10)
		SendInput, % OniVulnereSlot
		HoldSleep(25)
		SendInput, % OniLegBreakerSlot
		HoldSleep(25)
		SendInput,  {click}
		HoldSleep(425)
		SendInput, {g down}
		HoldSleep(40)
		SendInput, {g up}
		SendInput, % OniVulnereSlot
		SendInput, {click}
		HoldSleep(25)
		SendInput,  {click}
		HoldSleep(10)
		SendInput, % OniVulnereSlot
		HoldSleep(250)
		SendInput, % OniRisingDragonSlot
		HoldSleep(25)
		SendInput,  {click}
	}
	catch e
	{
		aborted := true
	}
	
	SetTimer, AutoClickerToggle, Off
	if (aborted)
		SendInput, {g up}
}

DSageMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	hk := StrReplace(A_ThisHotkey, "*$", "")
	
	while GetKeyState(hk, "P")
	{
		SendInput, % DSageVulnereSlot DSageVulnereSlot
		SetTimer, AutoClickerToggle, 5
		HyperSleep(50)
		SendInput, % DSageVulnereSlot
		HyperSleep(200)
		SendInput, % DSageVulnereSlot
		HyperSleep(300)
		SetTimer, AutoClickerToggle, Off
	}
	
	SetTimer, AutoClickerToggle, Off
}

DoubleActionMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	MacroHoldKey := RegExReplace(A_ThisHotkey, "^[*$~^!+#<>]+")
	aborted := false
	
	try
	{
		HoldSleep(0)
		
		SendInput, % DoubleActionSwordSlot DoubleActionActionSurgeSlot
		SetTimer, AutoClickerToggle, 1
		HoldSleep(50)
		SendInput, % DoubleActionSwordSlot
		HoldSleep(50)
		SendInput, % DoubleActionVulnereSlot
		SendInput, {g down}
		HoldSleep(50)
		SendInput, {g up}
		SendInput, % DoubleActionSwordSlot
		HoldSleep(500)
		SendInput, {g down}
		HoldSleep(25)
		SendInput, {g up}
		SendInput, % DoubleActionVulnereSlot
		SendInput, {g down}
		HoldSleep(25)
		SendInput, {g up}
		SendInput, % DoubleActionActionSurgeSlot DoubleActionActionSurgeSlot
		HoldSleep(500)
		SendInput, {g down}
		HoldSleep(50)
		SendInput, {g up}
		SendInput, % DoubleActionVulnereSlot
		SendInput, {g down}
		HoldSleep(50)
		SendInput, {g up}
		SendInput, % DoubleActionActionSurgeSlot DoubleActionSwordSlot
		HoldSleep(550)
		SendInput, {g down}
		HoldSleep(50)
		SendInput, {g up}
		SendInput, % DoubleActionVulnereSlot
		Loop, 2
		{
			SendInput, {g down}
			HoldSleep(50)
			SendInput, {g up}
		}
	}
	catch e
	{
		aborted := true
	}
	
	SetTimer, AutoClickerToggle, Off
	if (aborted)
		SendInput, {g up}
}

ShinobiMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	if (!ShinobiKick) then
	{
		SendInput, % ShinobiTDTSlot ShinobiTDTSlot
		SetTimer, AutoClickerToggle, 1
		HyperSleep(260)
		SendInput, {g down}
		HyperSleep(40)
		SendInput, {g up}
		SendInput, % ShinobiVulnereSlot
		SendInput, {g down}
		HyperSleep(40)
		SendInput, {g up}
		SendInput, % ShinobiTDTSlot
		HyperSleep(100)
		SendInput, % ShinobiLethalitySlot
		HyperSleep(340)
		SendInput, % ShinobiVulnereSlot
		SendInput, {g down}
		HyperSleep(60)
		SendInput, {g up}
		SendInput, % ShinobiDaggerSlot
	}
	else
	{
		SendInput, % ShinobiTDTSlot ShinobiTDTSlot
		SetTimer, AutoClickerToggle, 1
		HyperSleep(220)
		SendInput, % ShinobiVulnereSlot
		SendInput, {g down}
		HyperSleep(60)
		SendInput, {g up}
		SendInput, % ShinobiTDTSlot
		HyperSleep(60)
		SendInput, % ShinobiLethalitySlot
		HyperSleep(260)
		SendInput, % ShinobiVulnereSlot
		SendInput, {g down}
		HyperSleep(80)
		SendInput, {g up}
		SendInput, % ShinobiVulnereSlot
		HyperSleep(40)
		SendInput, % ShinobiDaggerSlot
	}
	
	SetTimer, AutoClickerToggle, Off
}

FacelessMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	SendInput, % FacelessTDTSlot FacelessTDTSlot
	SetTimer, AutoClickerToggle, 1
	HyperSleep(260)
	SendInput, % FacelessVulnereSlot
	SendInput, {g down}
	HyperSleep(80)
	SendInput, {g up}
	SendInput, % FacelessTDTSlot
	HyperSleep(140)
	SendInput, % FacelessLethalitySlot
	HyperSleep(240)
	SendInput, % FacelessShadowFanSlot
	HyperSleep(80)
	SendInput, % FacelessVulnereSlot
	SendInput, {g down}
	HyperSleep(40)
	SendInput, {g up}
	HyperSleep(40)
	SendInput, % FacelessDaggerSlot
	
	SetTimer, AutoClickerToggle, Off
}

DSKMacro() {
	global
	
	SetKeyDelay, -1
	SetMouseDelay, -1
	SetBatchLines, -1
	
	SendInput, % DSKVulnereSlot DSKActionSurgeSlot
	SetTimer, AutoClickerToggle, 1
	AutoClicker(75)
	SendInput, % DSKSwordSlot
	AutoClicker(30)
	SendInput, % DSKDarkflameBurstSlot
	AutoClicker(40)
	SendInput, % DSKDarkChargedBlowSlot
	AutoClicker(40)
	SendInput, % DSKVulnereSlot
	SendInput, {g down}
	AutoClicker(50)
	SendInput, {g up}
	SendInput, % DSKSwordSlot
	AutoClicker(275)
	SendInput, % DSKActionSurgeSlot DSKActionSurgeSlot
	AutoClicker(150)
	SendInput, % DSKVulnereSlot
	SendInput, {g down}
	AutoClicker(50)
	SendInput, {g up}
	SendInput, % DSKFallenLightningSlot
	AutoClicker(25)
	SendInput, % DSKSwordSlot
	AutoClicker(500)
	
	SetTimer, AutoClickerToggle, Off
}


*$f7::
Reload
return


RemoveTT:
ToolTip
return
