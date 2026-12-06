; Maintained ca65 source, bootstrapped from reviewed generic-003 facts.
; Do not regenerate over hand edits. Unannotated ranges remain explicit raw data.
; Native asset payloads are split through assets/manifest.json, never tracked here.

.setcpu "6502"

.include "src/hardware.inc"
.include "src/ram.inc"

.segment "PRG"

.include "src/boot.asm"
.assert * = $C1AB, lderror, "Native boot span changed"

.include "src/game_flow.asm"
.assert * = $C4C4, lderror, "Native game_flow.asm span changed"

.include "src/main_loop.asm"
.assert * = $C60C, lderror, "Native main_loop.asm span changed"

.include "src/controls.asm"
.assert * = $C69C, lderror, "Native controls span changed"

.include "src/score.asm"
.assert * = $C7C8, lderror, "Native score.asm span changed"

.include "src/rewards.asm"
.assert * = $C9A1, lderror, "Native rewards.asm span changed"

.include "src/helicopter.asm"
.assert * = $CAF0, lderror, "Native helicopter.asm span changed"

.include "src/round_goal.asm"
.assert * = $CD34, lderror, "Native round_goal.asm span changed"

.include "src/oam_helpers.asm"
.assert * = $CD94, lderror, "Native oam_helpers.asm span changed"

.include "src/bonus_actors.asm"
.assert * = $D03E, lderror, "Native bonus_actors.asm span changed"

.include "src/fruit.asm"
.assert * = $D191, lderror, "Native fruit.asm span changed"

.include "src/metasprite.asm"
.assert * = $D1D4, lderror, "Native metasprite.asm span changed"

.include "src/springs_motion.asm"
.assert * = $D2BC, lderror, "Native springs_motion.asm span changed"

.include "src/enemy_ai.asm"
.assert * = $D539, lderror, "Native enemy_ai.asm span changed"

.include "src/enemies.asm"
.assert * = $DA7A, lderror, "Native enemies.asm span changed"

Func_B00_DA7A:
    LDX #$50                     ; $DA7A: A2 50
    LDY #$08                     ; $DA7C: A0 08
    JSR ClearZeroPageRange            ; $DA7E: 20 34 CD
    LDA #$00                     ; $DA81: A9 00
    STA PlayerHalfRatePhase                      ; $DA83: 85 9A
    STA PlayerLongFallTicks                      ; $DA85: 85 EC
    RTS                          ; $DA87: 60
    .incbin "assets/game-over-strings.bin", $0000, $0041
Func_B00_DAC9:
    LDA PlayerHalfRatePhase                      ; $DAC9: A5 9A
    CLC                          ; $DACB: 18
    ADC #$01                     ; $DACC: 69 01
    AND #$01                     ; $DACE: 29 01
    STA PlayerHalfRatePhase                      ; $DAD0: 85 9A
    BEQ Loc_B00_DAD5             ; $DAD2: F0 01
    RTS                          ; $DAD4: 60

Loc_B00_DAD5:
    LDA #$00                     ; $DAD5: A9 00
    STA PlayerHalfRatePhase                      ; $DAD7: 85 9A
    LDA RoundComplete                      ; $DAD9: A5 E5
    BEQ Loc_B00_DADE             ; $DADB: F0 01
    RTS                          ; $DADD: 60

Loc_B00_DADE:
    LDA PlayerDeathState                      ; $DADE: A5 57
    BNE Loc_B00_DAE5             ; $DAE0: D0 03
    JMP Func_B00_DC52            ; $DAE2: 4C 52 DC

Loc_B00_DAE5:
    CMP #$02                     ; $DAE5: C9 02
    BEQ Loc_B00_DB1F             ; $DAE7: F0 36
    DEC PlayerDeathCountdown                      ; $DAE9: C6 55
    BEQ Func_B00_DB52            ; $DAEB: F0 65
    LDA PlayerDeathCountdown                      ; $DAED: A5 55
    CMP #$19                     ; $DAEF: C9 19
    BNE Loc_B00_DAF8             ; $DAF1: D0 05
    PHA                          ; $DAF3: 48
    JSR PlayLifeLostTheme            ; $DAF4: 20 82 F1
    PLA                          ; $DAF7: 68

Loc_B00_DAF8:
    LDX #$60                     ; $DAF8: A2 60
    CMP #$23                     ; $DAFA: C9 23
    BCC Loc_B00_DB0C             ; $DAFC: 90 0E
    LDX #$00                     ; $DAFE: A2 00
    CMP #$28                     ; $DB00: C9 28
    BCC Loc_B00_DB0C             ; $DB02: 90 08
    LDX #$02                     ; $DB04: A2 02
    CMP #$2D                     ; $DB06: C9 2D
    BCC Loc_B00_DB0C             ; $DB08: 90 02
    LDX #$06                     ; $DB0A: A2 06

Loc_B00_DB0C:
    TXA                          ; $DB0C: 8A
    JSR Func_B00_DFE8            ; $DB0D: 20 E8 DF
    LDA #$00                     ; $DB10: A9 00
    STA a:$0722                  ; $DB12: 8D 22 07
    STA a:$0726                  ; $DB15: 8D 26 07
    STA a:$072A                  ; $DB18: 8D 2A 07
    STA a:$072E                  ; $DB1B: 8D 2E 07
    RTS                          ; $DB1E: 60

Loc_B00_DB1F:
    LDA PlayerDeathCountdown                      ; $DB1F: A5 55
    BEQ Loc_B00_DB28             ; $DB21: F0 05
    DEC PlayerDeathCountdown                      ; $DB23: C6 55
    JMP Loc_B00_DB3C             ; $DB25: 4C 3C DB

Loc_B00_DB28:
    LDX PlayerVerticalMotionIndex                      ; $DB28: A6 51
    CPX #$12                     ; $DB2A: E0 12
    BEQ Loc_B00_DB30             ; $DB2C: F0 02
    INC PlayerVerticalMotionIndex                      ; $DB2E: E6 51

Loc_B00_DB30:
    LDA a:$0720                  ; $DB30: AD 20 07
    JSR ApplyVerticalMotionDelta            ; $DB33: 20 AB D2
    LDX a:$0723                  ; $DB36: AE 23 07
    JSR Func_B00_DFFC            ; $DB39: 20 FC DF

Loc_B00_DB3C:
    LDA #$6C                     ; $DB3C: A9 6C
    JSR Func_B00_DFE8            ; $DB3E: 20 E8 DF
    LDA a:$0720                  ; $DB41: AD 20 07
    CMP #$D8                     ; $DB44: C9 D8
    BCC Loc_B00_DB51             ; $DB46: 90 09
    LDA PlayerVerticalMotionIndex                      ; $DB48: A5 51
    CMP #$0B                     ; $DB4A: C9 0B
    BCC Loc_B00_DB51             ; $DB4C: 90 03
    JMP Loc_B00_DD2C             ; $DB4E: 4C 2C DD

