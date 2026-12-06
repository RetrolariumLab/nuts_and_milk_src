; Three enemy state records, collisions, motion and work-OAM setters; $D539-$DA79
; Each native slot is eight state bytes at $60/$68/$70, copied through $58-$5F
; A sixteen-byte OAM work record at $D0 is copied from/to OAM $40/$50/$60
; Normal enemies update every third frame; round-clear poses use the half-rate phase
; State $5F distinguishes normal, timed disabled/sinking and hit/fall handling
; Shared work bytes have phase-dependent roles outside this module

ResetEnemyStates:
    LDX #$58
    LDY #$20
    JSR ClearZeroPageRange
    LDA #$00
    STA EnemyThirdRatePhase
    RTS

HideBonusEnemyTiles:
    LDA BonusModeStep
    BEQ BonusEnemyTilesReturn
    LDA #$60
    LDY #$40
    JSR SetMetaspriteTiles
    LDA #$60
    LDY #$50
    JSR SetMetaspriteTiles
    LDA #$60
    LDY #$60
    JSR SetMetaspriteTiles

BonusEnemyTilesReturn:
    RTS

UpdateAllEnemies:
    LDA RoundComplete
    BEQ AdvanceEnemyThirdRatePhase
    LDA PlayerHalfRatePhase
    BEQ SelectEnemyStateArray
    RTS

AdvanceEnemyThirdRatePhase:
    LDA EnemyThirdRatePhase
    CLC
    ADC #$01
    STA EnemyThirdRatePhase
    CMP #$03
    BEQ ResetEnemyThirdRatePhase
    RTS

ResetEnemyThirdRatePhase:
    LDA #$00
    STA EnemyThirdRatePhase

SelectEnemyStateArray:
    LDA #$60
    STA $06
    LDA #$00
    STA $07
    LDA #$40
    STA $08
    LDA #$07
    STA $09
    LDA #$00
    STA $0D
    LDA StageEnemyCount
    STA $49
    LDA #$00
    STA $E7

UpdateNextEnemySlot:
    LDX #$00
    LDY #$00

CopyEnemyStateToWork:
    LDA ($06),Y
    STA $58,X
    INY
    INX
    CPY #$08
    BNE CopyEnemyStateToWork
    LDY #$00

CopyEnemyOamToWork:
    LDA ($08),Y
    STA a:EnemyWorkOam,Y
    INY
    CPY #$10
    BNE CopyEnemyOamToWork
    LDA EnemyWorkX
    STA EnemyPreviousX
    LDA EnemyWorkOam
    STA EnemyPreviousY
    JSR UpdateOneEnemyMotion
    JSR CheckEnemyPairCollision
    JSR CheckEnemyPlayerCollision
    JSR CheckPlayerOverEnemyReward
    LDX #$00
    LDY #$00

CopyEnemyStateFromWork:
    LDA $58,X
    STA ($06),Y
    INY
    INX
    CPY #$08
    BNE CopyEnemyStateFromWork
    LDY #$00

CopyEnemyOamFromWork:
    LDA a:EnemyWorkOam,Y
    STA ($08),Y
    INY
    CPY #$10
    BNE CopyEnemyOamFromWork
    LDA $06
    CLC
    ADC #$08
    STA $06
    LDA $08
    CLC
    ADC #$10
    STA $08
    INC $0D
    INC $0D
    DEC $49
    BNE UpdateNextEnemySlot
    RTS

CheckPlayerOverEnemyReward:
    LDA $5F
    ORA PlayerDeathState
    BNE EnemyRewardReturn
    LDA PlayerAirborne
    BEQ EnemyRewardReturn
    LDA $8C
    BNE EnemyRewardReturn
    LDA EnemyWorkX
    SEC
    SBC a:$0723
    JSR AbsoluteByteMagnitude
    TAX
    LDA EnemyWorkOam
    SEC
    SBC a:$0720
    SEC
    SBC #$10
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0C
    BCS EnemyRewardReturn
    CPY #$08
    BCS EnemyRewardReturn
    LDX EnemyWorkX
    LDA EnemyWorkOam
    SEC
    SBC #$08
    TAY
    JSR SetTransientPairPosition
    LDA #$00
    STA a:$0712
    STA a:$0716
    LDA #$EA
    JSR SetTransientPairTiles
    LDA #$01
    STA $8C
    LDA #$00
    STA $8D
    JSR PlayRewardOrActorHitEffect
    JSR AddOneScoreUnit

EnemyRewardReturn:
    RTS

