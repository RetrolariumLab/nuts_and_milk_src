; Native level loading and the built-in DESIGN encoder; $E975-$EBD6
; CurrentStage is one-based; record[0] is total size and header size is 13
; Terrain is low-nibble-first RLE: two-bit code and a one-to-four-cell run
; Decoding walks StageTerrain from index 175 downward, then overlays markers
; Header slots: player 9, three enemies 8, two springs 7, five fruits 5/6
; Fruit selector bits advance only for ACTIVE fruit slots; $FF positions do not advance the selector
; Scratch $00/$01 is the record pointer; $04-$08 are reused by each codec phase
; DESIGN stage 1 is copied to/from RAM at $0500
; The retained non-first-stage encoder writes toward the PRG record addresses
; NROM supplies no writable PRG there; do not mistake it for Studio's offline writer

LoadCurrentStageCells:
    LDX CurrentStage  ; $E975: A6 20
    DEX  ; $E977: CA
    BNE DecodeStageRecord  ; $E978: D0 0A

CopyDesignStageToActive:
    LDA a:DesignStageBuffer,X  ; $E97A: BD 00 05
    STA a:StageCellBuffer,X  ; $E97D: 9D 00 06
    INX  ; $E980: E8
    BNE CopyDesignStageToActive  ; $E981: D0 F7
    RTS  ; $E983: 60

; Level record reader: $20 selects one sequential 16x11 record from PRG $F600. Header positions at offsets 1..11 overlay marker codes on the RLE terrain
DecodeStageRecord:
    JSR FindStageRecord  ; $E984: 20 B9 EB
    LDX #$00  ; $E987: A2 00
    LDY #$B0  ; $E989: A0 B0
    STY $05  ; $E98B: 84 05
    LDY #$0D  ; $E98D: A0 0D
    STY $04  ; $E98F: 84 04

ReadNextPackedRleByte:
    LDY $04  ; $E991: A4 04
    LDA ($00),Y  ; $E993: B1 00
    STA $08  ; $E995: 85 08
    INC $04  ; $E997: E6 04

DecodeNextRleNibble:
    LDA #$00  ; $E999: A9 00
    STA $07  ; $E99B: 85 07
    STA $06  ; $E99D: 85 06
    LSR $08  ; $E99F: 46 08
    ROR $06  ; $E9A1: 66 06
    LSR $08  ; $E9A3: 46 08
    ROL $06  ; $E9A5: 26 06
    ROL $06  ; $E9A7: 26 06
    LSR $08  ; $E9A9: 46 08
    ROR $07  ; $E9AB: 66 07
    LSR $08  ; $E9AD: 46 08
    ROL $07  ; $E9AF: 26 07
    ROL $07  ; $E9B1: 26 07
    INC $07  ; $E9B3: E6 07

WriteReverseTerrainRun:
    DEC $05  ; $E9B5: C6 05
    LDY $05  ; $E9B7: A4 05
    LDA $06  ; $E9B9: A5 06
    STA a:StageTerrain,Y  ; $E9BB: 99 50 06
    TYA  ; $E9BE: 98
    BEQ DecodeStageMarkerHeader  ; $E9BF: F0 0C
    DEC $07  ; $E9C1: C6 07
    BNE WriteReverseTerrainRun  ; $E9C3: D0 F0
    INX  ; $E9C5: E8
    TXA  ; $E9C6: 8A
    AND #$01  ; $E9C7: 29 01
    BEQ ReadNextPackedRleByte  ; $E9C9: F0 C6
    BNE DecodeNextRleNibble  ; $E9CB: D0 CC

