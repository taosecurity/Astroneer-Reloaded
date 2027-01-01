ScriptName Astroneer:ShipContractMissionScript Extends missionquestscript Conditional

;-- Properties --------------------------------------

Group ObjectiveGlobals
  GlobalVariable Property ObjectiveValue_01 Auto Const
  GlobalVariable Property ObjectiveValue_02 Auto Const
  GlobalVariable Property ObjectiveValue_03 Auto Const
  GlobalVariable Property ObjectiveValue_04 Auto Const
  GlobalVariable Property ObjectiveValue_05 Auto Const

  GlobalVariable Property ObjectiveTotal_01 Auto Const
  GlobalVariable Property ObjectiveTotal_02 Auto Const
  GlobalVariable Property ObjectiveTotal_03 Auto Const
  GlobalVariable Property ObjectiveTotal_04 Auto Const
  GlobalVariable Property ObjectiveTotal_05 Auto Const
EndGroup

Group ObjectiveIndexes
  Int Property ShipObjective_ReactorClass = 10 Auto Const
  Int Property ShipObjective_01 = 11 Auto Const
  Int Property ShipObjective_02 = 12 Auto Const
  Int Property ShipObjective_03 = 13 Auto Const
  Int Property ShipObjective_04 = 14 Auto Const
  Int Property ShipObjective_05 = 15 Auto Const
  Int Property CompleteObjective = 100 Auto Const
EndGroup

Group Salvage
  Form Property SalvageFighter Auto Const Mandatory
  Form Property SalvageExplorer Auto Const Mandatory
  Form Property SalvageHauler Auto Const Mandatory
  Form Property SalvageInterceptor Auto Const Mandatory
  Form Property SalvageLuxury Auto Const Mandatory
EndGroup

Group ShipModuleClass
  Keyword Property ShipModuleClassA Auto Const Mandatory
  Keyword Property ShipModuleClassB Auto Const Mandatory
  Keyword Property ShipModuleClassC Auto Const Mandatory
  Keyword Property ShipModuleClassM Auto Const Mandatory
EndGroup

Astroneer:ParentQuest Property AstroneerParent Auto Const Mandatory
Message Property CompleteMessage Auto Const Mandatory

; Blank form (book) used for text replacement
Form Property TextReplacementForm Auto Const Mandatory
Message Property BlankMessage Auto Const Mandatory

; 1.3.3 (Creations, user decision 2026-12-09): Xbox and PlayStation show no Debug.MessageBox or Debug.Notification, so
; the requirements box and the "Contract requirements met" line are Message records (tools\esm-fixup, BejASTN_*), shown
; with Show() on every platform in the PC wording. The boxes use the quest's text replacement: the requirement names and
; numbers come from the objectives' own aliases and globals, and the marks and reactor class letter from the aliases below.
Group RequirementMessages
  Message Property RequirementsMetMessage Auto Const     ; "Contract requirements met: %.0f of %.0f"
  Message Property RequirementsDoneMessage Auto Const    ; the same, plus " - return to Aria"
  Message[] Property BuilderBoxes Auto Const             ; index BuilderBoxIndex(reactor row, all met, rows)
  Message Property MarkMet Auto Const                    ; "[x]"
  Message Property MarkUnmet Auto Const                  ; "[ ]"
  Message[] Property ReactorClassLetters Auto Const      ; A, B, C, M
  Int Property MarkReactorAlias = 23 Auto Const
  Int Property MarkAlias01 = 24 Auto Const               ; 24-28: the marks for requirements 1-5
  Int Property ReactorClassAlias = 29 Auto Const
  Message[] Property RequirementTips Auto Const          ; 1.3.5: index requirement rows (0-5), plus 6 with a reactor row
  GlobalVariable[] Property TipValues Auto Const         ; 1.3.5: the values the tip shows, requirements 1-5
EndGroup

Astroneer:Pack:Mission Property Mission Auto
spaceshipreference Property ContractShip Auto

Int Property DesignStage = 20 Auto Const
Int Property TurnInStage = 30 Auto Const

Int Property ShipType = 0 Auto Conditional

; 1.2.2 test helper: console cgf "Astroneer.DebugHackContract". Every requirement counts as met for this contract.
Bool Property HackContract = False Auto

; 1.2.5 (P3, user decision 2026-11-27): 1 while the contract ship meets every requirement. The hand-in lines check it
; (GetVMQuestVariable ::ReadyForTurnIn_var), because stage 30 stays set when a requirement breaks again.
Int Property ReadyForTurnIn = 0 Auto Conditional

; 1.2.5 (A1, user decision 2026-11-27): a bribed contract pays its salvage and XP, but the client pays no credits.
; 1.2.6: Conditional, so Aria's closing lines that say credits were sent check ::Bribed_var == 0.
Bool Property Bribed = False Auto Conditional

; 1.2.5 (B2): the contract ship has been shown on the pad (EnableShip), so it's shown again after a trip to space.
Bool Property ShipShown = False Auto

;-- Functions ---------------------------------------

Event OnQuestStarted()
  Trace("OnQuestStarted")
  Self.Mission = AstroneerParent.GenerateMission()
  Self.ShipType = GetShipType()
  Trace("ShipType: " + Self.ShipType)
  ClearContractFlags()

  UpdateObjectiveTargets()
  Parent.OnQuestStarted()
EndEvent

Int Function GetActualReward()
  if Bribed
    return 0
  endif
  return Mission.RewardCredits
EndFunction

Function ClearContractFlags()
  HackContract = False
  Bribed = False
  ReadyForTurnIn = 0
  ShipShown = False
EndFunction

; 1.2.5 (A1): called by Dialogue.BribeAria. The stage 100 reward pays the instance value of RewardAmountGlobalActual
; (MB_ShipContractReward), so it's set to 0 here; the salvage and XP are unchanged.
Function MarkBribed()
  Bribed = True
  RewardAmountGlobalActual.SetValue(0.0)
  UpdateCurrentInstanceGlobal(RewardAmountGlobalActual)
  Trace("Bribed: the client pays no credits for this contract (salvage and XP stay)", False)
EndFunction

