// Applies data fixes to Astroneer.esm without the Creation Kit.
//   dotnet run --project tools/esm-fixup -- <path\to\Astroneer.esm> <Starfield\Data folder> [--dry-run]
// Every fix checks before it changes anything, so running the tool twice is harmless.
using System.Drawing;
using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Binary.Parameters;
using Mutagen.Bethesda.Plugins.Order;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Starfield;

if (args.Length < 2)
{
    Console.Error.WriteLine("usage: esm-fixup <Astroneer.esm> <Starfield Data folder> [--dry-run]");
    return 2;
}

var pluginPath = Path.GetFullPath(args[0]);
var dataFolder = args[1];
var dryRun = args.Contains("--dry-run");

// Starfield plugins need the masters' light/medium/full flags, so read with the Data folder as the load order source.
var mod = StarfieldMod.Create(StarfieldRelease.Starfield)
    .FromPath(pluginPath)
    .WithLoadOrderFromHeaderMasters()
    .WithDataFolder(dataFolder)
    .Mutable()
    .Construct();

var changes = new List<string>();

// Light plugin (1.1.0, 2026-11-04): records outside 0x800-0xFFF are renumbered at the end of this tool, and
// records\light-formids.tsv keeps the old -> new IDs. Lookups below use the ORIGINAL IDs through Id(), so the
// tool still works on an already-renumbered plugin, and a plugin regenerated from the xEdit scripts gets the
// same new IDs again.
var lightMapPath = Path.Combine(Path.GetDirectoryName(pluginPath)!, "light-formids.tsv");
var lightMap = new Dictionary<uint, uint>();
if (File.Exists(lightMapPath))
    foreach (var line in File.ReadAllLines(lightMapPath).Where(l => l.Length > 0 && !l.StartsWith('#')))
    {
        var cols = line.Split('\t');
        lightMap[Convert.ToUInt32(cols[0], 16)] = Convert.ToUInt32(cols[1], 16);
    }
var alreadyLight = mod.EnumerateMajorRecords().Where(r => r.FormKey.ModKey == mod.ModKey).All(r => r.FormKey.ID is >= 0x800 and <= 0xFFF);
uint Id(uint original) => alreadyLight && lightMap.TryGetValue(original, out var renumbered) ? renumbered : original;

// The plugin was built in xEdit before the Creation Kit, so its dialogue topics have no SNAM.
// Mutagen would otherwise write a blank one; vanilla uses the code matching the topic's subtype.
var topics = mod.EnumerateMajorRecords().OfType<IDialogTopic>().Where(t => t.SubtypeName == 0).ToList();
foreach (var topic in topics)
{
    topic.SubtypeName = Enum.Parse<DialogTopic.SubtypeNameEnum>(topic.Subtype.ToString());
}
if (topics.Count > 0) changes.Add($"set DIAL subtype name (SNAM) on {topics.Count} topics");

// Keywords missing Color/Type/FNAM get the values used by plain (Type None) vanilla keywords.
foreach (var keyword in mod.Keywords.Where(k => k.Color == null || k.Type == null || k.FNAM == null))
{
    keyword.Color ??= Color.FromArgb(0, 255, 255, 255);
    keyword.Type ??= Keyword.TypeEnum.None;
    keyword.FNAM ??= new byte[4];
    changes.Add($"set KYWD Color/Type/FNAM defaults on {keyword.EditorID}");
}

// The plugin has no interior cells.
if (mod.ModHeader.InteriorCellCount == null)
{
    mod.ModHeader.InteriorCellCount = 0;
    changes.Add("set TES4 interior cell count (INCC) to 0");
}

// ParentQuest's script no longer declares NewAtlantisSpaceport; the leftover value only logs a warning at load.
foreach (var quest in mod.Quests.Where(q => q.EditorID == "ParentQuest"))
{
    var script = quest.VirtualMachineAdapter?.Scripts.FirstOrDefault(s => s.Name == "Astroneer:ParentQuest");
    if (script != null && script.Properties.RemoveAll(p => p.Name == "NewAtlantisSpaceport") > 0)
    {
        changes.Add("removed stale ParentQuest script property NewAtlantisSpaceport");
    }
}

// Upstream added the AriaLocation property to ParentQuest's script (2023-12-10) after the plugin's last sync,
// so it was never filled: InitAria's PlaceAtMe ran on None and Aria never appeared. Any spaceport reference works,
// because the script moves the wall to fixed coordinates; this is the persistent landing marker the script already uses.
var ariaLocation = FormKey.Factory("2CFDE8:Starfield.esm"); // NewAtlantisShipLandingMarkerNPC01
foreach (var quest in mod.Quests.Where(q => q.EditorID == "ParentQuest"))
{
    var script = quest.VirtualMachineAdapter?.Scripts.FirstOrDefault(s => s.Name == "Astroneer:ParentQuest");
    if (script != null && !script.Properties.Any(p => p.Name == "AriaLocation"))
    {
        script.Properties.Add(new ScriptObjectProperty
        {
            Name = "AriaLocation",
            Flags = ScriptProperty.Flag.Edited,
            Object = new FormLink<IStarfieldMajorRecordGetter>(ariaLocation),
        });
        changes.Add("set ParentQuest script property AriaLocation to NewAtlantisShipLandingMarkerNPC01 (2CFDE8)");
    }
}

// Player-buildable vanilla habs missing from the hab-type lists, found by tracing each ship-builder
// module (SMS_Hab_*) to the hab pack-ins it places. Corridors, DONOTUSE shells and interiors stay out.
var missingHabs = new Dictionary<string, string[]>
{
    // The ship builder sells these as Stroud storage habs; only the pack-in names omit "Storage".
    ["HabTypeStorage"] =
    [
        "ShipPI_SMOD_Hab_Stroud_1L1W1H_Port_A", "ShipPI_SMOD_Hab_Stroud_1L1W1H_Port_B", "ShipPI_SMOD_Hab_Stroud_1L1W1H_Port_C",
        "ShipPI_SMOD_Hab_Stroud_1L1W1H_Stb_A", "ShipPI_SMOD_Hab_Stroud_1L1W1H_Stb_B", "ShipPI_SMOD_Hab_Stroud_1L1W1H_Stb_C",
    ],
    ["HabTypeArmory"] = ["ShipPI_SMOD_Hab_Deimos_Armory_2L1W1H_A"],
    ["HabTypeCargo"] = ["ShipPI_SMOD_Hab_Taiyo_Cargo_2L3W1H_Top_A", "ShipPI_SMOD_Hab_Taiyo_Cargo_2L3W1H_Top_C"],
    // All-in-One Berths have no hab type of their own; Living Space is the closest.
    ["HabTypeLivingSpace"] =
    [
        "ShipPI_SMOD_Hab_Deimos_BerthingAll_2L1W1H_A", "ShipPI_SMOD_Hab_Deimos_BerthingAll_3L1W1H_A",
        "ShipPI_SMOD_Hab_Hope_BerthingAll_2L1W1H_A", "ShipPI_SMOD_Hab_Hope_BerthingAll_2L2W1H_A",
        "ShipPI_SMOD_Hab_Nova_BerthingAll_2L1W1H_A", "ShipPI_SMOD_Hab_Nova_BerthingAll_2L1W1H_B", "ShipPI_SMOD_Hab_Nova_BerthingAll_2L2W1H",
        "ShipPI_SMOD_Hab_Stroud_BerthingAll_2L1W1H_A", "ShipPI_SMOD_Hab_Stroud_BerthingAll_2L1W1H_B", "ShipPI_SMOD_Hab_Stroud_BerthingAll_3L1W1H_A",
        "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L1W1H_Btm_A", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L1W1H_Btm_B", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L1W1H_Mid_A",
        "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L1W1H_Top_A", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L1W1H_Top_B",
        "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L2W1H_Btm_A", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L2W1H_Btm_B", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L2W1H_Mid_A",
        "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L2W1H_Top_A", "ShipPI_SMOD_Hab_Taiyo_BerthingAll_2L2W1H_Top_B",
    ],
};

using (var starfield = StarfieldMod.CreateFromBinaryOverlay(Path.Combine(dataFolder, "Starfield.esm"), StarfieldRelease.Starfield))
{
    var wantedHabs = missingHabs.Values.SelectMany(v => v).ToHashSet();
    var habKeys = starfield.EnumerateMajorRecords().OfType<IPackInGetter>()
        .Where(p => p.EditorID != null && wantedHabs.Contains(p.EditorID))
        .ToDictionary(p => p.EditorID!, p => p.FormKey);
    var notFound = wantedHabs.Except(habKeys.Keys).ToList();
    if (notFound.Count > 0)
    {
        Console.Error.WriteLine("hab pack-ins not found in Starfield.esm: " + string.Join(", ", notFound));
        return 1;
    }

    foreach (var (listName, habs) in missingHabs)
    {
        var list = mod.FormLists.Single(l => l.EditorID == listName);
        var added = 0;
        foreach (var hab in habs)
        {
            if (list.Items.Any(i => i.FormKey == habKeys[hab])) continue;
            list.Items.Add(new FormLink<IStarfieldMajorRecordGetter>(habKeys[hab]));
            added++;
        }
        if (added > 0) changes.Add($"added {added} habs to {listName}");
    }
}

// ---- 1.0.3 (in-game test 20261030c) ---------------------------------------------------------------
var parentQuest = mod.Quests.Single(q => q.EditorID == "ParentQuest");
var contractQuest = mod.Quests.Single(q => q.EditorID == "ShipContractMission");
DialogResponses InfoById(uint id) =>
    parentQuest.DialogTopics.SelectMany(t => t.Responses).Single(r => r.FormKey.ID == Id(id));
void SetText(DialogResponses info, int index, string text, string what)
{
    if (info.Responses[index].ResponseText?.String == text) return;
    info.Responses[index].ResponseText = text;
    changes.Add(what);
}

// Subtitle fixes in Aria's intro (the recordings already say this).
SetText(InfoById(0x001256), 0, "There's the captain everyone's been talking about! I'm Aria. I'll be your design lead for all ship contracts here at Atlas.",
    "intro line: \"I'm Aria. I'll be your design lead ... here at Atlas.\"");
SetText(InfoById(0x001256), 3, "Currently, our parts bin isn't exactly a treasure trove. But hey, help us with some research projects, and we'll get you the shiny stuff.",
    "intro line: \"help us with some research projects\"");

// The player's line after taking a contract (9 random variants) says where the contract came from.
var acceptTopic = parentQuest.DialogTopics.Single(t => t.FormKey.ID == Id(0x001264));
foreach (var info in acceptTopic.Responses)
    SetText(info, 0, "I just picked up a mission board contract.", $"accept-contract player line {info.FormKey.ID:X6}");

