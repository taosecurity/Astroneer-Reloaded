ScriptName Astroneer:Aria extends Actor

Astroneer:ParentQuest Property ParentQuest Auto Const Mandatory

Event OnActivate(ObjectReference akActionRef)
  ParentQuest.SceneMissionBoardIntro.Start()
EndEvent

Function Trace(string asMessage)
  Debug.Trace((Self as String) + " " + asMessage, 0)
EndFunction
