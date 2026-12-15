Scriptname OBF_BloodCallEffect extends ActiveMagicEffect
{OStim Beast Form 1.1.5 - the effect of the Call the Blood power (MGEF OBF_BloodCallEffect, self, fire and forget). That Guy (Coronerra).
It only hands the cast to OBF_Blood. No properties, no state: the effect ends as soon as it starts.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	OBF_Blood.PowerCast(akCaster)
EndEvent
