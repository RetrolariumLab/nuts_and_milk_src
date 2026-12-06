; Remove active markers from terrain, update fruit collection and bonus movement; $D03E-$D190
; Fruit state is two bytes per slot at $90; $58-$5D is a shared working copy
; Collection awards eight score units, increments the round count and animates a 30-tick suffix

RemoveActiveTerrainMarkers:
    LDX #$00  ; $D03E: A2 00

Loc_B00_D040:
    LDA a:StageCellBuffer,X  ; $D040: BD 00 06
    CMP #$05  ; $D043: C9 05
    BEQ Loc_B00_D053  ; $D045: F0 0C
    CMP #$06  ; $D047: C9 06
    BEQ Loc_B00_D053  ; $D049: F0 08
    CMP #$08  ; $D04B: C9 08
    BEQ Loc_B00_D053  ; $D04D: F0 04
    CMP #$09  ; $D04F: C9 09
    BNE Loc_B00_D058  ; $D051: D0 05

Loc_B00_D053:
    LDA #$00  ; $D053: A9 00
    STA a:StageCellBuffer,X  ; $D055: 9D 00 06

Loc_B00_D058:
    INX  ; $D058: E8
    BNE Loc_B00_D040  ; $D059: D0 E5
    RTS  ; $D05B: 60

ResetFruitState:
    LDX #$90  ; $D05C: A2 90
    LDY #$0A  ; $D05E: A0 0A
    JSR ClearZeroPageRange  ; $D060: 20 34 CD
    LDA #$00  ; $D063: A9 00
    STA CollectedFruitCount  ; $D065: 85 E4
    RTS  ; $D067: 60

HideAllFruitSprites:
    LDA #$90  ; $D068: A9 90
    JSR HideMetasprite  ; $D06A: 20 3D CD
    LDA #$A0  ; $D06D: A9 A0
    JSR HideMetasprite  ; $D06F: 20 3D CD
    LDA #$B0  ; $D072: A9 B0
    JSR HideMetasprite  ; $D074: 20 3D CD
    LDA #$C0  ; $D077: A9 C0
    JSR HideMetasprite  ; $D079: 20 3D CD
    LDA #$D0  ; $D07C: A9 D0
    JSR HideMetasprite  ; $D07E: 20 3D CD
    RTS  ; $D081: 60

UpdateAllFruit:
    LDA PlayerHalfRatePhase  ; $D082: A5 9A
    BEQ Loc_B00_D087  ; $D084: F0 01
    RTS  ; $D086: 60

Loc_B00_D087:
    LDA #$90  ; $D087: A9 90
    STA $06  ; $D089: 85 06
    LDA #$00  ; $D08B: A9 00
    STA $07  ; $D08D: 85 07
    LDA #$90  ; $D08F: A9 90
    STA $08  ; $D091: 85 08
    LDA #$07  ; $D093: A9 07
    STA $09  ; $D095: 85 09
    LDA StageFruitCount  ; $D097: A5 2C
    STA $49  ; $D099: 85 49

Loc_B00_D09B:
    LDY #$00  ; $D09B: A0 00
    LDA ($06),Y  ; $D09D: B1 06
    STA $58  ; $D09F: 85 58
    INY  ; $D0A1: C8
    LDA ($06),Y  ; $D0A2: B1 06
    STA $59  ; $D0A4: 85 59
    LDY #$03  ; $D0A6: A0 03

Loc_B00_D0A8:
    LDA ($08),Y  ; $D0A8: B1 08
    STA a:$5A,Y  ; $D0AA: 99 5A 00
    DEY  ; $D0AD: 88
    BPL Loc_B00_D0A8  ; $D0AE: 10 F8
    JSR UpdateOneFruit  ; $D0B0: 20 DB D0
    LDY #$00  ; $D0B3: A0 00
    LDA $58  ; $D0B5: A5 58
    STA ($06),Y  ; $D0B7: 91 06
    INY  ; $D0B9: C8
    LDA $59  ; $D0BA: A5 59
    STA ($06),Y  ; $D0BC: 91 06
    LDY #$03  ; $D0BE: A0 03

Loc_B00_D0C0:
    LDA a:$5A,Y  ; $D0C0: B9 5A 00
    STA ($08),Y  ; $D0C3: 91 08
    DEY  ; $D0C5: 88
    BPL Loc_B00_D0C0  ; $D0C6: 10 F8
    LDA $06  ; $D0C8: A5 06
    CLC  ; $D0CA: 18
    ADC #$02  ; $D0CB: 69 02
    STA $06  ; $D0CD: 85 06
    LDA $08  ; $D0CF: A5 08
    CLC  ; $D0D1: 18
    ADC #$10  ; $D0D2: 69 10
    STA $08  ; $D0D4: 85 08
    DEC $49  ; $D0D6: C6 49
    BNE Loc_B00_D09B  ; $D0D8: D0 C1
    RTS  ; $D0DA: 60

