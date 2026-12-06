; Bonus goal, reward presentation and four hazards; $CD94-$D03D
; Hazard state is four bytes per slot at $78; $58-$5B is a shared working copy
; Configuration: sixteen initial state bytes, four Y, CHR, attributes and X bytes
; Hazard sprites occupy OAM $30-$3F; motion alternates 40 up/down updates

UpdateBonusGoal:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_CD99
    RTS

Loc_B00_CD99:
    LDA BonusModeStep
    BNE Loc_B00_CD9E

Loc_B00_CD9D:
    RTS

Loc_B00_CD9E:
    LDA PlayerDeathState
    BNE Loc_B00_CD9D
    LDA GoalState
    BNE Loc_B00_CDAF
    LDA #$01
    STA GoalState
    LDA #$50
    STA a:$0780

Loc_B00_CDAF:
    INC BonusGoalPhase
    LDA BonusGoalPhase
    AND #$0F
    TAX
    LDA a:BonusGoalBobDeltas,X
    CLC
    ADC a:$0780
    TAY
    LDX #$70
    JSR DrawGoalMetasprite
    INC GoalIndicatorPhase
    LDA GoalIndicatorPhase
    AND #$3F
    CMP #$20
    BCC Loc_B00_CDD7
    LDX #$80
    LDY #$44
    JSR DrawGoalIndicator
    JMP Loc_B00_CDDC

Loc_B00_CDD7:
    LDA #$70
    JSR HideMetasprite

Loc_B00_CDDC:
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
    BCS Loc_B00_CE4E
    CPY #$0E
    BCS Loc_B00_CE4E
    JSR InitGameplayAudio
    LDA #$30
    JSR HideMetasprite
    LDA #$70
    JSR HideMetasprite
    LDX #$84
    LDY #$50
    JSR SetPlayerOamPosition
    LDA #$86
    JSR SetPlayerOamTiles
    LDX #$7C
    LDY #$54
    JSR DrawSingleRewardSprite
    LDX #$6C
    LDY #$50
    JSR DrawGoalMetasprite
    JSR ClearLandingContactSprite
    JSR HideAllFruitSprites
    JSR ResetHelicopter
    LDA #$02
    JSR BusyDelayUnits
    JSR DrawBonusReward
    JSR PlayCollectRewardEffect
    LDA #$03
    JSR BusyDelayUnits
    JSR DrawBonusRewardGroup
    JSR PlayRewardOrActorHitEffect
    LDA #$04
    JSR BusyDelayUnits
    JSR InitInterleavedScoreAudio
    JSR AwardExtraLife
    JMP FinishCurrentRound

Loc_B00_CE4E:
    RTS
BonusGoalBobDeltas:
    .incbin "../../assets/generated/bonus-goal-bob-deltas.bin"

DrawBonusReward:
    JSR HideSingleRewardSprite
    LDY #$40
    LDA #$48
    JSR SetMetaspriteY
    LDA #$08
    JSR SetMetaspriteTiles
    LDA #$01
    JSR SetMetaspriteAttributes
    LDA #$78
    JSR SetMetaspriteX
    RTS

HideSingleRewardSprite:
    LDA #$F8
    STA a:$0718
    STA a:$0719
    STA a:$071A
    STA a:$071B
    RTS

DrawBonusRewardGroup:
    LDY #$40
    LDX #$00

Loc_B00_CE8C:
    LDA a:BonusRewardOamFields,X
    JSR SetMetaspriteY
    LDA a:BonusRewardOamFields+4,X
    JSR SetMetaspriteTiles
    LDA a:BonusRewardOamFields+8,X
    JSR SetMetaspriteAttributes
    LDA a:BonusRewardOamFields+12,X
    JSR SetMetaspriteX
    TYA
    CLC
    ADC #$10
    TAY
    INX
    CPX #$04
    BNE Loc_B00_CE8C
    RTS
BonusRewardOamFields:
    .incbin "../../assets/generated/bonus-reward-oam.bin"

ResetBonusHazards:
    LDX #$00

Loc_B00_CEC1:
    LDA a:BonusHazardConfiguration,X
    STA $78,X
    INX
    CPX #$10
    BNE Loc_B00_CEC1
    RTS
BonusHazardConfiguration:
    .incbin "../../assets/generated/bonus-hazard-config.bin"

UpdateBonusHazards:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_CEF1
    RTS

