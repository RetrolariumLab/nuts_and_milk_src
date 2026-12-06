; Three enemy state records, collisions, motion and work-OAM setters; $D539-$DA79
; Each native slot is eight state bytes at $60/$68/$70, copied through $58-$5F
; A sixteen-byte OAM work record at $D0 is copied from/to OAM $40/$50/$60
; Normal enemies update every third frame; round-clear poses use the half-rate phase
; State $5F distinguishes normal, timed disabled/sinking and hit/fall handling
; Shared work bytes have phase-dependent roles outside this module

ResetEnemyStates:
    LDX #<EnemyStateWork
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
    LDA #<EnemyStates
    STA EnemyStatePtrLo
    LDA #$00
    STA EnemyStatePtrHi
    LDA #$40
    STA EnemyOamPtrLo
    LDA #$07
    STA EnemyOamPtrHi
    LDA #$00
    STA EnemySpawnOffset
    LDA StageEnemyCount
    STA EnemySlotsRemaining
    LDA #$00
    STA EnemyPairCollisionLatch

UpdateNextEnemySlot:
    LDX #$00
    LDY #$00

CopyEnemyStateToWork:
    LDA (EnemyStatePtrLo),Y
    STA EnemyStateWork,X
    INY
    INX
    CPY #EnemyStateSize
    BNE CopyEnemyStateToWork
    LDY #$00

CopyEnemyOamToWork:
    LDA (EnemyOamPtrLo),Y
    STA a:EnemyWorkOam,Y
    INY
    CPY #EnemyOamSize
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
    LDA EnemyStateWork,X
    STA (EnemyStatePtrLo),Y
    INY
    INX
    CPY #EnemyStateSize
    BNE CopyEnemyStateFromWork
    LDY #$00

CopyEnemyOamFromWork:
    LDA a:EnemyWorkOam,Y
    STA (EnemyOamPtrLo),Y
    INY
    CPY #EnemyOamSize
    BNE CopyEnemyOamFromWork
    LDA EnemyStatePtrLo
    CLC
    ADC #$08
    STA EnemyStatePtrLo
    LDA EnemyOamPtrLo
    CLC
    ADC #$10
    STA EnemyOamPtrLo
    INC EnemySpawnOffset
    INC EnemySpawnOffset
    DEC EnemySlotsRemaining
    BNE UpdateNextEnemySlot
    RTS

CheckPlayerOverEnemyReward:
    LDA EnemyLifeState
    ORA PlayerDeathState
    BNE EnemyRewardReturn
    LDA PlayerAirborne
    BEQ EnemyRewardReturn
    LDA $8C
    BNE EnemyRewardReturn
    LDA EnemyWorkX
    SEC
    SBC a:PlayerOamX
    JSR AbsoluteByteMagnitude
    TAX
    LDA EnemyWorkOam
    SEC
    SBC a:PlayerOamY
    SEC
    SBC #$10
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0C
    BCS EnemyRewardReturn
    CPY #EnemyStateSize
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
    LDA EnemyLifeState
    ORA PlayerDeathState
    BNE EnemyPlayerCollisionReturn
    LDA EnemyWorkX
    SEC
    SBC a:PlayerOamX
    JSR AbsoluteByteMagnitude
    TAX
    LDA EnemyWorkOam
    SEC
    SBC a:PlayerOamY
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
    LDA EnemyPairCollisionLatch
    ORA EnemyLifeState
    ORA EnemyAirborne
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
    CMP EnemySlotsRemaining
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
    LDX EnemyDirection
    LDA a:EnemyOppositeDirections,X
    STA EnemyDirection
    LDA #$01
    STA EnemyPairCollisionLatch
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
    LDA EnemyLifeState
    BNE Loc_B00_D6FB
    JMP Loc_B00_D7A9

Loc_B00_D6FB:
    CMP #$02
    BEQ Loc_B00_D779
    DEC EnemyStateCountdown
    BEQ Loc_B00_D751
    LDA EnemyStateCountdown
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
    STA EnemyAirborne
    LDA #$00
    STA EnemyVerticalMotionIndex
    LDA #$04
    STA EnemyDirection
    LDA #$00
    STA EnemyHorizontalSpeed
    LDA #$00
    STA EnemyForcedDescent
    LDA #$00
    STA EnemyLifeState

Loc_B00_D778:
    RTS

Loc_B00_D779:
    LDA EnemyStateCountdown
    BEQ Loc_B00_D782
    DEC EnemyStateCountdown
    JMP Loc_B00_D794

