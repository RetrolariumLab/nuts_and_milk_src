; Player input, movement, floor/head response, spring and jump; $DC52-$DFE7
; Player direction uses native input bits; vertical motion saturates at index 18
; Previous X/Y are shared at $4A/$4B for collision rollback
; $48 inhibits vertical movement while airborne; $44-$47 carry input/tile/direction/speed
; $A3 is reused as the player pose timer outside title mode
; Pose maps contain four long-fall tiles and nine direction-indexed ladder poses

UpdatePlayerMotion:
    LDA #$00  ; $DC52: A9 00
    STA $48  ; $DC54: 85 48
    LDX a:$0723  ; $DC56: AE 23 07
    LDY a:$0720  ; $DC59: AC 20 07
    STX $4A  ; $DC5C: 86 4A
    STY $4B  ; $DC5E: 84 4B
    LDA PlayerAirborne  ; $DC60: A5 50
    BEQ CheckPlayerBottomBoundary  ; $DC62: F0 03
    JMP AdvancePlayerVerticalMotion  ; $DC64: 4C 05 DD

CheckPlayerBottomBoundary:
    CPY #$D0  ; $DC67: C0 D0
    BCC SelectIdlePlayerPose  ; $DC69: 90 07
    CPY #$E0  ; $DC6B: C0 E0
    BCS SelectIdlePlayerPose  ; $DC6D: B0 03
    JMP BeginPlayerSinking  ; $DC6F: 4C 2C DD

SelectIdlePlayerPose:
    LDA a:$0721  ; $DC72: AD 21 07
    CMP #$80  ; $DC75: C9 80
    BCS ReadPlayerDirection  ; $DC77: B0 1C
    LDA #$4E  ; $DC79: A9 4E
    JSR SetPlayerOamTiles  ; $DC7B: 20 E8 DF
    INC $A3  ; $DC7E: E6 A3
    LDA $A3  ; $DC80: A5 A3
    CMP #$14  ; $DC82: C9 14
    BCC StopPlayerHorizontalMotion  ; $DC84: 90 6C
    JSR ReadGameplayControls  ; $DC86: 20 20 C6
    AND #$C0  ; $DC89: 29 C0
    BEQ StopPlayerHorizontalMotion  ; $DC8B: F0 65
    LDA #$86  ; $DC8D: A9 86
    JSR SetPlayerOamTiles  ; $DC8F: 20 E8 DF
    JMP StopPlayerHorizontalMotion  ; $DC92: 4C F2 DC

ReadPlayerDirection:
    JSR ReadGameplayControls  ; $DC95: 20 20 C6
    AND #$0F  ; $DC98: 29 0F
    BEQ StopPlayerHorizontalMotion  ; $DC9A: F0 56
    PHA  ; $DC9C: 48
    STA PlayerDirection  ; $DC9D: 85 52
    CMP #$03  ; $DC9F: C9 03
    BCC IncreasePlayerHorizontalSpeed  ; $DCA1: 90 43
    LDA #$00  ; $DCA3: A9 00
    STA PlayerHorizontalSpeed  ; $DCA5: 85 53
    LDX a:$0723  ; $DCA7: AE 23 07
    LDY a:$0720  ; $DCAA: AC 20 07
    JSR ReadPlayerBodyCell  ; $DCAD: 20 56 E0
    CMP #$03  ; $DCB0: C9 03
    BNE RestorePlayerCoordinates  ; $DCB2: D0 29
    LDX a:$0723  ; $DCB4: AE 23 07
    LDY a:$0720  ; $DCB7: AC 20 07
    JSR ReadActorLeftCell  ; $DCBA: 20 BF E0
    CMP #$03  ; $DCBD: C9 03
    BNE AlignPlayerForLadder  ; $DCBF: D0 0D
    LDX a:$0723  ; $DCC1: AE 23 07
    LDY a:$0720  ; $DCC4: AC 20 07
    JSR ReadActorRightCell  ; $DCC7: 20 C7 E0
    CMP #$03  ; $DCCA: C9 03
    BEQ RestorePlayerCoordinates  ; $DCCC: F0 0F

