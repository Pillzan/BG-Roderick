# Roderick: friendship talks with the protagonist (Shadows of Amn)

Status: design, for approval. Branch `feat/friendship`.

## Intent

Roderick should become a believable close male friend of the protagonist, not a follower whose only job is opening locks (character design §10). The talks are where that friendship happens. They start with shared humour, curiosity and his views on adventuring. Over time they turn to his family, his mistakes and what he hopes for beyond the underworld. He takes an interest in the protagonist's life and loves. He is neither afraid of the Bhaal heritage nor eager to exploit it.

Version 0.2.0 has recruitment, banters with Elara and Isolde, and the quest *The Price of Freedom*. The joined dialogue `RA#RODJ` holds only the quest talks. This adds the friendship.

## Goals

- 12 friendship talks in Shadows of Amn, spread from Chapter 2 to Chapter 7, light early and deeper later.
- They work for every protagonist: any gender, race, class, alignment and romance.
- A light middle ground of weight. A few key replies set flags that later content (the ToB talks, the epilogue) can read. There is no friendship score.
- Talks react to the quest's outcome and to the protagonist's romances.

## Non-goals

- No romance between Roderick and the protagonist. No reply offers one.
- No ToB talks and no epilogue. They are later tasks on the roadmap and will read the flags set here.
- No talks the player starts by clicking on Roderick.
- No new graphics or sounds.

## Anti-goals (a failure even if it works)

- Roderick lectures. He can disagree, object to cruelty and give advice, but he never moralises.
- The flirting becomes a running joke about the protagonist or about the women. He teases the protagonist about popularity with women once or twice, not in every talk.
- He pursues a woman after she has clearly said no, sulks, is possessive, or interferes with a romance or reveals a private conversation.
- A talk assumes a romance that is not happening, or a quest outcome that did not happen.
- A talk ends with Roderick leaving the party. No reply in these talks can make him leave.
- A talk plays during combat, while an enemy is in sight, or on top of a quest talk.

## Constraints

- WeiDU conventions from the workspace `CLAUDE.md`: the prefix `RA#` on every new global and resource; all player-visible text in `.tra`; vanilla patched in place.
- The SoA component only (component 0). EET takes the same talks; chapter values come from `lib/platform.tpa` (`ra_ch_*`, +12 on EET).
- Roderick reads other mods' globals (`ED#*`, `IS#*`) and never writes them (CROSSMOD rule).
- Isolde's and Elara's text is in English; Roderick's is too.

## Approaches

Three ways were considered.

- **A. Isolde's engine (chosen).** A counter global plus a real-time timer, talks appended to `RA#RODJ`, started from the override script `RA#ROD.baf` when no one is fighting and both can talk. Proven twice (Elara, Isolde), and the same test helpers apply. The timer, not the place, decides when a talk plays.
- **B. Event-driven.** Each talk tied to an event (an area, a chapter change, a quest step). It places a talk exactly, but needs twelve separate conditions, and a player who takes another route can miss talks. Harder to test.
- **C. A plus player-initiated talks.** The player could also click Roderick and pick a topic. More control for the player, but about 30 % more text and state, and it departs from how Elara and Isolde work.

The user chose A. Where a talk must react to the story, it reads the quest's outcome flags, which gives B's benefit where it matters.

## Design

### Engine

- **`RA#Friend`** counts the talks: even = waiting for the timer, odd = talk ready. Talk *n* is ready at `2n − 1` (1, 3, …, 23); 24 = all done.
- **`RA#FrTimer`** is the real-time delay between talks. Its value is `ra_friend_delay` in `lib/config.tpa`, default 2700 (45 minutes of play, as Isolde).
- **Start.** A block in `RA#ROD.baf` raises the counter from even to odd and starts the dialogue with `StartDialogueNoSet(Player1)` when all of these hold:
  - Roderick and Player1 are in the party and `IsValidForPartyDialogue`.
  - Neither is asleep. `CombatCounter(0)`. No enemy in sight.
  - The timer has expired.
  - The talk's own gate (below) holds.
  - `CHAPTER` is not above Chapter 7 (`ra_ch_7`), as for the quest talks.
- **Reset.** Every reply of a talk's opening state raises the counter to the next even value and restarts the timer, through one shared action string (`ra_friend_next`, like Isolde's `is_i2_friend_next`). No reply can leave the counter odd.
- **Lost start.** If a ready talk does not open (dialogue interrupted), a block rolls the counter back by one after a short real-time latch, as in Isolde.
- **Priority.** The quest's start blocks sit above the friendship blocks in `RA#ROD.baf`, so a quest talk always wins the slot. A friendship talk never starts while the quest talk retry timer is running (`RA#PoFRetry`), so the two never come back to back. The banters go through the engine's banter system and the banter tables; they are timed on their own and need no rule here.
- **First talk.** The first timer is started the first time Roderick is in the party in Chapter 2 or later, so talk 1 waits a full delay after he joins.

