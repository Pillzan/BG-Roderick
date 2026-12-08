// The smugglers on the Docks: the quest The Price of Freedom, step 3. One
// exchange, then the fight. The carrier of the ledger speaks (bg2/quest/smug.baf
// starts the talk); either reply ends in Enemy() and RA#PoFFight 1, and the
// others turn hostile when their script sees that global. Text in
// tra/english/quest.tra (@5200-@5209). Compiled with EVALUATE_BUFFER.
//
// A smuggler who is clicked once the fight has begun says one line and nothing
// else (the second state).

BEGIN ~RA#SMUG~

IF ~Global("RA#PoFFight","GLOBAL",0)~ THEN BEGIN first
  SAY @5200
  IF ~~ THEN REPLY @5201 GOTO known
  IF ~~ THEN REPLY @5202 GOTO passing
END

IF ~~ THEN BEGIN known
  SAY @5203
  IF ~~ THEN DO ~SetGlobal("RA#PoFFight","GLOBAL",1) Enemy()~ EXIT
END

IF ~~ THEN BEGIN passing
  SAY @5204
  IF ~~ THEN DO ~SetGlobal("RA#PoFFight","GLOBAL",1) Enemy()~ EXIT
END

IF ~Global("RA#PoFFight","GLOBAL",1)~ THEN BEGIN fighting
  SAY @5205
  IF ~~ THEN EXIT
END