DecodeStageMarkerHeader:
    LDY #$01  ; $E9CD: A0 01
    STY $04  ; $E9CF: 84 04
    LDA #$00  ; $E9D1: A9 00
    STA $05  ; $E9D3: 85 05
    LDA #$09  ; $E9D5: A9 09
    STA $08  ; $E9D7: 85 08
    LDX #$01  ; $E9D9: A2 01
    JSR OverlayStageMarkers  ; $E9DB: 20 F8 E9
    DEC $08  ; $E9DE: C6 08
    LDX #$03  ; $E9E0: A2 03
    JSR OverlayStageMarkers  ; $E9E2: 20 F8 E9
    DEC $08  ; $E9E5: C6 08
    LDX #$02  ; $E9E7: A2 02
    JSR OverlayStageMarkers  ; $E9E9: 20 F8 E9
    DEC $08  ; $E9EC: C6 08
    DEC $08  ; $E9EE: C6 08
    LDY #$0C  ; $E9F0: A0 0C
    LDA ($00),Y  ; $E9F2: B1 00
    STA $05  ; $E9F4: 85 05
    LDX #$05  ; $E9F6: A2 05

OverlayStageMarkers:
    LDY $04  ; $E9F8: A4 04
    LDA ($00),Y  ; $E9FA: B1 00
    TAY  ; $E9FC: A8
    INY  ; $E9FD: C8
    BNE PlaceActiveStageMarker  ; $E9FE: D0 06

NextStageMarkerSlot:
    INC $04  ; $EA00: E6 04
    DEX  ; $EA02: CA
    BNE OverlayStageMarkers  ; $EA03: D0 F3
    RTS  ; $EA05: 60

PlaceActiveStageMarker:
    DEY  ; $EA06: 88
    LDA $08  ; $EA07: A5 08
    ROL $05  ; $EA09: 26 05
    ADC #$00  ; $EA0B: 69 00
    STA a:StageTerrain,Y  ; $EA0D: 99 50 06
    JMP NextStageMarkerSlot  ; $EA10: 4C 00 EA

SaveDesignStage:
    LDX CurrentStage  ; $EA13: A6 20
    DEX  ; $EA15: CA
    BNE EncodeStageMarkerHeader  ; $EA16: D0 0A

CopyActiveStageToDesign:
    LDA a:StageCellBuffer,X  ; $EA18: BD 00 06
    STA a:DesignStageBuffer,X  ; $EA1B: 9D 00 05
    INX  ; $EA1E: E8
    BNE CopyActiveStageToDesign  ; $EA1F: D0 F7
    RTS  ; $EA21: 60

EncodeStageMarkerHeader:
    LDY #$01  ; $EA22: A0 01
    LDA #$09  ; $EA24: A9 09
    LDX #$01  ; $EA26: A2 01
    JSR EncodeFixedMarkerSlots  ; $EA28: 20 92 EB
    LDA #$08  ; $EA2B: A9 08
    LDX #$03  ; $EA2D: A2 03
    JSR EncodeFixedMarkerSlots  ; $EA2F: 20 92 EB
    LDA #$07  ; $EA32: A9 07
    LDX #$02  ; $EA34: A2 02
    JSR EncodeFixedMarkerSlots  ; $EA36: 20 92 EB
    LDA #$B0  ; $EA39: A9 B0
    STA $05  ; $EA3B: 85 05
    LDA #$06  ; $EA3D: A9 06
    STA $06  ; $EA3F: 85 06
    LDA #$80  ; $EA41: A9 80
    STA $07  ; $EA43: 85 07
    LDA #$00  ; $EA45: A9 00
    STA a:DesignRecordBuffer+12  ; $EA47: 8D 0C 04
    LDX #$05  ; $EA4A: A2 05

EncodeFruitMarkerPositions:
    LDA $06  ; $EA4C: A5 06
    JSR FindCellPreserveOutputIndex  ; $EA4E: 20 8A EB
    BCS TryNextFruitType  ; $EA51: B0 13
    STA a:DesignRecordBuffer,Y  ; $EA53: 99 00 04
    INY  ; $EA56: C8
    LDA $07  ; $EA57: A5 07
    ORA a:DesignRecordBuffer+12  ; $EA59: 0D 0C 04
    STA a:DesignRecordBuffer+12  ; $EA5C: 8D 0C 04
    LSR $07  ; $EA5F: 46 07
    DEX  ; $EA61: CA
    BNE EncodeFruitMarkerPositions  ; $EA62: D0 E8
    BEQ BeginTerrainRleEncoding  ; $EA64: F0 19