Loc_B00_DB51:
    RTS                          ; $DB51: 60

Func_B00_DB52:
    LDA AttractMode                      ; $DB52: A5 A7
    BEQ Loc_B00_DB59             ; $DB54: F0 03
    JMP ReturnToTitleMenu            ; $DB56: 4C EF C1

Loc_B00_DB59:
    LDA BonusModeStep                      ; $DB59: A5 8F
    BEQ Loc_B00_DB76             ; $DB5B: F0 19
    JSR HideAllSprites            ; $DB5D: 20 AA EF
    LDA #$BC                     ; $DB60: A9 BC
    STA $00                      ; $DB62: 85 00
    LDA #$DA                     ; $DB64: A9 DA
    STA $01                      ; $DB66: 85 01
    LDA #$2A                     ; $DB68: A9 2A
    STA $02                      ; $DB6A: 85 02
    LDA #$21                     ; $DB6C: A9 21
    STA $03                      ; $DB6E: 85 03
    JSR QueuePpuString            ; $DB70: 20 D7 EB
    JMP Func_B00_DC26            ; $DB73: 4C 26 DC

Loc_B00_DB76:
    LDA TwoPlayerMode                      ; $DB76: A5 E0
    BNE Loc_B00_DBC1             ; $DB78: D0 47
    DEC PlayerOneSpareLives                      ; $DB7A: C6 BE
    BPL Loc_B00_DBBE             ; $DB7C: 10 40
    LDA #$FF                     ; $DB7E: A9 FF
    STA PlayersFinishedMask                      ; $DB80: 85 E2

Loc_B00_DB82:
    JSR HideAllSprites            ; $DB82: 20 AA EF
    LDA #$AF                     ; $DB85: A9 AF
    STA $00                      ; $DB87: 85 00
    LDA #$DA                     ; $DB89: A9 DA
    STA $01                      ; $DB8B: 85 01
    LDA #$CA                     ; $DB8D: A9 CA
    STA $02                      ; $DB8F: 85 02
    LDA #$21                     ; $DB91: A9 21
    STA $03                      ; $DB93: 85 03
    JSR QueuePpuString            ; $DB95: 20 D7 EB
    LDA #$88                     ; $DB98: A9 88
    STA $00                      ; $DB9A: 85 00
    LDA #$DA                     ; $DB9C: A9 DA
    STA $01                      ; $DB9E: 85 01
    LDA #$EA                     ; $DBA0: A9 EA
    STA $02                      ; $DBA2: 85 02
    LDA #$21                     ; $DBA4: A9 21
    STA $03                      ; $DBA6: 85 03
    JSR QueuePpuString            ; $DBA8: 20 D7 EB
    LDA #$AF                     ; $DBAB: A9 AF
    STA $00                      ; $DBAD: 85 00
    LDA #$DA                     ; $DBAF: A9 DA
    STA $01                      ; $DBB1: 85 01
    LDA #$0A                     ; $DBB3: A9 0A
    STA $02                      ; $DBB5: 85 02
    LDA #$22                     ; $DBB7: A9 22
    STA $03                      ; $DBB9: 85 03
    JSR QueuePpuString            ; $DBBB: 20 D7 EB

Loc_B00_DBBE:
    JMP Func_B00_DC26            ; $DBBE: 4C 26 DC

Loc_B00_DBC1:
    LDA ActivePlayer                      ; $DBC1: A5 E1
    BNE Loc_B00_DBE4             ; $DBC3: D0 1F
    LDA #$01                     ; $DBC5: A9 01
    STA ActivePlayer                      ; $DBC7: 85 E1
    DEC PlayerOneSpareLives                      ; $DBC9: C6 BE
    BPL Loc_B00_DBBE             ; $DBCB: 10 F1
    LDA PlayersFinishedMask                      ; $DBCD: A5 E2
    ORA #$F0                     ; $DBCF: 09 F0
    STA PlayersFinishedMask                      ; $DBD1: 85 E2
    JSR Func_B00_DC03            ; $DBD3: 20 03 DC
    LDA #$95                     ; $DBD6: A9 95
    STA $00                      ; $DBD8: 85 00
    LDA #$DA                     ; $DBDA: A9 DA
    STA $01                      ; $DBDC: 85 01
    JSR Func_B00_DC17            ; $DBDE: 20 17 DC
    JMP Loc_B00_DB82             ; $DBE1: 4C 82 DB

Loc_B00_DBE4:
    LDA #$00                     ; $DBE4: A9 00
    STA ActivePlayer                      ; $DBE6: 85 E1
    DEC PlayerTwoSpareLives                      ; $DBE8: C6 BF
    BPL Loc_B00_DBBE             ; $DBEA: 10 D2
    LDA PlayersFinishedMask                      ; $DBEC: A5 E2
    ORA #$0F                     ; $DBEE: 09 0F
    STA PlayersFinishedMask                      ; $DBF0: 85 E2
    JSR Func_B00_DC03            ; $DBF2: 20 03 DC
    LDA #$A2                     ; $DBF5: A9 A2
    STA $00                      ; $DBF7: 85 00
    LDA #$DA                     ; $DBF9: A9 DA
    STA $01                      ; $DBFB: 85 01
    JSR Func_B00_DC17            ; $DBFD: 20 17 DC
    JMP Loc_B00_DB82             ; $DC00: 4C 82 DB

Func_B00_DC03:
    LDA #$AF                     ; $DC03: A9 AF
    STA $00                      ; $DC05: 85 00
    LDA #$DA                     ; $DC07: A9 DA
    STA $01                      ; $DC09: 85 01
    LDA #$8A                     ; $DC0B: A9 8A
    STA $02                      ; $DC0D: 85 02
    LDA #$21                     ; $DC0F: A9 21
    STA $03                      ; $DC11: 85 03
    JSR QueuePpuString            ; $DC13: 20 D7 EB
    RTS                          ; $DC16: 60

Func_B00_DC17:
    LDA #$AA                     ; $DC17: A9 AA
    STA $02                      ; $DC19: 85 02
    LDA #$21                     ; $DC1B: A9 21
    STA $03                      ; $DC1D: 85 03
    JSR QueuePpuString            ; $DC1F: 20 D7 EB
    JSR PublishAndWaitNmi            ; $DC22: 20 21 CD
    RTS                          ; $DC25: 60

