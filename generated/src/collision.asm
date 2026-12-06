; Shared terrain queries and directional motion; $E01D-$E134
; Queries convert pixel X/Y through shared $28/$29 to a $0640-based cell pointer
; Support query uses Y-32 then pointer+16; body uses Y-24; above uses Y-40
; Player/enemy body probes adjust X according to direction and horizontal speed
; Movement input: $44 buttons, $45 tile, $46 direction, $47 speed, $48 vertical inhibit
; Vertical step is two pixels; horizontal step uses speed, preserving caller address modes

ReadPlayerSupportCell:
    LDA PlayerHorizontalSpeed
    BEQ ReadCenteredSupportCell
    LDA a:$0721
    CMP #$80
    BCC ReadCenteredSupportCell
    LDA PlayerDirection
    CMP #$03
    BCS ReadCenteredSupportCell
    CMP #$02
    BNE Loc_B00_E039
    TXA
    CLC
    ADC #$0B
    JMP Loc_B00_E03D

Loc_B00_E039:
    TXA
    CLC
    ADC #$04

Loc_B00_E03D:
    STA WorkPositionX
    JMP Loc_B00_E048

ReadCenteredSupportCell:
    TXA
    CLC
    ADC #$08
    STA WorkPositionX

Loc_B00_E048:
    TYA
    SEC
    SBC #$20
    STA WorkPositionY
    JSR WorkPixelsToStagePointer
    LDY #$10
    LDA ($00),Y
    RTS

ReadPlayerBodyCell:
    LDA PlayerHorizontalSpeed
    BEQ ReadCenteredBodyCell
    LDA a:$0721
    CMP #$80
    BCC ReadCenteredBodyCell
    LDA PlayerDirection
    CMP #$03
    BCS ReadCenteredBodyCell
    CMP #$02
    BNE Loc_B00_E072
    TXA
    CLC
    ADC #$06
    JMP Loc_B00_E076

Loc_B00_E072:
    TXA
    CLC
    ADC #$09

Loc_B00_E076:
    STA WorkPositionX
    JMP Loc_B00_E081

ReadCenteredBodyCell:
    TXA
    CLC
    ADC #$08
    STA WorkPositionX

Loc_B00_E081:
    TYA
    SEC
    SBC #$18
    STA WorkPositionY
    JSR WorkPixelsToStagePointer
    LDY #$00
    LDA ($00),Y
    RTS

ReadEnemyBodyCell:
    LDA $5B
    BEQ ReadCenteredBodyCell
    LDA $5A
    CMP #$03
    BCS ReadCenteredBodyCell
    CMP #$02
    BNE Loc_B00_E0A4
    TXA
    CLC
    ADC #$06
    JMP Loc_B00_E076

Loc_B00_E0A4:
    TXA
    CLC
    ADC #$0A
    JMP Loc_B00_E076

ReadActorAboveCell:
    TXA
    CLC
    ADC #$08
    STA WorkPositionX
    TYA
    SEC
    SBC #$28
    STA WorkPositionY
    JSR WorkPixelsToStagePointer
    LDY #$00
    LDA ($00),Y
    RTS

ReadActorLeftCell:
    JSR ReadCenteredBodyCell
    DEC $00
    LDA ($00),Y
    RTS

ReadActorRightCell:
    JSR ReadCenteredBodyCell
    INC $00
    LDA ($00),Y
    RTS

WorkPixelsToStagePointer:
    JSR WorkPixelsToCellCoordinates
    JSR GetWorkStageCellPointer
    RTS

ApplyDirectionalMotion:
    LDA $44
    AND #$02
    BNE MoveActorLeft
    LDA $44
    AND #$01
    BNE MoveActorRight
    LDA $48
    BNE DirectionalMotionReturn
    LDA $44
    AND #$04
    BNE MoveActorDown
    LDA $44
    AND #$08
    BNE MoveActorUp

DirectionalMotionReturn:
    RTS

MoveActorUp:
    DEY
    DEY
    LDA $45
    AND #$C7
    ORA #$08
    STA $45
    LDA #$08
    STA $46
    RTS

MoveActorDown:
    INY
    INY
    LDA $45
    AND #$C7
    ORA #$00
    STA $45
    LDA #$04
    STA $46
    RTS

MoveActorLeft:
    TXA
    SEC
    SBC $47
    TAX
    LDA $45
    AND #$C7
    ORA #$28
    STA $45
    LDA #$02
    STA $46
    RTS

MoveActorRight:
    TXA
    CLC
    ADC $47
    TAX
    LDA $45
    AND #$C7
    ORA #$20
    STA $45
    LDA #$01
    STA $46
    RTS
