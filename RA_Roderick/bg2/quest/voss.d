// Gerrit Voss (RA#VOSS) in the Sea's Bounty: the quest The Price of Freedom,
// step 2. His script (bg2/quest/voss.baf) starts the talk when Roderick is in
// the party and the party is near; the CRE's dialogue is this file. Text in
// tra/english/quest.tra (@5100-@5199). Compiled with EVALUATE_BUFFER.
//
// States, in the order the engine tests them:
//   no_rod       Roderick is not in the party: one line asking for him, then
//                the talk ends (the quest pauses without him)
//   first_1..6   the first meeting, one state per RA#Recruit outcome (1 mediated,
//                2 investigated, 3 paid, 4 fought, 5 walked away, 6 sided with
//                the collectors); the transition out of each sets RA#PoF 2 and
//                opens the journal entry, then they share "truth" and "lead"
//   first_0      the same for any other value of RA#Recruit, so no start is a dead end
//   again        RA#PoF 2-7: the lead once more
//   after        RA#PoF 8 and above (the later steps add their own states on top)
// Voss never leaves the Sea's Bounty and is never hostile.

BEGIN ~RA#VOSS~

IF ~!InParty("RA#ROD")~ THEN BEGIN no_rod
  SAY @5100
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",1)~ THEN BEGIN first_1
  SAY @5110
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",2)~ THEN BEGIN first_2
  SAY @5111
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",3)~ THEN BEGIN first_3
  SAY @5112
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",4)~ THEN BEGIN first_4
  SAY @5113
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",5)~ THEN BEGIN first_5
  SAY @5114
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)
Global("RA#Recruit","GLOBAL",6)~ THEN BEGIN first_6
  SAY @5115
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",2)~ UNSOLVED_JOURNAL @5190 GOTO truth
END

IF ~Global("RA#PoF","GLOBAL",1)~ THEN BEGIN first_0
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

IF ~GlobalGT("RA#PoF","GLOBAL",1)
GlobalLT("RA#PoF","GLOBAL",8)~ THEN BEGIN again
  SAY @5150
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",7)~ THEN BEGIN after
  SAY @5160
  IF ~~ THEN EXIT
END
