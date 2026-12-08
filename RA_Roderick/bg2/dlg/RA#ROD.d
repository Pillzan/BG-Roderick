// Roderick Ashford in Shadows of Amn - the recruitment scene at the Docks.
//
// RA#ROD  : his pre-join dialogue (CRE dialog file): what he says after the
//           scene, his offer, and talking to him again before he has joined
// RA#DEBT : the debt collectors' dialogue. Hobb Tarrow (RA#DEBT1) starts it when
//           the party is near (bg2/baf/debt.baf); Dunstan Pike (RA#DEBT2) has no
//           dialogue file and never speaks. Roderick's lines are CHAIN lines
//           spoken from RA#ROD.
//
// Compiled with EVALUATE_BUFFER: %ra_bribe_less% and %ra_persuade_less% come
// from lib/config.tpa, %ra_bribe% is the sum the tra text names.
//
// Globals (all GLOBAL):
//   RA#Spawned   1 once the spawn block in AR0300 has placed the three of them
//   RA#Scene     0 not begun, 1 talking, 2 settled peacefully (the collectors
//                leave), 3 fight, 4 the party walked away (RA#WalkTimer runs),
//                5 over: the collectors are dead or gone (set by RA#ROD.BCS)
//   RA#Recruit   how the scene ended: 1 mediated, 2 investigated, 3 paid,
//                4 fought, 5 walked away, 6 sided with the collectors
//   RA#Exposed   1 once the investigation has shown the cheat
//   RA#MedFailed 1 once the Charisma check has failed (closes that option)
//   RA#Met       1 once he has introduced himself
//   RA#KickedOut 0 in the party (or never joined), 1 dismissed and waiting
//
// The peaceful outcomes (1, 2, 3, 6) run on in the same conversation: the
// chain ends with EXTERN to his state for that outcome, then his introduction
// and offer. After a fight (4) RA#ROD.BCS opens his own conversation once the
// collectors are dead or gone; after a walk-away (5) he stays where he is and
// the player speaks to him when ready. His first lines differ per outcome;
// the offer does not.

// ---------------------------------------------------------------------------
// Roderick, before he has joined
// ---------------------------------------------------------------------------
BEGIN ~RA#ROD~

// Talking to him again after the first meeting (declined).
IF ~Global("RA#Met","GLOBAL",1)
Global("RA#Recruit","GLOBAL",6)~ THEN BEGIN meet_again_6
  SAY @2121
  IF ~~ THEN REPLY @2124 GOTO rod_accept
  IF ~~ THEN REPLY @2117 GOTO rod_decline
END

IF ~Global("RA#Met","GLOBAL",1)~ THEN BEGIN meet_again
  SAY @2120
  IF ~~ THEN REPLY @2124 GOTO rod_accept
  IF ~~ THEN REPLY @2117 GOTO rod_decline
END

// His first words, one state per outcome.
IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",1)~ THEN BEGIN first_1
  SAY @2100
  IF ~~ THEN GOTO rod_intro
END

IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",2)~ THEN BEGIN first_2
  SAY @2101
  IF ~~ THEN GOTO rod_intro
END

IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",3)~ THEN BEGIN first_3
  SAY @2102
  IF ~~ THEN GOTO rod_intro
END

IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",4)~ THEN BEGIN first_4
  SAY @2103
  IF ~~ THEN GOTO rod_intro
END

IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",5)~ THEN BEGIN first_5
  SAY @2104
  IF ~~ THEN GOTO rod_intro
END

IF ~Global("RA#Met","GLOBAL",0)
Global("RA#Scene","GLOBAL",5)
Global("RA#Recruit","GLOBAL",6)~ THEN BEGIN first_6
  SAY @2105
  IF ~~ THEN GOTO rod_intro
END

// The scene has not ended: the player spoke to him while the collectors are
// still there.
IF ~Global("RA#Met","GLOBAL",0)
GlobalLT("RA#Scene","GLOBAL",5)~ THEN BEGIN scene_pending
  SAY @2122
  IF ~~ THEN EXIT
END

// --- The introduction and the offer (the same after every outcome) ---
IF ~~ THEN BEGIN rod_intro
  SAY @2110 = @2111
  IF ~~ THEN DO ~SetGlobal("RA#Met","GLOBAL",1)~ GOTO rod_offer
END

IF ~~ THEN BEGIN rod_offer
  SAY @2112
  IF ~~ THEN REPLY @2123 GOTO rod_accept
  IF ~~ THEN REPLY @2115 GOTO rod_about
  IF ~~ THEN REPLY @2117 GOTO rod_decline
END

IF ~~ THEN BEGIN rod_about
  SAY @2116
  IF ~~ THEN GOTO rod_offer
END