### Flags (the light middle ground)

Set by key replies, read later by ToB and the epilogue. Each is set once and never cleared.

| Global | Set in | Meaning |
|---|---|---|
| `RA#FrSupport` | talk 7 | 1 = the protagonist stood by him when he told the truth about the documents |
| `RA#FrMocked` | talks 4 or 7 | 1 = the protagonist mocked him or coldly dismissed him at a key moment |
| `RA#FrFamily` | talk 5 | 1 = the protagonist heard him out about his family |
| `RA#FrHeritage` | talk 6 | 1 = the protagonist was open with him about the heritage, 2 = shut him out |

`RA#FrSupport` and `RA#FrMocked` are mutually exclusive within talk 7. Talk 4's mocking reply sets `RA#FrMocked` only if `RA#FrSupport` is still 0. None of the flags makes him leave or changes later talks' gates. Later talks may vary a line on them (talk 12 does).

### The talks

Chapters are SoA chapters (`ra_ch_*`). "PoF" is `RA#PoF`, the quest state.

| # | Gate | Subject |
|---|---|---|
| 1 | Chapter 2+ | Why he adventures. The road beats the rooftops; he likes the protagonist's company better than his old crew's. Light. |
| 2 | — | Curiosity about the protagonist: who they are behind the reputation and the trouble that follows them. |
| 3 | — | Flirting gone wrong. He tells the protagonist about his latest failure with a woman in the party (see below). Self-mocking; he respects the "no". |
| 4 | — | His rules as a thief: whom he stole from, whom he never did. The protagonist can agree, disagree or mock him. |
| 5 | PoF ≥ 1 (the letter has arrived) | His family: the locksmith father, the mother in the tavern, why the money mattered. Hearing him out sets `RA#FrFamily`. |
| 6 | Chapter 3+ | The heritage. He is curious, not afraid: what it is like to carry it. Sets `RA#FrHeritage`. |
| 7 | PoF ≥ 5 (after the Tomas scene) | A private look back at the confession to Tomas: what he did not say in front of him — that his own family needed the money, and that he still catches himself joking his way past it (author-only truth, §7). Sets `RA#FrSupport` or `RA#FrMocked`. |
| 8 | PoF 9 | The quest's aftermath, by outcome (see the settled section). |
| 9 | — | The protagonist's love life: a friendly tease about their luck with women, or questionable advice, by which romance is active (see below). |
| 10 | Chapter 4+ and PoF 9 | What freedom means now. The workshop idea from the epilogue direction first appears here, as a half-joke. |
| 11 | Chapter 6+ | After Spellhold. Loyalty: whatever was taken from the protagonist, he is still here. |
| 12 | Chapter 6+, after talk 11 | The future beyond the underworld, and what the friendship has meant. One line varies on `RA#FrSupport` / `RA#FrMocked`. |

**Talks that wait for the quest.** See the settled section: in Chapter 6 or later any talk whose gate is not met is skipped.

**Talk 3: who he failed with.** The talk picks one variant by the first woman in this order who is in the party and valid for dialogue:
1. Elara (`%ra_elara_dv%`)
2. Isolde (`%ra_isolde_dv%`)
3. Jaheira
4. Aerie
5. Viconia
6. Mazzy
7. Nalia
8. Neera
9. Hexxat

The protagonist is never on the list. If none is in the party, there is a variant about the party's lack of company, and the protagonist's popularity elsewhere. The variants are chosen by mutually exclusive triggers. Elara and Isolde are in the list only when their mod is installed (the same `FILE_EXISTS_IN_GAME` checks as the banters). The variant for a woman whose romance with the protagonist is active says he backed off as soon as he saw where her eyes went.

**Talk 9: whose romance.** The talk reads the protagonist's active romance, first match wins:
1. Elara, `ED#E2RomActive` 1.
2. Isolde, `IS#I2RomActive` 1.
3. Jaheira, `JaheiraRomanceActive` 1 or 2.
4. Aerie, `AerieRomanceActive` 1 or 2.
5. Viconia, `ViconiaRomanceActive` 1 or 2.
6. Anomen, `AnomenRomanceActive` 1 or 2.
7. None: a variant that asks, without pushing, whether anyone has caught the protagonist's eye.

The advice is comically questionable but kind. He never reveals what the partner told him, and never suggests ending a romance. Romances from other mods count as "none".

### Text and voice

- Each talk has 2–4 player replies in its opening state. One reply may be curt or mocking; none is cruel for its own sake. The talks follow the voice and tone of the character design (§6, §10, §11) and of the existing banters.
- Text in `tra/english/friendship.tra`, `@6000–@6999`.