; 1.2.7: a finished mission is counted by the board under MissionTypes[MissionType], and MissionType is a Const 19. When
; another mod adds a mission type first, index 19 is that mod's type (the 1.2.6 test: ship contracts were 21), so the
; vanilla bookkeeping would show that type's message and count the contract toward it. Then these overrides do the same
; steps as MissionQuestScript's, but count the contract in Astroneer's own global and skip the other type's message.
Bool Function MissionTypeIsOurs()
  MissionParentScript:MissionType[] types = MissionParent.MissionTypes
  return MissionType >= 0 && MissionType < types.Length && types[MissionType].missionTypeKeyword == AstroneerParent.MissionTypeShipContract
EndFunction

Guard ContractStateGuard ProtectsFunctionLogic

Function MissionComplete()
  if MissionTypeIsOurs()
    Parent.MissionComplete()
    return
  endif
  Trace("MissionComplete: mission type " + MissionType + " on the board isn't ship contracts; counted by Astroneer")
  LockGuard ContractStateGuard
    if PlayerAcceptedQuest && PlayerFailedQuest == False && PlayerCompletedQuest == False
      PlayerCompletedQuest = True
      AstroneerParent.MissionCompletedShipContract.Mod(1.0)
      MissionParent.SendMissionCompletedEvent(Self)
      if Utility.IsGameMenuPaused() == False
        Utility.Wait(1.0)
      endif
      CompleteAllObjectives()
      StopQuestTimer()
      SetStage(CompleteStage)
    endif
    if ShutdownOnCompletion
      MissionShutdown()
    endif
  EndLockGuard
EndFunction

Function MissionFailed()
  if MissionTypeIsOurs()
    Parent.MissionFailed()
    return
  endif
  Trace("MissionFailed: mission type " + MissionType + " on the board isn't ship contracts; no other type's message")
  LockGuard ContractStateGuard
    if PlayerAcceptedQuest && PlayerCompletedQuest == False
      PlayerFailedQuest = True
      MissionParent.SendMissionCompletedEvent(Self, True)
      FailAllObjectives()
      SetStage(FailStage)
      StopQuestTimer()
      if ShutdownOnFailure
        MissionShutdown()
      endif
    endif
  EndLockGuard
EndFunction

; 1.3.5: the player rejected the contract in the Missions menu. The same steps as giving it up with Aria
; (Dialogue.AbandonContract), so a new contract is on the board at once.
Function HandleOnQuestRejected()
  Trace("HandleOnQuestRejected")
  Bool accepted = PlayerAcceptedQuest
  Parent.HandleOnQuestRejected()
  if accepted
    Self.Stop()
    Self.Reset()
    AstroneerParent.ResetMissionBoard()
    AstroneerParent.ShowBoardObjective()
  endif
EndFunction

Event OnStageSet(Int stageId, Int itemId)
  Trace("OnStageSet " + stageId + " " + itemId)
  if(stageId == ReadyStage)
    StageReady()
    return
  endif

  if(stageId == AcceptStage)
    StageAccepted()
    return
  endif

  if(stageId == DesignStage)
    StageDesign()
    return
  endif

  if(stageId == TurnInStage)
    StageTurnIn()
    return
  endif

  if(stageId == CompleteStage)
    StageCompleted()
    return
  endif

  if(stageId == FailStage)
    StageFailed()
    return
  endif
EndEvent

Function ResetAliases()
  Trace("ResetAliases")
  FillRef(Self.GetAlias(9) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(10) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(11) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(12) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(13) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(14) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(15) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(16) as ReferenceAlias, BlankMessage)
  FillRef(Self.GetAlias(17) as ReferenceAlias, BlankMessage)
  ClearBoxAliases()
EndFunction

; 1.3.3 (review round 1): the requirements box's text aliases (marks and reactor class letter) are emptied with the
; other text aliases, and at the end of a contract, so their placed text references go away between contracts.
Function ClearBoxAliases()
  Int id = MarkReactorAlias
  While id <= ReactorClassAlias
    ReferenceAlias textAlias = Self.GetAlias(id) as ReferenceAlias
    if textAlias != None
      ; Like FillRef: delete only our own text references, then empty the alias.
      if textAlias.IsFilled() && textAlias.GetReference().GetBaseObject() == TextReplacementForm
        textAlias.TryToDelete()
      endif
      textAlias.Clear()
    endif
    id += 1
  EndWhile
EndFunction

Function ResetGlobals()
  ObjectiveValue_01.SetValue(0.0)
  Self.UpdateCurrentInstanceGlobal(ObjectiveValue_01)
  ObjectiveValue_02.SetValue(0.0)
  Self.UpdateCurrentInstanceGlobal(ObjectiveValue_02)
  ObjectiveValue_03.SetValue(0.0)
  Self.UpdateCurrentInstanceGlobal(ObjectiveValue_03)
  ObjectiveValue_04.SetValue(0.0)
  Self.UpdateCurrentInstanceGlobal(ObjectiveValue_04)
  ObjectiveValue_05.SetValue(0.0)
  Self.UpdateCurrentInstanceGlobal(ObjectiveValue_05)
EndFunction

Function StageReady()
  FillRef(Self.GetAlias(9) as ReferenceAlias, Mission.Text)
  FillRef(Self.GetAlias(10) as ReferenceAlias, Mission.Title)
  FillRef(Self.GetAlias(11) as ReferenceAlias, Mission.Difficulty)
  FillRef(Self.GetAlias(12) as ReferenceAlias, Mission.Objective01)
  FillRef(Self.GetAlias(13) as ReferenceAlias, Mission.Objective02)
  FillRef(Self.GetAlias(14) as ReferenceAlias, Mission.Objective03)
  FillRef(Self.GetAlias(15) as ReferenceAlias, Mission.Objective04)
  FillRef(Self.GetAlias(16) as ReferenceAlias, Mission.Objective05)
  FillRef(Self.GetAlias(17) as ReferenceAlias, Mission.ShipType)

  UpdateObjectiveTargets()
EndFunction

