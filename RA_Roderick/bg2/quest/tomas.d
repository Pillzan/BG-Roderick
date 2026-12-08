// Tomas (RA#TOMAS) in the Temple of Ilmater in the Slums (AR0408): the quest The
// Price of Freedom, step 4. Marianne Voss's son, twenty now. He holds Roderick
// responsible, Roderick confesses that he suspected the job and took the money,
// and the player answers: support (RA#PoFTrust 2), silence (1) or rebuke (0).
// Then Tomas tells where Vandermere keeps the captives and the talk ends with
// RA#PoF 5 and the journal entry. Roderick's lines are CHAIN interjections of his
// joined dialogue RA#RODJ. Text in tra/english/quest.tra (@5300-@5399).
// Compiled with EVALUATE_BUFFER (%ra_q_pause_ok% comes from lib/platform.tpa).
//
// States of RA#TOMAS, in the order the engine tests them:
//   no_rod     Roderick is not in the party: one line asking for him, then the
//              talk ends (the quest pauses without him)
//   again      RA#PoF 5-7: one line, he waits for news of the cellar
//   after      RA#PoF 8 and above (the later steps add their own states)
//   first      RA#PoF 4 (a CHAIN): the meeting and the confession, then confess
//   confess    Tomas answers the confession; the three replies set the trust
//   r_support, r_silence, r_rebuke   (CHAINs) his and Roderick's answers to each
//   house      (a CHAIN) where Vandermere's captives are
//   done       his last line; sets RA#PoF 5 and opens the journal entry
// Tomas is never hostile; he leaves the temple for no reason. The CHAIN
// interjections of Roderick carry no InParty guard: every one of them is reached
// only through the first state, which needs him in the party, and a guard makes WeiDU add
// a fallback GOTO, which comes before his line in the compiled state.

BEGIN ~RA#TOMAS~

IF ~!InParty("RA#ROD")~ THEN BEGIN no_rod
  SAY @5300
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",4)
GlobalLT("RA#PoF","GLOBAL",8)~ THEN BEGIN again
  SAY @5301
  IF ~~ THEN EXIT
END

IF ~GlobalGT("RA#PoF","GLOBAL",7)~ THEN BEGIN after
  SAY @5302
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN confess
  SAY @5315
  IF ~~ THEN REPLY @5320 DO ~SetGlobal("RA#PoFTrust","GLOBAL",2)~ GOTO r_support
  IF ~~ THEN REPLY @5321 DO ~SetGlobal("RA#PoFTrust","GLOBAL",1)~ GOTO r_silence
  IF ~~ THEN REPLY @5322 DO ~SetGlobal("RA#PoFTrust","GLOBAL",0)~ GOTO r_rebuke
END

IF ~~ THEN BEGIN done
  SAY @5350
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",5)~ UNSOLVED_JOURNAL @5390 EXIT
END

// The meeting: Tomas knows the name, Roderick has no speech left, and then he says it.
CHAIN IF ~Global("RA#PoF","GLOBAL",4)
InParty("RA#ROD")
%ra_q_pause_ok%~ THEN RA#TOMAS first @5310
  == RA#RODJ @5311
  == RA#TOMAS @5312
  == RA#RODJ @5313 = @5314
END RA#TOMAS confess

CHAIN RA#TOMAS r_support @5330
  == RA#RODJ @5331
END RA#TOMAS house

CHAIN RA#TOMAS r_silence @5332
  == RA#RODJ @5333
END RA#TOMAS house

CHAIN RA#TOMAS r_rebuke @5334
  == RA#RODJ @5335
END RA#TOMAS house

CHAIN RA#TOMAS house @5340
  == RA#RODJ @5341
  == RA#TOMAS @5342
  == RA#RODJ @5343
END RA#TOMAS done