// "What do you think of this ship?" during the design stage: Aria checks the contract ship right away
// (Astroneer:Dialogue.CheckContractShip) and the hub menu comes back, so a finished ship can be handed in
// without leaving the conversation.
// Hub-topic helpers (1.0.3; moved out of the block below unchanged in 1.2.3, which reuses them).
DialogTopic CopyTopic(uint id, string editorId)
{
    var source = parentQuest.DialogTopics.Single(t => t.FormKey.ID == Id(id));
    var topic = new DialogTopic(mod.GetNextFormKey(), StarfieldRelease.Starfield)
    {
        EditorID = editorId, Quest = parentQuest.ToNullableLink<IQuestGetter>(), Name = source.Name?.String,
        Category = source.Category, Subtype = source.Subtype, SubtypeName = source.SubtypeName, Priority = source.Priority,
    };
    parentQuest.DialogTopics.Add(topic);
    return topic;
}
// wemFile 0 = no recording; 1.2.3 passes an existing recording's number to reuse it (voice files are named by WEMFile).
DialogResponses CopyInfo(uint id, DialogTopic topic, string editorId, string text, uint wemFile = 0)
{
    var info = (DialogResponses)InfoById(id).Duplicate(mod.GetNextFormKey());
    info.EditorID = editorId;
    info.Responses.RemoveRange(1, info.Responses.Count - 1);
    info.Responses[0].ResponseText = text;
    info.Responses[0].WEMFile = wemFile;
    topic.Responses.Add(info);
    (topic.TopicInfoList ??= new()).Add(info.ToLink<IDialogResponsesGetter>());
    return info;
}
void AddToHub(DialogTopic ask, DialogTopic answer)
{
    var hub = parentQuest.Scenes.Single(sc => sc.EditorID == "MAIN_topics").Actions.OfType<PlayerDialogueSceneAction>().First();
    hub.DialogueList.Add(new PlayerDialogueSceneActionItem
    {
        PlayerChoice = ask.ToNullableLink<IDialogTopicGetter>(),
        NpcResponse = answer.ToNullableLink<IDialogTopicGetter>(),
    });
}
if (!parentQuest.DialogTopics.Any(t => t.EditorID == "MAIN_PlayerCheckContractShip"))
{
    var ask = CopyTopic(0x001207, "MAIN_PlayerCheckContractShip");
    CopyInfo(0x001208, ask, "MAIN_PlayerCheckContractShip01", "What do you think of this ship?"); // keeps the design-stage condition
    var answer = CopyTopic(0x00120B, "MAIN_AriaCheckContractShipResponse");
    var reply = CopyInfo(0x00120C, answer, "MAIN_AriaCheckContractShipResponse01", "Let me take a look."); // keeps the loop back to the hub
    var fragments = reply.VirtualMachineAdapter?.ScriptFragments;
    foreach (var fragment in new[] { fragments?.OnBegin, fragments?.OnEnd })
        if (fragment != null && fragment.FragmentName == "ModifyContractShip") fragment.FragmentName = "CheckContractShip";
    var hub = parentQuest.Scenes.Single(sc => sc.EditorID == "MAIN_topics").Actions.OfType<PlayerDialogueSceneAction>().First();
    hub.DialogueList.Add(new PlayerDialogueSceneActionItem
    {
        PlayerChoice = ask.ToNullableLink<IDialogTopicGetter>(),
        NpcResponse = answer.ToNullableLink<IDialogTopicGetter>(),
    });
    changes.Add("added \"What do you think of this ship?\" to Aria's hub (design stage)");
}

// "[Atlas] Ship Contracts": after Aria's intro, a quest marker on the nearest New Atlantis mission board
// (MissionBoardConsole 1DF5BC; it isn't persistent, so ParentQuest places a persistent marker at its position).
// ParentQuest starts and stops it; ShipContractMission's own "Speak with Aria Collins" takes over once a contract is accepted.
var boardQuest = mod.Quests.SingleOrDefault(q => q.EditorID == "Astroneer_ContractBoard");
if (boardQuest == null)
{
    var template = mod.Quests.Single(q => q.EditorID == "Astroneer_TrafficManager");
    boardQuest = (Quest)template.Duplicate(mod.GetNextFormKey());
    mod.Quests.Add(boardQuest);
    boardQuest.EditorID = "Astroneer_ContractBoard";
    boardQuest.Name = "[Atlas] Ship Contracts";
    boardQuest.VirtualMachineAdapter = null;
    boardQuest.Data!.Flags = 0;
    boardQuest.Stages.Clear();
    var marker = (QuestReferenceAlias)parentQuest.Aliases.OfType<IQuestReferenceAliasGetter>().Single(a => a.Name == "ShipMarker").DeepCopy();
    marker.ID = 0;
    marker.Name = "MissionBoardMarker";
    boardQuest.Aliases.Clear();
    boardQuest.Aliases.Add(marker);
    var objective = contractQuest.Objectives.Single(o => o.Index == 0).DeepCopy();
    objective.Index = 10;
    objective.DisplayText = "Pick a ship-building contract from a mission board";
    foreach (var target in objective.Targets) target.AliasID = 0;
    boardQuest.Objectives.Clear();
    boardQuest.Objectives.Add(objective);
    changes.Add($"added quest Astroneer_ContractBoard {boardQuest.FormKey}");
}
var parentScript = parentQuest.VirtualMachineAdapter!.Scripts.Single(sc => sc.Name == "Astroneer:ParentQuest");
foreach (var (name, target) in new[] { ("BoardQuest", boardQuest.FormKey), ("ContractMission", contractQuest.FormKey) })
{
    if (parentScript.Properties.Any(p => p.Name == name)) continue;
    parentScript.Properties.Add(new ScriptObjectProperty
    {
        Name = name, Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(target),
    });
    changes.Add($"set ParentQuest script property {name}");
}

// ---- 1.1.1 (2026-11-07) -------------------------------------------------------------------------
// Two upstream leftovers in ParentQuest that can never run (StarfieldPluginCheck / xDump: "no parent quest"):
// - RefScene: the template upstream's xEdit generator (records\AstroneerRecords.pas) copies its scene actions from.
//   No parent quest, phases or actors; nothing refers to it. Re-running that generator means starting from
//   upstream's plugin (main branch), which still has it.
// - the unnamed "Test dialogue" scene (original 001202): its condition GetWantBlocking = 123123 is never true.
//   Its topic AriaTestDialogue stays: it's a Misc topic the game can use on its own.
// Neither is linked from any record or script; the light-formids.tsv lines stay so no other ID moves.
foreach (var scene in parentQuest.Scenes.Where(sc => sc.EditorID == "RefScene" || (sc.EditorID == null && sc.FormKey.ID == Id(0x001202))).ToList())
{
    if (mod.EnumerateFormLinks().Any(l => l.FormKey == scene.FormKey))
    {
        Console.Error.WriteLine($"scene {scene.EditorID ?? "(no EditorID)"} {scene.FormKey} is referenced; not removing it");
        return 1;
    }
    parentQuest.Scenes.Remove(scene);
    changes.Add($"removed unused upstream scene {scene.EditorID ?? "\"Test dialogue\""} {scene.FormKey}");
}

// ---- 1.2.0 (2026-11-07) -------------------------------------------------------------------------
// Settings > Gameplay Options > Astroneer Reloaded > "Show Debug Messages", off by default: the mod's log lines also
// appear on screen (Astroneer.psc Log). Same record shape as BuildKit's GameplayOptions (Clean Hit
// 0.1.11, passed in game), written out here so this repo builds on its own. Fixed FormIDs, because Astroneer.psc
// finds the option with Game.GetFormFromFile(0x00000AEF, "AstroneerReloaded.esm"). No vanilla record is edited.
const uint DebugOptionId = 0x000AEF, OptionsGroupId = 0x000AF0;
const ushort CkFormVersion = 582;
// 1.2.5 (user decision 2026-11-27): BuildKit 0.6.2 (NuGet Taosecurity.Starfield.BuildKit) writes the option: "  Show Debug
// Messages (PC only)", the DISABLE/ENABLE value rows and the DISABLE default-value line. Only this record uses BuildKit.
GameplayOption DebugOption(IStarfieldMod target) => BuildKit.GameplayOptions.Debug((StarfieldMod)target, "Astroneer_Option_Debug",
    "Astroneer Reloaded's log lines on screen: Aria's placement, contract stages, ship checks, prices and takeoffs",
    key: new FormKey(mod.ModKey, DebugOptionId), formVersion: CkFormVersion);
if (!mod.GameplayOptions.Any(o => o.EditorID == "Astroneer_Option_Debug"))
{
    foreach (var id in new[] { DebugOptionId, OptionsGroupId })
        if (mod.EnumerateMajorRecords().Any(r => r.FormKey.ID == id) || lightMap.ContainsValue(id))
        {
            Console.Error.WriteLine($"FormID {id:X6} is already used; pick free IDs for the Gameplay Options records");
            return 1;
        }
    // Since 1.2.5 the option itself comes from BuildKit (DebugOption below); 1.2.0 to 1.2.4 wrote "  Show Debug Messages"
    // with no value rows and an OFF footer.
    var option = DebugOption(mod);
    var leaf = new GameplayOptionsGroupLeaf();
    leaf.GameplayOptions.Add(option.ToLink<IGameplayOptionGetter>());
    mod.GameplayOptionsGroups.Add(new GameplayOptionsGroup(new FormKey(mod.ModKey, OptionsGroupId), StarfieldRelease.Starfield)
    {
        EditorID = "Astroneer_Options",
        FormVersion = CkFormVersion,
        Name = "Astroneer Reloaded",
        Options = leaf,
    });
    changes.Add($"added Gameplay Options group Astroneer_Options {OptionsGroupId:X6} with Show Debug Messages {DebugOptionId:X6} (off)");
}

// ---- 1.2.1 (2026-11-08) -------------------------------------------------------------------------
// Each dialogue line gets its own EditorID. Upstream's generator names a topic's lines <prefix>01, 02, ... and the two
// "Reset" topics of scene 18 reuse the normal topics' prefix, so 18_PlayerInquiry01 and 18_AriaResponse01 were each
// on two lines (an EditorID lookup finds only one). A repeat inside a topic named <X>Reset becomes <X>Reset01, 02, ...
// Nothing looks these up by name: scripts use FormIDs and the voice files are named by WEMFile.
{
    var infos = parentQuest.DialogTopics.Concat(mod.Quests.Where(q => q != parentQuest).SelectMany(q => q.DialogTopics))
        .SelectMany(t => t.Responses.Select(i => (topic: t, info: i))).Where(x => !string.IsNullOrEmpty(x.info.EditorID)).ToList();
    var names = mod.EnumerateMajorRecords().Where(r => r is not DialogResponses && !string.IsNullOrEmpty(r.EditorID))
        .Select(r => r.EditorID!).ToHashSet(StringComparer.OrdinalIgnoreCase);
    foreach (var t in infos.Where(x => x.topic.EditorID?.EndsWith("Reset") != true)) names.Add(t.info.EditorID!);
    foreach (var grp in infos.Where(x => x.topic.EditorID?.EndsWith("Reset") == true).GroupBy(x => x.topic))
    {
        int n = 1;
        foreach (var (topic, info) in grp.OrderBy(x => x.info.FormKey.ID))
        {
            if (!names.Contains(info.EditorID!)) { names.Add(info.EditorID!); continue; }
            string fresh;
            do fresh = $"{topic.EditorID}{n++:00}"; while (names.Contains(fresh));
            changes.Add($"INFO {info.FormKey.ID:X6} in {topic.EditorID}: EditorID {info.EditorID} (also on another line) -> {fresh}");
            info.EditorID = fresh;
            names.Add(fresh);
        }
    }
    var repeated = mod.EnumerateMajorRecords().Where(r => !string.IsNullOrEmpty(r.EditorID))
        .GroupBy(r => r.EditorID!, StringComparer.OrdinalIgnoreCase).Where(g => g.Count() > 1).Select(g => g.Key).ToList();
    if (repeated.Count > 0)
    {
        Console.Error.WriteLine($"EditorIDs still used twice: {string.Join(", ", repeated)}");
        return 1;
    }
}

