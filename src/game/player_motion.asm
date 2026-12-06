; Player input, movement, floor/head response, spring and jump; $DC52-$DFE7
; Player direction uses native input bits; vertical motion saturates at index 18
; Previous X/Y are shared at $4A/$4B for collision rollback
; $48 inhibits vertical movement while airborne; $44-$47 carry input/tile/direction/speed
; $A3 is reused as the player pose timer outside title mode
; Pose maps contain four long-fall tiles and nine direction-indexed ladder poses

UpdatePlayerMotion:
    LDA #$00
    STA $48
    LDX a:$0723
    LDY a:$0720
    STX $4A
    STY $4B
    LDA PlayerAirborne
    BEQ CheckPlayerBottomBoundary
    JMP AdvancePlayerVerticalMotion

CheckPlayerBottomBoundary:
    CPY #$D0
    BCC SelectIdlePlayerPose
    CPY #$E0
    BCS SelectIdlePlayerPose
    JMP BeginPlayerSinking

SelectIdlePlayerPose:
    LDA a:$0721
    CMP #$80
    BCS ReadPlayerDirection
    LDA #$4E
    JSR SetPlayerOamTiles
    INC PlayerPoseTimer
    LDA PlayerPoseTimer
    CMP #$14
    BCC StopPlayerHorizontalMotion
    JSR ReadGameplayControls
    AND #$C0
    BEQ StopPlayerHorizontalMotion
    LDA #$86
    JSR SetPlayerOamTiles
    JMP StopPlayerHorizontalMotion

ReadPlayerDirection:
    JSR ReadGameplayControls
    AND #$0F
    BEQ StopPlayerHorizontalMotion
    PHA
    STA PlayerDirection
    CMP #$03
    BCC IncreasePlayerHorizontalSpeed
    LDA #$00
    STA PlayerHorizontalSpeed
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    CMP #$03
    BNE RestorePlayerCoordinates
    LDX a:$0723
    LDY a:$0720
    JSR ReadActorLeftCell
    CMP #$03
    BNE AlignPlayerForLadder
    LDX a:$0723
    LDY a:$0720
    JSR ReadActorRightCell
    CMP #$03
    BEQ RestorePlayerCoordinates

AlignPlayerForLadder:
    LDA a:$0723
    CLC
    ADC #$08
    AND #$F0
    TAX
    LDY a:$0720
    JSR SetPlayerOamPosition

RestorePlayerCoordinates:
    LDX a:$0723
    LDY a:$0720
    JMP ApplyPlayerInputDirection

IncreasePlayerHorizontalSpeed:
    LDA PlayerHorizontalSpeed
    CMP #$02
    BEQ ApplyPlayerInputDirection
    INC PlayerHorizontalSpeed

ApplyPlayerInputDirection:
    PLA
    JMP PreparePlayerDirectionalMove

StopPlayerHorizontalMotion:
    LDA #$00
    STA PlayerHorizontalSpeed
    LDA a:$0721
    CMP #$80
    BCC Loc_B00_DD02
    AND #$F8
    CLC
    ADC #$06

Loc_B00_DD02:
    JMP SelectLongFallPlayerPose

AdvancePlayerVerticalMotion:
    LDX PlayerVerticalMotionIndex
    CPX #$12
    BNE IncrementPlayerMotionIndex
    INC PlayerLongFallTicks
    LDA PlayerLongFallTicks
    CMP #$05
    BNE Loc_B00_DD16
    JSR PlayLongFallEffect

Loc_B00_DD16:
    JMP ApplyPlayerVerticalMotion

IncrementPlayerMotionIndex:
    INC PlayerVerticalMotionIndex

ApplyPlayerVerticalMotion:
    LDA a:$0720
    JSR ApplyVerticalMotionDelta
    LDX a:$0723
    CPY #$D0
    BCC ApplyAirbornePlayerDirection
    CPY #$E0
    BCS ApplyAirbornePlayerDirection

BeginPlayerSinking:
    LDA #$01
    STA PlayerDeathState
    LDA #$32
    STA PlayerDeathCountdown
    LDX a:$0723
    LDY #$D8
    JSR SetPlayerOamPosition
    LDA #$00
    STA Pulse1Active
    STA TriangleActive
    RTS

ApplyAirbornePlayerDirection:
    LDA #$01
    STA $48
    LDA PlayerDirection

PreparePlayerDirectionalMove:
    STA $44
    LDA a:$0721
    STA $45
    LDA PlayerDirection
    STA $46
    LDA #$02
    STA $47
    LDA PlayerAirborne
    BEQ ApplyPlayerDirectionalMove
    LDA PlayerHorizontalSpeed
    STA $47

