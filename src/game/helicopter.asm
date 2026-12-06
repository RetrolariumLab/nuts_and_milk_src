; Hard-loop helicopter: spawn, motion and collision; $C9A1-$CAEF
; Four state bytes hold active/hit state, direction, motion index and reused timer/frame
; Two five-byte spawn configurations are selected against the player X midpoint

ResetHelicopter:
    LDX #$AC
    LDY #$04
    JSR ClearZeroPageRange
    LDA #$00
    JSR HideMetasprite
    RTS

UpdateHelicopter:
    LDA PlayerDeathState
    BNE Loc_B00_C9C8
    LDA RoundComplete
    BNE ResetHelicopter
    LDA EnemyThirdRatePhase
    BNE Loc_B00_C9C8
    LDA ActivePlayer
    BEQ Loc_B00_C9C4
    LDA PlayerTwoHardMode
    BEQ Loc_B00_C9C8
    BNE Loc_B00_C9C9

Loc_B00_C9C4:
    LDA PlayerOneHardMode
    BNE Loc_B00_C9C9

Loc_B00_C9C8:
    RTS

Loc_B00_C9C9:
    LDA HelicopterState
    BNE Loc_B00_CA13
    INC HelicopterTimerOrFrame
    LDA HelicopterTimerOrFrame
    CMP #$64
    BNE Loc_B00_CA12
    LDX #$00
    LDA a:$0723
    CMP #$78
    BCC Loc_B00_C9E0
    LDX #$05

Loc_B00_C9E0:
    LDA a:HelicopterConfigurations,X
    STA HelicopterDirection
    LDA a:HelicopterConfigurations+3,X
    STA HelicopterMotionIndex
    LDA #$01
    STA HelicopterState
    LDA #$02
    STA HelicopterTimerOrFrame
    LDY #$00
    LDA a:HelicopterConfigurations+1,X
    JSR SetMetaspriteX
    LDA a:HelicopterConfigurations+2,X
    JSR SetMetaspriteTiles
    LDA a:$0720
    CMP #$30
    BCS Loc_B00_CA09
    LDA #$30

Loc_B00_CA09:
    JSR SetMetaspriteY
    LDA a:HelicopterConfigurations+4,X
    JSR SetMetaspriteAttributes

Loc_B00_CA12:
    RTS

Loc_B00_CA13:
    CMP #$02
    BEQ Loc_B00_CA69
    JSR CheckHelicopterCollision
    LDA HelicopterState
    CMP #$02
    BEQ Loc_B00_CA69
    LDY #$00
    LDX a:$0703
    LDA HelicopterDirection
    BEQ Loc_B00_CA30
    INX
    CPX #$F0
    BNE Loc_B00_CA35
    BEQ Loc_B00_CA65

Loc_B00_CA30:
    DEX
    CPX #$00
    BEQ Loc_B00_CA65

Loc_B00_CA35:
    TXA
    JSR SetMetaspriteX
    LDX HelicopterMotionIndex
    CPX #$2F
    BNE Loc_B00_CA41
    LDX #$FF

Loc_B00_CA41:
    INX
    STX HelicopterMotionIndex
    LDA a:OamBuffer
    CLC
    ADC a:HelicopterMotionDeltas,X
    JSR SetMetaspriteY
    LDX HelicopterTimerOrFrame
    CPX #$06
    BNE Loc_B00_CA56
    LDX #$00

Loc_B00_CA56:
    INX
    INX
    STX HelicopterTimerOrFrame
    LDA a:$0701
    AND #$F8
    ORA HelicopterTimerOrFrame
    JSR SetMetaspriteTiles
    RTS

Loc_B00_CA65:
    JSR ResetHelicopter
    RTS

Loc_B00_CA69:
    DEC HelicopterTimerOrFrame
    BNE Loc_B00_CA71
    JSR ResetHelicopter
    RTS

Loc_B00_CA71:
    LDY #$00
    LDA #$EC
    JSR SetMetaspriteTiles
    RTS

CheckHelicopterCollision:
    LDA HelicopterState
    BEQ Loc_B00_CAB5
    LDA PlayerDeathState
    BNE Loc_B00_CAB5
    LDA a:$0703
    SEC
    SBC a:$0723
    JSR AbsoluteByteMagnitude
    TAX
    LDA a:OamBuffer
    SEC
    SBC a:$0720
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0A
    BCS Loc_B00_CAB5
    CPY #$0A
    BCS Loc_B00_CAB5
    LDA a:$0702
    BEQ Loc_B00_CAA7
    JMP BeginPlayerHitFall

Loc_B00_CAA7:
    LDA #$14
    STA HelicopterTimerOrFrame
    LDA #$02
    STA HelicopterState
    JSR PlayRewardOrActorHitEffect
    JSR AddFiveScoreUnits

Loc_B00_CAB5:
    RTS

; Manifest-backed actor-configurations; original CPU $CAB6-$CABF
HelicopterConfigurations:
    .incbin "../../assets/generated/actor-configurations.bin", $0000, $000A

; Manifest-backed actor-motion; original CPU $CAC0-$CAEF
HelicopterMotionDeltas:
    .incbin "../../assets/generated/actor-motion.bin", $0000, $0030
