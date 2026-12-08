// Roderick Ashford in Shadows of Amn - joined dialogue (PDIALOG.2DA
// JOIN_DIALOG_FILE). Leaving the party is the post dialogue (RA#RODP). This
// file only creates RA#RODJ, with one state that can never be entered (a D file
// cannot be created without a state, and an empty joined dialogue must stay
// empty). The talks are appended to it later: the quest's (bg2/quest/rod_quest.d,
// lib/quest.tpa) and the friendship talks (bg2/dlg/friendship.d, lib/bg2.tpa).

BEGIN ~RA#RODJ~

IF ~False()~ THEN BEGIN never
  SAY @2150
  IF ~~ THEN EXIT
END