TryNextFruitType:
    LDA #$B0  ; $EA66: A9 B0
    STA $05  ; $EA68: 85 05
    LDA #$00  ; $EA6A: A9 00
    STA $07  ; $EA6C: 85 07
    DEC $06  ; $EA6E: C6 06
    LDA $06  ; $EA70: A5 06
    CMP #$04  ; $EA72: C9 04
    BNE EncodeFruitMarkerPositions  ; $EA74: D0 D6

FillInactiveFruitSlots:
    LDA #$FF  ; $EA76: A9 FF
    STA a:DesignRecordBuffer,Y  ; $EA78: 99 00 04
    INY  ; $EA7B: C8
    DEX  ; $EA7C: CA
    BNE FillInactiveFruitSlots  ; $EA7D: D0 F7

BeginTerrainRleEncoding:
    INY  ; $EA7F: C8
    LDA #$00  ; $EA80: A9 00
    STA $06  ; $EA82: 85 06
    STA $08  ; $EA84: 85 08
    TAX  ; $EA86: AA
    LDA #$B0  ; $EA87: A9 B0
    STA $05  ; $EA89: 85 05
    STY $04  ; $EA8B: 84 04
    LDA #$00  ; $EA8D: A9 00
    STA $07  ; $EA8F: 85 07

ScanReverseTerrainRun:
    DEC $05  ; $EA91: C6 05
    LDY $05  ; $EA93: A4 05
    LDA a:StageTerrain,Y  ; $EA95: B9 50 06
    TAY  ; $EA98: A8
    CMP #$04  ; $EA99: C9 04
    BCS ExtendEncodedTerrainRun  ; $EA9B: B0 08
    CMP $06  ; $EA9D: C5 06
    BEQ ExtendEncodedTerrainRun  ; $EA9F: F0 04
    INC $05  ; $EAA1: E6 05
    BNE BeginNewTerrainRun  ; $EAA3: D0 0E

ExtendEncodedTerrainRun:
    INC $07  ; $EAA5: E6 07
    LDA $07  ; $EAA7: A5 07
    CMP #$04  ; $EAA9: C9 04
    BEQ PackEncodedTerrainNibble  ; $EAAB: F0 10
    LDY $05  ; $EAAD: A4 05
    BEQ PackEncodedTerrainNibble  ; $EAAF: F0 0C
    BNE ScanReverseTerrainRun  ; $EAB1: D0 DE

BeginNewTerrainRun:
    LDA $07  ; $EAB3: A5 07
    BNE PackEncodedTerrainNibble  ; $EAB5: D0 06
    STY $06  ; $EAB7: 84 06
    BEQ ScanReverseTerrainRun  ; $EAB9: F0 D6
    INC $05  ; $EABB: E6 05

PackEncodedTerrainNibble:
    DEC $07  ; $EABD: C6 07
    LSR $06  ; $EABF: 46 06
    ROR $08  ; $EAC1: 66 08
    LSR $06  ; $EAC3: 46 06
    ROR $08  ; $EAC5: 66 08
    LSR $07  ; $EAC7: 46 07
    ROR $08  ; $EAC9: 66 08
    LSR $07  ; $EACB: 46 07
    ROR $08  ; $EACD: 66 08
    LDA #$00  ; $EACF: A9 00
    STA $07  ; $EAD1: 85 07
    INX  ; $EAD3: E8
    TXA  ; $EAD4: 8A
    AND #$01  ; $EAD5: 29 01
    BEQ StoreEncodedTerrainByte  ; $EAD7: F0 06
    LDY $05  ; $EAD9: A4 05
    BEQ PackEncodedTerrainNibble  ; $EADB: F0 E0
    BNE ScanReverseTerrainRun  ; $EADD: D0 B2