Func_B00_DC26:
    JSR PublishAndWaitNmi            ; $DC26: 20 21 CD
    LDA #$00                     ; $DC29: A9 00
    STA BonusModeStep                      ; $DC2B: 85 8F
    JSR PublishHudValues            ; $DC2D: 20 70 C2
    LDA #$07                     ; $DC30: A9 07
    JSR BusyDelayUnits            ; $DC32: 20 0C C6
    LDA PlayersFinishedMask                      ; $DC35: A5 E2
    BEQ Loc_B00_DC47             ; $DC37: F0 0E
    LDA #$14                     ; $DC39: A9 14
    JSR BusyDelayUnits            ; $DC3B: 20 0C C6
    LDA PlayersFinishedMask                      ; $DC3E: A5 E2
    CMP #$FF                     ; $DC40: C9 FF
    BNE Loc_B00_DC47             ; $DC42: D0 03
    JMP ReturnToTitleMenu            ; $DC44: 4C EF C1

Loc_B00_DC47:
    JSR GetCurrentBonusModeStep            ; $DC47: 20 62 C2
    BEQ Loc_B00_DC4F             ; $DC4A: F0 03
    JMP DelayRoundClearPresentation             ; $DC4C: 4C C2 C2

Loc_B00_DC4F:
    JMP RestartAfterLostLife            ; $DC4F: 4C 08 C3

Func_B00_DC52:
    LDA #$00                     ; $DC52: A9 00
    STA $48                      ; $DC54: 85 48
    LDX a:$0723                  ; $DC56: AE 23 07
    LDY a:$0720                  ; $DC59: AC 20 07
    STX $4A                      ; $DC5C: 86 4A
    STY $4B                      ; $DC5E: 84 4B
    LDA PlayerAirborne                      ; $DC60: A5 50
    BEQ Loc_B00_DC67             ; $DC62: F0 03
    JMP Loc_B00_DD05             ; $DC64: 4C 05 DD

Loc_B00_DC67:
    CPY #$D0                     ; $DC67: C0 D0
    BCC Loc_B00_DC72             ; $DC69: 90 07
    CPY #$E0                     ; $DC6B: C0 E0
    BCS Loc_B00_DC72             ; $DC6D: B0 03
    JMP Loc_B00_DD2C             ; $DC6F: 4C 2C DD

Loc_B00_DC72:
    LDA a:$0721                  ; $DC72: AD 21 07
    CMP #$80                     ; $DC75: C9 80
    BCS Loc_B00_DC95             ; $DC77: B0 1C
    LDA #$4E                     ; $DC79: A9 4E
    JSR Func_B00_DFE8            ; $DC7B: 20 E8 DF
    INC $A3                      ; $DC7E: E6 A3
    LDA $A3                      ; $DC80: A5 A3
    CMP #$14                     ; $DC82: C9 14
    BCC Loc_B00_DCF2             ; $DC84: 90 6C
    JSR ReadGameplayControls            ; $DC86: 20 20 C6
    AND #$C0                     ; $DC89: 29 C0
    BEQ Loc_B00_DCF2             ; $DC8B: F0 65
    LDA #$86                     ; $DC8D: A9 86
    JSR Func_B00_DFE8            ; $DC8F: 20 E8 DF
    JMP Loc_B00_DCF2             ; $DC92: 4C F2 DC

Loc_B00_DC95:
    JSR ReadGameplayControls            ; $DC95: 20 20 C6
    AND #$0F                     ; $DC98: 29 0F
    BEQ Loc_B00_DCF2             ; $DC9A: F0 56
    PHA                          ; $DC9C: 48
    STA PlayerDirection                      ; $DC9D: 85 52
    CMP #$03                     ; $DC9F: C9 03
    BCC Loc_B00_DCE6             ; $DCA1: 90 43
    LDA #$00                     ; $DCA3: A9 00
    STA PlayerHorizontalSpeed                      ; $DCA5: 85 53
    LDX a:$0723                  ; $DCA7: AE 23 07
    LDY a:$0720                  ; $DCAA: AC 20 07
    JSR Func_B00_E056            ; $DCAD: 20 56 E0
    CMP #$03                     ; $DCB0: C9 03
    BNE Loc_B00_DCDD             ; $DCB2: D0 29
    LDX a:$0723                  ; $DCB4: AE 23 07
    LDY a:$0720                  ; $DCB7: AC 20 07
    JSR Func_B00_E0BF            ; $DCBA: 20 BF E0
    CMP #$03                     ; $DCBD: C9 03
    BNE Loc_B00_DCCE             ; $DCBF: D0 0D
    LDX a:$0723                  ; $DCC1: AE 23 07
    LDY a:$0720                  ; $DCC4: AC 20 07
    JSR Func_B00_E0C7            ; $DCC7: 20 C7 E0
    CMP #$03                     ; $DCCA: C9 03
    BEQ Loc_B00_DCDD             ; $DCCC: F0 0F

Loc_B00_DCCE:
    LDA a:$0723                  ; $DCCE: AD 23 07
    CLC                          ; $DCD1: 18
    ADC #$08                     ; $DCD2: 69 08
    AND #$F0                     ; $DCD4: 29 F0
    TAX                          ; $DCD6: AA
    LDY a:$0720                  ; $DCD7: AC 20 07
    JSR Func_B00_DFFC            ; $DCDA: 20 FC DF

Loc_B00_DCDD:
    LDX a:$0723                  ; $DCDD: AE 23 07
    LDY a:$0720                  ; $DCE0: AC 20 07
    JMP Loc_B00_DCEE             ; $DCE3: 4C EE DC

Loc_B00_DCE6:
    LDA PlayerHorizontalSpeed                      ; $DCE6: A5 53
    CMP #$02                     ; $DCE8: C9 02
    BEQ Loc_B00_DCEE             ; $DCEA: F0 02
    INC PlayerHorizontalSpeed                      ; $DCEC: E6 53

Loc_B00_DCEE:
    PLA                          ; $DCEE: 68
    JMP Loc_B00_DD49             ; $DCEF: 4C 49 DD

Loc_B00_DCF2:
    LDA #$00                     ; $DCF2: A9 00
    STA PlayerHorizontalSpeed                      ; $DCF4: 85 53
    LDA a:$0721                  ; $DCF6: AD 21 07
    CMP #$80                     ; $DCF9: C9 80
    BCC Loc_B00_DD02             ; $DCFB: 90 05
    AND #$F8                     ; $DCFD: 29 F8
    CLC                          ; $DCFF: 18
    ADC #$06                     ; $DD00: 69 06

Loc_B00_DD02:
    JMP Loc_B00_DD96             ; $DD02: 4C 96 DD

