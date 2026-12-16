Scriptname OBF_Blood Hidden
{OStim Beast Form 1.1.5: Beast Blood (MCM page). Global functions only; settings and state live in PapyrusUtil StorageUtil, so no plugin
record and no new property was added. That Guy (Coronerra).
- Catching it: after a scene with a werewolf, werebear or Vampire Lord, each adult partner who is not a beast may catch lycanthropy or
  vampirism (chance per kind). NPCs: they become a werewolf / werebear / vampire in the game's own factions, are remembered by Beast Form
  and told to SkyrimNet. The player (only with "You can catch it"): the Beast Form power from a werewolf or werebear, Sanguinare Vampiris
  (the game's own disease, three days, a Cure Disease potion stops it) from a Vampire Lord.
- Bitch in Heat (as O'Deadly did it): during a two-person scene in the wilds between a male beast and a human, the sounds and the scent
  carry; with the MCM chance 1 to 3 friendly werewolves (werebears too on Growl, MCM) or Vampire Lords come, walk up and join in one
  group scene. Your own scenes and NPC scenes near you (MCM). Optionally they wait for your OK (start key).
- Call the Blood: a power you have while anyone you infected lives; cast it at one of them to change them, or back.
- Changing at will: NPCs who caught it can change into their beast form and back when asked through SkyrimNet (MCM, on by default).
Children, creatures and anyone dead are never touched; essential NPCs only with the MCM option on. If O'Deadly Beasts is installed, both features step aside.}

; ---------- settings ----------
int Function GetI(string k, int def) global
	if !OBF_Log.HasPapyrusUtil()
		return def
	endif
	return StorageUtil.GetIntValue(None, "OBF_Blood_" + k, def)
EndFunction

Function SetI(string k, int v) global
	if OBF_Log.HasPapyrusUtil()
		StorageUtil.SetIntValue(None, "OBF_Blood_" + k, v)
	endif
EndFunction

bool Function CatchOn() global
	return GetI("CatchOn", 0) != 0
EndFunction
int Function WolfChance() global
	return GetI("WolfChance", 10)
EndFunction
int Function VampChance() global
	return GetI("VampChance", 10)
EndFunction
bool Function PlayerCanCatch() global
	return GetI("PlayerCatch", 0) != 0
EndFunction
bool Function ProtectFollowers() global
	return GetI("Protect", 1) != 0
EndFunction
; 1.1.7: off by default; essential NPCs (most followers, spouses, quest NPCs) may catch it, at the player's own risk
bool Function EssentialCanCatch() global
	return GetI("EssentialCatch", 0) != 0
EndFunction
int Function Cap() global
	return GetI("Cap", 10)
EndFunction
bool Function Notify() global
	return GetI("Notify", 1) != 0
EndFunction
bool Function HeatOn() global
	return GetI("HeatOn", 0) != 0
EndFunction
int Function HeatChance() global
	return GetI("HeatChance", 15)
EndFunction
int Function HeatJoin() global
	return GetI("HeatJoin", 0)      ; 0 = random 1-3
EndFunction

bool Function StepAside() global
	return OBF_Log.Loaded("ODeadlyBeasts.esp")
EndFunction

; ---------- kinds: 1 werewolf, 2 Vampire Lord, 3 werebear ----------
int Function KindNum(Actor a) global
	string k = OBF_Detect.KindOf(a)
	if k == "werewolf"
		return 1
	elseif k == "vampirelord"
		return 2
	elseif k == "werebear"
		return 3
	endif
	return 0
EndFunction

string Function Disease(int kind) global
	if kind == 2
		return "vampirism"
	endif
	return "lycanthropy"
EndFunction

string Function Being(int kind) global
	if kind == 2
		return "a vampire"
	elseif kind == 3
		return "a werebear"
	endif
	return "a werewolf"
EndFunction

string Function FormWord(int kind) global
	if kind == 2
		return "Vampire Lord"
	elseif kind == 3
		return "werebear"
	endif
	return "werewolf"
EndFunction

bool Function SNet() global
	return OBF_Log.Loaded("SkyrimNet.esp")
EndFunction

Function Tell(string text, Actor a, Actor b) global
	if SNet()
		SkyrimNetApi.RegisterPersistentEvent(text, a, b)
	endif
EndFunction

Function Note(string text) global
	if Notify()
		Debug.Notification(text)
	endif
EndFunction

bool Function Person(Actor a) global
	if !a || a.IsDead() || a.IsDisabled() || OBF_Detect.IsMinor(a)
		return false
	endif
	Keyword npc = Game.GetFormFromFile(0x00013794, "Skyrim.esm") as Keyword
	return npc && a.HasKeyword(npc)
EndFunction

bool Function PlayerHasIt() global
	GlobalVariable ww = Game.GetFormFromFile(0x000ED06C, "Skyrim.esm") as GlobalVariable   ; PlayerIsWerewolf
	GlobalVariable vp = Game.GetFormFromFile(0x000ED06D, "Skyrim.esm") as GlobalVariable   ; PlayerIsVampire
	return (ww && ww.GetValue() >= 1.0) || (vp && vp.GetValue() >= 1.0)
EndFunction

; 1.1.7: only Beast Form's own record counts. The werewolf / vampire factions stayed behind after "Forget all", so a forgotten NPC
; could never catch it again ("already has it"); an NPC already in those factions (Aela, a vampire) can now catch it and be tracked.
bool Function NpcHasIt(Actor a) global
	return StorageUtil.GetIntValue(a, "OBF_BeastBlood", 0) > 0
EndFunction

; "" = may catch it, else the reason (for the log)
string Function WhyNot(Actor a) global
	Actor player = Game.GetPlayer()
	if a == player
		if !PlayerCanCatch()
			return "'You can catch it' is off"
		elseif PlayerHasIt()
			return "you already have it"
		endif
		return ""
	endif
	if !Person(a)
		return "not an adult person"
	endif
	if a.IsEssential() && !EssentialCanCatch()
		return "essential (MCM: Essential NPCs can catch it is off)"
	endif
	if NpcHasIt(a)
		return "already has it"
	endif
	if ProtectFollowers()
		Faction cf = Game.GetFormFromFile(0x0005C84E, "Skyrim.esm") as Faction   ; CurrentFollowerFaction
		if (cf && a.GetFactionRank(cf) >= 0) || a.GetRelationshipRank(player) >= 4
			return "follower or spouse (protected)"
		endif
	endif
	if StorageUtil.FormListCount(None, "OBF_BloodInfected") >= Cap()
		return "limit of " + Cap() + " reached"
	endif
	return ""
EndFunction

; ---------- catching it: called at the end of every OStim thread ----------
Function SceneEnded(Actor[] acts) global
	if !CatchOn() || !acts || acts.Length < 2 || !OBF_Log.HasPapyrusUtil()
		return
	endif
	if StepAside()
		OBF_Log.Line("BLOOD", "catching it: O'Deadly Beasts is installed, it handles this")
		return
	endif
	; the strongest carrier in the scene (a Vampire Lord's chance or a werewolf's / werebear's)
	Actor src = None
	int sk = 0
	int best = -1
	int i = 0
	while i < acts.Length
		int k = KindNum(acts[i])
		if k > 0
			int c = WolfChance()
			if k == 2
				c = VampChance()
			endif
			if c > best
				best = c
				sk = k
				src = acts[i]
			endif
		endif
		i += 1
	endwhile
	if !src || best <= 0
		return
	endif
	i = 0
	while i < acts.Length
		Actor a = acts[i]
		if a && KindNum(a) == 0
			string why = WhyNot(a)
			if why != ""
				OBF_Log.Line("BLOOD", a.GetDisplayName() + " can't catch " + Disease(sk) + ": " + why)
			else
				int r = Utility.RandomInt(0, 99)
				if r < best
					Infect(a, sk, src)
				else
					OBF_Log.Line("BLOOD", a.GetDisplayName() + " did not catch " + Disease(sk) + " (rolled " + r + ", needed under " + best + ")")
				endif
			endif
		endif
		i += 1
	endwhile
EndFunction

; 1.1.7: what catching it feels like, for SkyrimNet (names come from the game; he/she from the partner's sex)
string Function Feeling(Actor a, int kind, Actor src) global
	string an = a.GetDisplayName()
	string sn = src.GetDisplayName()
	string her = "his"
	string she = "he"
	ActorBase ab = a.GetLeveledActorBase()
	if !ab
		ab = a.GetActorBase()
	endif
	if ab && ab.GetSex() == 1
		her = "her"
		she = "she"
	endif
	string fill = "As " + sn + "'s hot seed fills " + an + ", " + an + " feels a feverish heat "
	if kind == 2
		return sn + "'s cold seed fills " + an + ", and a chill spreads through " + her + " veins. " + an + "'s heartbeat slows, and a thirst " + she + " has never felt before begins to stir."
	elseif her == "her"
		return fill + "spread from her womb through her whole body. Something wild wakes in her blood, and she knows she is changing."
	endif
	return fill + "burn through his body. Something wild wakes in his blood, and he knows he is changing."
EndFunction

Function Infect(Actor a, int kind, Actor src) global
	Actor player = Game.GetPlayer()
	string an = a.GetDisplayName()
	string sn = src.GetDisplayName()
	if a == player
		if kind == 2
			Spell sv = Game.GetFormFromFile(0x000B8780, "Skyrim.esm") as Spell     ; DiseaseSanguinareVampiris
			if sv
				player.AddSpell(sv, false)
			endif
			Note("You caught Sanguinare Vampiris from " + sn + ".")
			Tell(sn + ", a Vampire Lord, fucked Sanguinare Vampiris into " + an + ". " + an + " will turn into a vampire in about three days unless it is cured.", player, src)
			Tell(Feeling(player, kind, src), player, src)
		else
			Spell bf = Game.GetFormFromFile(0x00092C48, "Skyrim.esm") as Spell     ; WerewolfChange (Beast Form power)
			if bf && !player.HasSpell(bf)
				player.AddSpell(bf, false)
			endif
			GlobalVariable ww = Game.GetFormFromFile(0x000ED06C, "Skyrim.esm") as GlobalVariable
			if ww
				ww.SetValue(1.0)
			endif
			Note("The beast blood has taken you. You can change into a werewolf.")
			Tell(sn + " is " + Being(kind) + " and fucked the beast blood into " + an + ". " + an + " is a werewolf now.", player, src)
			Tell(Feeling(player, kind, src), player, src)
		endif
		OBF_Log.Line("BLOOD", "you caught " + Disease(kind) + " from " + sn)
		return
	endif
	if kind == 2
		Faction vf = Game.GetFormFromFile(0x00027242, "Skyrim.esm") as Faction    ; VampireFaction
		if vf && !a.IsInFaction(vf)
			a.AddToFaction(vf)
			StorageUtil.SetIntValue(a, "OBF_AddedFaction", 1)    ; 1.1.7: so Forget all takes it away again
		endif
	else
		Faction wf = Game.GetFormFromFile(0x00043594, "Skyrim.esm") as Faction    ; WerewolfFaction
		if wf && !a.IsInFaction(wf)
			a.AddToFaction(wf)
			StorageUtil.SetIntValue(a, "OBF_AddedFaction", 1)    ; 1.1.7: so Forget all takes it away again
		endif
	endif
	StorageUtil.SetIntValue(a, "OBF_BeastBlood", kind)
	StorageUtil.SetFormValue(a, "OBF_BeastBloodFrom", src)
	StorageUtil.SetStringValue(a, "OBF_BeastBloodName", sn)      ; for the SkyrimNet profile
	StorageUtil.FormListAdd(None, "OBF_BloodInfected", a, false)
	if src == player
		Note(an + " caught " + Disease(kind) + " from you.")
	elseif a.GetDistance(player) < 3000.0
		Note(an + " caught " + Disease(kind) + " from " + sn + ".")
	endif
	Tell(an + " is " + Being(kind) + " now. " + sn + " fucked " + Disease(kind) + " into " + an + ", and " + an + " knows it was " + sn + " who did it.", a, src)
	Tell(Feeling(a, kind, src), a, src)
	OBF_Log.Line("BLOOD", an + " caught " + Disease(kind) + " from " + sn + " (" + StorageUtil.FormListCount(None, "OBF_BloodInfected") + " of " + Cap() + ")")
	PowerSync()
EndFunction

; MCM: forget everyone Beast Form infected (they keep their factions; the count starts over)
Function ForgetAll() global
	int n = StorageUtil.FormListCount(None, "OBF_BloodInfected")
	int i = 0
	while i < n
		Form f = StorageUtil.FormListGet(None, "OBF_BloodInfected", i)
		if f
			ChangeBack(f as Actor)
			if StorageUtil.GetIntValue(f, "OBF_AddedFaction", 0) == 1 && (f as Actor)
				int k = StorageUtil.GetIntValue(f, "OBF_BeastBlood", 0)
				Faction fac = Game.GetFormFromFile(0x00043594, "Skyrim.esm") as Faction
				if k == 2
					fac = Game.GetFormFromFile(0x00027242, "Skyrim.esm") as Faction
				endif
				if fac
					(f as Actor).RemoveFromFaction(fac)
				endif
			endif
			StorageUtil.UnsetIntValue(f, "OBF_AddedFaction")
			StorageUtil.UnsetStringValue(f, "OBF_BeastBloodName")
			StorageUtil.UnsetIntValue(f, "OBF_BeastBlood")
			StorageUtil.UnsetFormValue(f, "OBF_BeastBloodFrom")
		endif
		i += 1
	endwhile
	StorageUtil.FormListClear(None, "OBF_BloodInfected")
	OBF_Log.Line("BLOOD", "forgot " + n + " infected NPC(s)")
	PowerSync()
EndFunction

; ---------- changing at will (SkyrimNet) ----------
; 1.1.5 (as O'Deadly did it): an NPC who caught it from Beast Blood can change into their beast form and back when you ask them through
; SkyrimNet (actions TransformToBeast / TransformBack in the coronerra.beastform_blood pack), or on their own when it truly fits.
; They stay changed until they change back. Per-actor StorageUtil: OBF_BeastBlood kind, OBF_BeastNow 1 while changed, OBF_OwnRace,
; OBF_OwnSkin (actors with their own skin get the beast skin while changed, as O'Deadly did).
bool Function FormsOn() global
	return GetI("Forms", 1) != 0
EndFunction

; the global the SkyrimNet actions check: on, SkyrimNet loaded, O'Deadly Beasts not installed
Function SyncForms() global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if FormsOn() && SNet() && !StepAside()
		StorageUtil.SetIntValue(None, "OBF_Blood_FormsLive", 1)
	else
		StorageUtil.UnsetIntValue(None, "OBF_Blood_FormsLive")
	endif
EndFunction

Race Function BeastRace(int kind) global
	if kind == 2
		return Game.GetFormFromFile(0x0000283A, "Dawnguard.esm") as Race       ; DLC1VampireBeastRace
	elseif kind == 3 && OBF_Log.Loaded("Dragonborn.esm")
		return Game.GetFormFromFile(0x0001E17B, "Dragonborn.esm") as Race      ; DLC2WerebearBeastRace
	endif
	return Game.GetFormFromFile(0x000CDD84, "Skyrim.esm") as Race               ; WerewolfBeastRace
EndFunction

ActorBase Function SkinBase(Actor a) global
	ActorBase ab = a.GetLeveledActorBase()
	if !ab
		ab = a.GetActorBase()
	endif
	return ab
EndFunction

; SkyrimNet action: only while "change at will" is live
bool Function ChangeTo(Actor a) global
	if !a || !OBF_Log.HasPapyrusUtil() || StorageUtil.GetIntValue(None, "OBF_Blood_FormsLive", 0) == 0
		return false
	endif
	return DoChange(a)
EndFunction

bool Function DoChange(Actor a) global
	if !a || !OBF_Log.HasPapyrusUtil() || StepAside()
		return false
	endif
	int kind = StorageUtil.GetIntValue(a, "OBF_BeastBlood", 0)
	if kind <= 0 || a.IsDead() || a.IsOnMount() || OActor.IsInOStim(a) || KindNum(a) > 0 || OBF_Detect.IsMinor(a)
		OBF_Log.Line("BLOOD", "change: " + a.GetDisplayName() + " can't change now (not infected, mounted, in a scene or already changed)")
		return false
	endif
	Race r = BeastRace(kind)
	if !r
		return false
	endif
	if a.GetSitState() != 0
		Debug.SendAnimationEvent(a, "IdleForceDefaultState")
	endif
	StorageUtil.SetFormValue(a, "OBF_OwnRace", a.GetRace())
	ActorBase ab = SkinBase(a)
	Armor beast = r.GetSkin()
	if ab && ab.GetSkin() && ab.GetSkin() != beast
		StorageUtil.SetFormValue(a, "OBF_OwnSkin", ab.GetSkin())
		ab.SetSkin(beast)                ; before SetRace, so the new 3D uses the beast skin
	endif
	; 1.1.7: clothes and armor have no beast-race version, so a dressed NPC changed with only a head showing. Take off everything
	; worn (like the game does for a werewolf player) and remember it, so it goes back on when they change back.
	StorageUtil.FormListClear(a, "OBF_OwnWorn")
	int slot = 0
	while slot < 32
		Armor worn = a.GetWornForm(Math.LeftShift(1, slot)) as Armor
		if worn && worn != beast && StorageUtil.FormListFind(a, "OBF_OwnWorn", worn) < 0
			StorageUtil.FormListAdd(a, "OBF_OwnWorn", worn)
		endif
		slot += 1
	endwhile
	Form wr = a.GetEquippedWeapon(false)
	Form wl = a.GetEquippedWeapon(true)
	StorageUtil.SetFormValue(a, "OBF_OwnWeaponR", wr)
	StorageUtil.SetFormValue(a, "OBF_OwnWeaponL", wl)
	StorageUtil.SetFormValue(a, "OBF_OwnSpellL", a.GetEquippedSpell(0))     ; spells in hand (staves are weapons, saved above)
	StorageUtil.SetFormValue(a, "OBF_OwnSpellR", a.GetEquippedSpell(1))
	a.UnequipAll()
	a.SetRace(r)
	a.QueueNiNodeUpdate()
	StorageUtil.SetIntValue(a, "OBF_BeastNow", 1)
	; 1.1.7: some NPCs (custom bodies or skins) changed with only a head. If the beast skin is not worn in the body slot after the
	; change, put it on as an item, the way the aroused bodies go on; it comes off again when they change back.
	Utility.Wait(1.0)
	Form body = a.GetWornForm(0x00000004)
	string had = "nothing"
	if body
		had = body.GetName() + " " + body.GetFormID()
	endif
	if beast && body != beast
		if a.GetItemCount(beast) == 0
			a.AddItem(beast, 1, true)
		endif
		a.EquipItem(beast, true, true)
		StorageUtil.SetIntValue(a, "OBF_SkinItem", 1)
		Utility.Wait(0.5)
		a.QueueNiNodeUpdate()
	endif
	; 1.1.7: a woman with Her Werewolf's body needs its female skeleton (its breast bones), which an NPC who changes race in place does
	; not get; disabling and enabling her rebuilds her 3D with the race's skeleton, like a fresh load.
	; Only for a woman in werewolf form (not werebear / Vampire Lord) and only when Her Werewolf's breast bones are really missing.
	if HerWerewolfWoman(a) && !NetImmerse.HasNode(a, "WW L Breast", false)
		a.Disable(false)
		Utility.Wait(0.2)
		a.Enable(false)
		Utility.Wait(0.5)
		OBF_Log.Line("BLOOD", "change: " + a.GetDisplayName() + " 3D rebuilt for Her Werewolf's female skeleton")
	endif
	if HerWerewolfWoman(a)
		HerHead(a, true, "changed")
	endif
	OBF_Log.Line("BLOOD", "change: " + a.GetDisplayName() + " body slot after the change: " + had + " | base skin " + ab.GetSkin() + " | beast skin " + beast + " | skin put on as an item " + (StorageUtil.GetIntValue(a, "OBF_SkinItem", 0) == 1) + " | body slot now " + a.GetWornForm(0x00000004))
	OBF_Log.Line("BLOOD", "change: " + a.GetDisplayName() + " changed into a " + FormWord(kind))
	return true
EndFunction

bool Function ChangeBack(Actor a) global
	if !a || !OBF_Log.HasPapyrusUtil() || StorageUtil.GetIntValue(a, "OBF_BeastNow", 0) == 0 || OActor.IsInOStim(a)
		return false
	endif
	Race own = StorageUtil.GetFormValue(a, "OBF_OwnRace") as Race
	if !own
		own = a.GetActorBase().GetRace()
	endif
	Armor skin = StorageUtil.GetFormValue(a, "OBF_OwnSkin") as Armor
	ActorBase ab = SkinBase(a)
	if StorageUtil.GetIntValue(a, "OBF_SkinItem", 0) == 1
		Race br = a.GetRace()
		Armor bs = None
		if br
			bs = br.GetSkin()
		endif
		if bs
			a.UnequipItem(bs, false, true)
			a.RemoveItem(bs, a.GetItemCount(bs), true)
		endif
		StorageUtil.UnsetIntValue(a, "OBF_SkinItem")
	endif
	if skin && ab
		ab.SetSkin(skin)
	endif
	if StorageUtil.GetIntValue(a, "OBF_HerHeadHidden", 0) == 1
		HerHead(a, false, "changing back")
	endif
	if own && KindNum(a) > 0
		a.SetRace(own)
		a.QueueNiNodeUpdate()
		if !a.IsDead()
			a.EvaluatePackage()
		endif
	endif
	bool alive = !a.IsDead()   ; a body changed back keeps its clothes for looting; weapons and spells only go back in a living hand
	int n = StorageUtil.FormListCount(a, "OBF_OwnWorn")
	int i = 0
	while i < n
		Armor it = StorageUtil.FormListGet(a, "OBF_OwnWorn", i) as Armor
		if it && a.GetItemCount(it) > 0
			a.EquipItem(it, false, true)
		endif
		i += 1
	endwhile
	StorageUtil.FormListClear(a, "OBF_OwnWorn")
	Weapon w1 = StorageUtil.GetFormValue(a, "OBF_OwnWeaponR") as Weapon
	Weapon w2 = StorageUtil.GetFormValue(a, "OBF_OwnWeaponL") as Weapon
	if alive && w1 && a.GetItemCount(w1) > 0
		a.EquipItemEx(w1, 1, false, true)
	endif
	if alive && w2 && a.GetItemCount(w2) > 0
		a.EquipItemEx(w2, 2, false, true)
	endif
	StorageUtil.UnsetFormValue(a, "OBF_OwnWeaponR")
	StorageUtil.UnsetFormValue(a, "OBF_OwnWeaponL")
	Spell s0 = StorageUtil.GetFormValue(a, "OBF_OwnSpellL") as Spell
	Spell s1 = StorageUtil.GetFormValue(a, "OBF_OwnSpellR") as Spell
	if alive && s0 && a.HasSpell(s0)
		a.EquipSpell(s0, 0)
	endif
	if alive && s1 && a.HasSpell(s1)
		a.EquipSpell(s1, 1)
	endif
	StorageUtil.UnsetFormValue(a, "OBF_OwnSpellL")
	StorageUtil.UnsetFormValue(a, "OBF_OwnSpellR")
	StorageUtil.UnsetIntValue(a, "OBF_BeastNow")
	StorageUtil.UnsetFormValue(a, "OBF_OwnRace")
	StorageUtil.UnsetFormValue(a, "OBF_OwnSkin")
	OBF_Log.Line("BLOOD", "change: " + a.GetDisplayName() + " changed back")
	return true
EndFunction

; game load: a skin swap is not saved by the game, so it goes back on for anyone still changed; anyone changed back by something else
; is cleared. Once, NPCs O'Deadly Beasts turned (when it is no longer installed) are taken over, so they keep their blood.
Function FormsOnLoad() global
	SyncForms()
	if !StepAside() && StorageUtil.GetIntValue(None, "OBF_Blood_TookODB", 0) == 0
		StorageUtil.SetIntValue(None, "OBF_Blood_TookODB", 1)
		Form[] objs = StorageUtil.debug_AllIntObjs()
		int j = 0
		while objs && j < objs.Length
			Actor o = objs[j] as Actor
			int k = 0
			if o
				k = StorageUtil.GetIntValue(o, "ODS_BeastKind", 0)
			endif
			if o && k > 0 && StorageUtil.GetIntValue(o, "OBF_BeastBlood", 0) == 0 && !o.IsDead()
				StorageUtil.SetIntValue(o, "OBF_BeastBlood", k)
				StorageUtil.SetStringValue(o, "OBF_BeastBloodName", StorageUtil.GetStringValue(o, "ODS_BeastFrom", ""))
				StorageUtil.FormListAdd(None, "OBF_BloodInfected", o, false)
				if KindNum(o) > 0
					StorageUtil.SetIntValue(o, "OBF_BeastNow", 1)
				endif
				OBF_Log.Line("BLOOD", "took over " + o.GetDisplayName() + " (turned by O'Deadly Beasts): " + FormWord(k))
			endif
			j += 1
		endwhile
	endif
	int n = StorageUtil.FormListCount(None, "OBF_BloodInfected")
	int i = 0
	while i < n
		Actor a = StorageUtil.FormListGet(None, "OBF_BloodInfected", i) as Actor
		if a && StorageUtil.GetIntValue(a, "OBF_BeastNow", 0) != 0
			if KindNum(a) == 0
				StorageUtil.UnsetIntValue(a, "OBF_BeastNow")
				StorageUtil.UnsetFormValue(a, "OBF_OwnSkin")
				StorageUtil.UnsetFormValue(a, "OBF_OwnRace")
			elseif StorageUtil.GetFormValue(a, "OBF_OwnSkin")
				ActorBase ab = SkinBase(a)
				if ab
					ab.SetSkin(a.GetRace().GetSkin())
					a.QueueNiNodeUpdate()
				endif
			endif
			if HerWerewolfWoman(a)
				HerHead(a, true, "game load")
			endif
		endif
		i += 1
	endwhile
EndFunction

; ---------- 1.1.7: Her Werewolf's body has its own head (shell, eyes, mouth) ----------
; Beast Form's werewolf race adds a werewolf head too, so a woman with Her Werewolf's body got two heads. Hide the race's head on her.
bool Function HerWerewolfWoman(Actor a) global
	if !a || Game.GetModByName("OStim Beast Form - Her Werewolf.esp") == 255
		return false
	endif
	Race ww = Game.GetFormFromFile(0x000CDD84, "Skyrim.esm") as Race
	ActorBase ab = a.GetLeveledActorBase()
	if !ab
		ab = a.GetActorBase()
	endif
	return ab && ab.GetSex() == 1 && a.GetRace() == ww
EndFunction

Function HerHead(Actor a, bool hide, string why) global
	if !a || SKSE.GetPluginVersion("powerofthree's Papyrus Extender") <= 0
		return
	endif
	if hide
		Utility.Wait(0.5)
	endif
	if !a.Is3DLoaded()
		return
	endif
	PO3_SKSEFunctions.ToggleChildNode(a, "BSFaceGenNiNodeSkinned", hide)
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
		if NetImmerse.HasNode(a, parts[i], false)
			PO3_SKSEFunctions.ToggleChildNode(a, parts[i], hide)
		endif
		i += 1
	endwhile
	float alpha = 1.0
	if hide
		alpha = 0.0
	endif
	int ty = 0
	while ty <= 2
		PO3_SKSEFunctions.SetHeadPartAlpha(a, ty, alpha)
		ty += 1
	endwhile
	if hide
		StorageUtil.SetIntValue(a, "OBF_HerHeadHidden", 1)
	else
		StorageUtil.UnsetIntValue(a, "OBF_HerHeadHidden")
	endif
	OBF_Log.Line("BLOOD", a.GetDisplayName() + ": werewolf race head hidden " + OBF_Log.YesNo(hide) + " for Her Werewolf's own head (" + why + ")")
EndFunction

; ---------- Call the Blood (power) ----------
; 1.1.5: works without SkyrimNet. The player has the power while anyone Beast Form infected is alive (MCM, on by default): aim at one
; of them and cast to change them into their beast form or back; with no one aimed at, the nearest one within reach changes.
bool Function PowerOn() global
	return GetI("Power", 1) != 0
EndFunction

Spell Function PowerSpell() global
	string f = OBF_Pairing.CoreFile()
	if f == ""
		return None
	endif
	return Game.GetFormFromFile(0x00000863, f) as Spell     ; OBF_BloodCallPower
EndFunction

int Function LivingInfected() global
	int n = StorageUtil.FormListCount(None, "OBF_BloodInfected")
	int c = 0
	int i = 0
	while i < n
		Actor a = StorageUtil.FormListGet(None, "OBF_BloodInfected", i) as Actor
		if a && !a.IsDead()
			c += 1
		endif
		i += 1
	endwhile
	return c
EndFunction

; give or take the power: on in the MCM, not stepping aside for O'Deadly Beasts, and someone infected alive
Function PowerSync() global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	Spell sp = PowerSpell()
	if !sp
		return
	endif
	Actor p = Game.GetPlayer()
	bool want = PowerOn() && !StepAside() && LivingInfected() > 0
	if want && !p.HasSpell(sp)
		p.AddSpell(sp, false)
		Note("You can call the blood of those you turned (power: Call the Blood).")
		OBF_Log.Line("BLOOD", "power: Call the Blood added")
	elseif !want && p.HasSpell(sp)
		p.RemoveSpell(sp)
		OBF_Log.Line("BLOOD", "power: Call the Blood removed (no one infected, or switched off)")
	endif
EndFunction

Function PowerCast(Actor caster) global
	if caster != Game.GetPlayer() || !OBF_Log.HasPapyrusUtil()
		return
	endif
	Actor t = Game.GetCurrentCrosshairRef() as Actor
	if t && StorageUtil.GetIntValue(t, "OBF_BeastBlood", 0) <= 0
		t = None
	endif
	if !t
		float best = 2500.0
		int n = StorageUtil.FormListCount(None, "OBF_BloodInfected")
		int i = 0
		while i < n
			Actor a = StorageUtil.FormListGet(None, "OBF_BloodInfected", i) as Actor
			if a && a.Is3DLoaded() && !a.IsDead() && a.GetDistance(caster) < best
				best = a.GetDistance(caster)
				t = a
			endif
			i += 1
		endwhile
	endif
	if !t
		Debug.Notification("No one you gave the blood to is near.")
		return
	endif
	if StorageUtil.GetIntValue(t, "OBF_BeastNow", 0) != 0
		if !ChangeBack(t)
			Debug.Notification(t.GetDisplayName() + " can't change back now.")
		endif
	elseif !DoChange(t)
		Debug.Notification(t.GetDisplayName() + " can't change now.")
	endif
EndFunction

; ---------- Bitch in Heat ----------
; 1.1.5 (as O'Deadly did it): during a two-person scene in the wilds between a male werewolf / werebear / Vampire Lord and a human, the
; sounds and the scent carry. With the MCM chance, 1 to 3 friendly beasts (MCM count) come out of the wilds, walk up and join: the scene
; becomes one group scene. Your own scenes and (MCM) NPC scenes near you. Optionally they wait for your OK (the start key).
bool Function HeatNPCs() global
	return GetI("HeatNPCs", 1) != 0
EndFunction
bool Function HeatBears() global
	return GetI("HeatBears", 1) != 0
EndFunction
bool Function HeatAsk() global
	return GetI("HeatAsk", 0) != 0
EndFunction

bool Function Wilds() global
	Actor player = Game.GetPlayer()
	if player.IsInInterior()
		return false
	endif
	Location loc = player.GetCurrentLocation()
	Keyword city = Game.GetFormFromFile(0x00013168, "Skyrim.esm") as Keyword   ; LocTypeCity
	Keyword town = Game.GetFormFromFile(0x00013166, "Skyrim.esm") as Keyword   ; LocTypeTown
	Keyword hab = Game.GetFormFromFile(0x00039793, "Skyrim.esm") as Keyword    ; LocTypeHabitation
	if loc && ((city && loc.HasKeyword(city)) || (town && loc.HasKeyword(town)) || (hab && loc.HasKeyword(hab)))
		return false
	endif
	return true
EndFunction

; werebears may join werewolf scenes only where they count as werewolves (Growl core, "Werebears use werewolf scenes" on)
bool Function BearsFitWolfScenes() global
	if !OBF_Log.Loaded("OStim_Beast_Form_Merged.esp") || !OBF_Log.Loaded("Dragonborn.esm")
		return false
	endif
	GlobalVariable g = Game.GetFormFromFile(0x839, "OStim_Beast_Form_Merged.esp") as GlobalVariable
	return g && g.GetValue() >= 1.0
EndFunction

; OStim thread start (any thread): sent on as a mod event so the thread-start handler returns at once
Function ThreadStarted(int tid) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if !HeatOn()
		if tid == 0
			OBF_Log.Line("BLOOD", "heat: your scene, Bitch in Heat is off in the MCM")
		endif
		return
	endif
	if StepAside()
		OBF_Log.Line("BLOOD", "heat: scene " + tid + ", O'Deadly Beasts is loaded, it runs heat instead")
		return
	endif
	Game.GetPlayer().SendModEvent("OBF_HeatGo", "", tid as float)    ; SendModEvent gives the standard (eventName, strArg, numArg, sender) shape OnHeatGo takes
EndFunction

; the actual check and run (OBF_Main's OnHeatGo). Waits inside: runs on its own event thread.
Function HeatStart(int tid) global
	if !HeatOn()
		return
	endif
	if StorageUtil.FormListCount(None, "OBF_HeatPack") > 0 || StorageUtil.GetIntValue(None, "OBF_HeatBusy", 0) != 0
		OBF_Log.Line("BLOOD", "heat: scene " + tid + ", a pack is already out or on its way")
		return
	endif
	if Utility.GetCurrentRealTime() < StorageUtil.GetFloatValue(None, "OBF_HeatCooldown", 0.0)
		OBF_Log.Line("BLOOD", "heat: scene " + tid + ", still in the 2-minute pause after the last heat")
		return
	endif
	Actor[] acts = OThread.GetActors(tid)
	if !acts || acts.Length != 2
		OBF_Log.Line("BLOOD", "heat: scene " + tid + " is not a two-person scene")
		return
	endif
	Actor player = Game.GetPlayer()
	bool withYou = acts.Find(player) >= 0
	if !withYou && (!HeatNPCs() || acts[0].GetDistance(player) > 4000.0)
		OBF_Log.Line("BLOOD", "heat: scene " + tid + " is an NPC scene too far away, or NPC scenes are off")
		return
	endif
	Actor beast = None
	Actor human = None
	if KindNum(acts[0]) > 0 && KindNum(acts[1]) == 0
		beast = acts[0]
		human = acts[1]
	elseif KindNum(acts[1]) > 0 && KindNum(acts[0]) == 0
		beast = acts[1]
		human = acts[0]
	endif
	if !beast || !human || !Person(human) || OBF_Detect.IsMinor(beast) || beast.GetLeveledActorBase().GetSex() != 0
		OBF_Log.Line("BLOOD", "heat: scene " + tid + " is not a male beast with a person (" + OBF_Detect.KindOf(acts[0]) + " + " + OBF_Detect.KindOf(acts[1]) + ")")
		return
	endif
	if !Wilds()
		OBF_Log.Line("BLOOD", "heat: scene " + tid + " is not in the wilds")
		return
	endif
	int r = Utility.RandomInt(0, 99)
	if r >= HeatChance()
		OBF_Log.Line("BLOOD", "heat: scene " + tid + ", roll missed (" + r + ", needed under " + HeatChance() + ")")
		return
	endif
	StorageUtil.SetIntValue(None, "OBF_HeatBusy", 1)
	int kind = KindNum(beast)
	; the scent needs a moment to carry
	Utility.Wait(Utility.RandomFloat(8.0, 15.0))
	if !OThread.IsRunning(tid)
		StorageUtil.UnsetIntValue(None, "OBF_HeatBusy")
		return
	endif
	string call = "Howls answer from the wilds."
	if kind == 2
		call = "Wings beat in the dark."
	elseif kind == 3
		call = "Roars answer from the wilds."
	endif
	; 1.1.6: the call tells everyone what draws the beasts in
	Note("The sounds of beasts fucking and the musk of heat carry on the wind. Nearby beasts have caught the scent.")
	Tell(beast.GetDisplayName() + " is fucking " + human.GetDisplayName() + ", and the sounds of it and the heat-thick pheromones in the air carry into the wilds. Nearby beasts catch the scent and start closing in.", beast, human)
	if HeatAsk() && withYou
		StorageUtil.SetFloatValue(None, "OBF_HeatUntil", Utility.GetCurrentRealTime() + 15.0)
		Note(call + " Press the start key to let them come (15 s).")
		int w = 0
		while w < 30 && StorageUtil.GetFloatValue(None, "OBF_HeatUntil", 0.0) > 0.0
			Utility.Wait(0.5)
			w += 1
		endwhile
		if StorageUtil.GetIntValue(None, "OBF_HeatYes", 0) == 0
			StorageUtil.UnsetFloatValue(None, "OBF_HeatUntil")
			StorageUtil.UnsetIntValue(None, "OBF_HeatBusy")
			OBF_Log.Line("BLOOD", "heat: you did not call them")
			return
		endif
		StorageUtil.UnsetIntValue(None, "OBF_HeatYes")
	else
		Note(call)
	endif
	HeatRun(tid, beast, human, kind)
	StorageUtil.UnsetIntValue(None, "OBF_HeatBusy")
	StorageUtil.SetFloatValue(None, "OBF_HeatCooldown", Utility.GetCurrentRealTime() + 120.0)
EndFunction

; start key pressed: true = it answered an open "let them come" window (the key does nothing else this time)
bool Function HeatAnswer() global
	if !OBF_Log.HasPapyrusUtil()
		return false
	endif
	float until = StorageUtil.GetFloatValue(None, "OBF_HeatUntil", 0.0)
	if until <= 0.0
		return false
	endif
	StorageUtil.UnsetFloatValue(None, "OBF_HeatUntil")
	if Utility.GetCurrentRealTime() <= until
		StorageUtil.SetIntValue(None, "OBF_HeatYes", 1)
	endif
	return true
EndFunction

Form Function PoolPick(int kind) global
	if kind == 3 && OBF_Log.Loaded("Dragonborn.esm")
		return Game.GetFormFromFile(0x000322B1, "Dragonborn.esm")        ; DLC2EncWerebear
	elseif kind == 2
		int[] ids = new int[10]
		ids[0] = 0x0002E1E2
		ids[1] = 0x0002E1FC
		ids[2] = 0x0002E519
		ids[3] = 0x0002EA9E
		ids[4] = 0x0002EAC1
		ids[5] = 0x0003377B
		ids[6] = 0x0003377C
		ids[7] = 0x00033828
		ids[8] = 0x0002E1DC
		ids[9] = 0x0002E1F1
		return Game.GetFormFromFile(ids[Utility.RandomInt(0, 9)], "Skyrim.esm")   ; male vampires, made Vampire Lords below
	endif
	int[] ww = new int[6]
	ww[0] = 0x00023ABC      ; EncWerewolf01
	ww[1] = 0x000A092B
	ww[2] = 0x000A092C
	ww[3] = 0x000A092D
	ww[4] = 0x000A092E
	ww[5] = 0x000A092F      ; EncWerewolf06
	return Game.GetFormFromFile(ww[Utility.RandomInt(0, 5)], "Skyrim.esm")
EndFunction

Function Calm(Actor w) global
	w.RemoveFromAllFactions()
	w.SetActorValue("Aggression", 0.0)
	w.SetActorValue("Confidence", 0.0)
	w.SetActorValue("Assistance", 0.0)
	w.IgnoreFriendlyHits(true)
	w.StopCombat()
	w.StopCombatAlarm()
EndFunction

; which kind answers in this slot: the beast's own kind; werewolf scenes may also get werebears (MCM, Growl only)
int Function SlotKind(int kind) global
	if (kind == 1 || kind == 3) && HeatBears() && BearsFitWolfScenes()
		if Utility.RandomInt(0, 1) == 1
			return 3
		endif
		return 1
	endif
	if kind == 3 && !BearsFitWolfScenes()
		return 3
	endif
	if kind == 3
		return 1
	endif
	return kind
EndFunction

Actor Function Spawn(Actor anchor, int kind) global
	Race vl = None
	if kind == 2
		vl = Game.GetFormFromFile(0x0000283A, "Dawnguard.esm") as Race    ; DLC1VampireBeastRace
		if !vl
			return None
		endif
	endif
	int t = 0
	while t < 4
		Form base = PoolPick(kind)
		if !base
			return None
		endif
		Actor a = anchor.PlaceAtMe(base, 1, false, true) as Actor
		if a
			Calm(a)
			bool male = a.GetLeveledActorBase().GetSex() == 0
			if kind == 2 && male && !OBF_Detect.IsMinor(a)
				a.UnequipAll()
				a.SetRace(vl)
			endif
			if male && !OBF_Detect.IsMinor(a) && KindNum(a) == kind
				float ang = Utility.RandomFloat(0.0, 360.0)
				float dist = Utility.RandomFloat(1200.0, 1800.0)
				a.SetPosition(anchor.GetPositionX() + Math.Sin(ang) * dist, anchor.GetPositionY() + Math.Cos(ang) * dist, anchor.GetPositionZ())
				PO3_SKSEFunctions.MoveToNearestNavmeshLocation(a)
				return a
			endif
			a.Delete()
		endif
		t += 1
	endwhile
	return None
EndFunction

string Function PickScene(Actor[] acts, int kind, bool female, int n) global
	if female && kind != 2
		string id = "OBFWerewolfIdleFMM"
		if n == 2
			id = "OBFWerewolfIdleFMMM"
		elseif n == 3
			id = "OBFWerewolfIdleFMMMM"
		endif
		if OMetaData.GetActorCount(id) == acts.Length
			return id
		endif
	endif
	string r = OLibrary.GetRandomSceneWithAnySceneTagCSV(acts, "werewolf,vampirelord,beast")
	if r == ""
		r = OLibrary.GetRandomScene(acts)
	endif
	return r
EndFunction

Function HeatRun(int tid, Actor beast, Actor human, int kind) global
	Actor player = Game.GetPlayer()
	int n = HeatJoin()
	if n < 1 || n > 3
		n = Utility.RandomInt(1, 3)
	endif
	bool female = human.GetLeveledActorBase().GetSex() == 1
	Actor[] acts = PapyrusUtil.ActorArray(n + 2)
	acts[0] = beast
	string pack = ""
	int i = 0
	while i < n
		int sk = SlotKind(kind)
		Actor w = Spawn(human, sk)
		if !w && sk != kind
			w = Spawn(human, kind)
		endif
		if !w
			OBF_Log.Line("BLOOD", "heat: could not summon a " + FormWord(sk))
			HeatClear()
			return
		endif
		StorageUtil.FormListAdd(None, "OBF_HeatPack", w, false)
		acts[i + 1] = w
		pack += FormWord(KindNum(w)) + " "
		i += 1
	endwhile
	acts[n + 1] = human
	; they come out of the wilds and walk up to the two
	i = 0
	while i < n
		Actor w = acts[i + 1]
		w.Enable(true)
		w.KeepOffsetFromActor(human, Utility.RandomFloat(-150.0, 150.0), -180.0, 0.0, 0.0, 0.0, 0.0, 400.0, 120.0)
		i += 1
	endwhile
	int waited = 0
	bool near = false
	while waited < 25 && !near && OThread.IsRunning(tid)
		Utility.Wait(1.0)
		waited += 1
		near = true
		i = 0
		while i < n
			if acts[i + 1].GetDistance(human) > 450.0
				near = false
			endif
			i += 1
		endwhile
	endwhile
	i = 0
	while i < n
		acts[i + 1].ClearKeepOffsetFromActor()
		Calm(acts[i + 1])
		i += 1
	endwhile
	if !OThread.IsRunning(tid) || OBF_Detect.AnyMinor(acts)
		OBF_Log.Line("BLOOD", "heat: the scene ended before they arrived, they leave")
		HeatClear()
		return
	endif
	string sc = PickScene(acts, kind, female, n)
	if sc == ""
		Note("They circle, then slip back into the wilds.")
		OBF_Log.Line("BLOOD", "heat: no installed scene for " + (n + 2) + " with these actors (" + pack + "), they leave")
		HeatClear()
		return
	endif
	; the old scene ends and the group scene takes over; its end event must not send the pack away
	StorageUtil.SetIntValue(None, "OBF_HeatSwitch", 1)
	OThread.Stop(tid)
	Utility.Wait(1.0)
	int b = OThreadBuilder.Create(acts)
	int t = -1
	if b >= 0
		OThreadBuilder.SetStartingAnimation(b, sc)
		OThreadBuilder.UndressActors(b)
		OThreadBuilder.NoFurniture(b)
		OThreadBuilder.SetMetadataCSV(b, "beastform,heat")
		t = OThreadBuilder.Start(b)
	endif
	Utility.Wait(1.0)
	StorageUtil.UnsetIntValue(None, "OBF_HeatSwitch")
	if t < 0
		OBF_Log.Line("BLOOD", "heat: the group scene did not start (" + sc + ")")
		HeatClear()
		return
	endif
	StorageUtil.SetIntValue(None, "OBF_HeatThread", t + 1)
	string hisher = "his"
	if female
		hisher = "her"
	endif
	Tell(n + " more beasts (" + pack + ") came out of the wilds and joined in. Every one of them is there for " + human.GetDisplayName() + ", taking turns with " + hisher + " holes, and none of them touch each other or " + beast.GetDisplayName() + ".", beast, human)
	OBF_Log.Line("BLOOD", "heat: " + n + " joined (" + pack + "), scene " + sc + ", thread " + t)
EndFunction

; any thread end: the heat scene ended -> the pack goes
Function ThreadEnded(int tid) global
	if !OBF_Log.HasPapyrusUtil() || StorageUtil.GetIntValue(None, "OBF_HeatSwitch", 0) != 0
		return
	endif
	int ht = StorageUtil.GetIntValue(None, "OBF_HeatThread", 0)
	if ht > 0 && ht - 1 == tid
		HeatClear()
	endif
EndFunction

Function HeatClear() global
	int n = StorageUtil.FormListCount(None, "OBF_HeatPack")
	int i = 0
	while i < n
		Actor w = StorageUtil.FormListGet(None, "OBF_HeatPack", i) as Actor
		if w && !OActor.IsInOStim(w)
			w.ClearKeepOffsetFromActor()
			w.Disable(true)
			w.Delete()
		endif
		i += 1
	endwhile
	StorageUtil.FormListClear(None, "OBF_HeatPack")
	StorageUtil.UnsetIntValue(None, "OBF_HeatThread")
	StorageUtil.UnsetFloatValue(None, "OBF_HeatUntil")
	StorageUtil.UnsetIntValue(None, "OBF_HeatYes")
	StorageUtil.UnsetIntValue(None, "OBF_HeatSwitch")
EndFunction

; game load: a pack left from a save made during the heat goes; nothing stays busy
Function OnLoad() global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	FormsOnLoad()
	PowerSync()
	StorageUtil.UnsetIntValue(None, "OBF_HeatBusy")
	StorageUtil.UnsetFloatValue(None, "OBF_HeatCooldown")
	if StorageUtil.FormListCount(None, "OBF_HeatPack") > 0 && !OActor.IsInOStim(Game.GetPlayer())
		HeatClear()
	endif
EndFunction
