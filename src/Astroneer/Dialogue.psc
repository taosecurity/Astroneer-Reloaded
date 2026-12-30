ScriptName Astroneer:Dialogue extends TopicInfo

Function CompleteContract(ObjectReference speaker)
  Astroneer:ShipContractMissionScript mission = GetMission()
  mission.MissionComplete()
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.ResetMissionBoard()
EndFunction

Function ModifyContractShip(ObjectReference speaker)
  Trace("ModifyContractShip")
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  Astroneer:ShipContractMissionScript mission = GetMission()

  RefCollectionAlias ships = pq.PlayerShipQuest.PlayerShips
  pq.AtlasWorkshopMode = True

  if pq.BuilderDisabledShips == None
    pq.BuilderDisabledShips = new spaceshipreference[0]
  endif

  Int i = 0
  While i < ships.GetCount()
    spaceshipreference ship = ships.GetAt(i) as spaceshipreference
    if ship != mission.ContractShip && !ship.HasKeyword(pq.CannotBeModifiedShipKeyword)
      ship.AddKeyword(pq.CannotBeModifiedShipKeyword)
      pq.BuilderDisabledShips.Add(ship)
    endif
    i += 1
  EndWhile

  mission.ContractShip.Disable(False)
  Game.GetPlayer().ShowHangarMenu(0, GetAria(), mission.ContractShip, False)
EndFunction

Function ModifyShips(ObjectReference speaker)
  Trace("ModifyShips")
  Game.GetPlayer().ShowHangarMenu(0, GetAria(), None, False)
EndFunction

Function CompleteIntro(ObjectReference speaker)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.DialogueIntroComplete = 1
  ; Test 20261030a: after the intro, Aria's menu offered mission-board and ship options with no
  ; contract yet, which was confusing. Say how contracts start.
  ; 1.2.2 (test 2026-11-12): Debug.MessageBox doesn't wait, so the board quest's "=" prompt ran out while the note was
  ; on screen. Message.Show waits for OK; the board quest is offered after that.
  if pq.IntroHowToMessage != None
    Debug.Trace("[astroneer] intro complete; contract how-to shown")
    pq.IntroHowToMessage.Show()
    Debug.Trace("[astroneer] how-to closed; board objective offered")
  else
    Debug.MessageBox("Ship contracts: pick a ship-building contract from any mission board, then come back and talk to Aria to start building.")
    Debug.Trace("[astroneer] intro complete; contract how-to shown (no IntroHowToMessage)")
  endif
  ; Test 20261030c: a quest marker on the nearest mission board, until a contract is accepted.
  pq.ShowBoardObjective()
EndFunction

; "What do you think of this ship?" (test 20261030c): check the contract ship without leaving the conversation.
; If it meets every requirement, the turn-in line appears when her menu comes back.
Function CheckContractShip(ObjectReference speaker)
  Trace("CheckContractShip")
  Astroneer:ShipContractMissionScript mission = GetMission()
  if mission.ContractShip != None
    mission.EvaluateShip()
    mission.ShowRequirements()
  endif
EndFunction

; 1.2.3: "[Bribe: N credits] Let's call this one finished, Aria." -> Aria: "You got it!" (her recorded line). The
; dialogue condition already checked the stage and the player's credits; check again before taking them.
Function BribeAria(ObjectReference speaker)
  Astroneer:ShipContractMissionScript mission = GetMission()
  if mission.ContractShip == None || mission.GetStage() != mission.DesignStage || mission.Bribed || IsOver(mission)
    Trace("BribeAria: no unbribed contract at the design stage; nothing paid")
    return
  endif
  Int cost = mission.BribePrice()
  Actor player = Game.GetPlayer()
  MiscObject credits = Game.GetCredits()
  if player.GetItemCount(credits) < cost
    Trace("BribeAria: player has " + player.GetItemCount(credits) + " credits, price " + cost + "; nothing paid")
    return
  endif
  ; 1.2.5 (A2): the credits are spent; 1.2.3 and 1.2.4 moved them into Aria's inventory (the 4th argument).
  player.RemoveItem(credits, cost)
  ; 1.2.5 (A1, user decision 2026-11-27): the client pays no credits for a bribed contract; salvage and XP stay.
  mission.MarkBribed()
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.ShowNotice(pq.BribePaidMessage, cost as Float)
  Trace("BribeAria: paid " + cost + " credits; no credits at the hand-in; contract set to hand-in")
  mission.HackCurrentContract()
