ScriptName Astroneer:ParentQuest extends Quest Conditional
; Parent Quest for all astroneer based functionality
; Provides some utility functions and easy access to key
; forms and refs.

Group Keywords
  Keyword Property CannotBeSoldShipKeyword Auto Const Mandatory
  Keyword Property CannotBeHomeShipKeyword Auto Const Mandatory
  Keyword Property CannotBeCountedAgainstMaxShipsKeyword Auto Const Mandatory
  Keyword Property SBShip_Hab Auto Const Mandatory
  Keyword Property SBShip_Window Auto Const Mandatory
  Keyword Property CurrentContractShipKeyword Auto Const Mandatory
  Keyword Property CannotBeModifiedShipKeyword Auto Const Mandatory
  Keyword Property MissionTypeShipContract Auto Const Mandatory
  Keyword Property SpaceshipBallisticWeapon Auto Const Mandatory
  Keyword Property SpaceshipContinuousBeamWeapon Auto Const Mandatory
  Keyword Property SpaceshipEMWeapon Auto Const Mandatory
  Keyword Property SpaceshipEnergyWeapon Auto Const Mandatory
  Keyword Property SpaceshipMissileWeapon Auto Const Mandatory
  Keyword Property SpaceshipParticleWeapon Auto Const Mandatory
  Keyword Property SpaceshipPlasmaWeapon Auto Const Mandatory
EndGroup

Group ActorValues
  ActorValue Property ShipWeaponSystemGroup1Health Auto Const Mandatory
  ActorValue Property ShipWeaponSystemGroup2Health Auto Const Mandatory
  ActorValue Property ShipWeaponSystemGroup3Health Auto Const Mandatory
  ActorValue Property SpaceshipBuildableEnginePower Auto Const Mandatory
  ActorValue Property SpaceshipBuildableShieldPower Auto Const Mandatory
  ActorValue Property SpaceshipEnginePower Auto Const Mandatory
  ActorValue Property SpaceshipEngineThrust Auto Const Mandatory
  ActorValue Property SpaceshipGravJumpFuel Auto Const Mandatory
  ActorValue Property SpaceshipHealth Auto Const Mandatory
  ActorValue Property SpaceshipManeuveringThrust Auto Const Mandatory
  ActorValue Property SpaceshipMass Auto Const Mandatory
  ActorValue Property SpaceshipMaxPower Auto Const Mandatory
  ActorValue Property SpaceshipPassengerSlots Auto Const Mandatory
  ActorValue Property SpaceshipRegistration Auto Const Mandatory
  ActorValue Property SpaceshipShieldedCargo Auto Const Mandatory
  ActorValue Property SpaceshipShieldHealth Auto Const Mandatory
  ActorValue Property SpaceshipThrustPerPower Auto Const Mandatory
  ActorValue Property SpaceshipTopSpeed Auto Const Mandatory
  ActorValue Property SpaceshipWeaponPowerGroup1 Auto Const Mandatory
  ActorValue Property SpaceshipWeaponPowerGroup2 Auto Const Mandatory
  ActorValue Property SpaceshipWeaponPowerGroup3 Auto Const Mandatory
EndGroup

Group QuestData
  sq_playershipscript Property PlayerShipQuest Auto Const Mandatory
  MissionParentScript Property MB_Parent Auto Const Mandatory
  FormList Property AstroneerMBQuests Auto Const Mandatory
  FormList Property ShipNames Auto Const Mandatory
  Scene Property SceneMissionBoardIntro Auto Const Mandatory
  ReferenceAlias Property AriaWall Auto Const
  ReferenceAlias Property Aria Auto Const
  spaceshipreference[] Property ShipCollection Auto
  RefCollectionAlias Property CompletedShips Auto const mandatory
  Perk Property AriaFullDiscountPerk Auto Const Mandatory
  Perk Property AriaStandardDiscountPerk Auto Const Mandatory
  ObjectReference Property ContractShipLandingMarker Auto Const Mandatory
  ReferenceAlias Property ShipMarker Auto Const
EndGroup

Group Globals
  GlobalVariable Property MissionCompletedShipContract Auto Const Mandatory
EndGroup

Group Forms
  Form Property AriaForm Auto Const Mandatory
  Form Property WallForm Auto Const Mandatory
  Form Property ShipMarkerForm Auto Const Mandatory
  ObjectReference Property AriaLocation Auto Mandatory
EndGroup

Group ContractBoard
  Quest Property BoardQuest Auto Const
  {Astroneer_ContractBoard: "Pick a ship-building contract from a mission board", marker on the nearest New Atlantis board.}
  Quest Property ContractMission Auto Const
  {ShipContractMission, to tell whether a contract is in progress.}
EndGroup

; MissionBoardConsole 31C072 in the spaceport cell, straight ahead of the landing pad (105 m). Test 20261030f: the
; 1.0.3 marker was placed with SetPosition at record coordinates, which Papyrus doesn't share, and ended up in the
; wilderness. The objective now points at the board itself; if it isn't loaded, a stand-in marker is placed at the
; same offset from the landing pad (record offset 2CFDE8 -> 31C072) until the board can be used.
Int BoardRefID = 0x0031C072 Const
Float BoardOffsetX = -0.43 Const
Float BoardOffsetY = 105.18 Const
Float BoardOffsetZ = -0.14 Const

Group DialogueData
  Int Property DialogueIntroComplete = 0 Auto Conditional
  Int Property DialogueReflectComplete = 0 Auto Conditional
  Int Property DialogueBadNewsComplete = 0 Auto Conditional
  Int Property DialogueBackgroundComplete = 0 Auto Conditional
EndGroup

Group Factions
  FormList Property ShipFactions Auto Const Mandatory
  FormList Property EnemyShipFactions Auto Const Mandatory
EndGroup

