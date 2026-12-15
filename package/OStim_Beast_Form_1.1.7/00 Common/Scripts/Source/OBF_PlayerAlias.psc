Scriptname OBF_PlayerAlias extends ReferenceAlias
{OStim Beast Form 1.1.3 - player alias. 1.1.2 adds "no transformation during the player's OStim scene": see OBF_GrowlBridge, OBF_Defer and CHANGES.md. 1.1.3 adds the Growl werebear events: see OBF_GrowlBear. That Guy (Coronerra).}

; ---------- 1.1.2 state: plain variables (not properties). Saves made before 1.1.2 read them as false / 0 / None. ----------
bool blockHeld = false      ; we set Growl's BlockSpellBasedWereformation for the running player scene and still owe it back
bool deferPending = false   ; a transformation was held back during the scene and is cast again after it
bool stopAsked = false      ; the "end the scene" fallback was already asked for in this scene
bool sceneAttempt = false   ; an attempt was seen in the current scene while the block was held
bool rearmed = false        ; the flag was seen consumed and set again in the current scene
MagicEffect changeEffect    ; vanilla WerewolfChange effect (Skyrim.esm 092C45), the effect Growl keeps and extends
Spell changeSpell           ; vanilla "Beast Form" spell (Skyrim.esm 092C48), the same spell Growl casts for its night / dream transformations

; New quest/new game and each save reload (including upgrades from 0.1).
Event OnInit()
    DeferMaintenance()
    OBF_GrowlBear.Evaluate("quest start")
EndEvent

Event OnPlayerLoadGame()
    (GetOwningQuest() as OBF_Main).Maintenance()
    DeferMaintenance()
    OBF_GrowlBear.Evaluate("game load")
EndEvent

; 1.1.0: after a transformation the beast body is in place; one read-only female-body / bone check (OBF_BodyCheck)
Event OnRaceSwitchComplete()
    OBF_Main m = GetOwningQuest() as OBF_Main
    if m
        m.RaceSwitched()
    endif
    OBF_GrowlBear.Evaluate("race switch")
EndEvent

; ---------- 1.1.3: Growl werebear (Werewolf race + the Dragonborn werebear skin worn) ----------
; Growl equips that skin right after the race switch and removes it again when you change back, so these two events are what tells us.
; Event driven only. Anything that is not an armor returns at once.
Event OnObjectEquipped(Form akBaseObject, ObjectReference akReference)
    if akBaseObject as Armor
        if akBaseObject == OBF_Detect.BearSkin()
            OBF_GrowlBear.Evaluate("bear skin equipped")
        endif
    endif
EndEvent

Event OnObjectUnequipped(Form akBaseObject, ObjectReference akReference)
    if akBaseObject as Armor
        if akBaseObject == OBF_Detect.BearSkin()
            OBF_GrowlBear.Evaluate("bear skin unequipped")
        endif
    endif
EndEvent

; ---------- 1.1.2: no transformation during the player's OStim scene ----------
; Event driven only: OStim's thread start / end events, the effect-applied event, and ONE single update after a scene ended with a
; transformation held back. Nothing is polled and nothing runs when no transformation was attempted during a scene.

Function DeferMaintenance()
	changeEffect = Game.GetFormFromFile(0x00092C45, "Skyrim.esm") as MagicEffect
	changeSpell = Game.GetFormFromFile(0x00092C48, "Skyrim.esm") as Spell
	RegisterForModEvent("ostim_thread_start", "OnDeferThreadStart")
	RegisterForModEvent("ostim_thread_end", "OnDeferThreadEnd")
	; A loaded save never casts a held-back transformation and never keeps Growl's flag: OStim scenes do not survive a load.
	if !OActor.IsInOStim(Game.GetPlayer())
		if blockHeld
			blockHeld = false
			if OBF_GrowlBridge.GetBlock()
				OBF_GrowlBridge.SetBlock(false)
			endif
			OBF_Log.Line("OBF", "defer: save loaded with the Growl block held: put it back, nothing is cast")
		endif
		if deferPending
			deferPending = false
			UnregisterForUpdate()
			OBF_Log.Line("OBF", "defer: save loaded with a held-back transformation: dropped, nothing is cast")
		endif
		stopAsked = false
	endif
EndFunction

