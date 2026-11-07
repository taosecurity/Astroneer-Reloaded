ScriptName Astroneer:Aria extends Actor

Astroneer:ParentQuest Property ParentQuest Auto Const Mandatory

Event OnActivate(ObjectReference akActionRef)
  ParentQuest.SceneMissionBoardIntro.Start()
EndEvent

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
