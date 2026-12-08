// Roderick's banters with Isolde Ashveil in Shadows of Amn (the IS_Isolde mod, its
// SoA component). Text: bg2_isolde.tra (@4300-@4599). Compiled only if
// IS#I2B.DLG exists (lib/bg2.tpa), with EVALUATE_BUFFER, after RA#RODB.d has
// created RA#RODB.
//
// Twelve banters in a fixed order (design spec 5.7, "Arc with Isolde"). Who
// opens alternates: Roderick's openings live in his banter file RA#RODB,
// Isolde's are appended to her SoA banter file IS#I2B, so each fires when the
// engine picks the one who speaks first. Her script name is %ra_isolde_dv%.
//
//   RA#BIsolde       banters played, 0-12
//   RA#BIsoldeTimer  real-time delay between them (%ra_banter_delay% s), restarted
//                    by every opening line (macro ra_bisolde_next, lib/bg2.tpa)
//
// A banter plays only when both are in the party, valid for party dialogue,
// awake, not in combat and with no enemy in sight (macro ra_bisolde_when). This
// is a banter track of its own. Nothing here writes an IS# global:
// IS#I2RomActive is only read (1 = active). Isolde's rivalry globals are not
// read at all.
//
//  1 Roderick  "beautiful eyes"; "most were more subtle"
//  2 Isolde    his "to die for" stew; dry, morbid wordplay she wins
//  3 Roderick  the graveyard-plot declaration; refused for good, the flirt ends
//  4 Isolde    she notices he jokes when something comes near (quiet)
//  5 Isolde    cards: she is far the better player
//  6 Roderick  he wins one hand
//  7 Isolde    Tymora and Jergal (half serious)
//  8 Roderick  the stone on his grave; her epitaph is better
//  9 Isolde    what he carries: a partial answer (serious)
// 10 Roderick  rain, good beds, poor inns: they agree
// 11 Isolde    warmth under her reserve (quiet)
// 12 Roderick  the player: a variant for IS#I2RomActive 1 and one for any other
//              value. Waits until that romance is active or Chapter 4.

// --- 1 (Roderick opens): beautiful eyes and a verdict ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",0)~ THEN ~RA#RODB~ ra_isolde1
  @4300 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4301
  == ~RA#RODB~ @4302
  == ~IS#I2B~ @4303
  == ~RA#RODB~ @4304
  == ~IS#I2B~ @4305
EXIT

// --- 2 (Isolde opens): "to die for": wordplay she wins ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",1)~ THEN ~IS#I2B~ ra_isolde2
  @4320 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4321
  == ~IS#I2B~ @4322
  == ~RA#RODB~ @4323
  == ~IS#I2B~ @4324
  == ~RA#RODB~ @4325
  == ~IS#I2B~ @4326
EXIT

// --- 3 (Roderick opens): a graveyard plot; refused unmistakably, the flirt ends ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",2)~ THEN ~RA#RODB~ ra_isolde3
  @4340 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4341
  == ~RA#RODB~ @4342
  == ~IS#I2B~ @4343
  == ~RA#RODB~ @4344
  == ~IS#I2B~ @4345
  == ~RA#RODB~ @4346
  == ~IS#I2B~ @4347
EXIT

// --- 4 (Isolde opens): she notices he jokes to dodge something (quiet) ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",3)~ THEN ~IS#I2B~ ra_isolde4
  @4360 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4361
  == ~IS#I2B~ @4362
  == ~RA#RODB~ @4363
  == ~IS#I2B~ @4364
  == ~RA#RODB~ @4365
EXIT

// --- 5 (Isolde opens): cards: she is far the better player ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",4)~ THEN ~IS#I2B~ ra_isolde5
  @4380 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4381
  == ~IS#I2B~ @4382
  == ~RA#RODB~ @4383
  == ~IS#I2B~ @4384
  == ~RA#RODB~ @4385
  == ~IS#I2B~ @4386
  == ~RA#RODB~ @4387
  == ~IS#I2B~ @4388
EXIT

// --- 6 (Roderick opens): he wins one hand, to her quiet amusement ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",5)~ THEN ~RA#RODB~ ra_isolde6
  @4400 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4401
  == ~RA#RODB~ @4402
  == ~IS#I2B~ @4403
  == ~RA#RODB~ @4404
  == ~IS#I2B~ @4405
EXIT

// --- 7 (Isolde opens): Tymora and Jergal: luck against certainty ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",6)~ THEN ~IS#I2B~ ra_isolde7
  @4420 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4421
  == ~IS#I2B~ @4422
  == ~RA#RODB~ @4423
  == ~IS#I2B~ @4424
  == ~RA#RODB~ @4425
  == ~IS#I2B~ @4426
EXIT

// --- 8 (Roderick opens): what to write on his stone; hers is better ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",7)~ THEN ~RA#RODB~ ra_isolde8
  @4440 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4441
  == ~RA#RODB~ @4442
  == ~IS#I2B~ @4443
  == ~RA#RODB~ @4444
  == ~IS#I2B~ @4445
EXIT

// --- 9 (Isolde opens): she asks what he carries; a partial answer (serious) ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",8)~ THEN ~IS#I2B~ ra_isolde9
  @4460 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4461
  == ~IS#I2B~ @4462
  == ~RA#RODB~ @4463
  == ~IS#I2B~ @4464
  == ~RA#RODB~ @4465
  == ~IS#I2B~ @4466
EXIT

// --- 10 (Roderick opens): rain, good beds and poor inns: they agree ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",9)~ THEN ~RA#RODB~ ra_isolde10
  @4480 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4481
  == ~RA#RODB~ @4482
  == ~IS#I2B~ @4483
  == ~RA#RODB~ @4484
  == ~IS#I2B~ @4485
  == ~RA#RODB~ @4486
  == ~IS#I2B~ @4487
EXIT

// --- 11 (Isolde opens): warmth under her reserve (quiet) ---
CHAIN IF ~%ra_bisolde_when%
Global("RA#BIsolde","GLOBAL",10)~ THEN ~IS#I2B~ ra_isolde11
  @4500 DO ~%ra_bisolde_next%~
  == ~RA#RODB~ @4501
  == ~IS#I2B~ @4502
  == ~RA#RODB~ @4503
  == ~IS#I2B~ @4504
  == ~RA#RODB~ @4505
  == ~IS#I2B~ @4506
EXIT

// --- 12 (Roderick opens): the player ----------------------------------------------
// Waits until her romance with the player is active or Chapter 4 is reached, so
// a player who never romances her still gets it. Variant 1: IS#I2RomActive is 1.
// Variant 2: any other value (not started, ended, dormant): nothing assumed.
CHAIN IF ~%ra_bisolde_when%
OR(2)
  Global("IS#I2RomActive","GLOBAL",1)
  GlobalGT("CHAPTER","GLOBAL",%ra_ch_3%)
Global("RA#BIsolde","GLOBAL",11)~ THEN ~RA#RODB~ ra_isolde12
  @4520 DO ~%ra_bisolde_next%~
  == ~IS#I2B~ @4521
  == ~RA#RODB~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4522
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4523
  == ~RA#RODB~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4524
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4525
  == ~RA#RODB~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4526
  == ~IS#I2B~ IF ~Global("IS#I2RomActive","GLOBAL",1)~ THEN @4527
  == ~RA#RODB~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4531
  == ~IS#I2B~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4532
  == ~RA#RODB~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4533
  == ~IS#I2B~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4534
  == ~RA#RODB~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4535
  == ~IS#I2B~ IF ~!Global("IS#I2RomActive","GLOBAL",1)~ THEN @4536
EXIT