AlignPlayerForLadder:
    LDA a:$0723  ; $DCCE: AD 23 07
    CLC  ; $DCD1: 18
    ADC #$08  ; $DCD2: 69 08
    AND #$F0  ; $DCD4: 29 F0
    TAX  ; $DCD6: AA
    LDY a:$0720  ; $DCD7: AC 20 07
    JSR SetPlayerOamPosition  ; $DCDA: 20 FC DF

RestorePlayerCoordinates:
    LDX a:$0723  ; $DCDD: AE 23 07
    LDY a:$0720  ; $DCE0: AC 20 07
    JMP ApplyPlayerInputDirection  ; $DCE3: 4C EE DC

IncreasePlayerHorizontalSpeed:
    LDA PlayerHorizontalSpeed  ; $DCE6: A5 53
    CMP #$02  ; $DCE8: C9 02
    BEQ ApplyPlayerInputDirection  ; $DCEA: F0 02
    INC PlayerHorizontalSpeed  ; $DCEC: E6 53

ApplyPlayerInputDirection:
    PLA  ; $DCEE: 68
    JMP PreparePlayerDirectionalMove  ; $DCEF: 4C 49 DD

StopPlayerHorizontalMotion:
    LDA #$00  ; $DCF2: A9 00
    STA PlayerHorizontalSpeed  ; $DCF4: 85 53
    LDA a:$0721  ; $DCF6: AD 21 07
    CMP #$80  ; $DCF9: C9 80
    BCC Loc_B00_DD02  ; $DCFB: 90 05
    AND #$F8  ; $DCFD: 29 F8
    CLC  ; $DCFF: 18
    ADC #$06  ; $DD00: 69 06

Loc_B00_DD02:
    JMP SelectLongFallPlayerPose  ; $DD02: 4C 96 DD

AdvancePlayerVerticalMotion:
    LDX PlayerVerticalMotionIndex  ; $DD05: A6 51
    CPX #$12  ; $DD07: E0 12
    BNE IncrementPlayerMotionIndex  ; $DD09: D0 0E
    INC PlayerLongFallTicks  ; $DD0B: E6 EC
    LDA PlayerLongFallTicks  ; $DD0D: A5 EC
    CMP #$05  ; $DD0F: C9 05
    BNE Loc_B00_DD16  ; $DD11: D0 03
    JSR PlayLongFallEffect  ; $DD13: 20 ED EF

Loc_B00_DD16:
    JMP ApplyPlayerVerticalMotion  ; $DD16: 4C 1B DD

IncrementPlayerMotionIndex:
    INC PlayerVerticalMotionIndex  ; $DD19: E6 51

ApplyPlayerVerticalMotion:
    LDA a:$0720  ; $DD1B: AD 20 07
    JSR ApplyVerticalMotionDelta  ; $DD1E: 20 AB D2
    LDX a:$0723  ; $DD21: AE 23 07
    CPY #$D0  ; $DD24: C0 D0
    BCC ApplyAirbornePlayerDirection  ; $DD26: 90 1B
    CPY #$E0  ; $DD28: C0 E0
    BCS ApplyAirbornePlayerDirection  ; $DD2A: B0 17

BeginPlayerSinking:
    LDA #$01  ; $DD2C: A9 01
    STA PlayerDeathState  ; $DD2E: 85 57
    LDA #$32  ; $DD30: A9 32
    STA PlayerDeathCountdown  ; $DD32: 85 55
    LDX a:$0723  ; $DD34: AE 23 07
    LDY #$D8  ; $DD37: A0 D8
    JSR SetPlayerOamPosition  ; $DD39: 20 FC DF
    LDA #$00  ; $DD3C: A9 00
    STA Pulse1Active  ; $DD3E: 85 34
    STA TriangleActive  ; $DD40: 85 3C
    RTS  ; $DD42: 60

