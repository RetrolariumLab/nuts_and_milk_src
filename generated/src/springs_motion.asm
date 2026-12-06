; Spring countdowns and shared byte-magnitude/vertical-motion helpers; $D1D4-$D2BB
; Two spring records at $88/$8A contain active and countdown bytes
; Their OAM metasprites begin at $E0/$F0; trigger countdown is three updates
; Vertical motion indexes the nineteen signed deltas and clamps early upward wrap

ResetSpringStates:
    LDX #$00
    TXA
    LDY #$04

ClearSpringStateByte:
    STA $88,X
    INX
    DEY
    BNE ClearSpringStateByte
    RTS

HideBonusSpringTiles:
    LDA BonusModeStep
    BEQ BonusSpringTilesReturn
    LDA #$60
    LDY #$E0
    JSR SetMetaspriteTiles
    LDA #$60
    LDY #$F0
    JSR SetMetaspriteTiles

BonusSpringTilesReturn:
    RTS

UpdateSpringStates:
    LDA PlayerHalfRatePhase
    BEQ SelectFirstSpringState
    RTS

SelectFirstSpringState:
    LDA #$88
    STA $02
    LDA #$00
    STA $03
    LDA #$E0
    STA $45
    LDA #$02
    STA $46

UpdateNextSpringState:
    JSR UpdateOneSpringCountdown
    LDA $02
    CLC
    ADC #$02
    STA $02
    LDA $45
    CLC
    ADC #$10
    STA $45
    DEC $46
    BNE UpdateNextSpringState
    RTS

UpdateOneSpringCountdown:
    LDY #$00
    LDA ($02),Y
    BEQ SpringCountdownReturn
    INY
    LDA ($02),Y
    SEC
    SBC #$01
    STA ($02),Y
    BNE SpringCountdownReturn
    DEY
    LDA #$00
    STA ($02),Y
    LDA #$C0
    LDY $45
    JSR SetMetaspriteTiles

SpringCountdownReturn:
    RTS

TryTriggerSpring:
    LDA #$88
    STA $02
    LDA #$00
    STA $03
    LDA #$E0
    STA $45
    LDA #$02
    STA $46
    LDA #$01
    STA $44

CheckNextSpringTrigger:
    JSR CheckOneSpringTrigger
    LDA $02
    CLC
    ADC #$02
    STA $02
    LDA $45
    CLC
    ADC #$10
    STA $45
    DEC $46
    BNE CheckNextSpringTrigger
    LDA $44
    RTS

CheckOneSpringTrigger:
    LDY #$00
    LDA ($02),Y
    BNE SpringTriggerReturn
    LDY $45
    LDA WorkPositionX
    CLC
    ADC #$08
    AND #$F0
    CMP a:$0703,Y
    BNE SpringTriggerReturn
    LDA WorkPositionY
    CLC
    ADC #$10
    AND #$F0
    CMP a:OamBuffer,Y
    BNE SpringTriggerReturn
    LDY #$00
    LDA #$01
    STA ($02),Y
    INY
    LDA #$03
    STA ($02),Y
    LDA #$C2
    LDY $45
    JSR SetMetaspriteTiles
    LDA #$00
    STA $44
    JSR PlayStunEnemyEffect

SpringTriggerReturn:
    RTS

AbsoluteByteMagnitude:
    CMP #$80
    BCC AbsoluteByteMagnitudeDone
    EOR #$FF
    CLC
    ADC #$01

AbsoluteByteMagnitudeDone:
    RTS

ApplyVerticalMotionDelta:
    CLC
    ADC a:VerticalMotionDeltas,X
    TAY
    CPX #$0B
    BCS VerticalMotionDeltaDone
    CMP #$C8
    BCC VerticalMotionDeltaDone
    LDA #$00
    TAY

VerticalMotionDeltaDone:
    RTS
