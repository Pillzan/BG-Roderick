// Roderick's banters with Elara Dawnshield in Shadows of Amn (the ED_Elara mod,
// its SoA component). Text: bg2_elara.tra (@4000-@4299). Compiled only if
// ED#E2B.DLG exists (lib/bg2.tpa), with EVALUATE_BUFFER, after RA#RODB.d has
// created RA#RODB.
//
// Twelve banters in a fixed order (design spec 5.7, "Arc with Elara"). Who
// opens alternates: Roderick's openings live in his banter file RA#RODB,
// Elara's are appended to her SoA banter file ED#E2B, so each fires when the
// engine picks the one who speaks first. Her script name is %ra_elara_dv%.
//
//   RA#BElara       banters played, 0-12
//   RA#BElaraTimer  real-time delay between them (%ra_banter_delay% s), restarted
//                   by every opening line (macro ra_belara_next, lib/bg2.tpa)
//
// A banter plays only when both are in the party, valid for party dialogue,
// awake, not in combat and with no enemy in sight (macro ra_belara_when). This
// is a banter track of its own. Nothing here writes an ED# global:
// ED#E2Quest (3 = she fell at her hearing) and ED#E2RomActive are only read.
//
//  1 Roderick  supper and a humble admirer; a polite refusal
//  2 Elara     "the Sergeant"; she gives as good as she gets
//  3 Roderick  the mock-heroic declaration; refused for good, the flirt ends
//  4 Elara     law and justice, the widow's coins (serious)
//  5 Elara     cards: reform against cheating lessons
//  6 Elara     the old flirt as a running joke; she brings it up
//  7 Roderick  an unlawful command (serious)
//  8 Elara     his singing; she asks Torm for patience
//  9 Roderick  his father's shop, her father's forge (quiet)
// 10 Elara     the dog that follows the party
// 11 Roderick  plain respect, both ways (serious)
// 12 Roderick  the player: a variant for ED#E2RomActive 1 and one for any other
//              value. Waits until that romance is active or Chapter 4.

// --- 1 (Roderick opens): supper ---------------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",0)~ THEN ~RA#RODB~ ra_elara1
  @4000 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4001
  == ~RA#RODB~ @4002
  == ~ED#E2B~ @4003
  == ~RA#RODB~ @4004
  == ~ED#E2B~ @4005
EXIT

// --- 2 (Elara opens): the Sergeant -------------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",1)~ THEN ~ED#E2B~ ra_elara2
  @4020 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4021
  == ~ED#E2B~ @4022
  == ~RA#RODB~ @4023
  == ~ED#E2B~ @4024
  == ~RA#RODB~ @4025
  == ~ED#E2B~ @4026
  == ~RA#RODB~ @4027
EXIT

// --- 3 (Roderick opens): the declaration; the flirt ends here ----------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",2)~ THEN ~RA#RODB~ ra_elara3
  @4040 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4041
  == ~RA#RODB~ @4042
  == ~ED#E2B~ @4043
  == ~RA#RODB~ @4044
  == ~ED#E2B~ @4045
  == ~RA#RODB~ @4046
EXIT

// --- 4 (Elara opens): the widow's coins --------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",3)~ THEN ~ED#E2B~ ra_elara4
  @4060 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4061
  == ~ED#E2B~ @4062
  == ~RA#RODB~ @4063
  == ~ED#E2B~ @4064
  == ~RA#RODB~ @4065
  == ~ED#E2B~ @4066
EXIT

// --- 5 (Elara opens): the marked deck ----------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",4)~ THEN ~ED#E2B~ ra_elara5
  @4080 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4081
  == ~ED#E2B~ @4082
  == ~RA#RODB~ @4083
  == ~ED#E2B~ @4084
  == ~RA#RODB~ @4085
  == ~ED#E2B~ @4086
  == ~RA#RODB~ @4087
  == ~ED#E2B~ @4088
EXIT

// --- 6 (Elara opens): the humble admirer, returned ---------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",5)~ THEN ~ED#E2B~ ra_elara6
  @4100 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4101
  == ~ED#E2B~ @4102
  == ~RA#RODB~ @4103
  == ~ED#E2B~ @4104
  == ~RA#RODB~ @4105
EXIT

// --- 7 (Roderick opens): an unlawful command ---------------------------------------
// ED#E2Quest 3 = she fell at her hearing: she has paid that price already.
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",6)~ THEN ~RA#RODB~ ra_elara7
  @4120 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4121
  == ~RA#RODB~ @4122
  == ~ED#E2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @4123
  == ~ED#E2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @4124
  == ~RA#RODB~ @4125
  == ~ED#E2B~ @4126
EXIT

// --- 8 (Elara opens): Torm, grant me patience --------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",7)~ THEN ~ED#E2B~ ra_elara8
  @4140 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4141
  == ~ED#E2B~ @4142
  == ~RA#RODB~ @4143
  == ~ED#E2B~ @4144
  == ~RA#RODB~ @4145
  == ~ED#E2B~ @4146
  == ~RA#RODB~ @4147
  == ~ED#E2B~ @4148
EXIT

// --- 9 (Roderick opens): forges and locks ------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",8)~ THEN ~RA#RODB~ ra_elara9
  @4160 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4161
  == ~RA#RODB~ @4162
  == ~ED#E2B~ @4163
  == ~RA#RODB~ @4164
  == ~ED#E2B~ @4165
EXIT

// --- 10 (Elara opens): Sir Crumbs --------------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",9)~ THEN ~ED#E2B~ ra_elara10
  @4180 DO ~%ra_belara_next%~
  == ~RA#RODB~ @4181
  == ~ED#E2B~ @4182
  == ~RA#RODB~ @4183
  == ~ED#E2B~ @4184
  == ~RA#RODB~ @4185
  == ~ED#E2B~ @4186
  == ~RA#RODB~ @4187
  == ~ED#E2B~ @4188
  == ~RA#RODB~ @4189
EXIT

// --- 11 (Roderick opens): plainly said ---------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",10)~ THEN ~RA#RODB~ ra_elara11
  @4200 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4201 = @4202
  == ~RA#RODB~ @4203
  == ~ED#E2B~ @4204
  == ~RA#RODB~ @4205
EXIT

// --- 12 (Roderick opens): the player -----------------------------------------------
// Waits until her romance with the player is active or Chapter 4 is reached, so
// a player who never romances her still gets it. Variant 1: ED#E2RomActive is 1.
// Variant 2: any other value (not started, ended, withdrawn): nothing assumed.
CHAIN IF ~%ra_belara_when%
OR(2)
  Global("ED#E2RomActive","GLOBAL",1)
  GlobalGT("CHAPTER","GLOBAL",%ra_ch_3%)
Global("RA#BElara","GLOBAL",11)~ THEN ~RA#RODB~ ra_elara12
  @4220 DO ~%ra_belara_next%~
  == ~ED#E2B~ @4221
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @4222
  == ~ED#E2B~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @4223
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @4224
  == ~ED#E2B~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @4225
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @4226
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4231
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4232
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4233
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4234
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4235
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @4236
EXIT
