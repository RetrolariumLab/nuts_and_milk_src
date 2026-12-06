; Remove active markers from terrain, update fruit collection and bonus movement; $D03E-$D190
; Fruit state is two bytes per slot at $90; $58-$5D is a shared working copy
; Collection awards eight score units, increments the round count and animates a 30-tick suffix

RemoveActiveTerrainMarkers:
    LDX #$00

Loc_B00_D040:
    LDA a:StageCellBuffer,X
    CMP #$05
    BEQ Loc_B00_D053
    CMP #$06
    BEQ Loc_B00_D053
    CMP #$08
    BEQ Loc_B00_D053
    CMP #$09
    BNE Loc_B00_D058

Loc_B00_D053:
    LDA #$00
    STA a:StageCellBuffer,X

Loc_B00_D058:
    INX
    BNE Loc_B00_D040
    RTS

ResetFruitState:
    LDX #$90
    LDY #$0A
    JSR ClearZeroPageRange
    LDA #$00
    STA CollectedFruitCount
    RTS

HideAllFruitSprites:
    LDA #$90
    JSR HideMetasprite
    LDA #$A0
    JSR HideMetasprite
    LDA #$B0
    JSR HideMetasprite
    LDA #$C0
    JSR HideMetasprite
    LDA #$D0
    JSR HideMetasprite
    RTS

UpdateAllFruit:
    LDA PlayerHalfRatePhase
    BEQ Loc_B00_D087
    RTS

Loc_B00_D087:
    LDA #$90
    STA $06
    LDA #$00
    STA $07
    LDA #$90
    STA $08
    LDA #$07
    STA $09
    LDA StageFruitCount
    STA $49

Loc_B00_D09B:
    LDY #$00
    LDA ($06),Y
    STA $58
    INY
    LDA ($06),Y
    STA $59
    LDY #$03

Loc_B00_D0A8:
    LDA ($08),Y
    STA a:$5A,Y
    DEY
    BPL Loc_B00_D0A8
    JSR UpdateOneFruit
    LDY #$00
    LDA $58
    STA ($06),Y
    INY
    LDA $59
    STA ($06),Y
    LDY #$03

Loc_B00_D0C0:
    LDA a:$5A,Y
    STA ($08),Y
    DEY
    BPL Loc_B00_D0C0
    LDA $06
    CLC
    ADC #$02
    STA $06
    LDA $08
    CLC
    ADC #$10
    STA $08
    DEC $49
    BNE Loc_B00_D09B
    RTS

UpdateOneFruit:
    LDA $58
    BNE Loc_B00_D117
    LDA PlayerDeathState
    BNE Loc_B00_D116
    LDA RoundComplete
    BNE Loc_B00_D116
    JSR MoveBonusFruit
    LDA $5D
    SEC
    SBC a:$0723
    JSR AbsoluteByteMagnitude
    TAX
    LDA $5A
    SEC
    SBC a:$0720
    JSR AbsoluteByteMagnitude
    TAY
    CPX #$0C
    BCS Loc_B00_D116
    CPY #$0C
    BCS Loc_B00_D116
    LDA #$01
    STA $58
    LDA #$1E
    STA $59
    JSR PlayCollectRewardEffect
    JSR AddEightScoreUnits
    INC CollectedFruitCount

Loc_B00_D116:
    RTS

Loc_B00_D117:
    LDA $59
    BEQ Loc_B00_D157
    DEC $59
    LDX #$60
    CMP #$01
    BEQ Loc_B00_D13D
    LDX #$CC
    CMP #$0F
    BCC Loc_B00_D13D
    LDX #$CA
    CMP #$15
    BCC Loc_B00_D13D
    LDX #$C8
    CMP #$18
    BCC Loc_B00_D13D
    LDX #$C6
    CMP #$1B
    BCC Loc_B00_D13D
    LDX #$C4

Loc_B00_D13D:
    TXA
    LDY $08
    STA $5B
    JSR SetMetaspriteTiles
    LDA #$02
    STA $5C
    JSR SetMetaspriteAttributes
    LDA $5A
    SEC
    SBC #$01
    STA $5A
    JSR SetMetaspriteY
    RTS

Loc_B00_D157:
    LDA $08
    JSR HideMetasprite
    RTS

MoveBonusFruit:
    LDA BonusModeStep
    BEQ Loc_B00_D190
    LDA $59
    BEQ Loc_B00_D17C
    LDA $5A
    CLC
    ADC BonusModeStep
    STA $5A
    LDY $08
    JSR SetMetaspriteY
    CMP #$A0
    BCC Loc_B00_D190
    LDA #$00
    STA $59
    JMP Loc_B00_D190

Loc_B00_D17C:
    LDA $5A
    SEC
    SBC BonusModeStep
    STA $5A
    LDY $08
    JSR SetMetaspriteY
    CMP #$60
    BCS Loc_B00_D190
    LDA #$01
    STA $59

Loc_B00_D190:
    RTS