ApplyAirbornePlayerDirection:
    LDA #$01  ; $DD43: A9 01
    STA $48  ; $DD45: 85 48
    LDA PlayerDirection  ; $DD47: A5 52

PreparePlayerDirectionalMove:
    STA $44  ; $DD49: 85 44
    LDA a:$0721  ; $DD4B: AD 21 07
    STA $45  ; $DD4E: 85 45
    LDA PlayerDirection  ; $DD50: A5 52
    STA $46  ; $DD52: 85 46
    LDA #$02  ; $DD54: A9 02
    STA $47  ; $DD56: 85 47
    LDA PlayerAirborne  ; $DD58: A5 50
    BEQ ApplyPlayerDirectionalMove  ; $DD5A: F0 04
    LDA PlayerHorizontalSpeed  ; $DD5C: A5 53
    STA $47  ; $DD5E: 85 47

ApplyPlayerDirectionalMove:
    JSR ApplyDirectionalMotion  ; $DD60: 20 D6 E0
    LDA $45  ; $DD63: A5 45
    STA a:$0721  ; $DD65: 8D 21 07
    LDA $46  ; $DD68: A5 46
    STA PlayerDirection  ; $DD6A: 85 52
    JSR SetPlayerOamPosition  ; $DD6C: 20 FC DF
    LDA PlayerAirborne  ; $DD6F: A5 50
    BEQ AnimateWalkingPlayer  ; $DD71: F0 0E
    LDA a:$0721  ; $DD73: AD 21 07
    CMP #$80  ; $DD76: C9 80
    BCC SelectLongFallPlayerPose  ; $DD78: 90 1C
    AND #$FB  ; $DD7A: 29 FB
    ORA #$02  ; $DD7C: 09 02
    JMP SelectLongFallPlayerPose  ; $DD7E: 4C 96 DD

AnimateWalkingPlayer:
    LDA a:$0721  ; $DD81: AD 21 07
    CMP #$80  ; $DD84: C9 80
    BCC SelectLongFallPlayerPose  ; $DD86: 90 0E
    CLC  ; $DD88: 18
    ADC #$02  ; $DD89: 69 02
    AND #$06  ; $DD8B: 29 06
    STA $44  ; $DD8D: 85 44
    LDA a:$0721  ; $DD8F: AD 21 07
    AND #$F8  ; $DD92: 29 F8
    ORA $44  ; $DD94: 05 44

SelectLongFallPlayerPose:
    TAX  ; $DD96: AA
    LDA PlayerLongFallTicks  ; $DD97: A5 EC
    CMP #$07  ; $DD99: C9 07
    BCC ResolvePlayerMotion  ; $DD9B: 90 07
    AND #$03  ; $DD9D: 29 03
    TAX  ; $DD9F: AA
    LDA a:PlayerPoseMaps,X  ; $DDA0: BD B5 DD
    TAX  ; $DDA3: AA

ResolvePlayerMotion:
    TXA  ; $DDA4: 8A
    JSR SetPlayerOamTiles  ; $DDA5: 20 E8 DF
    JSR CheckPlayerFloorSupport  ; $DDA8: 20 C2 DD
    JSR ResolvePlayerLanding  ; $DDAB: 20 47 DE
    JSR ResolvePlayerBlockedMotion  ; $DDAE: 20 56 DF
    JSR TryPlayerJump  ; $DDB1: 20 96 DF
    RTS  ; $DDB4: 60
PlayerPoseMaps:
    .incbin "assets/player-pose-maps.bin"

