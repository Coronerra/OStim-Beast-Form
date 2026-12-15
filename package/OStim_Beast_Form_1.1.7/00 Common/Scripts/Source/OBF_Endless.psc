Scriptname OBF_Endless Hidden
{OStim Beast Form 1.1.5: Endless beast form (MCM > Settings, off by default). Werewolves and werebears (vanilla and Growl) only.
While it is on, the beast-form timer (PlayerWerewolfShiftBackTime, the shared vanilla / Growl timer) is kept at least 12 game hours ahead,
so you stay in beast form until you choose to change back: hold the beast-form ability key (the shout key, your howl or roar) for
1.5 seconds. A tap still howls. Changing back is the same call Growl's own Change Back power makes (PlayerWerewolfQuest stage 100);
it waits for a kill move and refuses during the Companions' rampage. Vampire Lords have no timer and their own revert power.
Global functions only; the setting lives in StorageUtil. Based on That Guy's (Coronerra) Endless Beast Form test mod.}

bool Function On() global
	if !OBF_Log.HasPapyrusUtil()
		return false
	endif
	return StorageUtil.GetIntValue(None, "OBF_EndlessOn", 0) != 0
EndFunction

float Function HoldSeconds() global
	return 1.5
EndFunction

Quest Function WWQuest() global
	return Game.GetFormFromFile(0x0002BA16, "Skyrim.esm") as Quest    ; PlayerWerewolfQuest (vanilla; Growl keeps it)
EndFunction

GlobalVariable Function ShiftBack() global
	return Game.GetFormFromFile(0x0002BA19, "Skyrim.esm") as GlobalVariable   ; PlayerWerewolfShiftBackTime
EndFunction

; in werewolf / werebear beast form and the change quest is tracking (stages: 10 tracking, 11 feeding, 20 time warning, 100 shift back)
bool Function InBeastForm() global
	Quest q = WWQuest()
	if !q || !q.IsRunning()
		return false
	endif
	int st = q.GetStage()
	return st >= 10 && st < 100
EndFunction

; called by OBF_Main's update while in beast form: true = keep ticking
bool Function Tick() global
	if !On() || !InBeastForm()
		return false
	endif
	GlobalVariable g = ShiftBack()
	if !g
		return false
	endif
	float want = Utility.GetCurrentGameTime() + 0.5
	if g.GetValue() < want
		g.SetValue(want)
	endif
	return true
EndFunction

Function SetOn(Quest owner, bool v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if v
		StorageUtil.SetIntValue(None, "OBF_EndlessOn", 1)
		OBF_Log.Line("OBF", "endless beast form ON")
		Tick()
		owner.RegisterForSingleUpdate(3.0)
	else
		StorageUtil.UnsetIntValue(None, "OBF_EndlessOn")
		OBF_Log.Line("OBF", "endless beast form OFF")
		if InBeastForm()
			GlobalVariable g = ShiftBack()
			if g
				g.SetValue(Utility.GetCurrentGameTime() + 0.1)     ; about 2.4 game hours left, like a normal transformation
			endif
		endif
	endif
	Register(owner)
EndFunction

; listen to the shout key only while endless is on
Function Register(Quest owner) global
	owner.UnregisterForControl("Shout")
	if On()
		owner.RegisterForControl("Shout")
	endif
EndFunction

; the shout key was released after holdTime seconds
Function ShoutReleased(float holdTime) global
	if !On() || holdTime < HoldSeconds() || Utility.IsInMenuMode() || !InBeastForm()
		return
	endif
	Actor player = Game.GetPlayer()
	if OActor.IsInOStim(player)
		return
	endif
	Quest q = WWQuest()
	PlayerWerewolfChangeScript ws = q as PlayerWerewolfChangeScript
	if ws && ws.C03Rampage && ws.C03Rampage.IsRunning()
		Debug.Notification("You can't change back during the rampage.")
		return
	endif
	int n = 0
	while player.IsInKillMove() && n < 50
		Utility.Wait(0.2)
		n += 1
	endwhile
	OBF_Log.Line("OBF", "endless beast form: change back (shout key held " + holdTime + " s)")
	q.SetStage(100)
EndFunction
