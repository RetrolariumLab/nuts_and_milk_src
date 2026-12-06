; Shared terrain queries and directional motion; $E01D-$E134
; Queries convert pixel X/Y through shared $28/$29 to a $0640-based cell pointer
; Support query uses Y-32 then pointer+16; body uses Y-24; above uses Y-40
; Player/enemy body probes adjust X according to direction and horizontal speed
; Movement input: $44 buttons, $45 tile, $46 direction, $47 speed, $48 vertical inhibit
; Vertical step is two pixels; horizontal step uses speed, preserving caller address modes

ReadPlayerSupportCell:
    LDA PlayerHorizontalSpeed  ; $E01D: A5 53
    BEQ ReadCenteredSupportCell  ; $E01F: F0 21
    LDA a:$0721  ; $E021: AD 21 07
    CMP #$80  ; $E024: C9 80
    BCC ReadCenteredSupportCell  ; $E026: 90 1A
    LDA PlayerDirection  ; $E028: A5 52
    CMP #$03  ; $E02A: C9 03
    BCS ReadCenteredSupportCell  ; $E02C: B0 14
    CMP #$02  ; $E02E: C9 02
    BNE Loc_B00_E039  ; $E030: D0 07
    TXA  ; $E032: 8A
    CLC  ; $E033: 18
    ADC #$0B  ; $E034: 69 0B
    JMP Loc_B00_E03D  ; $E036: 4C 3D E0

Loc_B00_E039:
    TXA  ; $E039: 8A
    CLC  ; $E03A: 18
    ADC #$04  ; $E03B: 69 04

Loc_B00_E03D:
    STA WorkPositionX  ; $E03D: 85 28
    JMP Loc_B00_E048  ; $E03F: 4C 48 E0

ReadCenteredSupportCell:
    TXA  ; $E042: 8A
    CLC  ; $E043: 18
    ADC #$08  ; $E044: 69 08
    STA WorkPositionX  ; $E046: 85 28

Loc_B00_E048:
    TYA  ; $E048: 98
    SEC  ; $E049: 38
    SBC #$20  ; $E04A: E9 20
    STA WorkPositionY  ; $E04C: 85 29
    JSR WorkPixelsToStagePointer  ; $E04E: 20 CF E0
    LDY #$10  ; $E051: A0 10
    LDA ($00),Y  ; $E053: B1 00
    RTS  ; $E055: 60

ReadPlayerBodyCell:
    LDA PlayerHorizontalSpeed  ; $E056: A5 53
    BEQ ReadCenteredBodyCell  ; $E058: F0 21
    LDA a:$0721  ; $E05A: AD 21 07
    CMP #$80  ; $E05D: C9 80
    BCC ReadCenteredBodyCell  ; $E05F: 90 1A
    LDA PlayerDirection  ; $E061: A5 52
    CMP #$03  ; $E063: C9 03
    BCS ReadCenteredBodyCell  ; $E065: B0 14
    CMP #$02  ; $E067: C9 02
    BNE Loc_B00_E072  ; $E069: D0 07
    TXA  ; $E06B: 8A
    CLC  ; $E06C: 18
    ADC #$06  ; $E06D: 69 06
    JMP Loc_B00_E076  ; $E06F: 4C 76 E0

Loc_B00_E072:
    TXA  ; $E072: 8A
    CLC  ; $E073: 18
    ADC #$09  ; $E074: 69 09

Loc_B00_E076:
    STA WorkPositionX  ; $E076: 85 28
    JMP Loc_B00_E081  ; $E078: 4C 81 E0

ReadCenteredBodyCell:
    TXA  ; $E07B: 8A
    CLC  ; $E07C: 18
    ADC #$08  ; $E07D: 69 08
    STA WorkPositionX  ; $E07F: 85 28

Loc_B00_E081:
    TYA  ; $E081: 98
    SEC  ; $E082: 38
    SBC #$18  ; $E083: E9 18
    STA WorkPositionY  ; $E085: 85 29
    JSR WorkPixelsToStagePointer  ; $E087: 20 CF E0
    LDY #$00  ; $E08A: A0 00
    LDA ($00),Y  ; $E08C: B1 00
    RTS  ; $E08E: 60

ReadEnemyBodyCell:
    LDA $5B  ; $E08F: A5 5B
    BEQ ReadCenteredBodyCell  ; $E091: F0 E8
    LDA $5A  ; $E093: A5 5A
    CMP #$03  ; $E095: C9 03
    BCS ReadCenteredBodyCell  ; $E097: B0 E2
    CMP #$02  ; $E099: C9 02
    BNE Loc_B00_E0A4  ; $E09B: D0 07
    TXA  ; $E09D: 8A
    CLC  ; $E09E: 18
    ADC #$06  ; $E09F: 69 06
    JMP Loc_B00_E076  ; $E0A1: 4C 76 E0

