// Roderick's banters with Elara Dawnshield in Shadows of Amn (the ED_Elara mod,
// its SoA component). Text: bg2_elara.tra (@3000-@3299). Compiled only if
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
  @3000 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3001
  == ~RA#RODB~ @3002
  == ~ED#E2B~ @3003
  == ~RA#RODB~ @3004
  == ~ED#E2B~ @3005
EXIT

// --- 2 (Elara opens): the Sergeant -------------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",1)~ THEN ~ED#E2B~ ra_elara2
  @3020 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3021
  == ~ED#E2B~ @3022
  == ~RA#RODB~ @3023
  == ~ED#E2B~ @3024
  == ~RA#RODB~ @3025
  == ~ED#E2B~ @3026
  == ~RA#RODB~ @3027
EXIT

// --- 3 (Roderick opens): the declaration; the flirt ends here ----------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",2)~ THEN ~RA#RODB~ ra_elara3
  @3040 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3041
  == ~RA#RODB~ @3042
  == ~ED#E2B~ @3043
  == ~RA#RODB~ @3044
  == ~ED#E2B~ @3045
  == ~RA#RODB~ @3046
EXIT

// --- 4 (Elara opens): the widow's coins --------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",3)~ THEN ~ED#E2B~ ra_elara4
  @3060 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3061
  == ~ED#E2B~ @3062
  == ~RA#RODB~ @3063
  == ~ED#E2B~ @3064
  == ~RA#RODB~ @3065
  == ~ED#E2B~ @3066
EXIT

// --- 5 (Elara opens): the marked deck ----------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",4)~ THEN ~ED#E2B~ ra_elara5
  @3080 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3081
  == ~ED#E2B~ @3082
  == ~RA#RODB~ @3083
  == ~ED#E2B~ @3084
  == ~RA#RODB~ @3085
  == ~ED#E2B~ @3086
  == ~RA#RODB~ @3087
  == ~ED#E2B~ @3088
EXIT

// --- 6 (Elara opens): the humble admirer, returned ---------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",5)~ THEN ~ED#E2B~ ra_elara6
  @3100 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3101
  == ~ED#E2B~ @3102
  == ~RA#RODB~ @3103
  == ~ED#E2B~ @3104
  == ~RA#RODB~ @3105
EXIT

// --- 7 (Roderick opens): an unlawful command ---------------------------------------
// ED#E2Quest 3 = she fell at her hearing: she has paid that price already.
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",6)~ THEN ~RA#RODB~ ra_elara7
  @3120 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3121
  == ~RA#RODB~ @3122
  == ~ED#E2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @3123
  == ~ED#E2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @3124
  == ~RA#RODB~ @3125
  == ~ED#E2B~ @3126
EXIT

// --- 8 (Elara opens): Torm, grant me patience --------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",7)~ THEN ~ED#E2B~ ra_elara8
  @3140 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3141
  == ~ED#E2B~ @3142
  == ~RA#RODB~ @3143
  == ~ED#E2B~ @3144
  == ~RA#RODB~ @3145
  == ~ED#E2B~ @3146
  == ~RA#RODB~ @3147
  == ~ED#E2B~ @3148
EXIT

// --- 9 (Roderick opens): forges and locks ------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",8)~ THEN ~RA#RODB~ ra_elara9
  @3160 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3161
  == ~RA#RODB~ @3162
  == ~ED#E2B~ @3163
  == ~RA#RODB~ @3164
  == ~ED#E2B~ @3165
EXIT

// --- 10 (Elara opens): Sir Crumbs --------------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",9)~ THEN ~ED#E2B~ ra_elara10
  @3180 DO ~%ra_belara_next%~
  == ~RA#RODB~ @3181
  == ~ED#E2B~ @3182
  == ~RA#RODB~ @3183
  == ~ED#E2B~ @3184
  == ~RA#RODB~ @3185
  == ~ED#E2B~ @3186
  == ~RA#RODB~ @3187
  == ~ED#E2B~ @3188
  == ~RA#RODB~ @3189
EXIT

// --- 11 (Roderick opens): plainly said ---------------------------------------------
CHAIN IF ~%ra_belara_when%
Global("RA#BElara","GLOBAL",10)~ THEN ~RA#RODB~ ra_elara11
  @3200 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3201
  == ~RA#RODB~ @3202
  == ~ED#E2B~ @3203
  == ~RA#RODB~ @3204
  == ~ED#E2B~ @3205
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
  @3220 DO ~%ra_belara_next%~
  == ~ED#E2B~ @3221
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @3222
  == ~ED#E2B~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @3223
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @3224
  == ~ED#E2B~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @3225
  == ~RA#RODB~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @3226
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3231
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3232
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3233
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3234
  == ~RA#RODB~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3235
  == ~ED#E2B~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @3236
EXIT
