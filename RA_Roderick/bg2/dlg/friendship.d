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
//   Talk 9   RA#Friend 17                         whose romance (7 opening states on the protagonist's romance)
//   Talk 10  RA#Friend 19   chapter 4+, RA#PoF 9  what freedom means now; the workshop as a half-joke
//   Talk 11  RA#Friend 21   chapter 6 or later    loyalty, after what was taken
//   Talk 12  RA#Friend 23   chapter 6 or later    the future; 3 opening states on RA#FrSupport / RA#FrMocked; then 24
//
// The gates of talks 5-8 are in the raise blocks of bg2/baf/RA#ROD.baf, with the chapter 6
// skip (as are those of talks 9-12); the states below carry only the counter value and the chapter stop.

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
// nothing. Talk 4 always comes before talk 7, so RA#FrSupport is still 0 here and the
// second copy can never run; it is kept as a defensive guard in case the order ever changes.
// (Talk 7 can add RA#FrSupport after a mocked talk 4: the two flags are exclusive only
// within talk 7, see there.)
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
// sets nothing. The two flags are exclusive only within this talk: a player who mocked in
// talk 4 (RA#FrMocked 1) and backs him here (RA#FrSupport 1) ends with both set, and talk
// 12 then plays the support state (it is first and reads only RA#FrSupport).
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

// --- Talk 9: whose romance ---------------------------------------------------------
// RA#Friend 17 (no gate besides the timer). Seven opening states, in the order Elara,
// Isolde, Jaheira, Aerie, Viconia, Anomen, none: the first romance that is active wins,
// and each state carries the negation of every earlier one, so exactly one is true. The
// romance is the protagonist's own. Elara and Isolde count at value 1 (ED#E2RomActive,
// IS#I2RomActive) and are False() when their mod is missing, with their negation True()
// (ra_fr_elara_love / _nolove, ra_fr_isolde_love / _nolove in lib/bg2.tpa); Jaheira,
// Aerie, Viconia and Anomen count at 1 or 2 (3 = ended). The partner need not be in the
// party: nothing here tests InParty. The six romance states share their replies and
// answers, which name nobody; the none state has its own. No reply sets anything.
IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_elara_love%~ THEN BEGIN ra_f9_elara
  SAY @6640
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_isolde_love%
%ra_fr_elara_nolove%~ THEN BEGIN ra_f9_isolde
  SAY @6641
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_jaheira_rom%
%ra_fr_elara_nolove%
%ra_fr_isolde_nolove%~ THEN BEGIN ra_f9_jaheira
  SAY @6642
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_aerie_rom%
%ra_fr_elara_nolove%
%ra_fr_isolde_nolove%
%ra_fr_jaheira_norom%~ THEN BEGIN ra_f9_aerie
  SAY @6643
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_viconia_rom%
%ra_fr_elara_nolove%
%ra_fr_isolde_nolove%
%ra_fr_jaheira_norom%
%ra_fr_aerie_norom%~ THEN BEGIN ra_f9_viconia
  SAY @6644
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_anomen_rom%
%ra_fr_elara_nolove%
%ra_fr_isolde_nolove%
%ra_fr_jaheira_norom%
%ra_fr_aerie_norom%
%ra_fr_viconia_norom%~ THEN BEGIN ra_f9_anomen
  SAY @6645
  IF ~~ THEN REPLY @6647 DO ~%ra_friend_next%~ GOTO ra_f9_well
  IF ~~ THEN REPLY @6648 DO ~%ra_friend_next%~ GOTO ra_f9_record
  IF ~~ THEN REPLY @6649 DO ~%ra_friend_next%~ GOTO ra_f9_advice
  IF ~~ THEN REPLY @6650 DO ~%ra_friend_next%~ GOTO ra_f9_private
END

IF ~Global("RA#Friend","GLOBAL",17)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
%ra_fr_elara_nolove%
%ra_fr_isolde_nolove%
%ra_fr_jaheira_norom%
%ra_fr_aerie_norom%
%ra_fr_viconia_norom%
%ra_fr_anomen_norom%~ THEN BEGIN ra_f9_none
  SAY @6646
  IF ~~ THEN REPLY @6655 DO ~%ra_friend_next%~ GOTO ra_f9_none_hurry
  IF ~~ THEN REPLY @6656 DO ~%ra_friend_next%~ GOTO ra_f9_none_confess
  IF ~~ THEN REPLY @6657 DO ~%ra_friend_next%~ GOTO ra_f9_none_curt
END

IF ~~ THEN BEGIN ra_f9_well
  SAY @6651
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_record
  SAY @6652
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_advice
  SAY @6653
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_private
  SAY @6654
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_none_hurry
  SAY @6658
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_none_confess
  SAY @6659
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f9_none_curt
  SAY @6660
  IF ~~ THEN EXIT
