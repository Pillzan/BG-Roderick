# Roderick Ashford: development notes

Technical notes for working on the mod. For players, see `README.md`; for other mods, `CROSSMOD.md`; for what is planned, `ROADMAP.md`. The story is in `docs/character-design.md`, the design of version 1 in `docs/superpowers/specs/`. This is shorter than the notes of the Elara and Isolde mods, whose layout it follows.

## Layout

```
RA_Roderick/
  RA_Roderick.tp2        components 0 (SoA), 1 (ToB, needs 0), 2 (EET)
  lib/
    config.tpa           settings: spawn and wait points, bribe, Charisma, banter delay, voice
    platform.tpa         BG2:EE vs EET variables (script names of Elara and Isolde, chapter offsets); includes config.tpa
    shared.tpa           RA_PORTRAITS, RA_AREA_BLOCK (adds a block to an area's script)
    bg2.tpa              creature, sword, collectors, dialogue, scripts, NPC rows, spawn (components 0 and 2)
    quest.tpa            the quest The Price of Freedom: RA_QUEST_CRE, Voss, RA#NOTE1 (included at the end of bg2.tpa)
    tob.tpa              RA#RODT, ToB dialogue and script, Fate Spirit, pocket plane (components 1 and 2)
    eet.tpa              EET-only: 25DIALOG/25BANTER rows, the switch to the ToB script, EET Fate Spirit and pocket plane
  bg2/dlg/               RA#ROD.d, RA#RODP.d, RA#RODJ.d, RA#RODB.d, elara.d, isolde.d, trio.d, friendship.d (the friendship talks, APPENDed to RA#RODJ)
  bg2/quest/             the quest: rod_quest.d (letter, day-time remark and ledger talks, APPENDed to RA#RODJ), voss.d, voss.baf, ar0313.baf, ar0300q.baf (smugglers and map note on the Docks), smug.d, smug.baf, tomas.d/.baf, ar0408.baf, and for step 5 vandr.d/.baf, vgrd.baf, ar0500q.baf, ar0527.baf, ar0528.baf
  bg2/baf/               RA#ROD.baf, RA#RODD.baf, debt.baf, spawn.baf
  tob/dlg/               RA#R25.d, fatesp.d, eet_fatesp.d
  tob/baf/               RA#ROD25.baf, ar4500.baf, eet_ar4500.baf, eet_tob_xp.baf, rod_switch.baf
  tra/english/           setup, bg2, bg2_recruit, bg2_elara, bg2_isolde, bg2_trio, tob, quest, friendship
  portraits/             RA#RODL/M/S.bmp
tools/
  weidu/                 WeiDU v251 for macOS (arm64) and Windows, with COPYING
  dev-install.sh         copy the mod into a game folder and (re)install it
  package.sh             build dist/RA_Roderick-VERSION.zip
  make_portraits.py      make the three portraits from Roderick.png (Pillow)
  tests/                 check scripts (see Testing)
```

## Resources

| Resource | What | Made by |
|---|---|---|
| `RA#ROD.CRE` | SoA creature, Thief 8 (Swashbuckler), script name `RA#ROD` | `bg2.tpa` (`CREATE CRE`) |
| `RA#RODT.CRE` | ToB creature, a copy of `RA#ROD` raised to Thief 21 | `tob.tpa` |
| `RA#LIE2.ITM` | The Honest Lie +2, from `SW1H09`, restricted by opcode 319 to `RA#ROD` | `bg2.tpa` |
| `RA#DEBT1.CRE`, `RA#DEBT2.CRE` | Hobb Tarrow, Dunstan Pike | `bg2.tpa` (`RA_DEBT_CRE`) |
| `RA#ROD.DLG` | pre-join dialogue; `RA#DEBT.DLG` is compiled from the same file | `bg2/dlg/RA#ROD.d` |
| `RA#RODP/J/B.DLG` | post, joined, banter (SoA) | `bg2/dlg/` |
| `RA#R25P/J/B.DLG` | post, joined, banter (ToB) | `tob/dlg/RA#R25.d` |
| `RA#ROD.BCS`, `RA#DEBT.BCS`, `RA#RODD.BCS`, `RA#ROD25.BCS` | override scripts and the empty dream script | `bg2/baf/`, `tob/baf/` |
| `RA#RODL/M/S.BMP` | portraits | `RA_PORTRAITS` |

Patched in place, restored on uninstall: `AR0300.BCS` (the spawn block, on top of whichever script the area names in its ARE header), `PDIALOG.2DA`, `INTERDIA.2DA`, `ED#E2B.DLG`, `IS#I2B.DLG` (banters), and for ToB `FATESP.DLG`, `AR4500.BCS`, and on EET also `25DIALOG.2DA`, `25BANTER.2DA` and `RA#ROD.BCS`/`RA#ROD25.BCS` extensions.

## Text ranges

All player-visible text is in `tra/english/*.tra`; none in `.tp2`, `.tpa`, `.d` or `.baf`.

