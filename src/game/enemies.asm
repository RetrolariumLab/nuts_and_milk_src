; Three enemy state records, collisions, motion and work-OAM setters; $D539-$DA79
; Each native slot is eight state bytes at $60/$68/$70, copied through $58-$5F
; A sixteen-byte OAM work record at $D0 is copied from/to OAM $40/$50/$60
; Normal enemies update every third frame; round-clear poses use the half-rate phase
; EnemyLifeState: 0=active, 1=timed sinking/respawn, 2=hit/fall
; Each update copies one state/OAM slot to work storage, resolves motion, then writes back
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
    BNE UpdateDisabledEnemy
    JMP UpdateActiveEnemy

UpdateDisabledEnemy:
    CMP #$02
    BEQ UpdateEnemyHitFall
    DEC EnemyStateCountdown
    BEQ FinishEnemyDisableCountdown
    LDA EnemyStateCountdown
    LDX #$66
    CMP #$0A
    BCC CheckEnemyRespawnPresentation
    LDX #$64
    CMP #$14
    BCC CheckEnemyRespawnPresentation
    LDX #$60
    CMP #$23
    BCC CheckEnemyRespawnPresentation
    LDX #$00
    CMP #$28
    BCC ApplyDisabledEnemyTiles
    LDX #$02
    CMP #$2D
    BCC ApplyDisabledEnemyTiles
    LDX #$06
    CMP #$63
    BCC ApplyDisabledEnemyTiles
    LDX #$60

ApplyDisabledEnemyTiles:
    TXA
    JSR SetEnemyWorkTiles
    RTS

CheckEnemyRespawnPresentation:
    LDA RoundComplete
    BEQ DrawEnemyAtSpawn
    LDA #$60
    JSR SetEnemyWorkTiles
    LDX #$F8
    LDY #$F8
    JSR SetEnemyWorkPosition
    RTS

DrawEnemyAtSpawn:
    TXA
    JSR SetEnemyWorkTiles
    LDX $0D
    LDA EnemySpawnYX,X
    TAY
    LDA EnemySpawnYX+1,X
    TAX
    JSR SetEnemyWorkPosition
    RTS

FinishEnemyDisableCountdown:
    LDA RoundComplete
    BEQ ResetEnemyAfterSinking
    INC RoundComplete
    JMP EnemyMotionReturn

ResetEnemyAfterSinking:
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

EnemyMotionReturn:
    RTS

UpdateEnemyHitFall:
    LDA EnemyStateCountdown
    BEQ AdvanceEnemyHitFallIndex
    DEC EnemyStateCountdown
    JMP DrawEnemyHitFall

AdvanceEnemyHitFallIndex:
    LDX EnemyVerticalMotionIndex
    CPX #$12
    BEQ MoveEnemyHitFall
    INC EnemyVerticalMotionIndex

MoveEnemyHitFall:
    LDA EnemyWorkOam
    JSR ApplyVerticalMotionDelta
    LDX EnemyWorkX
    JSR SetEnemyWorkPosition

DrawEnemyHitFall:
    LDA #$6C
    JSR SetEnemyWorkTiles
    LDA EnemyWorkOam
    CMP #$D8
    BCC EnemyHitFallReturn
    LDA EnemyVerticalMotionIndex
    CMP #$0B
    BCC EnemyHitFallReturn
    JMP CheckEnemySinkingThreshold

EnemyHitFallReturn:
    RTS

UpdateActiveEnemy:
    LDA PlayerDeathState
    BNE EnemyMotionReturn
    LDA #$00
    STA $48
    LDX EnemyWorkX
    LDY EnemyWorkOam
    STX $4A
    STY $4B
    LDA EnemyAirborne
    BNE AdvanceAirborneEnemyIndex
    CPY #$D0
    BCC RouteGroundedEnemy
    CPY #$E0
    BCS RouteGroundedEnemy
    JMP BeginEnemySinking

RouteGroundedEnemy:
    JSR ChooseEnemyRoute
    AND #$0F
    BEQ DrawStationaryEnemy
    PHA
    STA EnemyDirection
    CMP #$03
    BCC AccelerateEnemyHorizontalMotion
    LDA #$00
    STA EnemyHorizontalSpeed
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #$03
    BNE ReloadEnemyWorkCoordinates
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorLeftCell
    CMP #$03
    BNE AlignEnemyToColumn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorRightCell
    CMP #$03
    BEQ ReloadEnemyWorkCoordinates

