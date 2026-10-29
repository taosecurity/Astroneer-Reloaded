// Applies data fixes to Astroneer.esm without the Creation Kit.
//   dotnet run --project tools/esm-fixup -- <path\to\Astroneer.esm> <Starfield\Data folder> [--dry-run]
// Every fix checks before it changes anything, so running the tool twice is harmless.
using System.Drawing;
using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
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
var tempDir = Directory.CreateTempSubdirectory("esm-fixup-");
try
{
    var tempPath = Path.Combine(tempDir.FullName, Path.GetFileName(pluginPath));
    mod.BeginWrite
        .ToPath(tempPath)
        .WithLoadOrderFromHeaderMasters()
        .WithDataFolder(dataFolder)
        // Keep the original masters; by default Mutagen drops unreferenced ones and renumbers the plugin's own FormIDs.
        .WithExplicitOverridingMasterList(mod.ModHeader.MasterReferences.Select(m => m.Master).ToArray())
        // Keep the header's Next Object ID; recomputing it can lower it and let editors reuse a retired FormID.
        .NoNextFormIDProcessing()
        .Write();
    File.Copy(tempPath, pluginPath, overwrite: true);
}
finally
{
    tempDir.Delete(recursive: true);
}

Console.WriteLine($"wrote {pluginPath}");
return 0;
