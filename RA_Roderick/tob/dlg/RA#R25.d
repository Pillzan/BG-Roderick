// Roderick Ashford in Throne of Bhaal (BG2:EE) - post dialogue and the two
// files that hold no content yet. Text: tra/english/tob.tra.
//
// RA#R25P : the summoning by the Fate Spirit (dialogue of RA#RODT.CRE) and,
//           once he has left a ToB party, dismissal and rejoining
//           (PDIALOG.2DA 25POST_DIALOG_FILE)
// RA#R25J : joined dialogue in ToB (PDIALOG.2DA 25JOIN_DIALOG_FILE); version 1
//           has no talks, its only state can never be entered
// RA#R25B : ToB banter file (INTERDIA.2DA 25FILE); the same
//
// Globals: RA#Summoned (0 never asked, 1 asked of the Fate Spirit, 2 met in
// ToB or already in a ToB party), RA#Met (1 = he has met the player before),
// RA#KickedOut (0 in the party, 1 dismissed and waiting).
// Every opening state's trigger excludes the others.

BEGIN ~RA#R25P~

// --- Summoned: he knows the player ---------------------------------------------
IF ~Global("RA#Summoned","GLOBAL",1)
Global("RA#Met","GLOBAL",1)~ THEN BEGIN summoned_known
  SAY @3000
  IF ~~ THEN GOTO known_offer
END

IF ~~ THEN BEGIN known_offer
  SAY @3001
  IF ~~ THEN REPLY @3002 GOTO summoned_join
  IF ~~ THEN REPLY @3003 GOTO summoned_wait
END

// --- Summoned: a stranger ----------------------------------------------------
IF ~Global("RA#Summoned","GLOBAL",1)
Global("RA#Met","GLOBAL",0)~ THEN BEGIN summoned_stranger
  SAY @3010 = @3011
  IF ~~ THEN REPLY @3012 GOTO summoned_join
  IF ~~ THEN REPLY @3003 GOTO summoned_wait
END

// --- Joining or waiting in the pocket plane ------------------------------------
IF ~~ THEN BEGIN summoned_join
  SAY @3004
  IF ~~ THEN DO ~SetGlobal("RA#Summoned","GLOBAL",2)
SetGlobal("RA#Met","GLOBAL",1)
SetGlobal("RA#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN summoned_wait
  SAY @3005
  IF ~~ THEN DO ~SetGlobal("RA#Summoned","GLOBAL",2)
SetGlobal("RA#Met","GLOBAL",1)
SetGlobal("RA#KickedOut","GLOBAL",1)~ EXIT
END

// --- Dismissal ---------------------------------------------------------------
// "Wait here" is withheld on BG2:EE once RA#RODT exists (RA#SpawnPlane 1; see
// tob/dlg/fatesp.d), so only the pocket plane remains (lib/tob.tpa sets
// ra_wait_trigger). The pocket plane is not offered where he already is in it, in Hell (AR4000)
// or at the Throne (AR6200).
IF ~!Global("RA#Summoned","GLOBAL",1)
Global("RA#KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @3020
  IF ~~ THEN REPLY @3021 GOTO stay_in_party
  IF ~%ra_wait_trigger%~ THEN REPLY @3022 GOTO wait_here
  IF ~!AreaCheck("AR4500")
!AreaCheck("AR4000")
!AreaCheck("AR6200")~ THEN REPLY @3023 GOTO to_pocket_plane
END

IF ~~ THEN BEGIN stay_in_party
  SAY @3024
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @3025
  IF ~~ THEN DO ~SetGlobal("RA#KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN to_pocket_plane
  SAY @3026
  IF ~~ THEN DO ~SetGlobal("RA#KickedOut","GLOBAL",1)
CreateVisualEffectObject("SPDIMNDR",Myself)
Wait(2)
MoveBetweenAreas("AR4500",[%ra_pocket_x%.%ra_pocket_y%],0)~ EXIT
END

// --- Rejoining ---------------------------------------------------------------
IF ~!Global("RA#Summoned","GLOBAL",1)
Global("RA#KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @3030
  IF ~~ THEN REPLY @3031 DO ~SetGlobal("RA#KickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @3032 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @3033
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue in ToB: no talks in version 1; its only state cannot be
// entered (a D file cannot be created without a state).
// ---------------------------------------------------------------------------
BEGIN ~RA#R25J~

IF ~False()~ THEN BEGIN never
  SAY @3040
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// ToB banter file: created for the table row; the banters come later.
// ---------------------------------------------------------------------------
BEGIN ~RA#R25B~

IF ~False()~ THEN BEGIN never
  SAY @3040
  IF ~~ THEN EXIT
END
