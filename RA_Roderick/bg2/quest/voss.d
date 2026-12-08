// Gerrit Voss (RA#VOSS) in the Sea's Bounty: the quest The Price of Freedom,
// step 2. His script (bg2/quest/voss.baf) starts the talk when Roderick is in
// the party and the party is near; the CRE's dialogue is this file. Text in
// tra/english/quest.tra (@5100-@5199). Compiled with EVALUATE_BUFFER.
//
// States, in the order the engine tests them:
//   no_rod       Roderick is not in the party or cannot talk: one line asking for him, then
//                the talk ends (the quest pauses without him)
//   first_1..6   the first meeting, one state per RA#Recruit outcome (1 mediated,
//                2 investigated, 3 paid, 4 fought, 5 walked away, 6 sided with
//                the collectors); the transition out of each sets RA#PoF 2 and
//                opens the journal entry, then they share "truth" and "lead"
//   first_0      the same for any other value of RA#Recruit, so no start is a dead end
//   wait1        RA#PoF 1 in chapters 4 and 5 (the first meeting is paused): one line
//   reward       RA#PoF 8 (Tomas's closing talk is done): step 6. Voss asks, Roderick
//                tells him that the boy is alive and how it ended (rw_h, or rw_u after
//                Unforgiven), Voss offers the sword (rw_forge), and rw_give gives
//                RA#LIE3 to Roderick, destroys every RA#LIE2 the party carries,
//                gives 24000 XP, sets RA#PoF 9 and closes the quest
//   wait8        RA#PoF 8 in chapters 4 and 5: one line
//   again        RA#PoF 2-7: the lead once more
//   after        RA#PoF 9 (the quest is done)
// Voss never leaves the Sea's Bounty and is never hostile. The reward states sit
// before again and after, which would otherwise answer first.

BEGIN ~RA#VOSS~

IF ~!IsValidForPartyDialogue("RA#ROD")~ THEN BEGIN no_rod
  SAY @5100
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",1)
%ra_q_pause_ok%~ THEN BEGIN first_1
  SAY @5110
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",2)
%ra_q_pause_ok%~ THEN BEGIN first_2
  SAY @5111
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",3)
%ra_q_pause_ok%~ THEN BEGIN first_3
  SAY @5112
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",4)
%ra_q_pause_ok%~ THEN BEGIN first_4
  SAY @5113
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",5)
%ra_q_pause_ok%~ THEN BEGIN first_5
  SAY @5114
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",6)
%ra_q_pause_ok%~ THEN BEGIN first_6
  SAY @5115
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
%ra_q_pause_ok%~ THEN BEGIN first_0
  SAY @5116
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~~ THEN BEGIN truth
  SAY @5120
  IF ~~ THEN GOTO lead
END

IF ~~ THEN BEGIN lead
  SAY @5121
  IF ~~ THEN REPLY @5130 GOTO why
  IF ~~ THEN REPLY @5131 GOTO farewell
END

IF ~~ THEN BEGIN why
  SAY @5140
  IF ~~ THEN GOTO farewell
END

IF ~~ THEN BEGIN farewell
  SAY @5141
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",1)~ THEN BEGIN wait1
  SAY @5105
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",8)
%ra_q_pause_ok%~ THEN BEGIN reward
  SAY @5650
  IF ~!Global("RA#PoFUnforgiven","GLOBAL",1)~ THEN EXTERN RA#RODJ rw_h
  IF ~Global("RA#PoFUnforgiven","GLOBAL",1)~ THEN EXTERN RA#RODJ rw_u
END

IF ~Global("RA#PoF","GLOBAL",8)~ THEN BEGIN wait8
  SAY @5659
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",1)
GlobalLT("RA#PoF","GLOBAL",8)~ THEN BEGIN again
  SAY @5150
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",8)~ THEN BEGIN after
  SAY @5160
  IF ~~ THEN EXIT
END

// The sword is given in the last state: Roderick creates it in his own queue, every RA#LIE2 in the
// party is destroyed (Roderick's own among them: a sold or lost one cannot make the
// reward fail), Roderick takes it in hand (EquipMostDamagingMelee), 24000 XP once,
// RA#PoF 9 and the quest is done.
IF ~~ THEN BEGIN rw_give
  SAY @5658
  IF ~~ THEN DO ~ActionOverride(Player1,DestroyItem("RA#LIE2"))
ActionOverride(Player2,DestroyItem("RA#LIE2"))
ActionOverride(Player3,DestroyItem("RA#LIE2"))
ActionOverride(Player4,DestroyItem("RA#LIE2"))
ActionOverride(Player5,DestroyItem("RA#LIE2"))
ActionOverride(Player6,DestroyItem("RA#LIE2"))
ActionOverride("RA#ROD",CreateItem("RA#LIE3",0,0,0))
ActionOverride("RA#ROD",EquipMostDamagingMelee())
AddexperienceParty(24000)
SetGlobal("RA#PoF","GLOBAL",9)
RealSetGlobalTimer("RA#FrTimer","GLOBAL",%ra_friend_delay%)
AddJournalEntry(@5660,QUEST_DONE)~ EXIT
END

// Roderick tells it. After Unforgiven he has nothing to hide behind; both end on
// the sword.
CHAIN RA#RODJ rw_h @5651
  == RA#VOSS @5652
END RA#VOSS rw_forge_in

CHAIN RA#RODJ rw_u @5653
  == RA#VOSS @5654
END RA#VOSS rw_forge_in

CHAIN RA#VOSS rw_forge_in @5655
  == RA#RODJ @5656
END RA#VOSS rw_give
