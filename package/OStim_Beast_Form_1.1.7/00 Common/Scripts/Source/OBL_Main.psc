Scriptname OBL_Main extends Quest
{OStim Beast Lite - optional male-only aroused body swap for werewolves, vampire lords and (Growl core) werebears. 1.1.3: a Growl werebear (Werewolf race + werebear skin) gets the werebear aroused body.
Event-driven: ostim_thread_start / ostim_thread_scenechanged (1.1.5: put back after a late undress) / ostim_thread_end / player load. No polling.
MiscUtil.FileExists is a real PapyrusUtil SE API (verified against Papyrus Index).}

Armor Property OBL_WerewolfAddon Auto
Armor Property OBL_VampireLordAroused Auto
Race Property WerewolfBeastRace Auto
Race Property DLC1VampireBeastRace Auto
GlobalVariable Property OBL_SwapEnabled Auto

; Paths relative to Skyrim root (where SkyrimSE.exe lives), as required by MiscUtil.FileExists.
String Property WerewolfMesh = "Data/Meshes/actors/werewolfbeast/character assets/CreatureFramework/CanineRedHard.nif" Auto
String Property VampireLordMesh = "Data/Meshes/BeastForm/vampirelord/vampirelordHard.nif" Auto

Actor[] Swapped
Armor[] SwappedItem
Armor[] PriorSkin ; what to put back for whole-skin (vampire lord) swaps; None for addon-only
Bool HaveWerewolfMesh
Bool HaveVampireMesh
; 1.0 (Growl core only): werebear aroused skin
Armor WerebearAroused
Race WerebearBeastRace
String WerebearMesh = "Data/Meshes/BeastForm/werebear/werebearHard_smp.nif"
Bool HaveWerebearMesh
; 1.1.3 (plain script variables, not properties: an old save reads them as false / 0, and Setup sets them on every load)
; 1.1.3 AIO: the werebear that just got the aroused body; one log line ~2 s later says whether it is still worn (one single update, no polling)
Actor checkBear
; 1.1.5: real time of the last equip per slot: the scene-change check leaves a fresh equip alone (a second equip replaced the cock
; mesh right after scene start, and PPA lost it)
float[] EquipTime

Event OnInit()
	Setup()
EndEvent

