# esm-fixup

Applies data fixes to `records/AstroneerReloaded.esm` with [Mutagen](https://github.com/Mutagen-Modding/Mutagen), so the plugin doesn't need to be opened in the Creation Kit.

The plugin was built in xEdit before the Creation Kit existed. This tool fills in the fields that later versions of the game and xEdit's error check expect:

| Fix | Records |
|---|---|
| Dialogue topic subtype name (`SNAM`), set to match the topic's subtype | 163 DIAL |
| Start Scene Phase (`NAM0`), written by Mutagen | 286 INFO |
| Next Alias ID (`ANAM`), recomputed from each quest's aliases | 3 QUST |
| Keyword Color/Type/`FNAM`, set to the values plain vanilla keywords use | KYWD missing them |
| Interior cell count (`INCC`) = 0 | file header |
| Leftover `NewAtlantisSpaceport` value removed from the `Astroneer:ParentQuest` script | ParentQuest |
| Light plugin (1.1.0): records outside 0x800-0xFFF renumbered (same IDs every run, from `records/light-formids.tsv`), links remapped, Light flag and Next Object ID set. Scripts that look a form up by ID must use the new ID (`Astroneer.psc`: TrafficManager 0x8E2) | 677 records, file header |
| Player-buildable vanilla habs added to the hab-type lists: 6 Stroud storage, 1 Deimos armory, 2 Taiyo cargo, 20 All-in-One Berths (as Living Space) | 4 FLST |

The hab additions came from tracing each ship-builder module (`SMS_Hab_*`) in `Starfield.esm` to the hab pack-ins it places, then comparing that set with the mod's lists. Corridors and structural pieces, `DONOTUSE` shells and interior variants are deliberately left out. The tool looks the habs up by editor ID in `Starfield.esm` and stops with an error if any are missing. `docs/hab_types.md` lists the same FormIDs.

The tool drops the unused `BlueprintShips-Starfield.esm` master and keeps the rest of the masters list. It sets the header's Next Object ID from a floor of one past the highest ID among the plugin's records and every new ID listed in `records/light-formids.tsv`, retired ones included, so no ID is ever reused. A value below that floor is raised to it, and a value above 0xFFF, left from full-plugin numbering, is set to it. The tool stops with an error if the light range 0x800-0xFFF is full. Each fix checks before it changes anything, so running the tool twice is harmless and produces a byte-identical file.

## Usage

Requires the .NET 9 SDK (or a later SDK with the .NET 9 runtime) and a Starfield install; it reads the masters' flags from the game's `Data` folder.

```
dotnet run -c Release --project tools/esm-fixup -- "records/AstroneerReloaded.esm" "C:\Program Files (x86)\Steam\steamapps\common\Starfield\Data" --dry-run
dotnet run -c Release --project tools/esm-fixup -- "records/AstroneerReloaded.esm" "C:\Program Files (x86)\Steam\steamapps\common\Starfield\Data"
```

Run it again after regenerating the plugin with the xEdit scripts in `records/`.

## Checking the result

Run the plugin check on the written plugin (since 2026-11-07; StarfieldPluginCheck, the Mutagen replacement for xEdit's error check): `..\..\..\StarfieldPluginCheck\src\bin\Release\net9.0\StarfieldPluginCheck.exe "<folder>\AstroneerReloaded.esm"`. It reads the masters from the game's Data folder, so no copies are needed. Exit 0 = OK, 1 = errors, 2 = couldn't check; `tools\package-check.py` runs it too.

The items below come from the old xDump check (before 2026-11-07), after the fixes; they needed a decision rather than a default:

- "Face Morph Phenotype [17] not found" on Aria. An old xDump false alarm (StarfieldPluginCheck doesn't report it): Aria is flagged Female, and phenotype 17 (`female_eu_yo1`) exists in the human race's female face data. xEdit checks it against the male list.
- `ShipContractMission` "has not been added to the story manager". Its node is under the vanilla mission branch, so this is probably a false alarm; check it in game.

Since 1.2.5 (the broken-parts audit of 2026-11-27) the tool also:

- writes the debug option with BuildKit 0.6.2's `GameplayOptions.Debug` (the NuGet package `Taosecurity.Starfield.BuildKit`, the only part of the build that uses BuildKit): "Show Debug Messages (PC only)", the DISABLE and ENABLE value rows and the DISABLE default-value line, at the same FormID (000AEF) in the same group (000AF0);
- fixes the PreviewResearchCargo2 model path (`starstations\modules\pipe\star_pipe_sidesplit_a_01.nif`), the research texts (Repair Network 4 said "turn speed"; Thruster Optimization works while boosting) and dashes, commas and periods in player-facing text;
- rewrites the theft box text and adds four HUD messages (boarding notice, bribe, purchase, theft) that the scripts show with `Show()`;
- adds a silent "Let's talk about something else." to the four questions menus, back to the talk menu;
- makes the hand-in lines also check `ShipContractMissionScript.ReadyForTurnIn`, and sets ShipContractMission's `MissionType` to 19 (it was 0, the Bounty type);
- removes the two talks nothing could start (`11_Reflect`, `12_BadNews`, `12b_BadNews`, their topics and the inquiry topics), the test topic `AriaTestDialogue`, twelve unused ship names, `MissionTextDefault` and its list. It removes them first and then searches the plugin for any link to them; one link stops the tool before it writes.

Since 1.2.6 Aria's nine closing lines that mention credits or payment need `ShipContractMissionScript.Bribed` to be 0 ("Reward sent, mission accomplished." stays for every hand-in), and "I'm having trouble with this contract" shows at stage 20 to 30 while `ReadyForTurnIn` is 0.

Since 1.3.5 the tool makes the traffic quest `Astroneer_TrafficManager` able to start in a new game: its ship alias is Optional, Run Once is off, and the script's `PlayerShip` property points at SQ_PlayerShip's own alias. It also corrects the pictures of Targeting Systems 1 to 3, five Procurement descriptions and one ship name, runs the review line's script when the line begins instead of when it ends, and gives two message boxes this mod's quest as their owner. For the list that stays on screen in Aria's ship builder, it adds 12 help messages (`BejASTN_Tip_*`, one per layout: reactor row or not, 0 to 5 requirement rows, copies of vanilla `COM_PQ_AdvancingQuestWarning`, with the top line "Exit and accept to refresh") and five globals for the values (`BejASTN_TipValue01` to `05`), because a help message takes no numbers from a script.

Since 1.3.4 the tool sets the condition tab count (the last byte of an entry point effect's `DATA`) of the 20 effects in the five research perks: Cargo Max 2, and Grav Jump Distance, System Repair Rate, Turn Speed (Boost Mode) and Weapon Accuracy 1. They were 0, as in the original, and the game skips an effect whose count isn't the one it uses for that entry point. The counts are the ones on every effect of the same entry point in Starfield.esm. It also gives the four effects of each perk the entry IDs (`EPFB`) 0 to 3, as the vanilla skill Payloads has them; before, only the first had one. The tool stops if one of the perks no longer has four ranks with one effect each on its entry point.

Since 1.3.3 the tool adds the Message records that show the ship builder's requirements box and the "Contract requirements met" line on every platform, because Xbox and PlayStation don't show `Debug.MessageBox` or `Debug.Notification`. It adds two HUD lines, 24 message boxes (one per layout: reactor row or not, all met or not, 0 to 5 requirement rows), the `[x]` and `[ ]` marks and the reactor class letters. The boxes are copies of vanilla `MissionBoardAcceptMessage` (like `Astroneer_IntroHowTo`) titled "Contract Requirements". They are owned by ShipContractMission, so they use the quest's text replacement for the requirement names and targets as the objectives do. The current values come from the script as `Show()` arguments, because text replacement shows a global only as a whole number. The tool also adds seven text aliases to ShipContractMission (IDs 23 to 29, copies of `Objective01`'s shape) and six `ShipContractMissionScript` properties. The new records are named `BejASTN_*`. If one of them is already in the plugin, the tool compares it with the record it would make and updates any field that differs, so a plugin from an earlier 1.3.3 build gets the current text. The tool stops if any alias of any type already uses an ID from 23 to 29 under another name.

Since 1.3.2 the tool removes the research project Procurement: Trident. That means the RSPJ `SupplyChainResearchTrident`, the FLST `ShipPartsTrident` and the two `Astroneer:ResearchProjects` script properties that point at them. The project added the vendor keywords `VendorSM_Trident_Bridge` and `VendorSM_Trident_Habitat-Struct_Common` to Aria's shop, and no ship-module recipe in Starfield.esm checks either keyword, so it unlocked no parts. The tool stops before writing if anything still links to the removed records.

Since 1.2.1 every dialogue line has its own EditorID. Upstream's generator reused the normal topics' prefix in the two "Reset" topics of scene 18, so `18_PlayerInquiry01` and `18_AriaResponse01` were each on two lines; the Reset copies are now `18_PlayerInquiryReset01` (0009DF) and `18_AriaResponseReset01` (0009E6). The tool stops if any EditorID is still used twice. Nothing looks these names up: scripts use FormIDs and voice files are named by WEMFile.

Since 1.2.0 the tool also adds the mod's own Gameplay Options group, `Astroneer_Options` (000AF0), with the switch `Astroneer_Option_Debug` (000AEF, "Show Debug Messages", off). The IDs are fixed because `src/Astroneer.psc` (`Log`) finds the switch by ID; the tool stops if either ID is already taken.

Since 1.1.1 the tool removes two unused upstream scenes from ParentQuest, so the old "Missing required SCEN PNAM" report is gone:

- `RefScene`, the template that upstream's xEdit generator (`records/AstroneerRecords.pas`) copies scene actions from. It had no parent quest, phases or actors, and nothing referred to it. To re-run that generator, start from upstream's plugin (branch `main`), which still has it.
- An unnamed "Test dialogue" scene (original ID 001202) whose condition can never be true. Its topic `AriaTestDialogue` stays.

The tool writes the way BuildKit's `PluginWriter` does (ONAM like the Creation Kit, one-thread writing, so the same input gives the same bytes), with the settings kept in `Program.cs`; only the debug option comes from the BuildKit package, which `dotnet` restores from NuGet.