Loc_B00_DD05:
    LDX PlayerVerticalMotionIndex                      ; $DD05: A6 51
    CPX #$12                     ; $DD07: E0 12
    BNE Loc_B00_DD19             ; $DD09: D0 0E
    INC PlayerLongFallTicks                      ; $DD0B: E6 EC
    LDA PlayerLongFallTicks                      ; $DD0D: A5 EC
    CMP #$05                     ; $DD0F: C9 05
    BNE Loc_B00_DD16             ; $DD11: D0 03
    JSR PlayLongFallEffect            ; $DD13: 20 ED EF

Loc_B00_DD16:
    JMP Loc_B00_DD1B             ; $DD16: 4C 1B DD

Loc_B00_DD19:
    INC PlayerVerticalMotionIndex                      ; $DD19: E6 51

Loc_B00_DD1B:
    LDA a:$0720                  ; $DD1B: AD 20 07
    JSR ApplyVerticalMotionDelta            ; $DD1E: 20 AB D2
    LDX a:$0723                  ; $DD21: AE 23 07
    CPY #$D0                     ; $DD24: C0 D0
    BCC Loc_B00_DD43             ; $DD26: 90 1B
    CPY #$E0                     ; $DD28: C0 E0
    BCS Loc_B00_DD43             ; $DD2A: B0 17

Loc_B00_DD2C:
    LDA #$01                     ; $DD2C: A9 01
    STA PlayerDeathState                      ; $DD2E: 85 57
    LDA #$32                     ; $DD30: A9 32
    STA PlayerDeathCountdown                      ; $DD32: 85 55
    LDX a:$0723                  ; $DD34: AE 23 07
    LDY #$D8                     ; $DD37: A0 D8
    JSR Func_B00_DFFC            ; $DD39: 20 FC DF
    LDA #$00                     ; $DD3C: A9 00
    STA Pulse1Active                      ; $DD3E: 85 34
    STA TriangleActive                      ; $DD40: 85 3C
    RTS                          ; $DD42: 60

Loc_B00_DD43:
    LDA #$01                     ; $DD43: A9 01
    STA $48                      ; $DD45: 85 48
    LDA PlayerDirection                      ; $DD47: A5 52

Loc_B00_DD49:
    STA $44                      ; $DD49: 85 44
    LDA a:$0721                  ; $DD4B: AD 21 07
    STA $45                      ; $DD4E: 85 45
    LDA PlayerDirection                      ; $DD50: A5 52
    STA $46                      ; $DD52: 85 46
    LDA #$02                     ; $DD54: A9 02
    STA $47                      ; $DD56: 85 47
    LDA PlayerAirborne                      ; $DD58: A5 50
    BEQ Loc_B00_DD60             ; $DD5A: F0 04
    LDA PlayerHorizontalSpeed                      ; $DD5C: A5 53
    STA $47                      ; $DD5E: 85 47

Loc_B00_DD60:
    JSR Func_B00_E0D6            ; $DD60: 20 D6 E0
    LDA $45                      ; $DD63: A5 45
    STA a:$0721                  ; $DD65: 8D 21 07
    LDA $46                      ; $DD68: A5 46
    STA PlayerDirection                      ; $DD6A: 85 52
    JSR Func_B00_DFFC            ; $DD6C: 20 FC DF
    LDA PlayerAirborne                      ; $DD6F: A5 50
    BEQ Loc_B00_DD81             ; $DD71: F0 0E
    LDA a:$0721                  ; $DD73: AD 21 07
    CMP #$80                     ; $DD76: C9 80
    BCC Loc_B00_DD96             ; $DD78: 90 1C
    AND #$FB                     ; $DD7A: 29 FB
    ORA #$02                     ; $DD7C: 09 02
    JMP Loc_B00_DD96             ; $DD7E: 4C 96 DD

Loc_B00_DD81:
    LDA a:$0721                  ; $DD81: AD 21 07
    CMP #$80                     ; $DD84: C9 80
    BCC Loc_B00_DD96             ; $DD86: 90 0E
    CLC                          ; $DD88: 18
    ADC #$02                     ; $DD89: 69 02
    AND #$06                     ; $DD8B: 29 06
    STA $44                      ; $DD8D: 85 44
    LDA a:$0721                  ; $DD8F: AD 21 07
    AND #$F8                     ; $DD92: 29 F8
    ORA $44                      ; $DD94: 05 44

Loc_B00_DD96:
    TAX                          ; $DD96: AA
    LDA PlayerLongFallTicks                      ; $DD97: A5 EC
    CMP #$07                     ; $DD99: C9 07
    BCC Loc_B00_DDA4             ; $DD9B: 90 07
    AND #$03                     ; $DD9D: 29 03
    TAX                          ; $DD9F: AA
    LDA a:$DDB5,X                ; $DDA0: BD B5 DD
    TAX                          ; $DDA3: AA

Loc_B00_DDA4:
    TXA                          ; $DDA4: 8A
    JSR Func_B00_DFE8            ; $DDA5: 20 E8 DF
    JSR Func_B00_DDC2            ; $DDA8: 20 C2 DD
    JSR Func_B00_DE47            ; $DDAB: 20 47 DE
    JSR Func_B00_DF56            ; $DDAE: 20 56 DF
    JSR Func_B00_DF96            ; $DDB1: 20 96 DF
    RTS                          ; $DDB4: 60
    .incbin "assets/player-pose-maps.bin", $0000, $000D
Func_B00_DDC2:
    LDA ScreenShakePhase                      ; $DDC2: A5 CC
    BNE Loc_B00_DE04             ; $DDC4: D0 3E
    LDA PlayerAirborne                      ; $DDC6: A5 50
    BNE Loc_B00_DE04             ; $DDC8: D0 3A
    LDX a:$0723                  ; $DDCA: AE 23 07
    LDY a:$0720                  ; $DDCD: AC 20 07
    JSR Func_B00_E01D            ; $DDD0: 20 1D E0
    BEQ Loc_B00_DE05             ; $DDD3: F0 30
    CMP #$03                     ; $DDD5: C9 03
    BEQ Loc_B00_DE04             ; $DDD7: F0 2B
    LDX a:$0723                  ; $DDD9: AE 23 07
    LDY a:$0720                  ; $DDDC: AC 20 07
    JSR Func_B00_E056            ; $DDDF: 20 56 E0
    CMP #$03                     ; $DDE2: C9 03
    BEQ Loc_B00_DDF8             ; $DDE4: F0 12
    LDA PlayerDirection                      ; $DDE6: A5 52
    CMP #$04                     ; $DDE8: C9 04
    BNE Loc_B00_DDF8             ; $DDEA: D0 0C
    LDX $4A                      ; $DDEC: A6 4A
    LDA a:$0720                  ; $DDEE: AD 20 07
    AND #$F8                     ; $DDF1: 29 F8
    TAY                          ; $DDF3: A8
    JSR Func_B00_DFFC            ; $DDF4: 20 FC DF
    RTS                          ; $DDF7: 60

