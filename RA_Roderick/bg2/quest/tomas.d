// Tomas (RA#TOMAS) in the Temple of Ilmater in the Slums (AR0408): the quest The
// Price of Freedom, steps 4 and 6. Marianne Voss's son, twenty now. Step 4: he
// holds Roderick responsible, Roderick confesses that he suspected the job and
// took the money, and the player answers: support (RA#PoFTrust 2), silence (1) or
// rebuke (0). Then Tomas tells where Vandermere keeps the captives and the talk
// ends with RA#PoF 5 and the journal entry. Step 6 (RA#PoF 7, the captives are
// out): Roderick reports and offers help without claiming that the rescue erases
// anything; Tomas answers by the outcome flags, sets RA#PoF 8 and, unless he gives
// a guarded beginning, RA#PoFUnforgiven. Roderick's lines are CHAIN interjections
// of his joined dialogue RA#RODJ. Text in tra/english/quest.tra (@5300-@5399 and
// @5600-@5649). Compiled with EVALUATE_BUFFER (%ra_q_pause_ok% comes from
// lib/platform.tpa).
//
// States of RA#TOMAS, in the order the engine tests them:
//   closing    (a CHAIN, first in the file) RA#PoF 7, Roderick valid for the talk and
//              no pause: step 6. Roderick tells it, Tomas answers, Roderick offers
//              work; then, by the flags, v_hope, v_unf or v_veng (below)
//   no_rod     Roderick is not in the party: one line asking for him, then the
//              talk ends (the quest pauses without him)
//   again      RA#PoF 5-6: one line, he waits for news of the cellar
//   wait7      RA#PoF 7 when closing does not apply (chapters 4 and 5, or Roderick
//              cannot talk): one line, come back
//   after      RA#PoF 8 and above (Voss gives the reward: RA#PoF 9)
//   first      RA#PoF 4 (a CHAIN): the meeting and the confession, then confess
//   confess    Tomas answers the confession; the three replies set the trust
//   r_support, r_silence, r_rebuke   (CHAINs) his and Roderick's answers to each
//   house      (a CHAIN) where Vandermere's captives are
//   done       his last line; sets RA#PoF 5 and opens the journal entry
//   v_hope     (a CHAIN) Redemption set, no vengeance, trust 1 or 2: "Come back."
//              Sets RA#PoF 8 and the journal entry @5620.
//   v_unf      (a CHAIN) Tomas cannot forgive: RA#PoFUnforgiven 1, RA#PoF 8, @5621
//   v_veng     (a CHAIN) the same after vengeance: RA#PoFUnforgiven 1, RA#PoF 8, @5621
//   Vengeance always gives Unforgiven; so do Redemption 0 (the bribe, a fight
//   before the talk) and trust 0 (the rebuke).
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
GlobalLT("RA#PoF","GLOBAL",7)~ THEN BEGIN again
  SAY @5301
  IF ~~ THEN EXIT
END

IF ~Global("RA#PoF","GLOBAL",7)~ THEN BEGIN wait7
  SAY @5605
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
  IF ~~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",5)
RealSetGlobalTimer("RA#FrTimer","GLOBAL",%ra_friend_delay%)~ UNSOLVED_JOURNAL @5390 EXIT
END

// The meeting: Tomas knows the name, Roderick has no speech left, and then he says it.
CHAIN IF ~Global("RA#PoF","GLOBAL",4)
IsValidForPartyDialogue("RA#ROD")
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

// Step 6 (RA#PoF 7). WEIGHT #-1 puts the state first in the file, before the states
// for RA#PoF 5-7 (it needs Roderick valid for the talk, so it never meets no_rod).
// Roderick tells that they are out and offers work, not repayment. The three
// endings follow from the flags: vengeance (it always means Unforgiven), no
// vengeance but no rescue-first (Redemption 0) or a rebuke (trust 0), and
// otherwise the guarded beginning. RA#PoFUnforgiven is set on the first two. The
// three conditions exclude each other, because the engine may test transitions
// in either order.
CHAIN IF WEIGHT #-1 ~Global("RA#PoF","GLOBAL",7)
IsValidForPartyDialogue("RA#ROD")
%ra_q_pause_ok%~ THEN RA#TOMAS closing @5600
  == RA#RODJ @5601
  == RA#TOMAS @5602
  == RA#RODJ @5603
END
  IF ~Global("RA#PoFVengeance","GLOBAL",1)~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",8)
SetGlobal("RA#PoFUnforgiven","GLOBAL",1)~ UNSOLVED_JOURNAL @5621 EXTERN RA#TOMAS v_veng
  IF ~!Global("RA#PoFVengeance","GLOBAL",1)
OR(2)
Global("RA#PoFRedemption","GLOBAL",0)
Global("RA#PoFTrust","GLOBAL",0)~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",8)
SetGlobal("RA#PoFUnforgiven","GLOBAL",1)~ UNSOLVED_JOURNAL @5621 EXTERN RA#TOMAS v_unf
  IF ~!Global("RA#PoFVengeance","GLOBAL",1)
!Global("RA#PoFRedemption","GLOBAL",0)
!Global("RA#PoFTrust","GLOBAL",0)~ THEN DO ~SetGlobal("RA#PoF","GLOBAL",8)~ UNSOLVED_JOURNAL @5620 EXTERN RA#TOMAS v_hope

CHAIN RA#TOMAS v_hope @5610
  == RA#RODJ @5611
EXIT

CHAIN RA#TOMAS v_unf @5612
  == RA#RODJ @5613
EXIT

CHAIN RA#TOMAS v_veng @5614
  == RA#RODJ @5615
EXIT
