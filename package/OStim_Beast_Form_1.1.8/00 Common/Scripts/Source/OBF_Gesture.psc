Scriptname OBF_Gesture Hidden
{OStim Beast Form 1.1.4 - gesture start key helpers (default OFF in the MCM). That Guy (Coronerra).
Tap = normal start. Hold the key and press a direction key = start a scene from that category. Double tap = also bring the nearest eligible follower.
The four direction keys (arrow keys, or W A S D from 1.1.4) are registered only while the start key is held (OBF_Main) and are never used to disable
player controls, so there is no control state to get stuck.
Category data: Data/SKSE/Plugins/StorageUtilData/OStimBeastForm/directions.json, per slot up/down/left/right: "<slot>_actions" (OStim action types, CSV) and "<slot>_label".
1.1.4: by default a category steps through its fitting scenes in order (CycleScene); the MCM can switch back to random (PickScene, avoids the one just played).}

; wasd = false: arrow keys (DX 200 / 208 / 203 / 205); true: W / S / A / D (DX 17 / 31 / 30 / 32)
int Function SlotOfKey(int keyCode, bool wasd = false) global
	if wasd
		if keyCode == 17
			return 1 ; W = up
		elseif keyCode == 31
			return 2 ; S = down
		elseif keyCode == 30
			return 3 ; A = left
		elseif keyCode == 32
			return 4 ; D = right
		endif
		return 0
	endif
	if keyCode == 200
		return 1 ; up
	elseif keyCode == 208
		return 2 ; down
	elseif keyCode == 203
		return 3 ; left
	elseif keyCode == 205
		return 4 ; right
	endif
	return 0
EndFunction

int Function KeyOfSlot(int slot, bool wasd = false) global
	if wasd
		if slot == 1
			return 17
		elseif slot == 2
			return 31
		elseif slot == 3
			return 30
		endif
		return 32
	endif
	if slot == 1
		return 200
	elseif slot == 2
		return 208
	elseif slot == 3
		return 203
	endif
	return 205
EndFunction

; shown in the MCM next to each category
string Function KeyName(int slot, bool wasd) global
	if wasd
		if slot == 1
			return "W"
		elseif slot == 2
			return "S"
		elseif slot == 3
			return "A"
		endif
		return "D"
	endif
	return SlotName(slot) + " arrow"
EndFunction

string Function SlotName(int slot) global
	if slot == 1
		return "up"
	elseif slot == 2
		return "down"
	elseif slot == 3
		return "left"
	endif
	return "right"
EndFunction

int Function SlotFromName(string s) global
	int i = 1
	while i <= 4
		if SlotName(i) == s
			return i
		endif
		i += 1
	endwhile
	return 0
EndFunction

string Function Actions(int slot) global
	string f = "OStimBeastForm/directions"
	if OBF_Log.HasPapyrusUtil() && JsonUtil.JsonExists(f)
		string s = JsonUtil.GetStringValue(f, SlotName(slot) + "_actions", "")
		if s != ""
			return s
		endif
	endif
	if slot == 1
		return "vaginalsex"
	elseif slot == 2
		return "analsex"
	elseif slot == 3
		return "blowjob,cunnilingus"
	endif
	return "handjob,footjob"
EndFunction

; shown in the MCM. A label that is still a [[placeholder]] marker (or empty) falls back to a neutral name.
string Function Label(int slot) global
	string f = "OStimBeastForm/directions"
	if OBF_Log.HasPapyrusUtil() && JsonUtil.JsonExists(f)
		string s = JsonUtil.GetStringValue(f, SlotName(slot) + "_label", "")
		if s != "" && StringUtil.Find(s, "[[") < 0
			return s
		endif
	endif
	return "Category " + slot + " (" + SlotName(slot) + ")"
EndFunction

; ---------- 1.1.4: cycle in order (default) ----------
; OStim has no call that lists every scene fitting a set of actors, so the list is built from what it does offer: one fitting scene of the category
; (GetRandomSceneWithAnyActionCSV), then every scene within 3 navigation steps of it that also fits these actors (GetScenesInRange checks the actor
; requirements), keeping the ones with the same actor count, no transition and at least one of the category's actions. The next scene is the first one,
; in name order, after the scene this category played last for this form and actor count; after the last name it wraps to the first.
; One native list and at most 128 entries per key press, no loops over the whole library, nothing polled. The last scene per category is one
; StorageUtil string.
string Function CycleKey(int count, int slot, string kind) global
	return "OBF_Cycle_" + kind + "_" + count + "_" + SlotName(slot)
