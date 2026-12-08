# Roderick Friendship Talks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add twelve friendship talks between Roderick and the protagonist to the SoA part of the mod (component 0 on BG2:EE, component 2 on EET), with four flags that later content can read.

**Architecture:** Isolde's engine, copied. A counter `RA#Friend` and a real-time timer `RA#FrTimer`. A raise block in `RA#ROD.baf` makes the counter odd when the timer has expired and the next talk's gate holds; a start block opens the joined dialogue when it is safe. The talks are `APPEND`ed to `RA#RODJ` from a new `bg2/dlg/friendship.d`, compiled after the quest's `rod_quest.d`. Each task adds talks plus assertions to `tools/tests/bg2-checks.sh` / `eet-checks.sh` and runs `tools/tests/check-install.sh`.

**Tech Stack:** WeiDU v251 (TP2, D, BAF, TRA), POSIX sh tests with the existing Python helpers (`dlg_reach.py`, `dlg_exclude.py`, `dlg_outcomes.py`, `baf_blocks.py`).

**Spec:** `docs/superpowers/specs/2026-12-08-friendship-design.md`. Its "Settled after the builder check" section overrides the earlier text where they differ. Voice: `docs/character-design.md` §6, §7, §10, §11, and the existing banters in `RA_Roderick/bg2/dlg/elara.d`, `isolde.d`. Engine reference: `Isolde/IS_Isolde/bg2/dlg/friendship.d` and the FRIENDSHIP TIMER / START blocks of `Isolde/IS_Isolde/bg2/baf/IS#I2.baf`.

## Global Constraints

- Prefix `RA#` on every new global. All player-visible text in `RA_Roderick/tra/english/friendship.tra`, `@6000`–`@6999`; none in `.tpa`, `.d` or `.baf`. The duplicate-@ check stays green.
- Globals (GLOBAL scope): `RA#Friend` (talk *n* ready at `2n − 1`, 24 = done), `RA#FrTimer` (real time, `ra_friend_delay` = 2700 in `lib/config.tpa`), `RA#FrGap` (real time, 300 s, set by every quest start block), `RA#FrSupport`, `RA#FrMocked`, `RA#FrFamily` (0/1), `RA#FrHeritage` (0/1/2). Set once, never cleared.
- `lib/bg2.tpa` defines `ra_friend_next` = `IncrementGlobal("RA#Friend","GLOBAL",1) RealSetGlobalTimer("RA#FrTimer","GLOBAL",%ra_friend_delay%)`. Every reply of every talk's opening state carries it. No reply leaves the counter odd.
- Every friendship state's trigger carries `!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)`. Chapters only through `ra_ch_*`.
- Start conditions (start block): `InParty(Myself)`, counter odd, `IsValidForPartyDialogue(Myself)`, `IsValidForPartyDialogue(Player1)`, `!StateCheck(Myself,STATE_SLEEPING)`, `CombatCounter(0)`, `!See([ENEMY])`, `RealGlobalTimerExpired("RA#FrGap","GLOBAL")`, then `StartDialogueNoSet(Player1)`. The friendship blocks sit below every quest block in `RA#ROD.baf`.
- Read `ED#*`/`IS#*` globals only; never write them. Elara's and Isolde's files are not touched. Elara/Isolde variants compile only when `ED#E2B.DLG` / `IS#I2B.DLG` exist (same `ACTION_IF` as the banters); otherwise their triggers are replaced by `False()` through an `EVALUATE_BUFFER` variable.
- No reply offers a romance with Roderick. No reply makes him leave. No gender checks; text about the protagonist is gender-neutral.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Branch `feat/friendship`.
- Tests: BG2:EE on the Steam install, EET on `~/Games/EET/bg2ee-roderick` (Elara v0.10.0 and Isolde v0.6.0 installed first, `EET_end` uninstalled before and reinstalled after). Never touch `~/Games/EET/bg2ee`.

Talk table (gates from the spec, with the Settled answers folded in):

| # | `RA#Friend` ready | Raise gate (besides timer) | Sets |
|---|---|---|---|
| 1 | 1 | Chapter ≥ 2 | — |
| 2 | 3 | — | — |
| 3 | 5 | — | — |
| 4 | 7 | — | `RA#FrMocked` (only if `RA#FrSupport` 0) |
| 5 | 9 | `RA#PoF` ≥ 1 | `RA#FrFamily` |
| 6 | 11 | Chapter ≥ 3 | `RA#FrHeritage` 1/2 |
| 7 | 13 | `RA#PoF` ≥ 5 | `RA#FrSupport` or `RA#FrMocked` |
| 8 | 15 | `RA#PoF` 9 | — |
| 9 | 17 | — | — |
| 10 | 19 | Chapter ≥ 4 and `RA#PoF` 9 | — |
| 11 | 21 | Chapter ≥ 6 | — |
| 12 | 23 | Chapter ≥ 6 | — |

Skip rule: in Chapter ≥ 6, a waiting value (2*n* − 2) whose talk gate fails is raised by 2 without a talk (talks 5, 7, 8, 10).

