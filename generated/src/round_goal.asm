; Landing contact sprite, timer and normal-round goal; $CAF0-$CD33
; Goal banner rows are six tiles plus zero; a completed banner adds the middle pair
; Round timer decreases after 101 normal or 11 bonus updates, unless inhibited
; $60/$68/$70 enemy states are forced into the round-clear pose

ClearLandingContactSprite:
    LDA #$F8  ; $CAF0: A9 F8
    STA a:$071C  ; $CAF2: 8D 1C 07
    STA a:$071D  ; $CAF5: 8D 1D 07
    STA a:$071E  ; $CAF8: 8D 1E 07
    STA a:$071F  ; $CAFB: 8D 1F 07
    LDA #$00  ; $CAFE: A9 00
    STA LandingContactActive  ; $CB00: 85 9C
    STA $9D  ; $CB02: 85 9D
    RTS  ; $CB04: 60

ShowLandingContactSprite:
    LDA PlayerHorizontalSpeed  ; $CB05: A5 53
    BEQ Loc_B00_CB5D  ; $CB07: F0 54
    LDA a:$0720  ; $CB09: AD 20 07
    AND #$0F  ; $CB0C: 29 0F
    BNE Loc_B00_CB5D  ; $CB0E: D0 4D
    LDX a:$0723  ; $CB10: AE 23 07
    LDY a:$0720  ; $CB13: AC 20 07
    JSR ReadPlayerSupportCell  ; $CB16: 20 1D E0
    CMP #$01  ; $CB19: C9 01
    BEQ Loc_B00_CB21  ; $CB1B: F0 04
    CMP #$02  ; $CB1D: C9 02
    BNE Loc_B00_CB5D  ; $CB1F: D0 3C

Loc_B00_CB21:
    LDA a:$0721  ; $CB21: AD 21 07
    CMP #$80  ; $CB24: C9 80
    BCC Loc_B00_CB5D  ; $CB26: 90 35
    AND #$08  ; $CB28: 29 08
    BEQ Loc_B00_CB37  ; $CB2A: F0 0B
    LDA a:$0723  ; $CB2C: AD 23 07
    CLC  ; $CB2F: 18
    ADC #$0E  ; $CB30: 69 0E
    LDX #$7E  ; $CB32: A2 7E
    JMP Loc_B00_CB3F  ; $CB34: 4C 3F CB

Loc_B00_CB37:
    LDA a:$0723  ; $CB37: AD 23 07
    SEC  ; $CB3A: 38
    SBC #$06  ; $CB3B: E9 06
    LDX #$6E  ; $CB3D: A2 6E

Loc_B00_CB3F:
    STA a:$071F  ; $CB3F: 8D 1F 07
    LDA a:$0720  ; $CB42: AD 20 07
    AND #$F0  ; $CB45: 29 F0
    CLC  ; $CB47: 18
    ADC #$08  ; $CB48: 69 08
    STA a:$071C  ; $CB4A: 8D 1C 07
    STX a:$071D  ; $CB4D: 8E 1D 07
    LDA #$00  ; $CB50: A9 00
    STA a:$071E  ; $CB52: 8D 1E 07
    LDA #$01  ; $CB55: A9 01
    STA LandingContactActive  ; $CB57: 85 9C
    LDA #$05  ; $CB59: A9 05
    STA $9D  ; $CB5B: 85 9D

Loc_B00_CB5D:
    RTS  ; $CB5D: 60

UpdateLandingContactSprite:
    LDA LandingContactActive  ; $CB5E: A5 9C
    BEQ Loc_B00_CB69  ; $CB60: F0 07
    DEC $9D  ; $CB62: C6 9D
    BNE Loc_B00_CB69  ; $CB64: D0 03
    JSR ClearLandingContactSprite  ; $CB66: 20 F0 CA

Loc_B00_CB69:
    RTS  ; $CB69: 60

UpdateRoundTimer:
    LDA PlayerHalfRatePhase  ; $CB6A: A5 9A
    BEQ Loc_B00_CB6F  ; $CB6C: F0 01
    RTS  ; $CB6E: 60

