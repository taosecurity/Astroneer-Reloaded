### Astroneer Reloaded: Become a Starship Designer

**Live your dream as a starship designer!**

**Astroneer Reloaded** is an update of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta for the current version of Starfield. The scripts build with the official Creation Kit compiler, the plugin's data is fixed up without the Creation Kit (see `tools/esm-fixup`), and more of the game's habs count toward contracts. It is a separate plugin (`Astroneer Reloaded.esm`), so don't install it alongside the original `Astroneer.esm`, and expect to start it fresh rather than continue an Astroneer save.

Welcome to **Astroneer Reloaded**, a mod for Starfield that puts you in the shoes of a freelance ship designer. With this mod, you're not just exploring the galaxy – you're shaping it, one ship at a time.

**Features:**

- **Ship Contracts Galore**: Dive into a variety of contracts from the mission board, each tailored to a specific type of vessel - Explorers, Fighters, Haulers, Luxury ships, and Interceptors. Whether it's maximizing firepower for a Fighter or ensuring the opulence of a Luxury cruiser, each contract comes with its unique challenges and requirements.

- **Meet Aria Collins**: Your guide and collaborator in the shipbuilding world. Aria, from Atlas Astronautics, is a witty, hands-on ship designer who will work with you on every project. She's more at home with a wrench in hand than behind a desk – a true gearhead who brings personality and expertise to your journey.

- **Progression System**: Your work pays off! Completing contracts earns you XP, Credits, and Salvage resources. Use salvage to complete over 25 new research projects for global upgrades, new ship parts, or discounts through Aria.

- **Space Encounters**: Ever wondered what happens to your ships after they leave the dock? In Astroneer Reloaded, you'll encounter your creations out in the vastness of space. Hail them, steal them, or engage in a little space piracy – the choice is yours!

**Ready to take the helm of your shipbuilding career?** Download Astroneer Reloaded now and start forging the future of space travel in Starfield!

## Changes from the original

Astroneer Reloaded is a modified version of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta. The changes are:

