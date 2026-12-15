Scriptname OBF_Defer Hidden
{OStim Beast Form 1.1.2 - settings for "no transformation during an OStim scene". That Guy (Coronerra).
Global functions only. Both values live in StorageUtil (like the log toggle), so no property of OBF_Main is added and old saves need no
migration: with PapyrusUtil missing, or nothing stored, the defaults apply (on, 4 seconds).}

bool Function Enabled() global
	if !OBF_Log.HasPapyrusUtil()
		return true
	endif
	return StorageUtil.GetIntValue(None, "OBF_DeferOn", 1) != 0
EndFunction

Function SetEnabled(bool v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	if v
		StorageUtil.UnsetIntValue(None, "OBF_DeferOn")
	else
		StorageUtil.SetIntValue(None, "OBF_DeferOn", 0)
	endif
EndFunction

; seconds after the player's scene ends before a held-back transformation is cast again
float Function DelaySeconds() global
	if !OBF_Log.HasPapyrusUtil()
		return 4.0
	endif
	float d = StorageUtil.GetFloatValue(None, "OBF_DeferDelay", 4.0)
	if d < 1.0
		d = 1.0
	elseif d > 30.0
		d = 30.0
	endif
	return d
EndFunction

Function SetDelaySeconds(float v) global
	if !OBF_Log.HasPapyrusUtil()
		return
	endif
	StorageUtil.SetFloatValue(None, "OBF_DeferDelay", v)
EndFunction