CheckPlayerFloorSupport:
    LDA ScreenShakePhase  ; $DDC2: A5 CC
    BNE Loc_B00_DE04  ; $DDC4: D0 3E
    LDA PlayerAirborne  ; $DDC6: A5 50
    BNE Loc_B00_DE04  ; $DDC8: D0 3A
    LDX a:$0723  ; $DDCA: AE 23 07
    LDY a:$0720  ; $DDCD: AC 20 07
    JSR ReadPlayerSupportCell  ; $DDD0: 20 1D E0
    BEQ StartUnsupportedPlayerFall  ; $DDD3: F0 30
    CMP #$03  ; $DDD5: C9 03
    BEQ Loc_B00_DE04  ; $DDD7: F0 2B
    LDX a:$0723  ; $DDD9: AE 23 07
    LDY a:$0720  ; $DDDC: AC 20 07
    JSR ReadPlayerBodyCell  ; $DDDF: 20 56 E0
    CMP #$03  ; $DDE2: C9 03
    BEQ Loc_B00_DDF8  ; $DDE4: F0 12
    LDA PlayerDirection  ; $DDE6: A5 52
    CMP #$04  ; $DDE8: C9 04
    BNE Loc_B00_DDF8  ; $DDEA: D0 0C
    LDX $4A  ; $DDEC: A6 4A
    LDA a:$0720  ; $DDEE: AD 20 07
    AND #$F8  ; $DDF1: 29 F8
    TAY  ; $DDF3: A8
    JSR SetPlayerOamPosition  ; $DDF4: 20 FC DF
    RTS  ; $DDF7: 60

Loc_B00_DDF8:
    LDX a:$0723  ; $DDF8: AE 23 07
    LDA a:$0720  ; $DDFB: AD 20 07
    AND #$F8  ; $DDFE: 29 F8
    TAY  ; $DE00: A8
    JSR SetPlayerOamPosition  ; $DE01: 20 FC DF

Loc_B00_DE04:
    RTS  ; $DE04: 60

StartUnsupportedPlayerFall:
    LDX a:$0723  ; $DE05: AE 23 07
    LDY a:$0720  ; $DE08: AC 20 07
    JSR ReadPlayerBodyCell  ; $DE0B: 20 56 E0
    CMP #$03  ; $DE0E: C9 03
    BEQ Loc_B00_DE04  ; $DE10: F0 F2
    LDA PlayerDirection  ; $DE12: A5 52
    CMP #$03  ; $DE14: C9 03
    BCS SelectPlayerFallDirection  ; $DE16: B0 16
    LDX a:$0723  ; $DE18: AE 23 07
    LDY a:$0720  ; $DE1B: AC 20 07
    JSR ReadPlayerBodyCell  ; $DE1E: 20 56 E0
    BEQ SelectPlayerFallDirection  ; $DE21: F0 0B
    CMP #$03  ; $DE23: C9 03
    BEQ SelectPlayerFallDirection  ; $DE25: F0 07
    LDX $4A  ; $DE27: A6 4A
    LDY $4B  ; $DE29: A4 4B
    JMP SetPlayerOamPosition  ; $DE2B: 4C FC DF

SelectPlayerFallDirection:
    LDA PlayerHorizontalSpeed  ; $DE2E: A5 53
    CMP #$02  ; $DE30: C9 02
    BCS BeginPlayerNaturalFall  ; $DE32: B0 0A
    LDA PlayerDirection  ; $DE34: A5 52
    CMP #$08  ; $DE36: C9 08
    BEQ BeginPlayerNaturalFall  ; $DE38: F0 04
    LDA #$04  ; $DE3A: A9 04
    STA PlayerDirection  ; $DE3C: 85 52

BeginPlayerNaturalFall:
    LDA #$01  ; $DE3E: A9 01
    STA PlayerAirborne  ; $DE40: 85 50
    LDA #$0B  ; $DE42: A9 0B
    STA PlayerVerticalMotionIndex  ; $DE44: 85 51

Loc_B00_DE46:
    RTS  ; $DE46: 60

