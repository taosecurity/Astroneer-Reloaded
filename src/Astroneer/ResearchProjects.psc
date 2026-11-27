ScriptName Astroneer:ResearchProjects extends Quest

Group ResearchProjects
  researchproject Property StarshipResearchCargo1 Auto Const Mandatory
  researchproject Property StarshipResearchCargo2 Auto Const Mandatory
  researchproject Property StarshipResearchCargo3 Auto Const Mandatory
  researchproject Property StarshipResearchCargo4 Auto Const Mandatory

  researchproject Property StarshipResearchGrav1 Auto Const Mandatory
  researchproject Property StarshipResearchGrav2 Auto Const Mandatory
  researchproject Property StarshipResearchGrav3 Auto Const Mandatory
  researchproject Property StarshipResearchGrav4 Auto Const Mandatory

  researchproject Property StarshipResearchRepair1 Auto Const Mandatory
  researchproject Property StarshipResearchRepair2 Auto Const Mandatory
  researchproject Property StarshipResearchRepair3 Auto Const Mandatory
  researchproject Property StarshipResearchRepair4 Auto Const Mandatory

  researchproject Property StarshipResearchThrusters1 Auto Const Mandatory
  researchproject Property StarshipResearchThrusters2 Auto Const Mandatory
  researchproject Property StarshipResearchThrusters3 Auto Const Mandatory
  researchproject Property StarshipResearchThrusters4 Auto Const Mandatory

  researchproject Property StarshipResearchWeapons1 Auto Const Mandatory
  researchproject Property StarshipResearchWeapons2 Auto Const Mandatory
  researchproject Property StarshipResearchWeapons3 Auto Const Mandatory
  researchproject Property StarshipResearchWeapons4 Auto Const Mandatory

  researchproject Property SupplyChainResearchDeimos Auto Const Mandatory
  researchproject Property SupplyChainResearchHopeTech Auto Const Mandatory
  researchproject Property SupplyChainResearchNova Auto Const Mandatory
  researchproject Property SupplyChainResearchStroud Auto Const Mandatory
  researchproject Property SupplyChainResearchTaiyo Auto Const Mandatory
  researchproject Property SupplyChainResearchTrident Auto Const Mandatory
EndGroup

Group Perks
  Perk Property ResearchCargoBuff Auto Const Mandatory
  Perk Property ResearchGravBuff Auto Const Mandatory
  Perk Property ResearchRepairBuff Auto Const Mandatory
  Perk Property ResearchThrustersBuff Auto Const Mandatory
  Perk Property ResearchWeaponsBuff Auto Const Mandatory
EndGroup

Group ShipPartsLists
  FormList Property ShipPartsDeimos Auto Const Mandatory
  FormList Property ShipPartsHopeTech Auto Const Mandatory
  FormList Property ShipPartsNova Auto Const Mandatory
  FormList Property ShipPartsStroud Auto Const Mandatory
  FormList Property ShipPartsTaiyo Auto Const Mandatory
  FormList Property ShipPartsTrident Auto Const Mandatory
EndGroup

Event OnQuestInit()
  Trace("OnQuestInit")
  RegisterEvents()
EndEvent

Function RegisterEvents()
  Trace("RegisterEvents")
  Self.UnRegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerCompleteResearch")
  Self.RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerCompleteResearch")
EndFunction

Event Actor.OnPlayerCompleteResearch(Actor akActor, ObjectReference akBench, Location akLocation, researchproject akProject)
  ; 1.2.5 (C2): log only. Every research completion in the game comes here, and a burst of vanilla completions put one
  ; line each on screen with Show Debug Messages on.
  Trace("OnPlayerCompleteResearch: " + akProject, False)
  if akProject == StarshipResearchCargo1 || akProject == StarshipResearchCargo2 || akProject == StarshipResearchCargo3 || akProject == StarshipResearchCargo4
    Game.GetPlayer().AddPerk(ResearchCargoBuff, True)
  elseif akProject == StarshipResearchGrav1 || akProject == StarshipResearchGrav2 || akProject == StarshipResearchGrav3 || akProject == StarshipResearchGrav4
    Game.GetPlayer().AddPerk(ResearchGravBuff, True)
  elseif akProject == StarshipResearchRepair1 || akProject == StarshipResearchRepair2 || akProject == StarshipResearchRepair3 || akProject == StarshipResearchRepair4
    Game.GetPlayer().AddPerk(ResearchRepairBuff, True)
  elseif akProject == StarshipResearchThrusters1 || akProject == StarshipResearchThrusters2 || akProject == StarshipResearchThrusters3 || akProject == StarshipResearchThrusters4
    Game.GetPlayer().AddPerk(ResearchThrustersBuff, True)
  elseif akProject == StarshipResearchWeapons1 || akProject == StarshipResearchWeapons2 || akProject == StarshipResearchWeapons3 || akProject == StarshipResearchWeapons4
    Game.GetPlayer().AddPerk(ResearchWeaponsBuff, True)
  elseif akProject == SupplyChainResearchDeimos
    AddShipParts(ShipPartsDeimos)
  elseif akProject == SupplyChainResearchHopeTech
    AddShipParts(ShipPartsHopeTech)
  elseif akProject == SupplyChainResearchNova
    AddShipParts(ShipPartsNova)
  elseif akProject == SupplyChainResearchStroud
    AddShipParts(ShipPartsStroud)
  elseif akProject == SupplyChainResearchTaiyo
    AddShipParts(ShipPartsTaiyo)
  elseif akProject == SupplyChainResearchTrident
    AddShipParts(ShipPartsTrident)
  endif

EndEvent

; 1.2.5 (B3): Procurement unlocks are keywords on Aria's placed reference, which DebugResetAria (or any new placement)
; replaces. ParentQuest.InitAriaUnlocked calls this after placing her, for every Supply Chain project already done.
Function RestoreShipParts()
  Int restored = 0
  restored += RestoreParts(SupplyChainResearchDeimos, ShipPartsDeimos)
  restored += RestoreParts(SupplyChainResearchHopeTech, ShipPartsHopeTech)
  restored += RestoreParts(SupplyChainResearchNova, ShipPartsNova)
  restored += RestoreParts(SupplyChainResearchStroud, ShipPartsStroud)
  restored += RestoreParts(SupplyChainResearchTaiyo, ShipPartsTaiyo)
  restored += RestoreParts(SupplyChainResearchTrident, ShipPartsTrident)
  Trace("RestoreShipParts: " + restored + " finished Procurement projects added back to Aria", False)
EndFunction

Int Function RestoreParts(researchproject akProject, FormList akParts)
  if akProject != None && Game.IsResearchComplete(akProject)
    AddShipParts(akParts)
    return 1
  endif
  return 0
EndFunction

Function AddShipParts(FormList shipParts)
  Actor Aria = GetAria()
  if Aria == None
    Trace("AddShipParts: Aria isn't placed; parts not added")
    return
  endif
  Int i = 0
  While i < shipParts.GetSize()
    Aria.AddKeyword(shipParts.GetAt(i) as Keyword)
    i += 1
  EndWhile
EndFunction

Actor Function GetAria()
  return (Self.GetAlias(0) as ReferenceAlias).GetActorReference()
EndFunction

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