UpdateOneFruit:
    LDA $58  ; $D0DB: A5 58
    BNE Loc_B00_D117  ; $D0DD: D0 38
    LDA PlayerDeathState  ; $D0DF: A5 57
    BNE Loc_B00_D116  ; $D0E1: D0 33
    LDA RoundComplete  ; $D0E3: A5 E5
    BNE Loc_B00_D116  ; $D0E5: D0 2F
    JSR MoveBonusFruit  ; $D0E7: 20 5D D1
    LDA $5D  ; $D0EA: A5 5D
    SEC  ; $D0EC: 38
    SBC a:$0723  ; $D0ED: ED 23 07
    JSR AbsoluteByteMagnitude  ; $D0F0: 20 A1 D2
    TAX  ; $D0F3: AA
    LDA $5A  ; $D0F4: A5 5A
    SEC  ; $D0F6: 38
    SBC a:$0720  ; $D0F7: ED 20 07
    JSR AbsoluteByteMagnitude  ; $D0FA: 20 A1 D2
    TAY  ; $D0FD: A8
    CPX #$0C  ; $D0FE: E0 0C
    BCS Loc_B00_D116  ; $D100: B0 14
    CPY #$0C  ; $D102: C0 0C
    BCS Loc_B00_D116  ; $D104: B0 10
    LDA #$01  ; $D106: A9 01
    STA $58  ; $D108: 85 58
    LDA #$1E  ; $D10A: A9 1E
    STA $59  ; $D10C: 85 59
    JSR PlayCollectRewardEffect  ; $D10E: 20 9A F0
    JSR AddEightScoreUnits  ; $D111: 20 AB C6
    INC CollectedFruitCount  ; $D114: E6 E4

Loc_B00_D116:
    RTS  ; $D116: 60

Loc_B00_D117:
    LDA $59  ; $D117: A5 59
    BEQ Loc_B00_D157  ; $D119: F0 3C
    DEC $59  ; $D11B: C6 59
    LDX #$60  ; $D11D: A2 60
    CMP #$01  ; $D11F: C9 01
    BEQ Loc_B00_D13D  ; $D121: F0 1A
    LDX #$CC  ; $D123: A2 CC
    CMP #$0F  ; $D125: C9 0F
    BCC Loc_B00_D13D  ; $D127: 90 14
    LDX #$CA  ; $D129: A2 CA
    CMP #$15  ; $D12B: C9 15
    BCC Loc_B00_D13D  ; $D12D: 90 0E
    LDX #$C8  ; $D12F: A2 C8
    CMP #$18  ; $D131: C9 18
    BCC Loc_B00_D13D  ; $D133: 90 08
    LDX #$C6  ; $D135: A2 C6
    CMP #$1B  ; $D137: C9 1B
    BCC Loc_B00_D13D  ; $D139: 90 02
    LDX #$C4  ; $D13B: A2 C4

Loc_B00_D13D:
    TXA  ; $D13D: 8A
    LDY $08  ; $D13E: A4 08
    STA $5B  ; $D140: 85 5B
    JSR SetMetaspriteTiles  ; $D142: 20 A1 D1
    LDA #$02  ; $D145: A9 02
    STA $5C  ; $D147: 85 5C
    JSR SetMetaspriteAttributes  ; $D149: 20 B7 D1
    LDA $5A  ; $D14C: A5 5A
    SEC  ; $D14E: 38
    SBC #$01  ; $D14F: E9 01
    STA $5A  ; $D151: 85 5A
    JSR SetMetaspriteY  ; $D153: 20 91 D1
    RTS  ; $D156: 60

Loc_B00_D157:
    LDA $08  ; $D157: A5 08
    JSR HideMetasprite  ; $D159: 20 3D CD
    RTS  ; $D15C: 60

MoveBonusFruit:
    LDA BonusModeStep  ; $D15D: A5 8F
    BEQ Loc_B00_D190  ; $D15F: F0 2F
    LDA $59  ; $D161: A5 59
    BEQ Loc_B00_D17C  ; $D163: F0 17
    LDA $5A  ; $D165: A5 5A
    CLC  ; $D167: 18
    ADC BonusModeStep  ; $D168: 65 8F
    STA $5A  ; $D16A: 85 5A
    LDY $08  ; $D16C: A4 08
    JSR SetMetaspriteY  ; $D16E: 20 91 D1
    CMP #$A0  ; $D171: C9 A0
    BCC Loc_B00_D190  ; $D173: 90 1B
    LDA #$00  ; $D175: A9 00
    STA $59  ; $D177: 85 59
    JMP Loc_B00_D190  ; $D179: 4C 90 D1

Loc_B00_D17C:
    LDA $5A  ; $D17C: A5 5A
    SEC  ; $D17E: 38
    SBC BonusModeStep  ; $D17F: E5 8F
    STA $5A  ; $D181: 85 5A
    LDY $08  ; $D183: A4 08
    JSR SetMetaspriteY  ; $D185: 20 91 D1
    CMP #$60  ; $D188: C9 60
    BCS Loc_B00_D190  ; $D18A: B0 04
    LDA #$01  ; $D18C: A9 01
    STA $59  ; $D18E: 85 59

Loc_B00_D190:
    RTS  ; $D190: 60
