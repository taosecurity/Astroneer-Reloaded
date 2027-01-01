# Astroneer Reloaded

Version: 1.3.5
Category: Ships
Also fits: Gameplay
Why: It's a ship-design career, because contracts, research and Aria are all about building ships.

## Short description

Become a freelance starship designer! Take ship contracts from Aria, design them and/or steal them, earn salvage for research, and meet your creations in space.

## Introduction

**Live your dream as a starship designer!** Welcome to **Astroneer Reloaded**, a mod for Starfield that puts you in the shoes of a freelance ship designer. With this mod, you're not just exploring the galaxy. You're shaping it, one ship at a time!

**Astroneer Reloaded** is an update of the original [Astroneer](https://github.com/codegangsta/Astroneer) mod published by codegangsta. I'm Richard Bejtlich (taosecurity), and I was a fan of the original mod. The original mod hasn't been updated since 2023-12-10. Reloaded fixes the problems that kept the original from working in today's game, and it adds new ways to finish, buy, or steal a contract ship. On 2026-12-09, codegangsta gave his public permission to publish Astroneer Reloaded on Nexus Mods and Bethesda Creations as a free mod (see "License and permissions" below).

It's a separate plugin (`AstroneerReloaded.esm`), so don't install it alongside the original `Astroneer.esm`. Start it fresh rather than continue an Astroneer save.

## Features

These are the things you can do as a starship designer.

- **Where to begin.** Contracts appear on mission boards once the mod is installed. After Aria's introduction, the *Atlas Ship Contracts* quest marks the mission board straight ahead of the New Atlantis landing pad.
- **Ship contracts.** The mission board offers a variety of contracts, each tailored to a specific type of vessel (Explorers, Fighters, Haulers, Luxury ships, and Interceptors). Whether it's maximizing firepower for a Fighter or ensuring the opulence of a Luxury cruiser, each contract comes with its own challenges and requirements.
- **Meet Aria Collins.** Aria, from Atlas Astronautics, is your guide and collaborator in the shipbuilding world. She's a witty, hands-on ship designer who works with you on every project. She's more at home with a wrench in hand than behind a desk, and she brings personality and expertise to your journey.
- **Progression.** Your work pays off. Completing contracts earns you XP and credits. Aria hands you salvage when you hand in a contract ship. It comes in five kinds, one for each ship type, and the amount depends on the contract's class. Salvage has one purpose, which is to pay for Astroneer's 25 research projects at a Research Lab. Those projects raise your ships' cargo, jump distance, repair rate, turning while boosting, and weapon accuracy, and they make ship parts from five manufacturers available in Aria's shop. Each research line uses one kind of salvage, so the contracts you take decide what you can research. Aria also sells ship parts to you at a 20% discount from the start. See "I need your help" below for the details.
- **Space encounters.** Your ships don't disappear after they leave the dock. You'll meet your creations out in space, as friendly traffic or as enemies. Fly with them, fight them, or try a little space piracy. The choice is yours!
- **The requirements stay on screen while you build.** When you open the ship builder with one of Aria's "[Ship Builder]" choices, a list at the top of the screen shows every requirement (current value / target, with an x once it is met). It stays until you leave the builder. The numbers change when you exit the editor and accept your changes, as the list's top line says, because the game doesn't report a change before that.
- **A requirements box after each accepted change.** When an accepted change alters the list, a message box shows it with the new numbers. After you leave the builder, the quest objectives and a "Contract requirements met: N of M" line show them again. The list, the box and the line also show on Xbox and PlayStation. They use whole numbers, and a value that falls short never shows as the target.
- **Aria checks the ship when you ask.** "What do you think of this ship?" in her menu checks the contract ship right away. If it's done, the hand-in line is there when her menu comes back.
- **Help getting started.** After Aria's introduction, a message explains how contracts start. The *Atlas Ship Contracts* marker on the mission board stays until you accept a contract. The contract's own "Speak with Aria Collins" then takes over. The marker comes back when you ask Aria for different contracts or abandon one. Aria's quest marker stays on her while you design the ship.
- **You can watch a finished ship leave.** A finished contract ship waits on its landing pad until you walk within 50 meters of it, then takes off 60 seconds later (or after 5 minutes if you never go to it). While you're aboard, it waits. It takes off 60 seconds after you leave. If you start the next contract's design before it leaves, it takes off at once. That way the new ship has the pad to itself.
- **Stealing a contract ship.** In the original, the pilot seat stayed blocked until the hand-in, and the ship flew off at once afterward. In Reloaded the finished ship waits on the pad (see above), so taking it is now a choice with consequences. Once a contract ship meets every requirement, the objective reads "Hand the ship to Aria. Flying off in it is theft." Until the ship takes off after the hand-in, boarding it shows a notice that taking its pilot seat is theft. Using the pilot seat asks **Leave** or **Take it**. Leave keeps you where you are. Take it makes the ship yours and puts a United Colonies bounty on you. Like any stolen ship, it is unregistered. A ship technician can register it, and then you can sell it. The bounty is 5,000 credits, plus the credits the client paid you for the ship if you already handed it in. A bribed contract pays no credits, so a bribe adds nothing to the bounty. Two UC security ships come after you the first time you reach space in it. Taking it before the hand-in fails the contract.
- **Bribing Aria.** If you have enough credits while building a contract ship, her menu offers a "Bribe: N credits" choice. You can say "Let's call this one finished, Aria." The price is half the contract's credit reward. She answers "You got it!" and the credits are spent. The ship counts as meeting every requirement, so you can hand it in at once. A bribed contract pays its salvage and XP but no credits, and Aria's closing lines don't mention a payment. After a bribe, her menu offers only the hand-in, "I'd like to modify my ships.", and her questions.
- **Buying the contract ship.** Until you hand the ship in, her menu offers a "Buy the ship: N credits" choice. It appears only if you have the credits needed. The player's line becomes "I'd like to keep this one, Aria." The price is the contract's credit reward. She answers "Absolutely!" and the contract ends with no reward and no failure. The ship becomes yours and is registered, and you can sell it at once if you want. There's no bounty and no theft warning.
- **Paying Aria to look the other way.** From the design stage until the hand-in her menu offers a "Look the other way: N credits" choice, but only if you again have the necessary credits. You will be able to say "I'm taking this one, Aria. You never saw me." The price is half the buy price. She answers "Of course!", and the ship becomes yours at once. It is unregistered, but there is no bounty and no UC security ship response. The contract closes quietly, like a purchase. A ship technician (like Aria) has to register the ship before you can modify or sell it.
- **A ship you pay for goes into your fleet.** A bought or looked-away ship leaves the landing pad at once, so the next contract's ship has room to land. Pick it with Aria's "I'd like to modify my ships." or at any ship technician. A bribed contract can't be bought, and Aria won't look the other way after a bribe.
- **Graf's Nova Galactic 1x1 habs.** The habs in this optional mod count toward contracts when it is installed. It isn't a master. Its habs are added to the hab lists while you play.
- **A test helper.** The console command `cgf "Astroneer.DebugHackContract"` makes the current contract ship meet every requirement as it is, after Aria has started the design. Hand it in to Aria as usual.

**Ready to take the helm of your shipbuilding career?** Download Astroneer Reloaded and start forging the future of space travel in Starfield!

## Settings

Astroneer Reloaded has one setting, in Settings > Gameplay Options > Astroneer Reloaded.

- **Show Debug Messages (PC only).** This Gameplay Option shows the mod's log lines on screen as well (see "Logging" below). It is Disable by default.

## Fixes

Reloaded starts from codegangsta's source code on GitHub, which was last updated on 2023-12-10 for an early version of Starfield. We checked every item below against both that source and his last release, which he uploaded the same evening. The release's scripts match the final source.

- **The final source code didn't place Aria.** The last change in codegangsta's source made the script place Aria's wall at a new location setting. The released plugin had that setting filled, so players saw Aria. The plugin in the GitHub repository predates the change, so a build from the source had no Aria. Reloaded fills the setting with a persistent landing marker at the spaceport.
- **Aria could appear twice.** Her setup ran twice when the quest started, and each run placed its own Aria and her wall. Reloaded lets only one run place her.
- **Aria had no lip sync.** The original shipped no lip files. Reloaded generates them with the Creation Kit's own tools from the plugin's text, so her lips move with her recorded lines. If you use a mod that removes helmets on NPCs in breathable areas, you will see Aria's face and her lips will move.
- **Nobody else could build the scripts.** The scripts used Caprica, a community Papyrus compiler, and the original's Makefile built them over SSH on the author's own PC. Reloaded ports them to standard Papyrus, so they build with the Creation Kit's official compiler. The `build.sh` script builds the whole release.
- **The plugin was missing data the current game expects.** Dialogue topic types, keyword defaults, quest alias counts, and response data were empty, and one script setting pointed at a record that no longer exists. Reloaded's build tool (`tools/esm-fixup`) fills those fields and removes the leftover setting.
- **The plugin needed a file it never used.** It listed `BlueprintShips-Starfield.esm` as a master although nothing used it. Reloaded removes that master, so `Starfield.esm` is the only one.
- **Many of the game's habs didn't count.** The hab lists missed 29 of the game's buildable exterior habs, so ships built with them could fail a hab requirement. Reloaded adds them (see `docs/hab_types.md` in the source repository).
- **The contract didn't update while you talked to Aria.** The game sometimes reports a ship change only after the conversation ends, so a ship you finished in the ship builder might not count until you left Aria and came back. Reloaded checks the contract as soon as you close the ship builder.
- **A contract ship vanished after a trip to space.** The ship was hidden while you were in space and was never shown again, so it was gone from the landing pad when you came back. Reloaded shows it again when you return to the spaceport.
- **Contracts left clutter in your save.** Every new contract left nine permanent text records behind. Reloaded lets the game delete them when they're no longer used.
- **Resetting Aria cost you research.** After `cgf "Astroneer.DebugResetAria"`, the ship parts that your Procurement research had unlocked were gone from her shop. Reloaded gives them back to the new Aria.
- **Every ship contract counted as a Bounty mission.** The mission board counted finished ship contracts under the wrong mission type. Reloaded counts them as ship contracts, and it still does so when another mod adds its own mission type to the board first.
- **You could hand in a ship that no longer met the contract.** The requirements were checked only until they were first met. Reloaded checks them again after every change. If you break one, you have to fix it before Aria takes the ship. You can also ask her to switch contracts.
- **The five research upgrades did nothing.** You could pay the salvage and finish Cargo Capacity, Grav Drive Tuning, Repair Network, Thruster Optimization, or Targeting Systems, but the game skipped their bonuses because of one wrong number in each bonus's record. The original has this bug, and Reloaded had it up to version 1.3.3. Since 1.3.4 each bonus has the number that the game's own perks use. Krawphish37's notes on the game's plugin files helped find it.
- **Space encounters never began in a new game.** If the mod was installed when you started your character, you never met your finished ships in space, and no UC security ships came after you when you stole one. The part of the mod that does this needs your ship, and a new game does not have one yet. The original has this bug, and Reloaded had it up to version 1.3.4. It now starts in every game, including your current one.
- **A finished ship could be in two places.** A ship that still waited on the pad could also be picked to meet you in space. Reloaded sends out only the ships that have taken off.
- **A ship could leave while you were aboard.** If you docked with one of your finished ships in space, the mod could send it away by grav jump to make room for the next one. Reloaded leaves a ship alone while yours is docked with it.
- **A ship you took in space could be removed.** The mod still treated a ship that you boarded and kept as its own traffic. Reloaded leaves it to you.
- **Weapon power counted only one kind of weapon.** If you fitted two different weapons of the type that a contract asked for, only the first one counted. A weapon power of 7 could show as 6. Reloaded adds them all and rounds the result.
- **Rejecting a contract left the board empty.** When you rejected a ship contract in the Missions menu, the board had no new one until it refreshed. A new one is there at once now, as it is when you give up a contract with Aria.
- **The theft warning could be missing.** It did not appear when a change in the ship builder gave the ship a new pilot seat. Only Reloaded has this warning, and it had this fault up to version 1.3.4. It now watches the new seat too.
- **You could pay during a hand-in.** In the second after you handed a ship in, you could still buy it or pay Aria to look the other way. Only Reloaded has these choices, and it had this fault up to version 1.3.4. It no longer allows that.
- **Three research projects showed the wrong picture.** Targeting Systems 1 to 3 showed the picture of level 4.
- **Procurement: Trident unlocked nothing.** Trident has no ship parts of its own in Starfield. No ship part is sold under the two Trident vendor keywords that the project gave Aria, so finishing it never made a part available. Reloaded removes the project, and a Nexus player's question about what the Trident parts look like is how we found this.
- **Aria's questions menus had no way back.** Reloaded adds "Let's talk about something else.", which returns you to her talk menu.
- **One of Aria's lines was silent.** Her Explorer hand-in line "Love it! It's like a toolbox of space wonders." pointed at a voice file that didn't exist, although its recording was in the archive under another number. Reloaded gives the recording the right name.
- **Text had mistakes.** Thruster Optimization didn't say its turn bonus works only while boosting, a research preview item had no model, and the mission board texts, Aria's introduction subtitles, and some of her lines had wrong dashes, commas, and words. Reloaded fixes them.
- **The mod carried unused leftovers.** It had 84 voice files that the game never loaded, two talks about Aria's sister that nothing could start (and that have no recordings), a test topic, a template scene, a test scene that could never run, thirteen unused messages, and three scripts that the plugin never used. Reloaded leaves them out. Their source is still in the repository's history.
- **It's a light plugin now, not a full master.** It doesn't use up one of the game's limited full plugin slots. The map from old to new record IDs is kept in `records/light-formids.tsv` in the source repository, so the IDs stay the same whenever the plugin is rebuilt.
- **Dialogue.** Your line after taking a contract is now "I just picked up a mission board contract."
- **One archive.** Scripts and Aria's voice ship in one archive, `AstroneerReloaded - Main.ba2`.
- **Research costs less than in the original's last release.** Five research lines (cargo, grav drive, repair, thrusters, and weapons) have four levels each, costing 5, 7, 12, and 24 salvage. Each line uses salvage from one ship type, such as Fighter salvage for weapons. All five Procurement projects cost 5 salvage. These are the costs in codegangsta's source code. His last release raised the first three levels to 10, 12, and 18 and raised the 5-salvage Procurement projects to 10. Reloaded keeps the lower costs. Each level of a research line needs the matching Starship Design rank (level 1 needs rank 1, up to level 4 needing rank 4) and the level before it, and each Procurement project needs Negotiation rank 1 plus rank 1 in one ship skill. I did not test the research in game, so please see "I need your help" below to learn how you can help test it.

## Tested game version, potential issues, and help needed

It was tested on Starfield 1.16.244 (Steam), with a new character.

### I need your help

The original Astroneer shipped with a research system that players could unlock using the salvage parts Aria awards for completing contracts. Its five upgrade lines did nothing, in the original and in Reloaded up to version 1.3.3. Version 1.3.4 fixes the cause, but I have not tested the fix in game, so I need your help to test it. Research you already finished shouldn't have to be done again, because the fix is in the bonus itself. The targeting project is still doubtful. If it does not work, I will remove it in a future update.

The research projects are in the game's own research station (the Research Lab), in its ship research category. They cost salvage, which contracts pay. A contract pays salvage of its ship type. A class A contract pays 3, class B pays 5, class C pays 7, and class M pays 11.

There are five research lines with four levels each. Level 1 needs Starship Design rank 1, level 2 needs rank 2, and so on. Every level also needs the level before it. The levels cost 5, 7, 12, and 24 salvage. Each level replaces the one before it, so the bonus is +10%, +20%, +30%, and then +50%, not added together.

- **Cargo Capacity.** This raises ship cargo capacity and is paid with Hauler salvage. It uses the same game effect as the Payloads skill, so it should work.
- **Grav Drive Tuning.** This raises grav jump distance and is paid with Explorer salvage. It uses the same game effect as the Astrodynamics skill, so it should work.
- **Repair Network.** This raises the repair rate of ship systems and is paid with Luxury salvage. It uses the same game effect as the Starship Engineering skill, so it should work.
- **Thruster Optimization.** This raises turn speed while boosting and is paid with Interceptor salvage. It uses the same game effect as the Piloting skill, so it should work.
- **Targeting Systems.** This raises ship weapon accuracy and is paid with Fighter salvage. It is the doubtful one. No ship skill in the game uses this effect. The game never shows ship weapon accuracy, so there is no way to see whether it does anything.

There are also five Procurement projects, named "Procurement: Deimos", "Procurement: HopeTech", "Procurement: Nova Galactic", "Procurement: Stroud-Eklund", and "Procurement: Taiyo". Each one makes that manufacturer's ship parts available in Aria's shop, at her 20% discount. Each needs Negotiation rank 1 and rank 1 in one ship skill.

- **Procurement: Deimos.** This needs Targeting Control Systems rank 1 and costs 5 Fighter salvage.
- **Procurement: HopeTech.** This needs Payloads rank 1 and costs 5 Hauler salvage.
- **Procurement: Nova Galactic.** This needs Engine Systems rank 1 and costs 5 Explorer salvage.
- **Procurement: Stroud-Eklund.** This needs Starship Design rank 1 and costs 5 Luxury salvage.
- **Procurement: Taiyo.** This needs Piloting rank 1 and costs 5 Interceptor salvage.

One question was open about the Procurement projects. It involved whether the unlocked parts are still in Aria's shop after you save and reload. Reloaded now adds them again every time you load a save. If they are ever missing, the console command `cgf "Astroneer.DebugResetAria"` brings Aria back with the parts of every finished Procurement project.

Here is how you can help.

- **Test cargo.** Note your ship's cargo capacity, finish Cargo Capacity 1, and check that the number goes up by about 10%. If you already finished a level with an older version, compare the number before and after you update.
- **Test the next level.** Finish Cargo Capacity 2 and check that the bonus grows from 10% to 20%.
- **Test the grav drive.** Finish Grav Drive Tuning 1 and check that your jump range goes up.
- **Test Procurement.** Finish a Procurement project and check Aria's shop. Then save, reload, and check her shop again.
- **Watch your contracts.** The bonuses may also count when Aria checks a contract ship's cargo capacity or jump range. Tell me if a finished level makes those requirements easier to meet.
- **Watch targeting.** If you finish a Targeting Systems level, report anything you notice in ship combat.
- **Send your results.** Post them on the Astroneer Reloaded page, with your Papyrus log if you can (see "Logging" below). Each finished project adds an `OnPlayerCompleteResearch` line to the log.

### Known issues

These issues are known and expected.

- **Some of Aria's answers are silent.** Her answers in her questions menus (her colony life, why she chose a startup, how she feels about her work, the corporate road, hobbies, legacy, sacrifices, and family) have no recording, as in the original, so they show as subtitles only. Her answer "Let me take a look." to "What do you think of this ship?" is silent too.
- **Prices come from the contract's reward.** Papyrus can't read a ship's value (`GetGoldValue` returns -1 for ships, and no other function exists), so every price comes from the contract's reward. Buying costs the reward, the bribe costs half of it, and looking the other way costs half the buy price. The theft bounty is 5,000 credits, plus the credits the client paid you for the ship if you already handed it in. A bribed contract pays no credits. The log's `Prices:` line shows them (see "Logging"). The registration fee at a ship technician, which a stolen or looked-away ship needs, still comes from the ship's real value.

### Common issues

There may be bugs or conflicts with other mods. Here are some common issues and ways to fix them.

- **Reactor class requirement not working properly.** If the reactor class isn't calculated properly, another mod probably changes the reactors. Astroneer Reloaded uses a native Papyrus function to get the reactor class keyword, and a mod that changes reactors can make it return the wrong keyword. To fix this and still keep all your mods, you can disable the reactor class requirement with the console command `cgf "Astroneer.DisableReactorClass"`. To enable it again, use `cgf "Astroneer.EnableReactorClass"`. This fix uses the console, so it works on PC only.
- **Aria isn't at the New Atlantis spaceport.** Aria should always be at the New Atlantis spaceport. If for some reason she isn't, you can reset her location with the console command `cgf "Astroneer.DebugResetAria"`. She keeps the parts your Procurement research unlocked. This fix uses the console, so it works on PC only.
- **Hab calculations not working properly.** Mods that add new habs or completely replace existing habs may keep Astroneer Reloaded from detecting the type of a hab. To fix this, there must be a patch for your mod and Astroneer Reloaded. Graf's Nova Galactic 1x1 habs are supported without a patch. Please report problems in the Posts tab of the [Astroneer Reloaded Nexus Mods page](https://www.nexusmods.com/starfield/mods/19004?tab=posts), with a detailed list of the mods you use. Don't report them to the original author.

## Adding to or removing from a save

These steps cover adding the mod, removing it, and moving over from the original.

- **Adding.** You can add it to a game in progress.
- **Removing.** Finish or abandon any open ship contract first, then save and remove the mod. Aria and her contracts disappear. Ships you bought from Aria or took stay yours, and ships you handed in belong to the client.
- **Coming from codegangsta's Astroneer.** Start a new game. Reloaded is a different plugin with different record IDs, so it can't take over an Astroneer save.

## License and permissions

The original author, codegangsta, released Astroneer under [Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)](https://creativecommons.org/licenses/by-nc/4.0/). That license lets anyone share the mod and adapt it (remix, transform, and build upon it) for any noncommercial purpose, as long as they give credit to the original author, link to the license, and say what was changed. Astroneer Reloaded meets all three. The credits are below and the license is linked here. Every change is listed in the sections "Features" and "Fixes" of the full description, which is on the [Nexus Mods page](https://www.nexusmods.com/starfield/mods/19004) and in the [source repository's README](https://github.com/taosecurity/Astroneer-Reloaded).

**Permission.** Jeremy Saenz (codegangsta) gave his permission publicly on 2026-12-09, in a comment on the [Astroneer Reloaded Nexus Mods page](https://www.nexusmods.com/starfield/mods/19004?tab=posts). He wrote that Richard has his full permission to publish Astroneer Reloaded on Nexus Mods and on Bethesda Creations as a free mod, with credit and a link back to the original. He also wrote that Elisabeth Saenz, the voice of Aria, is happy for her voice lines to be included. The original Astroneer is on [GitHub](https://github.com/codegangsta/Astroneer) and on [Nexus Mods](https://www.nexusmods.com/starfield/mods/7515).

Astroneer Reloaded is licensed under the same CC BY-NC 4.0 license. The full text is in `LICENSE.md` in the source repository and in `LICENSE-AstroneerReloaded.md` in the zip. It is free and noncommercial, so there are no paywalls, paid downloads, or paid early access.

## Credits and thank yous

These people and tools helped make this mod possible.

- **The original mod.** Jeremy Saenz (codegangsta) made the original [Astroneer](https://github.com/codegangsta/Astroneer) ([Nexus Mods page](https://www.nexusmods.com/starfield/mods/7515)), including its game design, scripting, and narrative.
- **Aria's voice.** Elisabeth Saenz is the voice of Aria and contributed to the narrative.
- **This update.** Richard Bejtlich (taosecurity) made the Astroneer Reloaded update.
- **Nova Galactic habs.** Graf made Nova Galactic 1x1 habs, which are supported without a patch.
- **The research fix.** Krawphish37, the author of [BethAgent](https://github.com/Krawphish37/BethAgent), shared notes that helped find why the research upgrades did nothing.
- **Mutagen.** The Mutagen team's [Mutagen](https://github.com/Mutagen-Modding/Mutagen) was used to fix up the plugin.
- **Starfield and the Creation Kit.** Bethesda Game Studios made [Starfield](https://bethesda.net/en/game/starfield) and the [Creation Kit](https://store.steampowered.com/app/2722710/Starfield_Creation_Kit/), whose Papyrus compiler built the scripts.
- **Claude.** **[Claude](https://www.anthropic.com/claude)** (Anthropic's AI model, Claude Opus 5.5, in [Claude Code](https://claude.com/claude-code)) helped program and test the mod.

## Requirements

The mod needs only the base game (`Starfield.esm`). It doesn't need SFSE. Graf's Nova Galactic 1x1 habs are optional.

## Installation

The mod has two files, `AstroneerReloaded.esm` (the plugin) and `AstroneerReloaded - Main.ba2` (scripts and Aria's voice). Starfield loads the plugin itself, and it loads the archive automatically with it.

- **With a mod manager (recommended).** Install the download with Vortex or Mod Organizer 2 and enable `AstroneerReloaded.esm`. This also works for the Game Pass version.
- **Manually.** Do this only if you don't use a mod manager, which rewrites the plugin list (`Plugins.txt`) itself. Follow the steps below.

1. Copy both files into Starfield's `Data` folder (for Steam, `steamapps\common\Starfield\Data`).
2. Signed in to the Windows account you play from, open `%LOCALAPPDATA%\Starfield\Plugins.txt` (create it if it doesn't exist) and add this line. Starfield only loads plugins listed in this file, and the `*` enables the plugin:
   ```
   *AstroneerReloaded.esm
   ```
3. Start the game normally.

## Logging

For a full log, add these lines to `Documents\My Games\Starfield\StarfieldCustom.ini` and restart the game:

```ini
[Papyrus]
bEnableLogging=1
bEnableTrace=1
bLoadDebugInformation=1
```

The log is `Documents\My Games\Starfield\Logs\Script\Papyrus.0.log`. Astroneer Reloaded's lines start with a tag that names the script in lowercase, such as `astroneer:parentquest` followed by the quest's name and form ID. Console helpers use the tag `astroneer`. Search for `astroneer` without matching case. The `Prices: contract reward R, buy price R, bribe B, look-away L` line shows the contract's prices, and `Ship contracts are mission type N` shows the mission board's index for ship contracts.

To see the same lines on screen while you play, set `Settings > Gameplay Options > Astroneer Reloaded > Show Debug Messages (PC only)` to Enable. The default is Disable. Frequent lines, such as menu events and per-objective updates, stay in the log only. Xbox and PlayStation can't show debug lines.

For additional assistance on PC see [Help Richard Help You](https://taosecurity.github.io/starfield-help-richard-help-you/).

## Building from source

The source is at [github.com/taosecurity/Astroneer-Reloaded](https://github.com/taosecurity/Astroneer-Reloaded). Its README describes each fix and addition in more detail.

With the Starfield Creation Kit installed from Steam and [sf-mod-build](https://github.com/taosecurity/sf-mod-build) 0.5.1 or later, run `./build.sh` in Git Bash. It compiles `src\` with the Creation Kit's Papyrus compiler, packs the scripts and voice files with Archive2, and writes the release zip to `out\` (the project file is `sfmod.json`). If sf-mod-build isn't on your PATH, set `SF_MOD_BUILD` to its program. If Starfield isn't in the default Steam folder, set `GAME_DIR` to the Starfield folder.

## Built with Richard's Public Modding Tools

Richard built this mod using his Public Modding Tools. Learn more about them at [taosecurity.github.io/starfield-pmt-guide](https://taosecurity.github.io/starfield-pmt-guide/), and see his other Starfield modding resources at [taosecurity.github.io](https://taosecurity.github.io/).
