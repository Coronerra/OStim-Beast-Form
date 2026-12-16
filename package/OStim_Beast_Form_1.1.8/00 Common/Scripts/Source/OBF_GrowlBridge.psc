Scriptname OBF_GrowlBridge Hidden
{OStim Beast Form 1.1.2 - the only script that touches a Growl (Werebeasts of Skyrim) script type. That Guy (Coronerra).
Growl's own WerewolfChangeEffectScript checks HRI_Manager_Script.BlockSpellBasedWereformation before it starts a transformation:
if the flag is true it clears it, calls SetBeastForm(false) and stops, so no race switch, quest start or transform animation happens.
Growl uses the same flag for its Companions rampage. Beast Form only sets it while a player OStim scene runs, only when nobody else
holds it, and always puts it back. Every call is gated on Growl's plugin and the manager quest being present, so without Growl
nothing here runs and nothing errors. Global functions only.}

; HRI_Manager_Quest, Growl - Werebeasts of Skyrim.esp, local FormID 014C1A (read from the VMAD of HRI_Lycan_Effect_BeastForm)
Quest Function Mgr() global
	if !OBF_Detect.GrowlActive()
		return None
	endif
	return Game.GetFormFromFile(0x00014C1A, "Growl - Werebeasts of Skyrim.esp") as Quest
EndFunction

bool Function Available() global
	Quest q = Mgr()
	if !q
		return false
	endif
	HRI_Manager_Script s = q as HRI_Manager_Script
	return s != None
EndFunction

bool Function GetBlock() global
	Quest q = Mgr()
	if !q
		return false
	endif
	HRI_Manager_Script s = q as HRI_Manager_Script
	if !s
		return false
	endif
	return s.BlockSpellBasedWereformation
EndFunction

Function SetBlock(bool v) global
	Quest q = Mgr()
	if !q
		return
	endif
	HRI_Manager_Script s = q as HRI_Manager_Script
	if s
		s.BlockSpellBasedWereformation = v
	endif
EndFunction
