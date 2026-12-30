# Chat Summary

**Kitsu – Chronicles of the Fire Fox** · 30 December 2026

Shared game version **12.1 · Tiger Forgery** · Android **12.1.1** · Source snapshot `5edc87f`

## Where the conversation ended

The user asked whether a crystal with more HP has a better chance of dropping the **Tiger’s Paw Crystal Statue**. **All sizes have the same chance per broken crystal.** This was a question about the existing rules. The user has not requested a balance change.

Each crystal gives 8–10 independent random fragments. Each fragment has a 0.1% chance of being a statue. Averaging over the three possible fragment counts gives about **0.896%** for at least one statue per crystal. The guaranteed ore is separate.

| Crystal | HP | Guaranteed ore | Random fragments |
| --- | ---: | ---: | ---: |
| Small | 10,000 | 1 | 8–10 |
| Medium | 25,000 | 2 | 8–10 |
| Large | 50,000 | 4 | 8–10 |
| Titan | 80,000 | 7 | 8–10 |

For statue farming, prioritize nearby small crystals. Each vein respawns after 36 seconds. At the Tiger Forgery in Kitsu, a statue adds 50% damage and 50% attack speed to the chosen weapon. See [Prospecting.swift](Sources/Prospecting.swift) for the loot weights, crystal sizes and mining logic.

## Context for the next AI

The user speaks Romanian and English. Follow the language of the latest message. Give short, practical answers to gameplay questions and identify the relevant platform. For feature requests, work directly in this repository, preserve existing saves, test the change and say which builds were actually updated.

Earlier conversations explored several independent local games, including a two-player game, driving, puzzles and virtual-currency gacha. **Kitsu is the ongoing project.** It grew from a low-poly monster arena into a native, third-person, open-world action RPG. The user values responsive combat, dramatic transformations, hidden discoveries and smooth performance on both laptop and phone.

## Current game rules

- **Worlds.** Kitsu, the Pearl Sea and the Solar Empire each have a town, NPCs, quests and a guardian. Orin, Thalassa and Aurex unlock race, weapon and magic awakening paths respectively. Repeat Aurex victories grant armor awakening cores. Other content includes secret merchants, weapon fusion, relics, potions, towers, treasure chests and hidden islands.
- **Progression.** Each of three profiles has three race slots and three power slots. Quest XP raises hero level to 1,000. Each level grants 15 points across Defense, Attack, Stamina, Health, Melee and Race. Each stat caps at 5,000. Each Health or Stamina point adds five to its pool. Race rank caps at 20. Equipped weapon and power mastery rise on kills and cap at 500.
- **Gacha.** A fresh character starts with 1,000 coins. The first ten power rolls cost 100 each, then each costs 50 more. Paid race and power rolls have separate counters. Every 50th guarantees Mythic or better and every 150th guarantees Divine or better. Race milestones also include Celestial at 300, Cosmic at 500 and Primordial at 750. Early rare drops leave the counters running.
- **Difficulty.** Baby Mode halves enemy HP and damage and adds auto-aim. Normal, Hard, Hardcore and Hell’s Doomsday use 1×, 4×, 8× and 20×. The existing **F1 → 777** code grants 10,000 virtual coins and five levels each to the equipped weapon and active power, subject to their caps.
- **Combat.** Weapons and powers have separate basic attacks. Dragon unlocks grab at 1, fire barrage at 100, rushing slash at 150, fire beam at 250, transformation at 350 and flight at 450. Tap **T** once for Alpha or twice within 0.3 seconds for Hybrid. Both gain claws, **Z** slam and **X** fire shower. At 500 mastery, Alpha reduces incoming damage by 90% and Hybrid by 55%. Both gain 30% damage.
- **Mining.** Follow Ren’s route west to Senka, then follow the turquoise lanterns west to the Jade Depths. Jade sells for 2,000 coins. Master Rai, east of North Spire in the Solar Empire, sells Tigerfang after 21 trials. It costs 1,200,000 coins and deals 1,150 damage per strike.

## Controls that caused confusion

| Action | Desktop | Android |
| --- | --- | --- |
| Switch weapon and power | **4** | Tap the weapon or power name on the left outside town |
| Equip or put away pickaxe | **B** outside town | **Pick** or **Fight** outside town. In town the button becomes **Arms** |
| Mine | Stand still near a vein and hold left click | Stand still near a vein and hold **Mine** |
| Return to town | **I** | **Menu → Spawn** |

## Last delivery and development notes

Android 12.1.1 was installed and tested on an OPPO Reno14 FS. The game now draws behind the camera cutout and shifts nearby controls. The renderer shares identical vertices, skips distant props and reuses HUD frames. Island graphics buffers fell from 134.5 MB to 65.2 MB. Short village samples went from about 28 FPS to 46–59 FPS across different views. Menus target 30 FPS.

Mac slot 1 was copied to Android slot 3, preserving both existing phone slots. Only the phone copy switched to lighter meshes and a 60 FPS limit. **Saves are local and diverge after transfer.** Check which copy the user wants before any future transfer. Keep save files, signing keys and device logs out of Git.

Start with the [game guide](README.md), [mobile controls, save import and builds](Mobile/README.md) and [Windows guide](PC/README.md). Shared gameplay is Swift in [Sources](Sources). Apple platforms use Metal. Android uses [Swift, Java, JNI and OpenGL ES](Mobile/Android). Windows has an experimental DirectX 12 renderer with optional DLSS and ray-traced shadows.

For balance questions, check [skill unlocks](Sources/Ascension.swift), [pity counters](Sources/Rewards.swift), [hero progression](Sources/Progression.swift) and [Dragon abilities](Sources/Dragon.swift). Earlier requests mention a level 20 mastery cap and a single stored race. Later updates superseded both.

Run `./test.sh` for gameplay and `Mobile/test.sh` for touch controls and save import on a Mac. Use `./build.sh` for the Mac app. For an Android rebuild, run `Mobile/setup-android.sh` if needed, then `Mobile/android.sh`. Install updates under the existing package `ro.kitsu.arena.mobile` with the same signing key to retain progress.