CheckEnemyPlayerCollision:
    LDA $5F
    ORA PlayerDeathState
    BNE EnemyPlayerCollisionReturn
    LDA EnemyWorkX
    SEC
    SBC a:$0723
    JSR AbsoluteByteMagnitude
    TAX
    LDA EnemyWorkOam
    SEC
    SBC a:$0720
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0A
    BCS EnemyPlayerCollisionReturn
    CPY #$0A
    BCS EnemyPlayerCollisionReturn

BeginPlayerHitFall:
    LDA #$02
    STA PlayerDeathState
    LDA #$03
    STA PlayerVerticalMotionIndex
    LDA #$14
    STA PlayerDeathCountdown
    JSR PlayHitDeathEffect

EnemyPlayerCollisionReturn:
    RTS

CheckEnemyPairCollision:
    LDA $E7
    ORA $5F
    ORA $58
    BNE EnemyPairCollisionReturn
    LDA #$40
    STA $0A
    LDA #$07
    STA $0B
    LDA #$60
    STA $10
    LDA #$00
    STA $11
    LDA StageEnemyCount
    STA $0C

CompareNextEnemyPair:
    LDA $0C
    CMP $49
    BEQ AdvanceEnemyPairCursor
    LDY #$07
    LDA ($10),Y
    BNE AdvanceEnemyPairCursor
    LDY #$00
    LDA ($10),Y
    BNE AdvanceEnemyPairCursor
    LDY #$03
    LDA ($0A),Y
    SEC
    SBC EnemyWorkX
    JSR AbsoluteByteMagnitude
    TAX
    LDY #$00
    LDA ($0A),Y
    SEC
    SBC EnemyWorkOam
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0E
    BCS AdvanceEnemyPairCursor
    CPY #$0E
    BCS AdvanceEnemyPairCursor
    LDX EnemyPreviousX
    LDY EnemyPreviousY
    JSR SetEnemyWorkPosition
    LDX $5A
    LDA a:EnemyOppositeDirections,X
    STA $5A
    LDA #$01
    STA $E7
    RTS

AdvanceEnemyPairCursor:
    LDA $0A
    CLC
    ADC #$10
    STA $0A
    LDA $10
    CLC
    ADC #$08
    STA $10
    DEC $0C
    BNE CompareNextEnemyPair

EnemyPairCollisionReturn:
    RTS
EnemyOppositeDirections:
    .incbin "../../assets/generated/enemy-direction-opposites.bin"

UpdateOneEnemyMotion:
    LDA $5F
    BNE Loc_B00_D6FB
    JMP Loc_B00_D7A9

Loc_B00_D6FB:
    CMP #$02
    BEQ Loc_B00_D779
    DEC $5D
    BEQ Loc_B00_D751
    LDA $5D
    LDX #$66
    CMP #$0A
    BCC Loc_B00_D730
    LDX #$64
    CMP #$14
    BCC Loc_B00_D730
    LDX #$60
    CMP #$23
    BCC Loc_B00_D730
    LDX #$00
    CMP #$28
    BCC Loc_B00_D72B
    LDX #$02
    CMP #$2D
    BCC Loc_B00_D72B
    LDX #$06
    CMP #$63
    BCC Loc_B00_D72B
    LDX #$60

Loc_B00_D72B:
    TXA
    JSR SetEnemyWorkTiles
    RTS

Loc_B00_D730:
    LDA RoundComplete
    BEQ Loc_B00_D741
    LDA #$60
    JSR SetEnemyWorkTiles
    LDX #$F8
    LDY #$F8
    JSR SetEnemyWorkPosition
    RTS

Loc_B00_D741:
    TXA
    JSR SetEnemyWorkTiles
    LDX $0D
    LDA EnemySpawnYX,X
    TAY
    LDA EnemySpawnYX+1,X
    TAX
    JSR SetEnemyWorkPosition
    RTS

Loc_B00_D751:
    LDA RoundComplete
    BEQ Loc_B00_D75A
    INC RoundComplete
    JMP Loc_B00_D778

Loc_B00_D75A:
    LDA a:MarkerDescriptors+32
    JSR SetEnemyWorkTiles
    LDA #$00
    STA $58
    LDA #$00
    STA $59
    LDA #$04
    STA $5A
    LDA #$00
    STA $5B
    LDA #$00
    STA $5C
    LDA #$00
    STA $5F

Loc_B00_D778:
    RTS

Loc_B00_D779:
    LDA $5D
    BEQ Loc_B00_D782
    DEC $5D
    JMP Loc_B00_D794

Loc_B00_D782:
    LDX $59
    CPX #$12
    BEQ Loc_B00_D78A
    INC $59