IF ~~ THEN BEGIN rod_accept
  SAY @2113
  IF ~~ THEN DO ~SetGlobal("RA#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN rod_decline
  SAY @2118
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// The debt collectors (Hobb Tarrow speaks; Dunstan Pike stands behind him)
// ---------------------------------------------------------------------------
BEGIN ~RA#DEBT~

// The party walked away and the collectors have not yet left: Hobb is still
// there to be talked to.
IF ~Global("RA#Scene","GLOBAL",4)~ THEN BEGIN debt_walking
  SAY @2092
  IF ~~ THEN REPLY @2093 DO ~SetGlobal("RA#Scene","GLOBAL",1)~ GOTO debt_hub
  IF ~~ THEN REPLY @2094 EXIT
END

// The choice. Mediation closes after a failed check, the investigation after
// it has run (it ends the scene). The trigger makes it a starting state too:
// if the first conversation was broken off after RA#Scene became 1, clicking
// Hobb again resumes at the choice.
IF ~Global("RA#Scene","GLOBAL",1)~ THEN BEGIN debt_hub
  SAY @2020
  IF ~Global("RA#MedFailed","GLOBAL",0)~ THEN REPLY @2030 GOTO debt_mediate
  IF ~Global("RA#Exposed","GLOBAL",0)~ THEN REPLY @2031 GOTO debt_investigate
  IF ~PartyGoldGT(%ra_bribe_less%)~ THEN REPLY @2032 GOTO debt_pay
  IF ~~ THEN REPLY @2033 GOTO debt_fight
  IF ~~ THEN REPLY @2034 GOTO debt_side
  IF ~~ THEN REPLY @2035 GOTO debt_walk
END

// --- 1. Mediate: a Charisma check of the protagonist. ---
IF ~~ THEN BEGIN debt_mediate
  SAY @2040
  IF ~CheckStatGT(Player1,%ra_persuade_less%,CHR)~ THEN GOTO debt_med_pass
  IF ~!CheckStatGT(Player1,%ra_persuade_less%,CHR)~ THEN GOTO debt_med_fail
END

IF ~~ THEN BEGIN debt_med_fail
  SAY @2044
  IF ~~ THEN DO ~SetGlobal("RA#MedFailed","GLOBAL",1)~ GOTO debt_hub
END

// The scene opens: Hobb, Roderick, then the choice.
CHAIN IF ~Global("RA#Scene","GLOBAL",0)~ THEN RA#DEBT debt_start
  @2010 DO ~SetGlobal("RA#Scene","GLOBAL",1)~
  == RA#ROD @2011
  == RA#DEBT @2012
  == RA#ROD @2013
  == RA#DEBT @2014
  == RA#ROD @2015
  == RA#DEBT @2016
END RA#DEBT debt_hub

// 1. Mediated: the check passed.
CHAIN RA#DEBT debt_med_pass
  @2041
  == RA#ROD @2042
  == RA#DEBT @2043 DO ~SetGlobal("RA#Recruit","GLOBAL",1)
SetGlobal("RA#Scene","GLOBAL",2)~
EXTERN RA#ROD first_1

// 2. Investigated: the collectors' own answers show the cheat; no check.
CHAIN RA#DEBT debt_investigate
  @2050
  == RA#ROD @2051
  == RA#DEBT @2052
  == RA#ROD @2053
  == RA#DEBT @2054
  == RA#ROD @2055
  == RA#DEBT @2056
  == RA#DEBT @2057 DO ~SetGlobal("RA#Exposed","GLOBAL",1)
SetGlobal("RA#Recruit","GLOBAL",2)
SetGlobal("RA#Scene","GLOBAL",2)~
EXTERN RA#ROD first_2

// 3. Paid: the fixed sum from lib/config.tpa (ra_bribe).
CHAIN RA#DEBT debt_pay
  @2060
  == RA#ROD @2061
  == RA#DEBT @2062 DO ~TakePartyGold(%ra_bribe%)
DestroyGold(%ra_bribe%)
SetGlobal("RA#Recruit","GLOBAL",3)
SetGlobal("RA#Scene","GLOBAL",2)~
EXTERN RA#ROD first_3

// 4. Fought: the party sides with Roderick. The collectors turn hostile and
// Roderick fights beside the party (debt.baf and RA#ROD.BCS act on RA#Scene 3).
CHAIN RA#DEBT debt_fight
  @2070
  == RA#ROD @2071 DO ~SetGlobal("RA#Recruit","GLOBAL",4)
SetGlobal("RA#Scene","GLOBAL",3)~
EXIT

// 6. The party sides with the collectors: Roderick pays them off with what he
// has left and does not fight.
CHAIN RA#DEBT debt_side
  @2080
  == RA#ROD @2081
  == RA#ROD @2082
  == RA#DEBT @2083 DO ~SetGlobal("RA#Recruit","GLOBAL",6)
SetGlobal("RA#Scene","GLOBAL",2)~
EXTERN RA#ROD first_6

// 5. The party walks away: the collectors give up after a while (debt.baf),
// and Roderick stays where he is.
CHAIN RA#DEBT debt_walk
  @2090
  == RA#ROD @2091 DO ~SetGlobal("RA#Scene","GLOBAL",4)
SetGlobalTimer("RA#WalkTimer","GLOBAL",30)~
EXIT