ApplyPlayerDirectionalMove:
    JSR ApplyDirectionalMotion
    LDA $45
    STA a:$0721
    LDA $46
    STA PlayerDirection
    JSR SetPlayerOamPosition
    LDA PlayerAirborne
    BEQ AnimateWalkingPlayer
    LDA a:$0721
    CMP #$80
    BCC SelectLongFallPlayerPose
    AND #$FB
    ORA #$02
    JMP SelectLongFallPlayerPose

AnimateWalkingPlayer:
    LDA a:$0721
    CMP #$80
    BCC SelectLongFallPlayerPose
    CLC
    ADC #$02
    AND #$06
    STA $44
    LDA a:$0721
    AND #$F8
    ORA $44

SelectLongFallPlayerPose:
    TAX
    LDA PlayerLongFallTicks
    CMP #$07
    BCC ResolvePlayerMotion
    AND #$03
    TAX
    LDA a:PlayerPoseMaps,X
    TAX

ResolvePlayerMotion:
    TXA
    JSR SetPlayerOamTiles
    JSR CheckPlayerFloorSupport
    JSR ResolvePlayerLanding
    JSR ResolvePlayerBlockedMotion
    JSR TryPlayerJump
    RTS
PlayerPoseMaps:
    .incbin "../../assets/generated/player-pose-maps.bin"

CheckPlayerFloorSupport:
    LDA ScreenShakePhase
    BNE Loc_B00_DE04
    LDA PlayerAirborne
    BNE Loc_B00_DE04
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    BEQ StartUnsupportedPlayerFall
    CMP #$03
    BEQ Loc_B00_DE04
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    CMP #$03
    BEQ Loc_B00_DDF8
    LDA PlayerDirection
    CMP #$04
    BNE Loc_B00_DDF8
    LDX $4A
    LDA a:$0720
    AND #$F8
    TAY
    JSR SetPlayerOamPosition
    RTS

Loc_B00_DDF8:
    LDX a:$0723
    LDA a:$0720
    AND #$F8
    TAY
    JSR SetPlayerOamPosition

Loc_B00_DE04:
    RTS

StartUnsupportedPlayerFall:
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    CMP #$03
    BEQ Loc_B00_DE04
    LDA PlayerDirection
    CMP #$03
    BCS SelectPlayerFallDirection
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    BEQ SelectPlayerFallDirection
    CMP #$03
    BEQ SelectPlayerFallDirection
    LDX $4A
    LDY $4B
    JMP SetPlayerOamPosition

SelectPlayerFallDirection:
    LDA PlayerHorizontalSpeed
    CMP #$02
    BCS BeginPlayerNaturalFall
    LDA PlayerDirection
    CMP #$08
    BEQ BeginPlayerNaturalFall
    LDA #$04
    STA PlayerDirection

BeginPlayerNaturalFall:
    LDA #$01
    STA PlayerAirborne
    LDA #$0B
    STA PlayerVerticalMotionIndex

Loc_B00_DE46:
    RTS

ResolvePlayerLanding:
    LDA PlayerAirborne
    BEQ Loc_B00_DE46
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    BEQ ProbePlayerLandingCell
    CMP #$03
    BEQ SelectPlayerLadderPose
    LDX $4A
    LDY $4B
    JSR SetPlayerOamPosition
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    BNE AlignPlayerLanding
    LDA a:$0721
    CMP #$80
    BCC Loc_B00_DE7A
    AND #$FB
    ORA #$02
    JSR SetPlayerOamTiles

Loc_B00_DE7A:
    LDA #$01
    STA PlayerAirborne
    LDA #$0B
    STA PlayerVerticalMotionIndex
    JMP ClearPlayerHorizontalSpeed

SelectPlayerLadderPose:
    LDX PlayerDirection
    LDA a:PlayerPoseMaps+4,X
    JSR SetPlayerOamTiles
    JSR StopPulse2Stream

ProbePlayerLandingCell:
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    BEQ Loc_B00_DED9
    CMP #$07
    BEQ StartPlayerSpringJump
    CMP #$03
    BEQ Loc_B00_DEA6
    JSR PlayLandingEffect

Loc_B00_DEA6:
    LDA PlayerVerticalMotionIndex
    CMP #$0B
    BCC FinishPlayerLanding

AlignPlayerLanding:
    LDX a:$0723
    LDA a:$0720
    AND #$F8
    TAY
    JSR SetPlayerOamPosition
    JSR ShowLandingContactSprite

