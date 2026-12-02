# Astroneer Reloaded

Version: 1.3.0
Category: Ships
Also fits: Gameplay
Why: It's a ship-design career, because contracts, research and Aria are all about building ships.

## Short description

Become a freelance starship designer. Take ship contracts from the mission board, design Explorers, Fighters, Haulers, Luxury ships and Interceptors with Aria Collins of Atlas Astronautics, earn salvage for 25+ research projects, and meet your creations in space. This is an update of codegangsta's Astroneer for current Starfield.

## Full description

**Live your dream as a starship designer!** Astroneer Reloaded puts you in the shoes of a freelance ship designer. You're not just exploring the galaxy. You're shaping it, one ship at a time!

It's an update of [Astroneer](https://github.com/codegangsta/Astroneer) by codegangsta for the current version of Starfield. I'm Richard Bejtlich (taosecurity), and I was a fan of the original mod, but it hasn't been updated since December 10, 2023. Reloaded fixes the problems that kept it from working in today's game, and it adds new ways to finish, buy or steal a contract ship. The original's license, CC BY-NC 4.0, allows anyone to adapt and build on the mod for noncommercial use, as long as they credit the original and say what they changed, which this page does.

It's a separate plugin (`AstroneerReloaded.esm`), so don't install it alongside the original `Astroneer.esm`, and start it fresh rather than continue an Astroneer save.

### Features

- **Ship contracts:** The mission board offers a variety of contracts, each for a type of vessel (Explorers, Fighters, Haulers, Luxury ships and Interceptors) and each with its own requirements.
- **Meet Aria Collins:** Aria, your guide and collaborator from Atlas Astronautics, is a witty, hands-on ship designer who works with you on every project.
- **Progression:** Contracts earn XP, credits and salvage. You can spend salvage on over 25 research projects for global upgrades and new ship parts, and Aria sells ship parts to you at a 20% discount from the start.
- **Space encounters:** You can meet your creations out in space, as friendly traffic or as enemies. Fly with them, fight them, or try a little piracy.

### What didn't work in the original source, and how Reloaded fixes it

Reloaded starts from codegangsta's source code on GitHub, last updated on December 10, 2023. We checked every item below against both that source and his last release, version 0.0.3.

- **Aria could be placed twice,** because her setup ran twice when the quest started. Reloaded places her once. (A build from the final source code didn't place her at all, because the repository's plugin lacked a setting that the released plugin had. Reloaded fills it.)
- **Aria had no lip sync,** because the original shipped no lip files. Reloaded generates them with the Creation Kit's own tools.
- **Nobody else could build the scripts,** because they used a community compiler and a build that ran on the author's own PC. Reloaded ports them to standard Papyrus, so they build with the Creation Kit's official compiler.
- **The plugin was missing data the current game expects,** and it needed a master file (`BlueprintShips-Starfield.esm`) that it never used. Reloaded fills the missing data and drops that master.
- **29 of the game's buildable exterior habs didn't count** toward contracts. Reloaded adds them.
- **The contract didn't update while you talked to Aria,** so a ship you finished in the ship builder didn't count until you left the conversation. Reloaded checks it as soon as you close the builder.
- **A contract ship vanished from the landing pad after a trip to space.** Reloaded shows it again when you return.
- **Abandoned contract ships stayed in your save forever,** and every contract left nine permanent text records behind. Reloaded cleans both up.
- **Resetting Aria lost the ship parts your Procurement research had unlocked.** Reloaded keeps them.
- **Every ship contract counted as a Bounty mission** on the mission board. Reloaded counts them as ship contracts, even when another mod adds its own mission type first.
- **You could hand in a ship that no longer met the contract,** because the requirements were checked only until they were first met. Reloaded checks them after every change.
- **Aria's questions menus had no way back** to her talk menu. Reloaded adds one.
- **One of Aria's lines was silent** because its voice file had the wrong name. Reloaded fixes the name.
- **Text had mistakes** in a research description, mission board texts and subtitles. Reloaded fixes them.
- **The mod carried unused leftovers:** 84 voice files the game never loaded, two talks that nothing could start, test records and unused scripts. Reloaded leaves them out.

### What Reloaded adds

