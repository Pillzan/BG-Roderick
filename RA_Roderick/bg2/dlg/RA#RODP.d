// Roderick Ashford in Shadows of Amn - post dialogue, used while he is
// dismissed (PDIALOG.2DA POST_DIALOG_FILE).
//
// RA#KickedOut 0 = in the party (or never joined); the first state runs when
// he is dismissed. 1 = dismissed and waiting.
// Wait here is not offered in chapters 4 (Brynnlaw, Spellhold) and 5 (the
// Underdark): the party cannot come back to the spot. Going back to the Sea's
// Bounty (lib/config.tpa: ra_wait_area, ra_wait_x, ra_wait_y) works from
// anywhere. Compiled with EVALUATE_BUFFER.

BEGIN ~RA#RODP~

IF ~Global("RA#KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @2130
  IF ~~ THEN REPLY @2131 GOTO stay_in_party
  IF ~!Global("CHAPTER","GLOBAL",%ra_ch_4%)
!Global("CHAPTER","GLOBAL",%ra_ch_5%)~ THEN REPLY @2132 GOTO wait_here
  IF ~~ THEN REPLY @2133 GOTO go_back
END

IF ~~ THEN BEGIN stay_in_party
  SAY @2134
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @2135
  IF ~~ THEN DO ~SetGlobal("RA#KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_back
  SAY @2136
  IF ~~ THEN DO ~SetGlobal("RA#KickedOut","GLOBAL",1)
MoveGlobal("%ra_wait_area%",Myself,[%ra_wait_x%.%ra_wait_y%])~ EXIT
END

IF ~Global("RA#KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @2140
  IF ~~ THEN REPLY @2141 DO ~SetGlobal("RA#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @2142 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @2143
  IF ~~ THEN EXIT
END
