// Roderick Ashford: the friendship talks with the protagonist in Shadows of Amn.
// Appended to RA#RODJ (created by RA#RODJ.d), compiled after the quest's talks
// (lib/bg2.tpa) with EVALUATE_BUFFER: %ra_friend_next% comes from lib/bg2.tpa,
// %ra_ch_7% from lib/platform.tpa. Text: tra/english/friendship.tra, @6000-@6999
// (talk n uses @6000 + 80 * (n - 1)). Spec: docs/superpowers/specs/2026-12-08-friendship-design.md.
//
// RA#Friend counts the talks: even = waiting for the real-time timer RA#FrTimer,
// odd = talk ready (talk n at 2n - 1), 24 = all done. The blocks at the end of
// bg2/baf/RA#ROD.baf raise it and start the dialogue. Every reply of a talk's
// opening state carries %ra_friend_next% (the next even value and a fresh timer),
// so no talk can leave the counter odd. No reply makes him leave the party. Every
// friendship state carries !GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%): EET merges
// Throne of Bhaal's RA#R25J into RA#RODJ, and the talks must not fire there.
//
// State names: ra_f<n> is talk n's opening state, ra_f<n>_<tag> its follow-ups.
//
//   Talk 1   RA#Friend 1   chapter 2 or later   why he adventures
//   Talk 2   RA#Friend 3                         curiosity about the protagonist
//   Talk 3   RA#Friend 5                         who he failed with (15 opening states)
//   Talk 4   RA#Friend 7                         his rules as a thief; may set RA#FrMocked
//   Talk 5   RA#Friend 9    RA#PoF 1 or more    his family; hearing him out sets RA#FrFamily
//   Talk 6   RA#Friend 11   chapter 3 or later  the heritage; sets RA#FrHeritage 1 (open) or 2 (shut out)
//   Talk 7   RA#Friend 13   RA#PoF 5 or more    what he held back from Tomas; sets RA#FrSupport or RA#FrMocked
//   Talk 8   RA#Friend 15   RA#PoF 9            the cellar's aftermath (5 opening states on the outcome flags)
//
// The gates of talks 5-8 are in the raise blocks of bg2/baf/RA#ROD.baf, with the chapter 6
// skip; the states below carry only the counter value and the chapter stop.

APPEND ~RA#RODJ~

// --- Talk 1: why he adventures ---------------------------------------------
IF ~Global("RA#Friend","GLOBAL",1)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f1
  SAY @6000
  IF ~~ THEN REPLY @6001 DO ~%ra_friend_next%~ GOTO ra_f1_why
  IF ~~ THEN REPLY @6002 DO ~%ra_friend_next%~ GOTO ra_f1_roofs
  IF ~~ THEN REPLY @6003 DO ~%ra_friend_next%~ GOTO ra_f1_curt
END

IF ~~ THEN BEGIN ra_f1_why
  SAY @6004
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f1_roofs
  SAY @6005
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f1_curt
  SAY @6006
  IF ~~ THEN EXIT
END

// --- Talk 2: who the protagonist is --------------------------------------------
IF ~Global("RA#Friend","GLOBAL",3)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f2
  SAY @6080
  IF ~~ THEN REPLY @6081 DO ~%ra_friend_next%~ GOTO ra_f2_simple
  IF ~~ THEN REPLY @6082 DO ~%ra_friend_next%~ GOTO ra_f2_unsure
  IF ~~ THEN REPLY @6083 DO ~%ra_friend_next%~ GOTO ra_f2_curt
END

IF ~~ THEN BEGIN ra_f2_simple
  SAY @6084
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f2_unsure
  SAY @6085
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f2_curt
  SAY @6086
  IF ~~ THEN EXIT
END