- It's a **light plugin** now, not a full master. It doesn't use up one of the game's limited full plugin slots.
- While you build a contract ship, a **message box in the ship builder** lists every requirement (current value / target, with [x] when it's met) after each change.
- **"What do you think of this ship?"** checks the contract right away.
- After Aria's introduction, a **quest marker** points to the mission board next to the New Atlantis landing pad until you accept a contract, and Aria's marker stays on her while you design.
- A finished contract ship **waits on its pad** until you walk near it, then takes off a minute later, so you can watch it leave. If you start the next contract first, it leaves at once to free the pad.
- **Theft:** Because the finished ship now waits on the pad, you can try to fly off in it, and that's theft. The objective says so, boarding it shows a notice, and its pilot seat asks Leave or Take it. Taking it means a United Colonies bounty (5,000 credits, plus the reward if you already handed it in) and UC security ships. A stolen ship is unregistered, so register it with a ship technician before you sell it.
- **Shortcuts with Aria:** If you're short on time, you can bribe Aria for half the contract's credit reward, and she'll sign off the ship as it is. You get the salvage and XP, but the client pays no credits, and only the hand-in is left in her menu. You can also buy the ship for the contract's reward, and it's registered to you. Or you can pay her half of that to look the other way: the ship is yours at once, unregistered (a ship technician, Aria included, registers it), with no bounty and no UC security ships. A ship you pay for goes straight into your fleet, so the landing pad stays free for the next contract.
- **Graf's Nova Galactic 1x1 habs.** The habs in this optional mod count toward contracts when it is installed. It isn't a master.
- **Show Debug Messages (PC only).** This is a new Gameplay Option that shows the mod's log lines on screen.
- **Research costs follow codegangsta's source code** (5, 7 and 12 salvage per tier, and 5 for Supply Chain), which is less than his last release charged (10, 12 and 18, and 10).

### Install

Install the download with Vortex or Mod Organizer 2 and enable `AstroneerReloaded.esm`. It has two files: the plugin and `AstroneerReloaded - Main.ba2` (scripts and Aria's voice).

### Adding to or removing from a save

- **Adding:** You can add it to a game in progress. Contracts appear on mission boards once it's installed.
- **Removing:** Finish or abandon any open ship contract first, then save and remove it. Aria and her contracts disappear. Ships you bought from Aria or took stay yours, and ships you handed in belong to the client.
- **Coming from codegangsta's Astroneer:** Start a new game. Reloaded is a different plugin with different record IDs, so it can't take over an Astroneer save.

### Common issues

- **Reactor class requirement wrong:** Another mod probably changes reactors. Turn the requirement off with `cgf "Astroneer.DisableReactorClass"` (and back on with `cgf "Astroneer.EnableReactorClass"`).
- **Aria missing:** Reset her with `cgf "Astroneer.DebugResetAria"`. She keeps the parts your research unlocked.
- **Habs not counted:** Mods that add or replace habs need a patch. Please report problems on the Astroneer Reloaded page, not to the original author.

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

It was tested on Starfield 1.16.244 (Steam), with a new character, on 2026-12-02.

## Source code

The source is at [github.com/taosecurity/Astroneer-Reloaded](https://github.com/taosecurity/Astroneer-Reloaded). Its README describes each fix and addition in more detail.

## License

codegangsta released Astroneer under the [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/) license. It lets anyone share the mod and adapt it (remix, transform and build upon it) for any noncommercial purpose, as long as they credit the original author, link to the license and say what was changed. Astroneer Reloaded does all three: the credits are below, the license is linked here, and the changes are listed above.

Astroneer Reloaded uses the same license (`LICENSE-AstroneerReloaded.md` in the zip). It's free and noncommercial, so there are no paywalls, paid downloads or paid early access. Astroneer Reloaded is an unofficial update, not affiliated with or endorsed by codegangsta or the original Astroneer team.

## Credits and thank yous

- **codegangsta** (Jeremy Saenz) made the original [Astroneer](https://github.com/codegangsta/Astroneer), including its game design, scripting and narrative.
- **Elisabeth Saenz** is the voice of Aria and contributed to the narrative.
- **Graf** made Nova Galactic 1x1 habs, which are supported without a patch.
- The Mutagen team's **[Mutagen](https://github.com/Mutagen-Modding/Mutagen)** was used to fix up the plugin.
- **Bethesda Game Studios** made [Starfield](https://bethesda.net/en/game/starfield) and the [Creation Kit](https://store.steampowered.com/app/2722710/Starfield_Creation_Kit/), whose Papyrus compiler built the scripts.
- **[Claude](https://www.anthropic.com/claude)** (Anthropic's AI model, Claude Opus 5.5, in [Claude Code](https://claude.com/claude-code)) helped program and test the mod.