EndFunction

Function CycleRemember(int count, int slot, string kind, string sceneID) global
	if OBF_Log.HasPapyrusUtil() && slot >= 1 && slot <= 4 && sceneID != ""
		StorageUtil.SetStringValue(None, CycleKey(count, slot, kind), sceneID)
	endif
EndFunction

bool Function CycleFits(string id, int count, string csv) global
	return id != "" && OMetadata.GetActorCount(id) == count && !OMetadata.IsTransition(id) && OMetadata.FindAnyActionCSV(id, csv) >= 0
EndFunction

string Function CycleScene(Actor[] actors, int slot, string kind) global
	if slot < 1 || slot > 4 || !actors
		return OLibrary.GetRandomScene(actors)
	endif
	string csv = Actions(slot)
	string seed = OLibrary.GetRandomSceneWithAnyActionCSV(actors, csv)
	if seed == "" || !OBF_Log.HasPapyrusUtil()
		return seed
	endif
	string last = StorageUtil.GetStringValue(None, CycleKey(actors.Length, slot, kind), "")
	string[] near = OLibrary.GetScenesInRange(seed, actors, 3)
	int n = 0
	if near
		n = near.Length
	endif
	if n > 128
		n = 128
	endif
	; the fitting scenes, plus the last one played as a marker, sorted by name (PapyrusUtil.SortStringArray)
	string[] list = PapyrusUtil.StringArray(n + 2)
	int c = 0
	list[c] = seed
	c += 1
	int i = 0
	while i < n
		string s = near[i]
		if s != seed && list.Find(s) < 0 && CycleFits(s, actors.Length, csv)
			list[c] = s
			c += 1
		endif
		i += 1
	endwhile
	if last == ""
		list = PapyrusUtil.ResizeStringArray(list, c)
		PapyrusUtil.SortStringArray(list)
		return list[0]
	endif
	list[c] = last
	c += 1
	list = PapyrusUtil.ResizeStringArray(list, c)
	PapyrusUtil.SortStringArray(list)
	; the entry right after the marker (and any copy of it); past the end, wrap to the first entry that is not the marker
	int j = list.Find(last)
	if j < 0
		j = 0
	endif
	while j < c && list[j] == last
		j += 1
	endwhile
	if j < c
		return list[j]
	endif
	j = 0
	while j < c && list[j] == last
		j += 1
	endwhile
	if j < c
		return list[j]
	endif
	return last ; the only fitting scene
EndFunction

; random mode: a fitting scene for these actors in the slot's category, different from "avoid" when OStim has another
string Function PickScene(Actor[] actors, int slot, string avoid) global
	if slot < 1 || slot > 4
		return OLibrary.GetRandomScene(actors)
	endif
	string csv = Actions(slot)
	string first = ""
	int tries = 0
	while tries < 5
		string s = OLibrary.GetRandomSceneWithAnyActionCSV(actors, csv)
		if s != ""
			if s != avoid
				return s
			endif
			first = s
		endif
		tries += 1
	endwhile
	return first
EndFunction

; nearest teammate who could join: alive, loaded, free, adult by every check. "exclude" is the main partner. None if nobody fits.
Actor Function NearestFollower(Actor player, Actor exclude, float radius) global
	Actor[] found = MiscUtil.ScanCellNPCs(player, radius, None, true)
	if !found
		return None
	endif
	Actor best = None
	float bestDist = radius + 1.0
	int i = 0
	while i < found.Length
		Actor a = found[i]
		if a && a != player && a != exclude && a.IsPlayerTeammate() && !a.IsDead() && a.Is3DLoaded() && !a.IsDisabled() && !a.IsDeleted() && !a.IsInCombat() && !OActor.IsInOStim(a) && !OBF_Detect.IsMinor(a)
			float d = player.GetDistance(a)
			if d < bestDist
				best = a
				bestDist = d
			endif
		endif
		i += 1
	endwhile
	return best
EndFunction
