// The Fate Spirit (FATESP.DLG) in the pocket plane: one more name in the list
// of state 6, which leads to the vanilla state 8 ("As you wish."). AR4500.BCS
// then creates him (tob/baf/ar4500.baf), and his ToB override script starts
// his greeting (RA#R25P). Offered only while he is alive, not in the pocket
// plane, not in the party and never asked for (RA#Summoned 0; the ToB script
// sets it to 2 once he is in a ToB party, so no second copy is ever made).
EXTEND_BOTTOM ~FATESP~ 6
  IF ~!Dead("RA#ROD")
!InMyArea("RA#ROD")
!InParty("RA#ROD")
Global("RA#Summoned","GLOBAL",0)~ THEN REPLY @3050 DO ~SetGlobal("RA#Summoned","GLOBAL",1)~ GOTO 8

  // A Roderick dismissed in ToB and left waiting somewhere (RA#Summoned is
  // already 2, so the reply above is hidden) is moved to the pocket plane, the
  // vanilla summoning point, where he can be taken back. Not once RA#RODT
  // exists (RA#SpawnPlane 1): a copy dismissed in SoA could still exist, and
  // the engine might move the wrong one.
  IF ~Global("RA#Summoned","GLOBAL",2)
Global("RA#KickedOut","GLOBAL",1)
Global("RA#SpawnPlane","GLOBAL",0)
!Dead("RA#ROD")
!InMyArea("RA#ROD")
!InParty("RA#ROD")~ THEN REPLY @3051 DO ~MoveGlobal("AR4500","RA#ROD",[1999.1218])~ GOTO 8
END