// --- Talk 3: who he failed with --------------------------------------------------
// RA#Friend 5. One opening state per woman, in the order Elara, Isolde, Jaheira,
// Aerie, Viconia, Mazzy, Nalia, Neera, Hexxat, plus the none-in-party state.
// Exactly one is true at a time: each state carries the negation of every earlier
// woman's selection (the ra_fr_<name>_not variables of lib/bg2.tpa). Elara and Isolde count
// only after their refusal banter, and are False() when their mod is missing.
// Five women have a second state, "backed off when he saw where her eyes went"
// (their romance with the protagonist is active); the plain state carries the
// negation of that. Replies and follow-ups are shared.

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_elara_sel%
%ra_fr_elara_rom%~ THEN BEGIN ra_f3_elara_rom
  SAY @6160
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
  IF ~~ THEN REPLY @6178 DO ~%ra_friend_next%~ GOTO ra_f3_eyes
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_elara_sel%
%ra_fr_elara_norom%~ THEN BEGIN ra_f3_elara
  SAY @6161
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_isolde_sel%
%ra_fr_isolde_rom%
%ra_fr_elara_not%~ THEN BEGIN ra_f3_isolde_rom
  SAY @6162
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
  IF ~~ THEN REPLY @6178 DO ~%ra_friend_next%~ GOTO ra_f3_eyes
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_isolde_sel%
%ra_fr_isolde_norom%
%ra_fr_elara_not%~ THEN BEGIN ra_f3_isolde
  SAY @6163
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_jaheira_sel%
%ra_fr_jaheira_rom%
%ra_fr_elara_not%
%ra_fr_isolde_not%~ THEN BEGIN ra_f3_jaheira_rom
  SAY @6164
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
  IF ~~ THEN REPLY @6178 DO ~%ra_friend_next%~ GOTO ra_f3_eyes
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_jaheira_sel%
%ra_fr_jaheira_norom%
%ra_fr_elara_not%
%ra_fr_isolde_not%~ THEN BEGIN ra_f3_jaheira
  SAY @6165
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_aerie_sel%
%ra_fr_aerie_rom%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%~ THEN BEGIN ra_f3_aerie_rom
  SAY @6166
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
  IF ~~ THEN REPLY @6178 DO ~%ra_friend_next%~ GOTO ra_f3_eyes
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_aerie_sel%
%ra_fr_aerie_norom%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%~ THEN BEGIN ra_f3_aerie
  SAY @6167
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_viconia_sel%
%ra_fr_viconia_rom%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%~ THEN BEGIN ra_f3_viconia_rom
  SAY @6168
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
  IF ~~ THEN REPLY @6178 DO ~%ra_friend_next%~ GOTO ra_f3_eyes
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_viconia_sel%
%ra_fr_viconia_norom%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%~ THEN BEGIN ra_f3_viconia
  SAY @6169
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_mazzy_sel%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%
%ra_fr_viconia_not%~ THEN BEGIN ra_f3_mazzy
  SAY @6170
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_nalia_sel%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%
%ra_fr_viconia_not%
%ra_fr_mazzy_not%~ THEN BEGIN ra_f3_nalia
  SAY @6171
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_neera_sel%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%
%ra_fr_viconia_not%
%ra_fr_mazzy_not%
%ra_fr_nalia_not%~ THEN BEGIN ra_f3_neera
  SAY @6172
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_hexxat_sel%
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%
%ra_fr_viconia_not%
%ra_fr_mazzy_not%
%ra_fr_nalia_not%
%ra_fr_neera_not%~ THEN BEGIN ra_f3_hexxat
  SAY @6173
  IF ~~ THEN REPLY @6175 DO ~%ra_friend_next%~ GOTO ra_f3_kind
  IF ~~ THEN REPLY @6176 DO ~%ra_friend_next%~ GOTO ra_f3_hobby
  IF ~~ THEN REPLY @6177 DO ~%ra_friend_next%~ GOTO ra_f3_curt
END

IF ~Global("RA#Friend","GLOBAL",5)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_elara_not%
%ra_fr_isolde_not%
%ra_fr_jaheira_not%
%ra_fr_aerie_not%
%ra_fr_viconia_not%
%ra_fr_mazzy_not%
%ra_fr_nalia_not%
%ra_fr_neera_not%
%ra_fr_hexxat_not%~ THEN BEGIN ra_f3_none
  SAY @6174
  IF ~~ THEN REPLY @6183 DO ~%ra_friend_next%~ GOTO ra_f3_none_quiet
  IF ~~ THEN REPLY @6184 DO ~%ra_friend_next%~ GOTO ra_f3_none_taverns
  IF ~~ THEN REPLY @6185 DO ~%ra_friend_next%~ GOTO ra_f3_none_curt
END

IF ~~ THEN BEGIN ra_f3_kind
  SAY @6179
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_hobby
  SAY @6180
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_curt
  SAY @6181
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_eyes
  SAY @6182
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_none_quiet
  SAY @6186
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_none_taverns
  SAY @6187
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f3_none_curt
  SAY @6188
  IF ~~ THEN EXIT
END

// --- Talk 4: his rules as a thief --------------------------------------------------
// RA#Friend 7. The mocking reply exists twice, with the same text and exclusive
// triggers: while RA#FrSupport is 0 it sets RA#FrMocked 1, otherwise it sets
// nothing (talk 7 may already have set the other flag; they never both hold).
IF ~Global("RA#Friend","GLOBAL",7)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f4
  SAY @6240
  IF ~~ THEN REPLY @6241 DO ~%ra_friend_next%~ GOTO ra_f4_agree
  IF ~~ THEN REPLY @6242 DO ~%ra_friend_next%~ GOTO ra_f4_excuses
  IF ~Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6243 DO ~%ra_friend_next% SetGlobal("RA#FrMocked","GLOBAL",1)~ GOTO ra_f4_mock
  IF ~!Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6243 DO ~%ra_friend_next%~ GOTO ra_f4_mock
  IF ~~ THEN REPLY @6244 DO ~%ra_friend_next%~ GOTO ra_f4_curt
