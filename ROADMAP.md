# Roderick Ashford: roadmap

What is done, what comes next and what comes later. Every task that changes the mod updates this file. The story and character notes are in `docs/character-design.md`.

## Done (v0.1.0)

- [x] Roderick the Swashbuckler: a level 8 Thief with the design's abilities, skills and equipment. Script name `RA#ROD` on BG2:EE and EET.
- [x] The Honest Lie +2: +10 Open Locks, +1 to saves against spells, Luck once per day, only Roderick can wield it.
- [x] Portraits (large, medium and small), made from one source image. A built-in male voice (`MALE2`).
- [x] Meeting at the Docks from Chapter 2 on, with the debt collectors Hobb Tarrow and Dunstan Pike. Six outcomes: mediated, investigated, paid, fought, walked away, sided with the collectors.
- [x] Recruitment, dismissal (wait here, or go back to the Sea's Bounty) and rejoining in Shadows of Amn.
- [x] Components: 0 Shadows of Amn, 1 Throne of Bhaal (needs 0), 2 EET (install before `EET_end`).
- [x] Throne of Bhaal shell: the Fate Spirit brings him in the pocket plane, a Roderick who was dismissed in Throne of Bhaal can be moved there, and dismissal and rejoining work. On EET he is carried into Throne of Bhaal with the party.
- [x] Twelve banters with Elara Dawnshield and twelve with Isolde Ashveil in Shadows of Amn, and four banters among the three (only if their mods are installed before Roderick).
- [x] `README.md`, `CROSSMOD.md`, `DEVELOPMENT.md`, the packaging script and the install and check scripts.

Not in version 1: friendship talks, the quest, banters with other companions, interjections, and any content in Throne of Bhaal.

## Next

- [ ] **The quest "The Price of Freedom"** in Shadows of Amn, with a `WALKTHROUGH.md` that comes with it. Five acts in Athkatla (a familiar name, debts of the past, the boy who remembered, a thief's redemption, the weight of a promise), with four possible outcomes (redemption, justice, vengeance, unforgiven; they do not exclude each other) that later dialogue remembers. The exact local cast and interiors are still open; existing areas will be used.
- [ ] **Friendship talks with the player** in Shadows of Amn: a believable close friendship, regardless of the player's gender, class or romance choices. Roderick has no romance with the player.

## Later

- [ ] **Banters with the vanilla companions** of character design section 12: Minsc, Jaheira, Keldorn, Anomen, Viconia, Imoen, Yoshimo, Jan Jansen, Mazzy, Valygar, Aerie, Nalia, Haer'Dalis, Edwin, Korgan and Sarevok (in Throne of Bhaal), and the other companions, each in its own voice.
- [ ] **Interjections** in the main story and in quests: the slave trade in Athkatla, the Shadow Thieves, paladin quests, Anomen's decisions, political corruption, Spellhold, the Underdark and the Bhaalspawn in Throne of Bhaal.
- [ ] **Throne of Bhaal content**: friendship talks, banters, and the continuation of his story in the last act.
- [ ] **The arcs with Elara and Isolde continued into Throne of Bhaal.**
- [ ] **The final friendship talk** with the protagonist at the end of Throne of Bhaal.
- [ ] **Epilogues**, shaped by the quest outcomes and by the protagonist's own ending. No romance with Elara or Isolde.
- [ ] **The Honest Lie upgrade** to +3 or +4 later in the saga (source and properties not yet fixed; the Luck theme stays).
- [ ] **A Throne of Bhaal portrait.**
- [ ] **Interjections for The Testament of the Dead God** (guilt, coercion and the treatment of the innocent). He has no hidden connection to the expansion, and his presence is never needed for it.
- [ ] Open design items: his final skill targets, exact quest cast and rewards, and the dialogue counts.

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