Loc_B00_DDF8:
    LDX a:$0723                  ; $DDF8: AE 23 07
    LDA a:$0720                  ; $DDFB: AD 20 07
    AND #$F8                     ; $DDFE: 29 F8
    TAY                          ; $DE00: A8
    JSR Func_B00_DFFC            ; $DE01: 20 FC DF

Loc_B00_DE04:
    RTS                          ; $DE04: 60

Loc_B00_DE05:
    LDX a:$0723                  ; $DE05: AE 23 07
    LDY a:$0720                  ; $DE08: AC 20 07
    JSR Func_B00_E056            ; $DE0B: 20 56 E0
    CMP #$03                     ; $DE0E: C9 03
    BEQ Loc_B00_DE04             ; $DE10: F0 F2
    LDA PlayerDirection                      ; $DE12: A5 52
    CMP #$03                     ; $DE14: C9 03
    BCS Loc_B00_DE2E             ; $DE16: B0 16
    LDX a:$0723                  ; $DE18: AE 23 07
    LDY a:$0720                  ; $DE1B: AC 20 07
    JSR Func_B00_E056            ; $DE1E: 20 56 E0
    BEQ Loc_B00_DE2E             ; $DE21: F0 0B
    CMP #$03                     ; $DE23: C9 03
    BEQ Loc_B00_DE2E             ; $DE25: F0 07
    LDX $4A                      ; $DE27: A6 4A
    LDY $4B                      ; $DE29: A4 4B
    JMP Func_B00_DFFC            ; $DE2B: 4C FC DF

Loc_B00_DE2E:
    LDA PlayerHorizontalSpeed                      ; $DE2E: A5 53
    CMP #$02                     ; $DE30: C9 02
    BCS Loc_B00_DE3E             ; $DE32: B0 0A
    LDA PlayerDirection                      ; $DE34: A5 52
    CMP #$08                     ; $DE36: C9 08
    BEQ Loc_B00_DE3E             ; $DE38: F0 04
    LDA #$04                     ; $DE3A: A9 04
    STA PlayerDirection                      ; $DE3C: 85 52

Loc_B00_DE3E:
    LDA #$01                     ; $DE3E: A9 01
    STA PlayerAirborne                      ; $DE40: 85 50
    LDA #$0B                     ; $DE42: A9 0B
    STA PlayerVerticalMotionIndex                      ; $DE44: 85 51

Loc_B00_DE46:
    RTS                          ; $DE46: 60

Func_B00_DE47:
    LDA PlayerAirborne                      ; $DE47: A5 50
    BEQ Loc_B00_DE46             ; $DE49: F0 FB
    LDX a:$0723                  ; $DE4B: AE 23 07
    LDY a:$0720                  ; $DE4E: AC 20 07
    JSR Func_B00_E056            ; $DE51: 20 56 E0
    BEQ Loc_B00_DE90             ; $DE54: F0 3A
    CMP #$03                     ; $DE56: C9 03
    BEQ Loc_B00_DE85             ; $DE58: F0 2B
    LDX $4A                      ; $DE5A: A6 4A
    LDY $4B                      ; $DE5C: A4 4B
    JSR Func_B00_DFFC            ; $DE5E: 20 FC DF
    LDX a:$0723                  ; $DE61: AE 23 07
    LDY a:$0720                  ; $DE64: AC 20 07
    JSR Func_B00_E01D            ; $DE67: 20 1D E0
    BNE Loc_B00_DEAC             ; $DE6A: D0 40
    LDA a:$0721                  ; $DE6C: AD 21 07
    CMP #$80                     ; $DE6F: C9 80
    BCC Loc_B00_DE7A             ; $DE71: 90 07
    AND #$FB                     ; $DE73: 29 FB
    ORA #$02                     ; $DE75: 09 02
    JSR Func_B00_DFE8            ; $DE77: 20 E8 DF

Loc_B00_DE7A:
    LDA #$01                     ; $DE7A: A9 01
    STA PlayerAirborne                      ; $DE7C: 85 50
    LDA #$0B                     ; $DE7E: A9 0B
    STA PlayerVerticalMotionIndex                      ; $DE80: 85 51
    JMP Loc_B00_DED5             ; $DE82: 4C D5 DE

Loc_B00_DE85:
    LDX PlayerDirection                      ; $DE85: A6 52
    LDA a:$DDB9,X                ; $DE87: BD B9 DD
    JSR Func_B00_DFE8            ; $DE8A: 20 E8 DF
    JSR StopPulse2Stream            ; $DE8D: 20 E8 EF

Loc_B00_DE90:
    LDX a:$0723                  ; $DE90: AE 23 07
    LDY a:$0720                  ; $DE93: AC 20 07
    JSR Func_B00_E01D            ; $DE96: 20 1D E0
    BEQ Loc_B00_DED9             ; $DE99: F0 3E
    CMP #$07                     ; $DE9B: C9 07
    BEQ Loc_B00_DEE9             ; $DE9D: F0 4A
    CMP #$03                     ; $DE9F: C9 03
    BEQ Loc_B00_DEA6             ; $DEA1: F0 03
    JSR PlayLandingEffect            ; $DEA3: 20 28 F1

Loc_B00_DEA6:
    LDA PlayerVerticalMotionIndex                      ; $DEA6: A5 51
    CMP #$0B                     ; $DEA8: C9 0B
    BCC Loc_B00_DEBB             ; $DEAA: 90 0F

Loc_B00_DEAC:
    LDX a:$0723                  ; $DEAC: AE 23 07
    LDA a:$0720                  ; $DEAF: AD 20 07
    AND #$F8                     ; $DEB2: 29 F8
    TAY                          ; $DEB4: A8
    JSR Func_B00_DFFC            ; $DEB5: 20 FC DF
    JSR ShowLandingContactSprite            ; $DEB8: 20 05 CB

Loc_B00_DEBB:
    LDA #$00                     ; $DEBB: A9 00
    STA PlayerAirborne                      ; $DEBD: 85 50
    STA PlayerLongFallTicks                      ; $DEBF: 85 EC
    STA $A3                      ; $DEC1: 85 A3
    LDA a:$0721                  ; $DEC3: AD 21 07
    CMP #$80                     ; $DEC6: C9 80
    BCC Loc_B00_DEDE             ; $DEC8: 90 14
    JSR ReadGameplayControls            ; $DECA: 20 20 C6
    AND #$80                     ; $DECD: 29 80
    BEQ Loc_B00_DED5             ; $DECF: F0 04
    LDA $24                      ; $DED1: A5 24
    BEQ Loc_B00_DEDA             ; $DED3: F0 05