AlignEnemyToColumn:
    LDA EnemyWorkX
    CLC
    ADC #$08
    AND #$F0
    TAX
    LDY EnemyWorkOam
    JSR SetEnemyWorkPosition

ReloadEnemyWorkCoordinates:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JMP ApplyChosenEnemyDirection

AccelerateEnemyHorizontalMotion:
    LDA EnemyHorizontalSpeed
    CMP #$02
    BEQ ApplyChosenEnemyDirection
    INC EnemyHorizontalSpeed

ApplyChosenEnemyDirection:
    PLA
    JMP PrepareEnemyDirectionalMotion

DrawStationaryEnemy:
    LDA #$00
    STA EnemyHorizontalSpeed
    LDA EnemyWorkTile
    AND #$F8
    CLC
    ADC #$06
    JMP ResolveEnemyMotionContacts

AdvanceAirborneEnemyIndex:
    LDX EnemyVerticalMotionIndex
    CPX #$12
    BEQ MoveAirborneEnemy
    INC EnemyVerticalMotionIndex

MoveAirborneEnemy:
    LDA EnemyWorkOam
    JSR ApplyVerticalMotionDelta
    LDX EnemyWorkX
    CPY #$D0
    BCC ContinueEnemyAirMotion
    CPY #$E0
    BCS ContinueEnemyAirMotion

CheckEnemySinkingThreshold:
    LDA EnemyVerticalMotionIndex
    CMP #$0F
    BCC EnemySinkingReturn

BeginEnemySinking:
    LDA #$01
    STA EnemyLifeState
    LDA #$32
    STA EnemyStateCountdown
    LDX EnemyWorkX
    LDY #$D8
    JSR SetEnemyWorkPosition

EnemySinkingReturn:
    RTS

ContinueEnemyAirMotion:
    LDA #$01
    STA $48
    LDA EnemyDirection

PrepareEnemyDirectionalMotion:
    STA $44
    LDA EnemyWorkTile
    STA $45
    LDA EnemyDirection
    STA $46
    LDA #$02
    STA $47
    LDA EnemyAirborne
    BEQ ApplyEnemyDirectionalMotion
    LDA EnemyHorizontalSpeed
    STA $47

ApplyEnemyDirectionalMotion:
    JSR ApplyDirectionalMotion
    LDA $45
    STA EnemyWorkTile
    LDA $46
    STA EnemyDirection
    JSR SetEnemyWorkPosition
    LDA EnemyAirborne
    BEQ AdvanceEnemyWalkPose
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JMP ResolveEnemyMotionContacts

AdvanceEnemyWalkPose:
    LDA EnemyWorkTile
    CLC
    ADC #$02
    AND #$06
    STA $44
    LDA EnemyWorkTile
    AND #$F8
    ORA $44

ResolveEnemyMotionContacts:
    JSR SetEnemyWorkTiles
    JSR CheckEnemyFloorSupport
    JSR ResolveEnemyLanding
    JSR ResolveEnemyBlockedMotion
    JSR StartEnemyRouteJump
    RTS

CheckEnemyFloorSupport:
    LDA EnemyAirborne
    BNE EnemySupportReturn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ CheckEnemyUnsupportedBody
    CMP #$03
    BEQ EnemySupportReturn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    CMP #$03
    BEQ AlignEnemyFeet
    LDA EnemyDirection
    CMP #$04
    BNE AlignEnemyFeet
    LDX $4A
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition
    RTS

AlignEnemyFeet:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition

EnemySupportReturn:
    RTS

CheckEnemyUnsupportedBody:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    CMP #$03
    BEQ EnemySupportReturn
    LDA EnemyDirection
    CMP #$03
    BCS ChooseEnemyFallDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ ChooseEnemyFallDirection
    CMP #$03
    BEQ ChooseEnemyFallDirection
    LDX $4A
    LDY $4B
    JMP SetEnemyWorkPosition

ChooseEnemyFallDirection:
    LDA EnemyHorizontalSpeed
    CMP #$02
    BCS StartEnemyFall
    LDA EnemyDirection
    CMP #$08
    BEQ StartEnemyFall
    LDA #$04
    STA EnemyDirection

StartEnemyFall:
    LDA #$01
    STA EnemyAirborne
    LDA #$0B
    STA EnemyVerticalMotionIndex
    RTS