Function StageAccepted()
  Trace("StageAccepted")
  AstroneerParent.HideBoardObjective()
  Self.SetObjectiveDisplayedAtTop(0)

  if UseReactorClass()
    Self.SetObjectiveDisplayed(ShipObjective_ReactorClass, True, False)
  endif

  if mission.Objective01 != None
    Self.SetObjectiveDisplayed(ShipObjective_01, True, False)
  endif
  if mission.Objective02 != None
    Self.SetObjectiveDisplayed(ShipObjective_02, True, False)
  endif
  if mission.Objective03 != None
    Self.SetObjectiveDisplayed(ShipObjective_03, True, False)
  endif
  if mission.Objective04 != None
    Self.SetObjectiveDisplayed(ShipObjective_04, True, False)
  endif
  if mission.Objective05 != None
    Self.SetObjectiveDisplayed(ShipObjective_05, True, False)
  endif
EndFunction

Function StageDesign()
  Trace("StageDesign")

  Self.ContractShip = AstroneerParent.AddContractShip(Mission)
  AstroneerParent.SetContractPrices(BribePrice(), BuyoutPrice(), LookAwayPrice())

  Actor player = Game.GetPlayer()
  Self.RegisterForRemoteEvent(player, "OnPlayerModifiedShip")
  Self.RegisterForMenuOpenCloseEvent("SpaceshipEditorMenu")

  UpdateObjectiveValues()

  if UseReactorClass()
    Self.SetObjectiveDisplayed(ShipObjective_ReactorClass, True, False)
  endif

  ; 1.2.5 (P2, user decision 2026-11-27): "Speak with Aria Collins" stays (with its marker on her) until every
  ; requirement is met (EvaluateShip); 1.2.4 completed it here, leaving no marker back to her builder.
EndFunction

Function StageCompleted()
  Trace("StageCompleted")

  Actor player = Game.GetPlayer()
  Self.UnRegisterForRemoteEvent(player, "OnPlayerModifiedShip")
  Self.UnregisterForMenuOpenCloseEvent("SpaceshipEditorMenu")
  Int salvage = GetSalvageRewardAmount()
  Player.AddItem(GetSalvageForm(), salvage, False)
  Int paid = GetActualReward()
  Trace("Hand-in: the client paid " + paid + " credits (bribed: " + Bribed + "), salvage " + salvage)

  ; 1.2.2: the pilot seat stays blocked (theft warning) until the handed-in ship takes off; 1.2.1 unblocked it here.
  AstroneerParent.GuardSeat(Self.ContractShip, PilotSeat())
  (Self.GetAlias(20) as ReferenceAlias).Clear()
  (Self.GetAlias(21) as LocationAlias).Clear()
  (Self.GetAlias(22) as ReferenceAlias).Clear()
  ClearBoxAliases()
  ; 1.2.5 (A3): a theft after the hand-in adds what the client paid to the bounty.
  AstroneerParent.RecordHandInReward(Self.ContractShip, paid)
  AstroneerParent.RemoveContractShip(Self.ContractShip, True)
  Self.ContractShip = None
  ClearContractFlags()
  ResetGlobals()
EndFunction

ObjectReference Function PilotSeat()
  return (Self.GetAlias(22) as ReferenceAlias).GetReference()
EndFunction

Function StageFailed()
  Trace("StageFailed")

  Actor player = Game.GetPlayer()
  Self.UnRegisterForRemoteEvent(player, "OnPlayerModifiedShip")
  Self.UnregisterForMenuOpenCloseEvent("SpaceshipEditorMenu")

  ; 1.2.2: a stolen ship stays with the player (ParentQuest.StealShip); any other ship waits on the pad, guarded.
  Bool stolen = AstroneerParent.IsStolen(Self.ContractShip)
  if !stolen
    AstroneerParent.GuardSeat(Self.ContractShip, PilotSeat())
  endif
  (Self.GetAlias(20) as ReferenceAlias).Clear()
  (Self.GetAlias(21) as LocationAlias).Clear()
  (Self.GetAlias(22) as ReferenceAlias).Clear()
  ClearBoxAliases()
  if stolen
    Trace("StageFailed: contract ship was stolen; it stays with the player")
  elseif Self.ContractShip == None
    Trace("StageFailed: no contract ship")
  else
    AstroneerParent.RemoveContractShip(Self.ContractShip, False)
  endif
  Self.ContractShip = None
  ClearContractFlags()
  ResetGlobals()
EndFunction

Function StageTurnIn()
EndFunction

Function FillRef(ReferenceAlias akAlias, Message akMessage)
  Trace("FillRef " + akAlias + " " + akMessage, False)

  if akAlias.isFilled() && akAlias.GetReference().GetBaseObject() == TextReplacementForm
    akAlias.TryToDelete()
  endif

  ; 1.2.5 (B7): abDeleteWhenAble True, so a text reference goes away once no alias holds it (Stop and Reset clear
  ; the aliases first, which left 9 references behind on every contract roll).
  ObjectReference item = Game.GetPlayer().PlaceAtMe(TextReplacementForm, 1, True, True, True, None, None, False)
  akAlias.ForceRefTo(item)

  if akMessage != None
    item.SetOverrideName(akMessage)
  else
    item.SetOverrideName(BlankMessage)
  endif
EndFunction


Event Actor.OnPlayerModifiedShip(Actor akActor, spaceshipreference akShip)
  if(akShip == Self.ContractShip)
    Trace("OnPlayerModifiedShip", False)
    ; Show the ship before counting, also while the builder is open: a changed ship that is still hidden reports no habs
    ; (log 20270101-151541: 0 storerooms in the box, 2 once it was shown).
    EnableShip(False)
    EvaluateShip()
    ShowRequirements()
    if BuilderOpen
      ShowRequirementsTip() ; before the box, which waits until the player closes it
      ShowBuilderRequirements()
    endif
  endif
EndEvent

; 1.3.5 (user, 2027-01-01): the requirements stay on screen while Aria's builder is open with the contract ship, as a
; help message without a time limit (MQ101Script shows its tutorials the same way). The numbers change when the player
; accepts a change: the game reports nothing before that. AtlasWorkshopMode is set only by Dialogue.ModifyContractShip,
; so other shops and "I'd like to modify my ships" show no tip.
String TipEvent = "BejASTN_Requirements" Const
Message ShownTip = None

