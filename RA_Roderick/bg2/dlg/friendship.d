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

END
