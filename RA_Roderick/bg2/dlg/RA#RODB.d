// Roderick Ashford in Shadows of Amn - banter file (INTERDIA.2DA). Created
// here so the table row is valid; the banters with Elara (elara.d) and Isolde
// are appended to it with CHAIN. The first state can never be entered.

BEGIN ~RA#RODB~

IF ~False()~ THEN BEGIN never
  SAY @2150
  IF ~~ THEN EXIT
END