## Review Focus

- **Quest never started or stuck:** a player who ignores the quest must still reach talks 11 and 12 in Chapter 6. Test in Task 3: for each of talks 5, 7, 8, 10 a skip block exists with `GlobalGT("CHAPTER","GLOBAL",<ra_ch_6 − 1>)` and the negated gate, adding 2.
- **Talk straight after a quest talk:** every quest `StartDialogueNoSet` block also sets `RA#FrGap`. Test in Task 1: count of `StartDialogueNoSet(Player1)` blocks that are quest blocks equals the count that contain `RealSetGlobalTimer("RA#FrGap","GLOBAL",300)` (`baf_blocks.py`).
- **Two variants true at once:** talk 3 (woman list), talk 8 (outcome grid), talk 9 (romance list) and talk 12 (flags) must pick exactly one variant. Test in Tasks 2–4 with `dlg_exclude.py` on the variant transitions.
- **Elara or Isolde not installed:** the mod must install and every talk must have a reachable variant. Test in Task 2: install check on a game without them is out of reach, so assert that with the `False()` substitution the fallback variant has no Elara/Isolde trigger (grep on the decompiled state) and that `dlg_reach.py` reaches it.
- **Counter left odd:** every reply in every opening state raises `RA#Friend`. Test in Task 1 (extended by each task): `dlg_outcomes.py` asserts each opening state's replies all contain `IncrementGlobal("RA#Friend","GLOBAL",1)`.

---

### Task 1: Engine, talks 1 and 2