END

IF ~~ THEN BEGIN ra_f4_agree
  SAY @6245
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f4_excuses
  SAY @6246
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f4_mock
  SAY @6247
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f4_curt
  SAY @6248
  IF ~~ THEN EXIT
END

// --- Talk 5: his family ----------------------------------------------------------
// RA#Friend 9 (gate in the raise block: RA#PoF 1 or more). Hearing him out sets
// RA#FrFamily 1; no other reply sets anything.
IF ~Global("RA#Friend","GLOBAL",9)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f5
  SAY @6320
  IF ~~ THEN REPLY @6321 DO ~%ra_friend_next% SetGlobal("RA#FrFamily","GLOBAL",1)~ GOTO ra_f5_hear
  IF ~~ THEN REPLY @6322 DO ~%ra_friend_next%~ GOTO ra_f5_tease
  IF ~~ THEN REPLY @6323 DO ~%ra_friend_next%~ GOTO ra_f5_curt
END

IF ~~ THEN BEGIN ra_f5_hear
  SAY @6324
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f5_tease
  SAY @6325
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f5_curt
  SAY @6326
  IF ~~ THEN EXIT
END

// --- Talk 6: the heritage ----------------------------------------------------------
// RA#Friend 11 (gate in the raise block: chapter 3 or later). Opening up sets
// RA#FrHeritage 1, shutting him out sets 2, the joke sets nothing: never both.
IF ~Global("RA#Friend","GLOBAL",11)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f6
  SAY @6400
  IF ~~ THEN REPLY @6401 DO ~%ra_friend_next% SetGlobal("RA#FrHeritage","GLOBAL",1)~ GOTO ra_f6_open
  IF ~~ THEN REPLY @6402 DO ~%ra_friend_next% SetGlobal("RA#FrHeritage","GLOBAL",2)~ GOTO ra_f6_shut
  IF ~~ THEN REPLY @6403 DO ~%ra_friend_next%~ GOTO ra_f6_joke
END

IF ~~ THEN BEGIN ra_f6_open
  SAY @6404
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f6_shut
  SAY @6405
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f6_joke
  SAY @6406
  IF ~~ THEN EXIT
END

// --- Talk 7: what he held back ------------------------------------------------------
// RA#Friend 13 (gate in the raise block: RA#PoF 5 or more). Two opening states, split on
// RA#PoFTomasLost (set by the quest block of RA#ROD.baf when Tomas died before the talk):
// 0 = he made the confession, 1 = he never got to and says it now. The support reply sets
// RA#FrSupport 1. The cold reply exists twice with the same text and exclusive
// triggers, as in talk 4: while RA#FrSupport is 0 it sets RA#FrMocked 1, otherwise it
// sets nothing. No path sets both flags.
IF ~Global("RA#Friend","GLOBAL",13)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFTomasLost","GLOBAL",0)~ THEN BEGIN ra_f7
  SAY @6480
  IF ~~ THEN REPLY @6481 DO ~%ra_friend_next% SetGlobal("RA#FrSupport","GLOBAL",1)~ GOTO ra_f7_support
  IF ~Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6482 DO ~%ra_friend_next% SetGlobal("RA#FrMocked","GLOBAL",1)~ GOTO ra_f7_cold
  IF ~!Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6482 DO ~%ra_friend_next%~ GOTO ra_f7_cold
  IF ~~ THEN REPLY @6483 DO ~%ra_friend_next%~ GOTO ra_f7_thanks
END

IF ~~ THEN BEGIN ra_f7_support
  SAY @6484
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f7_cold
  SAY @6485
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f7_thanks
  SAY @6486
  IF ~~ THEN EXIT
END

// Tomas died before the talk: the same flag rules, with their own text.
IF ~Global("RA#Friend","GLOBAL",13)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFTomasLost","GLOBAL",1)~ THEN BEGIN ra_f7_lost
  SAY @6490
  IF ~~ THEN REPLY @6491 DO ~%ra_friend_next% SetGlobal("RA#FrSupport","GLOBAL",1)~ GOTO ra_f7_lost_support
  IF ~Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6492 DO ~%ra_friend_next% SetGlobal("RA#FrMocked","GLOBAL",1)~ GOTO ra_f7_lost_cold
  IF ~!Global("RA#FrSupport","GLOBAL",0)~ THEN REPLY @6492 DO ~%ra_friend_next%~ GOTO ra_f7_lost_cold
  IF ~~ THEN REPLY @6493 DO ~%ra_friend_next%~ GOTO ra_f7_lost_thanks