; 1.2.2 (test 2026-11-12): the intro how-to waits for OK before the board quest is offered, and a finished contract
; ship can't be flown off without a warning. Taking it anyway is a crime (UC bounty, UC security ships).
Group Theft
  Message Property IntroHowToMessage Auto Const
  {Astroneer_IntroHowTo: the ship-contract how-to after Aria's intro (OK).}
  Message Property TheftWarningMessage Auto Const
  {Astroneer_TheftWarning: "This ship belongs to Aria's client..." Buttons: 0 Leave, 1 Take it.}
  Faction Property CrimeFactionUC Auto Const
  {CrimeFactionUC (Starfield.esm 05BD93).}
  Form Property SecurityShipBase Auto Const
  {LvlShip_GuardShip_UC (Starfield.esm 05BD8C), the UC guard ship SQ_GuardShips sends as reinforcements.}
  Int Property TheftBounty = 5000 Auto Const
  {The UC bounty for a stolen contract ship (1.2.7: always this, plus the client's payment after the hand-in).}
  Int Property SecurityShipCount = 2 Auto Const
EndGroup

; 1.2.5: on-screen notices are Message records (HUD lines, shown with Show()), so they also work on consoles.
Group Notices
  Message Property BoardingNotice Auto Const
  {Astroneer_BoardingNotice: "This ship belongs to Aria's client. Taking its pilot seat is theft."}
  Message Property BribePaidMessage Auto Const
  {Astroneer_BribePaid: "Paid Aria %.0f credits. ..."}
  Message Property ShipBoughtMessage Auto Const
  {Astroneer_ShipBought: "You bought the ship for %.0f credits. It's registered to you."}
  Message Property ShipStolenMessage Auto Const
  {Astroneer_ShipStolen: "You stole the ship. UC bounty: %.0f credits."}
  Message Property LookAwayMessage Auto Const
  {1.2.7: Astroneer_LookAwayPaid: "Paid Aria %.0f credits to look the other way. ..."}
EndGroup

Function ShowNotice(Message akMessage, Float afArg1 = 0.0)
  if akMessage != None
    akMessage.Show(afArg1)
  endif
EndFunction

; 1.2.3: bribing Aria at the design stage costs half the contract's credit reward. The price lives in a global so
; Aria's hub line can show it ("[Bribe: <Global=Astroneer_BribeCost> credits]") and its condition can check it.
Group Bribe
  GlobalVariable Property BribeCost Auto Const
  {Astroneer_BribeCost, a text display global of ParentQuest.}
  GlobalVariable Property BuyoutCost Auto Const
  {1.2.4: Astroneer_BuyoutCost (the full credit reward: buy the contract ship), a text display global of ParentQuest.}
  GlobalVariable Property LookAwayCost Auto Const
  {1.2.7: Astroneer_LookAwayCost (half the buy price: Aria looks the other way), a text display global of ParentQuest.}
EndGroup

; Called once by ShipContractMissionScript, at the design stage.
Function SetContractPrices(Int aiBribe, Int aiBuyout, Int aiLookAway)
  SetPrice(BribeCost, aiBribe, "Bribe")
  SetPrice(BuyoutCost, aiBuyout, "Buy-out")
  SetPrice(LookAwayCost, aiLookAway, "Look-away")
EndFunction

Function SetPrice(GlobalVariable akGlobal, Int aiCredits, String asWhat)
  if akGlobal == None
    return
  endif
  if akGlobal.GetValueInt() != aiCredits
    akGlobal.SetValue(aiCredits as Float)
    Trace(asWhat + " price set to " + aiCredits + " credits", False)
  endif
  UpdateCurrentInstanceGlobal(akGlobal)
EndFunction

; Pilot seats of finished contract ships, kept blocked (with the prompt shown) until the ship takes off.
spaceshipreference[] GuardedShips = None
ObjectReference[] GuardedSeats = None
spaceshipreference[] StolenShips = None
Bool Property SecurityShipsPending = False Auto
Bool TheftBoxOpen = False

spaceshipreference[] Property BuilderDisabledShips Auto

Bool Property AtlasWorkshopMode = False auto
Astroneer:Pack:Mission[] Missions = None
Bool InitAriaRunning = False
Bool Property DisableReactorClass = False Auto

; Finished contract ships wait on the pad until the player walks up to them, then take off.
spaceshipreference[] PendingTakeoffs = None
Bool TakeoffCountdown = False ; True while the TakeoffDelay countdown runs (or is held while the player is aboard)
Bool DialogueOpen = False
Int TakeoffTimerID = 101
Int TakeoffDistanceEventID = 102
Int TakeoffAboardTimerID = 103
Float Property TakeoffDelay = 60.0 Auto Const
{Seconds after the player comes near the finished ship (or leaves it) before it takes off.}
Float Property TakeoffAboardCheck = 5.0 Auto Const
{While the player is aboard a finished ship, how often to check whether they have left.}
Float Property TakeoffApproachDistance = 50.0 Auto Const
{The finished ship takes off once the player is this close (meters) after the conversation.}
Float Property TakeoffMaxWait = 300.0 Auto Const
{Take off anyway after this many seconds, in case the player never comes near the ship.}

; 1.2.5 (B4): ships from abandoned or failed contracts are disabled this many seconds after they take off (handed-in
; ships stay: they come back as space traffic).
spaceshipreference[] PendingDeletes = None
Int TakeoffDeleteTimerID = 104
Float Property TakeoffDeleteDelay = 30.0 Auto Const

; 1.2.5 (A3): the credits the client paid for each handed-in ship that still waits on the pad, so a theft after the
; hand-in adds them to the bounty (the contract quest has been reset by then).
spaceshipreference[] HandedInShips = None
Int[] HandedInRewards = None

Function RecordHandInReward(spaceshipreference ship, Int aiCredits)
  if ship == None
    return
  endif
  if HandedInShips == None
    HandedInShips = new spaceshipreference[0]
    HandedInRewards = new Int[0]
  endif
  HandedInShips.Add(ship)
  HandedInRewards.Add(aiCredits)
  Trace("Hand-in: " + ship + " paid " + aiCredits + " credits", False)
EndFunction

; Returns the credits recorded for a handed-in ship and forgets them (0 if none).
Int Function TakeHandInReward(spaceshipreference ship)
  if HandedInShips == None
    return 0
  endif
  Int i = HandedInShips.Find(ship)
  if i < 0
    return 0
  endif
  Int credits = HandedInRewards[i]
  HandedInShips.Remove(i)
  HandedInRewards.Remove(i)
  return credits
EndFunction

Event OnQuestInit()
  Trace("OnQuestInit")
  Actor PlayerREF = Game.GetPlayer()
  Trace("Registering for events...", False)
  Self.RegisterForRemoteEvent(PlayerREF, "OnPlayerLoadGame")
  Self.RegisterForRemoteEvent(PlayerREF as ObjectReference, "OnCellLoad")
  Self.RegisterForRemoteEvent(PlayerREF, "OnEnterShipInterior")
  Self.RegisterForMenuOpenCloseEvent("SpaceshipEditorMenu")
  Self.RegisterForMenuOpenCloseEvent("DialogueMenu")

  AddMissions()
  AddModHabs()
  InitAria()
  AddPerks()
EndEvent

Event OnMenuOpenCloseEvent(String menuName, Bool open)
  Trace("OnMenuOpenCloseEvent " + menuName + " " + open, False)

  if menuName == "DialogueMenu"
    DialogueOpen = open
    if !open && PendingTakeoffs != None && PendingTakeoffs.Length > 0
      WaitForPlayerNearShips()
    endif
    return
  endif

  if menuName == "SpaceshipEditorMenu" && AtlasWorkshopMode && open
    Game.GetPlayer().AddPerk(AriaFullDiscountPerk, False)
  endif

  if menuName == "SpaceshipEditorMenu" && AtlasWorkshopMode && !open
    Int i = 0
    While i < BuilderDisabledShips.Length
      BuilderDisabledShips[i].RemoveKeyword(CannotBeModifiedShipKeyword)
      i += 1
    EndWhile
    BuilderDisabledShips = new spaceshipreference[0]

    Game.GetPlayer().RemovePerk(AriaFullDiscountPerk)
    AtlasWorkshopMode = False
  endif
EndEvent

Event OnTimer(Int aiTimerID)
  if aiTimerID == TakeoffDeleteTimerID
    DeleteAbandonedShips()
    return
  endif
  if (aiTimerID == TakeoffTimerID || aiTimerID == TakeoffAboardTimerID) && PendingTakeoffs != None && PendingTakeoffs.Length > 0
    ; Test 20261030c: hold the takeoff while the player is aboard, then take off TakeoffDelay seconds after they leave.
    spaceshipreference aboard = Game.GetPlayer().GetCurrentShipRef()
    if aboard != None && PendingTakeoffs.Find(aboard) >= 0
      if aiTimerID == TakeoffTimerID
        Trace("Player is aboard finished ship " + aboard + "; holding the takeoff")
      endif
      StartTimer(TakeoffAboardCheck, TakeoffAboardTimerID)
      return
    endif
    if aiTimerID == TakeoffAboardTimerID
      Trace("Player is no longer aboard a waiting ship (left it, or stole it); the waiting ships take off in " + TakeoffDelay + " s")
      StartTakeoffCountdown()
      return
    endif
  endif
  if aiTimerID == TakeoffTimerID && PendingTakeoffs != None
    TakeOffPendingShips()
  elseif aiTimerID == TakeoffAboardTimerID
    ; The last waiting ship left the list (stolen while the player was aboard), so no countdown is running.
    TakeoffCountdown = False
  endif
EndEvent

; Starts the TakeoffDelay countdown once; while it runs, closing a conversation or coming near again doesn't restart it.
Function StartTakeoffCountdown()
  TakeoffCountdown = True
  StartTimer(TakeoffDelay, TakeoffTimerID)
EndFunction

; Every waiting ship takes off now: when its timer ends, or when the next contract's ship needs the pad.
Function TakeOffPendingShips()
  TakeoffCountdown = False
  CancelTimer(TakeoffTimerID)
  CancelTimer(TakeoffAboardTimerID)
  if PendingTakeoffs == None
    return
  endif
  Actor player = Game.GetPlayer()
  Int i = 0
  While i < PendingTakeoffs.Length
    Trace("Contract ship " + PendingTakeoffs[i] + " taking off")
    UnregisterForDistanceEvents(player, PendingTakeoffs[i], TakeoffDistanceEventID)
    UnguardShip(PendingTakeoffs[i])
    PendingTakeoffs[i].DisableWithTakeoffOrLandingNoWait()
    TakeHandInReward(PendingTakeoffs[i])
    ; A ship that wasn't handed in never comes back, so it's disabled for good. The game can't delete ships.
    if CompletedShips.Find(PendingTakeoffs[i]) < 0 && !IsStolen(PendingTakeoffs[i])
      if PendingDeletes == None
        PendingDeletes = new spaceshipreference[0]
      endif
      PendingDeletes.Add(PendingTakeoffs[i])
    endif
    i += 1
  EndWhile
  PendingTakeoffs = new spaceshipreference[0]
  if PendingDeletes != None && PendingDeletes.Length > 0
    StartTimer(TakeoffDeleteDelay, TakeoffDeleteTimerID)
  endif
EndFunction

Function DeleteAbandonedShips()
  if PendingDeletes == None
    return
  endif
  Int i = 0
  While i < PendingDeletes.Length
    spaceshipreference ship = PendingDeletes[i]
    if ship != None && !Game.IsPlayerSpaceshipOwner(ship) && !IsStolen(ship)
      Trace("Disabling abandoned contract ship " + ship + " after its takeoff")
      ship.Disable(False) ; the game refuses Delete() on a ship and only disables it
    endif
    i += 1
  EndWhile
  PendingDeletes = new spaceshipreference[0]
EndFunction

; After the conversation: take off TakeoffDelay seconds after the player comes within TakeoffApproachDistance of a
; finished ship (test 20261030b: 3 s after the conversation was too soon to see it), or after TakeoffMaxWait seconds.
Function WaitForPlayerNearShips()
  if TakeoffCountdown
    Trace("Takeoff countdown already running", False)
    return
  endif
  Actor player = Game.GetPlayer()
  Int i = 0
  While i < PendingTakeoffs.Length
    Float distance = player.GetDistance(PendingTakeoffs[i])
    if distance < TakeoffApproachDistance
      Trace("Player is " + distance + " m from " + PendingTakeoffs[i] + "; taking off in " + TakeoffDelay + " s")
      StartTakeoffCountdown()
      return
    endif
    Trace("Contract ship " + PendingTakeoffs[i] + " waits for the player (" + distance + " m away)")
    RegisterForDistanceLessThanEvent(player, PendingTakeoffs[i], TakeoffApproachDistance, TakeoffDistanceEventID)
    i += 1
  EndWhile
  StartTimer(TakeoffMaxWait, TakeoffTimerID)
EndFunction

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, Float afDistance, Int aiEventID)
  if aiEventID == TakeoffDistanceEventID && PendingTakeoffs != None && PendingTakeoffs.Length > 0 && !TakeoffCountdown
    Trace("Player came within " + afDistance + " m of a finished ship; taking off in " + TakeoffDelay + " s")
    StartTakeoffCountdown()
  endif
EndEvent

Event ObjectReference.OnCellLoad(ObjectReference akRef)
  Trace("OnCellLoad")
  InitAria()
  UpdateBoardMarker()
  RestoreContractShip()
EndEvent

; 1.2.5 (B2): the contract ship gets hidden while the player is in space, and nothing showed it again. TrafficManager
; did that up to 1.3.4. The ship was still hidden after 1.3.5 removed it (log 20270101-151541), so this is needed. When the spaceport loads at the design or hand-in stage, a ship that had been
; shown is put back on the pad.
Function RestoreContractShip()
  Astroneer:ShipContractMissionScript mission = ContractMission as Astroneer:ShipContractMissionScript
  if mission == None || mission.ContractShip == None || !mission.ShipShown || !mission.ContractShip.IsDisabled()
    return
  endif
  Cell spaceport = Game.GetForm(0x00014cb3) as Cell
  if spaceport == None || !spaceport.IsLoaded()
    return
  endif
  Int stage = mission.GetStage()
  if stage == mission.DesignStage || stage == mission.TurnInStage
    Trace("Contract ship " + mission.ContractShip + " was hidden (stage " + stage + "); back on the pad")
    mission.RestoreShip()
  endif
EndFunction

Function DeleteAria()
  Trace("DeleteAria")
  Aria.GetActorReference().Delete()
  Aria.ForceRefTo(None)
  AriaWall.GetReference().Delete()
  AriaWall.ForceRefTo(None)
EndFunction

Function InitAria()
  Trace("InitAria")
  ; OnQuestInit and OnCellLoad can both call this at once; without the lock each
  ; spawns its own wall and Aria. Check and set happen before any latent call.
  if InitAriaRunning
    Trace("InitAria already running")
    return
  endif
  InitAriaRunning = True
  InitAriaUnlocked()
  InitAriaRunning = False
EndFunction

Function InitAriaUnlocked()
  Cell spaceport = Game.GetForm(0x00014cb3) as Cell

  if (spaceport != None)
    if (spaceport.IsLoaded() && !AriaWall.IsFilled())
      ObjectReference wall = AriaLocation.PlaceAtMe(wallForm, 1, True, False, False, None, None, True)
      wall.SetPosition(-805.00, 1572.85, -163.54)
      wall.SetAngle(0, 0, 0)
      Trace("Created wall and setting ref " + wall)
      AriaWall.ForceRefTo(wall)
    endif

    Bool fillAria = !Aria.IsFilled() || Aria.GetActorReference().GetBaseObject() != AriaForm

    if (spaceport.IsLoaded() && fillAria)
      Actor ariaRef = AriaWall.GetReference().PlaceActorAtMe(AriaForm as ActorBase, 1, None, True, False, False, None, True)
      Trace("Created aria and setting ref " + ariaRef)
      Aria.ForceRefTo(ariaRef)
      ariaRef.MoveToFurniture(AriaWall.GetReference())
      ; 1.2.5 (B3): Procurement unlocks are keywords on Aria's own reference, so a new Aria needs them again.
      ((Self as ScriptObject) as Astroneer:ResearchProjects).RestoreShipParts()
      ResetMissionBoard()
    endif

    if(!spaceport.IsLoaded() && fillAria)
      Trace("Forcing Arias to none")
      Aria.ForceRefTo(None)
    endif

    if (spaceport.IsLoaded() && !ShipMarker.isFilled())
      ResetLandingMarker()
    endif

    if (spaceport.IsLoaded())
      PlaceAria()
    endif
  endif
EndFunction

; Dirty hack to get aria to appear near the intercom
Function PlaceAria()
  Trace("PlaceAria")
  Actor ariaRef = Aria.GetActorReference()
  AriaWall.GetReference().SetPosition(-805.00, 1572.85, -163.54)
  AriaWall.GetReference().SetAngle(0, 0, 0)
  ariaRef.MoveToFurniture(AriaWall.GetReference())
EndFunction

Event Actor.OnPlayerLoadGame(Actor akActor)
  ; A save made while InitAria ran would otherwise keep the lock forever.
  InitAriaRunning = False
  DialogueOpen = False
  if PendingTakeoffs != None && PendingTakeoffs.Length > 0
    WaitForPlayerNearShips()
  endif
  AddMissions()
  AddModHabs()
  InitAria()
  UpdateBoardMarker()
  AddPerks()
  Self.UnregisterForAllMenuOpenCloseEvents()
  Self.RegisterForMenuOpenCloseEvent("SpaceshipEditorMenu")
  Self.RegisterForMenuOpenCloseEvent("DialogueMenu")
  Self.UnRegisterForRemoteEvent(Game.GetPlayer() as ObjectReference, "OnCellLoad")
  Self.RegisterForRemoteEvent(Game.GetPlayer() as ObjectReference, "OnCellLoad")
  TheftBoxOpen = False
  ((Self as ScriptObject) as Astroneer:ResearchProjects).RegisterEvents()
  ; 1.3.5: the Procurement unlocks are keywords added to Aria by script; add them again in case the save didn't keep them.
  ((Self as ScriptObject) as Astroneer:ResearchProjects).RestoreShipParts()
  StartTrafficManager()
EndEvent

; 1.3.5: a game started with 1.3.4 or earlier installed never started the traffic quest (see TrafficManager), so it
; starts here. 0008E2 is Astroneer_TrafficManager.
Function StartTrafficManager()
  Astroneer:TrafficManager traffic = Game.GetFormFromFile(0x000008E2, "AstroneerReloaded.esm") as Astroneer:TrafficManager
  if traffic == None
    Trace("WARNING: Astroneer_TrafficManager not found")
  elseif traffic.IsRunning()
    traffic.RegisterEvents()
  else
    Trace("Traffic quest wasn't running; started: " + traffic.Start(), False)
  endif
EndFunction

; Hab modules from other mods use their own records, so contracts never counted them (test 20261030a:
; a Nova Galactic 1x1 Engineering bay did not qualify). When such a mod is installed, its habs are added to
; the matching hab-type lists at runtime. It is not a master; nothing in it is edited.
Function AddModHabs()
  Astroneer:Pack consts = (Self as ScriptObject) as Astroneer:Pack
  String nova = "GrafsHabs-Nova1x1.esm" ; Graf's Nova Galactic 1x1 habs
  If Game.IsPluginInstalled(nova)
    Int added = 0
    ; Each pair: the exterior module, then its interior variant.
    added += AddModHab(consts.HabTypeEngineering, nova, 0x825) + AddModHab(consts.HabTypeEngineering, nova, 0x824)
    added += AddModHab(consts.HabTypeBrig, nova, 0x817) + AddModHab(consts.HabTypeBrig, nova, 0x818)
    added += AddModHab(consts.HabTypeInfirmary, nova, 0x81D) + AddModHab(consts.HabTypeInfirmary, nova, 0x81C)
    added += AddModHab(consts.HabTypeBattleStations, nova, 0xBC1) + AddModHab(consts.HabTypeBattleStations, nova, 0x81A)
    added += AddModHab(consts.HabTypeScienceLab, nova, 0x831) + AddModHab(consts.HabTypeScienceLab, nova, 0x830)
    added += AddModHab(consts.HabTypeCaptainsQuarters, nova, 0x813) + AddModHab(consts.HabTypeCaptainsQuarters, nova, 0x812)
    added += AddModHab(consts.HabTypeCaptainsQuarters, nova, 0x82B) + AddModHab(consts.HabTypeCaptainsQuarters, nova, 0x82A)
    added += AddModHab(consts.HabTypeCargo, nova, 0x829) + AddModHab(consts.HabTypeCargo, nova, 0x828)
    added += AddModHab(consts.HabTypeLivingSpace, nova, 0x821) + AddModHab(consts.HabTypeLivingSpace, nova, 0x820)
    added += AddModHab(consts.HabTypeLivingSpace, nova, 0x811) + AddModHab(consts.HabTypeLivingSpace, nova, 0x810)
    added += AddModHab(consts.HabTypeLivingSpace, nova, 0x83C) + AddModHab(consts.HabTypeLivingSpace, nova, 0x836)
    added += AddModHab(consts.HabTypeComputerCore, nova, 0x82D) + AddModHab(consts.HabTypeComputerCore, nova, 0x82C)
    added += AddModHab(consts.HabTypeWorkshop, nova, 0xAF6) + AddModHab(consts.HabTypeWorkshop, nova, 0x816)
    added += AddModHab(consts.HabTypeMessHall, nova, 0x823) + AddModHab(consts.HabTypeMessHall, nova, 0x822)
    added += AddModHab(consts.HabTypeArmory, nova, 0xA34) + AddModHab(consts.HabTypeArmory, nova, 0xB80)
    Trace("AddModHabs: " + nova + " installed, " + added + " habs added to the hab-type lists")
  EndIf
EndFunction

; Returns 1 if the hab was added, 0 if it was already listed or not found.
Int Function AddModHab(FormList habType, String plugin, Int formID)
  Form hab = Game.GetFormFromFile(formID, plugin)
  If hab == None
    Trace("AddModHab: " + plugin + " has no form " + formID)
    Return 0
  ElseIf habType.HasForm(hab)
    Return 0
  EndIf
  habType.AddForm(hab)
  Return 1
EndFunction

Function AddPerks()
  Actor player = Game.GetPlayer()
  if (!player.HasPerk(AriaStandardDiscountPerk))
    Trace("Adding aria discount perk...")
    player.AddPerk(AriaStandardDiscountPerk, False)
  endif
EndFunction

Function AddMissions()
  Trace("Adding ship contract missions...")
  Int i = 0
  While i < MB_Parent.MissionTypes.Length
    MissionParentScript:MissionType missionType = MB_Parent.MissionTypes[i]
    if missionType.missionTypeKeyword == MissionTypeShipContract
      Trace("Mission Type already exists: " + missionType, False)
      CheckMissionTypeIndex(i)
      return
    endif
    i += 1
  EndWhile

  MissionParentScript:MissionType shipContract = new MissionParentScript:MissionType
  shipContract.missionTypeKeyword = MissionTypeShipContract
  shipContract.MissionCompletedCount = MissionCompletedShipContract
  shipContract.RandomStoryEventOrder = False

  Trace("Adding mission type... " + shipContract, False)
  MB_Parent.MissionTypes.Add(shipContract)
  CheckMissionTypeIndex(MB_Parent.MissionTypes.Length - 1)

  i = 0
  While i < AstroneerMBQuests.GetSize()
    Form mission = AstroneerMBQuests.GetAt(i)
    Trace("Adding mission... " + mission, False)
    MB_Parent.missionQuests.Add(mission as Astroneer:ShipContractMissionScript)
    i += 1
  EndWhile

  Trace("Loading mission packs...")
  LoadMissionPacks()

  ResetMissionBoard()
EndFunction

; 1.2.5 (B5): the mission board counts a finished mission under MissionTypes[mission.MissionType]. The plugin sets
; ShipContractMission's MissionType to 19 (vanilla has 0 to 18); before 1.2.5 it was 0, the Bounty type. 1.2.7: when
; another mod took index 19 first, ShipContractMissionScript's MissionComplete and MissionFailed count the contract
; themselves (MissionTypeIsOurs), so this is only a note in the log.
Function CheckMissionTypeIndex(Int aiIndex)
  MissionQuestScript mission = ContractMission as MissionQuestScript
  if mission == None
    return
  endif
  if mission.MissionType != aiIndex
    Trace("Ship contracts are mission type " + aiIndex + " on the mission board, not " + mission.MissionType + " (another mod added a mission type first); Astroneer counts finished contracts itself")
  else
    Trace("Ship contracts are mission type " + aiIndex, False)
  endif
EndFunction

Function LoadMissionPacks()
  Missions = new Astroneer:Pack:Mission[0]
  Astroneer:Pack consts = (Self as ScriptObject) as Astroneer:Pack

  ; Packs are called directly because the official compiler can't cast the Var
  ; returned by Utility.CallGlobalFunction to a struct array. Add new packs here.
  Trace("Loading Mission Pack: Astroneer:ShipContractMissionPack1", False)
  AddPackMissions(Astroneer:ShipContractMissionPack1.Missions(consts))
EndFunction

Function AddPackMissions(Astroneer:Pack:Mission[] packMissions)
  Int i = 0
  While i < packMissions.Length
    missions.Add(packMissions[i])
    i += 1
  EndWhile
EndFunction

; Creates a ContractShip and adds it to the player's ship list
spaceshipreference Function AddContractShip(Astroneer:Pack:Mission m)
  ; A handed-in or abandoned ship may still wait on the pad for the player to watch it leave. The new contract's
  ; ship lands on the same marker, so the waiting ship takes off now instead of sharing the pad.
  if PendingTakeoffs != None && PendingTakeoffs.Length > 0
    Trace("A new contract ship needs the pad; " + PendingTakeoffs.Length + " waiting ship(s) take off now")
    TakeOffPendingShips()
  endif
  ; HACK: This is a hack to get around the fact that the ship builder
  ; mutates the form it is given.
  Form ShipTemplate = Game.GetForm(m.ShipTemplate)
  spaceshipreference ship = GetLandingMarker().PlaceShipAtMe(ShipTemplate, 4, True, True, True, False, None, None, None, True)
  Trace("Created ship " + ship + " from template " + m.ShipTemplate)

  ship.AddKeyword(CannotBeSoldShipKeyword)
  ship.AddKeyword(CannotBeHomeShipKeyword)
  ship.AddKeyword(CannotBeCountedAgainstMaxShipsKeyword)
  ship.AddKeyword(CurrentContractShipKeyword)
  ship.SetValue(SpaceshipRegistration, 1.0)
  ship.SetOverrideName(m.Title)
  PlayerShipQuest.AddPlayerOwnedShip(ship)

  return ship
EndFunction

Function RemoveContractShip(spaceshipreference ship, Bool addToCollection)
  if addToCollection
    CompletedShips.AddRef(ship)
  endif

  ship.RemoveKeyword(CannotBeSoldShipKeyword)
  ship.RemoveKeyword(CannotBeHomeShipKeyword)
  ship.RemoveKeyword(CannotBeCountedAgainstMaxShipsKeyword)
  ship.RemoveKeyword(CurrentContractShipKeyword)
  ship.SetValue(SpaceshipRegistration, 0.0)
  ; Remove landing marker ref

  ship.SetLinkedRef(None, PlayerShipQuest.LandingMarkerKeyword, False)
  PlayerShipQuest.RemovePlayerShip(ship)
  ; Turning a ship in happens in conversation with Aria; taking off at once meant the player never saw
  ; it leave (test 20261030a). It waits for the player to walk up to it instead (WaitForPlayerNearShips).
  if PendingTakeoffs == None
    PendingTakeoffs = new spaceshipreference[0]
  endif
  PendingTakeoffs.Add(ship)
  if DialogueOpen
    Trace("RemoveContractShip: " + ship + " waits until the conversation ends")
    if !TakeoffCountdown
      StartTimer(TakeoffMaxWait, TakeoffTimerID)
    endif
  else
    WaitForPlayerNearShips()
  endif

  ResetLandingMarker()
EndFunction

; ---- 1.2.2: theft warning and crime (test 2026-11-12) -------------------------------------------------------
; In the 1.2.1 test the ship was handed in at 18:54:27 and flown off at 18:55 while it waited on the pad: the hand-in
; had unblocked the pilot seat. A ship is guarded from "all requirements met" (TurnInStage) until it takes off.

; 1.3.5: a handed-in or given-up ship that still waits on the pad.
Bool Function IsPendingTakeoff(spaceshipreference ship)
  return ship != None && PendingTakeoffs != None && PendingTakeoffs.Find(ship) >= 0
EndFunction

Bool Function IsStolen(spaceshipreference ship)
  return ship != None && StolenShips != None && StolenShips.Find(ship) >= 0
EndFunction

Bool Function IsGuardedShip(spaceshipreference ship)
  if ship == None || IsStolen(ship)
    return False
  endif
  if IsPendingTakeoff(ship)
    return True
  endif
  Astroneer:ShipContractMissionScript mission = ContractMission as Astroneer:ShipContractMissionScript
  ; 1.2.5 (P3): only while the ship still meets every requirement (ReadyForTurnIn), not just at stage 30.
  return mission != None && mission.ContractShip == ship && mission.GetStage() == mission.TurnInStage && mission.ReadyForTurnIn == 1
EndFunction

; Keeps the pilot seat blocked but shows its prompt, so using it sends OnActivate and the warning can appear.
Function GuardSeat(spaceshipreference ship, ObjectReference seat)
  if ship == None || seat == None
    return
  endif
  if GuardedShips == None
    GuardedShips = new spaceshipreference[0]
    GuardedSeats = new ObjectReference[0]
  endif
  Int i = GuardedShips.Find(ship)
  if i < 0
    GuardedShips.Add(ship)
    GuardedSeats.Add(seat)
    Self.RegisterForRemoteEvent(seat, "OnActivate")
    Trace("Theft guard on " + ship + ", pilot seat " + seat, False)
  elseif GuardedSeats[i] != seat
    ; 1.3.5: a change in the ship builder can give the ship a new pilot seat.
    if GuardedSeats[i] != None
      Self.UnregisterForRemoteEvent(GuardedSeats[i], "OnActivate")
    endif
    GuardedSeats[i] = seat
    Self.RegisterForRemoteEvent(seat, "OnActivate")
    Trace("Theft guard on " + ship + " moved to its new pilot seat " + seat, False)
  endif
  seat.BlockActivation(True, False)
EndFunction

; The ship took off or was stolen: its pilot seat works normally again.
Function UnguardShip(spaceshipreference ship)
  if GuardedShips == None
    return
  endif
  Int i = GuardedShips.Find(ship)
  if i < 0
    return
  endif
  ObjectReference seat = GuardedSeats[i]
  if seat != None
    Self.UnregisterForRemoteEvent(seat, "OnActivate")
    seat.BlockActivation(False, False)
  endif
  GuardedShips.Remove(i)
  GuardedSeats.Remove(i)
  Trace("Theft guard off " + ship, False)
EndFunction

; Returns 0 Leave, 1 Take it, -1 if a box is already open (or the message is missing).
Int Function AskTheft(String asWhere, spaceshipreference ship)
  if TheftBoxOpen || TheftWarningMessage == None
    return -1
  endif
  TheftBoxOpen = True
  Trace("Theft warning (" + asWhere + ") for " + ship)
  Int choice = TheftWarningMessage.Show()
  TheftBoxOpen = False
  if choice == 1
    Trace("Theft warning: player chose Take it")
  else
    Trace("Theft warning: player chose Leave")
  endif
  return choice
EndFunction

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
  Actor player = Game.GetPlayer()
  if akActionRef != player || GuardedSeats == None
    return
  endif
  Int i = GuardedSeats.Find(akSender)
  if i < 0
    return
  endif
  spaceshipreference ship = GuardedShips[i]
  if !IsGuardedShip(ship)
    return ; design stage: the seat stays blocked, as before 1.2.2
  endif
  if AskTheft("pilot seat", ship) == 1
    StealShip(ship)
    akSender.Activate(player, True)
  endif
EndEvent

; 1.2.5 (P1, user decision 2026-11-27): boarding shows a notice only. 1.2.2 to 1.2.4 asked Leave / Take it here, and
; Leave moved the player 105 m to the mission board; the box is now only at the pilot seat (OnActivate above).
Event Actor.OnEnterShipInterior(Actor akSender, ObjectReference akShip)
  spaceshipreference ship = akShip as spaceshipreference
  if !IsGuardedShip(ship)
    return
  endif
  Trace("Boarded the client's ship " + ship + "; notice shown", False)
  ShowNotice(BoardingNotice)
EndEvent

; Take it: the ship becomes the player's, unregistered like a vanilla stolen ship, with a UC bounty; UC security ships
; come the first time the player reaches space in it. Before the hand-in the contract fails (no reward).
Function StealShip(spaceshipreference ship)
  TakeShip(ship, False)
EndFunction

; 1.2.4: abPaid = paid Aria for it (Dialogue.BuyContractShip or LookAwayContractShip) with aiPaid credits: the contract is
; closed with no reward and no failure, and there's no crime. StolenShips holds stolen and paid-for ships alike (the
; theft guard skips both). 1.2.5 (A3): a bought ship comes registered. 1.2.7 (user decisions 2026-12-02): abRegister is
; False when Aria looked the other way (the ship stays unregistered); a stolen ship's UC bounty is TheftBounty plus the
; client's payment when it's taken after the hand-in (no value share: Papyrus can't read a ship's value).
Function TakeShip(spaceshipreference ship, Bool abPaid, Int aiPaid = 0, Bool abRegister = True)
  if ship == None || IsStolen(ship)
    return
  endif
  if StolenShips == None
    StolenShips = new spaceshipreference[0]
  endif
  StolenShips.Add(ship)
  Actor player = Game.GetPlayer()
  Astroneer:ShipContractMissionScript mission = ContractMission as Astroneer:ShipContractMissionScript
  Int handInReward = 0

  if mission != None && mission.ContractShip == ship
    ; 1.2.5 (B1, B6): a ship taken before the builder ever ran (or after a trip to space) is still hidden, and at the
    ; design stage its pilot seat is blocked with no prompt. Both before the contract's aliases are cleared.
    ObjectReference seat = mission.PilotSeat()
    if seat != None
      seat.BlockActivation(False, False)
    endif
    ship.SetExteriorLoadDoorInaccessible(False)
    if abPaid
      ; 1.2.8 (user decision 2026-12-02): a paid-for ship goes straight into the player's fleet, off the pad, the way
      ; the game keeps any owned ship that isn't the home ship; the player picks it at a ship technician. Left on the
      ; pad (1.2.4 to 1.2.7), the next contract's ship was placed on top of it (three ships on pad 2 in the 1.2.7 test).
      ship.Disable(False)
      Trace("Ship paid for before the hand-in: " + ship + "; it's in the player's fleet, off the pad; contract closed")
      mission.CloseBoughtContract()
    else
      if ship.IsDisabled()
        Trace("TakeShip: " + ship + " was hidden; it's on the pad now")
        ship.Enable(False)
      endif
      Trace("Ship stolen before the hand-in: " + ship + "; contract failed")
      ; StageFailed sees IsStolen and leaves the ship with the player instead of sending it off.
      mission.MissionFailed()
      mission.Stop()
      mission.Reset()
    endif
    ship.SetLinkedRef(None, PlayerShipQuest.LandingMarkerKeyword, False)
    ResetLandingMarker()
    ResetMissionBoard()
    ShowBoardObjective()
  else
    Trace("Ship stolen after the hand-in: " + ship)
    if PendingTakeoffs == None
      PendingTakeoffs = new spaceshipreference[0]
    endif
    Int i = PendingTakeoffs.Find(ship)
    if i >= 0
      PendingTakeoffs.Remove(i)
    endif
    if PendingTakeoffs.Length == 0
      ; No ship waits any more, so stop the countdown; the next hand-in starts its own.
      TakeoffCountdown = False
      CancelTimer(TakeoffTimerID)
      CancelTimer(TakeoffAboardTimerID)
    endif
    UnregisterForDistanceEvents(player, ship, TakeoffDistanceEventID)
    CompletedShips.RemoveRef(ship) ; or TrafficManager could send it out as traffic
    PlayerShipQuest.AddPlayerOwnedShip(ship)
    handInReward = TakeHandInReward(ship)
  endif

  ship.RemoveKeyword(CannotBeSoldShipKeyword)
  ship.RemoveKeyword(CannotBeHomeShipKeyword)
  ship.RemoveKeyword(CannotBeCountedAgainstMaxShipsKeyword)
  ship.RemoveKeyword(CurrentContractShipKeyword)
  UnguardShip(ship)

  if abPaid && abRegister
    ship.SetValue(SpaceshipRegistration, 1.0)
    ShowNotice(ShipBoughtMessage, aiPaid as Float)
    Trace("Bought ship " + ship + " for " + aiPaid + " credits: registered, no crime")
    return
  endif
  ship.SetValue(SpaceshipRegistration, 0.0)
  if abPaid
    ShowNotice(LookAwayMessage, aiPaid as Float)
    Trace("Aria looked the other way: " + ship + " for " + aiPaid + " credits: unregistered, no crime")
    return
  endif
  Int bounty = TheftBounty + handInReward
  if CrimeFactionUC != None
    CrimeFactionUC.ModCrimeGold(bounty, False)
  endif
  SecurityShipsPending = True
  ShowNotice(ShipStolenMessage, bounty as Float)
  Trace("Stolen ship " + ship + ": bounty " + TheftBounty + ", hand-in payment " + handInReward + ", UC bounty " + bounty + "; unregistered, security ships on the next trip to space")
EndFunction

; Called by TrafficManager when the player's ship arrives in space.
Function SpawnSecurityShips(spaceshipreference pShip)
  if !SecurityShipsPending || pShip == None || !IsStolen(pShip)
    return
  endif
  SecurityShipsPending = False
  if SecurityShipBase == None
    Trace("No SecurityShipBase; no security ships")
    return
  endif
  Int n = 0
  While n < SecurityShipCount
    spaceshipreference securityShip = pShip.PlaceShipAtMe(SecurityShipBase, 4, True, False, True, True)
    if securityShip != None
      securityShip.MoveNear(pShip, pShip.CONST_NearPosition_ForwardWide, pShip.CONST_NearDistance_Close, pShip.CONST_NearFacing_TotallyRandom)
      securityShip.EnableWithGravJump()
      securityShip.StartCombat(pShip)
      Trace("UC security ship " + securityShip + " sent after stolen ship " + pShip)
    endif
    n += 1
  EndWhile
EndFunction

; After Aria's intro (and when the player asks her for other contracts): mark the nearest mission board.
Function ShowBoardObjective()
  if BoardQuest == None || ContractInProgress()
    return
  endif
  if !BoardQuest.IsRunning()
    BoardQuest.Start()
  endif
  UpdateBoardMarker()
  BoardQuest.SetObjectiveCompleted(10, False)
  BoardQuest.SetObjectiveDisplayed(10, True, True)
  Trace("Mission board objective shown")
EndFunction

; Once a contract is accepted, ShipContractMission's "Speak with Aria Collins" takes over.
Function HideBoardObjective()
  if BoardQuest == None || !BoardQuest.IsRunning()
    return
  endif
  BoardQuest.SetObjectiveCompleted(10, True)
  ReferenceAlias boardMarker = BoardQuest.GetAlias(0) as ReferenceAlias
  ObjectReference marker = boardMarker.GetReference()
  boardMarker.Clear()
  DeleteBoardStandIn(marker)
  BoardQuest.Stop()
  Trace("Mission board objective done")
EndFunction

; Points the board objective at the board, or at a stand-in marker while the board isn't loaded. A stand-in that
; is already in place stays, so a cell load elsewhere doesn't replace it.
Function UpdateBoardMarker()
  if BoardQuest == None || !BoardQuest.IsRunning()
    return
  endif
  ReferenceAlias boardMarker = BoardQuest.GetAlias(0) as ReferenceAlias
  ObjectReference current = boardMarker.GetReference()
  ObjectReference board = Game.GetForm(BoardRefID) as ObjectReference
  if board != None
    if current != board
      boardMarker.ForceRefTo(board)
      DeleteBoardStandIn(current)
      Trace("Board objective on board " + board + " at " + board.GetPositionX() + ", " + board.GetPositionY() + ", " + board.GetPositionZ() + "; landing pad at " + ContractShipLandingMarker.GetPositionX() + ", " + ContractShipLandingMarker.GetPositionY() + ", " + ContractShipLandingMarker.GetPositionZ())
    endif
  elseif current == None
    ObjectReference marker = ContractShipLandingMarker.PlaceAtMe(ShipMarkerForm, 1, True, False, False, None, None, False)
    marker.MoveTo(ContractShipLandingMarker, BoardOffsetX, BoardOffsetY, BoardOffsetZ, False, False)
    boardMarker.ForceRefTo(marker)
    DeleteBoardStandIn(current)
    Trace("Board not loaded; stand-in marker at " + marker.GetPositionX() + ", " + marker.GetPositionY() + ", " + marker.GetPositionZ())
  endif
EndFunction

; Deletes a stand-in marker this script placed; never the board itself.
Function DeleteBoardStandIn(ObjectReference marker)
  if marker != None && marker.GetBaseObject() == ShipMarkerForm
    marker.Delete()
  endif
EndFunction

Bool Function ContractInProgress()
  if ContractMission == None || !ContractMission.IsRunning()
    return False
  endif
  Int stage = ContractMission.GetStage()
  return stage >= 10 && stage < 100
EndFunction

Function ResetLandingMarker()
  ShipMarker.TryToDelete()
  ObjectReference marker = ContractShipLandingMarker.PlaceAtMe(ShipMarkerForm, 1, True, False, False, None, None, True)
  Trace("Created marker and setting ref " + marker)
  ShipMarker.ForceRefTo(marker)
EndFunction

Function SetAllPartPowers(spaceshipreference ship, Int power)
  Int partType = 0
  While partType < 4
    Int partCount = ship.GetPartCount(partType)
    Int partIndex = 0
    While partIndex < partCount
      ship.SetPartPower(partType, partIndex, power)
      partIndex += 1
    EndWhile
    partType += 1
  EndWhile
EndFunction

Float Function GetObjectiveValue(spaceshipreference ship, Form objectiveType)
  Astroneer:Pack consts = (Self as ScriptObject) as Astroneer:Pack

  if (objectiveType == consts.ObjectiveCargo)
    return ship.GetShipMaxCargoWeight()

  elseif (objectiveType == consts.ObjectivePassengerSlots)
    return ship.GetValue(SpaceshipPassengerSlots)

  elseif (objectiveType == consts.ObjectiveEnginePower)
    return Math.Round(PowerOf(ship, SpaceshipBuildableEnginePower))

  elseif (objectiveType == consts.ObjectiveFuel)
    return ship.GetBaseValue(SpaceshipGravJumpFuel)

  elseif (objectiveType == consts.ObjectiveGravJumpRange)
    return ship.GetGravJumpRange()

  elseif (objectiveType == consts.ObjectiveHabs)
    return ship.GetExteriorRefs(SBShip_Hab).length

  elseif (objectiveType == consts.ObjectiveHull)
    return ship.GetValue(SpaceshipHealth)

  elseif (objectiveType == consts.ObjectiveMass)
    return ship.GetValue(SpaceshipMass)

  elseif (objectiveType == consts.ObjectiveReactorPower)
    return ship.GetValue(SpaceshipMaxPower)

  elseif (objectiveType == consts.ObjectiveShieldedCargo)
    return ship.GetValue(SpaceshipShieldedCargo)

  elseif (objectiveType == consts.ObjectiveShieldHealth)
    return ship.GetValue(SpaceshipShieldHealth)

  elseif (objectiveType == consts.ObjectiveShieldpower)
    return Math.Round(PowerOf(ship, SpaceshipBuildableShieldPower))

  elseif (objectiveType == consts.ObjectiveTopSpeed)
    return ship.GetValue(SpaceshipTopSpeed)

  elseif (objectiveType == consts.ObjectiveTotalWeaponPower)
    return Math.Round(PowerOf(ship, SpaceshipWeaponPowerGroup1) + PowerOf(ship, SpaceshipWeaponPowerGroup2) + PowerOf(ship, SpaceshipWeaponPowerGroup3))

  elseif (objectiveType == consts.ObjectiveWeaponPowerBallistic)
    return GetWeaponTypePower(ship, SpaceshipBallisticWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerContinuousBeam)
    return GetWeaponTypePower(ship, SpaceshipContinuousBeamWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerEM)
    return GetWeaponTypePower(ship, SpaceshipEMWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerEnergy)
    return GetWeaponTypePower(ship, SpaceshipEnergyWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerMissile)
    return GetWeaponTypePower(ship, SpaceshipMissileWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerParticle)
    return GetWeaponTypePower(ship, SpaceshipParticleWeapon)

  elseif (objectiveType == consts.ObjectiveWeaponPowerPlasma)
    return GetWeaponTypePower(ship, SpaceshipPlasmaWeapon)

  elseif (objectiveType == consts.ObjectiveWindows)
    return ship.GetExteriorRefs(SBShip_Window).length

  elseif (objectiveType == consts.ObjectiveThrust)
    return ship.GetValue(SpaceshipEngineThrust)

  elseif (objectiveType == consts.ObjectiveMobility)
    Float enginePower = PowerOf(ship, SpaceshipBuildableEnginePower)
    Float mass = ship.GetValue(SpaceshipMass)
    Float maneuveringThrust = ship.GetValue(SpaceshipManeuveringThrust)
    Float thrust = ship.GetValue(SpaceshipEngineThrust)
    Float thrustPerPower = ship.GetValue(SpaceshipThrustPerPower)
    if mass <= 0.0 || thrust <= 0.0
      return 0.0 ; no engine
    endif
    Float enginePowerPer = (thrustPerPower*enginePower) / thrust
    return Math.Clamp(Math.Round((11.9 * ((maneuveringThrust*enginePowerPer) / mass)) - 47.6), 0.0, 100.0)

  elseif (objectiveType == consts.ObjectiveHabArmory)
    return GetNumHabsByType(ship, consts.HabTypeArmory)

  elseif (objectiveType == consts.ObjectiveHabBattleStations)
    return GetNumHabsByType(ship, consts.HabTypeBattleStations)

  elseif (objectiveType == consts.ObjectiveHabBrig)
    return GetNumHabsByType(ship, consts.HabTypeBrig)

  elseif (objectiveType == consts.ObjectiveHabCaptainsQuarters)
    return GetNumHabsByType(ship, consts.HabTypeCaptainsQuarters)

  elseif (objectiveType == consts.ObjectiveHabCargo)
    return GetNumHabsByType(ship, consts.HabTypeCargo)

  elseif (objectiveType == consts.ObjectiveHabComputerCore)
    return GetNumHabsByType(ship, consts.HabTypeComputerCore)

  elseif (objectiveType == consts.ObjectiveHabControl)
    return GetNumHabsByType(ship, consts.HabTypeControl)

  elseif (objectiveType == consts.ObjectiveHabEngineering)
    return GetNumHabsByType(ship, consts.HabTypeEngineering)

  elseif (objectiveType == consts.ObjectiveHabInfirmary)
    return GetNumHabsByType(ship, consts.HabTypeInfirmary)

  elseif (objectiveType == consts.ObjectiveHabLivingSpace)
    return GetNumHabsByType(ship, consts.HabTypeLivingSpace)

  elseif (objectiveType == consts.ObjectiveHabMessHall)
    return GetNumHabsByType(ship, consts.HabTypeMessHall)
    
  elseif (objectiveType == consts.ObjectiveHabScienceLab)
    return GetNumHabsByType(ship, consts.HabTypeScienceLab)

  elseif (objectiveType == consts.ObjectiveHabStorage)
    return GetNumHabsByType(ship, consts.HabTypeStorage)

  elseif (objectiveType == consts.ObjectiveHabWorkshop)
    return GetNumHabsByType(ship, consts.HabTypeWorkshop)

  else
    return -1
  endif
EndFunction

Int Function GetNumHabsByType(spaceshipreference ship, FormList habType)
  Int count = 0
  ObjectReference[] habs = ship.GetExteriorRefs(SBShip_Hab)
  Int i = 0
  While i < habs.Length
    if habType.HasForm(habs[i].GetBaseObject())
      count += 1
    endif
    i += 1
  EndWhile
  return count
EndFunction

Float Function GetWeaponTypePower(spaceshipreference ship, Keyword type)
  Weapon group1 = ship.GetWeaponGroupBaseObject(ShipWeaponSystemGroup1Health)
  Weapon group2 = ship.GetWeaponGroupBaseObject(ShipWeaponSystemGroup2Health)
  Weapon group3 = ship.GetWeaponGroupBaseObject(ShipWeaponSystemGroup3Health)

  ; 1.3.5: every group of this type counts, rounded (7 power came out as 6.9999995, and the box showed 6).
  Float power = 0.0
  if group1 != None && group1.HasKeyword(type)
    power += PowerOf(ship, SpaceshipWeaponPowerGroup1)
  endif
  if group2 != None && group2.HasKeyword(type)
    power += PowerOf(ship, SpaceshipWeaponPowerGroup2)
  endif
  if group3 != None && group3.HasKeyword(type)
    power += PowerOf(ship, SpaceshipWeaponPowerGroup3)
  endif
  return Math.Round(power)
EndFunction

; 1.3.5: these ship values hold 1 / power, and 0 when the ship has no such part.
Float Function PowerOf(spaceshipreference ship, ActorValue akPart)
  Float share = ship.GetValue(akPart)
  if share <= 0.0
    return 0.0
  endif
  return 1.0 / share
EndFunction

Astroneer:Pack:Mission Function GenerateMission()
  Astroneer:Pack consts = (Self as ScriptObject) as Astroneer:Pack
  Astroneer:Pack:Mission[] filteredMissions = new Astroneer:Pack:Mission[0]
  Int i = 0
  While i < missions.Length
    if missions[i].MinLevel <= Game.GetPlayerLevel()
      filteredMissions.Add(missions[i])
    endif
    i += 1
  EndWhile
  Astroneer:Pack:Mission mission = Astroneer:Pack.Copy(filteredMissions[Utility.RandomInt(0, filteredMissions.Length-1)]) 

  if mission.Title == None
    mission.Title = ShipNames.GetAt(Utility.RandomInt(0, ShipNames.GetSize()-1)) as Message
  endif
  if mission.ShipType == None
    mission.ShipType = consts.ShipTypeFighter
  endif
  if mission.Text == None
    if mission.ShipType == consts.ShipTypeFighter
      mission.Text = consts.MissionTextsFighter.GetAt(Utility.RandomInt(0, consts.MissionTextsFighter.GetSize()-1)) as Message
    elseif mission.ShipType == consts.ShipTypeExplorer
      mission.Text = consts.MissionTextsExplorer.GetAt(Utility.RandomInt(0, consts.MissionTextsExplorer.GetSize()-1)) as Message
    elseif mission.ShipType == consts.ShipTypeHauler
      mission.Text = consts.MissionTextsHauler.GetAt(Utility.RandomInt(0, consts.MissionTextsHauler.GetSize()-1)) as Message
    elseif mission.ShipType == consts.ShipTypeInterceptor
      mission.Text = consts.MissionTextsInterceptor.GetAt(Utility.RandomInt(0, consts.MissionTextsInterceptor.GetSize()-1)) as Message
    elseif mission.ShipType == consts.ShipTypeLuxury
      mission.Text = consts.MissionTextsLuxury.GetAt(Utility.RandomInt(0, consts.MissionTextsLuxury.GetSize()-1)) as Message
    endif
  endif
  if mission.ShipTemplate == 0
    mission.ShipTemplate = consts.ShipTemplateFighter
  endif
  if mission.Difficulty == None
    mission.Difficulty = consts.DifficultyClassA
  endif
  
  return mission
EndFunction

Function ResetMissionBoard()
  Trace("ResetMissionBoard")
  Int i = 0
  While i < AstroneerMBQuests.GetSize()
    Quest mission = AstroneerMBQuests.GetAt(i) as Quest
    if mission.IsRunning() && mission.GetStage() > 5
      ; Return early if there is a mission that is in progress
      return
    endif
    mission.Stop()
    mission.Reset()
    i += 1
  EndWhile
  MissionTypeShipContract.SendStoryEvent(None, None, None, 0, 0)
EndFunction

ObjectReference Function GetLandingMarker()
  return ShipMarker.GetReference()
EndFunction

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
