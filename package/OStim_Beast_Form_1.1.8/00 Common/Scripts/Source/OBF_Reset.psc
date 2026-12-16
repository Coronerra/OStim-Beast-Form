Scriptname OBF_Reset Hidden
{OStim Beast Form 1.1.5 - MCM maintenance: "Reset Beast Form" (after an update or when something is stuck) and "Prepare to uninstall".
That Guy (Coronerra). Global functions only: no records, no properties, nothing saved. Both run only outside an OStim scene.}

; true when it ran; false (with a message) when you are in a scene
bool Function Run(OBF_Main m, bool uninstall) global
	Actor p = Game.GetPlayer()
	if OActor.IsInOStim(p)
		Debug.MessageBox("Beast Form: end your scene first, then try again.")
		return false
	endif
	string what = "reset"
	if uninstall
		what = "prepare to uninstall"
	endif
	OBF_Log.Line("OBF", "maintenance: " + what + " started")
	; aroused bodies off, own skins back on (Beast Form Lite quest OBL_MainQuest, 000837 in every core)
	string core = OBF_Pairing.CoreFile()
	if core != ""
		OBL_Main lite = Game.GetFormFromFile(0x00000837, core) as OBL_Main
		if lite
			lite.RestoreAll()
		endif
	endif
	; a Heat pack goes home, sizes go back, the timer runs again
	if OBF_Log.HasPapyrusUtil()
		OBF_Blood.HeatClear()
		StorageUtil.UnsetIntValue(None, "OBF_HeatBusy")
		StorageUtil.UnsetFloatValue(None, "OBF_HeatCooldown")
		StorageUtil.UnsetIntValue(None, "OBF_BearSwapBusy")
	endif
	OBF_Size.RestoreAll()
	if m
		m.EndGuard()
	endif
	; the werewolf head shows again and any old werebear head swap is undone
	OBF_GrowlBear.HideWolfHead(p, false, what)
	OBF_GrowlBear.RestoreHead(p, what)
	if uninstall
		OBF_Endless.SetOn(m as Quest, false)
		if OBF_Log.HasPapyrusUtil()
			OBF_Blood.ForgetAll()          ; changes every infected NPC back and drops the Call the Blood power
		endif
		Spell cb = OBF_Blood.PowerSpell()
		if cb && p.HasSpell(cb)
			p.RemoveSpell(cb)
		endif
		OBF_Pairing.SetPlayerKnows(false)
		OBF_Log.Line("OBF", "maintenance: ready to uninstall")
		Debug.MessageBox("Beast Form is ready to be removed: everything it changed is put back. Save now, exit the game, then remove the mod (and run Pandora). Keep playing instead and press Reset Beast Form to set it up again.")
		return true
	endif
	; same as a fresh game load: keys, events, settings migration, the werebear head check
	if m
		m.Maintenance()
	endif
	OBF_GrowlBear.Evaluate("reset")
	OBF_Log.Line("OBF", "maintenance: reset done")
	Debug.MessageBox("Beast Form was reset. Your settings and infected NPCs are kept.")
	return true
EndFunction