ResolvePlayerLanding:
    LDA PlayerAirborne  ; $DE47: A5 50
    BEQ Loc_B00_DE46  ; $DE49: F0 FB
    LDX a:$0723  ; $DE4B: AE 23 07
    LDY a:$0720  ; $DE4E: AC 20 07
    JSR ReadPlayerBodyCell  ; $DE51: 20 56 E0
    BEQ ProbePlayerLandingCell  ; $DE54: F0 3A
    CMP #$03  ; $DE56: C9 03
    BEQ SelectPlayerLadderPose  ; $DE58: F0 2B
    LDX $4A  ; $DE5A: A6 4A
    LDY $4B  ; $DE5C: A4 4B
    JSR SetPlayerOamPosition  ; $DE5E: 20 FC DF
    LDX a:$0723  ; $DE61: AE 23 07
    LDY a:$0720  ; $DE64: AC 20 07
    JSR ReadPlayerSupportCell  ; $DE67: 20 1D E0
    BNE AlignPlayerLanding  ; $DE6A: D0 40
    LDA a:$0721  ; $DE6C: AD 21 07
    CMP #$80  ; $DE6F: C9 80
    BCC Loc_B00_DE7A  ; $DE71: 90 07
    AND #$FB  ; $DE73: 29 FB
    ORA #$02  ; $DE75: 09 02
    JSR SetPlayerOamTiles  ; $DE77: 20 E8 DF

Loc_B00_DE7A:
    LDA #$01  ; $DE7A: A9 01
    STA PlayerAirborne  ; $DE7C: 85 50
    LDA #$0B  ; $DE7E: A9 0B
    STA PlayerVerticalMotionIndex  ; $DE80: 85 51
    JMP ClearPlayerHorizontalSpeed  ; $DE82: 4C D5 DE

SelectPlayerLadderPose:
    LDX PlayerDirection  ; $DE85: A6 52
    LDA a:PlayerPoseMaps+4,X  ; $DE87: BD B9 DD
    JSR SetPlayerOamTiles  ; $DE8A: 20 E8 DF
    JSR StopPulse2Stream  ; $DE8D: 20 E8 EF

ProbePlayerLandingCell:
    LDX a:$0723  ; $DE90: AE 23 07
    LDY a:$0720  ; $DE93: AC 20 07
    JSR ReadPlayerSupportCell  ; $DE96: 20 1D E0
    BEQ Loc_B00_DED9  ; $DE99: F0 3E
    CMP #$07  ; $DE9B: C9 07
    BEQ StartPlayerSpringJump  ; $DE9D: F0 4A
    CMP #$03  ; $DE9F: C9 03
    BEQ Loc_B00_DEA6  ; $DEA1: F0 03
    JSR PlayLandingEffect  ; $DEA3: 20 28 F1

Loc_B00_DEA6:
    LDA PlayerVerticalMotionIndex  ; $DEA6: A5 51
    CMP #$0B  ; $DEA8: C9 0B
    BCC FinishPlayerLanding  ; $DEAA: 90 0F

AlignPlayerLanding:
    LDX a:$0723  ; $DEAC: AE 23 07
    LDA a:$0720  ; $DEAF: AD 20 07
    AND #$F8  ; $DEB2: 29 F8
    TAY  ; $DEB4: A8
    JSR SetPlayerOamPosition  ; $DEB5: 20 FC DF
    JSR ShowLandingContactSprite  ; $DEB8: 20 05 CB

FinishPlayerLanding:
    LDA #$00  ; $DEBB: A9 00
    STA PlayerAirborne  ; $DEBD: 85 50
    STA PlayerLongFallTicks  ; $DEBF: 85 EC
    STA $A3  ; $DEC1: 85 A3
    LDA a:$0721  ; $DEC3: AD 21 07
    CMP #$80  ; $DEC6: C9 80
    BCC StartLandingScreenShake  ; $DEC8: 90 14
    JSR ReadGameplayControls  ; $DECA: 20 20 C6
    AND #$80  ; $DECD: 29 80
    BEQ ClearPlayerHorizontalSpeed  ; $DECF: F0 04
    LDA PlayerJumpButtonLatch  ; $DED1: A5 24
    BEQ PlayPlayerRepeatJump  ; $DED3: F0 05

ClearPlayerHorizontalSpeed:
    LDA #$00  ; $DED5: A9 00
    STA PlayerHorizontalSpeed  ; $DED7: 85 53

Loc_B00_DED9:
    RTS  ; $DED9: 60

