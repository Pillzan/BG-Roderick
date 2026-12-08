// Roderick Ashford: the quest The Price of Freedom, step 1 "A name" (joined
// dialogue). Added to RA#RODJ with APPEND; text in tra/english/quest.tra
// (@5010-@5099). Compiled with EVALUATE_BUFFER: %ra_ch_2_less% comes from
// lib/platform.tpa and %ra_q_pause_ok% is the trigger text that keeps the quest
// quiet in chapters 4 and 5.
//
// RA#PoF 0 -> 1: at least two game days after he first joined (RA#PoFStart,
// started by bg2/baf/RA#ROD.baf), chapter 2 or later, his script opens the talk.
// The talk is also reachable by clicking him once the timer has run out. The
// letter is colder if the party fought Hobb and Dunstan (RA#Recruit 4) or sided
// with them (6). All three replies reach his admission about Marianne; the last
// transition sets RA#PoF to 1 (Voss is created in the Sea's Bounty by
// bg2/quest/ar0313.baf) and opens the journal entry.

APPEND ~RA#RODJ~

IF ~Global("RA#PoF","GLOBAL",0)
Global("RA#PoFTimerOn","GLOBAL",1)
GlobalTimerExpired("RA#PoFStart","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",%ra_ch_2_less%)
%ra_q_pause_ok%
OR(2)
Global("RA#Recruit","GLOBAL",4)
Global("RA#Recruit","GLOBAL",6)~ THEN BEGIN q1_cold
  SAY @5011
  IF ~~ THEN GOTO q1_marianne
END

IF ~Global("RA#PoF","GLOBAL",0)
Global("RA#PoFTimerOn","GLOBAL",1)
GlobalTimerExpired("RA#PoFStart","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",%ra_ch_2_less%)
%ra_q_pause_ok%~ THEN BEGIN q1_warm
  SAY @5010
  IF ~~ THEN GOTO q1_marianne
END

IF ~~ THEN BEGIN q1_marianne
  SAY @5012
  IF ~~ THEN REPLY @5020 GOTO q1_pressed
  IF ~~ THEN REPLY @5021 GOTO q1_trap
  IF ~~ THEN REPLY @5022 GOTO q1_go
END

IF ~~ THEN BEGIN q1_pressed
  SAY @5030
  IF ~~ THEN GOTO q1_admit
END

IF ~~ THEN BEGIN q1_trap
  SAY @5031
  IF ~~ THEN GOTO q1_admit
END

IF ~~ THEN BEGIN q1_go
  SAY @5032
  IF ~~ THEN GOTO q1_admit
END

IF ~~ THEN BEGIN q1_admit
  SAY @5040
  IF ~~ THEN GOTO q1_end
END

IF ~~ THEN BEGIN q1_end
  SAY @5041
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",1)~ UNSOLVED_JOURNAL @5090 EXIT
END

END
