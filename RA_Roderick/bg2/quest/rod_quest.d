// Roderick Ashford: the quest The Price of Freedom, step 1 "A name" (joined
// dialogue). Added to RA#RODJ with APPEND; text in tra/english/quest.tra
// (@5010-@5099). Compiled with EVALUATE_BUFFER: %ra_ch_2_less% comes from
// lib/platform.tpa and %ra_q_pause_ok% is the trigger text that keeps the quest
// quiet in chapters 4 and 5. Every quest state of RA#RODJ also carries
// !GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%): EET merges Throne of Bhaal's RA#R25J
// into RODJ, so the quest states must never fire there.
//
// RA#PoF 0 -> 1: at least two game days after he first joined (RA#PoFStart,
// started by bg2/baf/RA#ROD.baf), chapter 2 or later, his script opens the talk.
// The talk is also reachable by clicking him once the timer has run out. The
// letter is colder if the party fought Hobb and Dunstan (RA#Recruit 4) or sided
// with them (6). All three replies reach his admission about Marianne; the last
// transition sets RA#PoF to 1 (Voss is created in the Sea's Bounty by
// bg2/quest/ar0313.baf) and opens the journal entry.
//
// Step 3 (the Docks warehouse): the day-time remark (RA#PoF 2 by day on the
// Docks, once, RA#PoFDay) and the reading of the ledger (RA#PoF 3 and the party
// has RA#LEDGR; three replies, all reach RA#PoF 4 and the journal entry). Text
// @5210 and @5220-@5299.

APPEND ~RA#RODJ~

IF ~Global("RA#PoF","GLOBAL",0)
Global("RA#PoFTimerOn","GLOBAL",1)
GlobalTimerExpired("RA#PoFStart","GLOBAL")
GlobalGT("CHAPTER","GLOBAL",%ra_ch_2_less%)
%ra_q_pause_ok%
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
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
%ra_q_pause_ok%
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN q1_warm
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

// Step 3: by day on the Docks with Voss's lead, once.
IF ~Global("RA#PoF","GLOBAL",2)
Global("RA#PoFDay","GLOBAL",0)
%ra_q_pause_ok%
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)
AreaCheck("AR0300")
!TimeOfDay(NIGHT)~ THEN BEGIN q3_day
  SAY @5210
  IF ~~ THEN DO ~SetGlobal("RA#PoFDay","GLOBAL",1)~ EXIT
END

// Step 3: the ledger is in the pack.
IF ~Global("RA#PoF","GLOBAL",3)
PartyHasItem("RA#LEDGR")
%ra_q_pause_ok%
!GlobalGT("CHAPTER","GLOBAL",%ra_ch_7%)~ THEN BEGIN q3_ledger
  SAY @5220
  IF ~~ THEN GOTO q3_names
END

IF ~~ THEN BEGIN q3_names
  SAY @5221
  IF ~~ THEN GOTO q3_tomas
END

IF ~~ THEN BEGIN q3_tomas
  SAY @5222
  IF ~~ THEN REPLY @5230 GOTO q3_alive
  IF ~~ THEN REPLY @5231 GOTO q3_vandermere
  IF ~~ THEN REPLY @5232 GOTO q3_ok
END

IF ~~ THEN BEGIN q3_alive
  SAY @5240
  IF ~~ THEN GOTO q3_end
END

IF ~~ THEN BEGIN q3_vandermere
  SAY @5241
  IF ~~ THEN GOTO q3_end
END

IF ~~ THEN BEGIN q3_ok
  SAY @5242
  IF ~~ THEN GOTO q3_end
END

IF ~~ THEN BEGIN q3_end
  SAY @5243
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",4)~ UNSOLVED_JOURNAL @5290 EXIT
END

END