Loc_B00_CB6F:
    LDA RoundComplete  ; $CB6F: A5 E5
    BNE Loc_B00_CBA0  ; $CB71: D0 2D
    LDA PlayerDeathState  ; $CB73: A5 57
    BNE Loc_B00_CBA0  ; $CB75: D0 29
    LDA BonusModeStep  ; $CB77: A5 8F
    BEQ Loc_B00_CB84  ; $CB79: F0 09
    LDX RoundTimerPhase  ; $CB7B: A6 E3
    CPX #$0A  ; $CB7D: E0 0A
    BNE Loc_B00_CB8C  ; $CB7F: D0 0B
    JMP Loc_B00_CB8A  ; $CB81: 4C 8A CB

Loc_B00_CB84:
    LDX RoundTimerPhase  ; $CB84: A6 E3
    CPX #$64  ; $CB86: E0 64
    BNE Loc_B00_CB8C  ; $CB88: D0 02

Loc_B00_CB8A:
    LDX #$FF  ; $CB8A: A2 FF

Loc_B00_CB8C:
    INX  ; $CB8C: E8
    STX RoundTimerPhase  ; $CB8D: 86 E3
    CPX #$00  ; $CB8F: E0 00
    BNE Loc_B00_CBA0  ; $CB91: D0 0D
    DEC RoundTimerUnits  ; $CB93: C6 21
    LDA RoundTimerUnits  ; $CB95: A5 21
    BEQ Loc_B00_CBA1  ; $CB97: F0 08
    CMP #$0A  ; $CB99: C9 0A
    BCS Loc_B00_CBA0  ; $CB9B: B0 03
    JSR PlayTimerWarningEffect  ; $CB9D: 20 80 F0

Loc_B00_CBA0:
    RTS  ; $CBA0: 60

Loc_B00_CBA1:
    JSR PublishHudValues  ; $CBA1: 20 70 C2
    JMP BeginPlayerHitFall  ; $CBA4: 4C 69 D6

ResetRoundGoal:
    LDA #$70  ; $CBA7: A9 70
    JSR HideMetasprite  ; $CBA9: 20 3D CD
    LDA #$80  ; $CBAC: A9 80
    JSR HideMetasprite  ; $CBAE: 20 3D CD
    LDX #$A8  ; $CBB1: A2 A8
    LDY #$04  ; $CBB3: A0 04
    JSR ClearZeroPageRange  ; $CBB5: 20 34 CD

Loc_B00_CBB8:
    RTS  ; $CBB8: 60

UpdateNormalRoundGoal:
    LDA PlayerHalfRatePhase  ; $CBB9: A5 9A
    BEQ Loc_B00_CBBE  ; $CBBB: F0 01
    RTS  ; $CBBD: 60

Loc_B00_CBBE:
    LDA BonusModeStep  ; $CBBE: A5 8F
    BEQ Loc_B00_CBC3  ; $CBC0: F0 01

Loc_B00_CBC2:
    RTS  ; $CBC2: 60

Loc_B00_CBC3:
    LDA RoundComplete  ; $CBC3: A5 E5
    BNE Loc_B00_CBC2  ; $CBC5: D0 FB
    LDA PlayerDeathState  ; $CBC7: A5 57
    BNE Loc_B00_CBC2  ; $CBC9: D0 F7
    LDA CollectedFruitCount  ; $CBCB: A5 E4
    CMP StageFruitCount  ; $CBCD: C5 2C
    BNE Loc_B00_CBB8  ; $CBCF: D0 E7
    JSR ShowPartialGoalBanner  ; $CBD1: 20 79 CC
    LDX #$30  ; $CBD4: A2 30
    LDY #$30  ; $CBD6: A0 30
    JSR DrawGoalMetasprite  ; $CBD8: 20 4D CD
    INC GoalIndicatorPhase  ; $CBDB: E6 AA
    LDA GoalIndicatorPhase  ; $CBDD: A5 AA
    AND #$3F  ; $CBDF: 29 3F
    CMP #$20  ; $CBE1: C9 20
    BCC Loc_B00_CBEF  ; $CBE3: 90 0A
    LDX #$48  ; $CBE5: A2 48
    LDY #$20  ; $CBE7: A0 20
    JSR DrawGoalIndicator  ; $CBE9: 20 68 CD
    JMP Loc_B00_CBF4  ; $CBEC: 4C F4 CB

