// Roderick Ashford in Shadows of Amn - joined dialogue (PDIALOG.2DA
// JOIN_DIALOG_FILE). Version 1 has no talks: leaving the party is the post
// dialogue (RA#RODP). The file exists because the table and later versions
// need it; its only state can never be entered, because a D file cannot be
// created without one and an empty joined dialogue must stay empty.

BEGIN ~RA#RODJ~

IF ~False()~ THEN BEGIN never
  SAY @2150
  IF ~~ THEN EXIT
END