// ---- 1.2.2 (2026-11-12) -------------------------------------------------------------------------
// Test 2026-11-12: (1) the intro how-to was a Debug.MessageBox, which doesn't wait, so the board quest's "=" prompt ran
// out behind it; a MESG with Message.Show waits for OK. (2) A finished contract ship could be flown off: the hand-in
// objective says it's theft, a Leave / Take it box appears on boarding or at the pilot seat, and Take it is a UC crime
// (CrimeFactionUC bounty, UC guard ships). New records copy the shape of vanilla MissionBoardAcceptMessage
// (a message box with a title and buttons); no vanilla record is edited.
using (var sf = StarfieldMod.CreateFromBinaryOverlay(Path.Combine(dataFolder, "Starfield.esm"), StarfieldRelease.Starfield))
{
    var template = sf.Messages.SingleOrDefault(m => m.EditorID == "MissionBoardAcceptMessage");
    var crimeUC = sf.Factions.SingleOrDefault(f => f.EditorID == "CrimeFactionUC");
    var guardShipKey = FormKey.Factory("05BD8C:Starfield.esm"); // LvlShip_GuardShip_UC, SQ_GuardShips' UC reinforcement
    var guardShip = sf.EnumerateMajorRecords().SingleOrDefault(r => r.FormKey == guardShipKey);
    if (template == null || crimeUC == null || guardShip?.EditorID != "LvlShip_GuardShip_UC")
    {
        Console.Error.WriteLine("Starfield.esm: MissionBoardAcceptMessage, CrimeFactionUC or LvlShip_GuardShip_UC (05BD8C) not found");
        return 1;
    }

    Message NewMessage(string editorId, string title, string text, params string[] buttons)
    {
        var existing = mod.Messages.SingleOrDefault(m => m.EditorID == editorId);
        if (existing != null) return existing;
        var msg = (Message)template.Duplicate(mod.GetNextFormKey());
        msg.EditorID = editorId;
        msg.FormVersion = CkFormVersion;
        msg.Name = title;
        msg.Description = text;
        msg.MenuButtons.Clear();
        foreach (var b in buttons) msg.MenuButtons.Add(new MessageButton { Text = b });
        mod.Messages.Add(msg);
        changes.Add($"added MESG {editorId} {msg.FormKey.ID:X6} ({(buttons.Length == 0 ? "OK" : string.Join(" / ", buttons))})");
        return msg;
    }
    var howTo = NewMessage("Astroneer_IntroHowTo", "Ship Contracts",
        "Pick a ship-building contract from any mission board, then come back and talk to Aria to start building.");
    var theft = NewMessage("Astroneer_TheftWarning", "Contract Ship",
        "This ship belongs to Aria's client. Take it anyway and it's theft.", "Leave", "Take it");

    var handIn = contractQuest.Objectives.Single(o => o.Index == 100);
    const string handInText = "Hand the ship to Aria. Flying off in it is theft.";
    if (handIn.DisplayText?.String != handInText)
    {
        changes.Add($"ShipContractMission objective 100: \"{handIn.DisplayText?.String}\" -> \"{handInText}\"");
        handIn.DisplayText = handInText;
    }

    foreach (var (name, target) in new[] {
        ("IntroHowToMessage", howTo.FormKey), ("TheftWarningMessage", theft.FormKey),
        ("CrimeFactionUC", crimeUC.FormKey), ("SecurityShipBase", guardShipKey) })
    {
        if (parentScript.Properties.Any(p => p.Name == name)) continue;
        parentScript.Properties.Add(new ScriptObjectProperty
        {
            Name = name, Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(target),
        });
        changes.Add($"set ParentQuest script property {name} = {target}");
    }
}

// ---- 1.2.3 (2026-11-12) -------------------------------------------------------------------------
// Bribe Aria (user request 2026-11-12): at the design stage, while the player carries the price (half the contract's
// credit reward, kept in GLOB Astroneer_BribeCost by the script), "[Bribe: N credits] ..." in her hub; she answers
// with her RECORDED "You got it!" (WEMFile of MAIN_AriaModifyContractShipResponse02 reused, user OK 2026-11-12) and
// Astroneer:Dialogue.BribeAria takes the credits and sets the contract to hand-in.
if (!parentQuest.DialogTopics.Any(t => t.EditorID == "MAIN_PlayerBribeAria"))
{
    var gotIt = parentQuest.DialogTopics.Single(t => t.EditorID == "MAIN_AriaModifyContractShipResponse")
        .Responses.SingleOrDefault(i => i.Responses.FirstOrDefault()?.ResponseText?.String == "You got it!");
    var gotItWem = gotIt?.Responses[0].WEMFile ?? 0;
    if (gotItWem == 0)
    {
        Console.Error.WriteLine("Aria's recorded \"You got it!\" (MAIN_AriaModifyContractShipResponse) not found");
        return 1;
    }
    var credits = FormKey.Factory("00000F:Starfield.esm");   // Credits (MISC)
    var playerRef = FormKey.Factory("000014:Starfield.esm"); // PlayerRef

    // The price global: a copy of one of the plugin's own globals, value 0 (the script sets it).
    var priceGlobal = (Global)mod.Globals.Single(g => g.EditorID == "ObjectiveValue_01").Duplicate(mod.GetNextFormKey());
    priceGlobal.EditorID = "Astroneer_BribeCost";
    mod.Globals.Add(priceGlobal);
    priceGlobal.Data = 0;
    parentQuest.TextDisplayGlobals.Add(priceGlobal.ToLink<IGlobalGetter>());
    var hasCredits = new GetItemCountConditionData
    {
        RunOnType = Condition.RunOnType.Reference,
        Reference = new FormLink<IStarfieldMajorRecordGetter>(playerRef),
    };
    hasCredits.FirstParameter.Link.SetTo(credits);

    var ask = CopyTopic(0x001207, "MAIN_PlayerBribeAria");
    var askInfo = CopyInfo(0x001208, ask, "MAIN_PlayerBribeAria01",
        "[Bribe: <Global=Astroneer_BribeCost> credits] Let's call this one finished, Aria."); // keeps the design-stage condition
    askInfo.Conditions.Add(new ConditionGlobal
    {
        CompareOperator = CompareOperator.GreaterThanOrEqualTo,
        ComparisonValue = priceGlobal.ToLink<IGlobalGetter>(),
        Data = hasCredits,
    });
    var answer = CopyTopic(0x00120B, "MAIN_AriaBribeResponse");
    var reply = CopyInfo(0x00120C, answer, "MAIN_AriaBribeResponse01", "You got it!", gotItWem); // keeps the loop back to the hub
    var frags = reply.VirtualMachineAdapter?.ScriptFragments;
    foreach (var fragment in new[] { frags?.OnBegin, frags?.OnEnd })
        if (fragment != null && fragment.FragmentName == "ModifyContractShip") fragment.FragmentName = "BribeAria";
    if (frags?.OnBegin?.FragmentName != "BribeAria" && frags?.OnEnd?.FragmentName != "BribeAria")
    {
        Console.Error.WriteLine("bribe reply: no ModifyContractShip fragment to rename");
        return 1;
    }
    AddToHub(ask, answer);
    parentScript.Properties.Add(new ScriptObjectProperty
    {
        Name = "BribeCost", Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(priceGlobal.FormKey),
    });
    changes.Add($"added GLOB Astroneer_BribeCost {priceGlobal.FormKey.ID:X6} (ParentQuest text display global, script property BribeCost)");
    changes.Add($"added \"[Bribe: N credits]\" to Aria's hub (design stage, player has N credits); reply \"You got it!\" reuses WEM {gotItWem}");
}

// ---- 1.2.4 (2026-11-12) -------------------------------------------------------------------------
// Buy the contract ship (user request 2026-11-12): "[Buy the ship: N credits] ..." while the contract ship exists and isn't
// handed in (stage 20-30) and the player carries N (the full credit reward, GLOB Astroneer_BuyoutCost). Aria answers
// with her RECORDED "Absolutely!" (WEMFile of MAIN_AriaModifyContractShipResponse03, user OK 2026-11-12) and
// Astroneer:Dialogue.BuyContractShip closes the contract and gives the player the ship, unregistered, with no crime.
if (!parentQuest.DialogTopics.Any(t => t.EditorID == "MAIN_PlayerBuyContractShip"))
{
    var absolutely = parentQuest.DialogTopics.Single(t => t.EditorID == "MAIN_AriaModifyContractShipResponse")
        .Responses.SingleOrDefault(i => i.Responses.FirstOrDefault()?.ResponseText?.String == "Absolutely!");
    var absolutelyWem = absolutely?.Responses[0].WEMFile ?? 0;
    var bribeGlobal = mod.Globals.SingleOrDefault(g => g.EditorID == "Astroneer_BribeCost");
    if (absolutelyWem == 0 || bribeGlobal == null)
    {
        Console.Error.WriteLine("Aria's recorded \"Absolutely!\" or GLOB Astroneer_BribeCost (step 1.2.3) not found");
        return 1;
    }
    var buyGlobal = (Global)bribeGlobal.Duplicate(mod.GetNextFormKey());
    buyGlobal.EditorID = "Astroneer_BuyoutCost";
    buyGlobal.Data = 0;
    mod.Globals.Add(buyGlobal);
    parentQuest.TextDisplayGlobals.Add(buyGlobal.ToLink<IGlobalGetter>());

    var ask = CopyTopic(0x001207, "MAIN_PlayerBuyContractShip");
    var askInfo = CopyInfo(0x001208, ask, "MAIN_PlayerBuyContractShip01",
        "[Buy the ship: <Global=Astroneer_BuyoutCost> credits] I'd like to keep this one, Aria.");
    // The copied GetStage == 20 becomes 20 <= stage <= 30 (design or hand-in).
    var stage = (ConditionFloat)askInfo.Conditions.Single(c => c.Data is GetStageConditionData);
    stage.CompareOperator = CompareOperator.GreaterThanOrEqualTo;
    var upTo = (ConditionFloat)stage.DeepCopy();
    upTo.CompareOperator = CompareOperator.LessThanOrEqualTo;
    upTo.ComparisonValue = 30;
    askInfo.Conditions.Add(upTo);
    var hasCredits = new GetItemCountConditionData
    {
        RunOnType = Condition.RunOnType.Reference,
        Reference = new FormLink<IStarfieldMajorRecordGetter>(FormKey.Factory("000014:Starfield.esm")), // PlayerRef
    };
    hasCredits.FirstParameter.Link.SetTo(FormKey.Factory("00000F:Starfield.esm")); // Credits
    askInfo.Conditions.Add(new ConditionGlobal
    {
        CompareOperator = CompareOperator.GreaterThanOrEqualTo,
        ComparisonValue = buyGlobal.ToLink<IGlobalGetter>(),
        Data = hasCredits,
    });

    var answer = CopyTopic(0x00120B, "MAIN_AriaBuyContractShipResponse");
    var reply = CopyInfo(0x00120C, answer, "MAIN_AriaBuyContractShipResponse01", "Absolutely!", absolutelyWem);
    var frags = reply.VirtualMachineAdapter?.ScriptFragments;
    foreach (var fragment in new[] { frags?.OnBegin, frags?.OnEnd })
        if (fragment != null && fragment.FragmentName == "ModifyContractShip") fragment.FragmentName = "BuyContractShip";
    if (frags?.OnBegin?.FragmentName != "BuyContractShip" && frags?.OnEnd?.FragmentName != "BuyContractShip")
    {
        Console.Error.WriteLine("buy reply: no ModifyContractShip fragment to rename");
        return 1;
    }
    AddToHub(ask, answer);
    parentScript.Properties.Add(new ScriptObjectProperty
    {
        Name = "BuyoutCost", Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(buyGlobal.FormKey),
    });
    changes.Add($"added GLOB Astroneer_BuyoutCost {buyGlobal.FormKey.ID:X6} (ParentQuest text display global, script property BuyoutCost)");
    changes.Add($"added \"[Buy the ship: N credits]\" to Aria's hub (stage 20-30, player has N credits); reply \"Absolutely!\" reuses WEM {absolutelyWem}");
}