**Files:**
- Create: `RA_Roderick/bg2/dlg/friendship.d`, `RA_Roderick/tra/english/friendship.tra`
- Modify: `lib/config.tpa` (`ra_friend_delay` 2700, with a comment), `lib/bg2.tpa` (`ra_friend_next`, compile `friendship.d` after `lib/quest.tpa`'s dialogue compiles, so after `rod_quest.d`), `bg2/baf/RA#ROD.baf` (first-timer, raise, start blocks below the quest blocks; `RealSetGlobalTimer("RA#FrGap","GLOBAL",300)` added to every quest start block), the `RA#RODJ.d` header comment (it now has talks)
- Test: `tools/tests/bg2-checks.sh`, `eet-checks.sh`

**Interfaces:**
- Produces: `ra_friend_next`, `ra_friend_delay`; state names `ra_f<n>` for talk *n*'s opening state and `ra_f<n>_<tag>` for its follow-ups; one raise block per gate group in `RA#ROD.baf` (later tasks add their groups); one start block covering all odd values 1–23.

- [ ] **Step 1:** Add checks: `RA#RODJ.DLG` has opening states triggered on `RA#Friend` 1 and 3, each with `!GlobalGT("CHAPTER","GLOBAL",<ra_ch_7>)`; every reply in them carries the counter and timer actions; `RA#ROD.BCS` has a block that starts `RA#FrTimer` once (first time in party, Chapter ≥ 2, `RA#Friend` 0, a latch global `RA#FrTimerOn` 0 → 1); a raise block for `RA#Friend` 0 (Chapter ≥ 2) and 2; the start block with every Global Constraints start condition and `OR(12)` over 1, 3, …, 23; the start block comes after every quest block (`baf_blocks.py` order); every quest `StartDialogueNoSet(Player1)` block sets `RA#FrGap`. Run `check-install.sh` on BG2:EE. Expected: FAIL.
- [ ] **Step 2:** Implement. Talk 1 (why he adventures) and talk 2 (curiosity about the protagonist) per the spec table, 2–4 replies each, one of them curt. Plan ruling: no rollback latch. The start block retries each round while the counter is odd, as Isolde's does, which covers an interrupted start (spec "Lost start").
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS both. The uninstall restores every patched file.
- [ ] **Step 4:** Commit `feat: friendship engine and talks 1-2`.

### Task 2: Talks 3 and 4

**Files:**
- Modify: `friendship.d`, `friendship.tra`, `RA#ROD.baf` (raise values 4 and 6), `lib/bg2.tpa` (variables that are `False()` when Elara's or Isolde's mod is missing)
- Test: `bg2-checks.sh`, `eet-checks.sh`

**Interfaces:**
- Consumes: `ra_friend_next`, `%ra_elara_dv%`, `%ra_isolde_dv%`.
- Produces: `RA#FrMocked` (talk 4).

- [ ] **Step 0 (verify):** Read the vanilla script names and romance globals from the game files (CREs of Jaheira, Aerie, Viconia, Mazzy, Nalia, Neera, Hexxat; `JaheiraRomanceActive`, `AerieRomanceActive`, `ViconiaRomanceActive`, `AnomenRomanceActive` in the vanilla BCS). Drop any name that does not hold (spec "What the builder decides"). Record the result in `DEVELOPMENT.md`.
- [ ] **Step 1:** Checks: talk 3's opening (`RA#Friend` 5) leads to one variant per woman in the spec order plus the none-in-party variant. Elara's variant needs `RA#BElara` ≥ 3 and Isolde's `RA#BIsolde` ≥ 3 (each refused him in banter 3). Otherwise it falls through to the next woman. The "backed off" lines are only for Elara (`ED#E2RomActive` 1), Isolde (`IS#I2RomActive` 1), Jaheira, Aerie and Viconia (romance global 1 or 2). `dlg_exclude.py` proves exactly one variant is true for any combination. Talk 4 (`RA#Friend` 7): the mocking reply sets `RA#FrMocked` 1 only with `Global("RA#FrSupport","GLOBAL",0)` (two reply copies with exclusive triggers). Run: FAIL.
- [ ] **Step 2:** Implement per spec talks 3 and 4 and Settled items 5 and 6. The flirting is self-mocking; he respects the "no"; he never reveals private talk.
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: friendship talks 3-4`.

### Task 3: Talks 5–8 and the skip rule

**Files:**
- Modify: `friendship.d`, `friendship.tra`, `RA#ROD.baf` (raise groups for 8, 10, 12, 14; skip blocks)
- Test: `bg2-checks.sh`, `eet-checks.sh`

**Interfaces:**
- Consumes: `RA#PoF`, `RA#PoFUnforgiven`, `RA#PoFJustice`, `RA#PoFVengeance` (read only).
- Produces: `RA#FrFamily`, `RA#FrHeritage`, `RA#FrSupport`, `RA#FrMocked`.

- [ ] **Step 1:** Checks:
  - The raise blocks carry the table's gates.
  - Skip blocks for waiting values 8, 12, 14 (and 18, added in Task 4) fire only in Chapter ≥ 6 with the gate negated, and add 2.
  - Talk 5 has a reply setting `RA#FrFamily` 1.
  - Talk 6 has replies setting `RA#FrHeritage` 1 and 2, never both on one path (`dlg_outcomes.py`).
  - Talk 7 never sets both `RA#FrSupport` and `RA#FrMocked` on one path. Its mocking reply sets `RA#FrMocked` only when `RA#FrSupport` is 0.
  - Talk 8 has six exclusive variants, forgiven (`RA#PoFUnforgiven` 0) or not × Justice 1, Vengeance 1, or neither (`dlg_exclude.py`). The builder may merge variants with equal text, but no combination may be left without a line.

  Run: FAIL.
- [ ] **Step 2:** Implement per the spec and Settled items 1, 2 and 4. Talk 7 is the private look back after the Tomas scene and does not repeat the confession.
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: friendship talks 5-8 and the Chapter 6 skip`.

### Task 4: Talks 9–12

**Files:**
- Modify: `friendship.d`, `friendship.tra`, `RA#ROD.baf` (raise groups for 16, 18, 20, 22; skip for 18)
- Test: `bg2-checks.sh`, `eet-checks.sh`

**Interfaces:**
- Consumes: the romance globals verified in Task 2; `RA#FrSupport`, `RA#FrMocked`.
- Produces: `RA#Friend` 24 after talk 12.

- [ ] **Step 1:** Checks:
  - Talk 9 has seven exclusive variants, in this order: Elara, Isolde, Jaheira, Aerie, Viconia, Anomen, none. Elara and Isolde need value 1; the vanilla romances need 1 or 2. Assert with `dlg_exclude.py`. The Anomen variant has no women tease.
  - Talk 10 is gated on Chapter ≥ 4 and `RA#PoF` 9.
  - Talks 11 and 12 are gated on Chapter ≥ 6.
  - Talk 12 has one line that varies on `RA#FrSupport` 1, `RA#FrMocked` 1, or neither (exclusive).
  - Talk 12's replies leave `RA#Friend` at 24.
  - No raise block exists for 24.

  Run: FAIL.
- [ ] **Step 2:** Implement per the spec. In talk 10 the workshop idea is a half-joke. In talk 11 there is no recap of Spellhold events the player may not have seen; keep it to loyalty.
- [ ] **Step 3:** `check-install.sh` on BG2:EE and EET. Expected: PASS.
- [ ] **Step 4:** Commit `feat: friendship talks 9-12`.

### Task 5: Docs

**Files:**
- Modify: `README.md` (friendship section, features), `CROSSMOD.md` (`RA#Friend`, `RA#FrTimer`, `RA#FrGap`, the four flags; flags readable by other mods, none writable), `ROADMAP.md` (friendship talks to Done; ToB and epilogue follow-ups name the flags), `DEVELOPMENT.md` (engine, talk table, skip rule, priority with quest), `WALKTHROUGH.md` (a short "friendship talks" note with console commands to advance `RA#Friend` and expire `RA#FrTimer`)
- Test: every global named in the docs exists in the code (`grep -o 'RA#Fr[A-Za-z]*'` over docs ⊆ the same over `RA_Roderick/`)

- [ ] **Step 1:** Write the docs. Every fact matches the code. No "Not tested" or "Testing" wording.
- [ ] **Step 2:** Run the grep check. Expected: no global in the docs is missing from the code.
- [ ] **Step 3:** Commit `docs: friendship talks`.