Loc_B00_D78A:
    LDA EnemyWorkOam
    JSR ApplyVerticalMotionDelta
    LDX EnemyWorkX
    JSR SetEnemyWorkPosition

Loc_B00_D794:
    LDA #$6C
    JSR SetEnemyWorkTiles
    LDA EnemyWorkOam
    CMP #$D8
    BCC Loc_B00_D7A8
    LDA $59
    CMP #$0B
    BCC Loc_B00_D7A8
    JMP Loc_B00_D840

Loc_B00_D7A8:
    RTS

Loc_B00_D7A9:
    LDA PlayerDeathState
    BNE Loc_B00_D778
    LDA #$00
    STA $48
    LDX EnemyWorkX
    LDY EnemyWorkOam
    STX $4A
    STY $4B
    LDA $58
    BNE Loc_B00_D829
    CPY #$D0
    BCC Loc_B00_D7C8
    CPY #$E0
    BCS Loc_B00_D7C8
    JMP BeginEnemySinking

Loc_B00_D7C8:
    JSR ChooseEnemyRoute
    AND #$0F
    BEQ Loc_B00_D81B
    PHA
    STA $5A
    CMP #$03
    BCC Loc_B00_D80F
    LDA #$00
    STA $5B
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #$03
    BNE Loc_B00_D808
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorLeftCell
    CMP #$03
    BNE Loc_B00_D7FB
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorRightCell
    CMP #$03
    BEQ Loc_B00_D808

Loc_B00_D7FB:
    LDA EnemyWorkX
    CLC
    ADC #$08
    AND #$F0
    TAX
    LDY EnemyWorkOam
    JSR SetEnemyWorkPosition

Loc_B00_D808:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JMP Loc_B00_D817

Loc_B00_D80F:
    LDA $5B
    CMP #$02
    BEQ Loc_B00_D817
    INC $5B

Loc_B00_D817:
    PLA
    JMP Loc_B00_D85C

Loc_B00_D81B:
    LDA #$00
    STA $5B
    LDA EnemyWorkTile
    AND #$F8
    CLC
    ADC #$06
    JMP Loc_B00_D89C

Loc_B00_D829:
    LDX $59
    CPX #$12
    BEQ Loc_B00_D831
    INC $59

Loc_B00_D831:
    LDA EnemyWorkOam
    JSR ApplyVerticalMotionDelta
    LDX EnemyWorkX
    CPY #$D0
    BCC Loc_B00_D856
    CPY #$E0
    BCS Loc_B00_D856

Loc_B00_D840:
    LDA $59
    CMP #$0F
    BCC Loc_B00_D855

BeginEnemySinking:
    LDA #$01
    STA $5F
    LDA #$32
    STA $5D
    LDX EnemyWorkX
    LDY #$D8
    JSR SetEnemyWorkPosition

Loc_B00_D855:
    RTS

Loc_B00_D856:
    LDA #$01
    STA $48
    LDA $5A

Loc_B00_D85C:
    STA $44
    LDA EnemyWorkTile
    STA $45
    LDA $5A
    STA $46
    LDA #$02
    STA $47
    LDA $58
    BEQ Loc_B00_D872
    LDA $5B
    STA $47

Loc_B00_D872:
    JSR ApplyDirectionalMotion
    LDA $45
    STA EnemyWorkTile
    LDA $46
    STA $5A
    JSR SetEnemyWorkPosition
    LDA $58
    BEQ Loc_B00_D88D
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JMP Loc_B00_D89C

Loc_B00_D88D:
    LDA EnemyWorkTile
    CLC
    ADC #$02
    AND #$06
    STA $44
    LDA EnemyWorkTile
    AND #$F8
    ORA $44

Loc_B00_D89C:
    JSR SetEnemyWorkTiles
    JSR CheckEnemyFloorSupport
    JSR ResolveEnemyLanding
    JSR ResolveEnemyBlockedMotion
    JSR StartEnemyRouteJump
    RTS

CheckEnemyFloorSupport:
    LDA $58
    BNE Loc_B00_D8E3
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ Loc_B00_D8E4
    CMP #$03
    BEQ Loc_B00_D8E3
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    CMP #$03
    BEQ Loc_B00_D8D9
    LDA $5A
    CMP #$04
    BNE Loc_B00_D8D9
    LDX $4A
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition
    RTS

Loc_B00_D8D9:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition

Loc_B00_D8E3:
    RTS

Loc_B00_D8E4:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    CMP #$03
    BEQ Loc_B00_D8E3
    LDA $5A
    CMP #$03
    BCS Loc_B00_D909
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ Loc_B00_D909
    CMP #$03
    BEQ Loc_B00_D909
    LDX $4A
    LDY $4B
    JMP SetEnemyWorkPosition