// ---- 1.2.5 (2026-11-27, the broken-parts audit) -------------------------------------------------
// Every step checks before it changes anything, so a second run gives the same bytes.
{
    // C2 (user decision 2026-11-27): the debug option is written by BuildKit 0.6.2's GameplayOptions.Debug, so it gets
    // "Show Debug Messages (PC only)", the DISABLE/ENABLE value rows and the matching default-value line. The option and
    // group keep their FormIDs (Astroneer.psc finds the option by ID); the group record is left as it is.
    var existingOption = mod.GameplayOptions.SingleOrDefault(o => o.FormKey.ID == DebugOptionId);
    var scratch = new StarfieldMod(mod.ModKey, StarfieldRelease.Starfield) { UsingLocalization = mod.UsingLocalization };
    var wantedOption = DebugOption(scratch);
    if (existingOption == null)
    {
        Console.Error.WriteLine($"GPOF {DebugOptionId:X6} (step 1.2.0) not found");
        return 1;
    }
    if (!((IGameplayOptionGetter)existingOption).Equals(wantedOption))
    {
        mod.GameplayOptions.Remove(existingOption.FormKey);
        mod.GameplayOptions.Add(wantedOption);
        changes.Add($"GPOF {DebugOptionId:X6} rewritten with BuildKit GameplayOptions.Debug: \"{wantedOption.Name?.String}\", {wantedOption.Rewards.Count} value rows");
    }

    // C4: the cargo preview model is in the game's archives without the "SetDressing\" folder.
    var cargoPreview = mod.MiscItems.Single(m => m.EditorID == "PreviewResearchCargo2");
    const string cargoModel = @"starstations\modules\pipe\star_pipe_sidesplit_a_01.nif";
    if (cargoPreview.Model == null)
    {
        Console.Error.WriteLine("PreviewResearchCargo2 has no model");
        return 1;
    }
    if (!string.Equals(cargoPreview.Model.File.GivenPath, cargoModel, StringComparison.OrdinalIgnoreCase))
    {
        changes.Add($"MISC PreviewResearchCargo2 model {cargoPreview.Model.File.GivenPath} -> {cargoModel}");
        cargoPreview.Model.File = cargoModel;
    }

    // C1 + C6: text a player reads (the dialogue notes "Typo pass", items 1, 2 and 4 to 10).
    void FixInfo(string editorId, string from, string to)
    {
        var info = parentQuest.DialogTopics.SelectMany(t => t.Responses).Single(i => i.EditorID == editorId);
        foreach (var r in info.Responses)
        {
            var s = r.ResponseText?.String;
            if (s == null || !s.Contains(from) || s.Contains(to)) continue;
            r.ResponseText = s.Replace(from, to);
            changes.Add($"INFO {editorId}: \"{from}\" -> \"{to}\"");
        }
    }
    void FixMessageName(string editorId, string from, string to)
    {
        var msg = mod.Messages.Single(m => m.EditorID == editorId);
        var s = msg.Name?.String;
        if (s == null || !s.Contains(from)) return;
        msg.Name = s.Replace(from, to);
        changes.Add($"MESG {editorId}: \"{from}\" -> \"{to}\"");
    }
    void FixResearch(string editorId, string from, string to)
    {
        var project = mod.ResearchProjects.Single(p => p.EditorID == editorId);
        var s = project.Description?.String;
        if (s == null || !s.EndsWith(from)) return;
        project.Description = s[..^from.Length] + to;
        changes.Add($"RSPJ {editorId}: \"{from}\" -> \"{to}\"");
    }
    FixResearch("StarshipResearchRepair4", "+50% turn speed", "+50% repair rate");
    foreach (var (n, pct) in new[] { (1, 10), (2, 20), (3, 30), (4, 50) })
        FixResearch($"StarshipResearchThrusters{n}", $"+{pct}% turn speed", $"+{pct}% turn speed while boosting");
    FixMessageName("MissionTextFighter01", "fighter-it's", "fighter - it's");
    FixMessageName("MissionTextHauler01", "on board-metaphorically", "on board - metaphorically");
    FixMessageName("MissionTextFighter02", "races it-and wins", "races it - and wins");
    FixMessageName("MissionTextFighter04", "black hole-just", "black hole - just");
    FixMessageName("MissionTextFighter09", "supernova-but", "supernova - but");
    FixMessageName("MissionTextExplorer02", "new stars-let's", "new stars - let's");
    FixMessageName("MissionTextInterceptor02", "as it flies-without", "as it flies - without");
    FixMessageName("MissionTextInterceptor09", "on the radar-it should", "on the radar - it should");
    FixInfo("05_AriaResponse01", "The scrapyard was my playground,", "The scrapyard was my playground.");
    FixInfo("05_AriaResponse01", "box-or ship", "box - or ship");
    FixInfo("05_AriaResponse01", "jumped ship-literally-and", "jumped ship - literally - and");
    FixInfo("05_AriaResponse01", "dreams-my dreams-into", "dreams - my dreams - into");
    FixInfo("09_AriaResponseToAdmirePressure01", "It's demanding but", "It's demanding, but");
    FixInfo("10_AriaResponse01", "The 'what ifs'", "The 'what-ifs'");
    FixInfo("02_AriaGreeting08", "Well hello there!", "Well, hello there!");
    {
        var modifyShips = parentQuest.DialogTopics.SelectMany(t => t.Responses).Single(i => i.EditorID == "MAIN_PlayerModifyShips01");
        if (modifyShips.Responses[0].ResponseText?.String == "I'd like to modify my ships")
        {
            modifyShips.Responses[0].ResponseText = "I'd like to modify my ships.";
            changes.Add("INFO MAIN_PlayerModifyShips01: period added");
        }
    }

    // P1 (user decision 2026-11-27): the Leave / Take it box shows only at the pilot seat, and it says what theft costs.
    var theftBox = mod.Messages.Single(m => m.EditorID == "Astroneer_TheftWarning");
    const string theftText = "This ship belongs to Aria's client. If you take it, the contract fails (or, after the hand-in, you steal "
        + "the client's ship) and the United Colonies put a bounty on you: 5,000 credits, plus the contract's reward if you "
        + "already handed it in. UC security ships come after you in space."; // 1.2.7: no value share (Papyrus can't read a ship's value)
    if (theftBox.Description?.String != theftText)
    {
        theftBox.Description = theftText;
        changes.Add("MESG Astroneer_TheftWarning: the text names the bounty, its size and the UC ships");
    }

    // On-screen notices as Message records (shown with Show(), which also works on consoles), the BuildKit Messages.Hud
    // shape written out here (vanilla HUD lines such as Trait_KidStuff_Msg_SentCredits: DESC, INAM 0, no flags, BNAM FFFFFFFF).
    Message Hud(string editorId, string text, uint seconds)
    {
        var existing = mod.Messages.SingleOrDefault(m => m.EditorID == editorId);
        if (existing != null) return existing;
        var msg = new Message(mod.GetNextFormKey(), StarfieldRelease.Starfield)
        {
            EditorID = editorId, FormVersion = CkFormVersion, Description = text, INAM = 0, Flags = 0, DisplayTime = seconds, BNAM = 0xFFFFFFFF,
        };
        mod.Messages.Add(msg);
        changes.Add($"added MESG {editorId} {msg.FormKey.ID:X6} (HUD line)");
        return msg;
    }
    var boardingNotice = Hud("Astroneer_BoardingNotice", "This ship belongs to Aria's client. Taking its pilot seat is theft.", 4);
    var bribePaid = Hud("Astroneer_BribePaid", "Paid Aria %.0f credits. Hand the ship in for the salvage and XP. The client pays no credits.", 5);
    var shipBought = Hud("Astroneer_ShipBought", "You bought the ship for %.0f credits. It's registered to you.", 4);
    var shipStolen = Hud("Astroneer_ShipStolen", "You stole the ship. UC bounty: %.0f credits.", 4);
    foreach (var (name, target) in new[] {
        ("BoardingNotice", boardingNotice.FormKey), ("BribePaidMessage", bribePaid.FormKey),
        ("ShipBoughtMessage", shipBought.FormKey), ("ShipStolenMessage", shipStolen.FormKey) })
    {
        if (parentScript.Properties.Any(p => p.Name == name)) continue;
        parentScript.Properties.Add(new ScriptObjectProperty
        {
            Name = name, Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(target),
        });
        changes.Add($"set ParentQuest script property {name}");
    }

    // P4 (user decision 2026-11-27): a silent way back from the questions menus to the talk menu. The player is silent,
    // so no recording is needed; the line starts MAIN_topics the way "About your work..." starts 19b_WorkQuestions.
    var talkMenu = parentQuest.Scenes.Single(sc => sc.EditorID == "MAIN_topics");
    var backTemplateTopic = parentQuest.DialogTopics.Single(t => t.EditorID == "19b_PlayerInquiry");
    var backTemplateInfo = backTemplateTopic.Responses.Single();
    foreach (var (sceneId, prefix) in new[] {
        ("19_Questions", "19"), ("19b_WorkQuestions", "19b"), ("19c_BackgroundQuestions", "19c"), ("19d_PersonalQuestions", "19d") })
    {
        var topicId = $"{prefix}_PlayerBack";
        if (parentQuest.DialogTopics.Any(t => t.EditorID == topicId)) continue;
        var topic = new DialogTopic(mod.GetNextFormKey(), StarfieldRelease.Starfield)
        {
            EditorID = topicId, Quest = parentQuest.ToNullableLink<IQuestGetter>(), Name = backTemplateTopic.Name?.String,
            Category = backTemplateTopic.Category, Subtype = backTemplateTopic.Subtype, SubtypeName = backTemplateTopic.SubtypeName,
            Priority = backTemplateTopic.Priority,
        };
        parentQuest.DialogTopics.Add(topic);
        var info = (DialogResponses)backTemplateInfo.Duplicate(mod.GetNextFormKey());
        info.EditorID = $"{topicId}01";
        info.Conditions.Clear();
        info.VirtualMachineAdapter = null;
        info.Responses.RemoveRange(1, info.Responses.Count - 1);
        info.Responses[0].ResponseText = "Let's talk about something else.";
        info.Responses[0].WEMFile = 0;
        info.StartScene.SetTo(talkMenu);
        topic.Responses.Add(info);
        (topic.TopicInfoList ??= new()).Add(info.ToLink<IDialogResponsesGetter>());
        var menu = parentQuest.Scenes.Single(sc => sc.EditorID == sceneId).Actions.OfType<PlayerDialogueSceneAction>().Single();
        menu.DialogueList.Add(new PlayerDialogueSceneActionItem { PlayerChoice = topic.ToNullableLink<IDialogTopicGetter>() });
        changes.Add($"added \"Let's talk about something else.\" ({topicId} {topic.FormKey.ID:X6}) to {sceneId}, back to MAIN_topics");
    }

    // P3 (user decision 2026-11-27): the hand-in lines also need ShipContractMissionScript.ReadyForTurnIn == 1, which
    // EvaluateShip keeps up to date (stage 30 alone stays set when a requirement breaks again).
    const string readyVar = "::ReadyForTurnIn_var";
    var vmTemplate = backTemplateInfo.Conditions.OfType<ConditionFloat>().Single(c => c.Data is GetVMQuestVariableConditionData);
    foreach (var handIn in parentQuest.DialogTopics.Single(t => t.EditorID == "04_Player").Responses)
    {
        if (handIn.Conditions.Any(c => c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == readyVar)) continue;
        var ready = (ConditionFloat)vmTemplate.DeepCopy();
        var data = (GetVMQuestVariableConditionData)ready.Data;
        data.FirstParameter.Link.SetTo(contractQuest.FormKey);
        data.SecondParameter = readyVar;
        ready.ComparisonValue = 1;
        ready.CompareOperator = CompareOperator.EqualTo;
        handIn.Conditions.Add(ready);
        changes.Add($"INFO {handIn.EditorID}: also needs ShipContractMission {readyVar} == 1");
    }

    // B5: ship contracts are mission type 19 on the vanilla mission board (vanilla has 0 to 18, and ParentQuest.AddMissions
    // appends ours, then logs a warning if the index isn't 19). Unset, MissionType was 0, the Bounty type.
    var contractScript = contractQuest.VirtualMachineAdapter!.Scripts.Single(sc => sc.Name == "Astroneer:ShipContractMissionScript");
    if (!contractScript.Properties.Any(p => p.Name == "MissionType"))
    {
        contractScript.Properties.Add(new ScriptIntProperty { Name = "MissionType", Flags = ScriptProperty.Flag.Edited, Data = 19 });
        changes.Add("set ShipContractMission script property MissionType = 19");
    }

    // C5 and the sister storyline (user decision 2026-11-27): remove records nothing can reach. The two talks 11_Reflect and
    // 12_BadNews (with 12b_BadNews) are started by nothing and have no recordings; AriaTestDialogue is upstream's test topic;
    // twelve ship names and MissionTextDefault are in no list a script reads. They're removed first and the plugin is then
    // searched for any link to them; one link stops the tool. The light-formids.tsv lines stay, so no other ID moves.
    var removedKeys = new HashSet<FormKey>();
    var deadScenes = parentQuest.Scenes.Where(sc => sc.EditorID is "11_Reflect" or "12_BadNews" or "12b_BadNews").ToList();
    var deadTopicKeys = deadScenes.SelectMany(sc => sc.EnumerateFormLinks()).Select(l => l.FormKey).ToHashSet();
    var deadTopics = parentQuest.DialogTopics
        .Where(t => deadTopicKeys.Contains(t.FormKey) || t.EditorID is "11_AriaInquiry" or "12_AriaInquiry" or "AriaTestDialogue").ToList();
    foreach (var scene in deadScenes)
    {
        removedKeys.Add(scene.FormKey);
        parentQuest.Scenes.Remove(scene);
    }
    foreach (var topic in deadTopics)
    {
        removedKeys.Add(topic.FormKey);
        foreach (var info in topic.Responses) removedKeys.Add(info.FormKey);
        parentQuest.DialogTopics.Remove(topic);
    }
    var deadIds = new uint[] { 0x809, 0x872, 0x873, 0x874, 0x875, 0x876, 0x877, 0x878, 0x879, 0x87A, 0x87B, 0x87C, 0x849 };
    foreach (var msg in mod.Messages.Where(m => deadIds.Contains(m.FormKey.ID)).ToList())
    {
        removedKeys.Add(msg.FormKey);
        mod.Messages.Remove(msg.FormKey);
    }
    foreach (var list in mod.FormLists.Where(l => l.EditorID == "AstroneerMissionTexts").ToList())
    {
        removedKeys.Add(list.FormKey);
        mod.FormLists.Remove(list.FormKey);
    }
    if (removedKeys.Count > 0)
    {
        var dangling = mod.EnumerateMajorRecords().Where(r => r.EnumerateFormLinks().Any(l => removedKeys.Contains(l.FormKey)))
            .Select(r => r.EditorID ?? r.FormKey.ToString()).ToList();
        if (dangling.Count > 0)
        {
            Console.Error.WriteLine($"records to remove are still linked from: {string.Join(", ", dangling)}; nothing written");
            return 1;
        }
        changes.Add($"removed {deadScenes.Count} unreachable scenes ({string.Join(", ", deadScenes.Select(s => s.EditorID))}), "
            + $"{deadTopics.Count} topics with their lines, and {removedKeys.Count - deadScenes.Count - deadTopics.Count - deadTopics.Sum(t => t.Responses.Count)} unused messages and lists "
            + $"({removedKeys.Count} records in all)");
    }
}

