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
    LDX CurrentStage
    DEX
    BNE DecodeStageRecord

CopyDesignStageToActive:
    LDA a:DesignStageBuffer,X
    STA a:StageCellBuffer,X
    INX
    BNE CopyDesignStageToActive
    RTS

; Level record reader: $20 selects one sequential 16x11 record from PRG $F600. Header positions at offsets 1..11 overlay marker codes on the RLE terrain
DecodeStageRecord:
    JSR FindStageRecord
    LDX #$00
    LDY #$B0
    STY $05
    LDY #$0D
    STY $04

ReadNextPackedRleByte:
    LDY $04
    LDA ($00),Y
    STA $08
    INC $04

DecodeNextRleNibble:
    LDA #$00
    STA $07
    STA $06
    LSR $08
    ROR $06
    LSR $08
    ROL $06
    ROL $06
    LSR $08
    ROR $07
    LSR $08
    ROL $07
    ROL $07
    INC $07

WriteReverseTerrainRun:
    DEC $05
    LDY $05
    LDA $06
    STA a:StageTerrain,Y
    TYA
    BEQ DecodeStageMarkerHeader
    DEC $07
    BNE WriteReverseTerrainRun
    INX
    TXA
    AND #$01
    BEQ ReadNextPackedRleByte
    BNE DecodeNextRleNibble

DecodeStageMarkerHeader:
    LDY #$01
    STY $04
    LDA #$00
    STA $05
    LDA #$09
    STA $08
    LDX #$01
    JSR OverlayStageMarkers
    DEC $08
    LDX #$03
    JSR OverlayStageMarkers
    DEC $08
    LDX #$02
    JSR OverlayStageMarkers
    DEC $08
    DEC $08
    LDY #$0C
    LDA ($00),Y
    STA $05
    LDX #$05

OverlayStageMarkers:
    LDY $04
    LDA ($00),Y
    TAY
    INY
    BNE PlaceActiveStageMarker

NextStageMarkerSlot:
    INC $04
    DEX
    BNE OverlayStageMarkers
    RTS

PlaceActiveStageMarker:
    DEY
    LDA $08
    ROL $05
    ADC #$00
    STA a:StageTerrain,Y
    JMP NextStageMarkerSlot

SaveDesignStage:
    LDX CurrentStage
    DEX
    BNE EncodeStageMarkerHeader

CopyActiveStageToDesign:
    LDA a:StageCellBuffer,X
    STA a:DesignStageBuffer,X
    INX
    BNE CopyActiveStageToDesign
    RTS

EncodeStageMarkerHeader:
    LDY #$01
    LDA #$09
    LDX #$01
    JSR EncodeFixedMarkerSlots
    LDA #$08
    LDX #$03
    JSR EncodeFixedMarkerSlots
    LDA #$07
    LDX #$02
    JSR EncodeFixedMarkerSlots
    LDA #$B0
    STA $05
    LDA #$06
    STA $06
    LDA #$80
    STA $07
    LDA #$00
    STA a:DesignRecordBuffer+12
    LDX #$05

EncodeFruitMarkerPositions:
    LDA $06
    JSR FindCellPreserveOutputIndex
    BCS TryNextFruitType
    STA a:DesignRecordBuffer,Y
    INY
    LDA $07
    ORA a:DesignRecordBuffer+12
    STA a:DesignRecordBuffer+12
    LSR $07
    DEX
    BNE EncodeFruitMarkerPositions
    BEQ BeginTerrainRleEncoding

TryNextFruitType:
    LDA #$B0
    STA $05
    LDA #$00
    STA $07
    DEC $06
    LDA $06
    CMP #$04
    BNE EncodeFruitMarkerPositions

FillInactiveFruitSlots:
    LDA #$FF
    STA a:DesignRecordBuffer,Y
    INY
    DEX
    BNE FillInactiveFruitSlots

BeginTerrainRleEncoding:
    INY
    LDA #$00
    STA $06
    STA $08
    TAX
    LDA #$B0
    STA $05
    STY $04
    LDA #$00
    STA $07

ScanReverseTerrainRun:
    DEC $05
    LDY $05
    LDA a:StageTerrain,Y
    TAY
    CMP #$04
    BCS ExtendEncodedTerrainRun
    CMP $06
    BEQ ExtendEncodedTerrainRun
    INC $05
    BNE BeginNewTerrainRun

ExtendEncodedTerrainRun:
    INC $07
    LDA $07
    CMP #$04
    BEQ PackEncodedTerrainNibble
    LDY $05
    BEQ PackEncodedTerrainNibble
    BNE ScanReverseTerrainRun

