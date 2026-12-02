# Astroneer Reloaded

Version: 1.3.0
Category: Ships
Also fits: Gameplay
Why: It's a ship-design career, because contracts, research and Aria are all about building ships.

## Short description

Become a freelance starship designer. Take ship contracts from the mission board, design Explorers, Fighters, Haulers, Luxury ships and Interceptors with Aria Collins of Atlas Astronautics, earn salvage that pays for ship research and new parts, and meet your creations in space. This is an update of codegangsta's Astroneer for current Starfield.

## Full description

**Live your dream as a starship designer!** Astroneer Reloaded puts you in the shoes of a freelance ship designer. You're not just exploring the galaxy. You're shaping it, one ship at a time!

Astroneer Reloaded is an update of the original [Astroneer](https://github.com/codegangsta/Astroneer) mod published by codegangsta. I'm Richard Bejtlich (taosecurity), and I was a fan of the original mod, but it hasn't been updated since December 10, 2023. Reloaded fixes the problems that kept it from working in today's game, and it adds new ways to finish, buy or steal a contract ship. The original's license, CC BY-NC 4.0, allows anyone to adapt and build on the mod for noncommercial use, as long as they credit the original and say what they changed, which this page does. I tried contacting codegangsta by various methods, but did not hear a response. This mod complies with his original license, so I am publishing it within the guidelines of his wishes.

It's a separate plugin (`AstroneerReloaded.esm`), so don't install it alongside the original `Astroneer.esm`, and start it fresh rather than continue an Astroneer save.

### Features

- **Ship contracts.** The mission board offers a variety of contracts, each for a type of vessel (Explorers, Fighters, Haulers, Luxury ships and Interceptors) and each with its own requirements.
- **Meet Aria Collins.** Aria, your guide and collaborator from Atlas Astronautics, is a witty, hands-on ship designer who works with you on every project.
- **Progression.** Contracts earn XP and credits. Aria hands you salvage when you hand in a contract ship. It comes in five kinds, one for each ship type, and the amount depends on the contract's class. Salvage has one purpose, which is to pay for Astroneer's 26 research projects at a Research Lab. Those projects raise your ships' cargo, jump distance, repair rate, turning while boosting and weapon accuracy, and they make ship parts from six manufacturers available in Aria's shop. Each research line uses one kind of salvage, so the contracts you take decide what you can research. Aria also sells ship parts to you at a 20% discount from the start. See "I need your help" below for the details.
- **Space encounters.** You can meet your creations out in space, as friendly traffic or as enemies. Fly with them, fight them, or try a little piracy.

### What didn't work in the original source, and how Reloaded fixes it

Reloaded starts from codegangsta's source code on GitHub, last updated on December 10, 2023. We checked every item below against both that source and his last release, version 0.0.3.

- **Aria could be placed twice.** Her setup ran twice when the quest started. Reloaded places her once. (A build from the final source code didn't place her at all, because the repository's plugin lacked a setting that the released plugin had. Reloaded fills it.)
- **Aria had no lip sync.** The original shipped no lip files. Reloaded generates them with the Creation Kit's own tools. If you use a mod that removes helmets on NPCs in breathable areas, you will see Aria's face and her lips will move.
- **Nobody else could build the scripts.** They used a community compiler and a build that ran on the author's own PC. Reloaded ports them to standard Papyrus, so they build with the Creation Kit's official compiler.
- **The plugin was missing data the current game expects.** It also needed a master file (`BlueprintShips-Starfield.esm`) that it never used. Reloaded fills the missing data and drops that master.
- **Many of the game's habs didn't count.** The hab lists missed 29 of the game's buildable exterior habs. Reloaded adds them.
- **The contract didn't update while you talked to Aria.** A ship you finished in the ship builder didn't count until you left the conversation. Reloaded checks it as soon as you close the builder.
- **A contract ship vanished after a trip to space.** It was gone from the landing pad when you came back. Reloaded shows it again when you return.
- **Abandoned contract ships stayed in your save forever.** Every contract also left nine permanent text records behind. Reloaded cleans both up.
- **Resetting Aria cost you research.** The ship parts your Procurement research had unlocked were gone from her shop. Reloaded keeps them.
- **Every ship contract counted as a Bounty mission.** The mission board counted them under the wrong type. Reloaded counts them as ship contracts, even when another mod adds its own mission type first.
- **You could hand in a ship that no longer met the contract.** The requirements were checked only until they were first met. Reloaded checks them after every change.
- **Aria's questions menus had no way back.** Reloaded adds a line that returns you to her talk menu.
- **One of Aria's lines was silent.** Her voice file had the wrong name. Reloaded fixes the name.
- **Text had mistakes.** A research description, mission board texts and subtitles had errors. Reloaded fixes them.
- **The mod carried unused leftovers.** It had 84 voice files the game never loaded, two talks that nothing could start, test records and unused scripts. Reloaded leaves them out.

### What Reloaded adds

- **It's a light plugin now, not a full master.** It doesn't use up one of the game's limited full plugin slots.
- **A requirements box in the ship builder.** While you build a contract ship, a message box lists every requirement (current value / target, with [x] when it's met) after each change.
- **Aria checks the ship when you ask.** "What do you think of this ship?" checks the contract right away.
- **Help getting started.** After Aria's introduction, a quest marker points to the mission board next to the New Atlantis landing pad until you accept a contract. Aria's marker stays on her while you design.
- **You can watch a finished ship leave.** A finished contract ship waits on its pad until you walk near it, then takes off a minute later. If you start the next contract first, it leaves at once to free the pad.
- **Stealing a contract ship.** Because the finished ship now waits on the pad, you can try to fly off in it, and that's theft. The objective says so, boarding it shows a notice, and its pilot seat asks Leave or Take it. Taking it means a United Colonies bounty (5,000 credits, plus the reward if you already handed it in) and UC security ships. A stolen ship is unregistered, so register it with a ship technician before you sell it.
- **Shortcuts with Aria.** If you're short on time, you can bribe Aria for half the contract's credit reward, and she'll sign off the ship as it is. You get the salvage and XP, but the client pays no credits, and only the hand-in is left in her menu. You can also buy the ship for the contract's reward, and it's registered to you. Or you can pay her half of that to look the other way. The ship is yours at once, unregistered (a ship technician, Aria included, registers it), with no bounty and no UC security ships. A ship you pay for goes straight into your fleet, so the landing pad stays free for the next contract.
- **Graf's Nova Galactic 1x1 habs.** The habs in this optional mod count toward contracts when it is installed. It isn't a master.
- **Show Debug Messages (PC only).** This is a new Gameplay Option that shows the mod's log lines on screen.
- **Research costs less than in the original's last release.** Five research lines have four levels each, costing 5, 7, 12 and 24 salvage, and five of the six Procurement projects cost 5 salvage, while Procurement: Trident costs 3. These are the costs in codegangsta's source code. His last release raised the first three levels to 10, 12 and 18 and the five 5-salvage Procurement projects to 10, and left Trident at 3. See "I need your help" below for details.

### I need your help

The original Astroneer shipped with a research system that players could unlock using the salvage parts Aria awards for completing contracts. However, I did not test this in game. While the cargo, grav drive, repair, and thruster projects appear sound, the targeting project seems doubtful. I need your help to test this part of the mod. If it does not work, particularly the targeting aspect, I will remove it in a future update.

The research projects are in the game's own research station (the Research Lab), in its ship research category. They cost salvage, which contracts pay. A contract pays salvage of its ship type. A class A contract pays 3, class B pays 5, class C pays 7 and class M pays 11.

There are five research lines with four levels each. Level 1 needs Starship Design rank 1, level 2 needs rank 2 and so on, and every level also needs the level before it. The levels cost 5, 7, 12 and 24 salvage. Each level replaces the one before it, so the bonus is +10%, +20%, +30% and then +50%, not added together.

- **Cargo Capacity.** This raises ship cargo capacity and is paid with Hauler salvage. It uses the same game effect as the Payloads skill, so it should work.
- **Grav Drive Tuning.** This raises grav jump distance and is paid with Explorer salvage. It uses the same game effect as the Astrodynamics skill, so it should work.
- **Repair Network.** This raises the repair rate of ship systems and is paid with Luxury salvage. It uses the same game effect as the Starship Engineering skill, so it should work.
- **Thruster Optimization.** This raises turn speed while boosting and is paid with Interceptor salvage. It uses the same game effect as the Piloting skill, so it should work.
- **Targeting Systems.** This raises ship weapon accuracy and is paid with Fighter salvage. It is the doubtful one. No ship skill in the game uses this effect, and the game never shows ship weapon accuracy, so there is no way to see whether it does anything.

There are also six Procurement projects, named "Procurement: Deimos", "Procurement: HopeTech", "Procurement: Nova Galactic", "Procurement: Stroud-Eklund", "Procurement: Taiyo" and "Procurement: Trident". Each one makes that manufacturer's ship parts available in Aria's shop, at her 20% discount. Each needs Negotiation rank 1 and rank 1 in one ship skill.

- **Procurement: Deimos.** This needs Targeting Control Systems rank 1 and costs 5 Fighter salvage.
- **Procurement: HopeTech.** This needs Payloads rank 1 and costs 5 Hauler salvage.
- **Procurement: Nova Galactic.** This needs Engine Systems rank 1 and costs 5 Explorer salvage.
- **Procurement: Stroud-Eklund.** This needs Starship Design rank 1 and costs 5 Luxury salvage.
- **Procurement: Taiyo.** This needs Piloting rank 1 and costs 5 Interceptor salvage.
- **Procurement: Trident.** This needs Ship Command rank 1 and costs 3 Explorer salvage.

One question is still open about the Procurement projects. It is whether the unlocked parts are still in Aria's shop after you save and reload. If they vanish, the console command `cgf "Astroneer.DebugResetAria"` brings Aria back with the parts of every finished Procurement project.

Here is how you can help.

- **Test cargo.** Finish Cargo Capacity 1 and check that the cargo value in the ship builder goes up.
- **Test the grav drive.** Finish Grav Drive Tuning 1 and check that your jump range goes up.
- **Test Procurement.** Finish a Procurement project and check Aria's shop. Then save, reload and check her shop again.
- **Watch targeting.** If you finish a Targeting Systems level, report anything you notice in ship combat.
- **Send your results.** Post them on the Astroneer Reloaded page, with your Papyrus log if you can (see "Logging" below). Each finished project adds an `OnPlayerCompleteResearch` line to the log.

### Install

Install the download with Vortex or Mod Organizer 2 and enable `AstroneerReloaded.esm`. It has two files: the plugin and `AstroneerReloaded - Main.ba2` (scripts and Aria's voice).

### Adding to or removing from a save

- **Adding.** You can add it to a game in progress. Contracts appear on mission boards once it's installed.
- **Removing.** Finish or abandon any open ship contract first, then save and remove it. Aria and her contracts disappear. Ships you bought from Aria or took stay yours, and ships you handed in belong to the client.
- **Coming from codegangsta's Astroneer.** Start a new game. Reloaded is a different plugin with different record IDs, so it can't take over an Astroneer save.

### Common issues

- **Reactor class requirement wrong.** Another mod probably changes reactors. Turn the requirement off with `cgf "Astroneer.DisableReactorClass"` (and back on with `cgf "Astroneer.EnableReactorClass"`).
- **Aria missing.** Reset her with `cgf "Astroneer.DebugResetAria"`. She keeps the parts your research unlocked.
- **Habs not counted.** Mods that add or replace habs need a patch. Please report problems on the Astroneer Reloaded page, not to the original author.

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

- **Some of Aria's answers are silent.** Her answers in her questions menus have no recording, as in the original, so they show as subtitles only. Her "Let me take a look." is silent too.
- **Prices come from the contract's reward.** Papyrus can't read a ship's value, so every price comes from the contract's reward. The fee at a ship technician to register a stolen or looked-away ship still comes from the ship's real value.

### Built with Public Modding Tools

Richard built this mod using his Public Modding Tools. Learn more about them at [taosecurity.github.io/starfield-pmt-guide](https://taosecurity.github.io/starfield-pmt-guide/), and see his other Starfield modding resources at [taosecurity.github.io](https://taosecurity.github.io/).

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

- **The original mod.** Jeremy Saenz (codegangsta) made the original [Astroneer](https://github.com/codegangsta/Astroneer), including its game design, scripting and narrative.
- **Aria's voice.** Elisabeth Saenz is the voice of Aria and contributed to the narrative.
- **Nova Galactic habs.** Graf made Nova Galactic 1x1 habs, which are supported without a patch.
- **Mutagen.** The Mutagen team's [Mutagen](https://github.com/Mutagen-Modding/Mutagen) was used to fix up the plugin.
- **Starfield and the Creation Kit.** Bethesda Game Studios made [Starfield](https://bethesda.net/en/game/starfield) and the [Creation Kit](https://store.steampowered.com/app/2722710/Starfield_Creation_Kit/), whose Papyrus compiler built the scripts.
- **Claude.** [Claude](https://www.anthropic.com/claude) (Anthropic's AI model, Claude Opus 5.5, in [Claude Code](https://claude.com/claude-code)) helped program and test the mod.