Loc_B00_E0A4:
    TXA  ; $E0A4: 8A
    CLC  ; $E0A5: 18
    ADC #$0A  ; $E0A6: 69 0A
    JMP Loc_B00_E076  ; $E0A8: 4C 76 E0

ReadActorAboveCell:
    TXA  ; $E0AB: 8A
    CLC  ; $E0AC: 18
    ADC #$08  ; $E0AD: 69 08
    STA WorkPositionX  ; $E0AF: 85 28
    TYA  ; $E0B1: 98
    SEC  ; $E0B2: 38
    SBC #$28  ; $E0B3: E9 28
    STA WorkPositionY  ; $E0B5: 85 29
    JSR WorkPixelsToStagePointer  ; $E0B7: 20 CF E0
    LDY #$00  ; $E0BA: A0 00
    LDA ($00),Y  ; $E0BC: B1 00
    RTS  ; $E0BE: 60

ReadActorLeftCell:
    JSR ReadCenteredBodyCell  ; $E0BF: 20 7B E0
    DEC $00  ; $E0C2: C6 00
    LDA ($00),Y  ; $E0C4: B1 00
    RTS  ; $E0C6: 60

ReadActorRightCell:
    JSR ReadCenteredBodyCell  ; $E0C7: 20 7B E0
    INC $00  ; $E0CA: E6 00
    LDA ($00),Y  ; $E0CC: B1 00
    RTS  ; $E0CE: 60

WorkPixelsToStagePointer:
    JSR WorkPixelsToCellCoordinates  ; $E0CF: 20 DC E8
    JSR GetWorkStageCellPointer  ; $E0D2: 20 6D E3
    RTS  ; $E0D5: 60

ApplyDirectionalMotion:
    LDA $44  ; $E0D6: A5 44
    AND #$02  ; $E0D8: 29 02
    BNE MoveActorLeft  ; $E0DA: D0 35
    LDA $44  ; $E0DC: A5 44
    AND #$01  ; $E0DE: 29 01
    BNE MoveActorRight  ; $E0E0: D0 41
    LDA $48  ; $E0E2: A5 48
    BNE DirectionalMotionReturn  ; $E0E4: D0 0C
    LDA $44  ; $E0E6: A5 44
    AND #$04  ; $E0E8: 29 04
    BNE MoveActorDown  ; $E0EA: D0 16
    LDA $44  ; $E0EC: A5 44
    AND #$08  ; $E0EE: 29 08
    BNE MoveActorUp  ; $E0F0: D0 01

DirectionalMotionReturn:
    RTS  ; $E0F2: 60

MoveActorUp:
    DEY  ; $E0F3: 88
    DEY  ; $E0F4: 88
    LDA $45  ; $E0F5: A5 45
    AND #$C7  ; $E0F7: 29 C7
    ORA #$08  ; $E0F9: 09 08
    STA $45  ; $E0FB: 85 45
    LDA #$08  ; $E0FD: A9 08
    STA $46  ; $E0FF: 85 46
    RTS  ; $E101: 60

MoveActorDown:
    INY  ; $E102: C8
    INY  ; $E103: C8
    LDA $45  ; $E104: A5 45
    AND #$C7  ; $E106: 29 C7
    ORA #$00  ; $E108: 09 00
    STA $45  ; $E10A: 85 45
    LDA #$04  ; $E10C: A9 04
    STA $46  ; $E10E: 85 46
    RTS  ; $E110: 60

MoveActorLeft:
    TXA  ; $E111: 8A
    SEC  ; $E112: 38
    SBC $47  ; $E113: E5 47
    TAX  ; $E115: AA
    LDA $45  ; $E116: A5 45
    AND #$C7  ; $E118: 29 C7
    ORA #$28  ; $E11A: 09 28
    STA $45  ; $E11C: 85 45
    LDA #$02  ; $E11E: A9 02
    STA $46  ; $E120: 85 46
    RTS  ; $E122: 60

MoveActorRight:
    TXA  ; $E123: 8A
    CLC  ; $E124: 18
    ADC $47  ; $E125: 65 47
    TAX  ; $E127: AA
    LDA $45  ; $E128: A5 45
    AND #$C7  ; $E12A: 29 C7
    ORA #$20  ; $E12C: 09 20
    STA $45  ; $E12E: 85 45
    LDA #$01  ; $E130: A9 01
    STA $46  ; $E132: 85 46
    RTS  ; $E134: 60