END

IF ~~ THEN BEGIN ra_f7_lost_support
  SAY @6494
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f7_lost_cold
  SAY @6495
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f7_lost_thanks
  SAY @6496
  IF ~~ THEN EXIT
END

// --- Talk 8: after the cellar --------------------------------------------------------
// RA#Friend 15 (gate in the raise block: RA#PoF 9). Five opening states on the quest's
// outcome flags. RA#PoFUnforgiven is 0 (the guarded beginning) or 1; RA#PoFJustice and
// RA#PoFVengeance are 0 or 1 and never both 1 (different branches of vandr.d). Justice
// carries Vengeance 0, so the states exclude each other even if a flag were wrong.
// Vengeance 1 is one state for both values of Unforgiven: tomas.d always sets Unforgiven
// 1 after vengeance, so the text does not depend on it. Replies and follow-ups are shared
// by outcome. No state says what became of Vandermere after he walked out, or how he
// died when neither flag is set. No reply sets a flag.
IF ~Global("RA#Friend","GLOBAL",15)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFJustice","GLOBAL",1)
Global("RA#PoFVengeance","GLOBAL",0)
Global("RA#PoFUnforgiven","GLOBAL",0)~ THEN BEGIN ra_f8_justice_hope
  SAY @6560
  IF ~~ THEN REPLY @6566 DO ~%ra_friend_next%~ GOTO ra_f8_j_right
  IF ~~ THEN REPLY @6567 DO ~%ra_friend_next%~ GOTO ra_f8_j_wish
  IF ~~ THEN REPLY @6568 DO ~%ra_friend_next%~ GOTO ra_f8_j_lie
END

IF ~Global("RA#Friend","GLOBAL",15)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFJustice","GLOBAL",1)
Global("RA#PoFVengeance","GLOBAL",0)
Global("RA#PoFUnforgiven","GLOBAL",1)~ THEN BEGIN ra_f8_justice_unf
  SAY @6561
  IF ~~ THEN REPLY @6566 DO ~%ra_friend_next%~ GOTO ra_f8_j_right
  IF ~~ THEN REPLY @6567 DO ~%ra_friend_next%~ GOTO ra_f8_j_wish
  IF ~~ THEN REPLY @6568 DO ~%ra_friend_next%~ GOTO ra_f8_j_lie
END

IF ~Global("RA#Friend","GLOBAL",15)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFVengeance","GLOBAL",1)~ THEN BEGIN ra_f8_vengeance
  SAY @6562
  IF ~~ THEN REPLY @6569 DO ~%ra_friend_next%~ GOTO ra_f8_v_share
  IF ~~ THEN REPLY @6570 DO ~%ra_friend_next%~ GOTO ra_f8_v_worse
  IF ~~ THEN REPLY @6571 DO ~%ra_friend_next%~ GOTO ra_f8_v_blame
END

IF ~Global("RA#Friend","GLOBAL",15)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFJustice","GLOBAL",0)
Global("RA#PoFVengeance","GLOBAL",0)
Global("RA#PoFUnforgiven","GLOBAL",0)~ THEN BEGIN ra_f8_neither_hope
  SAY @6563
  IF ~~ THEN REPLY @6572 DO ~%ra_friend_next%~ GOTO ra_f8_n_fight
  IF ~~ THEN REPLY @6573 DO ~%ra_friend_next%~ GOTO ra_f8_n_better
  IF ~~ THEN REPLY @6574 DO ~%ra_friend_next%~ GOTO ra_f8_n_pebbles
END

IF ~Global("RA#Friend","GLOBAL",15)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#PoFJustice","GLOBAL",0)
Global("RA#PoFVengeance","GLOBAL",0)
Global("RA#PoFUnforgiven","GLOBAL",1)~ THEN BEGIN ra_f8_neither_unf
  SAY @6564
  IF ~~ THEN REPLY @6572 DO ~%ra_friend_next%~ GOTO ra_f8_n_fight
  IF ~~ THEN REPLY @6573 DO ~%ra_friend_next%~ GOTO ra_f8_n_better
  IF ~~ THEN REPLY @6574 DO ~%ra_friend_next%~ GOTO ra_f8_n_pebbles
END

IF ~~ THEN BEGIN ra_f8_j_right
  SAY @6575
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_j_wish
  SAY @6576
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_j_lie
  SAY @6577
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_v_share
  SAY @6578
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_v_worse
  SAY @6579
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_v_blame
  SAY @6580
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_n_fight
  SAY @6581
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_n_better
  SAY @6582
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f8_n_pebbles
  SAY @6583
  IF ~~ THEN EXIT
END

END