Event OnDeferThreadStart(string eventName, string strArg, float numArg, Form sender)
	if (numArg as int) != 0
		return ; thread 0 is the player thread
	endif
	stopAsked = false
	sceneAttempt = false
	rearmed = false
	UnregisterForUpdate() ; a new scene while a recast waits (deferPending stays set): OnDeferThreadEnd re-arms the timer
	if !OBF_Defer.Enabled() || blockHeld
		return
	endif
	OBF_Main m = GetOwningQuest() as OBF_Main
	if !m || m.IsPlayerBeast()
		return ; already a beast: there is no transformation into one to hold back
	endif
	if !OBF_Detect.GrowlActive()
		return
	endif
	if !OBF_GrowlBridge.Available()
		OBF_Log.Line("OBF", "defer: Growl is loaded but its manager quest / script was not found; no clean block, fallback is ending the scene")
		return
	endif
	if OBF_GrowlBridge.GetBlock()
		OBF_Log.Line("OBF", "defer: Growl's block flag is already set by something else; left alone")
		return
	endif
	OBF_GrowlBridge.SetBlock(true)
	blockHeld = true
	OBF_Log.Line("OBF", "defer: player scene started, Growl transformation block armed")
EndEvent

; The vanilla WerewolfChange effect (also Growl's first effect on its Beast Form spell) just started on the player.
Event OnMagicEffectApply(ObjectReference akCaster, MagicEffect akEffect)
	if !akEffect || akEffect != changeEffect
		return
	endif
	Actor p = Game.GetPlayer()
	if !OBF_Defer.Enabled() || !OActor.IsInOStim(p)
		return
	endif
	OBF_Main m = GetOwningQuest() as OBF_Main
	if !m || m.IsPlayerBeast()
		return
	endif
	if blockHeld
		; Growl's effect script reads the flag in its own OnEffectStart, clears it and stops: no race switch happens.
		deferPending = true
		sceneAttempt = true
		OBF_Log.Line("OBF", "defer: transformation attempted during the scene (caster " + OBF_Log.Who(akCaster as Actor) + "); Growl's block stops it, it will be cast again after the scene")
		; Growl clears the flag when it uses it. Set it again a moment later (not now: Growl's script may not have read it yet)
		UnregisterForUpdate()
		RegisterForSingleUpdate(1.0)
		return
	endif
	; No clean block available (no Growl, or its flag is held by someone else). The safest alternative: end the scene right now.
	if stopAsked
		return
	endif
	stopAsked = true
	OBF_Log.Line("OBF", "defer: transformation attempted during the scene and it cannot be blocked cleanly: ending the scene so the race switch does not happen inside it")
	if DebugNotes()
		Debug.Notification("Beast Form: transformation during a scene, ending the scene.")
	endif
	OThread.Stop(0)
EndEvent

Event OnDeferThreadEnd(string eventName, string json, float numArg, Form sender)
	if (numArg as int) != 0
		return
	endif
	stopAsked = false
	if blockHeld
		blockHeld = false
		if OBF_GrowlBridge.GetBlock()
			OBF_GrowlBridge.SetBlock(false) ; the flag goes back to false (unused, or set again after an attempt)
			if sceneAttempt && !rearmed
				; a NEW effect event in this scene, but Growl never consumed the flag: do not leave a transformation half promised.
				; A recast that was already pending from an earlier scene is not touched by this.
				deferPending = false
				OBF_Log.Line("OBF", "defer: effect seen but Growl did not use the block; flag put back, nothing will be cast")
			endif
		else
			if !deferPending
				OBF_Log.Line("OBF", "defer: Growl used the block during the scene (no effect event seen)")
			endif
			deferPending = true
		endif
	endif
	if deferPending
		float d = OBF_Defer.DelaySeconds()
		UnregisterForUpdate()
		RegisterForSingleUpdate(d)
		OBF_Log.Line("OBF", "defer: scene ended, held-back transformation will be cast in " + d + " s")
	endif
EndEvent

; The one wait: delay seconds after the scene ended.
Event OnUpdate()
	if !deferPending
		return
	endif
	Actor p = Game.GetPlayer()
	if OActor.IsInOStim(p)
		; still in the scene: put Growl's flag back if an attempt used it up
		if blockHeld && sceneAttempt && !OBF_GrowlBridge.GetBlock()
			OBF_GrowlBridge.SetBlock(true)
			rearmed = true
			OBF_Log.Line("OBF", "defer: Growl used the block, set again for the rest of the scene")
		endif
		return ; OnDeferThreadEnd arms the recast timer when the scene ends
	endif
	deferPending = false
	OBF_Main m = GetOwningQuest() as OBF_Main
	if !OBF_Defer.Enabled() || !changeSpell || p.IsDead() || (m && m.IsPlayerBeast())
		OBF_Log.Line("OBF", "defer: held-back transformation dropped (setting off, player dead, already a beast, or spell missing)")
		return
	endif
	OBF_Log.Line("OBF", "defer: casting the held-back transformation now")
	changeSpell.Cast(p, None)
EndEvent

bool Function DebugNotes()
	OBF_Main m = GetOwningQuest() as OBF_Main
	return m && m.DebugMessages
EndFunction
