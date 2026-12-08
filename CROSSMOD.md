# Roderick Ashford: notes for other mods (crossmod)

This file is for modders who want to write content that involves Roderick, for example a banter, an interjection or a quest scene from another companion. It describes the names you can rely on. The names are stable: a later version of Roderick will not rename them.

## Components

| # | Name | Needs |
|---|---|---|
| 0 | Roderick Ashford for BG2:EE (Shadows of Amn) | BG2:EE |
| 1 | Roderick Ashford for BG2:EE (Throne of Bhaal) | component 0 |
| 2 | Roderick Ashford for EET (Shadows of Amn and Throne of Bhaal) | EET; refuses to install if `EET_end` is installed |

Roderick has no Baldur's Gate or Siege of Dragonspear content, so there is no BG:EE component.

## Names

Roderick has one script name on every platform, since he has no BG1 counterpart.

| What | Name |
|---|---|
| Script name (BG2:EE and EET, every campaign) | `RA#ROD` |
| SoA creature | `RA#ROD.CRE` |
| ToB creature (made by the Fate Spirit: on BG2:EE every time he is summoned, since the SoA Roderick is not carried over; on EET only if no Roderick who joined before exists to move) | `RA#RODT.CRE`, same script name `RA#ROD` |
| Pre-join dialogue (first meeting) | `RA#ROD` |
| Post (dismissed) / joined / banter, SoA | `RA#RODP`, `RA#RODJ`, `RA#RODB` |
| Post (dismissed) / joined / banter, ToB | `RA#R25P`, `RA#R25J`, `RA#R25B` |
| Override script SoA, ToB; dream script | `RA#ROD.BCS`, `RA#ROD25.BCS`, `RA#RODD.BCS` |
| The Honest Lie +2 | `RA#LIE2.ITM` |
| The Honest Lie +3 (the quest's reward; replaces `RA#LIE2`) | `RA#LIE3.ITM`, restricted to `RA#ROD` |
| Quest people (SoA, Athkatla) | `RA#VOSS` (Gerrit Voss), `RA#TOMAS`, `RA#VANDR` (Edric Vandermere); enemies `RA#SMUG1-3` (before Chapter 6), `RA#SMUB1-4` (from Chapter 6), `RA#VGRD1-2`, `RA#VGRB1-3`, `RA#VMAGE`, `RA#VMAGB`; captives `RA#CAPT1-3` |
| Quest items | `RA#NOTE1` (Voss's note), `RA#LEDGR` (the smugglers' ledger) |
| Debt collectors | `RA#DEBT1.CRE` (Hobb Tarrow), `RA#DEBT2.CRE` (Dunstan Pike), dialogue `RA#DEBT.DLG`, script `RA#DEBT.BCS` |
| Portraits | `RA#RODL`, `RA#RODM`, `RA#RODS` (BMP) |

The `RA#` prefix is on every new resource and global. Dismissal and rejoining are in `RA#RODP` and `RA#R25P`. The banters with Elara and Isolde live in `RA#RODB` and are appended to `ED#E2B` and `IS#I2B`.

On BG2:EE the dialogue tables carry his row (`PDIALOG.2DA`, `INTERDIA.2DA`, and their ToB columns). On EET the rows are in `PDIALOG.2DA`, `25DIALOG.2DA`, `INTERDIA.2DA` and `25BANTER.2DA`, with one row key `RA#ROD`.

## What `EET_end` does to the dialogue names

`EET_end` reads `CAMPAIGN.2DA` and merges the join dialogues that share a script name into the first one it finds, which for Roderick is `RA#RODJ`:

- `RA#R25J` is appended to `RA#RODJ`.
- The join column of `25DIALOG` and every transfer into the merged file are rewritten to point at `RA#RODJ`.
- The banter tables are not rewritten: `EET_end` only adds a row for a script name that a table lacks. Roderick has his own row in `INTERDIA` and `25BANTER` (`RA#RODB` and `RA#R25B`), so his banter files keep their names.

So the names above are valid before `EET_end` runs, and only then. Your mod must install **before `EET_end`**. Then your `EXTERN`, `I_C_T`, `CHAIN` and `ADD_TRANS_TARGET` references to `RA#RODJ` and `RA#R25J` are rewritten together with ours. Roderick's own component 2 refuses to install if `EET_end` is already installed.

## Globals you can read

All globals use the `GLOBAL` scope. Read them, do not write them.

| Global | Meaning |
|---|---|
| `RA#Spawned` | 1 once the Docks (`AR0300`) spawn block has placed Roderick and the two collectors |
| `RA#Met` | 1 once he has introduced himself (set in his first conversation, after the scene) |
| `RA#Recruit` | How the scene at the Docks ended: 0 not decided, 1 mediated, 2 investigated (the cheat was exposed), 3 paid, 4 fought, 5 walked away, 6 sided with the collectors |
| `RA#KickedOut` | 1 while he is dismissed and waiting (SoA and ToB); 0 when he is in the party or never joined |
| `RA#Summoned` | ToB: 0 never, 1 once the Fate Spirit has been asked to bring him, 2 met in ToB or in a ToB party (he can no longer be summoned as a new creature) |
| `RA#BElara` | Banters played with Elara in SoA, 0-12 |
| `RA#BIsolde` | Banters played with Isolde in SoA, 0-12 |
| `RA#BTrio` | Three-way banters played with Elara and Isolde in SoA, 0-4 |

The quest *The Price of Freedom* (Shadows of Amn, Athkatla) leaves these, all 0/1 unless noted:

| Global | Meaning |
|---|---|
| `RA#PoF` | Progress, 0 not begun to 9 done (8: Tomas's closing talk is over; 9: Voss has given the reward) |
| `RA#PoFRedemption` | 1 if the captives were freed first, before anything else was said to Vandermere |
| `RA#PoFJustice` | 1 if Vandermere was handed to the Amnish guard with the ledger |
| `RA#PoFVengeance` | 1 if Roderick killed Vandermere after he had surrendered |
| `RA#PoFUnforgiven` | 1 if Tomas could not forgive Roderick (vengeance, no rescue-first, a rebuke, or Tomas dead); set when `RA#PoF` reaches 8 |
| `RA#PoFTrust` | 0, 1 or 2: how the player answered Roderick's confession to Tomas (rebuke, silence, support) |
| `RA#PoFTier` | 0 if the quest's fights were set up before Chapter 6, 1 from Chapter 6 on (stronger enemies, one more) |
| `RA#PoFTomasLost` | 1 if Tomas died before Roderick's talk with him (no confession was made), else 0; stable, may be read |

The four outcome flags (`RA#PoFRedemption`, `RA#PoFJustice`, `RA#PoFVengeance`, `RA#PoFUnforgiven`) and `RA#PoFTrust` are stable and may be read by other mods: they are the quest's results. Read `RA#PoF` 9 first (the quest is done); `RA#PoFUnforgiven` is set when `RA#PoF` reaches 8. `RA#PoFTier`, `RA#PoFTomasLost` and `RA#PoF` itself are stable too. Do not write any of them.

The quest has more globals; they are internal and may change: `RA#PoFStart` (a game-time timer, two days), `RA#PoFTimerOn`, `RA#PoFRetry`, `RA#PoFVossTimer`, `RA#PoFTomasT`, `RA#PoFVandT`, `RA#PoFSmugT`, `RA#PoFLedgerT`, `RA#PoFDayT` (real-time timers), `RA#PoFDay` (the daylight remark at the Docks was made), `RA#PoFFight` (the smugglers' fight has begun), `RA#PoFHouse`, `RA#PoFCellar` (the house actors were created), `RA#PoFFreed` (the captives were ordered out), `RA#PoFCaptOut` (they have left), `RA#PoFBribed` (the bribe was insisted on; a marker only), `RA#PoFWareNote`, `RA#PoFHouseNote` (map notes placed), `RA#PoFVengLine` (Roderick's line after a killing was said), `RA#PoFPauseNote` (the journal entry that the search waits, written once when the party reaches Chapter 4 with the quest under way).

Redemption can combine with Justice or Vengeance; Justice and Vengeance never both. `RA#LIE3` (The Honest Lie +3) replaces `RA#LIE2` when the quest is done.

The friendship talks with the protagonist (Shadows of Amn) leave these. Other mods may read them and must not write any of them:

| Global | Meaning |
|---|---|
| `RA#Friend` | The talk counter. Talk n is ready at 2n-1 (1, 3, ... 23), and the even value after it means that talk is done and the next one waits for the timer. 24 means all twelve talks are done |
| `RA#FrSupport` | 0 or 1: 1 if the protagonist backed Roderick in talk 7 (the confession to Tomas, or what he says in its place if Tomas died) |
| `RA#FrFamily` | 0 or 1: 1 if the protagonist heard him out about his family in talk 5 |
| `RA#FrMocked` | 0 or 1: 1 if the protagonist mocked him in talk 4 or talk 7. Talk 4 comes first, so both `RA#FrMocked` and `RA#FrSupport` can be 1 (mocked in talk 4, backed him in talk 7); talk 7 sets `RA#FrMocked` only while `RA#FrSupport` is 0 |
| `RA#FrHeritage` | 0, 1 or 2: 0 not answered yet; in talk 6, 1 the protagonist opened up (open), 2 the protagonist shut him out |

`RA#Friend` is stable. To follow his talks, test it with `Global` or `GlobalGT`; do not start a conversation with him from your own script while it is odd, since his own script starts the talk. Read the four flags after the talk that sets them (talks 4, 5, 6 and 7, so `RA#Friend` above 7, 9, 11 and 13 respectively). Roderick never writes an `ED#` or `IS#` global in these talks.

The talks also use these internal globals, which may change: `RA#FrTimer` (a real-time timer of `ra_friend_delay`, 2700 seconds, between the talks), `RA#FrTimerOn` (a latch that starts the first timer) and `RA#FrGap` (a real-time timer of 300 seconds that every quest talk start and every friendship start sets). A friendship talk never follows a quest talk at once: it waits for `RA#FrGap`; talks 7 and 8, which the quest unlocks (`RA#PoF` 5 and 9), also restart `RA#FrTimer` when they unlock; and the friendship start block never opens the quest's letter, Docks or ledger talks (it carries the negation of their triggers).

Other globals (`RA#Scene`, `RA#Exposed`, `RA#MedFailed`, `RA#SpawnPlane`, the `*Timer` globals and the EET carry-over globals) are internal and may change.

To check whether he is in the party, use `InParty("RA#ROD")` and for death `Dead("RA#ROD")`. Both work in every campaign.

## What Roderick reads from other mods

Roderick reads these globals and never writes any `ED#` or `IS#` global (the friendship talks also read the romance globals of the vanilla companions, `JaheiraRomanceActive`, `AerieRomanceActive`, `ViconiaRomanceActive` and `AnomenRomanceActive`, and `RA#BElara` and `RA#BIsolde` of his own banters):

| Global | Mod | Use |
|---|---|---|
| `ED#E2RomActive` | Elara Dawnshield | Selects the variant of the last Elara banter (the player's romance with her is active or not) |
| `ED#E2Quest` | Elara Dawnshield | Reads whether she fell at her hearing (3), for the tone of one banter |
| `IS#I2RomActive` | Isolde Ashveil | Selects the variant of the Isolde banter that touches the player's romance (1 = active) |

Roderick's banters with Elara and Isolde are compiled only if `ED#E2B.DLG` and `IS#I2B.DLG` exist at install time (the three-way banters need both). Install Elara and Isolde first, then Roderick, then `EET_end`.

## Using Roderick in your own content

- Add a banter between Roderick and your companion by appending to `RA#RODB` (SoA) with `CHAIN`, or by `EXTERN`-ing to it from your own banter file.
- Check for him with `InParty("RA#ROD")`, `IsValidForPartyDialogue("RA#ROD")` and `!Dead("RA#ROD")`.
- Do not use `RA#KickedOut`, `RA#Recruit` or `RA#Summoned` to start a conversation without `InParty`; a dismissed Roderick keeps his globals.