Loc_B00_DED5:
    LDA #$00                     ; $DED5: A9 00
    STA PlayerHorizontalSpeed                      ; $DED7: 85 53

Loc_B00_DED9:
    RTS                          ; $DED9: 60

Loc_B00_DEDA:
    JSR PlayJumpEffect            ; $DEDA: 20 0C F1
    RTS                          ; $DEDD: 60

Loc_B00_DEDE:
    LDA #$FF                     ; $DEDE: A9 FF
    STA ScreenShakeY                      ; $DEE0: 85 CD
    LDA #$01                     ; $DEE2: A9 01
    STA ScreenShakePhase                      ; $DEE4: 85 CC
    JMP Loc_B00_DED5             ; $DEE6: 4C D5 DE

Loc_B00_DEE9:
    LDX a:$0723                  ; $DEE9: AE 23 07
    LDA a:$0720                  ; $DEEC: AD 20 07
    AND #$F0                     ; $DEEF: 29 F0
    TAY                          ; $DEF1: A8
    JSR Func_B00_DFFC            ; $DEF2: 20 FC DF
    LDA a:$0723                  ; $DEF5: AD 23 07
    STA WorkPositionX                      ; $DEF8: 85 28
    LDA a:$0720                  ; $DEFA: AD 20 07
    STA WorkPositionY                      ; $DEFD: 85 29
    JSR TryTriggerSpring            ; $DEFF: 20 3B D2
    BNE Loc_B00_DF4C             ; $DF02: D0 48
    LDX PlayerDirection                      ; $DF04: A6 52
    JSR ReadGameplayControls            ; $DF06: 20 20 C6
    AND #$02                     ; $DF09: 29 02
    BEQ Loc_B00_DF15             ; $DF0B: F0 08
    JSR Func_B00_DF4D            ; $DF0D: 20 4D DF
    LDX #$02                     ; $DF10: A2 02
    JMP Loc_B00_DF21             ; $DF12: 4C 21 DF

Loc_B00_DF15:
    JSR ReadGameplayControls            ; $DF15: 20 20 C6
    AND #$01                     ; $DF18: 29 01
    BEQ Loc_B00_DF21             ; $DF1A: F0 05
    JSR Func_B00_DF4D            ; $DF1C: 20 4D DF
    LDX #$01                     ; $DF1F: A2 01

Loc_B00_DF21:
    STX PlayerDirection                      ; $DF21: 86 52
    LDX #$03                     ; $DF23: A2 03
    LDA a:$0721                  ; $DF25: AD 21 07
    CMP #$80                     ; $DF28: C9 80
    BCC Loc_B00_DF3D             ; $DF2A: 90 11
    JSR ReadGameplayControls            ; $DF2C: 20 20 C6
    AND #$80                     ; $DF2F: 29 80
    BEQ Loc_B00_DF3D             ; $DF31: F0 0A
    LDA $24                      ; $DF33: A5 24
    BNE Loc_B00_DF3D             ; $DF35: D0 06
    LDA #$01                     ; $DF37: A9 01
    STA $24                      ; $DF39: 85 24
    LDX #$00                     ; $DF3B: A2 00

Loc_B00_DF3D:
    STX PlayerVerticalMotionIndex                      ; $DF3D: 86 51
    LDX a:$0723                  ; $DF3F: AE 23 07
    LDA a:$0720                  ; $DF42: AD 20 07
    CLC                          ; $DF45: 18
    ADC #$04                     ; $DF46: 69 04
    TAY                          ; $DF48: A8
    JSR Func_B00_DFFC            ; $DF49: 20 FC DF

Loc_B00_DF4C:
    RTS                          ; $DF4C: 60

Func_B00_DF4D:
    LDA PlayerHorizontalSpeed                      ; $DF4D: A5 53
    BNE Loc_B00_DF55             ; $DF4F: D0 04
    LDA #$01                     ; $DF51: A9 01
    STA PlayerHorizontalSpeed                      ; $DF53: 85 53

Loc_B00_DF55:
    RTS                          ; $DF55: 60

Func_B00_DF56:
    LDA PlayerAirborne                      ; $DF56: A5 50
    BNE Loc_B00_DF95             ; $DF58: D0 3B
    LDX a:$0723                  ; $DF5A: AE 23 07
    LDY a:$0720                  ; $DF5D: AC 20 07
    JSR Func_B00_E056            ; $DF60: 20 56 E0
    BEQ Loc_B00_DF95             ; $DF63: F0 30
    CMP #$03                     ; $DF65: C9 03
    BEQ Loc_B00_DF95             ; $DF67: F0 2C
    LDX $4A                      ; $DF69: A6 4A
    LDY $4B                      ; $DF6B: A4 4B
    JSR Func_B00_DFFC            ; $DF6D: 20 FC DF
    LDX a:$0723                  ; $DF70: AE 23 07
    LDY a:$0720                  ; $DF73: AC 20 07
    JSR Func_B00_E01D            ; $DF76: 20 1D E0
    BNE Loc_B00_DF95             ; $DF79: D0 1A
    LDA a:$0721                  ; $DF7B: AD 21 07
    CMP #$80                     ; $DF7E: C9 80
    BCC Loc_B00_DF89             ; $DF80: 90 07
    AND #$FB                     ; $DF82: 29 FB
    ORA #$02                     ; $DF84: 09 02
    JSR Func_B00_DFE8            ; $DF86: 20 E8 DF

Loc_B00_DF89:
    LDA #$01                     ; $DF89: A9 01
    STA PlayerAirborne                      ; $DF8B: 85 50
    LDA #$0B                     ; $DF8D: A9 0B
    STA PlayerVerticalMotionIndex                      ; $DF8F: 85 51
    LDA #$00                     ; $DF91: A9 00
    STA PlayerHorizontalSpeed                      ; $DF93: 85 53

Loc_B00_DF95:
    RTS                          ; $DF95: 60