// ---- 1.2.6 (2026-11-27, user decision) ----------------------------------------------------------
{
    var vmTemplate = parentQuest.DialogTopics.Single(t => t.EditorID == "19b_PlayerInquiry").Responses.Single()
        .Conditions.OfType<ConditionFloat>().Single(c => c.Data is GetVMQuestVariableConditionData);
    ConditionFloat ContractVar(string name, float value)
    {
        var c = (ConditionFloat)vmTemplate.DeepCopy();
        var d = (GetVMQuestVariableConditionData)c.Data;
        d.FirstParameter.Link.SetTo(contractQuest.FormKey);
        d.SecondParameter = name;
        c.CompareOperator = CompareOperator.EqualTo;
        c.ComparisonValue = value;
        return c;
    }
    bool HasVar(DialogResponses info, string name) =>
        info.Conditions.Any(c => c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == name);

    // A bribed contract pays no credits (1.2.5, A1), so Aria's closing lines that say credits or payment were sent don't
    // play after a bribe (ShipContractMissionScript.Bribed). "Reward sent, mission accomplished." stays for every hand-in:
    // the salvage and XP are still sent, and it carries the same CompleteContract fragment, so a bribed hand-in still ends.
    const string bribedVar = "::Bribed_var";
    const string alwaysLine = "Reward sent, mission accomplished. You did great, Cap.";
    var closing = parentQuest.DialogTopics.SelectMany(t => t.Responses).Where(i => i.EditorID?.StartsWith("04_AriaClosing") == true).ToList();
    if (closing.Count != 10 || closing.Count(i => i.Responses[0].ResponseText?.String == alwaysLine) != 1)
    {
        Console.Error.WriteLine($"04_AriaClosing: expected 10 lines with one \"{alwaysLine}\"; found {closing.Count}");
        return 1;
    }
    foreach (var info in closing.Where(i => i.Responses[0].ResponseText?.String != alwaysLine))
    {
        var text = info.Responses[0].ResponseText?.String ?? "";
        if (!System.Text.RegularExpressions.Regex.IsMatch(text, "credit|payment", System.Text.RegularExpressions.RegexOptions.IgnoreCase))
        {
            Console.Error.WriteLine($"{info.EditorID} doesn't mention credits or payment: \"{text}\"; check before conditioning it");
            return 1;
        }
        if (HasVar(info, bribedVar)) continue;
        info.Conditions.Add(ContractVar(bribedVar, 0));
        changes.Add($"INFO {info.EditorID}: only when the contract wasn't bribed ({bribedVar} == 0)");
    }

    // "I'm having trouble with this contract. Can we switch it up?" was stage 20 only, so it was hidden once a ship that
    // had met every requirement broke one again (stage 30 stays set, 1.2.5 P3). Now: stage 20 to 30 while ReadyForTurnIn
    // is 0, which at stage 20 is the same as before.
    const string readyVar = "::ReadyForTurnIn_var";
    foreach (var info in parentQuest.DialogTopics.Single(t => t.EditorID == "18_PlayerInquiry").Responses)
    {
        if (HasVar(info, readyVar)) continue;
        var stage = (ConditionFloat)info.Conditions.Single(c => c.Data is GetStageConditionData);
        if (stage.CompareOperator != CompareOperator.EqualTo || stage.ComparisonValue != 20)
        {
            Console.Error.WriteLine($"{info.EditorID}: expected GetStage == 20");
            return 1;
        }
        stage.CompareOperator = CompareOperator.GreaterThanOrEqualTo;
        var upTo = (ConditionFloat)stage.DeepCopy();
        upTo.CompareOperator = CompareOperator.LessThanOrEqualTo;
        upTo.ComparisonValue = 30;
        info.Conditions.Add(upTo);
        info.Conditions.Add(ContractVar(readyVar, 0));
        changes.Add($"INFO {info.EditorID}: switching contracts shows at stage 20 to 30 while {readyVar} == 0");
    }
}

// ---- 1.2.7 (2026-12-02, user decisions from the 1.2.6 test) --------------------------------------
// (1) After a "finish it" bribe only the hand-in is left: every other contract choice needs ::Bribed_var == 0.
// (2) Pay Aria to look the other way: "[Look the other way: N credits] ..." at stage 20 to 30 while the player carries N
//     (half the buy price, GLOB Astroneer_LookAwayCost) and the contract isn't bribed. She answers with her RECORDED
//     "Of course!" (WEMFile of MAIN_AriaModifyContractShipResponse reused, user OK 2026-12-02), and
//     Astroneer:Dialogue.LookAwayContractShip gives the player the ship unregistered, with no crime.
// (3) The bribe, buy and look-away fragments run when Aria starts her answer (OnBegin), not after it (OnEnd): the
//     1.2.6 test showed the hub menu built before BribeAria had moved the contract on, so the old choices stayed.
{
    var vmTemplate = parentQuest.DialogTopics.Single(t => t.EditorID == "19b_PlayerInquiry").Responses.Single()
        .Conditions.OfType<ConditionFloat>().Single(c => c.Data is GetVMQuestVariableConditionData);
    ConditionFloat NotBribed()
    {
        var c = (ConditionFloat)vmTemplate.DeepCopy();
        var d = (GetVMQuestVariableConditionData)c.Data;
        d.FirstParameter.Link.SetTo(contractQuest.FormKey);
        d.SecondParameter = "::Bribed_var";
        c.CompareOperator = CompareOperator.EqualTo;
        c.ComparisonValue = 0;
        return c;
    }
    bool HasBribed(DialogResponses info) =>
        info.Conditions.Any(c => c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == "::Bribed_var");

    // (2) The look-away choice, built like the buy (step 1.2.4).
    if (!parentQuest.DialogTopics.Any(t => t.EditorID == "MAIN_PlayerLookAway"))
    {
        var ofCourse = parentQuest.DialogTopics.Single(t => t.EditorID == "MAIN_AriaModifyContractShipResponse")
            .Responses.SingleOrDefault(i => i.Responses.FirstOrDefault()?.ResponseText?.String == "Of course!");
        var ofCourseWem = ofCourse?.Responses[0].WEMFile ?? 0;
        var buyGlobal = mod.Globals.SingleOrDefault(g => g.EditorID == "Astroneer_BuyoutCost");
        var buyAsk = parentQuest.DialogTopics.SingleOrDefault(t => t.EditorID == "MAIN_PlayerBuyContractShip")?.Responses.SingleOrDefault();
        if (ofCourseWem == 0 || buyGlobal == null || buyAsk == null)
        {
            Console.Error.WriteLine("Aria's recorded \"Of course!\", GLOB Astroneer_BuyoutCost or MAIN_PlayerBuyContractShip01 (step 1.2.4) not found");
            return 1;
        }
        var lookGlobal = (Global)buyGlobal.Duplicate(mod.GetNextFormKey());
        lookGlobal.EditorID = "Astroneer_LookAwayCost";
        lookGlobal.Data = 0;
        mod.Globals.Add(lookGlobal);
        parentQuest.TextDisplayGlobals.Add(lookGlobal.ToLink<IGlobalGetter>());

        var ask = CopyTopic(0x001207, "MAIN_PlayerLookAway");
        var askInfo = CopyInfo(0x001208, ask, "MAIN_PlayerLookAway01",
            "[Look the other way: <Global=Astroneer_LookAwayCost> credits] I'm taking this one, Aria. You never saw me.");
        // The buy's conditions (stage 20 to 30, the player carries the price), with the look-away price.
        askInfo.Conditions.Clear();
        foreach (var condition in buyAsk.Conditions)
        {
            var copy = condition.DeepCopy();
            if (copy is ConditionGlobal g && g.ComparisonValue.FormKey == buyGlobal.FormKey)
                g.ComparisonValue = lookGlobal.ToLink<IGlobalGetter>();
            askInfo.Conditions.Add(copy);
        }
        if (!askInfo.Conditions.OfType<ConditionGlobal>().Any(g => g.ComparisonValue.FormKey == lookGlobal.FormKey))
        {
            Console.Error.WriteLine("look-away: the buy choice has no credits condition to copy");
            return 1;
        }

        var answer = CopyTopic(0x00120B, "MAIN_AriaLookAwayResponse");
        var reply = CopyInfo(0x00120C, answer, "MAIN_AriaLookAwayResponse01", "Of course!", ofCourseWem);
        var frags = reply.VirtualMachineAdapter?.ScriptFragments;
        foreach (var fragment in new[] { frags?.OnBegin, frags?.OnEnd })
            if (fragment != null && fragment.FragmentName == "ModifyContractShip") fragment.FragmentName = "LookAwayContractShip";
        if (frags?.OnBegin?.FragmentName != "LookAwayContractShip" && frags?.OnEnd?.FragmentName != "LookAwayContractShip")
        {
            Console.Error.WriteLine("look-away reply: no ModifyContractShip fragment to rename");
            return 1;
        }
        AddToHub(ask, answer);

        var lookPaid = new Message(mod.GetNextFormKey(), StarfieldRelease.Starfield)
        {
            EditorID = "Astroneer_LookAwayPaid", FormVersion = CkFormVersion,
            Description = "Paid Aria %.0f credits to look the other way. The ship is yours, unregistered, and nobody reports it.",
            INAM = 0, Flags = 0, DisplayTime = 5, BNAM = 0xFFFFFFFF,
        };
        mod.Messages.Add(lookPaid);
        foreach (var (name, target) in new[] { ("LookAwayCost", lookGlobal.FormKey), ("LookAwayMessage", lookPaid.FormKey) })
            parentScript.Properties.Add(new ScriptObjectProperty
            {
                Name = name, Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(target),
            });
        changes.Add($"added GLOB Astroneer_LookAwayCost {lookGlobal.FormKey.ID:X6} (ParentQuest text display global, script property LookAwayCost)");
        changes.Add($"added MESG Astroneer_LookAwayPaid {lookPaid.FormKey.ID:X6} (HUD line, script property LookAwayMessage)");
        changes.Add($"added \"[Look the other way: N credits]\" to Aria's hub (stage 20-30, player has N credits); reply \"Of course!\" reuses WEM {ofCourseWem}");
    }

    // (1) Every contract choice except the hand-in needs an unbribed contract. The hand-in lines (04_Player01-10), the
    // questions, "I'd like to modify my ships." and the closing lines are left as they are.
    var hubTopics = new[] { "MAIN_PlayerCheckContractShip", "MAIN_PlayerBribeAria", "MAIN_PlayerBuyContractShip", "MAIN_PlayerLookAway", "18_PlayerInquiry" };
    var notBribed = parentQuest.DialogTopics.Where(t => hubTopics.Contains(t.EditorID)).SelectMany(t => t.Responses).ToList();
    var shipBuilder = parentQuest.DialogTopics.SelectMany(t => t.Responses)
        .Where(i => i.Responses.FirstOrDefault()?.ResponseText?.String?.StartsWith("[Ship Builder]") == true).ToList();
    if (notBribed.Count < 5 || shipBuilder.Count != 2)
    {
        Console.Error.WriteLine($"bribe conditions: expected the 5 contract choices and 2 [Ship Builder] lines; found {notBribed.Count} and {shipBuilder.Count}");
        return 1;
    }
    foreach (var info in notBribed.Concat(shipBuilder))
    {
        if (HasBribed(info)) continue;
        info.Conditions.Add(NotBribed());
        changes.Add($"INFO {info.EditorID ?? info.FormKey.ToString()}: only while the contract isn't bribed (::Bribed_var == 0)");
    }

    // (3) Fragments on OnBegin.
    foreach (var (topic, fragmentName) in new[] {
        ("MAIN_AriaBribeResponse", "BribeAria"), ("MAIN_AriaBuyContractShipResponse", "BuyContractShip"), ("MAIN_AriaLookAwayResponse", "LookAwayContractShip") })
    {
        var frags = parentQuest.DialogTopics.Single(t => t.EditorID == topic).Responses.Single().VirtualMachineAdapter?.ScriptFragments;
        if (frags?.OnBegin?.FragmentName == fragmentName) continue;
        if (frags?.OnEnd?.FragmentName != fragmentName)
        {
            Console.Error.WriteLine($"{topic}: no {fragmentName} fragment");
            return 1;
        }
        frags.OnBegin = frags.OnEnd;
        frags.OnEnd = null;
        changes.Add($"INFO {topic}01: {fragmentName} runs when Aria starts her answer (OnBegin)");
    }
}

