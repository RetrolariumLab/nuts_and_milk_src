; Landing contact sprite, timer and normal-round goal; $CAF0-$CD33
; Goal banner rows are six tiles plus zero; a completed banner adds the middle pair
; Round timer decreases after 101 normal or 11 bonus updates, unless inhibited
; $60/$68/$70 enemy states are forced into the round-clear pose

ClearLandingContactSprite:
    LDA #$F8
    STA a:$071C
    STA a:$071D
    STA a:$071E
    STA a:$071F
    LDA #$00
    STA LandingContactActive
    STA LandingContactCountdown
    RTS

ShowLandingContactSprite:
    LDA PlayerHorizontalSpeed
    BEQ Loc_B00_CB5D
    LDA a:$0720
    AND #$0F
    BNE Loc_B00_CB5D
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    CMP #$01
    BEQ Loc_B00_CB21
    CMP #$02
    BNE Loc_B00_CB5D

Loc_B00_CB21:
    LDA a:$0721
    CMP #$80
    BCC Loc_B00_CB5D
    AND #$08
    BEQ Loc_B00_CB37
    LDA a:$0723
    CLC
    ADC #$0E
    LDX #$7E
    JMP Loc_B00_CB3F

Loc_B00_CB37:
    LDA a:$0723
    SEC
    SBC #$06
    LDX #$6E

Loc_B00_CB3F:
    STA a:$071F
    LDA a:$0720
    AND #$F0
    CLC
    ADC #$08
    STA a:$071C
    STX a:$071D
    LDA #$00
    STA a:$071E
    LDA #$01
    STA LandingContactActive
    LDA #$05
    STA LandingContactCountdown

Loc_B00_CB5D:
    RTS

UpdateLandingContactSprite:
    LDA LandingContactActive
    BEQ Loc_B00_CB69
    DEC LandingContactCountdown
    BNE Loc_B00_CB69
    JSR ClearLandingContactSprite

Loc_B00_CB69:
    RTS

UpdateRoundTimer:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_CB6F
    RTS

Loc_B00_CB6F:
    LDA RoundComplete
    BNE Loc_B00_CBA0
    LDA PlayerDeathState
    BNE Loc_B00_CBA0
    LDA BonusModeStep
    BEQ Loc_B00_CB84
    LDX RoundTimerPhase
    CPX #$0A
    BNE Loc_B00_CB8C
    JMP Loc_B00_CB8A

Loc_B00_CB84:
    LDX RoundTimerPhase
    CPX #$64
    BNE Loc_B00_CB8C

Loc_B00_CB8A:
    LDX #$FF

Loc_B00_CB8C:
    INX
    STX RoundTimerPhase
    CPX #$00
    BNE Loc_B00_CBA0
    DEC RoundTimerUnits
    LDA RoundTimerUnits
    BEQ Loc_B00_CBA1
    CMP #$0A
    BCS Loc_B00_CBA0
    JSR PlayTimerWarningEffect

Loc_B00_CBA0:
    RTS

Loc_B00_CBA1:
    JSR PublishHudValues
    JMP BeginPlayerHitFall

ResetRoundGoal:
    LDA #$70
    JSR HideMetasprite
    LDA #$80
    JSR HideMetasprite
    LDX #$A8
    LDY #$04
    JSR ClearZeroPageRange

Loc_B00_CBB8:
    RTS

UpdateNormalRoundGoal:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_CBBE
    RTS

Loc_B00_CBBE:
    LDA BonusModeStep
    BEQ Loc_B00_CBC3

Loc_B00_CBC2:
    RTS

Loc_B00_CBC3:
    LDA RoundComplete
    BNE Loc_B00_CBC2
    LDA PlayerDeathState
    BNE Loc_B00_CBC2
    LDA CollectedFruitCount
    CMP StageFruitCount
    BNE Loc_B00_CBB8
    JSR ShowPartialGoalBanner
    LDX #$30
    LDY #$30
    JSR DrawGoalMetasprite
    INC GoalIndicatorPhase
    LDA GoalIndicatorPhase
    AND #$3F
    CMP #$20
    BCC Loc_B00_CBEF
    LDX #$48
    LDY #$20
    JSR DrawGoalIndicator
    JMP Loc_B00_CBF4