EndFunction

; 1.2.4: "[Buy the ship: N credits] I'd like to keep this one, Aria." -> Aria: "Absolutely!" (her recorded line). N is the
; full credit reward. The contract is closed (no reward, no failure) and the ship is the player's, with no crime.
; 1.2.5 (A3): the bought ship comes registered. 1.2.7: N is always the reward (Papyrus can't read a ship's value), and
; a bribed contract can't be bought (its ship goes to the client).
Function BuyContractShip(ObjectReference speaker)
  Astroneer:ShipContractMissionScript mission = GetMission()
  PayForContractShip("BuyContractShip", mission.BuyoutPrice(), True)
EndFunction

; 1.2.7 (user decision 2026-12-02): "[Look the other way: N credits] I'm taking this one, Aria. You never saw me." -> Aria:
; "Of course!" (her recorded line). N is half the buy price. Like the buy, but the ship stays unregistered.
Function LookAwayContractShip(ObjectReference speaker)
  Astroneer:ShipContractMissionScript mission = GetMission()
  PayForContractShip("LookAwayContractShip", mission.LookAwayPrice(), False)
EndFunction

Function PayForContractShip(String asWhat, Int aiCost, Bool abRegister)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  Astroneer:ShipContractMissionScript mission = GetMission()
  Int stage = mission.GetStage()
  spaceshipreference ship = mission.ContractShip
  if ship == None || stage < mission.DesignStage || stage > mission.TurnInStage || mission.Bribed || IsOver(mission)
    Trace(asWhat + ": no unbribed contract ship (stage " + stage + ", bribed " + mission.Bribed + "); nothing paid")
    return
  endif
  Actor player = Game.GetPlayer()
  MiscObject credits = Game.GetCredits()
  if player.GetItemCount(credits) < aiCost
    Trace(asWhat + ": player has " + player.GetItemCount(credits) + " credits, price " + aiCost + "; nothing paid")
    return
  endif
  player.RemoveItem(credits, aiCost) ; 1.2.5 (A2): spent, not given to Aria
  Trace(asWhat + ": paid " + aiCost + " credits for " + ship)
  pq.TakeShip(ship, True, aiCost, abRegister)
EndFunction

; 1.3.5: the hand-in marks the contract complete about a second before its stage says so.
Bool Function IsOver(Astroneer:ShipContractMissionScript mission)
  return mission.PlayerCompletedQuest || mission.PlayerFailedQuest
EndFunction

Function CompleteDialogueReflect(ObjectReference speaker)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.DialogueReflectComplete = 1
EndFunction

Function CompleteDialogueBackground(ObjectReference speaker)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.DialogueBackgroundComplete = 1
EndFunction

Function CompleteDialogueBadNews(ObjectReference speaker)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.DialogueBadNewsComplete = 1
EndFunction

Function SetDesignStage(ObjectReference speaker)
  Astroneer:ShipContractMissionScript mission = GetMission()
  mission.SetStage(mission.DesignStage)
EndFunction

Function AbandonContract(ObjectReference speaker)
  GetMission().MissionFailed()
  GetMission().Stop()
  GetMission().Reset()
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.ResetMissionBoard()
  pq.ShowBoardObjective()
EndFunction

Function ResetMissions(ObjectReference speaker)
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  pq.ResetMissionBoard()
  pq.ShowBoardObjective()
EndFunction

Actor Function GetAria()
  return (GetOwningQuest().GetAlias(0) as ReferenceAlias).GetActorReference()
EndFunction

Astroneer:ShipContractMissionScript Function GetMission()
  Astroneer:ParentQuest pq = GetOwningQuest() as Astroneer:ParentQuest
  return pq.AstroneerMBQuests.GetAt(0) as Astroneer:ShipContractMissionScript
EndFunction

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