// ---- 1.2.8 (2026-12-02, user decision from the 1.2.7 test) --------------------------------------
// A paid-for ship goes into the player's fleet instead of staying on landing pad 2, so its notice says where it is.
foreach (var (editorId, text) in new[] {
    ("Astroneer_ShipBought", "You bought the ship for %.0f credits. It's registered to you and waits in your fleet: pick it at a ship technician."),
    ("Astroneer_LookAwayPaid", "Paid Aria %.0f credits to look the other way. The ship is yours, unregistered, and waits in your fleet: pick it at a ship technician.") })
{
    var msg = mod.Messages.Single(m => m.EditorID == editorId);
    if (msg.Description?.String == text) continue;
    msg.Description = text;
    changes.Add($"MESG {editorId}: the notice says the ship waits in the player's fleet");
}

// ---- 1.2.9 (2026-12-02, from the 1.2.8 test) ------------------------------------------------------
// After a bribe Aria's menu showed only "I'd like to modify my ships." and the questions: the menu was rebuilt after
// MarkBribed (so the ::Bribed_var == 0 lines were gone) but before EvaluateShip had set stage 30 and ReadyForTurnIn
// (11:56:20 and 11:56:21 in the log). The hand-in lines now also show for a bribed contract:
// [GetStage == 30 OR Bribed == 1] AND [ReadyForTurnIn == 1 OR Bribed == 1] (OR binds before AND in conditions).
{
    var bribedTemplate = parentQuest.DialogTopics.Single(t => t.EditorID == "MAIN_PlayerBribeAria").Responses.Single()
        .Conditions.OfType<ConditionFloat>().Single(c => c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == "::Bribed_var");
    foreach (var handIn in parentQuest.DialogTopics.Single(t => t.EditorID == "04_Player").Responses)
    {
        if (handIn.Conditions.Count(c => c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == "::Bribed_var") == 2) continue;
        var rebuilt = new List<Condition>();
        int widened = 0;
        foreach (var c in handIn.Conditions)
        {
            bool isStage = c.Data is GetStageConditionData;
            bool isReady = c.Data is GetVMQuestVariableConditionData d && d.SecondParameter == "::ReadyForTurnIn_var";
            if (!isStage && !isReady) { rebuilt.Add(c); continue; }
            c.Flags |= Condition.Flag.OR;
            rebuilt.Add(c);
            var bribed = (ConditionFloat)bribedTemplate.DeepCopy();
            bribed.ComparisonValue = 1;
            bribed.Flags &= ~Condition.Flag.OR;
            rebuilt.Add(bribed);
            widened++;
        }
        if (widened != 2)
        {
            Console.Error.WriteLine($"INFO {handIn.EditorID}: expected the stage and ReadyForTurnIn conditions, found {widened}");
            return 1;
        }
        handIn.Conditions.Clear();
        handIn.Conditions.AddRange(rebuilt);
        changes.Add($"INFO {handIn.EditorID}: also shows for a bribed contract (stage 30 OR bribed, ready OR bribed)");
    }
}

// ---- 1.3.0 (2026-12-02, from codegangsta's release 0.0.3) ----------------------------------------
// The released Astroneer.esm differs from the GitHub repository's in two fixes this plugin didn't have yet: ParentQuest's
// AriaCollins alias names Aria as its unique actor (the repository's plugin named FC_Neon_ALN_CityLife_Resident03A,
// 366148:Starfield.esm, a Neon resident), and the cargo hab objective reads "Cargo Hall".
{
    var ariaNpc = mod.Npcs.Single(n => n.EditorID == "AriaCollins");
    var ariaAlias = parentQuest.Aliases.OfType<QuestReferenceAlias>().Single(a => a.Name == "AriaCollins");
    if (ariaAlias.UniqueActor.FormKey != ariaNpc.FormKey)
    {
        ariaAlias.UniqueActor.SetTo(ariaNpc.FormKey);
        changes.Add($"QUST ParentQuest alias AriaCollins: unique actor is Aria ({ariaNpc.FormKey}), as in the original's release");
    }
    var cargo = mod.Messages.Single(m => m.EditorID == "ObjectiveHabCargo");
    if (cargo.Name?.String != "Cargo Hall")
    {
        cargo.Name = "Cargo Hall";
        changes.Add("MESG ObjectiveHabCargo: \"Cargo Hall\", as in the original's release");
    }
}

// ---- 1.3.2 (2026-12-05, from a Nexus question) ---------------------------------------------------
// Procurement: Trident unlocked nothing. Its list held VendorSM_Trident_Bridge (143C9C) and
// VendorSM_Trident_Habitat-Struct_Common (143C9D), and no ship-module recipe in Starfield.esm checks either keyword, so
// Aria's shop gained no parts (the one Trident-named hab, the Siren of the Stars Ballroom, is sold under a Taiyo keyword).
// The project, its list and the two ResearchProjects script properties are removed, then the plugin is searched for links.
{
    var tridentKeys = new HashSet<FormKey>();
    foreach (var rspj in mod.ResearchProjects.Where(r => r.EditorID == "SupplyChainResearchTrident").ToList())
    {
        tridentKeys.Add(rspj.FormKey);
        mod.ResearchProjects.Remove(rspj.FormKey);
    }
    foreach (var list in mod.FormLists.Where(f => f.EditorID == "ShipPartsTrident").ToList())
    {
        tridentKeys.Add(list.FormKey);
        mod.FormLists.Remove(list.FormKey);
    }
    int props = 0;
    foreach (var quest in mod.Quests)
        foreach (var script in (quest.VirtualMachineAdapter?.Scripts ?? Enumerable.Empty<ScriptEntry>()).Where(s => s.Name == "Astroneer:ResearchProjects"))
            props += script.Properties.RemoveAll(p => p.Name is "SupplyChainResearchTrident" or "ShipPartsTrident");
    if (tridentKeys.Count > 0 || props > 0)
    {
        var dangling = mod.EnumerateMajorRecords().Where(r => r.EnumerateFormLinks().Any(l => tridentKeys.Contains(l.FormKey)))
            .Select(r => r.EditorID ?? r.FormKey.ToString()).ToList();
        if (dangling.Count > 0)
        {
            Console.Error.WriteLine($"Procurement: Trident is still linked from: {string.Join(", ", dangling)}; nothing written");
            return 1;
        }
        changes.Add($"removed Procurement: Trident (RSPJ SupplyChainResearchTrident, FLST ShipPartsTrident) and {props} script properties: it unlocked no parts");
    }
}