Func_B00_DF96:
    LDA PlayerAirborne                      ; $DF96: A5 50
    BNE Loc_B00_DFD4             ; $DF98: D0 3A
    LDA a:$0721                  ; $DF9A: AD 21 07
    CMP #$80                     ; $DF9D: C9 80
    BCC Loc_B00_DFD4             ; $DF9F: 90 33
    JSR ReadGameplayControls            ; $DFA1: 20 20 C6
    AND #$80                     ; $DFA4: 29 80
    BEQ Loc_B00_DFD4             ; $DFA6: F0 2C
    LDA $24                      ; $DFA8: A5 24
    BNE Loc_B00_DFD4             ; $DFAA: D0 28
    LDA #$01                     ; $DFAC: A9 01
    STA $24                      ; $DFAE: 85 24
    LDX a:$0723                  ; $DFB0: AE 23 07
    LDY a:$0720                  ; $DFB3: AC 20 07
    JSR Func_B00_E01D            ; $DFB6: 20 1D E0
    CMP #$01                     ; $DFB9: C9 01
    BEQ Loc_B00_DFC5             ; $DFBB: F0 08
    CMP #$02                     ; $DFBD: C9 02
    BEQ Loc_B00_DFC5             ; $DFBF: F0 04
    CMP #$07                     ; $DFC1: C9 07
    BNE Loc_B00_DFD4             ; $DFC3: D0 0F

Loc_B00_DFC5:
    LDA #$01                     ; $DFC5: A9 01
    STA PlayerAirborne                      ; $DFC7: 85 50
    LDA #$03                     ; $DFC9: A9 03
    STA PlayerVerticalMotionIndex                      ; $DFCB: 85 51
    LDA #$01                     ; $DFCD: A9 01
    STA $48                      ; $DFCF: 85 48
    JSR PlayJumpEffect            ; $DFD1: 20 0C F1

Loc_B00_DFD4:
    RTS                          ; $DFD4: 60

; Nineteen signed Y deltas, indexed as bytes by shared player/enemy motion
; The earlier structural pointer guess linked unrelated compressed level bytes
VerticalMotionDeltas:
    .incbin "assets/vertical-motion-deltas.bin"

Func_B00_DFE8:
    TAX                          ; $DFE8: AA
    STX a:$0721                  ; $DFE9: 8E 21 07
    INX                          ; $DFEC: E8
    STX a:$0725                  ; $DFED: 8E 25 07
    CLC                          ; $DFF0: 18
    ADC #$10                     ; $DFF1: 69 10
    STA a:$072D                  ; $DFF3: 8D 2D 07
    TAX                          ; $DFF6: AA
    INX                          ; $DFF7: E8
    STX a:$0729                  ; $DFF8: 8E 29 07
    RTS                          ; $DFFB: 60

Func_B00_DFFC:
    STX a:$0723                  ; $DFFC: 8E 23 07
    STX a:$072F                  ; $DFFF: 8E 2F 07
    TXA                          ; $E002: 8A
    CLC                          ; $E003: 18
    ADC #$08                     ; $E004: 69 08
    STA a:$0727                  ; $E006: 8D 27 07
    STA a:$072B                  ; $E009: 8D 2B 07
    STY a:$0720                  ; $E00C: 8C 20 07
    STY a:$0724                  ; $E00F: 8C 24 07
    TYA                          ; $E012: 98
    CLC                          ; $E013: 18
    ADC #$08                     ; $E014: 69 08
    STA a:$0728                  ; $E016: 8D 28 07
    STA a:$072C                  ; $E019: 8D 2C 07
    RTS                          ; $E01C: 60

Func_B00_E01D:
    LDA PlayerHorizontalSpeed                      ; $E01D: A5 53
    BEQ Func_B00_E042            ; $E01F: F0 21
    LDA a:$0721                  ; $E021: AD 21 07
    CMP #$80                     ; $E024: C9 80
    BCC Func_B00_E042            ; $E026: 90 1A
    LDA PlayerDirection                      ; $E028: A5 52
    CMP #$03                     ; $E02A: C9 03
    BCS Func_B00_E042            ; $E02C: B0 14
    CMP #$02                     ; $E02E: C9 02
    BNE Loc_B00_E039             ; $E030: D0 07
    TXA                          ; $E032: 8A
    CLC                          ; $E033: 18
    ADC #$0B                     ; $E034: 69 0B
    JMP Loc_B00_E03D             ; $E036: 4C 3D E0

Loc_B00_E039:
    TXA                          ; $E039: 8A
    CLC                          ; $E03A: 18
    ADC #$04                     ; $E03B: 69 04

Loc_B00_E03D:
    STA WorkPositionX                      ; $E03D: 85 28
    JMP Loc_B00_E048             ; $E03F: 4C 48 E0

Func_B00_E042:
    TXA                          ; $E042: 8A
    CLC                          ; $E043: 18
    ADC #$08                     ; $E044: 69 08
    STA WorkPositionX                      ; $E046: 85 28

Loc_B00_E048:
    TYA                          ; $E048: 98
    SEC                          ; $E049: 38
    SBC #$20                     ; $E04A: E9 20
    STA WorkPositionY                      ; $E04C: 85 29
    JSR Func_B00_E0CF            ; $E04E: 20 CF E0
    LDY #$10                     ; $E051: A0 10
    LDA ($00),Y                  ; $E053: B1 00
    RTS                          ; $E055: 60

Func_B00_E056:
    LDA PlayerHorizontalSpeed                      ; $E056: A5 53
    BEQ Func_B00_E07B            ; $E058: F0 21
    LDA a:$0721                  ; $E05A: AD 21 07
    CMP #$80                     ; $E05D: C9 80
    BCC Func_B00_E07B            ; $E05F: 90 1A
    LDA PlayerDirection                      ; $E061: A5 52
    CMP #$03                     ; $E063: C9 03
    BCS Func_B00_E07B            ; $E065: B0 14
    CMP #$02                     ; $E067: C9 02
    BNE Loc_B00_E072             ; $E069: D0 07
    TXA                          ; $E06B: 8A
    CLC                          ; $E06C: 18
    ADC #$06                     ; $E06D: 69 06
    JMP Loc_B00_E076             ; $E06F: 4C 76 E0

Loc_B00_E072:
    TXA                          ; $E072: 8A
    CLC                          ; $E073: 18
    ADC #$09                     ; $E074: 69 09

Loc_B00_E076:
    STA WorkPositionX                      ; $E076: 85 28
    JMP Loc_B00_E081             ; $E078: 4C 81 E0

Func_B00_E07B:
    TXA                          ; $E07B: 8A
    CLC                          ; $E07C: 18
    ADC #$08                     ; $E07D: 69 08
    STA WorkPositionX                      ; $E07F: 85 28

Loc_B00_E081:
    TYA                          ; $E081: 98
    SEC                          ; $E082: 38
    SBC #$18                     ; $E083: E9 18
    STA WorkPositionY                      ; $E085: 85 29
    JSR Func_B00_E0CF            ; $E087: 20 CF E0
    LDY #$00                     ; $E08A: A0 00
    LDA ($00),Y                  ; $E08C: B1 00
    RTS                          ; $E08E: 60