Function ShowRequirementsTip()
  if !BuilderOpen || ContractShip == None || !AstroneerParent.AtlasWorkshopMode
    return
  endif
  Message[] types = new Message[5]
  types[0] = Mission.Objective01
  types[1] = Mission.Objective02
  types[2] = Mission.Objective03
  types[3] = Mission.Objective04
  types[4] = Mission.Objective05
  GlobalVariable[] values = new GlobalVariable[5]
  values[0] = ObjectiveValue_01
  values[1] = ObjectiveValue_02
  values[2] = ObjectiveValue_03
  values[3] = ObjectiveValue_04
  values[4] = ObjectiveValue_05
  Int index = 0
  if UseReactorClass()
    index = 6
    SetMark(MarkReactorAlias, ShipObjective_ReactorClass)
    SetAliasText(ReactorClassAlias, ReactorClassLetter())
  endif
  Int rows = 0
  While rows < types.Length && types[rows] != None
    SetMark(MarkAlias01 + rows, ShipObjective_01 + rows)
    TipValues[rows].SetValue(ShownValue(values[rows], types[rows]))
    UpdateCurrentInstanceGlobal(TipValues[rows])
    rows += 1
  EndWhile
  index += rows
  HideRequirementsTip()
  Message tip = RequirementTips[index]
  ShownTip = tip
  tip.ShowAsHelpMessage(TipEvent, 0.0, 0.0, 0)
  Trace("Requirements tip shown: layout " + index, False)
  ; Filling the texts takes a moment: if the builder closed meanwhile, nothing else would remove the tip.
  if !BuilderOpen
    ShownTip = tip
    HideRequirementsTip()
  endif
EndFunction

Function HideRequirementsTip()
  if ShownTip != None
    ShownTip.UnshowAsHelpMessage()
    Message.ResetHelpMessage(TipEvent) ; an event's message shows once until it is reset
    ShownTip = None
    Trace("Requirements tip removed", False)
  endif
EndFunction

