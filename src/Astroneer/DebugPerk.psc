ScriptName Astroneer:DebugPerk Extends Perk

Event OnEntryRun(Int auiEntryID, ObjectReference akTarget, Actor akOwner)
  Trace("OnEntryRun " + auiEntryID + " " + akTarget + " " + akOwner)
EndEvent

Function Trace(string asMessage)
  Debug.Trace((Self as String) + " " + asMessage, 0)
EndFunction