StoreEncodedTerrainByte:
    LDY $04  ; $EADF: A4 04
    LDA $08  ; $EAE1: A5 08
    STA a:DesignRecordBuffer,Y  ; $EAE3: 99 00 04
    INC $04  ; $EAE6: E6 04
    LDY $05  ; $EAE8: A4 05
    BEQ FinishEncodedStageRecord  ; $EAEA: F0 02
    BNE ScanReverseTerrainRun  ; $EAEC: D0 A3

FinishEncodedStageRecord:
    LDA $04  ; $EAEE: A5 04
    STA a:DesignRecordBuffer  ; $EAF0: 8D 00 04
    JSR FindStageRecord  ; $EAF3: 20 B9 EB
    LDX #$00  ; $EAF6: A2 00
    LDA a:DesignRecordBuffer  ; $EAF8: AD 00 04
    SEC  ; $EAFB: 38
    SBC ($00,X)  ; $EAFC: E1 00
    BEQ WriteEncodedStageRecord  ; $EAFE: F0 79
    BCS GrowStagePoolRecord  ; $EB00: B0 49
    STA $04  ; $EB02: 85 04
    LDA #$00  ; $EB04: A9 00
    SEC  ; $EB06: 38
    SBC $04  ; $EB07: E5 04
    STA $04  ; $EB09: 85 04
    LDA #$F8  ; $EB0B: A9 F8
    STA $02  ; $EB0D: 85 02
    LDA #$FF  ; $EB0F: A9 FF
    STA $03  ; $EB11: 85 03
    INC CurrentStage  ; $EB13: E6 20
    JSR FindStageRecord  ; $EB15: 20 B9 EB
    DEC CurrentStage  ; $EB18: C6 20
    LDA $00  ; $EB1A: A5 00
    SEC  ; $EB1C: 38
    SBC $04  ; $EB1D: E5 04
    STA $00  ; $EB1F: 85 00
    LDA $01  ; $EB21: A5 01
    SBC #$00  ; $EB23: E9 00
    STA $01  ; $EB25: 85 01
    LDY $04  ; $EB27: A4 04
    LDX #$00  ; $EB29: A2 00
    LDA $00  ; $EB2B: A5 00
    BNE AdjustShrinkMoveStart  ; $EB2D: D0 02
    DEC $01  ; $EB2F: C6 01

AdjustShrinkMoveStart:
    DEC $00  ; $EB31: C6 00

MoveStagePoolBytesForward:
    INC $00  ; $EB33: E6 00
    BNE CopyShrunkStagePoolByte  ; $EB35: D0 02
    INC $01  ; $EB37: E6 01

CopyShrunkStagePoolByte:
    LDA ($00),Y  ; $EB39: B1 00
    STA ($00,X)  ; $EB3B: 81 00
    LDA $01  ; $EB3D: A5 01
    CMP $03  ; $EB3F: C5 03
    BNE MoveStagePoolBytesForward  ; $EB41: D0 F0
    LDA $00  ; $EB43: A5 00
    CMP $02  ; $EB45: C5 02
    BNE MoveStagePoolBytesForward  ; $EB47: D0 EA
    BEQ WriteEncodedStageRecord  ; $EB49: F0 2E

GrowStagePoolRecord:
    STA $04  ; $EB4B: 85 04
    JSR FindStageRecord  ; $EB4D: 20 B9 EB
    LDA #$F8  ; $EB50: A9 F8
    SEC  ; $EB52: 38
    SBC $04  ; $EB53: E5 04
    STA $02  ; $EB55: 85 02
    LDA #$FF  ; $EB57: A9 FF
    SBC #$00  ; $EB59: E9 00
    STA $03  ; $EB5B: 85 03
    LDX #$00  ; $EB5D: A2 00
    LDY $04  ; $EB5F: A4 04

MoveStagePoolBytesBackward:
    LDA ($02,X)  ; $EB61: A1 02
    STA ($02),Y  ; $EB63: 91 02
    LDA $02  ; $EB65: A5 02
    BNE NextBackwardStagePoolByte  ; $EB67: D0 02
    DEC $03  ; $EB69: C6 03

