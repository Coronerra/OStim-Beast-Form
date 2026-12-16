Scriptname OBF_PairEffect extends ActiveMagicEffect
{OStim Beast Form 1.1.4 - the effect of the Beast Pairing power (MGEF OBF_PairingEffect, self, fire and forget, no duration). That Guy (Coronerra).
It only hands the cast to OBF_Pairing. No properties, no state, nothing registered: the effect ends as soon as it starts.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	OBF_Pairing.Cast(akCaster)
EndEvent
