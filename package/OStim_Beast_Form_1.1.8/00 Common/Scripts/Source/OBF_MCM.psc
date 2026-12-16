Scriptname OBF_MCM extends SKI_ConfigBase
{OStim Beast Form 1.1.5 MCM (1.1.5: Beast Blood page). One script for every core (the Growl-only werebear toggle shows only when the Growl core's plugin is loaded). That Guy (Coronerra).}

OBF_Main Property Main Auto

int oidKey
int oidGuardAll
int oidStopCombat
int oidRadius
int oidDebug
int oidLog
int oidBL
int oidHuge
int oidMesh
int oidShot
int oidStack
int oidRounds
int oidBearAsWolf
; 1.1.0
int oidGesture
int oidFights
int oidFeedHours
int oidFeedCap
int oidSizeOn
int oidSizeGlobal
int oidSizeWolf
int oidSizeBear
int oidSizeVamp
int oidSizeVar
int[] oidDuty
; 1.1.2
int oidDefer
int oidDeferDelay
; 1.1.3
int oidBearKeep
int oidBearHead
int oidBearAro
; 1.1.4
int oidCone
int oidPairing
int oidGestOrder
int oidGestKeys
; 1.1.5 Beast Blood
int oidCatch
int oidWolfCh
int oidVampCh
int oidPCatch
int oidProtect
int oidEssential
int oidCap
int oidBNotify
int oidForget
int oidReset      ; 1.1.5 maintenance
int oidUninstall
int oidHeat
int oidHeatCh
int oidHeatJoin
int oidEndless
int oidForms
int oidPower
int oidHeatNPC
int oidHeatBear
int oidHeatAsk

; Filled by the plugin (TWO edition). Growl edition leaves it empty and falls back to its own plugin name.
OCumBeastPie Property BeastPie Auto

OCumBeastPie Function BL()
	if !BeastPie && OBF_Log.Loaded("OStim_Beast_Form_Merged.esp")
		BeastPie = Game.GetFormFromFile(0x822, "OStim_Beast_Form_Merged.esp") As OCumBeastPie
	endif
	return BeastPie
EndFunction

GlobalVariable Function BearAsWolf()
	; Core C (Growl): MCM switch read by the werebear actor property perks
	if OBF_Log.Loaded("OStim_Beast_Form_Merged.esp")
		return Game.GetFormFromFile(0x839, "OStim_Beast_Form_Merged.esp") As GlobalVariable
	endif
	return None
EndFunction

int Function GetVersion()
	return 115 ; 1.1.5: new Beast Blood page; the bump makes SkyUI rebuild the page list on older saves
EndFunction

Event OnVersionUpdate(int newVersion)
	OnConfigInit()
EndEvent

Event OnConfigInit()
	ModName = "OStim Beast Form"
	Pages = new string[8]
	Pages[0] = "Settings"
	Pages[1] = "Key"
	Pages[2] = "Combat"
	Pages[3] = "Feeding"
	Pages[4] = "Size"
	Pages[5] = "Interop"
	Pages[6] = "Body"
	Pages[7] = "Beast Blood"
EndEvent

OBF_Main Function M()
	if !Main
		Main = (Self as Quest) as OBF_Main
	endif
	return Main
EndFunction

Event OnPageReset(string page)
	SetCursorFillMode(TOP_TO_BOTTOM)
	if page == "Key"
		PageKey()
	elseif page == "Combat"
		PageCombat()
	elseif page == "Feeding"
		PageFeeding()
	elseif page == "Size"
		PageSize()
	elseif page == "Interop"
		PageInterop()
	elseif page == "Body"
		PageBody()
	elseif page == "Beast Blood"
		PageBlood()
	else
		PageSettings()
	endif
EndEvent

Function PageSettings()
	oidBearAsWolf = -1
	AddHeaderOption("Beast form scenes")
	oidKey = AddKeyMapOption("Start scene hotkey", M().StartKey, OPTION_FLAG_WITH_UNMAP)
	oidRadius = AddSliderOption("Target reach", M().SearchRadius, "{0} units")
	oidCone = AddMenuOption("Aim cone", ConeText(M().TargetCone))
	oidStopCombat = AddToggleOption("Try StopCombat before starting", M().StopCombatOnStart)
	AddHeaderOption("Timer guard")
	oidEndless = AddToggleOption("Endless beast form (no timer)", OBF_Endless.On(), Flag(OBF_Log.HasPapyrusUtil()))
	oidGuardAll = AddToggleOption("Pause beast timer for ANY OStim scene", M().GuardAllScenes)
	oidDebug = AddToggleOption("Debug notifications", M().DebugMessages)
	oidLog = AddToggleOption("Write log file", OBF_Log.On())     ; 1.0.1
	AddHeaderOption("Transformations during your scene")
	oidDefer = AddToggleOption("Hold back transformations during a scene", OBF_Defer.Enabled())
	oidDeferDelay = AddSliderOption("Cast it again after the scene ends", OBF_Defer.DelaySeconds(), "{0} s")
	oidBearKeep = -1
	oidBearHead = -1
	oidBearAro = -1
	GlobalVariable g = BearAsWolf()
	if g || OBF_Detect.GrowlActive()
		AddHeaderOption("Werebears (Growl)")
		if g
			oidBearAsWolf = AddToggleOption("Werebears use werewolf scenes", g.GetValue() >= 1.0)
		endif
		; 1.1.3: with Growl you are the Werewolf race wearing the werebear skin
		oidBearKeep = AddToggleOption("Keep your werebear skin on in scenes", OBF_GrowlBear.KeepSkinOn())
		oidBearHead = AddToggleOption("Hide the werewolf head on a werebear", OBF_GrowlBear.HeadOn())
		oidBearAro = AddToggleOption("Werebear aroused body (not the werewolf's)", OBF_GrowlBear.ArousedOn())
	endif
	AddHeaderOption("Beast Pairing (power)")
	if OBF_Pairing.PowerSpell()
		oidPairing = AddToggleOption("Know the Beast Pairing power", OBF_Pairing.PlayerKnows())
	else
		oidPairing = AddTextOption("Know the Beast Pairing power", "plugin not found", OPTION_FLAG_DISABLED)
	endif
	AddHeaderOption("Beast climax (OCum)")
	OCumBeastPie b = BL()
	if b
		oidBL = AddToggleOption("Werewolf/VL cum on partner", b.BeastLoadEnabled)
		oidHuge = AddToggleOption("Big loads (werewolves & werebears)", b.HugeLoad)
		oidMesh = AddToggleOption("Tull/Liquid meshes", b.BeastMeshes)
		oidShot = AddToggleOption("Spurts on outside finishes", b.ExtraCumShot)
		oidStack = AddToggleOption("Stack cum across rounds", b.StackRounds)
		oidRounds = AddSliderOption("Max stacked rounds", b.MaxRounds as float, "{0}")
	endif
	AddHeaderOption("Maintenance")
	oidReset = AddTextOption("Reset Beast Form", "Reset")
	oidUninstall = AddTextOption("Prepare to uninstall", "Prepare")
EndFunction

string Function ConeText(float c)
	if c <= 30.0
		return "Narrow"
	elseif c >= 90.0
		return "Wide"
	endif
	return "Normal"
EndFunction

string Function OrderText(bool cycle)
	if cycle
		return "In order"
	endif
	return "Random"
EndFunction

string Function KeysText(bool wasd)
	if wasd
		return "W A S D"
	endif
	return "Arrow keys"
EndFunction

Function PageKey()
	AddHeaderOption("Gesture start key")
	oidGesture = AddToggleOption("Use the gesture start key", M().GestureKey)
	oidGestOrder = AddMenuOption("Scene order in a category", OrderText(M().GestureCycle))
	oidGestKeys = AddMenuOption("Direction keys", KeysText(M().GestureWASD))
	AddTextOption("Tap", "start a scene", OPTION_FLAG_DISABLED)
	AddTextOption("Hold + a direction key", "start from that category", OPTION_FLAG_DISABLED)
	AddTextOption("Double tap", "also bring the nearest follower", OPTION_FLAG_DISABLED)
	AddHeaderOption("Categories (" + KeysText(M().GestureWASD) + ")")
	int s = 1
	while s <= 4
		AddTextOption(OBF_Gesture.Label(s) + " [" + OBF_Gesture.KeyName(s, M().GestureWASD) + "]", OBF_Gesture.Actions(s), OPTION_FLAG_DISABLED)
		s += 1
	endwhile
	AddTextOption("Start key duty now", OBF_Detect.OwnerText("key"), OPTION_FLAG_DISABLED)
EndFunction

int Function Flag(bool on)
	if on
		return OPTION_FLAG_NONE
	endif
	return OPTION_FLAG_DISABLED
EndFunction

Function PageBlood()
	bool pu = OBF_Log.HasPapyrusUtil()
	if OBF_Blood.StepAside()
		AddTextOption("O'Deadly Beasts is installed", "it handles these", OPTION_FLAG_DISABLED)
	endif
	AddHeaderOption("Catching it")
	oidCatch = AddToggleOption("Partners can catch it", OBF_Blood.CatchOn(), Flag(pu))
	bool c = pu && OBF_Blood.CatchOn()
	oidWolfCh = AddSliderOption("Lycanthropy (werewolf, werebear)", OBF_Blood.WolfChance() as float, "{0}%", Flag(c))
	oidVampCh = AddSliderOption("Vampirism (Vampire Lord)", OBF_Blood.VampChance() as float, "{0}%", Flag(c))
	oidPCatch = AddToggleOption("You can catch it", OBF_Blood.PlayerCanCatch(), Flag(c))
	oidProtect = AddToggleOption("Protect followers and spouse", OBF_Blood.ProtectFollowers(), Flag(c))
	oidEssential = AddToggleOption("Essential NPCs can catch it", OBF_Blood.EssentialCanCatch(), Flag(c))
	oidCap = AddSliderOption("Most NPCs infected", OBF_Blood.Cap() as float, "{0}", Flag(c))
	oidBNotify = AddToggleOption("Show messages", OBF_Blood.Notify(), Flag(pu))
	int n = 0
	if pu
		n = StorageUtil.FormListCount(None, "OBF_BloodInfected")
	endif
	oidPower = AddToggleOption("Call the Blood power", OBF_Blood.PowerOn(), Flag(pu && !OBF_Blood.StepAside()))
	oidForms = AddToggleOption("They can change at will (SkyrimNet)", OBF_Blood.FormsOn(), Flag(pu && OBF_Blood.SNet() && !OBF_Blood.StepAside()))
	oidForget = AddTextOption("Infected so far: " + n, "Forget all", Flag(pu && n > 0))
	SetCursorPosition(1)
	AddHeaderOption("Bitch in Heat")
	oidHeat = AddToggleOption("Beasts may answer", OBF_Blood.HeatOn(), Flag(pu))
	bool h = pu && OBF_Blood.HeatOn()
	oidHeatCh = AddSliderOption("Chance others hear and come", OBF_Blood.HeatChance() as float, "{0}%", Flag(h))
	oidHeatJoin = AddSliderOption("How many join (0 = random 1-3)", OBF_Blood.HeatJoin() as float, "{0}", Flag(h))
	oidHeatNPC = AddToggleOption("Also NPC scenes near you", OBF_Blood.HeatNPCs(), Flag(h))
	oidHeatBear = AddToggleOption("Werebears answer too (Growl)", OBF_Blood.HeatBears(), Flag(h && OBF_Blood.BearsFitWolfScenes()))
	oidHeatAsk = AddToggleOption("Ask me first (start key)", OBF_Blood.HeatAsk(), Flag(h))
EndFunction

Function PageCombat()
	AddHeaderOption("Combat pause during your scene")
	oidFights = AddToggleOption("Also pause nearby fights", M().PauseNearbyFights)
	AddTextOption("Duty now", OBF_Detect.OwnerText("combat"), OPTION_FLAG_DISABLED)
	AddTextOption("Participants", "always: see Settings", OPTION_FLAG_DISABLED)
EndFunction

Function PageFeeding()
	AddHeaderOption("Climax feeds the beast timer")
	oidFeedHours = AddSliderOption("Hours added per climax (0 = off)", M().FeedHours, "{2} h")
	oidFeedCap = AddSliderOption("Never raise the remaining time above", M().FeedCapHours, "{2} h")
	AddTextOption("Timer duty now", OBF_Detect.OwnerText("timer"), OPTION_FLAG_DISABLED)
EndFunction

string[] Function SizeOptions(bool withGlobal)
	int n = OBF_Size.Count()
	int off = 0
	if withGlobal
		off = 1
	endif
	string[] o = PapyrusUtil.StringArray(n + off)
	if withGlobal
		o[0] = "Use the global size"
	endif
	int i = 0
	while i < n
		o[i + off] = OBF_Size.Label(i)
		i += 1
	endwhile
	return o
EndFunction

string Function SizeText(int idx)
	if idx < 0
		return "Use the global size"
	endif
	return OBF_Size.Label(idx)
EndFunction

Function PageSize()
	AddHeaderOption("Anatomy size (visual only)")
	oidSizeOn = AddToggleOption("Use the size menu", M().SizeEnabled)
	oidSizeGlobal = AddMenuOption("Global size", SizeText(M().SizeGlobal))
	oidSizeWolf = AddMenuOption("Werewolves", SizeText(M().SizeWolf))
	oidSizeBear = AddMenuOption("Werebears", SizeText(M().SizeBear))
	oidSizeVamp = AddMenuOption("Vampire lords", SizeText(M().SizeVamp))
	string[] v = new string[3]
	v[0] = "None"
	v[1] = "Small"
	v[2] = "Large"
	oidSizeVar = AddMenuOption("Random variation", v[M().SizeVariation])
	AddTextOption("Size duty now", OBF_Detect.OwnerText("size"), OPTION_FLAG_DISABLED)
	AddTextOption("NiOverride (RaceMenu)", OBF_Log.YesNo(OBF_Detect.NiOverrideReady()), OPTION_FLAG_DISABLED)
EndFunction

Function PageInterop()
	oidDuty = new int[6]
	AddHeaderOption("Other mods")
	AddTextOption("Claims from other mods", OBF_Detect.ClaimMask() as string, OPTION_FLAG_DISABLED)
	AddHeaderOption("Who does what (Auto / Always ours / Never ours)")
	int i = 0
	while i < 6
		string d = OBF_Detect.DutyName(i)
		oidDuty[i] = AddMenuOption(DutyTitle(d) + " (" + OBF_Detect.OwnerText(d) + ")", OBF_Detect.ModeText(OBF_Detect.ModeOf(d)))
		i += 1
	endwhile
EndFunction

string Function DutyTitle(string d)
	if d == "key"
		return "Start key"
	elseif d == "timer"
		return "Beast timer"
	elseif d == "load"
		return "Beast cum load"
	elseif d == "size"
		return "Size menu"
	elseif d == "prompt"
		return "SkyrimNet state"
	endif
	return "Combat pause"
EndFunction

Function PageBody()
	AddHeaderOption("Female body and bones (read only)")
	AddTextOption("Last check", OBF_BodyCheck.Summary(), OPTION_FLAG_DISABLED)
	AddTextOption("Bodies come from", "the stock paths (your body mod, TWO, Growl or vanilla)", OPTION_FLAG_DISABLED)
	AddTextOption("Beast Form ships", "no body meshes", OPTION_FLAG_DISABLED)
EndFunction

Event OnOptionKeyMapChange(int option, int keyCode, string conflictControl, string conflictName)
	if option == oidKey
		if conflictControl != ""
			if !ShowMessage("This key is already used by " + conflictControl + " (" + conflictName + "). Use it anyway?", true, "Yes", "No")
				return
			endif
		endif
		M().SetStartKey(keyCode)
		SetKeyMapOptionValue(oidKey, keyCode)
	endif
EndEvent

Event OnOptionDefault(int option)
	if option == oidKey
		M().SetStartKey(200) ; 1.0.4: the default is Up Arrow (use the unmap button to unbind)
		SetKeyMapOptionValue(oidKey, 200)
	endif
EndEvent

Event OnOptionSelect(int option)
	if option == oidReset
		if ShowMessage("Reset Beast Form? Aroused bodies come off, the beast timer runs again, a Heat pack goes home, and keys and events are set up again as on a fresh load. Your settings and infected NPCs are kept.", true, "Reset", "Cancel")
			OBF_Reset.Run(M(), false)
		endif
		return
	elseif option == oidUninstall
		if ShowMessage("Prepare to uninstall Beast Form? Everything it changed is put back: infected NPCs change back and are forgotten, its powers are removed, endless beast form is turned off. Then save, exit and remove the mod.", true, "Prepare", "Cancel")
			OBF_Reset.Run(M(), true)
			ForcePageReset()
		endif
		return
	endif
	if option == oidEndless
		OBF_Endless.SetOn(M() as Quest, !OBF_Endless.On())
		SetToggleOptionValue(option, OBF_Endless.On())
		return
	endif
	if option == oidPower
		OBF_Blood.SetI("Power", (!OBF_Blood.PowerOn()) as int)
		OBF_Blood.PowerSync()
		SetToggleOptionValue(option, OBF_Blood.PowerOn())
		return
	endif
	if option == oidForms
		OBF_Blood.SetI("Forms", (!OBF_Blood.FormsOn()) as int)
		OBF_Blood.SyncForms()
		SetToggleOptionValue(option, OBF_Blood.FormsOn())
		return
	endif
	if option == oidHeatNPC
		OBF_Blood.SetI("HeatNPCs", (!OBF_Blood.HeatNPCs()) as int)
		SetToggleOptionValue(option, OBF_Blood.HeatNPCs())
		return
	elseif option == oidHeatBear
		OBF_Blood.SetI("HeatBears", (!OBF_Blood.HeatBears()) as int)
		SetToggleOptionValue(option, OBF_Blood.HeatBears())
		return
	elseif option == oidHeatAsk
		OBF_Blood.SetI("HeatAsk", (!OBF_Blood.HeatAsk()) as int)
		SetToggleOptionValue(option, OBF_Blood.HeatAsk())
		return
	endif
	if option == oidCatch || option == oidPCatch || option == oidProtect || option == oidEssential || option == oidBNotify || option == oidHeat || option == oidForget
		BloodSelect(option)
		return
	endif
	if option == oidLog
		OBF_Log.SetOn(!OBF_Log.On())
		if OBF_Log.On()
			M().LogStartup()
		endif
		SetToggleOptionValue(option, OBF_Log.On())
	elseif option == oidGuardAll
		M().GuardAllScenes = !M().GuardAllScenes
		SetToggleOptionValue(option, M().GuardAllScenes)
	elseif option == oidStopCombat
		M().StopCombatOnStart = !M().StopCombatOnStart
		SetToggleOptionValue(option, M().StopCombatOnStart)
	elseif option == oidDebug
		M().DebugMessages = !M().DebugMessages
		SetToggleOptionValue(option, M().DebugMessages)
	elseif option == oidDefer
		OBF_Defer.SetEnabled(!OBF_Defer.Enabled())
		SetToggleOptionValue(option, OBF_Defer.Enabled())
	elseif option == oidBearKeep
		OBF_GrowlBear.SetKeepSkin(!OBF_GrowlBear.KeepSkinOn())
		SetToggleOptionValue(option, OBF_GrowlBear.KeepSkinOn())
	elseif option == oidBearHead
		OBF_GrowlBear.SetHead(!OBF_GrowlBear.HeadOn())
		SetToggleOptionValue(option, OBF_GrowlBear.HeadOn())
	elseif option == oidBearAro
		OBF_GrowlBear.SetAroused(!OBF_GrowlBear.ArousedOn())
		SetToggleOptionValue(option, OBF_GrowlBear.ArousedOn())
		ShowMessage("Takes effect at the next scene (or the next game load).", false, "OK", "OK")
	elseif option == oidGesture
		M().GestureKey = !M().GestureKey
		SetToggleOptionValue(option, M().GestureKey)
	elseif option == oidPairing
		bool know = OBF_Pairing.SetPlayerKnows(!OBF_Pairing.PlayerKnows())
		SetToggleOptionValue(option, know)
	elseif option == oidFights
		M().PauseNearbyFights = !M().PauseNearbyFights
		SetToggleOptionValue(option, M().PauseNearbyFights)
	elseif option == oidSizeOn
		M().SizeEnabled = !M().SizeEnabled
		if !M().SizeEnabled
			OBF_Size.RestoreAll()
		endif
		SetToggleOptionValue(option, M().SizeEnabled)
	elseif option == oidBearAsWolf
		GlobalVariable g = BearAsWolf()
		if g
			if g.GetValue() >= 1.0
				g.SetValue(0.0)
			else
				g.SetValue(1.0)
			endif
			SetToggleOptionValue(option, g.GetValue() >= 1.0)
		endif
	elseif option == oidBL
		BL().BeastLoadEnabled = !BL().BeastLoadEnabled
		SetToggleOptionValue(option, BL().BeastLoadEnabled)
	elseif option == oidHuge
		BL().HugeLoad = !BL().HugeLoad
		SetToggleOptionValue(option, BL().HugeLoad)
	elseif option == oidMesh
		BL().BeastMeshes = !BL().BeastMeshes
		SetToggleOptionValue(option, BL().BeastMeshes)
	elseif option == oidShot
		BL().ExtraCumShot = !BL().ExtraCumShot
		SetToggleOptionValue(option, BL().ExtraCumShot)
	elseif option == oidStack
		BL().StackRounds = !BL().StackRounds
		SetToggleOptionValue(option, BL().StackRounds)
	endif
EndEvent

Event OnOptionMenuOpen(int option)
	if option == oidSizeGlobal
		SetMenuDialogOptions(SizeOptions(false))
		SetMenuDialogStartIndex(M().SizeGlobal)
		SetMenuDialogDefaultIndex(2)
	elseif option == oidSizeWolf
		SetMenuDialogOptions(SizeOptions(true))
		SetMenuDialogStartIndex(M().SizeWolf + 1)
		SetMenuDialogDefaultIndex(0)
	elseif option == oidSizeBear
		SetMenuDialogOptions(SizeOptions(true))
		SetMenuDialogStartIndex(M().SizeBear + 1)
		SetMenuDialogDefaultIndex(0)
	elseif option == oidSizeVamp
		SetMenuDialogOptions(SizeOptions(true))
		SetMenuDialogStartIndex(M().SizeVamp + 1)
		SetMenuDialogDefaultIndex(0)
	elseif option == oidSizeVar
		string[] v = new string[3]
		v[0] = "None"
		v[1] = "Small"
		v[2] = "Large"
		SetMenuDialogOptions(v)
		SetMenuDialogStartIndex(M().SizeVariation)
		SetMenuDialogDefaultIndex(0)
	elseif option == oidCone
		string[] c = new string[3]
		c[0] = "Narrow"
		c[1] = "Normal"
		c[2] = "Wide"
		SetMenuDialogOptions(c)
		int ci = 1
		if M().TargetCone <= 30.0
			ci = 0
		elseif M().TargetCone >= 90.0
			ci = 2
		endif
		SetMenuDialogStartIndex(ci)
		SetMenuDialogDefaultIndex(1)
	elseif option == oidGestOrder
		string[] o = new string[2]
		o[0] = "In order"
		o[1] = "Random"
		SetMenuDialogOptions(o)
		int oi = 0
		if !M().GestureCycle
			oi = 1
		endif
		SetMenuDialogStartIndex(oi)
		SetMenuDialogDefaultIndex(0)
	elseif option == oidGestKeys
		string[] k = new string[2]
		k[0] = "Arrow keys"
		k[1] = "W A S D"
		SetMenuDialogOptions(k)
		int ki = 0
		if M().GestureWASD
			ki = 1
		endif
		SetMenuDialogStartIndex(ki)
		SetMenuDialogDefaultIndex(0)
	else
		int i = DutyOfOption(option)
		if i >= 0
			string[] m = new string[3]
			m[0] = "Auto"
			m[1] = "Always ours"
			m[2] = "Never ours"
			SetMenuDialogOptions(m)
			SetMenuDialogStartIndex(OBF_Detect.ModeOf(OBF_Detect.DutyName(i)))
			SetMenuDialogDefaultIndex(0)
		endif
	endif
EndEvent

int Function DutyOfOption(int option)
	int i = 0
	while i < 6
		if oidDuty && oidDuty[i] == option
			return i
		endif
		i += 1
	endwhile
	return -1
EndFunction

Event OnOptionMenuAccept(int option, int index)
	if index < 0
		return
	endif
	if option == oidSizeGlobal
		M().SizeGlobal = index
		SetMenuOptionValue(option, SizeText(index))
	elseif option == oidSizeWolf
		M().SizeWolf = index - 1
		SetMenuOptionValue(option, SizeText(index - 1))
	elseif option == oidSizeBear
		M().SizeBear = index - 1
		SetMenuOptionValue(option, SizeText(index - 1))
	elseif option == oidSizeVamp
		M().SizeVamp = index - 1
		SetMenuOptionValue(option, SizeText(index - 1))
	elseif option == oidSizeVar
		M().SizeVariation = index
		string[] v = new string[3]
		v[0] = "None"
		v[1] = "Small"
		v[2] = "Large"
		SetMenuOptionValue(option, v[index])
	elseif option == oidCone
		float c = 60.0
		if index == 0
			c = 30.0
		elseif index == 2
			c = 90.0
		endif
		M().TargetCone = c
		SetMenuOptionValue(option, ConeText(c))
	elseif option == oidGestOrder
		M().GestureCycle = (index == 0)
		SetMenuOptionValue(option, OrderText(M().GestureCycle))
	elseif option == oidGestKeys
		M().GestureWASD = (index == 1)
		SetMenuOptionValue(option, KeysText(M().GestureWASD))
		ForcePageReset()
	else
		int i = DutyOfOption(option)
		if i >= 0
			string d = OBF_Detect.DutyName(i)
			OBF_Detect.SetMode(d, index)
			SetMenuOptionValue(option, OBF_Detect.ModeText(index))
			if i == 0
				M().RegisterKeys()
			endif
			ForcePageReset()
		endif
	endif
EndEvent

Function BloodSelect(int option)
	if option == oidCatch
		OBF_Blood.SetI("CatchOn", (!OBF_Blood.CatchOn()) as int)
	elseif option == oidPCatch
		OBF_Blood.SetI("PlayerCatch", (!OBF_Blood.PlayerCanCatch()) as int)
	elseif option == oidProtect
		OBF_Blood.SetI("Protect", (!OBF_Blood.ProtectFollowers()) as int)
	elseif option == oidEssential
		OBF_Blood.SetI("EssentialCatch", (!OBF_Blood.EssentialCanCatch()) as int)
	elseif option == oidBNotify
		OBF_Blood.SetI("Notify", (!OBF_Blood.Notify()) as int)
	elseif option == oidHeat
		OBF_Blood.SetI("HeatOn", (!OBF_Blood.HeatOn()) as int)
	elseif option == oidForget
		if ShowMessage("Forget everyone Beast Form infected? They keep what they became; only the count starts over.", true, "Forget", "Cancel")
			OBF_Blood.ForgetAll()
		endif
	endif
	ForcePageReset()
EndFunction

Function BloodSlider(int option, float start, float def, float lo, float hi)
	SetSliderDialogStartValue(start)
	SetSliderDialogDefaultValue(def)
	SetSliderDialogRange(lo, hi)
	SetSliderDialogInterval(1.0)
EndFunction

Event OnOptionSliderOpen(int option)
	if option == oidWolfCh
		BloodSlider(option, OBF_Blood.WolfChance() as float, 10.0, 0.0, 100.0)
	elseif option == oidVampCh
		BloodSlider(option, OBF_Blood.VampChance() as float, 10.0, 0.0, 100.0)
	elseif option == oidCap
		BloodSlider(option, OBF_Blood.Cap() as float, 10.0, 1.0, 100.0)
	elseif option == oidHeatCh
		BloodSlider(option, OBF_Blood.HeatChance() as float, 15.0, 0.0, 100.0)
	elseif option == oidHeatJoin
		BloodSlider(option, OBF_Blood.HeatJoin() as float, 0.0, 0.0, 3.0)
	endif
	if option == oidRounds
		SetSliderDialogStartValue(BL().MaxRounds as float)
		SetSliderDialogDefaultValue(5.0)
		SetSliderDialogRange(1.0, 10.0)
		SetSliderDialogInterval(1.0)
	elseif option == oidRadius
		SetSliderDialogStartValue(M().SearchRadius)
		SetSliderDialogDefaultValue(200.0)
		SetSliderDialogRange(100.0, 3000.0)
		SetSliderDialogInterval(50.0)
	elseif option == oidFeedHours
		SetSliderDialogStartValue(M().FeedHours)
		SetSliderDialogDefaultValue(0.25)
		SetSliderDialogRange(0.0, 2.0)
		SetSliderDialogInterval(0.05)
	elseif option == oidFeedCap
		SetSliderDialogStartValue(M().FeedCapHours)
		SetSliderDialogDefaultValue(2.0)
		SetSliderDialogRange(0.25, 6.0)
		SetSliderDialogInterval(0.25)
	elseif option == oidDeferDelay
		SetSliderDialogStartValue(OBF_Defer.DelaySeconds())
		SetSliderDialogDefaultValue(4.0)
		SetSliderDialogRange(1.0, 30.0)
		SetSliderDialogInterval(1.0)
	endif
EndEvent

Event OnOptionSliderAccept(int option, float value)
	if option == oidWolfCh
		OBF_Blood.SetI("WolfChance", value as int)
		SetSliderOptionValue(option, value, "{0}%")
	elseif option == oidVampCh
		OBF_Blood.SetI("VampChance", value as int)
		SetSliderOptionValue(option, value, "{0}%")
	elseif option == oidCap
		OBF_Blood.SetI("Cap", value as int)
		SetSliderOptionValue(option, value, "{0}")
	elseif option == oidHeatCh
		OBF_Blood.SetI("HeatChance", value as int)
		SetSliderOptionValue(option, value, "{0}%")
	elseif option == oidHeatJoin
		OBF_Blood.SetI("HeatJoin", value as int)
		SetSliderOptionValue(option, value, "{0}")
	endif
	if option == oidRounds
		BL().MaxRounds = value as int
		SetSliderOptionValue(option, value, "{0}")
	elseif option == oidRadius
		M().SearchRadius = value
		SetSliderOptionValue(option, value, "{0} units")
	elseif option == oidFeedHours
		M().FeedHours = value
		SetSliderOptionValue(option, value, "{2} h")
	elseif option == oidFeedCap
		M().FeedCapHours = value
		SetSliderOptionValue(option, value, "{2} h")
	elseif option == oidDeferDelay
		OBF_Defer.SetDelaySeconds(value)
		SetSliderOptionValue(option, value, "{0} s")
	endif
EndEvent

Event OnOptionHighlight(int option)
	if option == oidReset
		SetInfoText("Use after updating Beast Form, or when something is stuck (an aroused body left on, the beast timer paused, a Heat pack that stayed). Puts those back and sets keys and events up again, as on a fresh game load. Keeps your settings and infected NPCs. Not during a scene.")
		return
	elseif option == oidUninstall
		SetInfoText("Before removing Beast Form: puts back everything it changed (aroused bodies, the beast timer, the werewolf head, Heat packs), changes infected NPCs back and forgets them, removes the Call the Blood and Beast Pairing powers, turns endless beast form off. Then save, exit and remove the mod. Not during a scene.")
		return
	endif
	if option == oidPower
		SetInfoText("ON by default, no SkyrimNet needed. While anyone who caught it from Beast Blood is alive, you have the power Call the Blood: aim at one of them and cast it to change them into their beast form, or back. With no one aimed at, the nearest one changes. When no one infected is left, the power goes away.")
		return
	endif
	if option == oidForms
		SetInfoText("ON by default, needs SkyrimNet. NPCs who caught it (werewolf, werebear or vampire) can change into their beast form and back: ask them, or they do it on their own when it truly fits (a fight, a hunt). They stay changed until they change back. NPCs O'Deadly Beasts turned are taken over when it is no longer installed.")
		return
	endif
	if option == oidEndless
		SetInfoText("OFF by default. Werewolves and werebears: your beast form never runs out, so you stay a beast until you choose. To change back, hold the beast-form ability key (the shout key: your howl or roar) for 1.5 seconds; a tap still howls. Not during a scene or the Companions' rampage. Turning this off while transformed leaves about 2 game hours. Vampire Lords have no timer and change back with their own power.")
		return
	endif
	if option == oidCatch
		SetInfoText("OFF by default. After a scene with a werewolf, werebear or Vampire Lord, each adult partner who is not a beast may catch lycanthropy or vampirism. NPCs become a werewolf, werebear or vampire (the game's own factions; SkyrimNet is told who gave it to them). Never children, essential NPCs, creatures or anyone dead. Needs PapyrusUtil.")
		return
	elseif option == oidWolfCh
		SetInfoText("Chance per partner, per scene, to catch lycanthropy from a werewolf or werebear. Default 10%.")
		return
	elseif option == oidVampCh
		SetInfoText("Chance per partner, per scene, to catch vampirism from a Vampire Lord. Default 10%.")
		return
	elseif option == oidPCatch
		SetInfoText("OFF by default. You can catch it too: from a werewolf or werebear you get the Beast Form power (you are a werewolf); from a Vampire Lord you get Sanguinare Vampiris, the game's own disease (you turn in about three days; a Cure Disease potion stops it). Nothing happens if you already have either.")
		return
	elseif option == oidProtect
		SetInfoText("ON by default: your current followers and your spouse never catch it.")
		return
	elseif option == oidEssential
		SetInfoText("OFF by default. Essential NPCs (most followers, spouses and quest NPCs) can catch it too. At your own risk: a quest NPC who turns may break a quest. Children never catch it. For a follower or spouse, also turn off Protect followers and spouse.")
		return
	elseif option == oidCap
		SetInfoText("The most NPCs Beast Form infects in this playthrough. Default 10. 'Forget all' starts the count over.")
		return
	elseif option == oidBNotify
		SetInfoText("Corner messages when someone catches it or beasts answer. The log always records it.")
		return
	elseif option == oidForget
		SetInfoText("Forget everyone Beast Form infected so far. They stay what they became; only Beast Form's list and count start over.")
		return
	elseif option == oidHeat
		SetInfoText("OFF by default. During a two-person scene in the wilds (outdoors, not in a city, town or settlement) between a male werewolf, werebear or Vampire Lord and a human, the sounds and the scent carry. Other friendly beasts may hear it, come out of the wilds, walk up and join: the scene becomes one group scene (Billyy's 3, 4 and 5 person scenes). They are calm, never fight, and leave when the group scene ends.")
		return
	elseif option == oidHeatCh
		SetInfoText("Chance, per scene, that other beasts hear it and come. Default 15%.")
		return
	elseif option == oidHeatNPC
		SetInfoText("ON by default: also NPC beast scenes within about 60 meters of you, not only your own.")
		return
	elseif option == oidHeatBear
		SetInfoText("ON by default (Growl core with 'Werebears use werewolf scenes' on): werebears can answer a werewolf or werebear scene too, mixed with werewolves. Without Growl only the beast's own kind comes.")
		return
	elseif option == oidHeatAsk
		SetInfoText("OFF by default. In your own scenes, the howls come first and the beasts wait for your OK: press the start key within 15 seconds to let them come. NPC scenes never ask.")
		return
	elseif option == oidHeatJoin
		SetInfoText("How many more beasts join: 1, 2 or 3, or 0 for random. If no installed scene fits that many, they leave again.")
		return
	endif
	if option == oidLog
		SetInfoText("ON (default): OStim Beast Form writes its own log, Data/SKSE/Plugins/OStimBeastForm.log (MO2: overwrite/SKSE/Plugins). Each game load: version, core, what was found, race and scene checks; then beast scenes, climaxes and loads, beast-form changes. Attach it to bug reports. Needs PapyrusUtil.")
	elseif option == oidKey
		SetInfoText("In werewolf, werebear or Vampire Lord form, out of combat: aim at an adult NPC and press this to start an OStim scene. Aim at someone in the same beast form (werewolf or werebear with werewolf or werebear, Vampire Lord with Vampire Lord) for a beast couple scene (needs a pack with couple scenes). It also answers a Bitch in Heat call (Beast Blood page). Default: Up Arrow (new games; an existing save keeps the key it had). It can share a key with OStim's own hotkey. Remap or unbind it here.")
	elseif option == oidGuardAll
		SetInfoText("Also pause the beast-form timer when a scene is started some other way (OStim key, OStimNet/SkyrimNet) while you're a werewolf. Hotkey scenes are always guarded.")
	elseif option == oidStopCombat
		SetInfoText("If you're flagged in combat (common in beast form), try to clear it first. Scenes still refuse if combat continues.")
	elseif option == oidDefer
		SetInfoText("ON (default): a werewolf transformation that starts while you are in an OStim scene (for example Growl's night or dream transformation) is held back and cast again a few seconds after the scene ends. With Growl this is a clean block. Without Growl it cannot be blocked, so the scene is ended instead. Off: Beast Form does nothing and the game does what it did before.")
	elseif option == oidDeferDelay
		SetInfoText("Seconds to wait after your scene ends before a held-back transformation is cast again.")
	elseif option == oidBL
		SetInfoText("When a male werewolf, werebear or Vampire Lord climaxes, add the cum OCum skips for creature scenes (footjobs, handjobs, outside finishes, vaginal/anal overlays). Uses OCum's own textures and cleanup timer.")
	elseif option == oidHuge
		SetInfoText("Werewolves and werebears only: heaviest textures on chest, belly, butt and legs, full Tull/Liquid set, and the beast never runs dry. Vaginal and anal finishes stay inside and never reach the face. Vampire Lords get a normal load.")
	elseif option == oidMesh
		SetInfoText("Wear Tull Animated Creampie / Liquid Pack meshes for as long as OCum's cum textures last, even if OCum's own meshes are off.")
	elseif option == oidStack
		SetInfoText("If the scene keeps going after he cums, every climax adds more: heavier layers on each area and more Tull/Liquid meshes, up to the max rounds. Cleared together by OCum's timer or a bath.")
	elseif option == oidRounds
		SetInfoText("How many climaxes keep adding coverage. After this it stays at full.")
	elseif option == oidShot
		SetInfoText("Play OCum's cum-shot spurts on footjob, handjob and outside finishes, which OCum skips when a creature scene is tagged as sex.")
	elseif option == oidRadius
		SetInfoText("How far the start key and the Beast Pairing power look for someone in front of you when nothing is under your crosshair. Someone under the crosshair is always used. Default 200 units (about 3 meters); up to 3000.")
	elseif option == oidCone
		SetInfoText("How wide the search in front of you is when nothing is under your crosshair. Narrow: 30 degrees to each side. Normal (default): 60. Wide: 90, everything in front of you.")
	elseif option == oidPairing
		SetInfoText("Adds or removes the Beast Pairing lesser power (Powers menu, cast it with the shout key). Cast it on one adult person, then on someone in beast form (werewolf, werebear or Vampire Lord), in either order. The two start an OStim scene with each other while you watch. Cast it on your current pick again to clear it. Never children, animals or other creatures, and never anyone dead, hostile, fighting or already in a scene.")
	elseif option == oidGestOrder
		SetInfoText("In order (default): each press in a category starts the next fitting scene by name and wraps around after the last, so you see every scene. Random: OStim picks one at random and avoids the one you just played.")
	elseif option == oidGestKeys
		SetInfoText("Which keys pick the category while you hold the start key: the arrow keys (default) or W A S D. They are only listened to while the start key is held, and your movement is never disabled, so W A S D still moves you while you hold it.")
	elseif option == oidBearAsWolf
		SetInfoText("Werebears count as werewolves in OStim, so every werewolf scene can play on them (same skeleton and animations; bigger body, so expect some clipping). Off: werebears are their own 'Werebear' actor type, for packs that add werebear scenes (none exist yet).")
	elseif option == oidBearKeep
		SetInfoText("ON (default): with Growl you are the Werewolf race and the werebear body is a worn skin, which OStim would take off at the start of every scene. This marks that skin 'do not undress' (OStimNoStrip) for OStim. Safe next to a KID ini that already does it. Off: OStim strips it like any armor.")
	elseif option == oidBearHead
		SetInfoText("ON (default): while you wear the werebear skin, the werewolf head, teeth and eyes are hidden, so only the werebear body's own head shows (Growl makes a werebear from the Werewolf race, which has Beast Form's werewolf head). Needs powerofthree's Papyrus Extender.")
	elseif option == oidBearAro
		SetInfoText("ON (default): the aroused werebear body is used for a Growl werebear in scenes, not the werewolf's. Male only. Needs the werebear aroused mesh as a loose file.")
	elseif option == oidGesture
		SetInfoText("Off by default. On: tap the start key to start a scene, hold it and press a direction key (arrow keys or W A S D, see below) to start from that category, double tap to also bring the nearest follower. Use a start key that is not one of the direction keys. Adults only; the same checks apply. Movement controls are never disabled.")
	elseif option == oidFights
		SetInfoText("While your scene runs, other fighters who are attacking the people in it stand down, then resume when it ends (only if they and their target are still alive and loaded). Off by default. Skipped when another mod has claimed this duty (Interop page).")
	elseif option == oidFeedHours
		SetInfoText("Each climax in your scene adds this much to your remaining beast-form time while the timer is paused. 0 turns it off.")
	elseif option == oidFeedCap
		SetInfoText("Feeding stops adding once the remaining time reaches this many hours. It never shortens time you already have.")
	elseif option == oidSizeOn
		SetInfoText("Off by default. Scales the male beast's genital bones while a scene runs and puts them back when it ends. Visual size only: PPA has no Papyrus hook to tell it the size, and whether its experimental mesh measuring follows the scaled bones is not tested in game (see the README). Needs RaceMenu's NiOverride. Skipped when another system owns the size duty.")
	elseif option == oidSizeGlobal
		SetInfoText("Size used for every male werewolf, werebear and vampire lord unless a kind below says otherwise. M is the normal size. Steps come from sizes.json.")
	elseif option == oidSizeWolf || option == oidSizeBear || option == oidSizeVamp
		SetInfoText("Size for this kind only. 'Use the global size' follows the global step.")
	elseif option == oidSizeVar
		SetInfoText("A small fixed offset per actor, the same every time for the same actor in this save. Nothing is stored per actor.")
	else
		int i = DutyOfOption(option)
		if i >= 0
			SetInfoText("Auto: Beast Form does this unless another mod claims it. Always ours: Beast Form does it anyway. Never ours: Beast Form does not do it.")
		endif
	endif
EndEvent