Loc_B00_CBEF:
    LDA #$70
    JSR HideMetasprite

Loc_B00_CBF4:
    LDA a:$0723
    SEC
    SBC a:$0783
    JSR AbsoluteByteMagnitude
    TAX
    LDA a:$0720
    SEC
    SBC a:$0780
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0E
    BCS Loc_B00_CC41
    CPY #$0E
    BCS Loc_B00_CC41
    LDA #$70
    JSR HideMetasprite
    LDX #$3C
    LDY #$30
    JSR SetPlayerOamPosition
    LDA #$86
    JSR SetPlayerOamTiles
    LDX #$34
    LDY #$34
    JSR DrawSingleRewardSprite
    LDX #$24
    LDY #$30
    JSR DrawGoalMetasprite
    JSR ClearGoalBanner
    JSR ClearLandingContactSprite
    JSR PoseEnemiesForRoundClear
    LDA #$01
    STA RoundComplete
    JSR PlayRoundClearTheme

Loc_B00_CC41:
    RTS

PoseEnemiesForRoundClear:
    LDA $60
    CMP #$02
    BEQ Loc_B00_CC54
    LDA #$02
    STA $67
    LDA #$0B
    STA $61
    LDA #$14
    STA $65

Loc_B00_CC54:
    LDA $68
    CMP #$02
    BEQ Loc_B00_CC66
    LDA #$02
    STA $6F
    LDA #$0B
    STA $69
    LDA #$14
    STA $6D

Loc_B00_CC66:
    LDA $70
    CMP #$02
    BEQ Loc_B00_CC78
    LDA #$02
    STA $77
    LDA #$0B
    STA $71
    LDA #$14
    STA $75

Loc_B00_CC78:
    RTS

ShowPartialGoalBanner:
    LDA GoalState
    BEQ Loc_B00_CC7E
    RTS

Loc_B00_CC7E:
    LDA #$01
    STA GoalState
    JSR PublishAndWaitNmi
    LDA #$C4
    STA $02
    LDA #$20
    STA $03
    LDA #<GoalBannerRows
    STA $00
    LDA #>GoalBannerRows
    STA $01
    JSR QueuePpuString
    LDA #$E4
    STA $02
    LDA #$20
    STA $03
    LDA #<(GoalBannerRows+7)
    STA $00
    LDA #>(GoalBannerRows+7)
    STA $01
    JSR QueuePpuString
    JSR PublishAndWaitNmi
    RTS

ShowCompletedGoalBanner:
    JSR PublishAndWaitNmi
    LDA #$C4
    STA $02
    LDA #$20
    STA $03
    LDA #<(GoalBannerRows+14)
    STA $00
    LDA #>(GoalBannerRows+14)
    STA $01
    JSR QueuePpuString
    LDA #$E4
    STA $02
    LDA #$20
    STA $03
    LDA #<(GoalBannerRows+21)
    STA $00
    LDA #>(GoalBannerRows+21)
    STA $01
    JSR QueuePpuString
    JSR PublishAndWaitNmi
    RTS
GoalBannerRows:
    .incbin "../../assets/generated/goal-banner-rows.bin"

ClearGoalBanner:
    JSR PublishAndWaitNmi
    LDA #$C4
    STA $02
    LDA #$20
    STA $03
    JSR QueueBlankBannerRow
    LDA #$E4
    STA $02
    LDA #$20
    STA $03
    JSR QueueBlankBannerRow
    JSR PublishAndWaitNmi
    RTS

QueueBlankBannerRow:
    LDA #<BlankBannerRow
    STA $00
    LDA #>BlankBannerRow
    STA $01
    JSR QueuePpuString
    RTS

PublishAndWaitNmi:
    JSR PublishPpuQueue
    LDA #$01
    STA NmiFramePending

WaitPublishedNmi:
    LDA NmiFramePending
    BNE WaitPublishedNmi
    RTS
BlankBannerRow:
    .incbin "../../assets/generated/blank-banner-row.bin"