Loc_B00_CBEF:
    LDA #$70  ; $CBEF: A9 70
    JSR HideMetasprite  ; $CBF1: 20 3D CD

Loc_B00_CBF4:
    LDA a:$0723  ; $CBF4: AD 23 07
    SEC  ; $CBF7: 38
    SBC a:$0783  ; $CBF8: ED 83 07
    JSR AbsoluteByteMagnitude  ; $CBFB: 20 A1 D2
    TAX  ; $CBFE: AA
    LDA a:$0720  ; $CBFF: AD 20 07
    SEC  ; $CC02: 38
    SBC a:$0780  ; $CC03: ED 80 07
    JSR AbsoluteByteMagnitude  ; $CC06: 20 A1 D2
    TAY  ; $CC09: A8
    CPX #$0E  ; $CC0A: E0 0E
    BCS Loc_B00_CC41  ; $CC0C: B0 33
    CPY #$0E  ; $CC0E: C0 0E
    BCS Loc_B00_CC41  ; $CC10: B0 2F
    LDA #$70  ; $CC12: A9 70
    JSR HideMetasprite  ; $CC14: 20 3D CD
    LDX #$3C  ; $CC17: A2 3C
    LDY #$30  ; $CC19: A0 30
    JSR SetPlayerOamPosition  ; $CC1B: 20 FC DF
    LDA #$86  ; $CC1E: A9 86
    JSR SetPlayerOamTiles  ; $CC20: 20 E8 DF
    LDX #$34  ; $CC23: A2 34
    LDY #$34  ; $CC25: A0 34
    JSR DrawSingleRewardSprite  ; $CC27: 20 83 CD
    LDX #$24  ; $CC2A: A2 24
    LDY #$30  ; $CC2C: A0 30
    JSR DrawGoalMetasprite  ; $CC2E: 20 4D CD
    JSR ClearGoalBanner  ; $CC31: 20 F8 CC
    JSR ClearLandingContactSprite  ; $CC34: 20 F0 CA
    JSR PoseEnemiesForRoundClear  ; $CC37: 20 42 CC
    LDA #$01  ; $CC3A: A9 01
    STA RoundComplete  ; $CC3C: 85 E5
    JSR PlayRoundClearTheme  ; $CC3E: 20 44 F1

Loc_B00_CC41:
    RTS  ; $CC41: 60

PoseEnemiesForRoundClear:
    LDA $60  ; $CC42: A5 60
    CMP #$02  ; $CC44: C9 02
    BEQ Loc_B00_CC54  ; $CC46: F0 0C
    LDA #$02  ; $CC48: A9 02
    STA $67  ; $CC4A: 85 67
    LDA #$0B  ; $CC4C: A9 0B
    STA $61  ; $CC4E: 85 61
    LDA #$14  ; $CC50: A9 14
    STA $65  ; $CC52: 85 65

Loc_B00_CC54:
    LDA $68  ; $CC54: A5 68
    CMP #$02  ; $CC56: C9 02
    BEQ Loc_B00_CC66  ; $CC58: F0 0C
    LDA #$02  ; $CC5A: A9 02
    STA $6F  ; $CC5C: 85 6F
    LDA #$0B  ; $CC5E: A9 0B
    STA $69  ; $CC60: 85 69
    LDA #$14  ; $CC62: A9 14
    STA $6D  ; $CC64: 85 6D

Loc_B00_CC66:
    LDA $70  ; $CC66: A5 70
    CMP #$02  ; $CC68: C9 02
    BEQ Loc_B00_CC78  ; $CC6A: F0 0C
    LDA #$02  ; $CC6C: A9 02
    STA $77  ; $CC6E: 85 77
    LDA #$0B  ; $CC70: A9 0B
    STA $71  ; $CC72: 85 71
    LDA #$14  ; $CC74: A9 14
    STA $75  ; $CC76: 85 75

Loc_B00_CC78:
    RTS  ; $CC78: 60

ShowPartialGoalBanner:
    LDA GoalState  ; $CC79: A5 A8
    BEQ Loc_B00_CC7E  ; $CC7B: F0 01
    RTS  ; $CC7D: 60