Loc_B00_CEF1:
    LDA BonusModeStep
    BNE Loc_B00_CEF6
    RTS

Loc_B00_CEF6:
    LDA PlayerDeathState
    BNE Loc_B00_CF36
    LDA #$00
    STA $44
    LDA #$00
    STA $45
    LDA BonusModeStep
    STA $47

Loc_B00_CF06:
    LDX $44
    LDY #$00

Loc_B00_CF0A:
    LDA $78,X
    STA a:$58,Y
    INX
    INY
    CPY #$04
    BNE Loc_B00_CF0A
    JSR UpdateOneBonusHazard
    LDX $44
    LDY #$00

Loc_B00_CF1C:
    LDA a:$58,Y
    STA $78,X
    INX
    INY
    CPY #$04
    BNE Loc_B00_CF1C
    LDA $44
    CLC
    ADC #$04
    STA $44
    INC $45
    LDA $45
    CMP $47
    BNE Loc_B00_CF06

Loc_B00_CF36:
    RTS

UpdateOneBonusHazard:
    LDA $58
    BNE Loc_B00_CF78
    INC $5A
    LDA $5A
    CMP #$64
    BNE Loc_B00_CF67
    LDY $45
    LDX $44
    LDA a:BonusHazardConfiguration+16,Y
    STA a:$0730,X
    LDA a:BonusHazardConfiguration+20,Y
    STA a:$0731,X
    LDA a:BonusHazardConfiguration+24,Y
    STA a:$0732,X
    LDA a:BonusHazardConfiguration+28,Y
    STA a:$0733,X
    LDA #$01
    STA $58
    LDA #$00
    STA $5A

Loc_B00_CF67:
    RTS

Loc_B00_CF68:
    LDX $44
    LDA #$60
    STA a:$0731,X
    LDA #$00
    STA $58
    LDA #$00
    STA $5A
    RTS

Loc_B00_CF78:
    JSR CheckBonusHazardCollision
    LDX $44
    LDA a:$0731,X
    CLC
    ADC #$01
    AND #$F3
    STA a:$0731,X
    LDA $59
    BEQ Loc_B00_CF99
    INC a:$0733,X
    LDA a:$0733,X
    CMP #$F8
    BNE Loc_B00_CFA4
    JMP Loc_B00_CF68

Loc_B00_CF99:
    DEC a:$0733,X
    LDA a:$0733,X
    BNE Loc_B00_CFA4
    JMP Loc_B00_CF68

Loc_B00_CFA4:
    LDA $5B
    BEQ Loc_B00_CFBE
    INC a:$0730,X
    INC $5A
    LDA $5A
    CMP #$28
    BNE Loc_B00_CFD1
    LDA #$00
    STA $5A
    LDA #$00
    STA $5B
    JMP Loc_B00_CFD1

Loc_B00_CFBE:
    DEC a:$0730,X
    INC $5A
    LDA $5A
    CMP #$28
    BNE Loc_B00_CFD1
    LDA #$00
    STA $5A
    LDA #$01
    STA $5B

Loc_B00_CFD1:
    RTS

CheckBonusHazardCollision:
    LDX $44
    LDA a:$0723
    CLC
    ADC #$08
    STA $46
    LDA a:$0733,X
    CLC
    ADC #$04
    SEC
    SBC $46
    JSR AbsoluteByteMagnitude
    CMP #$08
    BCS Loc_B00_D007
    LDA a:$0720
    CLC
    ADC #$08
    STA $46
    LDA a:$0730,X
    CLC
    ADC #$04
    SEC
    SBC $46
    JSR AbsoluteByteMagnitude
    CMP #$08
    BCS Loc_B00_D007
    JMP BeginPlayerHitFall

Loc_B00_D007:
    RTS

UpdateTransientSpritePair:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_D00D
    RTS

Loc_B00_D00D:
    LDA $8C
    BEQ Loc_B00_D022
    INC $8D
    LDA $8D
    CMP #$0A
    BNE Loc_B00_D022
    LDA #$60
    JSR SetTransientPairTiles
    LDA #$00
    STA $8C

Loc_B00_D022:
    RTS

SetTransientPairPosition:
    STX a:$0713
    TXA
    CLC
    ADC #$08
    STA a:$0717
    STY a:$0710
    STY a:$0714
    RTS

SetTransientPairTiles:
    STA a:$0711
    CLC
    ADC #$01
    STA a:$0715
    RTS
