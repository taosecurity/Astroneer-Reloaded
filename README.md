### Astroneer Reloaded: Become a Starship Designer

**Live your dream as a starship designer!**

**Astroneer Reloaded** is an update of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta for the current version of Starfield. The scripts build with the official Creation Kit compiler, the plugin's data is fixed up without the Creation Kit (see `tools/esm-fixup` in the [source repository](https://github.com/taosecurity/Astroneer-Reloaded)), and more of the game's habs count toward contracts. It is a separate plugin (`Astroneer Reloaded.esm`), so don't install it alongside the original `Astroneer.esm`, and expect to start it fresh rather than continue an Astroneer save.

Welcome to **Astroneer Reloaded**, a mod for Starfield that puts you in the shoes of a freelance ship designer. With this mod, you're not just exploring the galaxy – you're shaping it, one ship at a time.

**Features:**

- **Ship Contracts Galore**: Dive into a variety of contracts from the mission board, each tailored to a specific type of vessel - Explorers, Fighters, Haulers, Luxury ships, and Interceptors. Whether it's maximizing firepower for a Fighter or ensuring the opulence of a Luxury cruiser, each contract comes with its unique challenges and requirements.

- **Meet Aria Collins**: Your guide and collaborator in the shipbuilding world. Aria, from Atlas Astronautics, is a witty, hands-on ship designer who will work with you on every project. She's more at home with a wrench in hand than behind a desk – a true gearhead who brings personality and expertise to your journey.

- **Progression System**: Your work pays off! Completing contracts earns you XP, Credits, and Salvage resources. Use salvage to complete over 25 new research projects for global upgrades and new ship parts. Aria also sells ship parts to you at a 20% discount from the start.

- **Space Encounters**: Ever wondered what happens to your ships after they leave the dock? In Astroneer Reloaded, you'll encounter your creations out in the vastness of space, as friendly traffic or as enemies. Fly with them, fight them, or engage in a little space piracy – the choice is yours!

**Ready to take the helm of your shipbuilding career?** Download Astroneer Reloaded now and start forging the future of space travel in Starfield!

## Changes from the original

Astroneer Reloaded is a modified version of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta. The changes are:

- The plugin is renamed to `Astroneer Reloaded.esm`, and scripts look up its records under that name.
- Since 1.1.0 it's a **light plugin** (no load-order slot). `tools/esm-fixup` moved the 677 records outside 0x800-0xFFF to free IDs and keeps the map in `records/light-formids.tsv`, so the IDs stay the same if the plugin is regenerated. A save that had 1.0.6 or the original can't switch to it; adding it to a save that never had Astroneer is fine.
- The scripts are ported from Caprica to standard Papyrus so they build with the official Creation Kit compiler (ForEach loops rewritten as While loops, plus `Trace` and `RegisterForRemoteEvent` fixes, and mission packs loaded directly).
- The plugin's data is fixed up for the current game with `tools/esm-fixup`, which fills fields the Creation Kit expects (dialogue topic subtypes, keyword defaults, quest alias counts, response data) and removes one stale property. Since 1.1.1 it also removes two upstream scenes that could never run (`RefScene`, a template for the xEdit generator, and an unnamed test scene).
- 29 more of the game's exterior habs count toward contracts (see `docs/hab_types.md` in the source repository).
- Habs from Graf's Nova Galactic 1x1 habs (`GrafsHabs-Nova1x1.esm`) count toward contracts when that mod is installed. It isn't a master; its habs are added to the hab lists at runtime.
- The contract updates as soon as you close the ship builder, so you can hand the ship to Aria without leaving the conversation first.
- A finished contract ship waits on its landing pad until you walk within 50 m of it, then takes off 60 seconds later (or after 5 minutes if you never go to it), so you can watch it leave. While you're aboard it, it waits; it takes off 60 seconds after you leave.
- A finished contract ship isn't yours to fly. Once it meets every requirement, the objective reads "Hand the ship to Aria. Flying off in it is theft." Until it takes off after the hand-in, boarding it shows a notice that taking its pilot seat is theft, and using the pilot seat asks **Leave** or **Take it** (since 1.2.2; since 1.2.5 boarding only shows the notice and never moves you). Leave keeps you standing. Take it makes the ship yours, unregistered like any stolen ship (a ship technician can register it, and then you can sell it), and puts a United Colonies bounty on you: 5,000 credits, plus the contract's reward if you already handed the ship in (since 1.2.7; 1.2.5 tried to scale the bounty with the ship's value, but Papyrus can't read a ship's value). Two UC security ships come after you the first time you reach space in it, and taking it before the hand-in fails the contract.
- You can bribe Aria (since 1.2.3). While you're building a contract ship, and only if you carry the price, her menu offers "[Bribe: N credits] Let's call this one finished, Aria." The price is half the contract's credit reward. She answers "You got it!", the credits are spent, and the ship counts as meeting every requirement, so you can hand it in. Since 1.2.5 a bribed contract pays its salvage and XP but no credits (before, the full reward made the bribe a money loop), and the credits are spent instead of going into Aria's pockets. Since 1.2.7 the bribe takes effect when Aria starts her answer, and afterward her menu offers only the hand-in (plus "I'd like to modify my ships." and the questions; since 1.2.9 the hand-in line shows at once, where 1.2.8 showed it only after you left the conversation): the ship builder lines, "What do you think of this ship?", switching contracts, buying the ship and looking the other way all need a contract that wasn't bribed.
- You can buy the contract ship from Aria (since 1.2.4). Until you hand it in, and only if you carry the price, her menu offers "[Buy the ship: N credits] I'd like to keep this one, Aria." The price is the contract's credit reward (since 1.2.7; 1.2.5 used the reward or the ship's value, whichever was higher, but Papyrus can't read a ship's value, so the price comes from the reward alone). She answers "Absolutely!", the contract ends with no reward and no failure, and the ship is yours and registered, so you can sell it at once. There's no bounty and no theft warning. A bribed contract can't be bought. Since 1.2.8 the ship goes straight into your fleet instead of staying on the landing pad (where the next contract's ship landed on top of it): pick it with Aria's "I'd like to modify my ships." or at any ship technician.
- You can pay Aria to look the other way (since 1.2.7). From the design stage to the hand-in, and only if you carry the price, her menu offers "[Look the other way: N credits] I'm taking this one, Aria. You never saw me." The price is half the buy price (so half the contract's credit reward). She answers "Of course!", the ship is yours at once and **unregistered**, and there's no bounty and no UC security ships. The contract closes quietly, like a purchase (no reward, no failure), and a notice says the ship is yours and waits in your fleet (since 1.2.8, as with a bought ship). A ship technician has to register the ship before you can modify or sell it (the game charges that fee from the ship's real value). It isn't offered after a bribe.
- Ship contracts stay ship contracts when another mod adds a mission board type before Astroneer's (since 1.2.7). In the 1.2.6 test the board gave ship contracts type 21 instead of 19, so finished contracts were counted for the other mod's type. Now the contract script counts them in Astroneer's own counter and skips the other type's message.
- Fixes in 1.2.5: a ship you buy, bribe through or come back to after a trip to space is on the landing pad (before, it could stay invisible), and a ship bought at the design stage has a working pilot seat. Research unlocks from the Procurement projects survive `cgf "Astroneer.DebugResetAria"`. Ships from abandoned contracts are deleted after they take off instead of staying in your save. Finished ship contracts count as ship contracts on the mission board, not as Bounty missions. The mission board's text references are cleaned up when contracts change.
- Aria's quest marker stays on her while you design the ship (since 1.2.5), and the hand-in line shows only while the ship still meets every requirement: break one in the builder after you met them all, and you have to fix it before Aria takes the ship (or, since 1.2.6, ask her to switch contracts).
- After a bribed hand-in, Aria no longer says she sent your credits: of her closing lines, only "Reward sent, mission accomplished. You did great, Cap." plays, since the salvage and XP are still sent (since 1.2.6).
- Her questions menus have a way back: "Let's talk about something else." returns to her talk menu (since 1.2.5).
- On-screen notices for the bribe, the purchase, the theft and boarding a client's ship are Message records (since 1.2.5).
- One of Aria's Explorer hand-in lines ("Love it! It's like a toolbox of space wonders.") plays its recording (it was silent), and 84 voice files the game never loaded are left out of the archive (since 1.2.5).
- Two of upstream's talks about Aria's sister could never start (nothing in the mod started them, and they have no recordings), so 1.2.5 removes them, with upstream's test topic and thirteen unused messages.
- Text fixes in 1.2.5: Repair Network 4 says "repair rate" (it said "turn speed"), Thruster Optimization says the turn bonus works while boosting, and dashes and commas are fixed in mission-board texts and some of Aria's lines.
- For testing, the console command `cgf "Astroneer.DebugHackContract"` makes the current contract ship meet every requirement as it is (after Aria has started the design). Hand it in to Aria as usual.
- After Aria's introduction, a message explains how contracts start. Since 1.2.2 the contract quest is offered only after you close it, and a quest, *[Atlas] Ship Contracts*, marks the mission board straight ahead of the New Atlantis spaceport landing pad until you accept a contract (then the contract's own "Speak with Aria Collins" takes over). The marker comes back when you ask Aria for different contracts or abandon one.
- While you build a contract ship, a message box inside the ship builder lists all the contract's requirements (current value / target, [x] when met) after every change that alters the list. After you leave the builder, the quest objectives and a "Contract requirements met: N of M" line show them again.
- "What do you think of this ship?" in Aria's menu checks the contract ship right away; if it's done, the hand-in line is there when her menu comes back.
- Your line after taking a contract is now "I just picked up a mission board contract."
- Subtitle fixes in Aria's introduction ("I'm Aria. I'll be your design lead…", "help us with some research projects").
- The unused `BlueprintShips-Starfield.esm` master is removed; `Starfield.esm` is the only master.
- Script log lines go to the Papyrus log and start with the script's name (see "Logging" below). Since 1.2.0, a Gameplay Option also shows them on screen; since 1.2.5 it's called **Show Debug Messages (PC only)**, with the values DISABLE (the default) and ENABLE.
- Three scripts the plugin never used are no longer shipped (`DebugScene`, `DebugPerk` and `Intercom`; their source is still on branch `main`).
- Scripts and Aria's voice ship in one archive, `Astroneer Reloaded - Main.ba2`.
- The original's Makefile (a remote build over SSH with Caprica) is replaced by `build.sh`, which runs [sf-mod-build](https://github.com/taosecurity/sf-mod-build).

## Building from source

With the Starfield Creation Kit installed from Steam and [sf-mod-build](https://github.com/taosecurity/sf-mod-build) 0.5.1 or later, run `./build.sh` in Git Bash. It compiles `src\` with the Creation Kit's Papyrus compiler, packs the scripts and voice files with Archive2, and writes the release zip to `out\` (the project file is `sfmod.json`). If sf-mod-build isn't on your PATH, set `SF_MOD_BUILD` to its program. If Starfield isn't in the default Steam folder, set `GAME_DIR` to the Starfield folder.

## Installation

The mod has two files: `Astroneer Reloaded.esm` (the plugin) and `Astroneer Reloaded - Main.ba2` (scripts and Aria's voice). It needs no script extender or other mods; Starfield loads the plugin itself, and loads the archive automatically with it.

**With a mod manager (recommended):** install the download with Vortex or Mod Organizer 2 and enable `Astroneer Reloaded.esm`. This also works for the Game Pass version.

**Manually** (only if you don't use a mod manager, which rewrites this file itself):

1. Copy both files into Starfield's `Data` folder (for Steam, `steamapps\common\Starfield\Data`).
2. Signed in to the Windows account you play from, open `%LOCALAPPDATA%\Starfield\Plugins.txt` (create it if it doesn't exist) and add this line. Starfield only loads plugins listed in this file, and the `*` turns the plugin on:
   ```
   *Astroneer Reloaded.esm
   ```
3. Start the game normally.

## Adding to or removing from a save

- **Adding:** you can add it to a game in progress. Contracts appear on mission boards once it's installed.
- **Removing:** finish or abandon any open ship contract first, then save and remove the mod. Aria and her contracts disappear. Ships you bought from Aria or took stay yours; ships you handed in belong to the client.
- **Upgrading from codegangsta's Astroneer or Astroneer Reloaded 1.0.6 or earlier:** start a new game. Since 1.1.0 the plugin is light, so its record IDs changed.

## Logging

For a full log, add these lines to `Documents\My Games\Starfield\StarfieldCustom.ini` and restart the game:

```ini
[Papyrus]
bEnableLogging=1
bEnableTrace=1
bLoadDebugInformation=1
```

The log is `Documents\My Games\Starfield\Logs\Script\Papyrus.0.log`. Astroneer Reloaded's lines start with the script's name in lowercase, for example `[astroneer:parentquest <ParentQuest (FE01180D)>] ...`, or with `[astroneer]` (console helpers), so search for `astroneer` without matching case. The `Prices: contract reward R, buy price R, bribe B, look-away L` line shows the contract's prices, and `Ship contracts are mission type N` shows the mission board's index for ship contracts.

To see the same lines on screen while you play, set **Settings > Gameplay Options > Astroneer Reloaded > Show Debug Messages (PC only)** to ENABLE (the default is DISABLE). Frequent lines, such as menu events and per-objective updates, stay in the log only. Xbox and PlayStation can't show debug lines.

## Known issues

- Aria's answers in her questions menus (her colony life, why she chose a startup, how she feels about her work, the corporate road, hobbies, legacy, sacrifices and family) have no recording, as in the original, so they show as subtitles only. Her answer "Let me take a look." to "What do you think of this ship?" is silent too.
- Papyrus can't read a ship's value (`GetGoldValue` returns -1 for ships, and no other function exists), so every price comes from the contract's reward: buying costs the reward, the bribe half of it, looking the other way half the buy price, and the theft bounty is 5,000 credits plus the client's payment. The log's `Prices:` line shows them (see "Logging"). The registration fee at a ship technician still comes from the ship's real value.

## Common issues

There may be bugs or conflicts with other mods. Here are some common issues and ways to fix them:

### Reactor Class Requirement not working properly
If the reactor class is not being calculated properly, it is likely due to another mod that modifies the reactors in a certain way. Astroneer Reloaded uses a Native Papyrus function to get the reactor class keyword, and if it doesn't return the proper keyword it is likely due to a mod changing it.

To fix this issue, and still keep using all your mods, you can disable the reactor class requirement via the console command:

```
cgf "Astroneer.DisableReactorClass"
```

To enable it again, you can simply call:

```
cgf "Astroneer.EnableReactorClass"
```

### Aria isn't at the New Atlantis spaceport
Aria should always be at the New Atlantis spaceport, but if for some reason she isn't, you can try and force reset her location with the following command (since 1.2.5 she keeps the parts your Procurement research unlocked):

```
cgf "Astroneer.DebugResetAria"
```

### Hab Calculations not working properly
Any mods that add new habs or completely replace existing habs may cause problems with detecting the type of hab that it is. To fix this, there must be a patch for your mod and Astroneer Reloaded. Graf's Nova Galactic 1x1 habs are supported without a patch. Report problems with this version on the Astroneer Reloaded page, with a detailed list of the mods in use, not to the original author.


## Credits

Original mod: [Astroneer](https://github.com/codegangsta/Astroneer)

- codegangsta (Jeremy Saenz) - Game design, scripting, narrative crafting
- Elisabeth Saenz - Voice of Aria, narrative contributor
- Astroneer Reloaded update - taosecurity

## License

Astroneer Reloaded is licensed under [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/), like the original. The full text is in `LICENSE.md`. It is free and noncommercial: no paywalls, paid downloads or paid early access.

Astroneer Reloaded is an unofficial update. It is not affiliated with or endorsed by codegangsta or the original Astroneer team.