FinishPlayerLanding:
    LDA #$00
    STA PlayerAirborne
    STA PlayerLongFallTicks
    STA PlayerPoseTimer
    LDA a:$0721
    CMP #$80
    BCC StartLandingScreenShake
    JSR ReadGameplayControls
    AND #$80
    BEQ ClearPlayerHorizontalSpeed
    LDA PlayerJumpButtonLatch
    BEQ PlayPlayerRepeatJump

ClearPlayerHorizontalSpeed:
    LDA #$00
    STA PlayerHorizontalSpeed

Loc_B00_DED9:
    RTS

PlayPlayerRepeatJump:
    JSR PlayJumpEffect
    RTS

StartLandingScreenShake:
    LDA #$FF
    STA ScreenShakeY
    LDA #$01
    STA ScreenShakePhase
    JMP ClearPlayerHorizontalSpeed

StartPlayerSpringJump:
    LDX a:$0723
    LDA a:$0720
    AND #$F0
    TAY
    JSR SetPlayerOamPosition
    LDA a:$0723
    STA WorkPositionX
    LDA a:$0720
    STA WorkPositionY
    JSR TryTriggerSpring
    BNE Loc_B00_DF4C
    LDX PlayerDirection
    JSR ReadGameplayControls
    AND #$02
    BEQ Loc_B00_DF15
    JSR EnsurePlayerHorizontalSpeed
    LDX #$02
    JMP StoreSpringJumpDirection

Loc_B00_DF15:
    JSR ReadGameplayControls
    AND #$01
    BEQ StoreSpringJumpDirection
    JSR EnsurePlayerHorizontalSpeed
    LDX #$01

StoreSpringJumpDirection:
    STX PlayerDirection
    LDX #$03
    LDA a:$0721
    CMP #$80
    BCC StoreSpringVerticalIndex
    JSR ReadGameplayControls
    AND #$80
    BEQ StoreSpringVerticalIndex
    LDA PlayerJumpButtonLatch
    BNE StoreSpringVerticalIndex
    LDA #$01
    STA PlayerJumpButtonLatch
    LDX #$00

StoreSpringVerticalIndex:
    STX PlayerVerticalMotionIndex
    LDX a:$0723
    LDA a:$0720
    CLC
    ADC #$04
    TAY
    JSR SetPlayerOamPosition

Loc_B00_DF4C:
    RTS

EnsurePlayerHorizontalSpeed:
    LDA PlayerHorizontalSpeed
    BNE Loc_B00_DF55
    LDA #$01
    STA PlayerHorizontalSpeed

Loc_B00_DF55:
    RTS

ResolvePlayerBlockedMotion:
    LDA PlayerAirborne
    BNE Loc_B00_DF95
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    BEQ Loc_B00_DF95
    CMP #$03
    BEQ Loc_B00_DF95
    LDX $4A
    LDY $4B
    JSR SetPlayerOamPosition
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    BNE Loc_B00_DF95
    LDA a:$0721
    CMP #$80
    BCC BeginPlayerBlockedFall
    AND #$FB
    ORA #$02
    JSR SetPlayerOamTiles

BeginPlayerBlockedFall:
    LDA #$01
    STA PlayerAirborne
    LDA #$0B
    STA PlayerVerticalMotionIndex
    LDA #$00
    STA PlayerHorizontalSpeed

Loc_B00_DF95:
    RTS

TryPlayerJump:
    LDA PlayerAirborne
    BNE Loc_B00_DFD4
    LDA a:$0721
    CMP #$80
    BCC Loc_B00_DFD4
    JSR ReadGameplayControls
    AND #$80
    BEQ Loc_B00_DFD4
    LDA PlayerJumpButtonLatch
    BNE Loc_B00_DFD4
    LDA #$01
    STA PlayerJumpButtonLatch
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerSupportCell
    CMP #$01
    BEQ BeginPlayerJump
    CMP #$02
    BEQ BeginPlayerJump
    CMP #$07
    BNE Loc_B00_DFD4

BeginPlayerJump:
    LDA #$01
    STA PlayerAirborne
    LDA #$03
    STA PlayerVerticalMotionIndex
    LDA #$01
    STA $48
    JSR PlayJumpEffect

Loc_B00_DFD4:
    RTS

; Nineteen signed Y deltas, indexed as bytes by shared player/enemy motion
; The earlier structural pointer guess linked unrelated compressed level bytes
VerticalMotionDeltas:
    .incbin "../../assets/generated/vertical-motion-deltas.bin"
