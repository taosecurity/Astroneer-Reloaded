ScriptName Astroneer:Intercom Extends ObjectReference

Astroneer:ParentQuest Property ParentQuest Auto Const Mandatory

Event OnActivate(ObjectReference akActionRef)
  ParentQuest.PlaceAria()
  ParentQuest.SceneMissionBoardIntro.Start()
EndEvent

Function Trace(string asMessage)
  Debug.Trace((Self as String) + " " + asMessage, 0)
EndFunction
