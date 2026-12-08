# Roderick Ashford: roadmap

What is done, what comes next and what comes later. Every task that changes the mod updates this file. The story and character notes are in `docs/character-design.md`.

## Done

### Friendship talks

- [x] **Friendship talks with the player** in Shadows of Amn (and EET): twelve talks, one every 45 minutes of real time, counted by `RA#Friend`. The talks follow who travels with the protagonist (talk 3), how the quest ended (talk 8), the protagonist's own romance (talk 9) and the earlier answers (talk 12). Four flags are kept: `RA#FrSupport`, `RA#FrFamily`, `RA#FrMocked` and `RA#FrHeritage`. No romance with Roderick, and no talk makes him leave. From Chapter 6, talks 5, 7, 8 and 10 are skipped if the quest does not meet their gate. See `DEVELOPMENT.md` and `CROSSMOD.md`.

### v0.2.0

- [x] **The quest "The Price of Freedom"** in Shadows of Amn and EET, with the spoiler guide `WALKTHROUGH.md`. Six steps in Athkatla: a letter from Gerrit Voss, the Sea's Bounty, the smugglers' warehouse on the Docks (at night), Tomas in the Temple of Ilmater, Vandermere's house in the Bridge District (AR0527 and the cellar AR0528), and the closing talks with Tomas and Voss. Four remembered outcomes (redemption, justice, vengeance, unforgiven). Reward: The Honest Lie +3, 2500 gold and 24000 party XP. Stronger fights from Chapter 6, a pause in Chapters 4 and 5, and fallbacks when Voss, Tomas or Vandermere are dead.

### v0.1.0

