// Roderick's three-way banters with Elara Dawnshield and Isolde Ashveil in Shadows
// of Amn (the ED_Elara and IS_Isolde mods, their SoA components). Text:
// bg2_trio.tra (@4600-@4799). Compiled only if BOTH ED#E2B.DLG and IS#I2B.DLG
// exist (lib/bg2.tpa), with EVALUATE_BUFFER, after elara.d and isolde.d.
//
// Four banters in a fixed order (design spec 5.7, "Three-way"). Openers are spread
// over the three banter files: Roderick's in RA#RODB, Elara's in ED#E2B, Isolde's
// in IS#I2B, and the other two answer by CHAIN. Script names: %ra_elara_dv% and
// %ra_isolde_dv%.
//
//   RA#BTrio       three-way banters played, 0-4
//   RA#BTrioTimer  real-time delay between them (%ra_banter_delay% s), restarted by
//                  every opening line (macro ra_btrio_next, lib/bg2.tpa)
//
// Banter N (N = 0..3) needs Global("RA#BTrio",N) and GlobalGT on both pair
// counters RA#BElara and RA#BIsolde with 1, 4, 7 and 10: that is, after at least
// 2, 5, 8 and 11 banters of each pair. All three must be in the party, valid for
// party dialogue and awake, with no combat and no enemy in sight (ra_btrio_when).
// Nothing here writes an ED# or IS# global, and the pair counters are only read.
// The flirts ended in banter 3 of each pair, so nobody flirts here, and none of it
// assumes a romance.
//
// 1 Roderick  a joke about a knight, a priestess and a thief; both finish it against him
// 2 Elara     the clerk's two coins: the law against the pragmatic; he argues both
//             sides and loses to both
// 3 Isolde    the innkeeper's candles: he wins, and they enjoy it more than he does
// 4 Roderick  what each will do after all this (quiet)

// --- 1 (Roderick opens): the joke, finished for him --------------------------------
CHAIN IF ~%ra_btrio_when%
GlobalGT("RA#BElara","GLOBAL",1)
GlobalGT("RA#BIsolde","GLOBAL",1)
Global("RA#BTrio","GLOBAL",0)~ THEN ~RA#RODB~ ra_trio1
  @4600 DO ~%ra_btrio_next%~
  == ~ED#E2B~ @4601
  == ~IS#I2B~ @4602
  == ~RA#RODB~ @4603
  == ~ED#E2B~ @4604
  == ~IS#I2B~ @4605
  == ~RA#RODB~ @4606
EXIT

// --- 2 (Elara opens): the clerk's two coins ----------------------------------------
CHAIN IF ~%ra_btrio_when%
GlobalGT("RA#BElara","GLOBAL",4)
GlobalGT("RA#BIsolde","GLOBAL",4)
Global("RA#BTrio","GLOBAL",1)~ THEN ~ED#E2B~ ra_trio2
  @4620 DO ~%ra_btrio_next%~
  == ~IS#I2B~ @4621
  == ~RA#RODB~ @4622
  == ~IS#I2B~ @4623
  == ~RA#RODB~ @4624
  == ~ED#E2B~ @4625
  == ~RA#RODB~ @4626
  == ~IS#I2B~ @4627
  == ~ED#E2B~ @4628
EXIT

// --- 3 (Isolde opens): the innkeeper's candles; he wins -----------------------------
CHAIN IF ~%ra_btrio_when%
GlobalGT("RA#BElara","GLOBAL",7)
GlobalGT("RA#BIsolde","GLOBAL",7)
Global("RA#BTrio","GLOBAL",2)~ THEN ~IS#I2B~ ra_trio3
  @4640 DO ~%ra_btrio_next%~
  == ~RA#RODB~ @4641
  == ~ED#E2B~ @4642
  == ~IS#I2B~ @4643
  == ~RA#RODB~ @4644
  == ~ED#E2B~ @4645
  == ~IS#I2B~ @4646
  == ~RA#RODB~ @4647
  == ~ED#E2B~ @4648
EXIT

// --- 4 (Roderick opens): what comes after (quiet) ----------------------------------
CHAIN IF ~%ra_btrio_when%
GlobalGT("RA#BElara","GLOBAL",10)
GlobalGT("RA#BIsolde","GLOBAL",10)
Global("RA#BTrio","GLOBAL",3)~ THEN ~RA#RODB~ ra_trio4
  @4660 DO ~%ra_btrio_next%~
  == ~ED#E2B~ @4661
  == ~IS#I2B~ @4662
  == ~RA#RODB~ @4663
  == ~ED#E2B~ @4664
  == ~IS#I2B~ @4665
  == ~RA#RODB~ @4666
  == ~ED#E2B~ @4667
  == ~IS#I2B~ @4668
EXIT
