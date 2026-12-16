Scriptname OBF_Pairing Hidden
{OStim Beast Form 1.1.4 - Beast Pairing, a lesser power the player gets from the MCM (Settings page). That Guy (Coronerra).
Cast it while aiming at one adult person, then cast it again while aiming at someone in beast form (werewolf, werebear or Vampire Lord), in either order.
The two then start an OStim scene with each other (an NPC-only thread) while the player watches. Casting it on your current pick again clears the pick.
Global functions only, event driven: it runs once per cast and never polls. The first pick is one StorageUtil form value (PapyrusUtil).
Hard rules, checked on both picks at every cast and again on the final actor list right before OStim builds the scene: never a child (vanilla flag,
OStim's own check and the race name: OBF_Detect.IsMinor), never an animal or any creature that is not one of the three beast forms, never the player,
never anyone dead, disabled, in combat, hostile to the player, unloaded or already in a scene.
Records (same FormIDs in OStim_Beast_Form_TWO.esp and OStim_Beast_Form_Merged.esp): MGEF 000860 OBF_PairingEffect, SPEL 000861 OBF_PairingPower.}

string Function FirstKey() global
	return "OBF_PairFirst"
EndFunction

; the Beast Form core plugin that is loaded (the Growl core wins, as in OBF_Main.CoreName)
string Function CoreFile() global
	if OBF_Log.Loaded("OStim_Beast_Form_Merged.esp")
		return "OStim_Beast_Form_Merged.esp"
	elseif OBF_Log.Loaded("OStim_Beast_Form_TWO.esp")
		return "OStim_Beast_Form_TWO.esp"
	endif
	return ""
EndFunction

Spell Function PowerSpell() global
	string f = CoreFile()
	if f == ""
		return None
	endif
	return Game.GetFormFromFile(0x00000861, f) as Spell
EndFunction

bool Function PlayerKnows() global
	Spell sp = PowerSpell()
	return sp && Game.GetPlayer().HasSpell(sp)
EndFunction

; MCM: add or remove the power. Returns whether the player knows it afterwards.
bool Function SetPlayerKnows(bool know) global
	Spell sp = PowerSpell()
	if !sp
		return false
	endif
	Actor p = Game.GetPlayer()
	if know && !p.HasSpell(sp)
		p.AddSpell(sp, true)
		OBF_Log.Line("OBF", "pairing: Beast Pairing power added from the MCM")
	elseif !know && p.HasSpell(sp)
		p.RemoveSpell(sp)
		ClearPick()
		OBF_Log.Line("OBF", "pairing: Beast Pairing power removed from the MCM")
	endif
	return p.HasSpell(sp)
EndFunction

OBF_Main Function Main() global
	string f = CoreFile()
	if f == ""
		return None
	endif
	return Game.GetFormFromFile(0x00000820, f) as OBF_Main
EndFunction

Function Note(string msg) global
	Debug.Notification("Beast Pairing: " + msg)
	OBF_Log.Line("OBF", "pairing: " + msg)
EndFunction

Actor Function FirstPick() global
	if !OBF_Log.HasPapyrusUtil()
		return None
	endif
	return StorageUtil.GetFormValue(None, FirstKey()) as Actor
EndFunction

Function ClearPick() global
	if OBF_Log.HasPapyrusUtil()
		StorageUtil.UnsetFormValue(None, FirstKey())
	endif
EndFunction

; "" = allowed. The same rules for both picks; a person must also be a humanoid NPC, a beast must be one of the three beast forms.
string Function Refuse(Actor a) global
	Actor p = Game.GetPlayer()
	if !a
		return "no one there."
	endif
	if a == p
		return "cast it on others, not yourself."
	endif
	if OBF_Detect.IsMinor(a)
		return "not allowed."
	endif
	if a.IsDead()
		return a.GetDisplayName() + " is dead."
	endif
	if a.IsDisabled() || a.IsDeleted() || !a.Is3DLoaded()
		return "no valid target."
	endif
	if a.IsInCombat() || a.IsHostileToActor(p)
		return a.GetDisplayName() + " is hostile or fighting."
	endif
	if OActor.IsInOStim(a)
		return a.GetDisplayName() + " is already in a scene."
	endif
	if OBF_Detect.KindOf(a) == "none"
		; a person: must be a humanoid NPC. Animals and other creatures never pass.
		Keyword npc = Game.GetFormFromFile(0x00013794, "Skyrim.esm") as Keyword
		if !npc || !a.HasKeyword(npc)
			return a.GetDisplayName() + " isn't a person or a beast."
		endif
	endif
	return ""
EndFunction

; crosshair first; else the nearest allowed actor in front of the player, inside the MCM "Target reach" and aim cone
Actor Function PickTarget(OBF_Main m, Actor exclude) global
	Actor p = Game.GetPlayer()
	Actor cross = Game.GetCurrentCrosshairRef() as Actor
	if cross && cross != p
		return cross
	endif
	float reach = 200.0
	float cone = 60.0
	if m
		reach = m.SearchRadius
		cone = m.TargetCone
	endif
	if cone < 15.0 || cone > 180.0
		cone = 60.0
	endif
	Actor[] found = MiscUtil.ScanCellNPCs(p, reach, None, true)
	if !found
		return None
	endif
	Actor best = None
	float bestDist = reach + 1.0
	int i = 0
	while i < found.Length
		Actor a = found[i]
		if a && a != p && a != exclude && Refuse(a) == ""
			float h = p.GetHeadingAngle(a)
			if h > -cone && h < cone
				float d = p.GetDistance(a)
				if d < bestDist
					best = a
					bestDist = d
				endif
			endif
		endif
		i += 1
	endwhile
	return best
EndFunction

; OBF_PairEffect, once per cast
Function Cast(Actor caster) global
	Actor p = Game.GetPlayer()
	if !caster || caster != p
		return
	endif
	if !OBF_Log.HasPapyrusUtil()
		Note("needs PapyrusUtil.")
		return
	endif
	OBF_Main m = Main()
	Actor first = FirstPick()
	Actor t = PickTarget(m, None)
	if !t
		Note("no one in front of you.")
		return
	endif
	if first && t == first
		ClearPick()
		Note("pick cleared.")
		return
	endif
	string why = Refuse(t)
	if why != ""
		Note(why)
		return
	endif
	if first && Refuse(first) != ""
		; the first pick is no longer usable (left, died, started fighting...): start over with this one
		OBF_Log.Line("OBF", "pairing: first pick " + OBF_Log.Who(first) + " dropped: " + Refuse(first))
		first = None
	endif
	bool tBeast = OBF_Detect.KindOf(t) != "none"
	if !first
		StorageUtil.SetFormValue(None, FirstKey(), t)
		if tBeast
			Note(t.GetDisplayName() + " picked. Now cast it on an adult person.")
		else
			Note(t.GetDisplayName() + " picked. Now cast it on someone in beast form.")
		endif
		return
	endif
	bool fBeast = OBF_Detect.KindOf(first) != "none"
	if fBeast == tBeast
		StorageUtil.SetFormValue(None, FirstKey(), t)
		if tBeast
			Note("you need one person and one beast. " + t.GetDisplayName() + " is your pick now; cast it on an adult person.")
		else
			Note("you need one person and one beast. " + t.GetDisplayName() + " is your pick now; cast it on someone in beast form.")
		endif
		return
	endif
	ClearPick()
	Actor beast = t
	Actor person = first
	if fBeast
		beast = first
		person = t
	endif
	StartPair(beast, person)
EndFunction

Function StartPair(Actor beast, Actor person) global
	Actor[] actors = new Actor[2]
	actors[0] = beast      ; Beast Form's scenes put the beast first
	actors[1] = person
	; last sweep right where the scene is built
	if OBF_Detect.AnyMinor(actors) || OBF_Detect.KindOf(person) != "none" || OBF_Detect.KindOf(beast) == "none"
		Note("not allowed.")
		return
	endif
	if Refuse(beast) != "" || Refuse(person) != ""
		Note("one of them can't be used right now.")
		return
	endif
	if !OActor.VerifyActors(actors)
		Note("OStim says these two can't be used.")
		return
	endif
	string sceneID = OLibrary.GetRandomScene(actors)
	if sceneID == ""
		; packs that put the person first
		actors[0] = person
		actors[1] = beast
		sceneID = OLibrary.GetRandomScene(actors)
	endif
	if sceneID == ""
		Note("no scene installed for " + beast.GetDisplayName() + " and " + person.GetDisplayName() + ".")
		return
	endif
	int builder = OThreadBuilder.Create(actors)
	if builder < 0
		Note("OStim could not create the scene.")
		return
	endif
	Actor[] doms = new Actor[1]
	doms[0] = beast
	OThreadBuilder.SetDominantActors(builder, doms)
	OThreadBuilder.SetStartingAnimation(builder, sceneID)
	OThreadBuilder.NoFurniture(builder)
	int tid = OThreadBuilder.Start(builder)
	if tid < 0
		Note("OStim refused to start the scene.")
		return
	endif
	Note(beast.GetDisplayName() + " and " + person.GetDisplayName() + " are together now.")
	OBF_Log.Line("OBF", "pairing: thread " + tid + ", scene " + sceneID + ", " + OBF_Log.Who(beast) + " with " + OBF_Log.Who(person))
EndFunction
