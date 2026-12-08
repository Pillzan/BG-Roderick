# Roderick Ashford NPC mod: version 1 design

**Date:** 2026-12-08
**Status:** approved by the author on 2026-12-08
**Narrative source:** `Roderick-Ashford-Companion-Design.md` (the author's character design, kept in the repo as `docs/character-design.md`). This document decides how version 1 is built and what it contains. Where it is silent, the character design is the authority on who Roderick is and how he speaks.

## 1. Intent

Roderick Ashford, "The Honest Thief", is the third NPC in the author's series after Elara Dawnshield (`ED#`) and Isolde Ashveil (`IS#`). He is a good-hearted, funny, single-class male thief for Shadows of Amn and Throne of Bhaal. He is a friend, never a romance. He shares the party with Elara and Isolde and teases both of them, without ever becoming a rival to the player's romances.

The work is large (a five-act quest, banters with about 17 vanilla companions, interjections, ToB content, epilogues). The author chose to ship it in slices. **Version 1 is: recruitment, plus banters with Elara and Isolde.** Everything else is listed in a roadmap file and built later as separate tasks.

The repo is public on GitHub as `Pillzan/BG-Roderick`, with a README in the same style as Elara's and Isolde's. A walkthrough is written once the quest exists (not in version 1).

## 2. Goals, non-goals, anti-goals

**Goals of version 1**
- Roderick can be met, recruited, dismissed and recruited again in SoA, on BG2:EE and on EET.
- The recruitment scene at the Docks shows who he is: the debt collectors, his wit, his compassion, a peaceful and a violent way out.
- He survives the move into ToB (BG2:EE via the Fate Spirit, EET by being carried along) and can be dismissed and rejoined there, without ToB content yet.
- He trades 12 banters with Elara and 12 with Isolde in SoA, plus 4 three-way banters when all three travel together, if those mods are installed.
- `ROADMAP.md` in the repo records what is done and what is left, so later tasks can pick up from it.

**Non-goals of version 1** (all go into `ROADMAP.md`)
- The personal quest "The Price of Freedom".
- Friendship talks with the player.
- Banters with vanilla companions.
- Interjections in the main story and in quests.
- ToB content: talks, banters, the final friendship talk, epilogues.
- The upgrade of The Honest Lie.
- Elara and Isolde banter arcs continued into ToB.
- Interjections for The Testament of the Dead God.
- A walkthrough (comes with the quest).

**Anti-goals**: these would make version 1 a failure even if it runs.
- Roderick reads as a romance rival, or Elara or Isolde show romantic interest in him.
- He keeps pressing after a clear refusal, sulks, or pushes in on the player's romance.
- He is one-note comic relief with no serious beat at all.
- Installing Roderick changes how Elara or Isolde behave when he is not in the party, or breaks their romances, their rivalry or their talks.
- EET players lose him, or get a broken NPC, at the SoA-to-ToB transition.

## 3. Constraints

- Follow the shared conventions in the workspace `CLAUDE.md`: prefix on every resource and global, all player-visible text in `.tra`, patch vanilla files in place, `CREATE CRE`, settings in `lib/config.tpa`, one-time spawns behind a `Spawned` global, WeiDU v251.
- No new art except portraits. Scenes use vanilla areas and vanilla creature animations.
- No custom voice. He uses a vanilla male voice from `CHARSND.2DA`, like Elara and Isolde use vanilla female voices.
- The mod must install before `EET_end` on EET, and the EET component refuses to install when `EET_end` is already installed, like Elara's and Isolde's.
- Crossmod content with Elara and Isolde must use only the names in their `CROSSMOD.md` files, and must compile only when their files exist.
- Nothing is added to the Elara or Isolde repos. All crossmod content lives in Roderick's mod, which is installed after them.
- Release zips ship `setup-RA_Roderick.exe` (Windows) beside the macOS launcher. Release notes contain no "testing" or "not tested" text.

## 4. Approaches considered

| Approach | What it means | Trade-off |
|---|---|---|
| **A. Three components like Isolde, ToB as a thin shell** (chosen) | SoA component (BG2:EE), ToB component (needs SoA), EET component (one install for SoA and ToB). Full content in SoA, only what ToB needs to keep him working there. | A little extra work on near-empty ToB files. EET players keep him across the transition, and the structure is ready for later content. |
| B. SoA and EET only, ToB later | Smallest version 1. | On EET he would reach ToB without ToB dialogue files or table rows: no dismissal or rejoin there, and the Fate Spirit cannot find him. Fragile. |
| C. EET only | Simplest to build and test. | BG2:EE players without EET get nothing, unlike Elara and Isolde. |

The author picked **A**.

## 5. What version 1 contains

### 5.1 Repo and layout

- Local folder `Baldursgate1Mods/Roderick/`, its own git repo, remote `https://github.com/Pillzan/BG-Roderick` (public).
- `.gitignore`: `CLAUDE.md`, `AGENTS.md`, `dist/`, `tools/dl/`, `.DS_Store`, `__pycache__/`.
- Layout mirrors Isolde's BG2 part: `RA_Roderick/RA_Roderick.tp2`, `lib/` (`config.tpa`, `platform.tpa`, `shared.tpa`, `bg2.tpa`, `tob.tpa`, `eet.tpa`), `bg2/dlg`, `bg2/baf`, `tob/dlg`, `tob/baf`, `tra/english/`, `portraits/`.
- `tools/` copied from Isolde (WeiDU v251 binaries incl. `weidu.exe`, `dev-install.sh`, `package.sh`, `make_portraits.py`, `tests/`), renamed for `RA#` and `RA_Roderick`.
- Docs: `README.md` (user-facing), `DEVELOPMENT.md` (technical), `CROSSMOD.md` (stable names for other mods), `ROADMAP.md` (done / to do), `docs/character-design.md` (the author's design, moved here), `Roderick.png` (portrait source).

### 5.2 Prefix and names (stable from version 1, listed in `CROSSMOD.md`)

Prefix **`RA#`** (`ED#`, `IS#` and `TD#` are taken).

| Resource | Name |
|---|---|
| Script name (BG2:EE and EET, every campaign) | `RA#ROD` |
| SoA creature | `RA#ROD.CRE` |
| ToB creature (Fate Spirit, first meeting in ToB) | `RA#RODT.CRE` |
| Pre-join dialogue | `RA#ROD.DLG` |
| Post / joined / banter (SoA) | `RA#RODP`, `RA#RODJ`, `RA#RODB` |
| Post / joined / banter (ToB) | `RA#R25P`, `RA#R25J`, `RA#R25B` |
| Override script SoA / ToB, dream script | `RA#ROD.BCS`, `RA#ROD25.BCS`, `RA#RODD.BCS` |
| The Honest Lie +2 | `RA#LIE2.ITM` |
| Debt collectors | `RA#DEBT1.CRE`, `RA#DEBT2.CRE`, dialogue `RA#DEBT.DLG` |
| Portraits | `RA#RODL`, `RA#RODM`, `RA#RODS` (BMP) |

Roderick has no BG1 counterpart, so unlike Elara and Isolde he has one script name on every platform.

### 5.3 Components

| # | Component | Requires |
|---|---|---|
| 0 | Roderick Ashford for BG2:EE (Shadows of Amn) | `GAME_IS bg2ee` |
| 1 | Roderick Ashford for BG2:EE (Throne of Bhaal) | component 0 |
| 2 | Roderick Ashford for EET (SoA and ToB) | `GAME_IS eet`, `EET_end` not installed |

Component numbers differ from Isolde's because there is no BG1 component. Component 2 includes `bg2.tpa`, `tob.tpa` and `eet.tpa`, with the tables written by `eet.tpa` (one row key `RA#ROD` in `PDIALOG` and `25DIALOG`, `INTERDIA` and `25BANTER`), as Isolde's `eet.tpa` does.

### 5.4 The creature

- Human male, Thief with the **Swashbuckler** kit, Chaotic Good, the abilities, proficiencies and description of the character design (sections 2, 4 and 7).
- **Level:** Thief 8, a fixed build like the vanilla SoA joinables. THAC0, saves and HP are computed from the class tables and written out in comments, as Isolde's `bg2.tpa` does. Thief skills: Find Traps and Open Locks first, then the rest toward the design's targets within the real level-8 Swashbuckler budget (the comment shows the sum).
- **Equipment:** The Honest Lie +2, Studded Leather Armour +1, Short Bow +1, 80 arrows, 3 Potions of Healing, 1 Potion of Invisibility, 1 Potion of Master Thievery (vanilla items).
- **The Honest Lie +2** (`RA#LIE2`): short sword +2, 1d6+2 piercing, speed factor 1, 2 lbs; while equipped +10 Open Locks and +1 to saves vs. spell; Luck once per day as an item ability; usable only by `RA#ROD` (opcode 319, as in the workspace notes). Name, unidentified and identified texts from the character design (section 5). The icon is a vanilla short sword icon.
- **Voice:** a vanilla male column from `CHARSND.2DA`, set in `config.tpa` (builder picks one that suits a warm, wry man in his thirties).
- **Portrait:** `Roderick.png`, cut to the three BMP sizes with `make_portraits.py`.
- **Biography:** a short in-game bio written from the character design's sections 1 and 7, without the author-only truth.
- **ToB creature** `RA#RODT`: a copy of `RA#ROD` raised to a level that fits ToB, as Isolde's `IS#I2T`.

### 5.5 Recruitment at the Docks (SoA, Chapter 2 on)

**Place.** The Docks, `AR0300`, in the open near the Sea's Bounty tavern. The builder picks the exact point against `AR0300SR.BMP`, the area's actors, doors and entrances, and away from the spots Elara's caravan quest and Isolde's scripts already use in `AR0300`. Spawn is guarded by `RA#Spawned`. Elara already adds blocks to the `AR0300` script with `EXTEND_TOP`; Roderick's spawn block also goes in with `EXTEND_TOP` and must work in either install order. The spawn also works when the mod is installed onto an SoA save already in progress, as Isolde's does.

**Cast.** Roderick and two debt collectors (`RA#DEBT1`, `RA#DEBT2`), vanilla human fighter animations, hostile only if the scene turns to violence. They work for a moneylender who cheated a dockside family. Roderick took the money back and gave it to the family. He admits taking it.

**The scene.** When the party comes near, the collectors start the dialogue (they are mid-argument). The player can:

1. **Mediate.** Talk the collectors into leaving. Needs the right replies and passes a Charisma or Intelligence check of the protagonist (builder picks a fair threshold, e.g. 14). On failure, the option closes and the others stay open.
2. **Investigate.** Ask about the debt. Roderick and the collectors' own answers expose the cheat (inflated interest on a family that already paid). Once exposed, the collectors back down without a check.
3. **Pay.** Hand over the money (a fixed sum, e.g. 300 gold, set in `config.tpa`). The collectors leave. Roderick is grateful and a little embarrassed.
4. **Fight.** Side with Roderick, or provoke the collectors. They turn hostile and Roderick fights with the party. Low-level opponents: a stake, not a challenge.
5. **Walk away.** The party leaves the conversation. The collectors give up after a few moments and leave; Roderick stays at the spot.
6. **Side with the collectors.** Roderick does not fight the party. He pays them off with what he has left, rueful, and the scene ends without his anger. He remains recruitable, with a dry remark the next time.

After every outcome he introduces himself (the character design's "Locksmith, swordsman, occasional gentleman..." tone) and offers to join. The offer does not depend on which way the scene went; only his first lines do.

**Declined.** He stays at the Docks spot and can be asked again.

**Dismissed.** Post dialogue offers "wait here" or "go back to the Sea's Bounty", where he waits inside the tavern (builder confirms the area code of the tavern interior). Rejoin from either place. Friendly in tone when circumstances permit. No requirement on Elara, Isolde or any other companion.

**Banned from joining?** Never. Reputation does not lock him out in version 1.

### 5.6 Joined dialogue in version 1

`RA#RODJ` and `RA#R25J` exist (the tables and EET need them) and hold only what dismissal needs. No friendship talks, no player-initiated chat in version 1.

### 5.7 Banters with Elara and Isolde (SoA)

**When they compile.** Elara banters only if `ED#E2B.DLG` exists. Isolde banters only if `IS#I2B.DLG` exists. Three-way banters only if both exist. Otherwise the installer prints a note and skips them.

**Names.** In party checks, use Elara's script name `ED#E2` on BG2:EE and `ED#ELARA` on EET, and Isolde's `IS#I2` and `IS#ISOL` likewise, set by the platform flag as Isolde's own crossmod code does.

**Who speaks first.** Each banter opens from one of three files. A banter Roderick opens goes in `RA#RODB`, and their replies go into `ED#E2B` / `IS#I2B` through `CHAIN` with `EXTERN`. A banter Elara or Isolde opens is appended to her banter file with `CHAIN`. Aim for about half each, so both women start conversations.

**Pacing.** Three counters with a real-time timer each, independent of Elara's and Isolde's own tracks: `RA#BElara` / `RA#BElaraTimer`, `RA#BIsolde` / `RA#BIsoldeTimer`, `RA#BTrio` / `RA#BTrioTimer`. Default delay 1200 s in `config.tpa` (shorter than Isolde's 1800 s, so the arcs usually finish within SoA; *builder's call*). A banter plays only when both or all three are in the party, valid for party dialogue, not in combat and with no enemy in sight.

**Unfinished at ToB.** Arcs that have not finished when SoA ends simply stop in version 1. Carrying them into ToB (`RA#R25B`) is a `ROADMAP.md` item (*builder's call*).

**The banter about the player waits.** The last banter of each arc (12, the one about the player) plays only once the romance has had a chance to start: the woman's romance flag is 1, or `CHAPTER` is 4 or later (after Spellhold is reached). It then picks its variant from the flag's value at that moment. A player who never romances either woman still gets it (*builder's call*).

**Count.** The author asked for twice the first proposal, because SoA is a long game.
- Elara: 12 banters.
- Isolde: 12 banters.
- Three-way (Roderick, Elara, Isolde): 4 banters, spread over the arcs: the first after at least 2 of each pair have played, the next ones after 5, 8 and 11.

Each arc moves from flirt, to refusal, to running joke, to real friendship. About a third of each arc is serious or quiet; the rest is humour. The beats below set the order; the builder writes the text.

**Arc with Elara** (order fixed, content per character design section 11):
1. His exaggerated courtesy, her polite and firm refusal ("Have we acquired another companion?" tone).
2. Teasing her strictness; she starts giving as good as she gets.
3. A second, more theatrical attempt (a mock-heroic declaration). She declines for good, kindly but clearly. He accepts it, and the flirt is over from here.
4. Law and justice: a thief can be honourable. Serious, no joke at the end.
5. She tries to reform his card playing. He tries to teach her to cheat at it, so she can spot a cheat. Neither succeeds.
6. Mutual banter: the old flirt is now a running joke between friends, and she is the one who brings it up.
7. Duty: he asks what she would do if her order told her to do something wrong. Serious.
8. He sings on the road. Badly. She asks Torm for patience, out loud.
9. Family: he talks about his father the locksmith, she about her own home. Quiet.
10. A dog follows the party (in words only); he wants to keep it, she reminds him of the rules, they both lose.
11. Courage and kindness: he says plainly that he respects her, and she says the same of him.
12. The player: he notices her heart is elsewhere (romance variant) or simply that she is a friend worth having (no-romance variant).

**Arc with Isolde:**
1. "Beautiful eyes" and her verdict ("Most were more subtle" tone).
2. Dry, morbid wordplay that she wins.
3. One more try, in a graveyard metaphor of his own. She declines unmistakably, he takes it with good grace, and the flirt is over from here.
4. She notices that he jokes to dodge something. He changes the subject. (Seeds the quest without naming Marianne.)
5. Cards: she turns out to be a far better player than him.
6. He wins one exchange, to her quiet amusement.
7. Tymora and Jergal: luck against certainty. Philosophical, half serious.
8. He asks what she would like written on his grave. Her answer is better than his.
9. Guilt: she asks him straight what he is carrying. He gives a partial answer. Serious, no joke.
10. Rainy evening, comfortable beds and poor inns: the two of them agree on something, for once.
11. Warmth under her reserve: he says it, she does not deny it.
12. The player: the same romance / no-romance split as Elara's twelfth.

**Three-way:**
1. Both women turn his joke against him.
2. Elara and Isolde disagree (law against pragmatism); Roderick ends up arguing both sides and losing to both.
3. A rare moment where he wins against both, and they enjoy it more than he does.
4. A quiet one where the three of them talk about what they will do after all this.

**Romance awareness.** A banter that mentions the player's romance checks Elara's `ED#E2RomActive = 1` or Isolde's `IS#I2RomActive = 1` and has a variant for every other value. Nothing assumes a romance that has not happened. Roderick never reveals what he heard and never interferes. He does not comment on the Elara–Isolde rivalry in version 1 (`IS#RivFreeze`, `IS#RivChoice`): the rivalry belongs to Isolde's mod, and Roderick's banters do not read or write any of its globals.

**Read-only.** Roderick's mod reads Elara's and Isolde's globals and never writes them.

### 5.8 ToB as a thin shell

- **BG2:EE (component 1):** the Fate Spirit can summon him in the pocket plane (`FATESP.DLG` and `AR4500.BCS` patched in place, like Isolde's ToB component), creating `RA#RODT` if he was never met or moving the existing one. `RA#R25P` supports dismissal and rejoin. `PDIALOG.2DA` / `INTERDIA.2DA` rows from component 0 get their ToB columns (as Isolde does).
- **EET (component 2):** rows in `25DIALOG.2DA` and `25BANTER.2DA`; he is carried into ToB with the party; the pocket plane moves him if he was dismissed. Isolde's EET ToB handling (`eet_fatesp.d`, `eet_ar4500.baf`, the switch on the SoA script) is the model.
- `RA#R25B` exists and is empty. No ToB banters, talks or epilogue in version 1.

### 5.9 Docs

- **README.md**: like Isolde's in structure and tone: title line, portrait, who he is, features (only what version 1 has), meeting him, SoA, ToB, compatibility with Elara and Isolde (install them first, then Roderick, then `EET_end`), installation on Windows and macOS, uninstall, credits and licence. A "planned" section links to `ROADMAP.md`.
- **CROSSMOD.md**: the names in 5.2, the components, and the globals other mods may read (`RA#Spawned`, `RA#Met`, `RA#KickedOut`, `RA#Recruit` with the scene outcome, the banter counters).
- **ROADMAP.md**: a checklist with three sections: *Done (v0.1.0)*, *Next* and *Later*. The non-goals of section 2 go in, each one line, plus the open items of the character design (sword upgrade, ToB portrait, exact quest cast). Every later task updates it.
- **DEVELOPMENT.md**: build, install and test steps, the resource list, the talk and banter engine, the EET notes.
- **WALKTHROUGH.md**: not in version 1. Added with the quest.

### 5.10 Release

Version **v0.1.0**. Tag and GitHub release with the zip from `package.sh` (macOS launcher plus `setup-RA_Roderick.exe`). Published after the author has played the recruitment and banters in game. The repo itself is created and pushed public at the start of the work.

## 6. Testing

- `tools/tests/` scripts adapted from Isolde: compile every tp2, `.d` and `.baf`; check every `.tra` reference resolves; check that banter blocks carry the right guards.
- Install, uninstall, reinstall on:
  - BG2:EE (Steam install): components 0 and 1, with and without Elara and Isolde installed first.
  - EET on the clone `~/Games/EET/bg2ee-elara` (not the shared `bg2ee` while other sessions install there): uninstall `EET_end`, install Elara, Isolde, Roderick component 2, reinstall `EET_end`.
- Check uninstall restores every patched vanilla and crossmod file (`PDIALOG`, `INTERDIA`, `25DIALOG`, `25BANTER`, `FATESP`, `AR4500`, `AR0300` script, `ED#E2B`, `IS#I2B`).
- Decompile `RA#ROD`, `RA#RODB`, `ED#E2B`, `IS#I2B` after install and read the banter states.
- In game, the author plays: the recruitment scene along each path, dismissal and rejoin, a few banters, and the move into ToB.

## 7. Left to the builder

- Exact spawn and fallback coordinates, after checking the search map and existing actors.
- The male voice column.
- The mediation check threshold and the payment sum (both in `config.tpa`).
- XP total and thief skill split for Thief 8 Swashbuckler, ToB level of `RA#RODT`, and the Luck item ability resource.
- Debt collector stats, names and the moneylender's name (a name only, never seen).
- All dialogue text, in the voice of the character design, reviewed by the author before release.
- Internal globals not listed in `CROSSMOD.md`.