Loc_B00_D909:
    LDA $5B
    CMP #$02
    BCS Loc_B00_D919
    LDA $5A
    CMP #$08
    BEQ Loc_B00_D919
    LDA #$04
    STA $5A

Loc_B00_D919:
    LDA #$01
    STA $58
    LDA #$0B
    STA $59
    RTS

ResolveEnemyLanding:
    LDA $58
    BEQ Loc_B00_D984
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ Loc_B00_D957
    CMP #$03
    BEQ Loc_B00_D957
    LDX $4A
    LDY $4B
    JSR SetEnemyWorkPosition
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE Loc_B00_D96A
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JSR SetEnemyWorkTiles
    LDA #$01
    STA $58
    LDA #$0B
    STA $59
    JMP Loc_B00_D980

Loc_B00_D957:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ Loc_B00_D984
    CMP #$07
    BEQ Loc_B00_D985
    LDA $59
    CMP #$0B
    BCC Loc_B00_D974

Loc_B00_D96A:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition

Loc_B00_D974:
    LDA #$00
    STA $58
    JSR ChooseEnemyRoute
    AND #$80
    BEQ Loc_B00_D980
    RTS

Loc_B00_D980:
    LDA #$00
    STA $5B

Loc_B00_D984:
    RTS

Loc_B00_D985:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F0
    TAY
    JSR SetEnemyWorkPosition
    LDA EnemyWorkX
    STA WorkPositionX
    LDA EnemyWorkOam
    STA WorkPositionY
    JSR TryTriggerSpring
    BNE Loc_B00_D9D3
    LDX #$00
    JSR ChooseEnemyRoute
    AND #$02
    BEQ Loc_B00_D9AD
    JSR EnsureEnemyHorizontalSpeed
    LDX #$02
    JMP Loc_B00_D9B9

Loc_B00_D9AD:
    JSR ChooseEnemyRoute
    AND #$01
    BEQ Loc_B00_D9B9
    JSR EnsureEnemyHorizontalSpeed
    LDX #$01

Loc_B00_D9B9:
    STX $5A
    LDX #$03
    JSR ChooseEnemyRoute
    AND #$80
    BEQ Loc_B00_D9C6
    LDX #$00

Loc_B00_D9C6:
    STX $59
    LDX EnemyWorkX
    LDA EnemyWorkOam
    CLC
    ADC #$04
    TAY
    JSR SetEnemyWorkPosition

Loc_B00_D9D3:
    RTS

EnsureEnemyHorizontalSpeed:
    LDA $5B
    BNE Loc_B00_D9DC
    LDA #$01
    STA $5B

Loc_B00_D9DC:
    RTS

ResolveEnemyBlockedMotion:
    LDA $58
    BNE Loc_B00_DA19
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ Loc_B00_DA19
    CMP #$03
    BEQ Loc_B00_DA19
    LDX $4A
    LDY $4B
    JSR SetEnemyWorkPosition
    LDA $5E
    EOR #$01
    STA $5E
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE Loc_B00_DA19
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JSR SetEnemyWorkTiles
    LDA #$01
    STA $58
    LDA #$0B
    STA $59
    LDA #$00
    STA $5B

Loc_B00_DA19:
    RTS

StartEnemyRouteJump:
    LDA $58
    BNE Loc_B00_DA44
    JSR ChooseEnemyRoute
    AND #$80
    BEQ Loc_B00_DA44
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #$01
    BEQ Loc_B00_DA38
    CMP #$02
    BEQ Loc_B00_DA38
    CMP #$07
    BNE Loc_B00_DA44

Loc_B00_DA38:
    LDA #$01
    STA $58
    LDA #$03
    STA $59
    LDA #$01
    STA $48

Loc_B00_DA44:
    RTS

SetEnemyWorkTiles:
    PHA
    LDA BonusModeStep
    BEQ Loc_B00_DA50
    PLA
    LDA #$60
    JMP Loc_B00_DA51

Loc_B00_DA50:
    PLA

Loc_B00_DA51:
    TAX
    STX EnemyWorkTile
    INX
    STX $D5
    CLC
    ADC #$10
    STA $DD
    TAX
    INX
    STX $D9
    RTS

SetEnemyWorkPosition:
    STX EnemyWorkX
    STX $DF
    TXA
    CLC
    ADC #$08
    STA $D7
    STA $DB
    STY EnemyWorkOam
    STY $D4
    TYA
    CLC
    ADC #$08
    STA $D8
    STA $DC
    RTS