// ---- 1.3.3 (2026-12-09, for Creations: user decision "Fix in 1.3.3 first") -------------------------------------
// Xbox and PlayStation show no Debug.MessageBox or Debug.Notification, so the ship builder's requirements box and the
// "Contract requirements met" line were missing there. Both become Message records that ShipContractMissionScript
// shows with Show() on every platform, in the PC wording:
// - two HUD lines, "Contract requirements met: %.0f of %.0f" and the same with " - return to Aria";
// - 24 message boxes, one per layout (reactor row or not, all met or not, 0-5 requirement rows). Each is owned by
//   ShipContractMission, so its text uses the quest's own text replacement, as the objectives do: <Alias=Objective0N>
//   for the requirement's name and <Global=ObjectiveTotal_0N> for the target (vanilla message boxes such as
//   RM_Display_Leaderboard1stMSG do the same). The current values are Show() arguments 3-7 (%.0f), not
//   <Global=ObjectiveValue_0N>: text replacement shows a global as a whole number, so 29.6 of 30 would read "30 / 30"
//   next to "[ ]". The script passes each value rounded the way that agrees with the mark (down for "at least", up for
//   Max Mass). Seven new aliases (IDs 23-29, copies of Objective01's shape) carry the "[x]" / "[ ]" marks and the
//   reactor class letter, filled like the objective names (a TextReplacementForm reference renamed with a Message).
//   Review round 1 (2026-12-09): the boxes are copies of vanilla MissionBoardAcceptMessage, like Astroneer_IntroHowTo
//   (passed in game 2026-11-12), so they carry the same fields; the only field the first build lacked was the title
//   (FULL), now "Contract Requirements".
// New records are named BejASTN_ (Astroneer's code; BejASTR_ is Astrid Romance's). No vanilla record is edited.
{
    var contractScript = contractQuest.VirtualMachineAdapter!.Scripts.Single(sc => sc.Name == "Astroneer:ShipContractMissionScript");
    // The ID and name of an alias of any type (reference, location, collection), read the same way for all of them.
    static uint? AliasId(object alias) => alias.GetType().GetProperty("ID")?.GetValue(alias) is uint id ? id : null;
    static string AliasName(object alias) => alias.GetType().GetProperty("Name")?.GetValue(alias)?.ToString() ?? "(no name)";
    if (contractQuest.Aliases.Any(a => AliasId(a) == null))
    {
        Console.Error.WriteLine("ShipContractMission: an alias has no readable ID, so the alias ID check can't run; nothing written");
        return 1;
    }
    // Review round 2: a 1.3.3 record that is already in the plugin is compared with the record this build expects
    // (made with the existing FormID) and brought up to date field by field, so a plugin written by an earlier 1.3.3
    // build gets the current text, title and shape. When it already matches, nothing changes (the plugin stays
    // byte-identical on a rerun).
    Message Ensure(string editorId, Func<FormKey, Message> make, string what)
    {
        var existing = mod.Messages.SingleOrDefault(m => m.EditorID == editorId);
        var expected = make(existing?.FormKey ?? mod.GetNextFormKey());
        if (existing == null)
        {
            mod.Messages.Add(expected);
            changes.Add($"added MESG {editorId} {expected.FormKey.ID:X6}{what}");
            return expected;
        }
        if (!existing.Equals(expected))
        {
            existing.DeepCopyIn(expected);
            if (!existing.Equals(expected))
                throw new InvalidOperationException($"MESG {editorId}: could not bring the existing record up to date");
            changes.Add($"updated MESG {editorId} {existing.FormKey.ID:X6} to the current 1.3.3 text and shape{what}");
        }
        return existing;
    }
    Message Mesg(string editorId, Action<Message> fill) => Ensure(editorId, key =>
    {
        var msg = new Message(key, StarfieldRelease.Starfield)
        {
            EditorID = editorId, FormVersion = CkFormVersion, INAM = 0, BNAM = 0xFFFFFFFF,
        };
        fill(msg);
        return msg;
    }, "");
    // Text pieces for the aliases: SetOverrideName shows a Message's Name.
    Message Piece(string editorId, string name) => Mesg(editorId, m => { m.Name = name; m.Description = ""; m.Flags = 0; });
    Message Hud133(string editorId, string text) => Mesg(editorId, m => { m.Description = text; m.Flags = 0; m.DisplayTime = 4; });

    var metLine = Hud133("BejASTN_RequirementsMet", "Contract requirements met: %.0f of %.0f");
    var doneLine = Hud133("BejASTN_RequirementsMetDone", "Contract requirements met: %.0f of %.0f - return to Aria");
    var markMet = Piece("BejASTN_MarkMet", "[x]");
    var markUnmet = Piece("BejASTN_MarkUnmet", "[ ]");
    var letters = new[] { "A", "B", "C", "M" }.Select(l => Piece($"BejASTN_ReactorClass{l}", l)).ToList();

    // Aliases 23 (reactor mark), 24-28 (marks for requirements 1-5) and 29 (reactor class letter).
    var objectiveAlias = contractQuest.Aliases.OfType<QuestReferenceAlias>().Single(a => a.Name == "Objective01");
    var newAliases = new (uint Id, string Name)[] {
        (23, "MarkReactor"), (24, "Mark01"), (25, "Mark02"), (26, "Mark03"), (27, "Mark04"), (28, "Mark05"), (29, "ReactorClass") };
    foreach (var (id, name) in newAliases)
    {
        // Every alias type counts (21 is a location alias): an ID held by anything but our own reference alias stops the tool.
        var same = contractQuest.Aliases.Where(a => AliasId(a) == id).ToList();
        if (same.Count > 0)
        {
            if (same.Count > 1 || same[0] is not QuestReferenceAlias mine || mine.Name != name)
            {
                Console.Error.WriteLine($"ShipContractMission alias ID {id} is already used ({string.Join(", ", same.Select(a => a.GetType().Name + " " + AliasName(a)))}), not only by reference alias \"{name}\"; nothing written");
                return 1;
            }
            continue;
        }
        var alias = (QuestReferenceAlias)objectiveAlias.DeepCopy();
        alias.ID = id;
        alias.Name = name;
        contractQuest.Aliases.Add(alias);
        changes.Add($"ShipContractMission: added alias {id} {name} (text replacement, like Objective01)");
    }

    // Box text: the PC box is summary + "\n" + one "\n" + line per requirement (ShipContractMissionScript.RequirementsReport).
    // Show(met, total, value1, ..., value5): requirement row i takes argument 2 + i.
    IMessageGetter boxTemplate;
    using (var sf = StarfieldMod.CreateFromBinaryOverlay(Path.Combine(dataFolder, "Starfield.esm"), StarfieldRelease.Starfield))
    {
        var found = sf.Messages.SingleOrDefault(m => m.EditorID == "MissionBoardAcceptMessage");
        if (found == null)
        {
            Console.Error.WriteLine("Starfield.esm: MissionBoardAcceptMessage not found");
            return 1;
        }
        boxTemplate = found.DeepCopy();
    }
    var boxes = new List<Message>();
    for (int reactor = 0; reactor < 2; reactor++)
        for (int done = 0; done < 2; done++)
            for (int rows = 0; rows <= 5; rows++)
            {
                var text = "Contract requirements met: %.0f of %.0f";
                if (done == 1) text += "\r\nAll done: leave the builder and talk to Aria.";
                text += "\r\n";
                if (reactor == 1) text += "\r\n<Alias=MarkReactor> Reactor class <Alias=ReactorClass>";
                for (int i = 1; i <= rows; i++)
                    text += $"\r\n<Alias=Mark0{i}> <Alias=Objective0{i}>: %.0f / <Global=ObjectiveTotal_0{i}>";
                var editorId = $"BejASTN_BuilderBox_R{reactor}D{done}N{rows}";
                // The vanilla box shape (the NewMessage route of 1.2.2): a copy of MissionBoardAcceptMessage with our
                // title, text and owner quest, and no buttons (the game shows OK).
                boxes.Add(Ensure(editorId, key =>
                {
                    var box = (Message)boxTemplate.Duplicate(key);
                    box.EditorID = editorId;
                    box.FormVersion = CkFormVersion;
                    box.Name = "Contract Requirements";
                    box.Description = text;
                    box.MenuButtons.Clear();
                    box.OwnerQuest.SetTo(contractQuest.FormKey);
                    return box;
                }, " (box, copy of MissionBoardAcceptMessage)"));
            }

    void ObjProp(string name, FormKey target)
    {
        if (contractScript.Properties.Any(p => p.Name == name)) return;
        contractScript.Properties.Add(new ScriptObjectProperty
        {
            Name = name, Flags = ScriptProperty.Flag.Edited, Object = new FormLink<IStarfieldMajorRecordGetter>(target),
        });
        changes.Add($"ShipContractMissionScript: property {name}");
    }
    void ListProp(string name, IEnumerable<Message> targets)
    {
        if (contractScript.Properties.Any(p => p.Name == name)) return;
        var list = new ScriptObjectListProperty { Name = name, Flags = ScriptProperty.Flag.Edited };
        foreach (var m in targets)
            list.Objects.Add(new ScriptObjectProperty { Object = new FormLink<IStarfieldMajorRecordGetter>(m.FormKey) });
        contractScript.Properties.Add(list);
        changes.Add($"ShipContractMissionScript: property {name} ({list.Objects.Count} messages)");
    }
    ObjProp("RequirementsMetMessage", metLine.FormKey);
    ObjProp("RequirementsDoneMessage", doneLine.FormKey);
    ObjProp("MarkMet", markMet.FormKey);
    ObjProp("MarkUnmet", markUnmet.FormKey);
    ListProp("ReactorClassLetters", letters);
    ListProp("BuilderBoxes", boxes);
}

// ---- 1.3.4 (2026-12-25) ---------------------------------------------------------------------------
// The five research perks did nothing. Each effect stored a condition tab count of 0, as in the original, and the game
// skips an effect whose count isn't the one it uses for that entry point. The counts below are Starfield.esm's own.
// Only rank 1's effect had a perk entry ID (EPFB). Every entry point effect in Starfield.esm has one, and no perk uses one twice,
// so the four ranks get 0 to 3, as in the vanilla skill Payloads.
var tabCounts = new (string Perk, APerkEntryPointEffect.EntryType EntryPoint, byte Count)[]
{
    ("ResearchCargoBuff", (APerkEntryPointEffect.EntryType)170, 2),     // Mod Ship Cargo Max
    ("ResearchGravBuff", (APerkEntryPointEffect.EntryType)188, 1),      // Mod Ship Grav Jump Distance
    ("ResearchRepairBuff", (APerkEntryPointEffect.EntryType)163, 1),    // Mod Ship System Repair Rate
    ("ResearchThrustersBuff", (APerkEntryPointEffect.EntryType)197, 1), // Mod Ship Turn Speed (Boost Mode)
    ("ResearchWeaponsBuff", (APerkEntryPointEffect.EntryType)195, 1),   // Mod Ship Weapon Accuracy
};
foreach (var (perkId, entryPoint, count) in tabCounts)
{
    var ranks = mod.Perks.Single(p => p.EditorID == perkId).Ranks;
    if (ranks.Count != 4 || ranks.Any(r => r.Effects.Count != 1 || r.Effects[0] is not APerkEntryPointEffect ep || ep.EntryPoint != entryPoint))
        throw new Exception($"{perkId}: expected 4 ranks, each with one effect on entry point {(int)entryPoint}");
    var effects = ranks.Select(r => (APerkEntryPointEffect)r.Effects[0]).ToList();
    var (counts, ids) = (0, 0);
    for (ushort i = 0; i < effects.Count; i++)
    {
        if (effects[i].PerkConditionTabCount != count) { effects[i].PerkConditionTabCount = count; counts++; }
        if (effects[i].PerkEntryID != i) { effects[i].PerkEntryID = i; ids++; }
    }
    if (counts > 0) changes.Add($"PERK {perkId}: condition tab count {count} on {counts} effects, so the game applies them");
    if (ids > 0) changes.Add($"PERK {perkId}: perk entry IDs 0 to 3 ({ids} effects changed)");
}

// ---- 1.3.5 (2026-12-30, from an audit of 1.3.4) ---------------------------------------------------
{
    // The traffic quest needed the player's ship before it could start, and a new game has none yet, so it never started
    // there. Its alias is now optional, and its script follows SQ_PlayerShip's own alias (the same number, 0).
    var traffic = mod.Quests.Single(q => q.EditorID == "Astroneer_TrafficManager");
    var shipAlias = traffic.Aliases.OfType<QuestReferenceAlias>().Single(a => a.Name == "PlayerShip");
    var shipQuest = shipAlias.External!.Quest.FormKey;
    if (!shipAlias.Flags.GetValueOrDefault().HasFlag(AQuestAlias.Flag.Optional))
    {
        shipAlias.Flags = shipAlias.Flags.GetValueOrDefault() | AQuestAlias.Flag.Optional;
        changes.Add("QUST Astroneer_TrafficManager: alias PlayerShip is optional, so the quest starts in a new game");
    }
    if (traffic.Data!.Flags.HasFlag(Quest.Flag.RunOnce))
    {
        traffic.Data.Flags &= ~Quest.Flag.RunOnce;
        changes.Add("QUST Astroneer_TrafficManager: no longer Run Once, so a script can start it in an older save");
    }
    var shipProperty = traffic.VirtualMachineAdapter!.Scripts.Single(sc => sc.Name == "Astroneer:TrafficManager")
        .Properties.OfType<ScriptObjectProperty>().Single(p => p.Name == "PlayerShip");
    if (shipProperty.Object.FormKey != shipQuest)
    {
        shipProperty.Object.SetTo(shipQuest);
        changes.Add("QUST Astroneer_TrafficManager: script property PlayerShip is SQ_PlayerShip's own alias");
    }

    // "What do you think of this ship?": the check runs when Aria starts her answer, so the hand-in line is there when
    // her menu comes back (as 1.2.7 did for the bribe and the purchase).
    var check = parentQuest.DialogTopics.Single(t => t.EditorID == "MAIN_AriaCheckContractShipResponse").Responses.Single().VirtualMachineAdapter?.ScriptFragments;
    if (check?.OnBegin?.FragmentName != "CheckContractShip")
    {
        if (check?.OnEnd?.FragmentName != "CheckContractShip")
        {
            Console.Error.WriteLine("MAIN_AriaCheckContractShipResponse: no CheckContractShip fragment");
            return 1;
        }
        check.OnBegin = check.OnEnd;
        check.OnEnd = null;
        changes.Add("INFO MAIN_AriaCheckContractShipResponse01: CheckContractShip runs when Aria starts her answer (OnBegin)");
    }

    // Each Targeting Systems project shows its own picture; 1 to 3 showed the picture of 4.
    foreach (var (project, picture) in new[] { ("StarshipResearchWeapons1", 0x001194u), ("StarshipResearchWeapons2", 0x001195u), ("StarshipResearchWeapons3", 0x001196u) })
    {
        var research = mod.ResearchProjects.Single(r => r.EditorID == project);
        var item = new FormKey(mod.ModKey, Id(picture));
        if (research.CreatedItem.FormKey == item) continue;
        research.CreatedItem.SetTo(item);
        changes.Add($"RSPJ {project}: its own picture {item}");
    }

    // Two message boxes copied from a vanilla one still named a Bethesda bounty quest as their owner.
    foreach (var editorId in new[] { "Astroneer_IntroHowTo", "Astroneer_TheftWarning" })
    {
        var msg = mod.Messages.Single(m => m.EditorID == editorId);
        if (msg.OwnerQuest.FormKey == parentQuest.FormKey) continue;
        msg.OwnerQuest.SetTo(parentQuest.FormKey);
        changes.Add($"MESG {editorId}: owned by Astroneer's quest");
    }

    // Texts.
    foreach (var research in mod.ResearchProjects)
        if (research.Description?.String is { } text && text.Contains("the Atlas\u2019 ship customization"))
        {
            research.Description = text.Replace("the Atlas\u2019 ship customization", "Atlas\u2019 ship customization");
            changes.Add($"RSPJ {research.EditorID}: \"the Atlas'\" is \"Atlas'\"");
        }
    foreach (var msg in mod.Messages)
        if (msg.Name?.String is { } name && name.Contains("Blackhole"))
        {
            msg.Name = name.Replace("Blackhole", "Black Hole");
            changes.Add($"MESG {msg.EditorID}: \"{msg.Name}\"");
        }
}