Loc_B00_CC7E:
    LDA #$01  ; $CC7E: A9 01
    STA GoalState  ; $CC80: 85 A8
    JSR PublishAndWaitNmi  ; $CC82: 20 21 CD
    LDA #$C4  ; $CC85: A9 C4
    STA $02  ; $CC87: 85 02
    LDA #$20  ; $CC89: A9 20
    STA $03  ; $CC8B: 85 03
    LDA #<GoalBannerRows  ; $CC8D: A9 DC
    STA $00  ; $CC8F: 85 00
    LDA #>GoalBannerRows  ; $CC91: A9 CC
    STA $01  ; $CC93: 85 01
    JSR QueuePpuString  ; $CC95: 20 D7 EB
    LDA #$E4  ; $CC98: A9 E4
    STA $02  ; $CC9A: 85 02
    LDA #$20  ; $CC9C: A9 20
    STA $03  ; $CC9E: 85 03
    LDA #<(GoalBannerRows+7)  ; $CCA0: A9 E3
    STA $00  ; $CCA2: 85 00
    LDA #>(GoalBannerRows+7)  ; $CCA4: A9 CC
    STA $01  ; $CCA6: 85 01
    JSR QueuePpuString  ; $CCA8: 20 D7 EB
    JSR PublishAndWaitNmi  ; $CCAB: 20 21 CD
    RTS  ; $CCAE: 60

ShowCompletedGoalBanner:
    JSR PublishAndWaitNmi  ; $CCAF: 20 21 CD
    LDA #$C4  ; $CCB2: A9 C4
    STA $02  ; $CCB4: 85 02
    LDA #$20  ; $CCB6: A9 20
    STA $03  ; $CCB8: 85 03
    LDA #<(GoalBannerRows+14)  ; $CCBA: A9 EA
    STA $00  ; $CCBC: 85 00
    LDA #>(GoalBannerRows+14)  ; $CCBE: A9 CC
    STA $01  ; $CCC0: 85 01
    JSR QueuePpuString  ; $CCC2: 20 D7 EB
    LDA #$E4  ; $CCC5: A9 E4
    STA $02  ; $CCC7: 85 02
    LDA #$20  ; $CCC9: A9 20
    STA $03  ; $CCCB: 85 03
    LDA #<(GoalBannerRows+21)  ; $CCCD: A9 F1
    STA $00  ; $CCCF: 85 00
    LDA #>(GoalBannerRows+21)  ; $CCD1: A9 CC
    STA $01  ; $CCD3: 85 01
    JSR QueuePpuString  ; $CCD5: 20 D7 EB
    JSR PublishAndWaitNmi  ; $CCD8: 20 21 CD
    RTS  ; $CCDB: 60
GoalBannerRows:
    .incbin "assets/goal-banner-rows.bin"

ClearGoalBanner:
    JSR PublishAndWaitNmi  ; $CCF8: 20 21 CD
    LDA #$C4  ; $CCFB: A9 C4
    STA $02  ; $CCFD: 85 02
    LDA #$20  ; $CCFF: A9 20
    STA $03  ; $CD01: 85 03
    JSR QueueBlankBannerRow  ; $CD03: 20 15 CD
    LDA #$E4  ; $CD06: A9 E4
    STA $02  ; $CD08: 85 02
    LDA #$20  ; $CD0A: A9 20
    STA $03  ; $CD0C: 85 03
    JSR QueueBlankBannerRow  ; $CD0E: 20 15 CD
    JSR PublishAndWaitNmi  ; $CD11: 20 21 CD
    RTS  ; $CD14: 60

QueueBlankBannerRow:
    LDA #<BlankBannerRow  ; $CD15: A9 2D
    STA $00  ; $CD17: 85 00
    LDA #>BlankBannerRow  ; $CD19: A9 CD
    STA $01  ; $CD1B: 85 01
    JSR QueuePpuString  ; $CD1D: 20 D7 EB
    RTS  ; $CD20: 60

PublishAndWaitNmi:
    JSR PublishPpuQueue  ; $CD21: 20 08 EC
    LDA #$01  ; $CD24: A9 01
    STA NmiFramePending  ; $CD26: 85 26

WaitPublishedNmi:
    LDA NmiFramePending  ; $CD28: A5 26
    BNE WaitPublishedNmi  ; $CD2A: D0 FC
    RTS  ; $CD2C: 60
BlankBannerRow:
    .incbin "assets/blank-banner-row.bin"