; While the builder is open, every accepted ship change that alters the list shows it in a message box (unchanged
; lists aren't shown again).
Bool BuilderOpen = False
String LastBuilderReport = ""

; 1.3.3 (review rounds 1 and 2): Message.Show waits until the player closes the box, and every ship change runs this
; again. The marks are shared aliases, so only one box shows at a time: a change made while it is open is noted, and
; once it closes the newest list shows once (if what the box would show changed and the builder is still open).
; Opening the builder clears a stuck flag and starts a new BoxGeneration, so a Show() left from an earlier visit that
; returns late can't clear the flag of a newer box or show another one.
Bool BoxShowing = False
Bool BoxPending = False
Int BoxGeneration = 0

Function ShowBuilderRequirements()
  if BoxShowing
    if !BoxPending
      Trace("Requirements box still open; the newest list shows after it closes", False)
    endif
    BoxPending = True
    return
  endif
  BoxShowing = True
  BoxGeneration += 1
  Int generation = BoxGeneration
  ShowBuilderBox()
  While BoxPending && BuilderOpen && generation == BoxGeneration
    BoxPending = False
    Trace("Requirements box closed; showing the newest list", False)
    ShowBuilderBox()
  EndWhile
  if generation == BoxGeneration
    BoxPending = False
    BoxShowing = False
  else
    Trace("A requirements box from an earlier builder visit closed late; the newer box keeps its flag", False)
  endif
EndFunction

; Called when the builder opens: no box of ours can be open there yet.
Function ResetBoxFlags()
  BoxGeneration += 1
  if BoxShowing
    Trace("WARNING: the requirements box was still marked open when the builder opened; reset", False)
  endif
  BoxShowing = False
  BoxPending = False
EndFunction

; 1.3.3: the box as a Message record (see RequirementMessages). Same marks as RequirementsReport. The current values
; are Show() arguments 3-7, rounded so they agree with the mark: text replacement can't show a decimal, and 29.6 of an
; "at least 30" requirement shown as "30 / 30" next to "[ ]" would look met. So "at least" values round down and the
; "at most" one (Max Mass) rounds up. The targets are whole numbers in every contract. With the HackContract test
; helper on, a met row shows its target, because the ship's value isn't what made it count as met.
; Review round 2: the box is shown again only when what it shows changes (layout, marks and shown values), which is
; read from the same globals and objectives the box uses.
Function ShowBuilderBox()
  Bool reactor = UseReactorClass()
  Int total = 0
  Int met = 0
  String marks = ""
  if reactor
    total += 1
    if SetMark(MarkReactorAlias, ShipObjective_ReactorClass)
      met += 1
      marks += "x"
    else
      marks += "-"
    endif
    SetAliasText(ReactorClassAlias, ReactorClassLetter())
  endif
  Message[] types = new Message[5]
  types[0] = Mission.Objective01
  types[1] = Mission.Objective02
  types[2] = Mission.Objective03
  types[3] = Mission.Objective04
  types[4] = Mission.Objective05
  GlobalVariable[] values = new GlobalVariable[5]
  values[0] = ObjectiveValue_01
  values[1] = ObjectiveValue_02
  values[2] = ObjectiveValue_03
  values[3] = ObjectiveValue_04
  values[4] = ObjectiveValue_05
  Float[] targets = new Float[5]
  targets[0] = Mission.ObjectiveTarget01
  targets[1] = Mission.ObjectiveTarget02
  targets[2] = Mission.ObjectiveTarget03
  targets[3] = Mission.ObjectiveTarget04
  targets[4] = Mission.ObjectiveTarget05
  Float[] shown = new Float[5]
  String shownLog = ""
  Int rows = 0
  Int i = 0
  While i < types.Length
    if types[i] != None
      if i != rows
        ; Every contract fills its requirements from the first slot on, so this never happens; the box would show the
        ; wrong rows, so say so in the log.
        Trace("WARNING: requirement slot " + (i + 1) + " is filled after an empty slot; the box shows slots 1-" + rows, False)
      else
        rows += 1
        total += 1
        Bool rowMet = SetMark(MarkAlias01 + i, ShipObjective_01 + i)
        if rowMet
          met += 1
          marks += "x"
        else
          marks += "-"
        endif
        if HackContract && rowMet
          shown[i] = targets[i]
        else
          shown[i] = ShownValue(values[i], types[i])
        endif
        shownLog += " " + (shown[i] as Int)
      endif
    endif
    i += 1
  EndWhile
  Int index = BuilderBoxIndex(reactor, met == total, rows)
  String shownKey = "layout " + index + ", " + met + " of " + total + " met; marks " + marks + "; values shown:" + shownLog
  if shownKey == LastBuilderReport
    return
  endif
  LastBuilderReport = shownKey
  Trace("Builder requirements box:\n" + RequirementsReport(), False)
  if BuilderBoxes == None || index >= BuilderBoxes.Length || BuilderBoxes[index] == None
    Trace("WARNING: no requirements box record for layout " + index + " (BuilderBoxes property empty); nothing shown", False)
    return
  endif
  if HackContract
    Trace("HackContract is on: met rows show their targets, not the ship's values", False)
  endif
  Trace("Requirements box shown: " + shownKey, False)
  BuilderBoxes[index].Show(met, total, shown[0], shown[1], shown[2], shown[3], shown[4])
EndFunction

; The value the box shows for a requirement: the objective global (the value the objective was checked against),
; rounded down for "at least" requirements and up for Max Mass (ModObjectiveGlobal counts down only for mass), so a
; shown value reaches the whole-number target only when the requirement is met.
Float Function ShownValue(GlobalVariable akValue, Message akType)
  if akValue == None
    Trace("WARNING: an ObjectiveValue global is missing; the box shows 0 for it", False)
    return 0.0
  endif
  Float value = akValue.GetValue()
  Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if akType == consts.ObjectiveMass
    return Math.Ceiling(value) as Float
  endif
  return Math.Floor(value) as Float
EndFunction

; The esm-fixup order: reactor row (0, 1) x all met (0, 1) x requirement rows (0-5).
Int Function BuilderBoxIndex(Bool abReactor, Bool abAllMet, Int aiRows)
  Int index = aiRows
  if abAllMet
    index += 6
  endif
  if abReactor
    index += 12
  endif
  return index
EndFunction

; Sets the mark alias to "[x]" or "[ ]" for the objective, and returns whether it is met.
Bool Function SetMark(Int aiAlias, Int aiObjective)
  Bool done = IsObjectiveCompleted(aiObjective)
  if done
    SetAliasText(aiAlias, MarkMet)
  else
    SetAliasText(aiAlias, MarkUnmet)
  endif
  return done
EndFunction

; Renames the alias's text reference, placing one the first time (FillRef). A box shows the text current when it opens.
Function SetAliasText(Int aiAlias, Message akText)
  ReferenceAlias textAlias = Self.GetAlias(aiAlias) as ReferenceAlias
  if textAlias == None
    Trace("WARNING: alias " + aiAlias + " is missing; the requirements box can't show its text", False)
    return
  endif
  ObjectReference textRef = textAlias.GetReference()
  if textRef != None && textRef.GetBaseObject() == TextReplacementForm
    if akText != None
      textRef.SetOverrideName(akText)
    else
      textRef.SetOverrideName(BlankMessage)
    endif
  else
    FillRef(textAlias, akText)
  endif
EndFunction

; The reactor class letter's Message (A, B, C or M), as ReactorClassName says it.
Message Function ReactorClassLetter()
  if ReactorClassLetters == None || ReactorClassLetters.Length < 4
    Trace("WARNING: ReactorClassLetters is empty or has fewer than 4 letters; the box shows no reactor class letter", False)
    return None
  endif
  Keyword target = GetObjectiveReactorClass()
  if target == ShipModuleClassA
    return ReactorClassLetters[0]
  elseif target == ShipModuleClassB
    return ReactorClassLetters[1]
  elseif target == ShipModuleClassC
    return ReactorClassLetters[2]
  elseif target == ShipModuleClassM
    return ReactorClassLetters[3]
  endif
  return None
EndFunction

String Function RequirementsReport()
  Int total = 0
  Int met = 0
  String lines = ""
  if UseReactorClass()
    lines += ReportLine("Reactor class " + ReactorClassName(), "", ShipObjective_ReactorClass)
    total += 1
    if IsObjectiveCompleted(ShipObjective_ReactorClass)
      met += 1
    endif
  endif
  Message[] types = new Message[5]
  types[0] = Mission.Objective01
  types[1] = Mission.Objective02
  types[2] = Mission.Objective03
  types[3] = Mission.Objective04
  types[4] = Mission.Objective05
  Float[] targets = new Float[5]
  targets[0] = Mission.ObjectiveTarget01
  targets[1] = Mission.ObjectiveTarget02
  targets[2] = Mission.ObjectiveTarget03
  targets[3] = Mission.ObjectiveTarget04
  targets[4] = Mission.ObjectiveTarget05
  Int i = 0
  While i < types.Length
    if types[i] != None
      Float val = AstroneerParent.GetObjectiveValue(ContractShip, types[i])
      lines += ReportLine(ObjectiveName(types[i]), FormatNumber(val) + " / " + FormatNumber(targets[i]), ShipObjective_01 + i)
      total += 1
      if IsObjectiveCompleted(ShipObjective_01 + i)
        met += 1
      endif
    endif
    i += 1
  EndWhile
  String summary = "Contract requirements met: " + met + " of " + total
  if met == total
    summary += "\nAll done: leave the builder and talk to Aria."
  endif
  return summary + "\n" + lines
EndFunction

String Function ReportLine(String label, String values, Int objective)
  String mark = "[ ] "
  if IsObjectiveCompleted(objective)
    mark = "[x] "
  endif
  if values != ""
    return "\n" + mark + label + ": " + values
  endif
  return "\n" + mark + label
EndFunction

; Whole numbers as is, anything else with one decimal (grav jump range).
String Function FormatNumber(Float value)
  Int tenths = Math.Round(value * 10)
  String sign = ""
  if tenths < 0
    sign = "-"
    tenths = -tenths
  endif
  Int whole = tenths / 10
  Int rest = tenths % 10
  if rest == 0
    return sign + whole
  endif
  return sign + whole + "." + rest
EndFunction

String Function ReactorClassName()
  Keyword target = GetObjectiveReactorClass()
  if target == ShipModuleClassA
    return "A"
  elseif target == ShipModuleClassB
    return "B"
  elseif target == ShipModuleClassC
    return "C"
  elseif target == ShipModuleClassM
    return "M"
  endif
  return "?"
EndFunction

; The names of the objective Message records, as the quest objectives show them.
String Function ObjectiveName(Message objectiveType)
  Astroneer:Pack c = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if objectiveType == c.ObjectiveCargo
    return "Min Cargo"
  elseif objectiveType == c.ObjectivePassengerSlots
    return "Min Passenger Slots"
  elseif objectiveType == c.ObjectiveEnginePower
    return "Min Engine Power"
  elseif objectiveType == c.ObjectiveFuel
    return "Min Fuel"
  elseif objectiveType == c.ObjectiveGravJumpRange
    return "Grav Jump Range"
  elseif objectiveType == c.ObjectiveHabs
    return "Min Habs"
  elseif objectiveType == c.ObjectiveHull
    return "Min Hull"
  elseif objectiveType == c.ObjectiveMass
    return "Max Mass"
  elseif objectiveType == c.ObjectiveReactorPower
    return "Min Reactor Power"
  elseif objectiveType == c.ObjectiveShieldHealth
    return "Min Shield"
  elseif objectiveType == c.ObjectiveShieldPower
    return "Min Shield Power"
  elseif objectiveType == c.ObjectiveShieldedCargo
    return "Min Shielded Cargo"
  elseif objectiveType == c.ObjectiveThrust
    return "Min Thrust"
  elseif objectiveType == c.ObjectiveTopSpeed
    return "Min Top Speed"
  elseif objectiveType == c.ObjectiveTotalWeaponPower
    return "Total Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerBallistic
    return "Ballistic Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerContinuousBeam
    return "Continuous Beam Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerEM
    return "EM Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerEnergy
    return "Energy Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerMissile
    return "Missile Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerParticle
    return "Particle Weapon Power"
  elseif objectiveType == c.ObjectiveWeaponPowerPlasma
    return "Plasma Weapon Power"
  elseif objectiveType == c.ObjectiveWindows
    return "Min Windows"
  elseif objectiveType == c.ObjectiveMobility
    return "Min Mobility"
  elseif objectiveType == c.ObjectiveHabArmory
    return "Armory"
  elseif objectiveType == c.ObjectiveHabBattleStations
    return "Battle Stations"
  elseif objectiveType == c.ObjectiveHabBrig
    return "Brig"
  elseif objectiveType == c.ObjectiveHabCaptainsQuarters
    return "Captain's Quarters"
  elseif objectiveType == c.ObjectiveHabCargo
    return "Cargo Hall" ; 1.3.3: the record's name since 1.3.0, which the objectives and the requirements box show
  elseif objectiveType == c.ObjectiveHabComputerCore
    return "Computer Core"
  elseif objectiveType == c.ObjectiveHabControl
    return "Control Station"
  elseif objectiveType == c.ObjectiveHabEngineering
    return "Engineering Bay"
  elseif objectiveType == c.ObjectiveHabInfirmary
    return "Infirmary"
  elseif objectiveType == c.ObjectiveHabLivingSpace
    return "Living Space"
  elseif objectiveType == c.ObjectiveHabMessHall
    return "Mess Hall"
  elseif objectiveType == c.ObjectiveHabScienceLab
    return "Science Lab"
  elseif objectiveType == c.ObjectiveHabStorage
    return "Storeroom"
  elseif objectiveType == c.ObjectiveHabWorkshop
    return "Workshop"
  endif
  return "Requirement"
EndFunction

; OnPlayerModifiedShip can arrive while the ship builder is still open (log 20261202: 4 s before it closed) or only after
; the conversation with Aria ends (test 20261030a). So the ship is checked again when the builder closes; a later
; OnPlayerModifiedShip gives the same result.
Event OnMenuOpenCloseEvent(String menuName, Bool open)
  if menuName == "SpaceshipEditorMenu"
    BuilderOpen = open
    LastBuilderReport = ""
    ; 1.3.3: a box can only be open inside the builder, so when it opens no box of ours is showing.
    if open
      ResetBoxFlags()
      ShowRequirementsTip()
    else
      HideRequirementsTip()
    endif
  endif
  if menuName == "SpaceshipEditorMenu" && !open && Self.ContractShip != None
    Trace("Ship builder closed; checking the contract ship")
    EvaluateShip()
  endif
EndEvent

; Test 20261030c: the objective pop-ups the game shows after a ship change only list the values that changed.
; Show every requirement again (current value / target, done or not) plus a one-line summary.
Function ShowRequirements()
  Int total = 0
  Int met = 0
  Int[] objectives = new Int[0]
  if UseReactorClass()
    objectives.Add(ShipObjective_ReactorClass)
  endif
  if Mission.Objective01 != None
    objectives.Add(ShipObjective_01)
  endif
  if Mission.Objective02 != None
    objectives.Add(ShipObjective_02)
  endif
  if Mission.Objective03 != None
    objectives.Add(ShipObjective_03)
  endif
  if Mission.Objective04 != None
    objectives.Add(ShipObjective_04)
  endif
  if Mission.Objective05 != None
    objectives.Add(ShipObjective_05)
  endif
  Int i = 0
  While i < objectives.Length
    SetObjectiveDisplayed(objectives[i], True, True)
    total += 1
    if IsObjectiveCompleted(objectives[i])
      met += 1
    endif
    i += 1
  EndWhile
  String summary = "Contract requirements met: " + met + " of " + total
  ; 1.3.3: a Message record (Show works on Xbox and PlayStation, Debug.Notification doesn't), with the same text.
  Message line = RequirementsMetMessage
  if met == total
    summary += " - return to Aria"
    line = RequirementsDoneMessage
  endif
  if line != None
    line.Show(met, total)
    Trace(summary, False) ; already on screen
  else
    Trace("WARNING: RequirementsMetMessage or RequirementsDoneMessage is empty; not shown: " + summary, False)
  endif
EndFunction

; 1.2.3: half the contract's credit reward (Aria's bribe price).
Int Function BribePrice()
  return Mission.RewardCredits / 2
EndFunction

; 1.2.4: the full credit reward (buy the contract ship from Aria). 1.2.7 (user decision 2026-12-02): always the reward.
; 1.2.5 also used the ship's value, but GetGoldValue returns -1 for a ship and no Papyrus function reads its value.
Int Function BuyoutPrice()
  return Mission.RewardCredits
EndFunction

; 1.2.7 (user decision 2026-12-02): pay Aria to look the other way for half the buy price.
Int Function LookAwayPrice()
  return BuyoutPrice() / 2
EndFunction

; 1.2.4: the ship was bought. The contract ends with no reward and no failure: StageFailed's cleanup, but the ship
; stays with the player (ParentQuest.TakeShip) instead of being sent off.
Function CloseBoughtContract()
  Trace("CloseBoughtContract: " + ContractShip + " bought; contract closed with no reward")
  Actor player = Game.GetPlayer()
  Self.UnRegisterForRemoteEvent(player, "OnPlayerModifiedShip")
  Self.UnregisterForMenuOpenCloseEvent("SpaceshipEditorMenu")
  (Self.GetAlias(20) as ReferenceAlias).Clear()
  (Self.GetAlias(21) as LocationAlias).Clear()
  (Self.GetAlias(22) as ReferenceAlias).Clear()
  ClearBoxAliases()
  Self.ContractShip = None
  ClearContractFlags()
  ResetGlobals()
  Self.Stop()
  Self.Reset()
EndFunction

Function EvaluateShip()
  ; 1.2.5 (B1, B2): Aria's builder hides the ship while it's open, and only a change in it showed the ship again; a
  ; session with no change (or a trip to space) left the pad empty. A ship that had been shown comes back here.
  if ContractShip != None && ShipShown && !BuilderOpen && ContractShip.IsDisabled()
    EnableShip(False)
  endif
  UpdateObjectiveValues()
  Trace("Prices: contract reward " + Mission.RewardCredits + ", buy price " + BuyoutPrice() + ", bribe " + BribePrice() + ", look-away " + LookAwayPrice(), False)

  if AllShipObjectivesComplete()
    Trace("All ship objectives complete; turn-in stage")
    ReadyForTurnIn = 1
    SetObjectiveDisplayedAtTop(CompleteObjective)
    if GetCurrentStageID() != TurnInStage
      SetStage(TurnInStage)
    endif
    ; 1.2.5 (P2): "Speak with Aria Collins" is done once the hand-in objective (also on Aria) takes over.
    SetObjectiveCompleted(0, True)
    ; 1.2.2: from here until it takes off, using the pilot seat shows the theft warning (1.2.5: boarding shows a notice).
    AstroneerParent.GuardSeat(ContractShip, PilotSeat())
  else
    if ReadyForTurnIn == 1
      Trace("A requirement is no longer met; the hand-in waits until it is")
    endif
    ReadyForTurnIn = 0
    ObjectReference seat = PilotSeat()
    if seat != None
      seat.BlockActivation(True, True) ; back to design: blocked with no prompt, as before 1.2.2
    endif
    SetObjectiveDisplayed(CompleteObjective, False, False)
    ; 1.2.5 (P2, P3): back to "Speak with Aria Collins" (the quest can't go back to stage 20: no repeated stages).
    if IsObjectiveCompleted(0)
      SetObjectiveCompleted(0, False)
      SetObjectiveDisplayed(0, True, False)
    endif
    if GetCurrentStageID() != DesignStage
      SetStage(DesignStage)
    endif
  endif
EndFunction

; 1.2.5 (B2): ParentQuest.RestoreContractShip, when the spaceport loads and the ship had been hidden.
Function RestoreShip()
  EnableShip(False)
  if GetCurrentStageID() == TurnInStage && ReadyForTurnIn == 1
    AstroneerParent.GuardSeat(ContractShip, PilotSeat())
  endif
EndFunction

Function EnableShip(Bool withLanding)
  Trace("EnableShip")
  ShipShown = True
  (Self.GetAlias(20) as ReferenceAlias).ForceRefTo(ContractShip)
  (Self.GetAlias(21) as LocationAlias).ClearAndRefillAlias()
  (Self.GetAlias(22) as ReferenceAlias).ClearAndRefillAlias()
  ; Block activation for the pilot seat
  (Self.GetAlias(22) as ReferenceAlias).GetReference().BlockActivation(True, True)
  ; Land the ship in New Atlantis and unlock it
  ContractShip.SetLinkedRef(AstroneerParent.ShipMarker.GetReference(), AstroneerParent.PlayerShipQuest.LandingMarkerKeyword, True)
  if(withLanding)
    ContractShip.EnableWithLandingNoWait()
  else
    ContractShip.Enable(False)
  endif
  ContractShip.SetExteriorLoadDoorInaccessible(False)
EndFunction

Function DisableShip()
  if(ContractShip != None)
    ContractShip.Disable(False)
  endif
EndFunction

Bool Function AllShipObjectivesComplete()
  Trace("ShipObjectivesComplete")

  if(UseReactorClass() && !IsObjectiveCompleted(ShipObjective_ReactorClass))
    return False
  endif

  if(Mission.Objective01 != None && !IsObjectiveCompleted(ShipObjective_01))
    return False
  endif
  if(Mission.Objective02 != None && !IsObjectiveCompleted(ShipObjective_02))
    return False
  endif
  if(Mission.Objective03 != None && !IsObjectiveCompleted(ShipObjective_03))
    return False
  endif
  if(Mission.Objective04 != None && !IsObjectiveCompleted(ShipObjective_04))
    return False
  endif
  if(Mission.Objective05 != None && !IsObjectiveCompleted(ShipObjective_05))
    return False
  endif

  return True
EndFunction

Function UpdateObjectiveTargets()
  Trace("UpdateObjectiveTargets", False)

  UpdateObjectiveTarget(ObjectiveTotal_01, Mission.ObjectiveTarget01)
  UpdateObjectiveTarget(ObjectiveTotal_02, Mission.ObjectiveTarget02)
  UpdateObjectiveTarget(ObjectiveTotal_03, Mission.ObjectiveTarget03)
  UpdateObjectiveTarget(ObjectiveTotal_04, Mission.ObjectiveTarget04)
  UpdateObjectiveTarget(ObjectiveTotal_05, Mission.ObjectiveTarget05)
EndFunction

Function UpdateObjectiveTarget(GlobalVariable total, Float value)
  if(total != None)
    total.SetValue(value)
    UpdateCurrentInstanceGlobal(total)
  endif
EndFunction

Function UpdateObjectiveValues()
  Trace("UpdateObjectiveValues", False)

  ; Set ship allocations to zero for accurate
  ; objective value calculations
  AstroneerParent.SetAllPartPowers(ContractShip, 0)
  AstroneerParent.SetAllPartPowers(ContractShip, 1)

  if UseReactorClass()
    if ContractShip.GetReactorClassKeyword() == GetObjectiveReactorClass()
      if !IsObjectiveCompleted(ShipObjective_ReactorClass)
        SetObjectiveCompleted(ShipObjective_ReactorClass, True)
      endif
    else
      if IsObjectiveCompleted(ShipObjective_ReactorClass)
        SetObjectiveCompleted(ShipObjective_ReactorClass, False)
      endif
    endif
  endif

  UpdateObjectiveValue(ObjectiveValue_01, Mission.Objective01, ShipObjective_01, Mission.ObjectiveTarget01)
  UpdateObjectiveValue(ObjectiveValue_02, Mission.Objective02, ShipObjective_02, Mission.ObjectiveTarget02)
  UpdateObjectiveValue(ObjectiveValue_03, Mission.Objective03, ShipObjective_03, Mission.ObjectiveTarget03)
  UpdateObjectiveValue(ObjectiveValue_04, Mission.Objective04, ShipObjective_04, Mission.ObjectiveTarget04)
  UpdateObjectiveValue(ObjectiveValue_05, Mission.Objective05, ShipObjective_05, Mission.ObjectiveTarget05)

  if HackContract
    if UseReactorClass()
      SetObjectiveCompleted(ShipObjective_ReactorClass, True)
    endif
    Message[] types = new Message[5]
    types[0] = Mission.Objective01
    types[1] = Mission.Objective02
    types[2] = Mission.Objective03
    types[3] = Mission.Objective04
    types[4] = Mission.Objective05
    Int i = 0
    While i < 5
      if types[i] != None
        SetObjectiveCompleted(ShipObjective_01 + i, True)
      endif
      i += 1
    EndWhile
    Trace("HackContract: every requirement counts as met", False)
  endif
EndFunction

; Console: cgf "Astroneer.DebugHackContract". For testing: the current contract ship meets every requirement as it is.
Function HackCurrentContract()
  if ContractShip == None
    Trace("HackContract: no contract ship yet (talk to Aria and start the design first)")
    return
  endif
  HackContract = True
  Trace("HackContract: on for " + ContractShip)
  ; 1.2.5 (B1): a ship bribed through before the builder ever ran was still hidden; put it on the pad to hand in.
  if ContractShip.IsDisabled() && !BuilderOpen
    EnableShip(False)
  endif
  EvaluateShip()
  ShowRequirements()
EndFunction

Function UpdateObjectiveValue(GlobalVariable value, Message objectiveType, Int objective, Float target)
  Trace("UpdateObjectiveValue " + objectiveType + " - " + value, False)
  if(objectiveType != None)
    Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack

    Float val = AstroneerParent.GetObjectiveValue(ContractShip, objectiveType)
    value.SetValue(0) ;set to 0 since we are using mod
    Trace("Updating objective " + objectiveType + " to " + val, False)
    if objectiveType == consts.ObjectiveMass
      ModObjectiveGlobal(val, value, objective, target, False, True, False, True)
    else
      ModObjectiveGlobal(val, value, objective, target, True, True, False, True)
    endif
  endif
EndFunction

Keyword Function GetObjectiveReactorClass()
  Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if Mission.Difficulty == consts.DifficultyClassA
    return ShipModuleClassA
  elseif Mission.Difficulty == consts.DifficultyClassB
    return ShipModuleClassB
  elseif Mission.Difficulty == consts.DifficultyClassC
    return ShipModuleClassC
  elseif Mission.Difficulty == consts.DifficultyClassM
    return ShipModuleClassM
  endif
  ; Unknown difficulty: use Class A, the default ParentQuest gives a mission without one.
  Trace("GetObjectiveReactorClass: unknown difficulty " + Mission.Difficulty + ", using Class A")
  return ShipModuleClassA
EndFunction

Int Function GetSalvageRewardAmount()
  Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if Mission.Difficulty == consts.DifficultyClassA
    return 3
  elseif Mission.Difficulty == consts.DifficultyClassB
    return 5
  elseif Mission.Difficulty == consts.DifficultyClassC
    return 7
  elseif Mission.Difficulty == consts.DifficultyClassM
    return 11
  endif
  Trace("GetSalvageRewardAmount: unknown difficulty " + Mission.Difficulty + ", using Class A")
  return 3
EndFunction

Form Function GetSalvageForm()
  Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if Mission.ShipType == consts.ShipTypeFighter
    return SalvageFighter
  elseif Mission.ShipType == consts.ShipTypeExplorer
    return SalvageExplorer
  elseif Mission.ShipType == consts.ShipTypeHauler
    return SalvageHauler
  elseif Mission.ShipType == consts.ShipTypeInterceptor
    return SalvageInterceptor
  elseif Mission.ShipType == consts.ShipTypeLuxury
    return SalvageLuxury
  endif
  ; Unknown ship type: use Fighter, the default ParentQuest gives a mission without one.
  Trace("GetSalvageForm: unknown ship type " + Mission.ShipType + ", using Fighter")
  return SalvageFighter
EndFunction

Int Function GetShipType()
  Astroneer:Pack consts = (AstroneerParent as ScriptObject) as Astroneer:Pack
  if(Mission.ShipType == consts.ShipTypeFighter)
    return 0
  elseif(Mission.ShipType == consts.ShipTypeExplorer)
    return 1
  elseif(Mission.ShipType == consts.ShipTypeHauler)
    return 2
  elseif(Mission.ShipType == consts.ShipTypeInterceptor)
    return 3
  elseif(Mission.ShipType == consts.ShipTypeLuxury)
    return 4
  endif
  Trace("GetShipType: unknown ship type " + Mission.ShipType + ", using Fighter")
  return 0
EndFunction

Bool Function UseReactorClass()
  return !AstroneerParent.DisableReactorClass
EndFunction

; Log line always; on screen too when Show Debug Messages is on (abScreen = False: log only). See Astroneer.Log.
Function Trace(string asMessage, Bool abScreen = True)
  Astroneer.Log((Self as String) + " " + asMessage, asMessage, abScreen)
EndFunction