// ---- 1.3.5 (2027-01-01) ---------------------------------------------------------------------------
// The requirements stay on screen in Aria's ship builder as a help message (ShipContractMissionScript.
// ShowRequirementsTip). ShowAsHelpMessage takes no numbers, so the values come from five globals of their own, which the
// script rounds the way the box does. 12 layouts: reactor row or not, 0-5 requirement rows. Each is a copy of vanilla
// COM_PQ_AdvancingQuestWarning, which the game shows as a help message with alias text.
{
    var contract = mod.Quests.Single(q => q.EditorID == "ShipContractMission");
    var script = contract.VirtualMachineAdapter!.Scripts.Single(sc => sc.Name == "Astroneer:ShipContractMissionScript");
    Message template;
    using (var sf = StarfieldMod.CreateFromBinaryOverlay(Path.Combine(dataFolder, "Starfield.esm"), StarfieldRelease.Starfield))
        template = sf.Messages.Single(m => m.EditorID == "COM_PQ_AdvancingQuestWarning").DeepCopy();

    var values = new List<Global>();
    for (int i = 1; i <= 5; i++)
    {
        var editorId = $"BejASTN_TipValue0{i}";
        var value = mod.Globals.SingleOrDefault(g => g.EditorID == editorId);
        if (value == null)
        {
            value = (Global)mod.Globals.Single(g => g.EditorID == "ObjectiveValue_01").Duplicate(mod.GetNextFormKey());
            value.EditorID = editorId;
            value.Data = 0;
            mod.Globals.Add(value);
            changes.Add($"added GLOB {editorId} {value.FormKey.ID:X6}");
        }
        if (!contract.TextDisplayGlobals.Any(g => g.FormKey == value.FormKey))
        {
            contract.TextDisplayGlobals.Add(value.ToLink<IGlobalGetter>());
            changes.Add($"ShipContractMission: text global {editorId}");
        }
        values.Add(value);
    }

    var tips = new List<Message>();
    for (int reactor = 0; reactor < 2; reactor++)
        for (int rows = 0; rows <= 5; rows++)
        {
            var editorId = $"BejASTN_Tip_R{reactor}N{rows}";
            var lines = new List<string>();
            if (reactor == 1) lines.Add("<Alias=MarkReactor> Reactor class <Alias=ReactorClass>");
            for (int i = 1; i <= rows; i++)
                lines.Add($"<Alias=Mark0{i}> <Alias=Objective0{i}>: <Global=BejASTN_TipValue0{i}> / <Global=ObjectiveTotal_0{i}>");
            // The list can't follow an edit, so its top line says when it changes (user, 2027-01-01).
            if (lines.Count == 0) lines.Add("No requirements");
            else lines.Insert(0, "Exit and accept to refresh");
            var existing = mod.Messages.SingleOrDefault(m => m.EditorID == editorId);
            var tip = (Message)template.Duplicate(existing?.FormKey ?? mod.GetNextFormKey());
            tip.EditorID = editorId;
            tip.FormVersion = CkFormVersion;
            // The help message's text area (hudmessagesmenu.swf, 373 x 146) holds 6 lines of about 29 characters at its own
            // size, 22, and cuts off the rest (the user's screenshot, 2027-01-01). A contract has 7 lines, and "[ ] Ballistic
            // Weapon Power: 12 / 16" has 35 characters. At size 17, 7 lines of about 37 fit.
            tip.Description = $"<font size='17'>{string.Join("\r\n", lines)}</font>";
            tip.MenuButtons.Clear();
            tip.OwnerQuest.SetTo(contract.FormKey);
            if (existing == null)
            {
                mod.Messages.Add(tip);
                changes.Add($"added MESG {editorId} {tip.FormKey.ID:X6} (help message)");
            }
            else if (!existing.Equals(tip))
            {
                existing.DeepCopyIn(tip);
                changes.Add($"updated MESG {editorId}");
            }
            tips.Add(existing ?? tip);
        }

    void AddList(string name, IEnumerable<FormKey> targets)
    {
        if (script.Properties.Any(p => p.Name == name)) return;
        var list = new ScriptObjectListProperty { Name = name, Flags = ScriptProperty.Flag.Edited };
        foreach (var key in targets)
            list.Objects.Add(new ScriptObjectProperty { Object = new FormLink<IStarfieldMajorRecordGetter>(key) });
        script.Properties.Add(list);
        changes.Add($"ShipContractMissionScript: property {name} ({list.Objects.Count})");
    }
    AddList("RequirementTips", tips.Select(t => t.FormKey));
    AddList("TipValues", values.Select(v => v.FormKey));
}

// BlueprintShips-Starfield.esm was a master, but nothing in the plugin uses it (user request, 2026-10-30).
var keepMasters = mod.ModHeader.MasterReferences.Select(m => m.Master)
    .Where(m => !m.FileName.String.StartsWith("BlueprintShips", StringComparison.OrdinalIgnoreCase)).ToArray();
if (keepMasters.Length != mod.ModHeader.MasterReferences.Count)
{
    if (mod.EnumerateFormLinks().Any(l => l.FormKey.ModKey.FileName.String.StartsWith("BlueprintShips", StringComparison.OrdinalIgnoreCase)))
    {
        Console.Error.WriteLine("BlueprintShips-Starfield.esm is still referenced; not dropping it");
        return 1;
    }
    // Also out of the header, which the write uses as its load order (BlueprintShips isn't in the Data folder).
    mod.ModHeader.MasterReferences.RemoveAll(m => !keepMasters.Contains(m.Master));
    changes.Add("dropped the unused BlueprintShips-Starfield.esm master (own FormIDs move from 02 to 01 in the file)");
}

// ---- light plugin (1.1.0, 2026-11-04) ------------------------------------------------------------
// The plugin becomes light (a save that had 1.0.6 or the original can't switch; any other save is fine): every record outside
// 0x800-0xFFF moves to a free ID (the same one as last time if records\light-formids.tsv has it), every link
// (script properties, topic info lists, scene actions) is remapped, and the header gets the Light flag.
// Scripts that look a form up by ID (Astroneer.psc: TrafficManager) must use the new ID from the TSV.
{
    var own = mod.EnumerateMajorRecords().Where(r => r.FormKey.ModKey == mod.ModKey).ToList();
    var used = own.Select(r => r.FormKey.ID).Where(i => i is >= 0x800 and <= 0xFFF).ToHashSet();
    used.UnionWith(lightMap.Values);
    var toMove = own.Where(r => r.FormKey.ID is < 0x800 or > 0xFFF).OrderBy(r => r.FormKey.ID).ToList();
    var remap = new Dictionary<FormKey, FormKey>();
    uint nextId = 0x800;
    foreach (var rec in toMove)
    {
        if (!lightMap.TryGetValue(rec.FormKey.ID, out var newId))
        {
            while (used.Contains(nextId)) nextId++;
            if (nextId > 0xFFF) throw new Exception("no free light-plugin FormIDs left");
            newId = nextId;
            used.Add(newId);
            lightMap[rec.FormKey.ID] = newId;
        }
        remap[rec.FormKey] = new FormKey(mod.ModKey, newId);
    }
    foreach (var rec in toMove)
    {
        var newKey = remap[rec.FormKey];
        IGroup? group = null;
        try { group = mod.GetTopLevelGroup(rec.Registration.GetterType); } catch (Exception) { }
        if (group != null && group.ContainsKey(rec.FormKey))
        {
            mod.Remove(rec.FormKey, rec.Registration.GetterType);
            ((IMajorRecordInternal)rec).FormKey = newKey;
            group.AddUntyped(rec);
        }
        else ((IMajorRecordInternal)rec).FormKey = newKey; // nested: topics, infos, scenes inside their quest
    }
    if (remap.Count > 0)
    {
        mod.RemapLinks(remap);
        var stale = mod.EnumerateMajorRecords().Where(r => r.EnumerateFormLinks().Any(l => remap.ContainsKey(l.FormKey)))
            .Select(r => r.EditorID ?? r.FormKey.ToString()).ToList();
        if (stale.Count > 0) throw new Exception($"links to old IDs remain in: {string.Join(", ", stale)}");
        changes.Add($"light plugin: renumbered {remap.Count} records into 0x800-0xFFF (map: {Path.GetFileName(lightMapPath)})");
    }
    if (!mod.ModHeader.Flags.HasFlag(StarfieldModHeader.HeaderFlag.Light))
    {
        mod.ModHeader.Flags |= StarfieldModHeader.HeaderFlag.Light;
        changes.Add("set the Light flag");
    }
    // Only ever raised: lowering it after a record was removed would let a new record reuse a retired FormID.
    // The one exception is a value left from the full-plugin numbering, outside the light range 0x800-0xFFF.
    // The floor counts every ID light-formids.tsv ever handed out, retired ones included, so none is reused.
    var maxId = mod.EnumerateMajorRecords().Where(r => r.FormKey.ModKey == mod.ModKey).Max(r => r.FormKey.ID);
    var headerFloor = Math.Max(maxId, lightMap.Count > 0 ? lightMap.Values.Max() : 0u) + 1;
    if (headerFloor > 0xFFF) throw new Exception($"the light range 0x800-0xFFF is full (next free ID would be {headerFloor:X3})");
    if (mod.ModHeader.Stats.NextFormID < headerFloor || mod.ModHeader.Stats.NextFormID > 0xFFF)
    {
        mod.ModHeader.Stats.NextFormID = headerFloor;
        changes.Add($"header Next Object ID = {headerFloor:X3}");
    }
    if (!dryRun && remap.Count > 0)
        File.WriteAllLines(lightMapPath, new[] { "# Astroneer Reloaded light-plugin FormID map (esm-fixup, 2026-11-04): original\tnew" }
            .Concat(lightMap.OrderBy(kv => kv.Key).Select(kv => $"{kv.Key:X6}\t{kv.Value:X6}")));
}

// Writing also fills required fields Mutagen always emits: INFO NAM0 (Start Scene Phase)
// and QUST ANAM (Next Alias ID, recomputed from the quest's aliases).
changes.Add("rewrote plugin (adds missing INFO NAM0 and recomputes QUST ANAM)");

foreach (var change in changes) Console.WriteLine($"  {change}");
if (dryRun)
{
    Console.WriteLine("dry run: plugin not written");
    return 0;
}

// Mutagen writes only to a file whose name matches the plugin, so write into a temp folder and copy back.
// Write settings match the shared BuildKit writer (1.1.1, 2026-11-07), kept here so this public repo
// builds on its own: ONAM like the Creation Kit (Iterate) and one-thread writing (the same build gives the same bytes).
var masterMods = keepMasters
    .Select(m => StarfieldMod.CreateFromBinaryOverlay(Path.Combine(dataFolder, m.FileName), StarfieldRelease.Starfield))
    .ToList();
var tempDir = Directory.CreateTempSubdirectory("esm-fixup-");
try
{
    var tempPath = Path.Combine(tempDir.FullName, Path.GetFileName(pluginPath));
    mod.WriteToBinary(tempPath, new BinaryWriteParameters
    {
        // Masters' light/medium/full flags, so FormIDs are written with the right master index.
        MasterFlagsLookup = new LoadOrder<IModMasterStyledGetter>(masterMods),
        // Keep the header's masters as they are (all but the unused BlueprintShips); by default Mutagen drops unreferenced ones.
        MastersListContent = MastersListContentOption.NoCheck,
        MastersListOrdering = new MastersListOrderingByLoadOrder(keepMasters),
        // Keep the header's Next Object ID; recomputing it can lower it and let editors reuse a retired FormID.
        NextFormID = NextFormIDOption.NoCheck,
        OverriddenFormsOption = OverriddenFormsOption.Iterate,
        Parallel = new ParallelWriteParameters { MaxDegreeOfParallelism = 1 },
    });
    File.Copy(tempPath, pluginPath, overwrite: true);
}
finally
{
    tempDir.Delete(recursive: true);
    foreach (var m in masterMods) m.Dispose();
}

Console.WriteLine($"wrote {pluginPath}");
return 0;
