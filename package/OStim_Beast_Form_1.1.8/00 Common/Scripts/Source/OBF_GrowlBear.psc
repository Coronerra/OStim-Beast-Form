Scriptname OBF_GrowlBear Hidden
{OStim Beast Form 1.1.3 - Growl werebear support. That Guy (Coronerra).
With Growl the player is NOT in the werebear race: Growl sets the Werewolf race and equips the Dragonborn werebear skin as armor. This file holds the
three things that follow from that: (1) keep that skin from being stripped in OStim scenes, (2) put the werebear head parts on the player while the skin
is worn and give the old head parts back afterwards, (3) the setting switches. Global functions only: no records, no polling, no saved script state.
All settings and the saved head parts live in StorageUtil, so no property is added to any save-baked script.}

; ---------- settings (StorageUtil; default on) ----------
bool Function KeepSkinOn() global
	if !OBF_Log.HasPapyrusUtil()
		return true
	endif
	return StorageUtil.GetIntValue(None, "OBF_BearKeepOff", 0) == 0
EndFunction

Function SetKeepSkin(bool v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if v
		StorageUtil.UnsetIntValue(None, "OBF_BearKeepOff")
	else
		StorageUtil.SetIntValue(None, "OBF_BearKeepOff", 1)
	endif
EndFunction

bool Function HeadOn() global
	if !OBF_Log.HasPapyrusUtil()
		return false ; the saved originals need StorageUtil: without it the swap is never started
	endif
	return StorageUtil.GetIntValue(None, "OBF_BearHeadOff", 0) == 0
EndFunction

Function SetHead(bool v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if v
		StorageUtil.UnsetIntValue(None, "OBF_BearHeadOff")
	else
		StorageUtil.SetIntValue(None, "OBF_BearHeadOff", 1)
	endif
	Evaluate("MCM head swap " + OBF_Log.YesNo(v))
EndFunction

bool Function ArousedOn() global
	if !OBF_Log.HasPapyrusUtil()
		return true
	endif
	return StorageUtil.GetIntValue(None, "OBF_BearArousedOff", 0) == 0
EndFunction

Function SetAroused(bool v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if v
		StorageUtil.UnsetIntValue(None, "OBF_BearArousedOff")
	else
		StorageUtil.SetIntValue(None, "OBF_BearArousedOff", 1)
	endif
EndFunction

; ---------- (1) keep the bear skin on in OStim scenes ----------
; OStim leaves an item alone when it carries the OStimNoStrip keyword (OUndress.CanUndress, OStim.esp 000DB1). Riotguards' KID ini adds the
; same keyword to the same skin; adding it twice does nothing, and this checks first. The keyword is added in memory (powerofthree) on every load,
; because a runtime keyword is not saved. Only with Growl loaded.
Keyword Function NoStripKeyword() global
	if !OBF_Log.Loaded("OStim.esp")
		return None
	endif
	return Game.GetFormFromFile(0x00000DB1, "OStim.esp") as Keyword
EndFunction

Function EnsureNoStrip(string why) global
	if !OBF_Detect.GrowlActive() || !KeepSkinOn()
		return
	endif
	Armor sk = OBF_Detect.BearSkin()
	Keyword kw = NoStripKeyword()
	if !sk || !kw
		return
	endif
	if sk.HasKeyword(kw)
		return ; a KID ini (Riotguards' or any other) or an earlier call already did it
	endif
	if SKSE.GetPluginVersion("powerofthree's Papyrus Extender") <= 0
		OBF_Log.Line("OBF", "bear skin: cannot add OStimNoStrip (powerofthree's Papyrus Extender is missing); a KID ini adding it to Dragonborn 01E17E does the same")
		return
	endif
	PO3_SKSEFunctions.AddKeywordToForm(sk, kw)
	OBF_Log.Line("OBF", "bear skin: OStimNoStrip added to DLC2SkinNakedWereBearBeast (" + why + "); present now " + OBF_Log.YesNo(sk.HasKeyword(kw)))
EndFunction

; player scene start: one verification line, nothing is changed here (the keyword has to be there before OStim undresses)
Function SceneStart(int tid) global
	if tid != 0
		return
	endif
	Actor p = Game.GetPlayer()
	if !OBF_Detect.GrowlBear(p)
		return
	endif
	Armor sk = OBF_Detect.BearSkin()
	OBF_Log.Line("OBF", "scene start with a Growl werebear: " + OBF_Log.Who(p) + " | OStim may undress the bear skin: " + OBF_Log.YesNo(OUndress.CanUndress(sk)) + " (no = kept on)")
EndFunction

; ---------- (2) head parts ----------
; Which head parts: StorageUtilData/OStimBeastForm/bearhead.json (plugin name + local FormIDs as decimal numbers). Shipped default = Riotguards' BFA werebear
; heads (BeastFormWerebearBFAHeads.esp: face 000800, mouth 000801, eyes 000802). Nothing is guessed: if the plugin is not loaded, nothing is swapped.
; Optional female keys face_f / eyes_f / mouth_f: used for a female player when present (> 0), otherwise the male id is used.
HeadPart Function Part(string role, int fallbackId, bool female = false) global
	string f = "OStimBeastForm/bearhead"
	string plug = "BeastFormWerebearBFAHeads.esp"
	int id = fallbackId
	if OBF_Log.HasPapyrusUtil() && JsonUtil.JsonExists(f)
		plug = JsonUtil.GetStringValue(f, "plugin", plug)
		id = JsonUtil.GetIntValue(f, role, fallbackId)
		if female
			int fid = JsonUtil.GetIntValue(f, role + "_f", 0)
			if fid > 0
				id = fid
			endif
		endif
	endif
	if plug == "" || id <= 0 || !OBF_Log.Loaded(plug)
		return None
	endif
	return Game.GetFormFromFile(id, plug) as HeadPart
EndFunction

bool Function HeadApplied() global
	return OBF_Log.HasPapyrusUtil() && StorageUtil.GetIntValue(None, "OBF_BearHeadApplied", 0) == 1
EndFunction

string Function HeadStatus() global
	if !OBF_Detect.GrowlActive()
		return "Growl not loaded"
	endif
	if !Part("face", 2048) && !Part("eyes", 2050)
		return "no werebear head parts found (BFA werebear heads plugin not loaded)"
	endif
	if HeadApplied()
		return "werebear head on"
	endif
	return "ready"
EndFunction

; The bear skin is worn now: face and eyes go through Actor.ChangeHeadPart (it replaces the part of the same type on the player's base).
; The parts that were there are saved first, in StorageUtil, so they survive a save and a load.
Function ApplyHead(Actor p, string why) global
	if HeadApplied()
		return
	endif
	bool fem = p.GetLeveledActorBase().GetSex() == 1
	HeadPart face = Part("face", 2048, fem)
	HeadPart eyes = Part("eyes", 2050, fem)
	HeadPart mouth = Part("mouth", 2049, fem)
	if !face && !eyes
		if StorageUtil.GetIntValue(None, "OBF_BearHeadNoteShown", 0) == 0
			StorageUtil.SetIntValue(None, "OBF_BearHeadNoteShown", 1)
			OBF_Log.Line("OBF", "bear head: no werebear head parts in this load order (default: BeastFormWerebearBFAHeads.esp), head left alone")
		endif
		return
	endif
	ActorBase ab = p.GetActorBase()
	if !ab
		return
	endif
	StorageUtil.FormListClear(None, "OBF_BearHeadSaved")
	HeadPart oldMouth = None
	int n = ab.GetNumHeadParts()
	int i = 0
	while i < n && i < 32
		HeadPart hp = ab.GetNthHeadPart(i)
		if hp
			int t = hp.GetType()
			if (face && t == 1) || (eyes && t == 2)
				StorageUtil.FormListAdd(None, "OBF_BearHeadSaved", hp, false)
			elseif t == 0 && !oldMouth && StringUtil.Find(hp.GetPartName(), "Mouth") >= 0
				oldMouth = hp
			endif
		endif
		i += 1
	endwhile
	StorageUtil.SetIntValue(None, "OBF_BearHeadApplied", 1)
	if face
		p.ChangeHeadPart(face)
	endif
	if eyes
		p.ChangeHeadPart(eyes)
	endif
	string mtxt = "no mouth part set"
	if mouth
		; The mouth/teeth part is Misc type: ChangeHeadPart ignores that type. Only the loaded 3D can be changed, and only when a Mouth part exists to replace.
		if oldMouth
			p.ReplaceHeadPart(oldMouth, mouth)
			mtxt = "mouth replaced on the loaded 3D only"
		else
			mtxt = "mouth part not applied (Misc type, no human Mouth part found to replace)"
		endif
	endif
	p.QueueNiNodeUpdate()
	OBF_Log.Line("OBF", "bear head: applied (" + why + ") face " + OBF_Log.YesNo(face != None) + ", eyes " + OBF_Log.YesNo(eyes != None) + ", " + mtxt + "; " + StorageUtil.FormListCount(None, "OBF_BearHeadSaved") + " original part(s) saved")
EndFunction

Function RestoreHead(Actor p, string why) global
	if !HeadApplied()
		return
	endif
	int n = StorageUtil.FormListCount(None, "OBF_BearHeadSaved")
	int i = 0
	while i < n && i < 32
		HeadPart hp = StorageUtil.FormListGet(None, "OBF_BearHeadSaved", i) as HeadPart
		if hp
			p.ChangeHeadPart(hp)
		endif
		i += 1
	endwhile
	StorageUtil.FormListClear(None, "OBF_BearHeadSaved")
	StorageUtil.UnsetIntValue(None, "OBF_BearHeadApplied")
	p.QueueNiNodeUpdate()
	OBF_Log.Line("OBF", "bear head: original head parts put back (" + why + "), " + n + " restored")
EndFunction

; ---------- the one decision, called from events only ----------
; Player alias: game load, race switch finished, any item equipped or unequipped that is the bear skin. MCM toggle.
Function Evaluate(string why) global
	Actor p = Game.GetPlayer()
	if !p
		return
	endif
	if StorageUtil.GetIntValue(None, "OBF_BearSwapBusy", 0) == 1
		return      ; 1.1.5: the bear skin and the aroused werebear body are being swapped; decided once the swap is done
	endif
	if OBF_Detect.GrowlBear(p)
		EnsureNoStrip(why)
		; 1.1.5: werebear bodies carry their own head now. An old head-part swap is undone, and the Werewolf race's own head parts
		; (Beast Form's BFA werewolf head) are hidden so they do not show through the bear's head.
		RestoreHead(p, why + ", werebear bodies have their own head")
		HideWolfHead(p, HeadOn(), why)
	else
		RestoreHead(p, why)
		if OBF_Blood.HerWerewolfWoman(p)
			OBF_Blood.HerHead(p, true, why)       ; 1.1.7: Her Werewolf's body has its own head
		else
			HideWolfHead(p, false, why)
			if StorageUtil.GetIntValue(p, "OBF_HerHeadHidden", 0) == 1
				OBF_Blood.HerHead(p, false, why)
			endif
		endif
	endif
EndFunction

; 1.1.5: hide or show the werewolf head on the loaded 3D (powerofthree ToggleChildNode). The head parts (head, eyes, mouth) all sit under the
; face node BSFaceGenNiNodeSkinned and are named after their head part records, so the whole face node is hidden: a Growl werebear's own
; head is part of the werebear body mesh, not a head part. Called after every body change, because a rebuilt 3D shows it again.
Function HideWolfHead(Actor p, bool hide, string why) global
	if !p || SKSE.GetPluginVersion("powerofthree's Papyrus Extender") <= 0
		return
	endif
	if hide
		Utility.Wait(0.5)
	endif
	if !p.Is3DLoaded()
		return
	endif
	string fn = "BSFaceGenNiNodeSkinned"
	bool had = NetImmerse.HasNode(p, fn, false)
	PO3_SKSEFunctions.ToggleChildNode(p, fn, hide)
	; the head part shapes are named after their head part records; hide each one too, and make the head parts see-through
	string[] parts = new string[8]
	parts[0] = "BFA_MaleHeadWerewolf"
	parts[1] = "BFA_FemaleHeadWerewolf"
	parts[2] = "BFA_MaleEyesWerewolf"
	parts[3] = "BFA_MaleMouthWerewolf"
	parts[4] = "MaleHeadWerewolf"
	parts[5] = "FemaleHeadWerewolf"
	parts[6] = "MaleEyesWerewolf"
	parts[7] = "MaleMouthWerewolf"
	int i = 0
	while i < parts.Length
		if NetImmerse.HasNode(p, parts[i], false)
			PO3_SKSEFunctions.ToggleChildNode(p, parts[i], hide)
		endif
		i += 1
	endwhile
	float alpha = 1.0
	if hide
		alpha = 0.0
	endif
	int ty = 0
	while ty <= 2          ; 0 misc (mouth), 1 face, 2 eyes
		PO3_SKSEFunctions.SetHeadPartAlpha(p, ty, alpha)
		ty += 1
	endwhile
	if hide || StorageUtil.GetIntValue(None, "OBF_WolfHeadHidden", 0) == 1
		OBF_Log.Line("OBF", "werewolf head (face node) hidden " + OBF_Log.YesNo(hide) + " (" + why + "); face node in the 3D " + OBF_Log.YesNo(had) + " | BFA werewolf head " + OBF_Log.YesNo(NetImmerse.HasNode(p, "BFA_MaleHeadWerewolf", false) || NetImmerse.HasNode(p, "BFA_FemaleHeadWerewolf", false) || NetImmerse.HasNode(p, "MaleHeadWerewolf", false)))
	endif
	if hide
		StorageUtil.SetIntValue(None, "OBF_WolfHeadHidden", 1)
	else
		StorageUtil.UnsetIntValue(None, "OBF_WolfHeadHidden")
	endif
EndFunction