- The plugin is renamed to `Astroneer Reloaded.esm`, and scripts look up its records under that name.
- Since 1.1.0 it's a **light plugin** (no load-order slot). `tools/esm-fixup` moved the 677 records outside 0x800-0xFFF to free IDs and keeps the map in `records/light-formids.tsv`, so the IDs stay the same if the plugin is regenerated. A save that had 1.0.6 or the original can't switch to it; adding it to a save that never had Astroneer is fine.
- The scripts are ported from Caprica to standard Papyrus so they build with the official Creation Kit compiler (ForEach loops rewritten as While loops, plus `Trace` and `RegisterForRemoteEvent` fixes, and mission packs loaded directly).
- The plugin's data is fixed up for the current game with `tools/esm-fixup`, which fills fields the Creation Kit expects (dialogue topic subtypes, keyword defaults, quest alias counts, response data) and removes one stale property. Since 1.1.1 it also removes two upstream scenes that could never run (`RefScene`, a template for the xEdit generator, and an unnamed test scene).
- 29 more of the game's exterior habs count toward contracts (see `docs/hab_types.md`).
- Habs from Graf's Nova Galactic 1x1 habs (`GrafsHabs-Nova1x1.esm`) count toward contracts when that mod is installed. It isn't a master; its habs are added to the hab lists at runtime.
- The contract updates as soon as you close the ship builder, so you can hand the ship to Aria without leaving the conversation first.
- A finished contract ship waits on its landing pad until you walk within 50 m of it, then takes off 60 seconds later (or after 5 minutes if you never go to it), so you can watch it leave. While you're aboard it, it waits; it takes off 60 seconds after you leave.
- A finished contract ship isn't yours to fly. Once it meets every requirement, the objective reads "Hand the ship to Aria. Flying off in it is theft." Until it takes off after the hand-in, boarding it or using its pilot seat asks **Leave** or **Take it**. Leave puts you back beside the mission board (or keeps you standing, at the seat). Take it makes the ship yours, unregistered like any stolen ship, and gives you a 5,000 credit United Colonies bounty. Two UC security ships come after you the first time you reach space in it, and taking it before the hand-in fails the contract (since 1.2.2).
- You can bribe Aria (since 1.2.3). While you're building a contract ship, and only if you carry the price, her menu offers "[Bribe: N credits] Let's call this one finished, Aria." The price is half the contract's credit reward. She answers "You got it!", the credits are taken, and the ship counts as meeting every requirement, so you can hand it in. You still get the contract's full credits and salvage.
- You can buy the contract ship from Aria (since 1.2.4). Until you hand it in, and only if you carry the price, her menu offers "[Buy the ship: N credits] I'd like to keep this one, Aria." The price is the contract's full credit reward. She answers "Absolutely!", the contract ends with no reward and no failure, and the ship is yours, unregistered (a ship technician can register it). There's no bounty and no theft warning.
- For testing, the console command `cgf "Astroneer.DebugHackContract"` makes the current contract ship meet every requirement as it is (after Aria has started the design). Hand it in to Aria as usual.
- After Aria's introduction, a message explains how contracts start. Since 1.2.2 the contract quest is offered only after you close it, and a quest, *[Atlas] Ship Contracts*, marks the mission board straight ahead of the New Atlantis spaceport landing pad until you accept a contract (then the contract's own "Speak with Aria Collins" takes over). The marker comes back when you ask Aria for different contracts or abandon one.
- While you build a contract ship, a message box inside the ship builder lists all the contract's requirements (current value / target, [x] when met) after every change that alters the list. After you leave the builder, the quest objectives and a "Contract requirements met: N of M" line show them again.
- "What do you think of this ship?" in Aria's menu checks the contract ship right away; if it's done, the hand-in line is there when her menu comes back.
- Your line after taking a contract is now "I just picked up a mission board contract."
- Subtitle fixes in Aria's introduction ("I'm Aria. I'll be your design lead…", "help us with some research projects").
- The unused `BlueprintShips-Starfield.esm` master is removed; `Starfield.esm` is the only master.
- Script log lines go to the Papyrus log and start with the script's name, for example `[Astroneer:ParentQuest ...]` (enable Papyrus logging in `StarfieldCustom.ini`). Since 1.2.0, **Settings > Gameplay Options > Astroneer Reloaded > Show Debug Messages** (off by default) also shows them on screen; frequent lines (menu events, timers, per-objective updates) stay in the log only.
- Three scripts the plugin never used are no longer shipped (`DebugScene`, `DebugPerk` and `Intercom`; their source is still on branch `main`).
- Scripts and Aria's voice ship in one archive, `Astroneer Reloaded - Main.ba2`.
- The original's Makefile (a remote build over SSH with Caprica) is replaced by `build.sh`, which runs [sf-mod-build](https://github.com/taosecurity/sf-mod-build).

## Building from source

With the Starfield Creation Kit installed from Steam and [sf-mod-build](https://github.com/taosecurity/sf-mod-build) 0.4.0 or later, run `./build.sh` in Git Bash. It compiles `src\` with the Creation Kit's Papyrus compiler, packs the scripts and voice files with Archive2, and writes the release zip to `out\` (the project file is `sfmod.json`). If sf-mod-build isn't on your PATH, set `SF_MOD_BUILD` to its program. If Starfield isn't in the default Steam folder, set `GAME_DIR` to the Starfield folder.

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


## Common issues

There may be bugs or conflicts with other mods. Here are some common issues and ways to fix them:

### Reactor Class Requirement not working properly
If the reactor class is not being calculated properly, it is likely due to another mod that modifies the reactors in a certain way. Astroneer Reloaded uses a Native Papyrus function to get the reactor class keyword, and if it doesn't return the proper keyword it is likey due to a mod changing it.

To fix this issue, and still keep using all your mods, you can disable the reactor class requirement via the console command:

```
cgf "Astroneer.DisableReactorClass"
```

To enable it again, you can simply call:

```
cgf "Astroneer.EnableReactorClass"
```

### Aria not spawned/spawning in my ship.
Aria should always be in New Atlantis, but if for some reason she isn't, you can try and force reset here location with the following command:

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
