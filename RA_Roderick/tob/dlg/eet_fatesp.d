// EET only, used by lib/eet.tpa instead of tob/dlg/fatesp.d. The Fate Spirit
// (FATESP.DLG) in the pocket plane: his name in the list of state 6, as EET's
// own entries are made, with RA#Summoned only:
//   - alive, not in the party and not already in the pocket plane, never asked
//     for: RA#Summoned 1 and state 8 ("As you wish"); AR4500 then moves the
//     Roderick who exists, wherever he waits, or creates RA#RODT if he was
//     never created (tob/baf/eet_ar4500.baf). He is offered whether or not he
//     was ever created, as on BG2:EE;
//   - dead: state 10, the vanilla answer that the one sought is dead. Nothing
//     is set, as nothing can change;
//   - dismissed in ToB and waiting (RA#Summoned 2, RA#KickedOut 1): moved at
//     once to his point in the pocket plane (lib/config.tpa ra_plane_x, ra_plane_y;
//     the vanilla point is Elara's on EET).
// RA#Summoned keeps its meanings (0 never, 1 asked, 2 met in ToB or in a ToB
// party), which RA#R25P and RA#ROD25 rely on.
EXTEND_BOTTOM ~FATESP~ 6
  IF ~Global("RA#Summoned","GLOBAL",0)
Dead("RA#ROD")~ THEN REPLY @3050 GOTO 10
  IF ~!Dead("RA#ROD")
!InMyArea("RA#ROD")
!InParty("RA#ROD")
Global("RA#Summoned","GLOBAL",0)~ THEN REPLY @3050 DO ~SetGlobal("RA#Summoned","GLOBAL",1)~ GOTO 8

  IF ~Global("RA#Summoned","GLOBAL",2)
Global("RA#KickedOut","GLOBAL",1)
!Dead("RA#ROD")
!InMyArea("RA#ROD")
!InParty("RA#ROD")~ THEN REPLY @3051 DO ~MoveGlobal("AR4500","RA#ROD",[%ra_plane_x%.%ra_plane_y%])~ GOTO 8
END