Function Setup()
	if Swapped.Length == 0
		Swapped = new Actor[16]
		SwappedItem = new Armor[16]
		PriorSkin = new Armor[16]
	endif
	if EquipTime.Length == 0
		EquipTime = new float[16]
	endif
	RestoreAll()
	UnregisterForAllModEvents()
	UnregisterForUpdate()
	if OBL_SwapEnabled.GetValue() < 1
		OBF_Log.Line("OBF Lite", "setup: aroused body swap is off in the MCM")
		return
	endif
	; 0.7: the werewolf aroused mesh is whatever OBL_WerewolfAddonAA points at in the loaded plugin
	; (GT Softbody or TWO's own hard canine, picked in the installer). Read it from the record so
	; saves that stored an older WerewolfMesh value keep working after the softbody choice changes.
	WerewolfMesh = AddonMeshPath(OBL_WerewolfAddon, WerewolfMesh)
	; 1.1.5: the vampire lord path is read from the record too (older saves stored a path of another mod)
	VampireLordMesh = AddonMeshPath(OBL_VampireLordAroused, "Data/Meshes/BeastForm/vampirelord/vampirelordHard.nif")
	; FileExists only sees loose files, not BSA contents. Missing mesh = skip that swap.
	HaveWerewolfMesh = MiscUtil.FileExists(WerewolfMesh)
	HaveVampireMesh = MiscUtil.FileExists(VampireLordMesh)
	HaveWerebearMesh = false
	WerebearAroused = None
	if Game.GetModByName("OStim_Beast_Form_Merged.esp") != 255
		WerebearAroused = Game.GetFormFromFile(0x83E, "OStim_Beast_Form_Merged.esp") as Armor
		WerebearBeastRace = Game.GetFormFromFile(0x0001E17B, "Dragonborn.esm") as Race
		if WerebearAroused && WerebearBeastRace
			WerebearMesh = AddonMeshPath(WerebearAroused, WerebearMesh)
			HaveWerebearMesh = MiscUtil.FileExists(WerebearMesh)
		endif
	endif
	OBF_Log.Line("OBF Lite", "setup: aroused body swap on | werewolf mesh " + OBF_Log.YesNo(HaveWerewolfMesh) + " (" + WerewolfMesh + ") | vampire lord mesh " + OBF_Log.YesNo(HaveVampireMesh) + " (" + VampireLordMesh + ") | werebear mesh " + OBF_Log.YesNo(HaveWerebearMesh) + " (loose files only; a missing mesh skips that swap)")
	if HaveWerewolfMesh || HaveVampireMesh || HaveWerebearMesh
		RegisterForModEvent("ostim_thread_start", "OnThreadStart")
		RegisterForModEvent("ostim_thread_end", "OnThreadEnd")
		RegisterForModEvent("ostim_thread_scenechanged", "OnSceneChanged")   ; 1.1.5: put it back if an undress took it off
	endif
EndFunction

Event OnUpdate()
	if checkBear
		Actor cb = checkBear
		checkBear = None
		Keyword nkw = OBF_GrowlBear.NoStripKeyword()
		bool hasKw = nkw && WerebearAroused && WerebearAroused.HasKeyword(nkw)
		OBF_Log.Line("OBF Lite", "werebear aroused check (~2 s after equip): " + OBF_Log.Who(cb) + " still wears it " + OBF_Log.YesNo(cb.IsEquipped(WerebearAroused)) + " | OStimNoStrip on it " + OBF_Log.YesNo(hasKw) + " | in scene " + OBF_Log.YesNo(OActor.IsInOStim(cb)))
	endif
EndEvent

; Path of the item's first armor addon (male, third person), as "Data/Meshes/...". Fallback if none.
String Function AddonMeshPath(Armor item, String fallback)
	if item
		ArmorAddon aa = item.GetNthArmorAddon(0)
		if aa
			String p = aa.GetModelPath(false, false)
			if p != ""
				return "Data/Meshes/" + p
			endif
		endif
	endif
	return fallback
EndFunction

Event OnThreadStart(string EventName, string StrArg, float ThreadID, Form Sender)
	Actor[] acts = OThread.GetActors(ThreadID as int)
	if !acts
		return
	endif
	int i = 0
	while i < acts.Length
		Actor a = acts[i]
		ActorBase ab = None
		if a
			ab = a.GetLeveledActorBase() ; 1.0.4: leveled NPCs report the right sex
		endif
		if ab && ab.GetSex() == 0
			Race r = a.GetRace()
			if HaveWerebearMesh && OBF_GrowlBear.ArousedOn() && IsGrowlBear(a)
				; 1.1.3: Growl werebear = Werewolf race + werebear skin. Prior skin to put back is that bear skin, never the werewolf one.
				EquipSkinWith(a, WerebearAroused, OBF_Detect.BearSkin())
				checkBear = a
				RegisterForSingleUpdate(2.0)
			elseif r == WerewolfBeastRace && HaveWerewolfMesh
				EquipAddon(a, OBL_WerewolfAddon)
			elseif r == DLC1VampireBeastRace && HaveVampireMesh
				EquipSkin(a, OBL_VampireLordAroused)
			elseif HaveWerebearMesh && r == WerebearBeastRace
				EquipSkin(a, WerebearAroused)
				checkBear = a
				RegisterForSingleUpdate(2.0)
			elseif r == WerebearBeastRace && WerebearBeastRace && HaveWerewolfMesh
				; 1.1.5: a real werebear (Dragonborn race, e.g. one that answered Heat) with no werebear aroused mesh gets the T.W.O werewolf
				; cock, like a Growl werebear; the Growl core lists the werebear race on that armor addon
				EquipAddon(a, OBL_WerewolfAddon)
			endif
		endif
		i += 1
	endwhile
EndEvent

; 1.1.5: OStim can undress later than scene start (its "undress when sex starts" setting). A second after each scene change, anyone
; who got the aroused body and no longer wears it gets it back. One bounded check per scene change, no polling.
Event OnSceneChanged(string EventName, string SceneID, float ThreadID, Form Sender)
	Actor[] acts = OThread.GetActors(ThreadID as int)
	if !acts
		return
	endif
	Utility.Wait(1.5)
	int i = 0
	while i < acts.Length
		int k = Swapped.Find(acts[i])
		if acts[i] && k >= 0 && SwappedItem[k] && Utility.GetCurrentRealTime() - EquipTime[k] > 5.0 && !acts[i].IsEquipped(SwappedItem[k]) && OActor.IsInOStim(acts[i])
			Utility.Wait(1.0)      ; look twice: only an item that is really gone is equipped again
		endif
		if acts[i] && k >= 0 && SwappedItem[k] && Utility.GetCurrentRealTime() - EquipTime[k] > 5.0 && !acts[i].IsEquipped(SwappedItem[k]) && OActor.IsInOStim(acts[i])
			OBF_Log.Line("OBF Lite", "aroused body was taken off " + OBF_Log.Who(acts[i]) + " (scene " + SceneID + "), putting it back")
			TryEquip(acts[i], SwappedItem[k])
		endif
		i += 1
	endwhile
EndEvent

Event OnThreadEnd(string EventName, string Json, float ThreadID, Form Sender)
	Actor[] acts = OJSON.GetActors(Json)
	if !acts
		return
	endif
	int i = 0
	while i < acts.Length
		int k = Swapped.Find(acts[i])
		if acts[i] && k >= 0
			Restore(k)
		endif
		i += 1
	endwhile
EndEvent

Function EquipAddon(Actor a, Armor item)
	int k = OpenSlot(a)
	if k < 0
		return
	endif
	Swapped[k] = a
	SwappedItem[k] = item
	PriorSkin[k] = None
	TryEquip(a, item)
EndFunction

Function EquipSkin(Actor a, Armor item)
	EquipSkinWith(a, item, a.GetRace().GetSkin())
EndFunction

; whole-skin swap with an explicit skin to put back afterwards (1.1.3: the Growl werebear's own skin)
Function EquipSkinWith(Actor a, Armor item, Armor prior)
	int k = OpenSlot(a)
	if k < 0
		return
	endif
	Swapped[k] = a
	SwappedItem[k] = item
	PriorSkin[k] = prior
	TryEquip(a, item)
EndFunction

; Growl werebear: Werewolf race + the werebear skin (or our aroused version of it) worn. Between the race switch and the skin being
; equipped, Growl's own "werebear" choice counts for the player.
bool Function IsGrowlBear(Actor a)
	if OBF_Detect.GrowlBear(a)
		return true
	endif
	Actor p = Game.GetPlayer()
	return a == p && p.GetRace() == WerewolfBeastRace && OBF_Detect.GrowlBearChosen()
EndFunction

; 1.1.5: an actor still listed from a scene whose end was missed is restored first, then swapped again (it used to be skipped)
int Function OpenSlot(Actor a)
	int k = Swapped.Find(a)
	if k >= 0
		OBF_Log.Line("OBF Lite", "aroused body: " + OBF_Log.Who(a) + " was still listed from an earlier scene, swapping again")
		Restore(k)
	endif
	return Swapped.Find(None)
EndFunction

Function TryEquip(Actor a, Armor item)
	OBF_Log.Line("OBF Lite", "aroused body on " + OBF_Log.Who(a))
	int k = Swapped.Find(a)
	if k >= 0 && EquipTime.Length == 16
		EquipTime[k] = Utility.GetCurrentRealTime()
	endif
	AddNoStrip(item)
	if a.IsEquipped(item)
		return                 ; already worn: never equip it again (that replaces the mesh)
	endif
	if a.GetItemCount(item) == 0
		a.AddItem(item, 1, true)
	endif
	; 1.1.5: a Growl werebear wears the bear skin as armor in the same body slot, and the aroused body cannot replace it while it is worn
	; (the equip just fails). Take the bear skin off first; the head swap ignores this moment (OBF_BearSwapBusy), and gets the bear skin
	; back if the aroused body still does not go on.
	Armor bearSkin = None
	if item == WerebearAroused && WerebearAroused
		bearSkin = OBF_Detect.BearSkin()
		StorageUtil.SetIntValue(None, "OBF_BearSwapBusy", 1)
		if bearSkin && a.IsEquipped(bearSkin)
			a.UnequipItem(bearSkin, false, true)
			OBF_Log.Line("OBF Lite", "werebear: bear skin taken off for the aroused body, still worn " + OBF_Log.YesNo(a.IsEquipped(bearSkin)))
		endif
	endif
	int tries = 0
	while tries < 3 && !a.IsEquipped(item)
		a.EquipItem(item, false, true)
		tries += 1
	endwhile
	OBF_Log.Line("OBF Lite", "aroused body worn now " + OBF_Log.YesNo(a.IsEquipped(item)) + " (" + OBF_Log.Who(a) + ")")
	if a == Game.GetPlayer() && item != WerebearAroused && OBF_Detect.GrowlBear(a)
		OBF_GrowlBear.Evaluate("aroused body on")    ; 1.1.5: the equip rebuilds the 3D, so hide the werewolf head again
	endif
	if item == WerebearAroused && WerebearAroused
		if !a.IsEquipped(item) && bearSkin && !a.IsEquipped(bearSkin)
			a.EquipItem(bearSkin, false, true)
			OBF_Log.Line("OBF Lite", "werebear: aroused body did not go on, bear skin put back " + OBF_Log.YesNo(a.IsEquipped(bearSkin)))
		endif
		StorageUtil.UnsetIntValue(None, "OBF_BearSwapBusy")
		if a == Game.GetPlayer()
			OBF_GrowlBear.Evaluate("aroused werebear body")
		endif
	endif
	if item == OBL_WerewolfAddon
		; 1.1.5 diagnostic: equipped is not the same as drawn. Is the cock mesh (its shape WereWolfPenis) in the actor's 3D?
		Utility.Wait(2.0)
		bool drawn = NetImmerse.HasNode(a, "WereWolfPenis", false)
		OBF_Log.Line("OBF Lite", "cock mesh in the 3D ~2 s after equip: " + OBF_Log.YesNo(drawn) + " | still worn " + OBF_Log.YesNo(a.IsEquipped(item)) + " | 3D loaded " + OBF_Log.YesNo(a.Is3DLoaded()))
		if !drawn && a.IsEquipped(item) && a.Is3DLoaded()
			; worn but not drawn: ask the game to rebuild the actor's 3D once
			a.QueueNiNodeUpdate()
			Utility.Wait(1.5)
			OBF_Log.Line("OBF Lite", "cock mesh after a 3D refresh: " + OBF_Log.YesNo(NetImmerse.HasNode(a, "WereWolfPenis", false)))
		endif
	endif
EndFunction

; 1.1.3 AIO: OStim strips anything without its OStimNoStrip keyword (OUndress.CanUndress, OStim.esp 000DB1). Our aroused items carry only
; OBL_NoStrip, which OStim does not know, so the werebear aroused body (slots 32/35/36) was taken off at scene start. The keyword is added
; in memory (powerofthree), checked first, same as the Growl bear skin in OBF_GrowlBear. Runtime keywords are not saved; this runs before every equip.
Function AddNoStrip(Armor item)
	if !item
		return
	endif
	Keyword kw = OBF_GrowlBear.NoStripKeyword()
	if !kw || item.HasKeyword(kw)
		return
	endif
	if SKSE.GetPluginVersion("powerofthree's Papyrus Extender") <= 0
		OBF_Log.Line("OBF Lite", "aroused body: cannot add OStimNoStrip to " + item.GetName() + " (powerofthree's Papyrus Extender is missing)")
		return
	endif
	PO3_SKSEFunctions.AddKeywordToForm(item, kw)
	OBF_Log.Line("OBF Lite", "aroused body: OStimNoStrip added to " + item.GetName() + "; present now " + OBF_Log.YesNo(item.HasKeyword(kw)))
EndFunction

Function Restore(int k)
	Actor a = Swapped[k]
	Armor item = SwappedItem[k]
	Armor prior = PriorSkin[k]
	Swapped[k] = None
	SwappedItem[k] = None
	PriorSkin[k] = None
	if !a || !item
		return
	endif
	bool bear = item == WerebearAroused && WerebearAroused
	if bear
		StorageUtil.SetIntValue(None, "OBF_BearSwapBusy", 1)
	endif
	a.UnequipItem(item, false, true)
	int n = a.GetItemCount(item)
	if n > 0
		a.RemoveItem(item, n, true)
	endif
	if prior
		; Re-equip race skin after whole-skin swap. Bounded, not a poll.
		int tries = 0
		while tries < 3 && !a.IsEquipped(prior)
			a.EquipItem(prior, false, true)
			tries += 1
		endwhile
	endif
	if bear
		StorageUtil.UnsetIntValue(None, "OBF_BearSwapBusy")
		if a == Game.GetPlayer()
			OBF_GrowlBear.Evaluate("aroused werebear body off")
		endif
	endif
	if !bear && a == Game.GetPlayer() && OBF_Detect.GrowlBear(a)
		OBF_GrowlBear.Evaluate("aroused body off")    ; 1.1.5: the unequip rebuilds the 3D, so hide the werewolf head again
	endif
EndFunction

Function RestoreAll()
	int k = 0
	while k < Swapped.Length
		if Swapped[k]
			Restore(k)
		endif
		k += 1
	endwhile
EndFunction
