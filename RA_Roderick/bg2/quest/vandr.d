// Edric Vandermere (RA#VANDR) in the cellar of his house in the Bridge District
// (AR0528): the quest The Price of Freedom, step 5. He bargains first, and the player
// answers with one of four replies. Roderick's lines are CHAIN interjections of his
// joined dialogue RA#RODJ. Text in tra/english/quest.tra (@5400-@5599).
// Compiled with EVALUATE_BUFFER (%ra_q_pause_ok% comes from lib/platform.tpa,
// nothing else from lib/config.tpa).
//
// States of RA#VANDR, in the order the engine tests them:
//   no_rod       Roderick is not in the party or cannot talk: one line asking for him, then the
//                talk ends (the quest pauses without him)
//   after        RA#PoF 6 and above: one line (he is hostile, or on his way out)
//   after_rescue RA#PoF 5 with the captives already freed: the second round, so a
//                broken-off talk goes on from there and never offers the bargain twice
//   first        RA#PoF 5 (a CHAIN): the meeting and the bargain, then choose
//   choose       the four replies:
//     1 rescue first    sets RA#PoFRedemption and RA#PoFFreed (the captives leave at once,
//                       bg2/quest/ar0528.baf), then after_rescue: justice, vengeance or a fight
//     2 justice         (needs the ledger) the Amnish guard: sets RA#PoFJustice, RA#PoF 6,
//                       and Vandermere walks out (EscapeAreaDestroy)
//     3 vengeance       he surrenders and Roderick kills him: sets RA#PoFVengeance, RA#PoF 6
//     4 the bribe       Roderick refuses, the player may insist or turn back to choose; if they
//                       insist (RA#PoFBribed, a marker for the tests), Roderick refuses again
//                       and Vandermere attacks, and no purse changes hands:
//                       RA#PoF 6 and no outcome flag
//   Justice and vengeance are in different branches and no path sets both.
// The RA#PoF 6 and journal transitions are the last ones of their branches (j_end,
// v_end, fight_end, bribe_fin).

BEGIN ~RA#VANDR~

IF ~!IsValidForPartyDialogue("RA#ROD")~ THEN BEGIN no_rod
  SAY @5400
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",5)~ THEN BEGIN after
  SAY @5401
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",5)
Global("RA#PoFFreed","GLOBAL",1)~ THEN BEGIN after_rescue
  SAY @5432
  IF ~PartyHasItem("RA#LEDGR")~ THEN REPLY @5421 GOTO justice
  IF ~~ THEN REPLY @5422 GOTO vengeance
  IF ~~ THEN REPLY @5424 GOTO fight_end
END

IF ~~ THEN BEGIN choose
  SAY @5413
  IF ~~ THEN REPLY @5420 DO ~SetGlobal("RA#PoFRedemption","GLOBAL",1)
SetGlobal("RA#PoFFreed","GLOBAL",1)~ GOTO rescue
  IF ~PartyHasItem("RA#LEDGR")~ THEN REPLY @5421 GOTO justice
  IF ~~ THEN REPLY @5422 GOTO vengeance
  IF ~~ THEN REPLY @5423 GOTO bribe
END

IF ~~ THEN BEGIN bribe_argue
  SAY @5472
  IF ~~ THEN REPLY @5473 DO ~SetGlobal("RA#PoFBribed","GLOBAL",1)~ GOTO bribe_end
  IF ~~ THEN REPLY @5474 GOTO choose
END

IF ~~ THEN BEGIN j_end
  SAY @5442
  IF ~~ THEN DO ~SetGlobal("RA#PoFJustice","GLOBAL",1)
SetGlobal("RA#PoF","GLOBAL",6)
EscapeAreaDestroy(30)~ UNSOLVED_JOURNAL @5490 EXIT
END

IF ~~ THEN BEGIN v_end
  SAY @5452
  IF ~~ THEN DO ~SetGlobal("RA#PoFVengeance","GLOBAL",1)
SetGlobal("RA#PoF","GLOBAL",6)
Kill("RA#VANDR")~ UNSOLVED_JOURNAL @5491 EXIT
END

IF ~~ THEN BEGIN fight_end
  SAY @5481
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",6)
Enemy()~ UNSOLVED_JOURNAL @5492 EXIT
END

IF ~~ THEN BEGIN bribe_fin
  SAY @5477
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",6)
Enemy()~ UNSOLVED_JOURNAL @5492 EXIT
END

// The meeting: Vandermere knows the name, Roderick answers once, then the bargain.
CHAIN IF ~Global("RA#PoF","GLOBAL",5)
!Global("RA#PoFFreed","GLOBAL",1)
IsValidForPartyDialogue("RA#ROD")
%ra_q_pause_ok%~ THEN RA#VANDR first @5410
  == RA#RODJ @5411
  == RA#VANDR @5412
END RA#VANDR choose

// 1. Rescue first: the captives go; the second round follows in after_rescue.
CHAIN RA#VANDR rescue @5430
  == RA#RODJ @5431
END RA#VANDR after_rescue

// 2. Justice.
CHAIN RA#VANDR justice @5440
  == RA#RODJ @5441
END RA#VANDR j_end

// 3. Vengeance.
CHAIN RA#VANDR vengeance @5450
  == RA#RODJ @5451
END RA#VANDR v_end

// 4. The bribe.
CHAIN RA#VANDR bribe @5470
  == RA#RODJ @5471
END RA#VANDR bribe_argue

CHAIN RA#VANDR bribe_end @5475
  == RA#RODJ @5476
END RA#VANDR bribe_fin
