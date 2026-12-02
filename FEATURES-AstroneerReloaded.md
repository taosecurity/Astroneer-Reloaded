# Astroneer Reloaded

Version: 1.2.8
Category: Ships
Also fits: Gameplay
Why: It's a ship-design career, because contracts, research and Aria are all about building ships.

## Short description

Become a freelance starship designer. Take ship contracts from the mission board, design Explorers, Fighters, Haulers, Luxury ships and Interceptors with Aria Collins of Atlas Astronautics, earn salvage for 25+ research projects, and meet your creations in space. This is an update of codegangsta's Astroneer for current Starfield.

## Full description

**Live your dream as a starship designer!** Astroneer Reloaded puts you in the shoes of a freelance ship designer. You're not just exploring the galaxy: you're shaping it, one ship at a time.

It's an update of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta for the current version of Starfield. It's a separate plugin (`Astroneer Reloaded.esm`), so don't install it alongside the original `Astroneer.esm`, and start it fresh rather than continue an Astroneer save.

### Features

- **Ship contracts:** the mission board offers a variety of contracts, each for a type of vessel (Explorers, Fighters, Haulers, Luxury ships and Interceptors) and each with its own requirements.
- **Meet Aria Collins:** Aria, your guide and collaborator from Atlas Astronautics, is a witty, hands-on ship designer who works with you on every project.
- **Progression:** contracts earn XP, Credits and Salvage. Use salvage on over 25 research projects for global upgrades and new ship parts. Aria sells ship parts to you at a 20% discount from the start.
- **Space encounters:** you can meet your creations out in space, as friendly traffic or as enemies. Fly with them, fight them, or try a little piracy.

### What's new in Reloaded

- The scripts build with the official Creation Kit compiler, and the plugin's data is fixed up for the current game.
- 29 more of the game's exterior habs count toward contracts, and Graf's Nova Galactic 1x1 habs count when that mod is installed (it isn't a master).
- While you build a contract ship, a message box in the ship builder lists every requirement (current value / target, [x] when met) after each change.
- The contract updates as soon as you close the ship builder, and "What do you think of this ship?" checks it right away.
- After Aria's introduction, a quest marker points to the mission board next to the New Atlantis landing pad until you accept a contract.
- A finished contract ship waits on its pad until you walk near it, then takes off a minute later, so you can watch it leave.
- Flying off in a finished contract ship is theft. The objective says so, boarding it shows a notice, and its pilot seat asks Leave or Take it. Taking it means a United Colonies bounty (5,000 credits, plus the reward if you already handed it in) and UC security ships. A stolen ship is unregistered: register it with a ship technician before you sell it.
- If you're short on time, you can bribe Aria for half the contract's credit reward, and she'll sign off the ship as it is; you get the salvage and XP, but the client pays no credits, and only the hand-in is left in her menu. Or you can buy the ship for the contract's reward, and it's registered to you. Or you can pay half of that to look the other way: the ship is yours at once, unregistered (a ship technician registers it), with no bounty and no UC security ships. A ship you pay for goes straight into your fleet, so the landing pad stays free for the next contract.
- Ship contracts keep working when another mod adds a mission board type before Astroneer's.
- Aria's quest marker stays on her while you design, the hand-in waits until the ship meets every requirement again if you break one, and her questions menus have a way back to the talk menu.
- Subtitles are fixed, and the unused `BlueprintShips-Starfield.esm` master is removed.

### Install

Install the download with Vortex or Mod Organizer 2 and enable `Astroneer Reloaded.esm`. It has two files: the plugin and `Astroneer Reloaded - Main.ba2` (scripts and Aria's voice).

### Adding to or removing from a save

- **Adding:** you can add it to a game in progress. Contracts appear on mission boards once it's installed.
- **Removing:** finish or abandon any open ship contract first, then save and remove it. Aria and her contracts disappear. Ships you bought from Aria or took stay yours; ships you handed in belong to the client.
- **Upgrading from codegangsta's Astroneer or Astroneer Reloaded 1.0.6 or earlier:** start a new game. Since 1.1.0 the plugin is light, so its record IDs changed.

### Common issues

- **Reactor class requirement wrong:** another mod probably changes reactors. Turn the requirement off with `cgf "Astroneer.DisableReactorClass"` (and back on with `cgf "Astroneer.EnableReactorClass"`).
- **Aria missing:** reset her with `cgf "Astroneer.DebugResetAria"`.
- **Habs not counted:** mods that add or replace habs need a patch. Please report problems on the Astroneer Reloaded page, not to the original author.

### Logging

For a full log, add these lines to `Documents\My Games\Starfield\StarfieldCustom.ini` and restart the game:

```ini
[Papyrus]
bEnableLogging=1
bEnableTrace=1
bLoadDebugInformation=1
```

The log is `Documents\My Games\Starfield\Logs\Script\Papyrus.0.log`. Astroneer Reloaded's lines start with the script's name in lowercase, such as `[astroneer:parentquest`, or with `[astroneer]` (console helpers), so search for `astroneer` without matching case.

To see the same lines on screen while you play, set **Settings > Gameplay Options > Astroneer Reloaded > Show Debug Messages (PC only)** to ENABLE (the default is DISABLE). Frequent lines, such as menu events and per-objective updates, stay in the log only. Xbox and PlayStation can't show debug lines.

### Known issues

- Aria's answers in her questions menus have no recording, as in the original, so they show as subtitles only. Her "Let me take a look." is silent too.
- Papyrus can't read a ship's value, so every price comes from the contract's reward. The fee at a ship technician to register a stolen or looked-away ship still comes from the ship's real value.

## Requirements

The mod needs only the base game (`Starfield.esm`). It doesn't need SFSE. Graf's Nova Galactic 1x1 habs are optional.

## Tested game version

It was tested on Starfield 1.16.244 (Steam). Versions up to 1.0.3 passed in game, and the 1.2.1 smoke test passed (2026-11-12). Versions 1.2.6 and 1.2.7 were tested in game on 2026-12-02, and their fixes are in 1.2.8, which hasn't been tested in game yet. TBD: fill in the 1.2.8 result after the in-game test.

## Source code

The source is at [github.com/taosecurity/Astroneer-Reloaded](https://github.com/taosecurity/Astroneer-Reloaded). TBD: the 1.1.0 to 1.2.8 changes are on branch `reloaded` and aren't pushed yet.

## License

The mod uses the [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/) license, like the original (`LICENSE-AstroneerReloaded.md` in the zip). It's free and noncommercial, so there are no paywalls, paid downloads or paid early access. Astroneer Reloaded is an unofficial update, not affiliated with or endorsed by codegangsta or the original Astroneer team.

## Credits and thank yous

- **codegangsta** (Jeremy Saenz) made the original [Astroneer](https://github.com/codegangsta/Astroneer), including its game design, scripting and narrative.
- **Elisabeth Saenz** is the voice of Aria and contributed to the narrative.
- **Graf** made Nova Galactic 1x1 habs, which are supported without a patch.
- The Mutagen team's **[Mutagen](https://github.com/Mutagen-Modding/Mutagen)** was used to fix up the plugin.
- **Bethesda Game Studios** made [Starfield](https://bethesda.net/en/game/starfield) and the [Creation Kit](https://store.steampowered.com/app/2722710/Starfield_Creation_Kit/), whose Papyrus compiler built the scripts.
- **[Claude](https://www.anthropic.com/claude)** (Anthropic's AI model, Claude Opus 5.5, in [Claude Code](https://claude.com/claude-code)) helped program and test the mod.
