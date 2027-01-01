ScriptName Astroneer:TrafficManager extends Quest

spaceshipreference Property SpawnedShip Auto
; 1.3.5: SQ_PlayerShip's own alias, so it is always the ship the player flies now. Until 1.3.4 it was this quest's copy,
; which a new game couldn't fill (no ship yet), so the quest never started: no ships met in space, no security ships.
ReferenceAlias Property PlayerShip Auto Const Mandatory
Astroneer:ParentQuest Property ParentQuest Auto Const Mandatory
Astroneer:ShipContractMissionScript Property ContractMission Auto Const Mandatory

Int CheckStateTimerID = 1 Const
Float TimerMin = 60.0 Const
Float TimerMax = 300.0 Const
Int SpawnPercentage = 10 Const
Int EnemySpawnPercentage = 25 Const

Event OnQuestInit()
  Trace("OnQuestInit")
  RegisterEvents()
EndEvent

; 1.3.5: also called by ParentQuest at every load, for a save whose quest still listens to its own copy of the ship.
Function RegisterEvents()
  ReferenceAlias ownCopy = Self.GetAlias(0) as ReferenceAlias
  if ownCopy != None
    Self.UnregisterForRemoteEvent(ownCopy, "OnLocationChange")
  endif
  Self.UnregisterForRemoteEvent(PlayerShip, "OnLocationChange")
  Self.RegisterForRemoteEvent(PlayerShip, "OnLocationChange")
  Trace("Following the player's ship " + PlayerShip.GetShipReference(), False)
EndFunction

; The player can board a ship met in space and keep it; from then on it isn't traffic.
Bool Function IsPlayersShip(spaceshipreference ship)
  return ship != None && (ship == PlayerShip.GetShipReference() || Game.IsPlayerSpaceshipOwner(ship))
EndFunction

Event ReferenceAlias.OnLocationChange(ReferenceAlias source, Location akOldLoc, Location akNewLoc)
  Trace("OnLocationChange", False)
  spaceshipreference pShip = PlayerShip.GetShipReference()
  if pShip == None
    return
  endif
  if IsPlayersShip(SpawnedShip)
    Trace("The player took " + SpawnedShip + "; it isn't traffic any more")
    SpawnedShip = None
  endif
  if pShip.IsInSpace()
    ResetTimer(5.0, 25.0)
    ; 1.2.2: a stolen contract ship's first trip to space brings UC security ships (once).
    ParentQuest.SpawnSecurityShips(pShip)
    ; 1.3.5: the contract ship is no longer hidden here. That had no known reason, and it never ran in a game started
    ; with the mod installed. Something else still hides it in space; ParentQuest.RestoreContractShip shows it again.
  else
    CancelTimer(CheckStateTimerID)
    if SpawnedShip != None
      SpawnedShip.Disable(False)
    endif
  endif
EndEvent

Function ResetTimer(Float min, Float max)
  Float timerDuration = Utility.RandomFloat(min, max)
  Self.StartTimer(TimerDuration, CheckStateTimerID)
  Trace("ResetTimer " + timerDuration, False)
EndFunction

Event OnTimer(Int timerID)
  spaceshipreference pShip = PlayerShip.GetShipReference()
  if pShip == None || !pShip.IsInSpace()
    return
  endif

  Trace("Checking to spawn ship", False)
  If timerID == CheckStateTimerID
    if Utility.RandomInt(0, 100) <= SpawnPercentage
      SpawnShip(Utility.RandomInt(0, 100) <= EnemySpawnPercentage)
    endif

    ResetTimer(TimerMin, TimerMax)
  EndIf
EndEvent

Function SpawnShip(Bool enemy)
  Trace("SpawnShip")
  spaceshipreference pShip = PlayerShip.GetShipReference()
  if pShip == None
    return
  endif
  ; 1.3.5: the player may be aboard the last ship, so it stays while it's docked with theirs.
  if SpawnedShip != None && SpawnedShip.IsDockedWith(pShip)
    Trace("The player's ship is docked with " + SpawnedShip + "; no new ship now")
    return
  endif
  ; 1.3.5: a ship that still waits on the pad for its takeoff isn't sent out.
  spaceshipreference[] ready = new spaceshipreference[0]
  Int i = ParentQuest.CompletedShips.GetCount() - 1
  while i >= 0 && ready.Length < 128
    spaceshipreference completed = ParentQuest.CompletedShips.GetAt(i) as spaceshipreference
    if completed == None || completed.IsDead() || IsPlayersShip(completed)
      ParentQuest.CompletedShips.RemoveRef(completed)
    elseif !ParentQuest.IsPendingTakeoff(completed)
      ready.Add(completed)
    endif
    i -= 1
  endwhile
  if ready.Length == 0
    Trace("No completed ships ready to fly")
    return
  endif
  spaceshipreference ship = ready[Utility.RandomInt(0, ready.Length - 1)]

  if SpawnedShip != None && !IsPlayersShip(SpawnedShip)
    SpawnedShip.DisableWithGravJump()
  endif
  SpawnedShip = ship


  ; reset ship
  ship.Reset(None)
  ship.RemoveFromAllFactions()
  if enemy
    Faction shipFaction = ParentQuest.EnemyShipFactions.GetAt(Utility.RandomInt(0, ParentQuest.EnemyShipFactions.GetSize()-1)) as Faction
    ship.AddToFaction(shipFaction)
  else
    Faction shipFaction = ParentQuest.ShipFactions.GetAt(Utility.RandomInt(0, ParentQuest.ShipFactions.GetSize()-1)) as Faction
    ship.AddToFaction(shipFaction)
  endif

  ship.MoveNear(pShip, pShip.CONST_NearPosition_ForwardWide, pShip.CONST_NearDistance_Close, pShip.CONST_NearFacing_TotallyRandom)

  ship.EnableWithGravJump()
  Form XMarker = Game.GetFormFromFile(59, "Starfield.esm")
  ObjectReference targetMarker = pShip.PlaceAtMe(XMarker, 1, False, False, True, None, None, True)
  targetMarker.MoveNear(pShip, pShip.CONST_NearPosition_Random, pShip.CONST_NearDistance_VeryLong, pShip.CONST_NearFacing_TotallyRandom)
  if !enemy
    ship.SetLinkedRef(targetMarker, None, False)
    ship.EvaluatePackage(True)
    ship.SetForwardVelocity(0.1)
  endif
EndFunction

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
