# The Price of Freedom — Roderick's quest (design)

Status: draft for the author's approval. Builds on Roderick v0.1.0 (`main`, tag `v0.1.0`).
Source: `docs/character-design.md` section 9, shortened and partly rewritten with the author's consent.

## Intent

Roderick's personal quest in Shadows of Amn. It is the heart of the character: a man who once looked away for money meets the consequences. The author asked for a shorter quest than the five-act outline in the character design, with **a few real fights** and **a rewarding reward**, and allowed a full rewrite. The kept core: Marianne, her son, the slave trade, Roderick's confession, and four outcomes that later dialogue can read.

## Goals

- Five steps, two fights, playable in a few evenings, in Athkatla during Chapters 2–3 (and later chapters while in Athkatla, see Constraints).
- The quest grows out of the recruitment: the moneylender **Voss** from the Docks scene is Marianne's brother-in-law.
- Roderick's confession to Marianne's son is the emotional centre. It is honest, not a twist.
- The final fight combines action and moral pressure: rescue first, lawful justice, or vengeance.
- Reward: **The Honest Lie is reforged to +3**, plus gold and XP.
- Four outcome flags (Redemption, Justice, Vengeance, Unforgiven) that do not exclude each other.
- A `WALKTHROUGH.md` in the style of Elara's and Isolde's, with the README, CROSSMOD and ROADMAP updated.

## Non-goals

- No friendship talks with the player, no banters with vanilla companions, no Elara/Isolde interjections in the quest (they stay on the ROADMAP).
- No Throne of Bhaal content and no epilogue yet (the flags are written so a later epilogue can read them).
- No new areas and no new graphics: the quest cast uses vanilla animations and has no portraits.

## Anti-goals

- No connection to Testament, Severin Vael, the Covenant or Bhaal.
- Forgiveness is never automatic. Even the best outcome ends with a relationship that must be rebuilt.
- No dead end: a missed clue, a killed NPC or a skipped option never makes the quest impossible to finish.
- The quest never forces Roderick out of the party.

## The story

**Cast** (all new creatures, prefix `RA#`, vanilla animations, no portraits):

| Who | CRE | Role |
|---|---|---|
| Gerrit Voss | `RA#VOSS` | Moneylender. Marianne's brother-in-law. For years he has squeezed debtors hard to pay slavers who promised to sell his nephew back, and was cheated every time. Tragic, not a villain. |
| Tomas Voss | `RA#TOMAS` | Marianne's son, now about twenty. Escaped the trade two years ago; now helps freed slaves at the Temple of Ilmater in the Slums. Blames Roderick and has his own life and priorities. |
| Edric Vandermere | `RA#VANDR` | Respectable Bridge District merchant who funds the slaving operation. Calls it business; bargains. |
| Smugglers, guards, a hired mage | `RA#SMUG*`, `RA#VGRD*`, `RA#VMAGE` | Fight fodder for both fights. |
| Captives | `RA#CAPT*` | Two or three commoners in Vandermere's cellar. |

Marianne died in captivity some years ago. Her husband died before the story began; Voss is his brother.

### Step 1 — A name (start)

Conditions: Roderick in the party, `RA#Recruit` is one of the join outcomes, Chapter 2 or later (`ra_ch_2`+), at least two in-game days after he first joined, the party in Athkatla (any AR0xxx city area), no combat, `IsValidForPartyDialogue`. Roderick starts a talk: Voss has sent word that he wants to see Roderick at the Sea's Bounty, and the letter mentions Marianne. Roderick is distracted, plays it down, then admits Marianne was a childhood friend who disappeared. Journal entry opens.

If the party killed Hobb and Dunstan or sided with them, the letter and the meeting are colder, but the quest is the same.

### Step 2 — Voss (Sea's Bounty, AR0313)

`RA#VOSS` is spawned in the Sea's Bounty when Step 1 fires. He tells the truth: Marianne was his brother's widow; he has paid slavers for years; the last ones never returned. He gives the lead: a Docks warehouse where the slavers' agents collect payment at night. His tone depends on the recruitment outcome (paid / talked down / fought / sided with the collectors), one line each.