- [x] Roderick the Swashbuckler: a level 8 Thief with the design's abilities, skills and equipment. Script name `RA#ROD` on BG2:EE and EET.
- [x] The Honest Lie +2: +10 Open Locks, +1 to saves against spells, Luck once per day, only Roderick can wield it.
- [x] Portraits (large, medium and small), made from one source image. A built-in male voice (`MALE2`).
- [x] Meeting at the Docks from Chapter 2 on, with the debt collectors Hobb Tarrow and Dunstan Pike. Six outcomes: mediated, investigated, paid, fought, walked away, sided with the collectors.
- [x] Recruitment, dismissal (wait here, or go back to the Sea's Bounty) and rejoining in Shadows of Amn.
- [x] Components: 0 Shadows of Amn, 1 Throne of Bhaal (needs 0), 2 EET (install before `EET_end`).
- [x] Throne of Bhaal shell: the Fate Spirit brings him in the pocket plane, a Roderick who was dismissed in Throne of Bhaal can be moved there, and dismissal and rejoining work. On EET he is carried into Throne of Bhaal with the party.
- [x] Twelve banters with Elara Dawnshield and twelve with Isolde Ashveil in Shadows of Amn, and four banters among the three (only if their mods are installed before Roderick).
- [x] `README.md`, `CROSSMOD.md`, `DEVELOPMENT.md`, the packaging script and the install and check scripts.

Not in version 1: banters with other companions, interjections, and any content in Throne of Bhaal.

## Next

Nothing is scheduled. The next step is the Later list below.

## Later

- [ ] **Banters with the vanilla companions** of character design section 12: Minsc, Jaheira, Keldorn, Anomen, Viconia, Imoen, Yoshimo, Jan Jansen, Mazzy, Valygar, Aerie, Nalia, Haer'Dalis, Edwin, Korgan and Sarevok (in Throne of Bhaal), and the other companions, each in its own voice.
- [ ] **Interjections** in the main story and in quests: the slave trade in Athkatla, the Shadow Thieves, paladin quests, Anomen's decisions, political corruption, Spellhold, the Underdark and the Bhaalspawn in Throne of Bhaal.
- [ ] **Throne of Bhaal content**: friendship talks that read the flags `RA#FrSupport`, `RA#FrFamily`, `RA#FrMocked` and `RA#FrHeritage` and the counter `RA#Friend` (24 = all twelve done in Shadows of Amn), banters, and the continuation of his story in the last act.
- [ ] **The arcs with Elara and Isolde continued into Throne of Bhaal.**
- [ ] **The final friendship talk** with the protagonist at the end of Throne of Bhaal, shaped by the four flags.
- [ ] **Epilogues**, shaped by the quest outcomes, by the four friendship flags (`RA#FrSupport`, `RA#FrFamily`, `RA#FrMocked`, `RA#FrHeritage`) and by the protagonist's own ending. No romance with Elara or Isolde.
- [ ] **The Honest Lie upgrade** to +4 later in the saga (the +3 comes from the quest; the Luck theme stays).
- [ ] **A Throne of Bhaal portrait.**
- [ ] **Interjections for The Testament of the Dead God** (guilt, coercion and the treatment of the innocent). He has no hidden connection to the expansion, and his presence is never needed for it.
- [ ] Open design items: his final skill targets and the dialogue counts.

## Known follow-ups

Small things in version 1 that are not fixed yet.

- After the party walks away, nothing calls it back: the player has to return and speak to Roderick.
- Mediation is a single reply and a Charisma check, with no way to argue the point.
- If Roderick dies as an ally in the fight at the Docks, he is lost, as for any companion.
- On EET, a Roderick who was never recruited stays in the Docks if the Fate Spirit later brings him in Throne of Bhaal, so there can briefly be two.
- A few of Roderick's lines are still more formal than the rest, and Isolde sounds formal in some three-way banters.
- A few banter lines are unclear in their punchline or setup (the funeral joke repeats too often, one wager is not stated).
- The voice (`MALE2`) is a first choice and is waiting for the author's ear.
- The check scripts could look harder for writes to Elara's and Isolde's globals (case, spacing, other script forms).
- `tools/dev-install.sh` could still wait forever if the EET_end uninstall stalls.
- On EET, `tob/baf/rod_switch.baf` (line 18) sets the dialogue `RA#R25J`, but `EET_end` merges R25J into `RA#RODJ`: once ToB joined talks exist it must point at `RA#RODJ` there.
- Ruling 8 risk: `PartyHasItem` may not see a sword inside a container, so a second Honest Lie (`RA#LIE2`) could appear. Low cost.

### From The Price of Freedom

To check in game (these were built from the file formats and the engine's documentation, and are not yet seen running):

- [ ] `StartDialogueNoSet` from `RA#ROD.BCS` opens `RA#RODJ` (the letter, the daylight remark and the ledger talk), with the player as the other speaker.
- [ ] Voss's script starts his talks by itself (the first meeting and the reward) when the party is near.
- [ ] `NearLocation` range 25 (`ra_q_ware_range`) is right: the smugglers appear when someone stands at the warehouse door, and not from across the street.
- [ ] `EquipMostDamagingMelee()` puts The Honest Lie +3 in Roderick's hand after the reward.
- [ ] `DestroyItem("RA#LIE2")` through `ActionOverride` removes the sword even when it is equipped.
- [ ] The 2500 gold arrives in the party's purse when the house is done (`GiveGoldForce(2500)` in `RA#ROD.BCS`, once).

Deferred minors:

- [ ] Vandermere's bribe names no sum and no gold changes hands.
- [ ] No smith character: the reforging is told in dialogue only.
- [ ] If Tomas is dead before the first talk, the trust stays 0, so the ending is Unforgiven. A later version could set the trust from the first step.
- [ ] The map notes (warehouse door, house) are placed once and not removed when the step is done.
- [ ] The quest has no content for a Roderick who dies in the party. As for any companion, he is lost, and the quest waits.
- [ ] No Throne of Bhaal follow-up yet: Tomas, Voss and the outcomes are not mentioned there.

### From the friendship talks

To check in game (built from the file formats and the engine's documentation, and not yet seen running):

- [ ] Talk 3 for each woman in the party (Elara, Isolde, Jaheira, Aerie, Viconia, Mazzy, Nalia, Neera, Hexxat, and none), and the "backed off" variant for the five whose romance with the protagonist is active.
- [ ] Talk 7 when Tomas died before his talk (`RA#PoFTomasLost` 1).
- [ ] The Chapter 6 skip: talks 5, 7, 8 and 10 are passed over when their quest gate is not met, with no timer.
- [ ] Talks 11 and 12 in Chapter 6, and that `RA#Friend` ends at 24.
- [ ] A friendship talk does not start within 300 seconds (`RA#FrGap`) after a quest talk.
- [ ] Talk 8 for each of its five outcome variants, and talk 9 for each romance (Elara, Isolde, Jaheira, Aerie, Viconia, Anomen, none).
- [ ] A broken-off talk comes back (the counter stays odd until a reply is picked).

Deferred minors:

- [ ] Romances from other mods count as "none" in talk 9.
- [ ] Talk 3 does not know about companions from other mods.
- [ ] No Throne of Bhaal talks yet: the flags are kept for them.