### Files

- `RA_Roderick/bg2/dlg/friendship.d`: `APPEND ~RA#RODJ~`, compiled after `RA#RODJ.d` and `rod_quest.d`, with `EVALUATE_BUFFER`.
- `RA_Roderick/bg2/baf/RA#ROD.baf`: the start, rollback and skip blocks, below the quest blocks.
- `RA_Roderick/lib/config.tpa`: `ra_friend_delay`. `lib/bg2.tpa`: `ra_friend_next`, `ra_friend_when`, the compile.
- `tra/english/friendship.tra`.
- Tests: new checks in `tools/tests/bg2-checks.sh` (and the EET set), reusing `dlg_reach.py`, `dlg_exclude.py`, `dlg_outcomes.py` and `baf_blocks.py`.
- Docs: `CROSSMOD.md` lists `RA#Friend`, `RA#FrTimer` `RA#FrGap` and the four flags (the flags readable by other mods), `README.md` gets a friendship section, `ROADMAP.md` marks it done, `DEVELOPMENT.md` describes the engine.

## What the builder decides

- The exact text of every talk, within the subjects and the voice above.
- The exact rollback latch and how the first timer is started, following Isolde's blocks.
- How the talk 8 variants combine the two outcome axes (forgiveness × justice/vengeance), as long as every combination the quest can produce has a line.
- Verifying the vanilla script names (`Jaheira`, `Aerie`, `Viconia`, `Mazzy`, `Nalia`, `Neera`, `Hexxat`) and romance globals against the game files. A name that does not hold is dropped from the list, not guessed.

## Settled after the builder check

These answers override the text above where they differ.

1. **Talk 7 does not repeat the confession.** The quest already has Roderick confess to Tomas, and the player's answer there sets `RA#PoFTrust` (2 support, 1 silent, 0 rebuke). Talk 7 is gated at PoF ≥ 5 and is a private look back: what he held back in front of Tomas. Its replies set `RA#FrSupport` or `RA#FrMocked` as the player's private reaction, which may differ from the public one. The flags stay independent of `RA#PoFTrust`; later content reads both. *(Designer's call.)*
2. **No stalls.** Talks keep their fixed order. Before Chapter 6 a talk whose gate is not met waits. From Chapter 6 on, a block skips any talk whose gate is not met (raises the counter by two), so the chain always reaches talks 11 and 12. Talk 12's gate is "talk 11 done", which the order already gives. The hard stop is above Chapter 7 (`ra_ch_7`), in the start block and on every friendship state, as for the quest states. *(Builder's question, settled by the designer.)*
3. **No pause in Chapters 4 and 5.** The quest pauses there because it happens in Athkatla. The friendship talks can play anywhere, so they do not use `%ra_q_pause_ok%`. No pacing per chapter beyond the gates.
4. **Talk 8's outcomes.** Forgiveness is `RA#PoFUnforgiven` 0 (the "guarded beginning"); unforgiven is 1. `RA#PoFRedemption` means the captives came out first, not forgiveness. The Vandermere axis has three cases: Justice 1, Vengeance 1, or neither (he died in the fight). Every combination of the two axes has a line; the builder may merge lines where the text is the same. The `RA#PoFVengLine` remark may be echoed but is not required.
5. **Talk 3 against the banters.** The Elara variant plays only when `RA#BElara` ≥ 3 (she has refused him for good in banter 3), and the Isolde variant only after her refusal banter (the builder reads the number from `isolde.d`). Before that, the variant falls through to the next woman in the list. The "backed off when he saw where her eyes went" line is only for Elara and Isolde (`ED#E2RomActive` 1, `IS#I2RomActive` 1) and for Jaheira, Aerie and Viconia (their vanilla romance globals at 1 or 2). Mazzy, Nalia, Neera and Hexxat get the plain variant.
6. **Gender.** No gender checks. Text about the protagonist is gender-neutral. The "luck with women" tease appears only where the partner or the party women are female, which is always so in talk 3 and in talk 9's female-partner variants. The Anomen variant has no women tease. Romance "active" for Elara and Isolde is value 1 only.
7. **Clicking him.** A friendship state is open only while `RA#Friend` is odd, which lasts from the start block to the first reply. A click in that moment opens the same talk, which is harmless (the same as Isolde). No extra guard.
8. **Quest priority.** All the quest start blocks sit above the friendship blocks, so a quest talk wins a tick in which both are ready. Each quest start block also sets a short real-time gap, `RA#FrGap` (300 s), and the friendship start block needs it expired, so a friendship talk never follows straight after a quest talk. This adds one action to each quest start block in `RA#ROD.baf`.