If Voss is killed or made hostile, the lead is in a note on his body (`RA#NOTE1`), and the quest continues.

### Step 3 — Fight 1: the warehouse (Docks, AR0300, night)

At night (`TimeOfDay(NIGHT)`), when the party nears a fixed warehouse door on the Docks map, smugglers spawn and attack after one exchange of words. About six enemies: thieves, a fighter and a mage, scaled for a Chapter 2 party of level 8–10. One carries a ledger (`RA#LEDGR`) that names Vandermere as the money behind the trade and lists "T. Voss — escaped, Ilmater's house, Slums".

If the party arrives by day, Roderick suggests coming back after dark (one line). The ledger can also be taken from the warehouse spot afterwards if the carrier was not looted (it drops on death).

### Step 4 — Tomas (Temple of Ilmater, Slums, AR0408)

`RA#TOMAS` is spawned at the temple when the ledger is read (or picked up). He recognises Roderick's name. He knows the stolen documents named the families; he holds Roderick responsible. Roderick's confidence goes. He confesses that he suspected the job was wrong and took the money anyway. The player can support him, rebuke him, or stay silent; this sets `RA#PoFTrust` (used in Step 6).

Tomas tells where Vandermere keeps captives: his house in the Bridge District, with a cellar. The ledger names the house too, so the location is reached even if Tomas is killed or the talk is cut short. No fight here.

### Step 5 — Fight 2: Vandermere's house (Bridge District, AR0527 and cellar AR0528)

The house is unused in the vanilla game (no script, no references). It gets an area script created by the mod (both areas have an empty script slot; read it from the ARE header and create it if missing, per the shared lessons).

- Ground floor (AR0527): guards and the hired mage. A fight.
- Cellar (AR0528): Vandermere with the captives. He talks first and bargains (gold to walk away). The player chooses, and Roderick answers in his own voice:
  1. **Rescue first.** Roderick holds back; the captives are freed before anything else. Sets Redemption.
  2. **Justice.** With the ledger, Vandermere is taken alive and handed to the Amnish guard (he surrenders, is moved away by script). Sets Justice. Compatible with rescue.
  3. **Vengeance.** Roderick kills Vandermere after he surrenders. Sets Vengeance. The captives are still freed.
  4. **Take the bribe.** Roderick refuses to go along; he and the player argue, Vandermere attacks anyway. No outcome flag of its own; the captives are freed after the fight.
- Vandermere's strongbox holds gold (2500), paid by script when the house is done, and a letter of credit (flavour; see Settled).

If Vandermere dies in the fight before talking, the result is treated as a fight: captives freed, Justice is not set, Vengeance is not set.

### Step 6 — The weight of a promise (Temple of Ilmater)

Back with Tomas. Roderick does not claim the rescue erases anything; he offers help. Tomas's answer depends on `RA#PoFTrust`, Vengeance and Redemption:

- With Redemption and enough trust: a guarded beginning ("Come back. We'll see."). Redemption stays set.
- Otherwise: Tomas cannot forgive him. Sets Unforgiven. Roderick accepts that good deeds do not buy absolution.

Afterwards Voss can be visited once more for closure (one short talk) and for the reward.

### Reward

- **The Honest Lie +3** (`RA#LIE3`): Voss has a smith reforge it. Roderick receives `RA#LIE3` and every `RA#LIE2` the party carries is destroyed (see Settled). Properties: +3 short sword, +10 Open Locks, +2 saves vs. spell, Luck 2 times per day, usable only by Roderick. Names and descriptions in `.tra`.
- 2500 gold from Vandermere's strongbox, paid when the house is done.
- Quest XP: a single award on completion (amount for the builder to choose in line with vanilla Chapter 2–3 quests, about 20000–30000 party XP).

### Outcome flags (for later dialogue and epilogues)

Separate globals, each 0/1: `RA#PoFRedemption`, `RA#PoFJustice`, `RA#PoFVengeance`, `RA#PoFUnforgiven`. Quest progress: `RA#PoF` (0 not started … 9 done). Listed in `CROSSMOD.md`.