PlayPlayerRepeatJump:
    JSR PlayJumpEffect  ; $DEDA: 20 0C F1
    RTS  ; $DEDD: 60

StartLandingScreenShake:
    LDA #$FF  ; $DEDE: A9 FF
    STA ScreenShakeY  ; $DEE0: 85 CD
    LDA #$01  ; $DEE2: A9 01
    STA ScreenShakePhase  ; $DEE4: 85 CC
    JMP ClearPlayerHorizontalSpeed  ; $DEE6: 4C D5 DE

StartPlayerSpringJump:
    LDX a:$0723  ; $DEE9: AE 23 07
    LDA a:$0720  ; $DEEC: AD 20 07
    AND #$F0  ; $DEEF: 29 F0
    TAY  ; $DEF1: A8
    JSR SetPlayerOamPosition  ; $DEF2: 20 FC DF
    LDA a:$0723  ; $DEF5: AD 23 07
    STA WorkPositionX  ; $DEF8: 85 28
    LDA a:$0720  ; $DEFA: AD 20 07
    STA WorkPositionY  ; $DEFD: 85 29
    JSR TryTriggerSpring  ; $DEFF: 20 3B D2
    BNE Loc_B00_DF4C  ; $DF02: D0 48
    LDX PlayerDirection  ; $DF04: A6 52
    JSR ReadGameplayControls  ; $DF06: 20 20 C6
    AND #$02  ; $DF09: 29 02
    BEQ Loc_B00_DF15  ; $DF0B: F0 08
    JSR EnsurePlayerHorizontalSpeed  ; $DF0D: 20 4D DF
    LDX #$02  ; $DF10: A2 02
    JMP StoreSpringJumpDirection  ; $DF12: 4C 21 DF

Loc_B00_DF15:
    JSR ReadGameplayControls  ; $DF15: 20 20 C6
    AND #$01  ; $DF18: 29 01
    BEQ StoreSpringJumpDirection  ; $DF1A: F0 05
    JSR EnsurePlayerHorizontalSpeed  ; $DF1C: 20 4D DF
    LDX #$01  ; $DF1F: A2 01

StoreSpringJumpDirection:
    STX PlayerDirection  ; $DF21: 86 52
    LDX #$03  ; $DF23: A2 03
    LDA a:$0721  ; $DF25: AD 21 07
    CMP #$80  ; $DF28: C9 80
    BCC StoreSpringVerticalIndex  ; $DF2A: 90 11
    JSR ReadGameplayControls  ; $DF2C: 20 20 C6
    AND #$80  ; $DF2F: 29 80
    BEQ StoreSpringVerticalIndex  ; $DF31: F0 0A
    LDA PlayerJumpButtonLatch  ; $DF33: A5 24
    BNE StoreSpringVerticalIndex  ; $DF35: D0 06
    LDA #$01  ; $DF37: A9 01
    STA PlayerJumpButtonLatch  ; $DF39: 85 24
    LDX #$00  ; $DF3B: A2 00

StoreSpringVerticalIndex:
    STX PlayerVerticalMotionIndex  ; $DF3D: 86 51
    LDX a:$0723  ; $DF3F: AE 23 07
    LDA a:$0720  ; $DF42: AD 20 07
    CLC  ; $DF45: 18
    ADC #$04  ; $DF46: 69 04
    TAY  ; $DF48: A8
    JSR SetPlayerOamPosition  ; $DF49: 20 FC DF

Loc_B00_DF4C:
    RTS  ; $DF4C: 60

EnsurePlayerHorizontalSpeed:
    LDA PlayerHorizontalSpeed  ; $DF4D: A5 53
    BNE Loc_B00_DF55  ; $DF4F: D0 04
    LDA #$01  ; $DF51: A9 01
    STA PlayerHorizontalSpeed  ; $DF53: 85 53

Loc_B00_DF55:
    RTS  ; $DF55: 60