| Range | File | Used for |
|---|---|---|
| `@1-@99` | `setup.tra` | installer strings |
| `@1000-@1999` | `bg2.tra` | creature name and bio, the sword |
| `@2000-@2999` | `bg2_recruit.tra` | the Docks scene, his dialogues |
| `@3000-@3999` | `tob.tra` | Throne of Bhaal |
| `@4000-@4299` | `bg2_elara.tra` | banters with Elara |
| `@4300-@4599` | `bg2_isolde.tra` | banters with Isolde |
| `@4600-@4799` | `bg2_trio.tra` | three-way banters |
| `@5000-@5999` | `quest.tra` | the quest The Price of Freedom (@5000 names, @5010-@5099 the letter, @5100-@5199 Voss, @5200-@5299 the Docks warehouse and the ledger, @5300-@5399 Tomas, @5400-@5599 Vandermere's house, @5600-@5649 Tomas's closing talk, @5650-@5699 Voss's closing talk, @5700 the reward item, @5800 items) |
| `@6000-@6999` | `friendship.tra` | the friendship talks (talk n starts at `@6000 + 80 * (n - 1)`) |

The test scripts check that every `@n` resolves and that no number occurs twice.

## Globals

All `GLOBAL`. The ones other mods may read are in `CROSSMOD.md`. Internal ones: `RA#Scene` (the state of the Docks scene: 0 not begun, 1 talking, 2 settled peacefully, 3 fight, 4 walked away, 5 over), `RA#Exposed`, `RA#MedFailed`, `RA#SpawnPlane`, `RA#BElaraTimer`, `RA#BIsoldeTimer`, `RA#BTrioTimer` (real-time timers), `RA#WalkTimer`, `RA#FightTimer`, `RA#FightTimerOn`, and for EET `RA#EETTobMoved`, `RA#EETTobXP`, `RA#EETTobLostTimer`. `RA#Leaving` is a `LOCALS` variable of the collectors. The friendship talks have their own globals (see *Friendship talks: engine*).

## The quest The Price of Freedom

`RA#PoF` is the progress (0 not begun, 1 the letter told and Voss created in AR0313, 2 Voss's lead given, 3 the smugglers are on the Docks, 4 the party has the ledger, 5 the talk with Tomas is done, 6 the talk with Vandermere is done or he is dead, 7 the captives are free and Vandermere is dead or gone, 8 Tomas's closing talk is done (or he is dead), 9 Voss has given the reward: the quest is done). `RA#PoFTimerOn` and the game-time timer `RA#PoFStart` (two days) delay the start; `RA#PoFRetry`, `RA#PoFVossTimer` and `RA#PoFTomasT` are real-time timers that keep a broken-off talk from restarting at once. Every quest block carries `%ra_q_pause_ok%` (no block fires in chapters 4 and 5), and the states appended to `RA#RODJ` also carry `!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)` (EET merges `RA#R25J` into `RA#RODJ`, and the quest must not fire in ToB). One block in `RA#ROD.baf` writes the journal entry `@5498` once (`RA#PoFPauseNote`) when `RA#PoF` is 1-8 and the chapter is 4: the search waits until the party is back in Athkatla and every spawn is guarded by a `RA#PoF` value and `!Exists`/`!Dead`. `RA_QUEST_CRE` (lib/quest.tpa) makes the quest creatures. `ra_ch_2`, `ra_ch_6` and `ra_ch_6_less` are in `lib/platform.tpa`.

**Quest globals.** All `GLOBAL`. For the stable ones see `CROSSMOD.md`; the walkthrough's console section uses `RA#PoF` and the flags.

| Global | Kind | Set by | Read by |
|---|---|---|---|
| `RA#PoF` | progress 0-9 (table above) | `rod_quest.d`, `voss.d`, `tomas.d`, `vandr.d`, spawn blocks, `RA#ROD.baf` | every quest block |
| `RA#PoFTrust` | 0/1/2 | `tomas.d` (rebuke, silence, support) | `tomas.d` closing talk |
| `RA#PoFTier` | 0/1 | `ar0300q.baf`, `ar0527.baf` (from the chapter) | spawn blocks, check scripts |
| `RA#PoFRedemption`, `RA#PoFJustice`, `RA#PoFVengeance`, `RA#PoFUnforgiven` | outcome flags | `vandr.d` (first three), `tomas.d` and `RA#ROD.baf` (Unforgiven) | `tomas.d`, `voss.d`, other mods |
| `RA#PoFStart`, `RA#PoFTimerOn` | start delay (game-time timer, two days, and its guard) | `RA#ROD.baf` | `RA#ROD.baf`, `rod_quest.d` |
| `RA#PoFRetry`, `RA#PoFVossTimer`, `RA#PoFTomasT`, `RA#PoFVandT`, `RA#PoFSmugT`, `RA#PoFLedgerT`, `RA#PoFDayT` | real-time timers that keep a broken-off talk from restarting at once | the scripts that start the talks | the same blocks |
| `RA#PoFDay` | the daylight remark on the Docks was made | `rod_quest.d` | `RA#ROD.baf` |
| `RA#PoFFight` | the smugglers' fight has begun | `smug.d`, `smug.baf` | `smug.baf`, `smug.d` |
| `RA#PoFHouse`, `RA#PoFCellar` | the house and cellar actors were created | `ar0527.baf`, `ar0528.baf` | the same blocks |
| `RA#PoFFreed`, `RA#PoFCaptOut` | the captives were ordered out; they have left | `vandr.d`; the cellar script | `vandr.d`, `ar0528.baf`, `RA#ROD.baf` |
| `RA#PoFBribed` | the bribe was insisted on (marker only) | `vandr.d` | check scripts |
| `RA#PoFWareNote`, `RA#PoFHouseNote`, `RA#PoFVengLine`, `RA#PoFPauseNote` | once-only: map notes, Roderick's line after a killing, the journal entry that the search waits in Chapter 4 | `ar0300q.baf`, `ar0500q.baf`, `RA#ROD.baf` | the same blocks |

**Step 3, the Docks warehouse.** `bg2/quest/ar0300q.baf` is added to `AR0300.BCS` by `RA_AREA_BLOCK` from `lib/bg2.tpa`, just before the recruitment spawn block, so that block stays the first block. It holds the once-only map note (`RA#PoFWareNote`) and two spawn blocks, both guarded by `RA#PoF` 2, night, Roderick in the party, the pause guards, `!Exists`/`!Dead` for every smuggler and a party member within `ra_q_ware_range` of the entrance outside the warehouse door (`NearLocation`, built once as `ra_q_ware_near` in `lib/platform.tpa`; the range `ra_q_ware_range` is 25, in the engine's range units, about one search-map cell, not pixels). The warehouse is `Door0415` (to the empty house `AR0415`), not Elara's Varrel warehouse (`Door0318`). Tier 0 (before Chapter 6) creates `RA#SMUG1-3` (thief 7, thief 8, fighter 9), tier 1 (Chapter 6 on) `RA#SMUB1-4` (levels +4, HP +25%, plus a mage with Web, Stinking Cloud and Magic Missile); both set `RA#PoFTier` and `RA#PoF` 3. All are neutral until `RA#SMUG` (`smug.d`, `smug.baf`) has run: the carrier of `RA#LEDGR` (`RA#SMUG1`/`RA#SMUB1`) speaks, then `RA#PoFFight` is 1 and the others turn hostile. `RA#LEDGR.ITM` is a movable, droppable copy of a plain scroll. Roderick's script starts the ledger talk (`RA#PoF` 3 and `PartyHasItem("RA#LEDGR")`, timer `RA#PoFLedgerT`), which sets `RA#PoF` 4 and the journal entry; by day on the Docks at `RA#PoF` 2 he says once (`RA#PoFDay`, timer `RA#PoFDayT`) that they should come back after dark. Spawn points and their checks are in `lib/config.tpa` (`ra_q_ware_*`, `ra_q_smug*`, `ra_q_note_*`).

**Step 4, Tomas.** The Temple of Ilmater (`AR0408`) has no script in the game (the ARE header names `AR0408`), so `RA_AREA_BLOCK` creates `AR0408.BCS` from `bg2/quest/ar0408.baf`: `RA#TOMAS` is created at `ra_q_tomas_*` when `RA#PoF` is 4 to 7, Roderick is in the party, the pause guards hold and he neither exists nor is dead. His script (`tomas.baf`) starts the talk at `RA#PoF` 4; without Roderick he only answers "bring him" when clicked. `tomas.d` is Tomas's dialogue with Roderick's lines as `CHAIN` interjections of `RA#RODJ` (no `InParty` guard on them: WeiDU would add a fallback `GOTO` that the engine takes before his line). The three replies set `RA#PoFTrust` 2 (support), 1 (silence) or 0 (rebuke); all lead to where Vandermere keeps the captives (his house in the Bridge District, a cellar) and the last transition sets `RA#PoF` 5 with the journal entry. If Tomas dies first, a block in `RA#ROD.baf` sets `RA#PoF` 5 and the journal entry `@5391` (the ledger names the house); the trust stays 0. `tools/tests/dlg_flow.py` follows transitions across `RA#TOMAS.d` and `RA#RODJ.d`.

**Step 5, Vandermere's house.** *Entrance (Step 0 of the task, checked).* AR0500 (Bridge District) holds the door `Door0527` (flags 0x40, unlocked, the same as every other unlocked house door of the area; the locked ones have 0x42) and the travel region `Tran0527` (flags 0x800, the same as the ordinary houses; destination AR0527, entrance `Exit0500`), with the entrance `Exit0527` at [2948.825]. AR0527's `Tran0500` leads back to AR0500, its `Tran0528` to the cellar (AR0528 `Exit0527`), and AR0528's `Tran0527` back up (AR0527 `Exit0528`). Nothing is locked and no region is inactive, so no block unlocks or activates anything. The AR0500 script has no reference to either house. The map note (`bg2/quest/ar0500q.baf`, once, `RA#PoFHouseNote`, from `RA#PoF` 5) sits on the region at `ra_q_house_note_*`.

AR0527 and AR0528 have an empty script slot in their ARE headers and no actors: `RA_AREA_BLOCK` writes the area name into the header and creates `AR0527.BCS` and `AR0528.BCS` (both listed as new files; the two AREs are listed as `# patched:`). AR0528.ARE holds no gold: the reward gold is paid by script (see the 6 to 7 block below), not put in a container. All spawn points are in `lib/config.tpa` (`ra_q_vgrd*`, `ra_q_vmage_*`, `ra_q_vandr_*`, `ra_q_capt*`) with the checks written beside them (search map index 7 on a whole 3 x 3 neighbourhood, distances to containers, regions, entrances and the trap region `Trap01`).

*Ground floor* (`ar0527.baf`): at `RA#PoF` 5 with Roderick in the party and outside chapters 4 and 5, two blocks create the guards and the mage once: before Chapter 6 `RA#VGRD1-2` and `RA#VMAGE`, from Chapter 6 `RA#VGRB1-3` and `RA#VMAGB` (four levels up, a quarter more HP, one more guard); each sets `RA#PoFTier` from the chapter, sets `RA#PoFHouse` and carries `!Exists`/`!Dead` for all seven stems so a tier-1 wave can never follow a tier-0 one. They are enemies (EA 255) and fight at sight (`vgrd.baf` -> `RA#VGRD.BCS`; the mage casts Slow, Confusion on tier 1, Flame Arrow and Magic Missile).

*Cellar* (`ar0528.baf`): the same pattern creates `RA#VANDR` (a Thief 8, neutral) and `RA#CAPT1-3` (commoners, slave animation, no dialogue) once (`RA#PoFCellar`). His script starts the talk (`RA#PoFVandT`, Roderick valid for party dialogue, party near; `no_rod` is `!IsValidForPartyDialogue("RA#ROD")` because his lines are CHAINed in) and turns him hostile if a party member hits him before the talk. `vandr.d` is his dialogue; Roderick's lines are `CHAIN` interjections of `RA#RODJ`. States: `no_rod`, `after` (`RA#PoF` 6 and up), `after_rescue` (`RA#PoF` 5 and `RA#PoFFreed` 1, so a broken-off talk resumes there), the `first` CHAIN (meeting and bargain) and `choose`, the four replies:

1. *Rescue first*: sets `RA#PoFRedemption` and `RA#PoFFreed`; the cellar script releases the captives at once (each says a line over its head and leaves with `EscapeAreaDestroy`, `RA#PoFCaptOut` 1). Then `after_rescue` offers justice (needs `PartyHasItem("RA#LEDGR")`), vengeance, or a fight (no flag besides Redemption).
2. *Justice* (needs the ledger): sets `RA#PoFJustice`, `RA#PoF` 6, and Vandermere walks out (`EscapeAreaDestroy`) after a line about the guard house.
3. *Vengeance*: he surrenders, Roderick says the choice is his, sets `RA#PoFVengeance`, `RA#PoF` 6 and kills him with `Kill("RA#VANDR")` (he is neutral and surrendered, so no fight is relied on); a block in `RA#ROD.baf` gives Roderick one line when he is dead (`RA#PoFVengLine`).
4. *Bribe*: Vandermere agrees to a sum (none is named and no gold changes hands); Roderick objects; the player may turn back to `choose` or insist (`RA#PoFBribed`, a marker only); Roderick refuses again and Vandermere attacks. `RA#PoF` 6, no outcome flag, and no Redemption.

Justice and vengeance are in separate branches; `tools/tests/dlg_exclude.py` asserts no path sets both and that the bribe branch sets none of the three. Exactly four transitions set `RA#PoF` 6, each with a journal entry. If Vandermere dies before the talk, `RA#ROD.baf` sets `RA#PoF` 6 (journal entry, no flag). Once the talk is over and he is gone or dead, the cellar script releases the captives (so after a fight they are freed after it) and `RA#ROD.baf` sets `RA#PoF` 7 when `RA#PoFCaptOut` is 1 and Vandermere is dead, gone, or `RA#PoFVengeance` is 1 (after rescue-first he may still be alive). That block is the only place the reward gold is paid: one `GiveGoldForce(2500)`, once, because every path to `RA#PoF` 7 goes through it and its `RA#PoF` 6 guard fires once; the journal entry `@5495` mentions Vandermere's strongbox. The captives are also released while he walks out after Justice (`RA#PoFJustice` 1 is the third alternative of the second release block). If Vandermere dies before the talk, two blocks set `RA#PoF` 6: `@5496` normally, `@5497` when `RA#PoFFreed` is 1 (he died after the captives were freed). `RA#PoFTier` and the globals `RA#PoFHouse`, `RA#PoFCellar`, `RA#PoFFreed`, `RA#PoFCaptOut`, `RA#PoFHouseNote`, `RA#PoFVengLine`, `RA#PoFVandT` are internal.

**Step 6 and the reward.** *Tomas* (`tomas.d`): at `RA#PoF` 7 a `CHAIN IF WEIGHT #-1` makes the closing state, which WeiDU places first in the compiled file (the decompiler shows `WEIGHT #0`), so it is tested before `again` (now `RA#PoF` 5-6), `wait7` (7, the paused or no-talk fallback) and `after` (above 7). It needs `IsValidForPartyDialogue("RA#ROD")` and the pause. Roderick reports and offers work, never repayment; the conditional transitions at the end of the chain pick the ending: `RA#PoFVengeance` 1, or `RA#PoFRedemption` 0, or `RA#PoFTrust` 0 sets `RA#PoFUnforgiven` 1 (two endings: after a killing, and the plain one), everything else is the guarded beginning ("come back and carry something; we'll see"). All three set `RA#PoF` 8 and a journal entry naming the Temple of Ilmater and Voss's Sea's Bounty. His script (`tomas.baf`) starts both talks (4 and 7) with `IsValidForPartyDialogue("RA#ROD")` and range 18. A dead Tomas at `RA#PoF` 7 is closed by a block in `RA#ROD.baf`: `RA#PoF` 8, `RA#PoFUnforgiven` 1, journal `@5622`. *Voss* (`voss.d`): the first-meeting states now carry the pause (`wait1` answers in chapters 4-5), `reward` (`RA#PoF` 8, before `again` and `after`, which now starts at 9) asks, Roderick answers in a `CHAIN` of `RA#RODJ` (`rw_h`, or `rw_u` after Unforgiven: the boy is alive, where he is is Tomas's to tell), Voss offers the sword (`rw_forge_in`: a smith who owes him more than money; no smith NPC) and `rw_give` does everything in one transition: `DestroyItem("RA#LIE2")` on Player1-6 through `ActionOverride` (so a sold or lost sword cannot block the reward, and no second Honest Lie is left), `ActionOverride("RA#ROD",CreateItem("RA#LIE3",0,0,0))` and `ActionOverride("RA#ROD",EquipMostDamagingMelee())`, so the sword is made and equipped in Roderick's own queue, `AddexperienceParty(24000)` once, `RA#PoF` 9 and `AddJournalEntry(@5660,QUEST_DONE)`. A dead Voss at `RA#PoF` 8 is closed by a block in `RA#ROD.baf` with the same actions (journal `@5661`). The 2500 gold is paid in step 5 (the 6 to 7 block), not here. `RA#LIE3.ITM` is built in `lib/quest.tpa` by copying `RA#LIE2` (enchantment 3, THAC0 and damage +3 in the melee header, opcode 37 parameter 1 = 2, the Luck header's charges = 2, opcode 319 limit to `RA#ROD` kept). `tools/tests/dlg_order.py` asserts the order in which the start states are tested (it reads `WEIGHT`); `bg2-checks.sh` runs the item test (`lie_check`) for both swords and the pause rule for every block of `RA#ROD.BCS` and of the area scripts that names an `RA#PoF` global.

## The Docks scene

Spawn: `bg2/baf/spawn.baf` is added to the top of the Docks script by `RA_AREA_BLOCK` (area `AR0300`; the script name is read from the ARE header, and created if the area has none). It creates the two collectors and then Roderick, once, behind `RA#Spawned`, from `CHAPTER > ra_ch_1`, so a game that is already past the start of Chapter 2 still gets him on the first visit. Hobb's script (`debt.baf`) starts `RA#DEBT` when the party is near. Roderick's override script (`RA#ROD.baf`) holds the end of the scene (it is the only script that sees the collectors die or leave): outcomes 1, 2, 3 and 6 run on in the same conversation; after a fight (4) he opens his own conversation; after a walk-away (5) he waits.

Recruitment sets `RA#Recruit` to 1-6; `RA#Scene` reaches 5 when both collectors are dead or gone. `JoinParty()` is called in `rod_accept`, never earlier. His `CRE` has no default script (`DPLAYER2` would start the leave-party dialogue on any creature outside the party); the engine sets it when he joins.

## Dismissal

`RA#RODP` (SoA) and `RA#R25P` (ToB): wait here (not in Chapters 4 and 5, where the party cannot come back), or go back to the Sea's Bounty (`MoveGlobal` to `AR0313`, `ra_wait_x`, `ra_wait_y`). `RA#KickedOut` is 1 while he waits. Rejoining sets it to 0 and calls `JoinParty()`.

## Banter engine

Banters with Elara, with Isolde and the three-way ones are `CHAIN`s opened from a banter file, in a fixed order by a counter (`RA#BElara`, `RA#BIsolde`, `RA#BTrio`). Every opening line carries one trigger macro (`ra_belara_when`, `ra_bisolde_when`, `ra_btrio_when` in `lib/bg2.tpa`): both in the party, valid for party dialogue, awake, `CombatCounter(0)`, `!See([ENEMY])` and the real-time timer expired; and one action macro (`ra_*_next`: increment the counter and restart the timer, `ra_banter_delay` seconds). Who opens alternates: Roderick's openers are in `RA#RODB`, the partner's are appended to her banter file with `CHAIN`.

- Elara and Isolde are in the party under `%ra_elara_dv%` and `%ra_isolde_dv%` (`ED#E2`/`IS#I2` on BG2:EE, `ED#ELARA`/`IS#ISOL` on EET).
- Banter 12 of each pair also waits for the romance or for the chapter after Chapter 3.
- Banter N of the three-way set needs both pair counters above 1, 4, 7 and 10.
- A Roderick that is not in the party plays none of them.
- Elara and Isolde globals are read only. The checks grep the sources for writes.

They compile only if `ED#E2B.DLG` and `IS#I2B.DLG` exist at install time (`FILE_EXISTS_IN_GAME`); otherwise the installer prints a note (`@8`, `@9`, `@10`). The installer must run after the other mods' installers for this reason, and a reinstall adds them later.

## Friendship talks: engine

The twelve talks (`bg2/dlg/friendship.d`, appended to `RA#RODJ` after the quest's talks; text `tra/english/friendship.tra`) are driven by a counter and a real-time timer, with the raise and start blocks at the end of `bg2/baf/RA#ROD.baf`.

| Global | Kind | Set by | Read by |
|---|---|---|---|
| `RA#Friend` | counter: talk n is ready at 2n-1, the even value after it means "waiting for the timer", 24 = done | the raise blocks (`IncrementGlobal` 1), the skip blocks (2), every reply of a talk's opening state (`ra_friend_next`) | every friendship state and block |
| `RA#FrTimer` | real-time timer, `ra_friend_delay` seconds (`lib/config.tpa`, 2700) | the first-timer block, `ra_friend_next`, and the four places that unlock talk 7 or 8 (below) | the raise blocks |
| `RA#FrTimerOn` | latch for the first timer: an unset real-time timer counts as expired | the first-timer block | the first-talk block |
| `RA#FrGap` | real-time timer, 300 seconds | every quest talk start block of `RA#ROD.baf`, and the friendship start block itself | the friendship start block |
| `RA#FrSupport` | 0/1 | talk 7 (support) | talks 4, 7, 12 |
| `RA#FrFamily` | 0/1 | talk 5 (hear him out) | none yet (ToB, epilogue) |
| `RA#FrMocked` | 0/1 | talk 4 and talk 7 (the mocking reply, only while `RA#FrSupport` is 0) | talk 12 |
| `RA#FrHeritage` | 0, 1 (open) or 2 (shut him out) | talk 6 | none yet |
| `RA#PoFTomasLost` | 0/1 quest global, 1 when Tomas died before the talk | the quest block of `RA#ROD.baf` that moves `RA#PoF` 4 to 5 | talk 7 |

Flow. When he is in the party in chapter 2 or later and `RA#Friend` is 0, one block sets `RA#FrTimerOn` and starts `RA#FrTimer`. Once the timer has run out, a raise block adds 1 to the counter (one block per talk: waiting value 0, 2, ... 22; some carry the talk's gate, see the table). A start block, which repeats every round while the counter is odd, calls `StartDialogueNoSet(Player1)` when both can talk (`IsValidForPartyDialogue`), nobody sleeps, `CombatCounter(0)`, no enemy in sight, `RA#FrGap` has run out and the chapter is not above `ra_ch_7`. Every reply of a talk's opening state carries `%ra_friend_next%`: add 1 to the counter and restart `RA#FrTimer`, so the counter is even again and a broken-off talk (no reply picked) stays odd and starts again. No reply makes him leave the party, and none offers a romance. Every friendship state carries `!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)`: EET merges `RA#R25J` into `RA#RODJ` and the talks must not fire in Throne of Bhaal.

Priority with the quest. The friendship blocks sit below every quest block in `RA#ROD.baf`, so in a round where both are ready the quest talk wins. No friendship talk follows a quest talk at once, by three rules:

- Every quest talk start block sets `RA#FrGap` (300 seconds), and the friendship start block waits for it. The friendship start block sets it too, so a start the engine dropped is retried after the gap.
- Talks 7 and 8 unlock when the quest reaches `RA#PoF` 5 and 9. The four places that do this (the `done` state of `bg2/quest/tomas.d`, the Tomas-dead block of `RA#ROD.baf`, `rw_give` of `bg2/quest/voss.d`, the Voss-dead block of `RA#ROD.baf`) also restart `RA#FrTimer`, so the unlocked talk waits a full `ra_friend_delay`, not whatever was left of the old timer.
- The friendship start block calls `StartDialogueNoSet(Player1)`, which opens `RA#RODJ`, and the quest's states come first there. The block therefore carries the exact negation (one `OR` each) of the trigger of the letter talk (`q1_cold` / `q1_warm`: `RA#PoF` 0, timer on, `RA#PoFStart` expired, chapter 2 or later, not chapters 4 and 5), of the Docks remark (`q3_day`) and of the ledger talk (`q3_ledger`), so it never opens one of them. The quest's own start blocks do that. A friendship talk can wait for the letter talk, which needs a city, so a player who never sees the letter in a city waits too.

| Talk | `RA#Friend` | Gate | Subject | Sets |
|---|---|---|---|---|
| 1 | 1 | chapter 2 or later | why he adventures | |
| 2 | 3 | | curiosity about the protagonist | |
| 3 | 5 | | who he failed with; 15 opening states, by the woman in the party | |
| 4 | 7 | | his rules as a thief | `RA#FrMocked` (mocking reply) |
| 5 | 9 | `RA#PoF` 1 or more | his family | `RA#FrFamily` (hear him out) |
| 6 | 11 | chapter 3 or later | the heritage | `RA#FrHeritage` 1 or 2 |
| 7 | 13 | `RA#PoF` 5 or more | what he held back from Tomas; 2 opening states on `RA#PoFTomasLost` | `RA#FrSupport` or `RA#FrMocked` |
| 8 | 15 | `RA#PoF` 9 | the cellar's aftermath; 5 opening states on the quest outcome | |
| 9 | 17 | | whose romance; 7 opening states | |
| 10 | 19 | chapter 4 or later and `RA#PoF` 9 | what freedom means now | |
| 11 | 21 | chapter 6 or later | loyalty | |
| 12 | 23 | chapter 6 or later | the future; 3 opening states on `RA#FrSupport` / `RA#FrMocked`; then the counter is 24 | |

Skip rule. From chapter 6 a talk whose gate is not met does not wait: a skip block adds 2 (no timer, nothing is said), so the chain is never blocked by a gate. It covers talks 5, 7, 8 and 10 (waiting values 8, 12, 14, 18).

Talk 3 has a variant per woman in the party, in the order Elara (after her banter 3), Isolde (after her banter 3), Jaheira, Aerie, Viconia, Mazzy, Nalia, Neera, Hexxat, then none; Elara, Isolde, Jaheira, Aerie and Viconia have a "backed off" variant when her romance with the protagonist is active. Talk 8 has five outcome variants. Talk 9 reads the protagonist's romance in the order Elara, Isolde, Jaheira, Aerie, Viconia, Anomen, none. Talk 12 varies on the flags. Details below.

Two settings: `ra_friend_delay` (2700, in `lib/config.tpa`) and the chapter helpers `ra_ch_3_less`, `ra_ch_4_less`, `ra_ch_6_less`, `ra_ch_7` (`lib/platform.tpa`).

## Friendship talks 3 and 4

Talk 3 (`RA#Friend` 5, `bg2/dlg/friendship.d`) has 15 opening states with mutually exclusive triggers: one per woman in the party (Elara, Isolde, Jaheira, Aerie, Viconia, Mazzy, Nalia, Neera, Hexxat; the first one in that order wins), a second "backed off when he saw where her eyes went" state for five of them, and the none-in-party state. Each state carries the negation of every earlier woman's selection. The selections are the `ra_fr_<name>_sel` / `_not` / `_rom` / `_norom` variables in `lib/bg2.tpa`; `_not` is one `OR(n)` so that a later state can carry it. Elara's and Isolde's selection also needs `RA#BElara` / `RA#BIsolde` above 2 (each refused him in banter 3, which sets the counter to 3) and their banter file; without the file their variables are `False()` and the negations `True()`, so no `ED#` or `IS#` trigger is compiled outside the two women's own states. Replies and follow-ups are shared between the variants; only the opening line differs. `tools/tests/friend_checks.py variants` samples random worlds on the decompiled dialogue and `variants-src` does the same on the source with the banter files present and missing.

Talk 4 (`RA#Friend` 7): the mocking reply exists twice with the same text. Under `Global("RA#FrSupport","GLOBAL",0)` it sets `RA#FrMocked` 1; under the negation it sets nothing. The check `friend_checks.py mock` pins this, and `dlg_exclude.py` shows no path of it sets `RA#FrSupport`.

## Friendship talks 5-8 and the chapter 6 skip

The gates of talks 5-8 are in the raise blocks of `bg2/baf/RA#ROD.baf` (waiting values 8, 10, 12, 14): talk 5 needs `RA#PoF` above 0, talk 6 chapter 3 or later (`%ra_ch_3_less%`), talk 7 `RA#PoF` above 4, talk 8 `RA#PoF` 9. These blocks name `RA#PoF` but are not quest blocks: they run in every chapter (no pause in chapters 4 and 5), and the quest-block tests in `bg2-checks.sh` and `friend_checks.py order` leave out blocks that name `RA#Friend`.

Skip: in chapter 6 or later (`GlobalGT("CHAPTER","GLOBAL",%ra_ch_6_less%)`) a waiting value whose talk gate fails goes up by 2 without a talk: 8 when `RA#PoF` is 0, 12 when below 5, 14 when below 9. Each condition is the exact negation of its raise gate, and no timer is read. Talk 10's skip (18) is in the same group: chapter 6 or later and `RA#PoF` below 9 (the negation of its raise gate, chapter 4 or later and `RA#PoF` 9, once chapter 6 is reached). There are four skip blocks in all (8, 12, 14, 18), and no raise block for 24.

Flags: talk 5's "hear him out" reply sets `RA#FrFamily` 1. Talk 6's open reply sets `RA#FrHeritage` 1 and the shut-out reply 2; a third reply sets nothing. Talk 7 is the private look back after the Tomas scene: it does not repeat the confession (that he suspected the job, took the money, and that the rent was behind: `quest.tra` @5314) but what he held back, that the night he was paid was a happy one. If Tomas died before the talk, the quest block of `RA#ROD.baf` that moves `RA#PoF` 4 to 5 also sets `RA#PoFTomasLost` 1 (a quest global, in CROSSMOD.md: no confession was made), and talk 7 has two opening states split on `RA#PoFTomasLost` 0 / 1; the second one is the same look back, told for the first time to the protagonist. Both have the same flag rules. Its support reply sets `RA#FrSupport` 1; the cold reply exists twice with exclusive triggers and sets `RA#FrMocked` only while `RA#FrSupport` is 0 (as in talk 4). `friend_checks.py setters` and `mock ... 13 support` pin this, and `dlg_exclude.py` shows no path sets two of the flags.

Talk 8 has five opening states on RA#Friend 15: Justice 1 (carries Vengeance 0) forgiven or not (`RA#PoFUnforgiven` 0 / 1), Vengeance 1 (one state: `tomas.d` always sets Unforgiven 1 after vengeance, so the text does not name Tomas's answer), and neither forgiven or not. Replies and follow-ups are shared by outcome. The text says nothing about what became of Vandermere after he walked out, or how he died when neither flag is set (the quest only knows he is dead or gone). `friend_checks.py variants` samples random worlds with the three outcome flags kept to 0 or 1 (`BOOL`).

### Verified against the game files (the Steam BG2:EE install)

Read from the CRE script-name field (0x280) of every creature in the key file, and from the decompiled `BALDUR`, `AERIE`, `JAHEIRA`, `VICONIA` scripts. All hold, so none was dropped:

| In `friendship.d` | Script name in the CRE | CRE files |
|---|---|---|
| `Jaheira` | `jaheira` | JAHEIR7, 8, 11, 12 |
| `Aerie` | `Aerie` | AERIE6, 7, 9, 10, 11 |
| `Viconia` | `Viconia` | VICONI6, 8, 9, 11, 13 |
| `Mazzy` | `Mazzy` | MAZZY8, 9, 11, 12 |
| `Nalia` | `nalia` | NALIA8, 10, 11, 13, 15 |
| `Neera` | `NEERA` | neera8, 10-13 |
| `Hexxat` | `hexxat` / `HEXXAT` | ohhex8-13, 15 |

Script names compare without regard to case. Romance globals `JaheiraRomanceActive`, `AerieRomanceActive`, `ViconiaRomanceActive` are set to 1, 2 and 3 by the vanilla scripts: 1 and 2 are active (as the spec says), 3 is a romance that ended, 0 is none. `AnomenRomanceActive` has the same values (verified in Task 4 by decompiling `ANOMEN`, `ANOMENJ`, `ANOMENP` and `BANOMEN` with `tools/weidu/weidu` from a scratch folder: the scripts set 1, 2 and 3, and test 0 to 3). Elara's and Isolde's romance globals (`ED#E2RomActive`, `IS#I2RomActive`) are read with value 1 only. Neera and Hexxat are in the base BG2:EE game; on a game without them `InParty("Neera")` is simply false.


## Friendship talks 9-12

Raise gates (waiting values 16, 18, 20, 22): talk 9 only the timer; talk 10 chapter 4 or later (`%ra_ch_4_less%`, new in `lib/platform.tpa`) and `RA#PoF` 9; talks 11 and 12 chapter 6 or later (`%ra_ch_6_less%`). Talk 12 has no gate of its own beyond that: talk 11 comes first because the counter says so. After talk 12 the counter is 24, and no block reads 24.

Talk 9 (`RA#Friend` 17) has seven opening states, first match wins, made exclusive by negating every earlier one: Elara (`ED#E2RomActive` 1), Isolde (`IS#I2RomActive` 1), Jaheira, Aerie, Viconia, Anomen (the vanilla globals at 1 or 2) and none. The romance is the protagonist's own, and the partner need not be in the party (nothing tests `InParty`), so the text states only what he has seen and never places or names the partner in the shared replies and answers, which the six romance states share. The Elara and Isolde conditions are the `ra_fr_elara_love` / `_nolove` and `ra_fr_isolde_love` / `_nolove` variables of `lib/bg2.tpa`: `False()` and `True()` when `ED#E2B.DLG` / `IS#I2B.DLG` is missing, so no `ED#`/`IS#` trigger compiles outside their own states (`friend_checks.py variants-src ... 17`, present and missing). The Jaheira, Aerie and Viconia conditions are talk 3's `_rom` / `_norom`; Anomen's are `ra_fr_anomen_rom` / `_norom`. The five female-partner openings tease about the protagonist's luck with women; the Anomen opening has no such tease. Romances from other mods are "none".

Talk 10 (`RA#Friend` 19) has one state and does not depend on the quest outcome or on his parents being alive; the workshop is a half-joke. Talk 11 (21) has one state and names nothing of Spellhold beyond "something was taken". Talk 12 (23) has three opening states with the same text but for one sentence: `RA#FrSupport` 1, `RA#FrMocked` 1 with `RA#FrSupport` 0, or both 0, exclusive and exhaustive (`BOOL` in `friend_checks.py` keeps both flags to 0 or 1). Their replies and answers are shared. No reply of talks 9-12 sets a flag, and `bg2-checks.sh` pins that on the source.

## Throne of Bhaal

- **BG2:EE (component 1).** `fatesp.d` adds his name to the Fate Spirit's list, and, for a Roderick dismissed in ToB (`RA#Summoned 2`, `RA#KickedOut 1`), moves him to the pocket plane. `ar4500.baf` creates `RA#RODT` at the vanilla point `[1999.1218]` once `RA#Summoned` is 1. `RA#RODT` has the same script name, so every global and `Dead()` check carries on. `PDIALOG`/`INTERDIA` rows from component 0 are rewritten with the 25-columns.
- **EET (component 2).** `lib/eet.tpa` writes the rows (`PDIALOG`, `25DIALOG`, `INTERDIA`, `25BANTER`, one row key `RA#ROD`). 25DIALOG has no override-script column, so a Roderick carried over from SoA is moved onto `RA#ROD25` by a block on top of `RA#ROD.BCS` (`rod_switch.baf`), when the chapter is above `ra_ch_7`. `eet_fatesp.d` and `eet_ar4500.baf` move the Roderick who exists (wherever he waits) to his own point in the pocket plane (`ra_plane_x`, `ra_plane_y`; the vanilla point is where Elara stands on EET), and create `RA#RODT` only if he was never created.
- **Order.** `RA#R25J` is merged into `RA#RODJ` by `EET_end`. Install before `EET_end` (the EET component refuses otherwise).
- **No ToB content.** `RA#R25J` and `RA#R25B` hold one unreachable state each.

## EET notes

- Chapter numbers on EET are SoA chapter n + 12 (`ra_ch_<n>` in `lib/platform.tpa`).
- Area names are the same on EET (`AR0300`, `AR0313`, `AR4500`).
- The script name of Elara and Isolde differs on EET (see `platform.tpa`).
- A creature's voice is a BG2 `CHARSND.2DA` column on every platform.
- The tables are written in one place (`eet.tpa`) because `bg2.tpa` and `tob.tpa` write the BG2:EE rows only `ACTION_IF NOT is_eet`.

## Settings

`lib/config.tpa`: spawn point and facing for Roderick and the two collectors, the point inside the Sea's Bounty, the EET pocket plane point, the bribe (300), the Charisma needed to persuade (14), the banter delay (1200 seconds) and the voice (`MALE2`).

### Spawn point checks

Every new point is checked against the area's search map (`<AREA>SR.BMP`; one cell is 16 x 12 px, walkable is palette index 7), the ARE actors, entrances, regions and doors, and the other mods' points in the same area. The numbers are in the comments of `lib/config.tpa`. For a point in an area that has no vanilla script, read the script name from the ARE header at 0x94 and create it if missing (`RA_AREA_BLOCK` does this).

## Testing

`tools/tests/` holds the check scripts. Each takes a game folder and runs against the installed mod, which it installs and uninstalls itself:

```bash
tools/tests/check-install.sh "GAME_DIR" tools/tests/bg2-files.txt  tools/tests/bg2-checks.sh   # component 0
tools/tests/check-install.sh "GAME_DIR" tools/tests/tob-files.txt  tools/tests/tob-checks.sh   # components 0 and 1
tools/tests/check-install.sh "EET_DIR"  tools/tests/eet-files.txt  tools/tests/eet-checks.sh   # EET component 2
```

`check-install.sh` installs, checks the file list (a `# patched:` line must have the same SHA-1 before install and after uninstall), runs the check script, and uninstalls. The check scripts compile every `.tp2`, `.d` and `.baf`, check the `.tra` references, decompile the installed resources, and assert the guards, the outcomes, the banter order and speakers, and the creature fields. The Python helpers (`banter_states.py`, `banter_speakers.py`, `trio_states.py`, `dlg_outcomes.py`, `cre.py`, `cre_fx.py`, `baf_blocks.py`) read decompiled files.

To install by hand in a game folder:

```bash
tools/dev-install.sh "GAME_DIR" [install|uninstall|reinstall]
```

On EET it uninstalls `EET_end` first and puts it back at the end. Test on a clone of the game, not the shared install, and use a new game for the playthrough.

### In-game checklist

- The Docks in Chapter 2: the three of them stand where the config says. Each of the six outcomes, then recruit, dismiss (wait here and go back), rejoin.
- A save that was already past Chapter 2 gets him on the first visit.
- The banters in order, with Elara, with Isolde and with both.
- The friendship talks: `CLUAConsole:SetGlobal("RA#Friend","GLOBAL",N)` with N odd jumps to a talk (see the walkthrough). Talk 3 for each woman and the "backed off" variants, talk 7 with Tomas dead, talk 8 and talk 9 variants, the Chapter 6 skip, and talks 11 and 12 in Chapter 6.
- ToB: the Fate Spirit brings him; dismiss and rejoin; on EET he is carried along, and if dismissed the Fate Spirit moves him.
- Uninstall: the patched files are restored.

## Release

`tools/package.sh` builds `dist/RA_Roderick-VERSION.zip` from `HEAD`: the mod folder (with `README.md`, `CROSSMOD.md`, `WALKTHROUGH.md` and `Roderick.png`), `setup-RA_Roderick` and `setup-RA_Roderick.command` for macOS, `setup-RA_Roderick.exe` for Windows, and `WeiDU-COPYING`. Commit first: the script refuses a dirty tree. The tag and the GitHub release wait for the author's playthrough. The version is `v0.2.0`, from `VERSION` in the tp2.

Portraits: `python3 tools/make_portraits.py` makes the three BMPs (210x330, 169x266, 54x84, 24-bit) from `Roderick.png`.