## Constraints

- All of v1's conventions hold: prefix `RA#`, all text in `.tra`, patch in place, `CREATE CRE`, guards on one-time spawns.
- Ships in the existing SoA component (component 0) on BG2:EE and in component 2 on EET. Chapter numbers go through `ra_ch_*` (EET offset +12).
- Chapters 4–5 (Spellhold, Underdark) pause the quest: nothing fires outside Athkatla, and the quest resumes in Chapter 6. Journal says so.
- If Roderick leaves the party, the quest pauses; it resumes when he rejoins. Quest NPCs do not talk to the party without him (they say he should be there).
- Every spawn point is checked against the area's search map, doors, actors and entrances (shared lessons).
- Journal entries name the location of every step (author's rule).
- Never write `ED#`/`IS#` globals.
- Elara and Isolde remain fully compatible; nothing in their files changes.

## Approaches

- **A (chosen): quest inside the SoA component.** Installs with Roderick; quest actors appear on vanilla maps only when the quest reaches them; Roderick's existing override script starts it. No new component.
- B: a separate optional component. Rejected: more installer logic, an extra EET variant, and Roderick's talks would need to handle a missing quest. The author chose A.
- Cloned areas: rejected by the standing rule to use existing maps.

## Left to the builder

- The exact warehouse door on AR0300 and the spawn points (checked against search maps).
- Enemy stat blocks and gear, scaled for level 8–10 parties.
- The number of dialogue lines per step, within the beats above.
- The exact XP amount.
- Area script names for AR0527/AR0528.

## Settled after the builder check

Answered from the project:
- **Areas.** AR0408 is the Temple of Ilmater interior in the Slums (vanilla actors: Priest of Ilmater, a beggar, a commoner). AR0527/AR0528 have no area script and no reference in any vanilla BCS or DLG, and no installed mod touches them. EET keeps BG2 area names (only BG1 areas are renamed), as it already does for AR0300 and AR0313; the plan verifies this on the EET clone.
- **Recruitment outcomes.** `RA#Recruit` 1 mediated, 2 investigated, 3 paid, 4 fought, 5 walked away, 6 sided with the collectors. Every outcome can lead to a join, so Step 1 allows all six. Voss has one line per outcome (six lines). Outcome 2 already exposed Voss's crooked ledger; his line owns up to it.
- **`ra_ch_2`** is added to `platform.tpa`.

Calls made here (marked as the designer's, the author can overrule):
- **Sword reward is simple and cannot dead-end.** In Voss's closing talk, `RA#LIE3` is given to Roderick and every `RA#LIE2` carried by the party is destroyed. If the +2 was sold or lost, he still gets the +3. The reforging is told in dialogue ("I know a smith who owes me more than money"); there is no smith NPC.
- **The gem is flavour.** `RA#GEM` is dropped from the design; Vandermere's strongbox holds the gold (paid by script when the house is done) and a letter of credit Voss uses. No item is required to finish.
- **Outcome combinations.** Rescue first (Redemption) combines with either Justice or Vengeance. Justice and Vengeance exclude each other: handing Vandermere over sets Justice; killing him after surrender sets Vengeance. Taking the bribe and fighting anyway sets neither and no Redemption. Killing him in the fight before the talk sets neither.
- **Trust.** `RA#PoFTrust`: supporting Roderick in Step 4 gives 2, staying silent 1, rebuking him 0. Step 6: Redemption set and trust ≥ 1 gives the guarded beginning; anything else sets Unforgiven. Vengeance always sets Unforgiven, whatever the trust.
- **XP.** A fixed 24000 party XP (`AddexperienceParty`) on completion, like vanilla city quests; no scaling.
- **Enemy strength.** Two tiers: the version spawned before Chapter 6 is tuned for levels 8–10; from Chapter 6 on, the same creatures spawn with stronger stats and an extra enemy per fight. The tier is chosen once, when each fight spawns.
- **Journal and map notes** follow Elara's and Isolde's pattern: one quest journal entry per step naming its location, and a map note on AR0300 for the warehouse door and on AR0500 for Vandermere's house.