END

// --- Talk 10: what freedom means now ---------------------------------------------------
// RA#Friend 19 (gate in the raise block: chapter 4 or later and RA#PoF 9). One state: it
// does not depend on how the quest ended, and says nothing of his parents being alive or
// not. The workshop is a half-joke. No reply sets anything.
IF ~Global("RA#Friend","GLOBAL",19)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f10
  SAY @6720
  IF ~~ THEN REPLY @6721 DO ~%ra_friend_next%~ GOTO ra_f10_good
  IF ~~ THEN REPLY @6722 DO ~%ra_friend_next%~ GOTO ra_f10_talk
  IF ~~ THEN REPLY @6723 DO ~%ra_friend_next%~ GOTO ra_f10_customer
  IF ~~ THEN REPLY @6724 DO ~%ra_friend_next%~ GOTO ra_f10_curt
END

IF ~~ THEN BEGIN ra_f10_good
  SAY @6725
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f10_talk
  SAY @6726
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f10_customer
  SAY @6727
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f10_curt
  SAY @6728
  IF ~~ THEN EXIT
END

// --- Talk 11: loyalty ------------------------------------------------------------------
// RA#Friend 21 (gate in the raise block: chapter 6 or later, after Spellhold). What was
// taken from the protagonist is not named, and nothing that happened there is recapped.
// No reply sets anything.
IF ~Global("RA#Friend","GLOBAL",21)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN ra_f11
  SAY @6800
  IF ~~ THEN REPLY @6801 DO ~%ra_friend_next%~ GOTO ra_f11_thanks
  IF ~~ THEN REPLY @6802 DO ~%ra_friend_next%~ GOTO ra_f11_know
  IF ~~ THEN REPLY @6803 DO ~%ra_friend_next%~ GOTO ra_f11_trade
  IF ~~ THEN REPLY @6804 DO ~%ra_friend_next%~ GOTO ra_f11_curt
END

IF ~~ THEN BEGIN ra_f11_thanks
  SAY @6805
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f11_know
  SAY @6806
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f11_trade
  SAY @6807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f11_curt
  SAY @6808
  IF ~~ THEN EXIT
END

// --- Talk 12: the future ---------------------------------------------------------------
// RA#Friend 23 (gate in the raise block: chapter 6 or later). Three opening states, the
// same but for one sentence: RA#FrSupport 1 (first, and wins even when RA#FrMocked is 1 too:
// mocked in talk 4, backed him in talk 7), RA#FrMocked 1 with RA#FrSupport 0, neither. Replies and answers are shared; every reply carries the
// counter, which takes RA#Friend to 24 (done). No flag is set.
IF ~Global("RA#Friend","GLOBAL",23)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#FrSupport","GLOBAL",1)~ THEN BEGIN ra_f12_support
  SAY @6880
  IF ~~ THEN REPLY @6883 DO ~%ra_friend_next%~ GOTO ra_f12_friend
  IF ~~ THEN REPLY @6884 DO ~%ra_friend_next%~ GOTO ra_f12_road
  IF ~~ THEN REPLY @6885 DO ~%ra_friend_next%~ GOTO ra_f12_receipt
END

IF ~Global("RA#Friend","GLOBAL",23)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#FrSupport","GLOBAL",0)
Global("RA#FrMocked","GLOBAL",1)~ THEN BEGIN ra_f12_mocked
  SAY @6881
  IF ~~ THEN REPLY @6883 DO ~%ra_friend_next%~ GOTO ra_f12_friend
  IF ~~ THEN REPLY @6884 DO ~%ra_friend_next%~ GOTO ra_f12_road
  IF ~~ THEN REPLY @6885 DO ~%ra_friend_next%~ GOTO ra_f12_receipt
END

IF ~Global("RA#Friend","GLOBAL",23)
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
Global("RA#FrSupport","GLOBAL",0)
Global("RA#FrMocked","GLOBAL",0)~ THEN BEGIN ra_f12_neither
  SAY @6882
  IF ~~ THEN REPLY @6883 DO ~%ra_friend_next%~ GOTO ra_f12_friend
  IF ~~ THEN REPLY @6884 DO ~%ra_friend_next%~ GOTO ra_f12_road
  IF ~~ THEN REPLY @6885 DO ~%ra_friend_next%~ GOTO ra_f12_receipt
END

IF ~~ THEN BEGIN ra_f12_friend
  SAY @6886
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f12_road
  SAY @6887
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ra_f12_receipt
  SAY @6888
  IF ~~ THEN EXIT
END

END
