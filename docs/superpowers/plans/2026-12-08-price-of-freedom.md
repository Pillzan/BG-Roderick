# The Price of Freedom Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add Roderick's personal quest *The Price of Freedom* to the SoA part of the mod (component 0 on BG2:EE, component 2 on EET): five steps in Athkatla, two fights, four outcome flags, and The Honest Lie +3 as the reward.

**Architecture:** One new include, `RA_Roderick/lib/quest.tpa`, called at the end of `lib/bg2.tpa` (so EET's component 2 gets it too). Quest files live in `RA_Roderick/bg2/quest/` (`*.d`, `*.baf`) and `tra/english/quest.tra`. Area blocks go in through the existing `RA_AREA_BLOCK`; creatures through a new `RA_QUEST_CRE` modelled on `RA_DEBT_CRE`. Each task adds files and assertions to the existing `tools/tests/bg2-checks.sh` / `eet-checks.sh` and runs `tools/tests/check-install.sh`.

**Tech Stack:** WeiDU v251 (TP2, D, BAF, TRA), POSIX sh tests with the existing Python helpers (`dlg_outcomes.py`, `baf_blocks.py`, `cre.py`).

**Spec:** `docs/superpowers/specs/2026-12-08-price-of-freedom-design.md` (read the "Settled after the builder check" section: it overrides the earlier text where they differ). Voice and backstory: `docs/character-design.md` sections 6, 7 and 9.

## Global Constraints

- Prefix `RA#` on every new resource and global. All player-visible text in `RA_Roderick/tra/english/quest.tra`, numbers `@5000`–`@5999`; none in `.tpa`, `.d` or `.baf`. The existing duplicate-@ check must stay green.
- Patch vanilla files in place (`EXTEND_TOP` via `RA_AREA_BLOCK`, `APPEND`); never overwrite. Uninstall restores every patched file (`# patched:` lines).
- `CREATE CRE` for every new creature; vanilla animations; no portraits; no new graphics.
- Chapters only through `ra_ch_*` (EET offset +12). Add `ra_ch_2` and `ra_ch_6` to `lib/platform.tpa`.
- Never write `ED#`/`IS#` globals. Elara's and Isolde's files are not touched.
- Quest NPCs: `RA#VOSS`, `RA#TOMAS`, `RA#VANDR`; enemies `RA#SMUG1`–`RA#SMUG4` (Docks), `RA#VGRD1`–`RA#VGRD2`, `RA#VMAGE` (house); captives `RA#CAPT1`–`RA#CAPT3`. Items `RA#LEDGR.ITM`, `RA#NOTE1.ITM`, `RA#LIE3.ITM`.
- Globals (all GLOBAL scope): `RA#PoF` progress 0–9 (table below), `RA#PoFTrust` 0/1/2, `RA#PoFTier` 0 (before Chapter 6) / 1 (Chapter 6+), `RA#PoFRedemption`, `RA#PoFJustice`, `RA#PoFVengeance`, `RA#PoFUnforgiven` (0/1 each), timer `RA#PoFStart` (RealGlobalTimer is NOT used; game-time `SetGlobalTimer` of 2 days = `TWO_DAYS`).
- Areas: Voss in AR0313 (Sea's Bounty), smugglers on AR0300 at night, Tomas in AR0408 (Temple of Ilmater, Slums), Vandermere in AR0527 (ground floor) and AR0528 (cellar). Every spawn point checked against the area's `SR.BMP`, actors, doors and entrances; write the coordinates into `lib/config.tpa` as `ra_q_*` settings.
- Reward: `RA#LIE3` (+3 short sword, +10 Open Locks, +2 saves vs. spell, Luck 2/day, usable only by `RA#ROD` via opcode 319 like `RA#LIE2`), 2500 gold, 24000 party XP once.
- Pause: no quest block fires in Chapters 4–5 or while Roderick is out of the party; quest NPCs answer "bring Roderick" without him.
- Every journal entry names its location. Use `AddJournalEntry(@n,QUEST)` and `QUEST_DONE` on completion.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Work on branch `feat/quest`.
- Tests: BG2:EE on the Steam install, EET on `~/Games/EET/bg2ee-roderick` (both have Elara v0.10.0 and Isolde v0.6.0 installed first). Never touch `~/Games/EET/bg2ee`.

`RA#PoF` values:

| Value | Meaning | Set by |
|---|---|---|
| 1 | Roderick told the party about the letter; Voss spawned in AR0313 | Task 1, Roderick's joined talk |
| 2 | Voss gave the warehouse lead | Task 1, Voss |
| 3 | Smugglers spawned on AR0300 | Task 2, AR0300 block |
| 4 | Party has the ledger; Tomas spawned in AR0408 | Task 2, Roderick's script |
| 5 | Tomas talk done; house actors ready | Task 3, Tomas |
| 6 | Vandermere's cellar talk done | Task 4, Vandermere |
| 7 | Captives freed, house done | Task 4 |
| 8 | Tomas closing talk done | Task 5 |
| 9 | Reward given; quest done | Task 5, Voss |

## Review Focus

- **Roderick leaves mid-quest:** dismissed at `RA#PoF` 3–7, the quest must resume when he rejoins and no spawn may duplicate. Test in Task 5: every spawn block has a `RA#PoF` value guard plus `!Exists`/`Dead` guard; a check asserts each spawn block's guard.
- **Quest NPC killed:** Voss killed before talking → `RA#NOTE1` on his body carries the lead; Tomas killed → the ledger already names the house; Vandermere killed before talking → captives still freed. Test in Tasks 1, 3, 4: the death branches exist in the area/creature scripts (`baf_blocks.py` assertions).
- **Arriving at the Docks by day:** smugglers only spawn at night; Roderick says to come back after dark once. Test in Task 2.
- **Ledger never picked up:** the carrier drops it on death (item flag not "undroppable"; in the CRE inventory), and if the party leaves without it, it stays on the ground. Test in Task 2: `RA#SMUG1.CRE` carries `RA#LEDGR` in a droppable slot.
- **Chapter 6 arrival:** fights spawned in Chapter 6+ use tier 1 (stronger stats, one more enemy). Test in Tasks 2 and 4: both tiers exist and the spawn blocks branch on `RA#PoFTier`.

---

### Task 1: Quest skeleton, the letter (Step 1) and Voss (Step 2)

**Files:**
- Create: `RA_Roderick/lib/quest.tpa`, `RA_Roderick/bg2/quest/rod_quest.d` (APPENDs to `RA#RODJ`), `bg2/quest/voss.d` (`RA#VOSS.DLG`), `bg2/quest/ar0313.baf`, `RA_Roderick/tra/english/quest.tra`
- Modify: `lib/bg2.tpa` (INCLUDE quest.tpa at the end), `lib/platform.tpa` (`ra_ch_2`, `ra_ch_6`), `lib/config.tpa` (`ra_q_voss_x/y/face`), `bg2/baf/RA#ROD.baf` (start block)
- Test: `tools/tests/bg2-files.txt`, `bg2-checks.sh`, `eet-files.txt`, `eet-checks.sh`

**Interfaces:**
- Produces: `RA_QUEST_CRE` in `quest.tpa` (`INT_VAR name_ref level xp hp thac0 ac str dex con` and `STR_VAR stem dlg_file script weapon armor items`; same CRE layout as `RA_DEBT_CRE`, plus up to four extra inventory items from a space-separated `items` list); the start block in `RA#ROD.BCS`; `RA#VOSS.DLG`; `RA#NOTE1.ITM`.

- [ ] **Step 1:** Add to `bg2-files.txt`/`eet-files.txt`: `RA#VOSS.CRE`, `RA#VOSS.DLG`, `RA#NOTE1.ITM`, `# patched: AR0313.BCS`. Add checks: `RA#ROD.BCS` has a block with `Global("RA#PoF","GLOBAL",0)`, `GlobalGT("CHAPTER","GLOBAL",<ra_ch_2 - 1>)`, `GlobalTimerExpired("RA#PoFStart","GLOBAL")`, `InParty("RA#ROD")`, `!ActuallyInCombat()`; the joined talk sets `RA#PoF` to 1 and adds a journal entry; `AR0313.BCS` spawns `RA#VOSS` only at `RA#PoF` 1 with `!Exists("RA#VOSS")` and `!Dead("RA#VOSS")`; `RA#VOSS.DLG` has six first-meeting states keyed on `RA#Recruit` 1–6, each reaching a transition that sets `RA#PoF` 2; `RA#VOSS.CRE` carries `RA#NOTE1` in inventory; a `RA#VOSS` death block sets `RA#PoF` 2 when the party picks up `RA#NOTE1`. Run `check-install.sh` on BG2:EE. Expected: FAIL.
- [ ] **Step 2:** Implement. The timer `RA#PoFStart` is set to `TWO_DAYS` the first time Roderick is in the party with `RA#PoF` 0 (a separate block in `RA#ROD.baf`). The letter talk and its four beats come from spec Step 1; Voss's lines from spec Step 2 and "Settled" (recruitment line per outcome; outcome 2 owns up to the crooked ledger). Without Roderick in the party, Voss says one line asking for him and ends.
- [ ] **Step 3:** Run `check-install.sh` on BG2:EE and EET. Expected: PASS both.
- [ ] **Step 4:** Commit `feat: quest start, the letter and Voss`.

### Task 2: Fight 1 at the Docks warehouse (Step 3)

**Files:**
- Create: `bg2/quest/ar0300q.baf`, `bg2/quest/smug.baf` (`RA#SMUG.BCS`), `bg2/quest/smug.d` (`RA#SMUG.DLG`, one exchange then `Enemy()`)
- Modify: `lib/quest.tpa` (CREs `RA#SMUG1`–`RA#SMUG4` in two tiers, `RA#LEDGR.ITM`), `lib/config.tpa` (`ra_q_ware_x/y` and four spawn points), `bg2/baf/RA#ROD.baf` (daytime remark at `RA#PoF` 2 when in AR0300 by day, once; ledger block), `bg2/quest/rod_quest.d`
- Test: `bg2-files.txt`, `bg2-checks.sh`, `eet-*`

**Interfaces:**
- Consumes: `RA_QUEST_CRE`, `RA#PoF` 2.
- Produces: `RA#LEDGR.ITM`; `RA#PoF` 3 and 4; `RA#PoFTier` set at spawn.

- [ ] **Step 1:** Checks: the AR0300 block requires `Global("RA#PoF","GLOBAL",2)`, `TimeOfDay(NIGHT)`, `InParty("RA#ROD")`, sets `RA#PoFTier` from `CHAPTER` (1 if ≥ `ra_ch_6`) and `RA#PoF` 3, and creates three smugglers at tier 0 and four at tier 1; `RA#SMUG1.CRE` has `RA#LEDGR` in a droppable inventory slot; tier-1 CREs differ from tier 0 in level and HP (two variants per stem, e.g. `RA#SMUG1` and `RA#SMUG1B`); `RA#ROD.BCS` has a block on `RA#PoF` 3 + `PartyHasItem("RA#LEDGR")` that starts Roderick's ledger talk, which sets `RA#PoF` 4 and adds the Step 3 journal entry naming the Docks. `RA#PoF` 2 + `!TimeOfDay(NIGHT)` + `AreaCheck("AR0300")` gives the daytime remark once (`RA#PoFDay` 1). Run: FAIL.
- [ ] **Step 2:** Implement. Stats: tier 0 smugglers level 7–9 (two thieves, one fighter; the fourth at tier 1 is a mage with Magic Missile, Web, Stinkingcloud from vanilla spells); tier 1 adds 4 levels, +25% HP. Pick spawn points on AR0300 near a warehouse door away from the recruitment point (`ra_spawn_x/y`) and from Elara's map note; verify against `AR0300SR.BMP`. Add a map note at the warehouse (text in `quest.tra`).
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: quest fight at the Docks warehouse and the ledger`.

### Task 3: Tomas and the confession (Step 4)

**Files:**
- Create: `bg2/quest/tomas.d` (`RA#TOMAS.DLG`, Roderick's lines as `CHAIN` with `RA#RODJ`), `bg2/quest/ar0408.baf`
- Modify: `lib/quest.tpa` (`RA#TOMAS.CRE`), `lib/config.tpa` (`ra_q_tomas_x/y/face`)
- Test: `bg2-*`, `eet-*` (`# patched: AR0408.BCS`)

**Interfaces:**
- Consumes: `RA#PoF` 4.
- Produces: `RA#PoF` 5, `RA#PoFTrust` 0/1/2.

- [ ] **Step 1:** Checks: AR0408 block spawns `RA#TOMAS` only at `RA#PoF` ≥ 4 and < 8 with `!Exists`/`!Dead`; `RA#TOMAS.DLG` has three player replies in the confession state that set `RA#PoFTrust` 2 (support), 1 (silence), 0 (rebuke) and each leads to a transition setting `RA#PoF` 5 with the Step 4 journal entry naming the Temple of Ilmater in the Slums and the house in the Bridge District; a block in `RA#ROD.BCS` sets `RA#PoF` 5 when `Dead("RA#TOMAS")` at `RA#PoF` 4 (the ledger names the house). Use `dlg_outcomes.py` for the trust values. Run: FAIL.
- [ ] **Step 2:** Implement from spec Step 4 and `docs/character-design.md` Act III: Roderick confesses he suspected the job and took the money; Tomas is not a device for forgiveness. Without Roderick in the party Tomas refuses to talk.
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: quest meeting with Tomas and Roderick's confession`.

### Task 4: Fight 2 at Vandermere's house (Step 5)

**Files:**
- Create: `bg2/quest/ar0527.baf`, `bg2/quest/ar0528.baf`, `bg2/quest/vandr.d` (`RA#VANDR.DLG`), `bg2/quest/vgrd.baf` (`RA#VGRD.BCS`)
- Modify: `lib/quest.tpa` (CREs in two tiers; captives; chest contents), `lib/config.tpa` (`ra_q_*` points for both areas), `RA#ROD.baf` (Vengeance aftermath line)
- Test: `bg2-*`, `eet-*` (AR0527/AR0528 get created scripts: list them as new files `AR0527.BCS`, `AR0528.BCS`, and `# patched: AR0527.ARE`, `# patched: AR0528.ARE` for the header write)

**Interfaces:**
- Consumes: `RA#PoF` 5, `RA#PoFTier`, `RA#PoFTrust` (read only).
- Produces: `RA#PoF` 6 and 7; `RA#PoFRedemption`, `RA#PoFJustice`, `RA#PoFVengeance`.

- [ ] **Step 0 (verify):** Confirm AR0500 has a usable entrance to AR0527 (travel region or door; if the door is locked or the travel region is flagged inactive, the AR0527 or AR0500 block unlocks/activates it at `RA#PoF` 5). Record what you found in `DEVELOPMENT.md`.
- [ ] **Step 1:** Checks: AR0527 spawns two guards and the mage at `RA#PoF` 5 (tier 1: one more guard); AR0528 spawns `RA#VANDR` and three captives at `RA#PoF` 5; `RA#VANDR.DLG` offers four replies: rescue first (sets Redemption 1), hand over with the ledger (sets Justice 1; requires `PartyHasItem("RA#LEDGR")`), vengeance (Roderick kills him after surrender: sets Vengeance 1), take the bribe (sets none; Vandermere turns hostile). Rescue combines with Justice or Vengeance through a follow-up state; Justice and Vengeance are never both set (assert with `dlg_outcomes.py` that no path sets both). Justice moves Vandermere away (`EscapeAreaDestroy` after a guard line). A block sets `RA#PoF` 7 when all three captives have been freed (talked to or `RA#PoF` 6 and Vandermere gone/dead) and the captives leave. A chest in AR0528 (existing container; name it in config) gets 2500 gold. Vandermere dead before the talk → `RA#PoF` 6 with no flags. Journal entry names the Bridge District. Map note on AR0500. Run: FAIL.
- [ ] **Step 2:** Implement from spec Step 5 and "Settled".
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS, and the uninstall restores the two AREs.
- [ ] **Step 4:** Commit `feat: quest fight at Vandermere's house and the four choices`.

### Task 5: The weight of a promise (Step 6), the reward and the pause rules

**Files:**
- Modify: `bg2/quest/tomas.d` (closing state), `bg2/quest/voss.d` (closing and reward), `lib/quest.tpa` (`RA#LIE3.ITM` from `RA#LIE2.ITM`), `RA#ROD.baf`, all quest blocks (pause guard)
- Test: `bg2-*`, `eet-*`

**Interfaces:**
- Consumes: everything above.
- Produces: `RA#PoF` 8 and 9; `RA#PoFUnforgiven`; `RA#LIE3.ITM`.

- [ ] **Step 1:** Checks: Tomas's closing state at `RA#PoF` 7 sets `RA#PoF` 8 and, when `RA#PoFVengeance` 1 or `RA#PoFRedemption` 0 or `RA#PoFTrust` 0, sets `RA#PoFUnforgiven` 1 (assert with `dlg_outcomes.py`); Voss's closing state at `RA#PoF` 8 gives `RA#LIE3` to Roderick (`GiveItemCreate("RA#LIE3","RA#ROD",1,0,0)`), destroys `RA#LIE2` on every party member (`ActionOverride(PlayerN,DestroyItem("RA#LIE2"))` for N 1–6), `AddexperienceParty(24000)`, sets `RA#PoF` 9 and closes the quest with `AddJournalEntry(@n,QUEST_DONE)`. If Tomas is dead at `RA#PoF` 7, a `RA#ROD.BCS` block sets `RA#PoF` 8 and `RA#PoFUnforgiven` 1. `RA#LIE3.ITM`: enchantment 3, THAC0/damage +3, Open Locks +10, save vs. spell +2, Luck 2/day ability, opcode 319 limited to `RA#ROD`; asserted with the same item test used for `RA#LIE2`. Every quest block in `RA#ROD.baf` and the area scripts has the pause guard (`OR(2) GlobalLT("CHAPTER","GLOBAL",ra_ch_4) GlobalGT("CHAPTER","GLOBAL",ra_ch_5)`) and `InParty("RA#ROD")` where it starts something; assert with `baf_blocks.py`. Run: FAIL.
- [ ] **Step 2:** Implement from spec Step 6, "Reward" and "Settled".
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: quest ending, Honest Lie +3 and pause rules`.

### Task 6: Walkthrough and docs

**Files:**
- Create: `WALKTHROUGH.md` (style of `Isolde/WALKTHROUGH.md`: overview, steps with locations, choices at a glance, "if a step does not trigger" with console commands for each `RA#PoF` step)
- Modify: `README.md` (quest section, features, link to the walkthrough), `CROSSMOD.md` (quest globals and outcome flags), `ROADMAP.md` (quest moved to Done; follow-ups found during the work), `DEVELOPMENT.md` (quest architecture, areas, globals table), `tools/package.sh` (ship `WALKTHROUGH.md`), tp2 `VERSION ~v0.2.0~` and the README zip name
- Test: `tools/package.sh` builds `dist/RA_Roderick-v0.2.0.zip` containing `WALKTHROUGH.md`

- [ ] **Step 1:** Write the docs. Every fact in the walkthrough must match the code (globals, areas, outcomes, reward).
- [ ] **Step 2:** `tools/package.sh`; `unzip -l dist/RA_Roderick-v0.2.0.zip | grep -c 'WALKTHROUGH.md\|setup-RA_Roderick.exe'` → `2`.
- [ ] **Step 3:** Full run: `check-install.sh` for bg2, tob and eet sets. Expected: PASS all three.
- [ ] **Step 4:** Commit `docs: walkthrough and docs for The Price of Freedom`, push `feat/quest`. No merge, no tag, no release (they need the author's OK).