ResolveEnemyLanding:
    LDA EnemyAirborne
    BEQ EnemyLandingReturn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ CheckEnemyLandingSurface
    CMP #$03
    BEQ CheckEnemyLandingSurface
    LDX $4A
    LDY $4B
    JSR SetEnemyWorkPosition
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE SnapEnemyToLandingRow
    LDA EnemyWorkTile
    AND #$FB
    ORA #$02
    JSR SetEnemyWorkTiles
    LDA #$01
    STA EnemyAirborne
    LDA #$0B
    STA EnemyVerticalMotionIndex
    JMP ResetEnemyHorizontalSpeed

CheckEnemyLandingSurface:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ EnemyLandingReturn
    CMP #$07
    BEQ HandleEnemySpringLanding
    LDA EnemyVerticalMotionIndex
    CMP #$0B
    BCC FinishEnemyAirborneMotion

SnapEnemyToLandingRow:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F8
    TAY
    JSR SetEnemyWorkPosition

FinishEnemyAirborneMotion:
    LDA #$00
    STA EnemyAirborne
    JSR ChooseEnemyRoute
    AND #$80
    BEQ ResetEnemyHorizontalSpeed
    RTS

ResetEnemyHorizontalSpeed:
    LDA #$00
    STA EnemyHorizontalSpeed

EnemyLandingReturn:
    RTS

HandleEnemySpringLanding:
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
    BNE EnemySpringReturn
    LDX #$00
    JSR ChooseEnemyRoute
    AND #$02
    BEQ ChooseEnemySpringRight
    JSR EnsureEnemyHorizontalSpeed
    LDX #$02
    JMP StoreEnemySpringDirection

ChooseEnemySpringRight:
    JSR ChooseEnemyRoute
    AND #$01
    BEQ StoreEnemySpringDirection
    JSR EnsureEnemyHorizontalSpeed
    LDX #$01

StoreEnemySpringDirection:
    STX EnemyDirection
    LDX #$03
    JSR ChooseEnemyRoute
    AND #$80
    BEQ StoreEnemySpringMotionIndex
    LDX #$00

StoreEnemySpringMotionIndex:
    STX EnemyVerticalMotionIndex
    LDX EnemyWorkX
    LDA EnemyWorkOam
    CLC
    ADC #$04
    TAY
    JSR SetEnemyWorkPosition

EnemySpringReturn:
    RTS

EnsureEnemyHorizontalSpeed:
    LDA EnemyHorizontalSpeed
    BNE EnemySpeedReturn
    LDA #$01
    STA EnemyHorizontalSpeed

EnemySpeedReturn:
    RTS

ResolveEnemyBlockedMotion:
    LDA EnemyAirborne
    BNE EnemyBlockedMotionReturn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadEnemyBodyCell
    BEQ EnemyBlockedMotionReturn
    CMP #$03
    BEQ EnemyBlockedMotionReturn
    LDX $4A
    LDY $4B
    JSR SetEnemyWorkPosition
    LDA EnemySearchDirection
    EOR #$01
    STA EnemySearchDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE EnemyBlockedMotionReturn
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

EnemyBlockedMotionReturn:
    RTS

StartEnemyRouteJump:
    LDA EnemyAirborne
    BNE EnemyRouteJumpReturn
    JSR ChooseEnemyRoute
    AND #$80
    BEQ EnemyRouteJumpReturn
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #$01
    BEQ BeginEnemyRouteJump
    CMP #$02
    BEQ BeginEnemyRouteJump
    CMP #$07
    BNE EnemyRouteJumpReturn

BeginEnemyRouteJump:
    LDA #$01
    STA EnemyAirborne
    LDA #$03
    STA EnemyVerticalMotionIndex
    LDA #$01
    STA $48

EnemyRouteJumpReturn:
    RTS

; A is the top-left CHR tile; the other three tiles use +1, +$10, +$11
; Bonus mode substitutes the hidden tile; this changes only work OAM
SetEnemyWorkTiles:
    PHA
    LDA BonusModeStep
    BEQ RestoreEnemyVisibleTile
    PLA
    LDA #$60
    JMP WriteEnemyMetaspriteTiles

RestoreEnemyVisibleTile:
    PLA

WriteEnemyMetaspriteTiles:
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

; X/Y are top-left pixel coordinates of the four-entry work metasprite
; OAM order is top-left, top-right, bottom-right, bottom-left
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