NextBackwardStagePoolByte:
    DEC $02  ; $EB6B: C6 02
    LDA $01  ; $EB6D: A5 01
    CMP $03  ; $EB6F: C5 03
    BNE MoveStagePoolBytesBackward  ; $EB71: D0 EE
    LDA $00  ; $EB73: A5 00
    CMP $02  ; $EB75: C5 02
    BNE MoveStagePoolBytesBackward  ; $EB77: D0 E8

WriteEncodedStageRecord:
    JSR FindStageRecord  ; $EB79: 20 B9 EB
    LDY #$00  ; $EB7C: A0 00

CopyEncodedStageRecord:
    LDA a:DesignRecordBuffer,Y  ; $EB7E: B9 00 04
    STA ($00),Y  ; $EB81: 91 00
    INY  ; $EB83: C8
    CPY a:DesignRecordBuffer  ; $EB84: CC 00 04
    BNE CopyEncodedStageRecord  ; $EB87: D0 F5
    RTS  ; $EB89: 60

FindCellPreserveOutputIndex:
    STY $04  ; $EB8A: 84 04
    JSR FindPreviousStageCell  ; $EB8C: 20 A5 EB
    LDY $04  ; $EB8F: A4 04
    RTS  ; $EB91: 60

EncodeFixedMarkerSlots:
    PHA  ; $EB92: 48
    LDA #$B0  ; $EB93: A9 B0
    STA $05  ; $EB95: 85 05
    PLA  ; $EB97: 68

EncodeNextFixedMarker:
    PHA  ; $EB98: 48
    JSR FindCellPreserveOutputIndex  ; $EB99: 20 8A EB
    STA a:DesignRecordBuffer,Y  ; $EB9C: 99 00 04
    INY  ; $EB9F: C8
    PLA  ; $EBA0: 68
    DEX  ; $EBA1: CA
    BNE EncodeNextFixedMarker  ; $EBA2: D0 F4
    RTS  ; $EBA4: 60

FindPreviousStageCell:
    LDY $05  ; $EBA5: A4 05
    BNE ScanPreviousStageCell  ; $EBA7: D0 04
    LDA #$FF  ; $EBA9: A9 FF
    SEC  ; $EBAB: 38
    RTS  ; $EBAC: 60

ScanPreviousStageCell:
    DEC $05  ; $EBAD: C6 05
    LDY $05  ; $EBAF: A4 05
    CMP a:StageTerrain,Y  ; $EBB1: D9 50 06
    BNE FindPreviousStageCell  ; $EBB4: D0 EF
    TYA  ; $EBB6: 98
    CLC  ; $EBB7: 18
    RTS  ; $EBB8: 60

; Stage-selection path caps the one-based stage index at $32 (50 records). Level record pool starts at CPU $F600/file $3610; each record is size-prefixed, 13-byte header plus packed 4-bit RLE
FindStageRecord:
    LDY #$00  ; $EBB9: A0 00
    LDA #<StageRecords  ; $EBBB: A9 00
    STA $00  ; $EBBD: 85 00
    LDA #>StageRecords  ; $EBBF: A9 F6
    STA $01  ; $EBC1: 85 01
    LDX CurrentStage  ; $EBC3: A6 20

CountDownStageRecord:
    DEX  ; $EBC5: CA
    BNE AdvanceToNextStageRecord  ; $EBC6: D0 01
    RTS  ; $EBC8: 60

AdvanceToNextStageRecord:
    LDA ($00),Y  ; $EBC9: B1 00
    CLC  ; $EBCB: 18
    ADC $00  ; $EBCC: 65 00
    STA $00  ; $EBCE: 85 00
    BCC RepeatStageRecordSearch  ; $EBD0: 90 02
    INC $01  ; $EBD2: E6 01

RepeatStageRecordSearch:
    JMP CountDownStageRecord  ; $EBD4: 4C C5 EB