Loc_B00_D782:
    LDX EnemyVerticalMotionIndex
    CPX #$12
    BEQ Loc_B00_D78A
    INC EnemyVerticalMotionIndex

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
    LDA EnemyVerticalMotionIndex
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
    LDA EnemyAirborne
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
    STA EnemyDirection
    CMP #$03
    BCC Loc_B00_D80F
    LDA #$00
    STA EnemyHorizontalSpeed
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
    LDA EnemyHorizontalSpeed
    CMP #$02
    BEQ Loc_B00_D817
    INC EnemyHorizontalSpeed

Loc_B00_D817:
    PLA
    JMP Loc_B00_D85C

Loc_B00_D81B:
    LDA #$00
    STA EnemyHorizontalSpeed
    LDA EnemyWorkTile
    AND #$F8
    CLC
    ADC #$06
    JMP Loc_B00_D89C

Loc_B00_D829:
    LDX EnemyVerticalMotionIndex
    CPX #$12
    BEQ Loc_B00_D831
    INC EnemyVerticalMotionIndex

Loc_B00_D831:
    LDA EnemyWorkOam
    JSR ApplyVerticalMotionDelta
    LDX EnemyWorkX
    CPY #$D0
    BCC Loc_B00_D856
    CPY #$E0
    BCS Loc_B00_D856

Loc_B00_D840:
    LDA EnemyVerticalMotionIndex
    CMP #$0F
    BCC Loc_B00_D855

BeginEnemySinking:
    LDA #$01
    STA EnemyLifeState
    LDA #$32
    STA EnemyStateCountdown
    LDX EnemyWorkX
    LDY #$D8
    JSR SetEnemyWorkPosition

Loc_B00_D855:
    RTS

Loc_B00_D856:
    LDA #$01
    STA $48
    LDA EnemyDirection

Loc_B00_D85C:
    STA $44
    LDA EnemyWorkTile
    STA $45
    LDA EnemyDirection
    STA $46
    LDA #$02
    STA $47
    LDA EnemyAirborne
    BEQ Loc_B00_D872
    LDA EnemyHorizontalSpeed
    STA $47

Loc_B00_D872:
    JSR ApplyDirectionalMotion
    LDA $45
    STA EnemyWorkTile
    LDA $46
    STA EnemyDirection
    JSR SetEnemyWorkPosition
    LDA EnemyAirborne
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
    LDA EnemyAirborne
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
    LDA EnemyDirection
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
    LDA EnemyDirection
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
    LDA EnemyHorizontalSpeed
    CMP #$02
    BCS Loc_B00_D919
    LDA EnemyDirection
    CMP #$08
    BEQ Loc_B00_D919
    LDA #$04
    STA EnemyDirection

Loc_B00_D919:
    LDA #$01
    STA EnemyAirborne
    LDA #$0B
    STA EnemyVerticalMotionIndex
    RTS

ResolveEnemyLanding:
    LDA EnemyAirborne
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
    STA EnemyAirborne
    LDA #$0B
    STA EnemyVerticalMotionIndex
    JMP Loc_B00_D980

Loc_B00_D957:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ Loc_B00_D984
    CMP #$07
    BEQ Loc_B00_D985
    LDA EnemyVerticalMotionIndex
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
    STA EnemyAirborne
    JSR ChooseEnemyRoute
    AND #$80
    BEQ Loc_B00_D980
    RTS

Loc_B00_D980:
    LDA #$00
    STA EnemyHorizontalSpeed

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
    STX EnemyDirection
    LDX #$03
    JSR ChooseEnemyRoute
    AND #$80
    BEQ Loc_B00_D9C6
    LDX #$00

Loc_B00_D9C6:
    STX EnemyVerticalMotionIndex
    LDX EnemyWorkX
    LDA EnemyWorkOam
    CLC
    ADC #$04
    TAY
    JSR SetEnemyWorkPosition

Loc_B00_D9D3:
    RTS

EnsureEnemyHorizontalSpeed:
    LDA EnemyHorizontalSpeed
    BNE Loc_B00_D9DC
    LDA #$01
    STA EnemyHorizontalSpeed

Loc_B00_D9DC:
    RTS

ResolveEnemyBlockedMotion:
    LDA EnemyAirborne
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
    LDA EnemySearchDirection
    EOR #$01
    STA EnemySearchDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE Loc_B00_DA19
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JSR SetEnemyWorkTiles
    LDA #$01
    STA EnemyAirborne
    LDA #$0B
    STA EnemyVerticalMotionIndex
    LDA #$00
    STA EnemyHorizontalSpeed

Loc_B00_DA19:
    RTS

StartEnemyRouteJump:
    LDA EnemyAirborne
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
    STA EnemyAirborne
    LDA #$03
    STA EnemyVerticalMotionIndex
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