Func_B00_E08F:
    LDA $5B                      ; $E08F: A5 5B
    BEQ Func_B00_E07B            ; $E091: F0 E8
    LDA $5A                      ; $E093: A5 5A
    CMP #$03                     ; $E095: C9 03
    BCS Func_B00_E07B            ; $E097: B0 E2
    CMP #$02                     ; $E099: C9 02
    BNE Loc_B00_E0A4             ; $E09B: D0 07
    TXA                          ; $E09D: 8A
    CLC                          ; $E09E: 18
    ADC #$06                     ; $E09F: 69 06
    JMP Loc_B00_E076             ; $E0A1: 4C 76 E0

Loc_B00_E0A4:
    TXA                          ; $E0A4: 8A
    CLC                          ; $E0A5: 18
    ADC #$0A                     ; $E0A6: 69 0A
    JMP Loc_B00_E076             ; $E0A8: 4C 76 E0

Func_B00_E0AB:
    TXA                          ; $E0AB: 8A
    CLC                          ; $E0AC: 18
    ADC #$08                     ; $E0AD: 69 08
    STA WorkPositionX                      ; $E0AF: 85 28
    TYA                          ; $E0B1: 98
    SEC                          ; $E0B2: 38
    SBC #$28                     ; $E0B3: E9 28
    STA WorkPositionY                      ; $E0B5: 85 29
    JSR Func_B00_E0CF            ; $E0B7: 20 CF E0
    LDY #$00                     ; $E0BA: A0 00
    LDA ($00),Y                  ; $E0BC: B1 00
    RTS                          ; $E0BE: 60

Func_B00_E0BF:
    JSR Func_B00_E07B            ; $E0BF: 20 7B E0
    DEC $00                      ; $E0C2: C6 00
    LDA ($00),Y                  ; $E0C4: B1 00
    RTS                          ; $E0C6: 60

Func_B00_E0C7:
    JSR Func_B00_E07B            ; $E0C7: 20 7B E0
    INC $00                      ; $E0CA: E6 00
    LDA ($00),Y                  ; $E0CC: B1 00
    RTS                          ; $E0CE: 60

Func_B00_E0CF:
    JSR WorkPixelsToCellCoordinates            ; $E0CF: 20 DC E8
    JSR GetDesignCellPointer            ; $E0D2: 20 6D E3
    RTS                          ; $E0D5: 60

Func_B00_E0D6:
    LDA $44                      ; $E0D6: A5 44
    AND #$02                     ; $E0D8: 29 02
    BNE Loc_B00_E111             ; $E0DA: D0 35
    LDA $44                      ; $E0DC: A5 44
    AND #$01                     ; $E0DE: 29 01
    BNE Loc_B00_E123             ; $E0E0: D0 41
    LDA $48                      ; $E0E2: A5 48
    BNE Loc_B00_E0F2             ; $E0E4: D0 0C
    LDA $44                      ; $E0E6: A5 44
    AND #$04                     ; $E0E8: 29 04
    BNE Loc_B00_E102             ; $E0EA: D0 16
    LDA $44                      ; $E0EC: A5 44
    AND #$08                     ; $E0EE: 29 08
    BNE Loc_B00_E0F3             ; $E0F0: D0 01

Loc_B00_E0F2:
    RTS                          ; $E0F2: 60

Loc_B00_E0F3:
    DEY                          ; $E0F3: 88
    DEY                          ; $E0F4: 88
    LDA $45                      ; $E0F5: A5 45
    AND #$C7                     ; $E0F7: 29 C7
    ORA #$08                     ; $E0F9: 09 08
    STA $45                      ; $E0FB: 85 45
    LDA #$08                     ; $E0FD: A9 08
    STA $46                      ; $E0FF: 85 46
    RTS                          ; $E101: 60

Loc_B00_E102:
    INY                          ; $E102: C8
    INY                          ; $E103: C8
    LDA $45                      ; $E104: A5 45
    AND #$C7                     ; $E106: 29 C7
    ORA #$00                     ; $E108: 09 00
    STA $45                      ; $E10A: 85 45
    LDA #$04                     ; $E10C: A9 04
    STA $46                      ; $E10E: 85 46
    RTS                          ; $E110: 60

Loc_B00_E111:
    TXA                          ; $E111: 8A
    SEC                          ; $E112: 38
    SBC $47                      ; $E113: E5 47
    TAX                          ; $E115: AA
    LDA $45                      ; $E116: A5 45
    AND #$C7                     ; $E118: 29 C7
    ORA #$28                     ; $E11A: 09 28
    STA $45                      ; $E11C: 85 45
    LDA #$02                     ; $E11E: A9 02
    STA $46                      ; $E120: 85 46
    RTS                          ; $E122: 60

Loc_B00_E123:
    TXA                          ; $E123: 8A
    CLC                          ; $E124: 18
    ADC $47                      ; $E125: 65 47
    TAX                          ; $E127: AA
    LDA $45                      ; $E128: A5 45
    AND #$C7                     ; $E12A: 29 C7
    ORA #$20                     ; $E12C: 09 20
    STA $45                      ; $E12E: 85 45
    LDA #$01                     ; $E130: A9 01
    STA $46                      ; $E132: 85 46
    RTS                          ; $E134: 60

.include "src/design.asm"
.assert * = $E3CD, lderror, "Native design.asm span changed"

.include "src/stage_render.asm"
.assert * = $E945, lderror, "Native stage_render.asm span changed"

.include "src/ppu_coordinates.asm"
.assert * = $E975, lderror, "Native PPU coordinate span changed"

.include "src/stage_codec.asm"
.assert * = $EBD7, lderror, "Native stage codec span changed"

.include "src/ppu_queue.asm"
.assert * = $EC73, lderror, "Native ppu_queue span changed"

.include "src/title.asm"
.assert * = $EF4D, lderror, "Native title.asm span changed"

.include "src/ppu_control.asm"
.assert * = $EFE3, lderror, "Native ppu_control span changed"

.include "src/audio.asm"
.assert * = $F600, lderror, "Native audio span changed"

; Manifest-backed levels; original CPU $F600-$FFAA.
StageRecords:
    .incbin "assets/levels.bin"
    .incbin "assets/reserved-prg-tail.bin", $0000, $004E
IrqReturn:
    RTI                          ; $FFF9: 40
NmiVector:
    .addr NmiInterrupt

ResetVector:
    .addr ResetEntry

IrqVector:
    .addr IrqReturn
