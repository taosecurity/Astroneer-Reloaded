// Lists every voiced response in the plugin as "<wem file name><TAB><spoken text>", one per line.
//   dotnet run --project tools/lipgen -- <plugin.esm> <Starfield Data folder>
// generate-lips.ps1 feeds this to the Creation Kit's LipGenerator to make the .ffxanim lip files.
using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Starfield;

var mod = StarfieldMod.Create(StarfieldRelease.Starfield)
    .FromPath(args[0])
    .WithLoadOrderFromHeaderMasters()
    .WithDataFolder(args[1])
    .Construct();

var lines = new SortedDictionary<string, string>();
foreach (var response in mod.EnumerateMajorRecords().OfType<IDialogResponsesGetter>().SelectMany(i => i.Responses))
{
    if (response.WEMFile == 0) continue;
    // The CK lip-syncs to the alternate lip text when a line has one.
    var text = string.IsNullOrWhiteSpace(response.AlternateLipText) ? response.ResponseText?.String : response.AlternateLipText;
    if (string.IsNullOrWhiteSpace(text)) continue;
    // One line per response: PowerShell also splits a line at a lone CR.
    lines[response.WEMFile.ToString("x8")] = text.Replace('\t', ' ').Replace("\r\n", " ").Replace('\r', ' ').Replace('\n', ' ');
}
foreach (var (wem, text) in lines) Console.WriteLine($"{wem}\t{text}");