BeginNewTerrainRun:
    LDA $07
    BNE PackEncodedTerrainNibble
    STY $06
    BEQ ScanReverseTerrainRun
    INC $05

PackEncodedTerrainNibble:
    DEC $07
    LSR $06
    ROR $08
    LSR $06
    ROR $08
    LSR $07
    ROR $08
    LSR $07
    ROR $08
    LDA #$00
    STA $07
    INX
    TXA
    AND #$01
    BEQ StoreEncodedTerrainByte
    LDY $05
    BEQ PackEncodedTerrainNibble
    BNE ScanReverseTerrainRun

StoreEncodedTerrainByte:
    LDY $04
    LDA $08
    STA a:DesignRecordBuffer,Y
    INC $04
    LDY $05
    BEQ FinishEncodedStageRecord
    BNE ScanReverseTerrainRun

FinishEncodedStageRecord:
    LDA $04
    STA a:DesignRecordBuffer
    JSR FindStageRecord
    LDX #$00
    LDA a:DesignRecordBuffer
    SEC
    SBC ($00,X)
    BEQ WriteEncodedStageRecord
    BCS GrowStagePoolRecord
    STA $04
    LDA #$00
    SEC
    SBC $04
    STA $04
    LDA #$F8
    STA $02
    LDA #$FF
    STA $03
    INC CurrentStage
    JSR FindStageRecord
    DEC CurrentStage
    LDA $00
    SEC
    SBC $04
    STA $00
    LDA $01
    SBC #$00
    STA $01
    LDY $04
    LDX #$00
    LDA $00
    BNE AdjustShrinkMoveStart
    DEC $01

AdjustShrinkMoveStart:
    DEC $00

MoveStagePoolBytesForward:
    INC $00
    BNE CopyShrunkStagePoolByte
    INC $01

CopyShrunkStagePoolByte:
    LDA ($00),Y
    STA ($00,X)
    LDA $01
    CMP $03
    BNE MoveStagePoolBytesForward
    LDA $00
    CMP $02
    BNE MoveStagePoolBytesForward
    BEQ WriteEncodedStageRecord

GrowStagePoolRecord:
    STA $04
    JSR FindStageRecord
    LDA #$F8
    SEC
    SBC $04
    STA $02
    LDA #$FF
    SBC #$00
    STA $03
    LDX #$00
    LDY $04

MoveStagePoolBytesBackward:
    LDA ($02,X)
    STA ($02),Y
    LDA $02
    BNE NextBackwardStagePoolByte
    DEC $03

NextBackwardStagePoolByte:
    DEC $02
    LDA $01
    CMP $03
    BNE MoveStagePoolBytesBackward
    LDA $00
    CMP $02
    BNE MoveStagePoolBytesBackward

WriteEncodedStageRecord:
    JSR FindStageRecord
    LDY #$00

CopyEncodedStageRecord:
    LDA a:DesignRecordBuffer,Y
    STA ($00),Y
    INY
    CPY a:DesignRecordBuffer
    BNE CopyEncodedStageRecord
    RTS

FindCellPreserveOutputIndex:
    STY $04
    JSR FindPreviousStageCell
    LDY $04
    RTS

EncodeFixedMarkerSlots:
    PHA
    LDA #$B0
    STA $05
    PLA

EncodeNextFixedMarker:
    PHA
    JSR FindCellPreserveOutputIndex
    STA a:DesignRecordBuffer,Y
    INY
    PLA
    DEX
    BNE EncodeNextFixedMarker
    RTS

FindPreviousStageCell:
    LDY $05
    BNE ScanPreviousStageCell
    LDA #$FF
    SEC
    RTS

ScanPreviousStageCell:
    DEC $05
    LDY $05
    CMP a:StageTerrain,Y
    BNE FindPreviousStageCell
    TYA
    CLC
    RTS

; Stage-selection path caps the one-based stage index at $32 (50 records). Level record pool starts at CPU $F600/file $3610; each record is size-prefixed, 13-byte header plus packed 4-bit RLE
FindStageRecord:
    LDY #$00
    LDA #<StageRecords
    STA $00
    LDA #>StageRecords
    STA $01
    LDX CurrentStage

CountDownStageRecord:
    DEX
    BNE AdvanceToNextStageRecord
    RTS

AdvanceToNextStageRecord:
    LDA ($00),Y
    CLC
    ADC $00
    STA $00
    BCC RepeatStageRecordSearch
    INC $01

RepeatStageRecordSearch:
    JMP CountDownStageRecord