ResolvePlayerBlockedMotion:
    LDA PlayerAirborne  ; $DF56: A5 50
    BNE Loc_B00_DF95  ; $DF58: D0 3B
    LDX a:$0723  ; $DF5A: AE 23 07
    LDY a:$0720  ; $DF5D: AC 20 07
    JSR ReadPlayerBodyCell  ; $DF60: 20 56 E0
    BEQ Loc_B00_DF95  ; $DF63: F0 30
    CMP #$03  ; $DF65: C9 03
    BEQ Loc_B00_DF95  ; $DF67: F0 2C
    LDX $4A  ; $DF69: A6 4A
    LDY $4B  ; $DF6B: A4 4B
    JSR SetPlayerOamPosition  ; $DF6D: 20 FC DF
    LDX a:$0723  ; $DF70: AE 23 07
    LDY a:$0720  ; $DF73: AC 20 07
    JSR ReadPlayerSupportCell  ; $DF76: 20 1D E0
    BNE Loc_B00_DF95  ; $DF79: D0 1A
    LDA a:$0721  ; $DF7B: AD 21 07
    CMP #$80  ; $DF7E: C9 80
    BCC BeginPlayerBlockedFall  ; $DF80: 90 07
    AND #$FB  ; $DF82: 29 FB
    ORA #$02  ; $DF84: 09 02
    JSR SetPlayerOamTiles  ; $DF86: 20 E8 DF

BeginPlayerBlockedFall:
    LDA #$01  ; $DF89: A9 01
    STA PlayerAirborne  ; $DF8B: 85 50
    LDA #$0B  ; $DF8D: A9 0B
    STA PlayerVerticalMotionIndex  ; $DF8F: 85 51
    LDA #$00  ; $DF91: A9 00
    STA PlayerHorizontalSpeed  ; $DF93: 85 53

Loc_B00_DF95:
    RTS  ; $DF95: 60

TryPlayerJump:
    LDA PlayerAirborne  ; $DF96: A5 50
    BNE Loc_B00_DFD4  ; $DF98: D0 3A
    LDA a:$0721  ; $DF9A: AD 21 07
    CMP #$80  ; $DF9D: C9 80
    BCC Loc_B00_DFD4  ; $DF9F: 90 33
    JSR ReadGameplayControls  ; $DFA1: 20 20 C6
    AND #$80  ; $DFA4: 29 80
    BEQ Loc_B00_DFD4  ; $DFA6: F0 2C
    LDA PlayerJumpButtonLatch  ; $DFA8: A5 24
    BNE Loc_B00_DFD4  ; $DFAA: D0 28
    LDA #$01  ; $DFAC: A9 01
    STA PlayerJumpButtonLatch  ; $DFAE: 85 24
    LDX a:$0723  ; $DFB0: AE 23 07
    LDY a:$0720  ; $DFB3: AC 20 07
    JSR ReadPlayerSupportCell  ; $DFB6: 20 1D E0
    CMP #$01  ; $DFB9: C9 01
    BEQ BeginPlayerJump  ; $DFBB: F0 08
    CMP #$02  ; $DFBD: C9 02
    BEQ BeginPlayerJump  ; $DFBF: F0 04
    CMP #$07  ; $DFC1: C9 07
    BNE Loc_B00_DFD4  ; $DFC3: D0 0F

BeginPlayerJump:
    LDA #$01  ; $DFC5: A9 01
    STA PlayerAirborne  ; $DFC7: 85 50
    LDA #$03  ; $DFC9: A9 03
    STA PlayerVerticalMotionIndex  ; $DFCB: 85 51
    LDA #$01  ; $DFCD: A9 01
    STA $48  ; $DFCF: 85 48
    JSR PlayJumpEffect  ; $DFD1: 20 0C F1

Loc_B00_DFD4:
    RTS  ; $DFD4: 60

; Nineteen signed Y deltas, indexed as bytes by shared player/enemy motion
; The earlier structural pointer guess linked unrelated compressed level bytes
VerticalMotionDeltas:
    .incbin "assets/vertical-motion-deltas.bin"
