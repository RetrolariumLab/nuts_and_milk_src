; Stage/HUD rendering and marker allocation; $E3CD-$E944
; Eight-byte descriptors: four CHR tiles, replicated palette bits, three unused bytes
; Codes 0..3 draw terrain; 5/6 fruit, 7 spring, 8 enemy, 9 player allocate OAM
; Marker limits: three enemies, five fruit, two springs, one player, two markers per row
; The native initializer requires all four marker categories; invalid entries are rejected
; $40/$42 are 8-pixel tile coordinates, $10/$11 stage pointer, $16/$17 attribute pointer
; $12/$13 selects background; $18/$19 retains the marker descriptor
; $02-$0B are temporary OAM write pointers and are reused elsewhere

DrawStageAndHud:
    JSR HideAllSprites
    JSR BeginPpuDrawing
    LDA #$3F
    STA a:PPUADDR
    LDX #$00
    STX a:PPUADDR
    LDX #$00

UploadStageBasePalette:
    LDA a:MainPaletteData,X
    JSR WritePpuDataAndReturn
    INX
    CPX #$20
    BNE UploadStageBasePalette
    LDA #$3F
    STA a:PPUADDR
    LDX #$08
    STX a:PPUADDR
    LDX CurrentStage
    DEX
    TXA
    AND #$03
    ASL A
    ASL A
    ASL A
    TAX
    LDY #$08

UploadStagePaletteRow:
    LDA a:StagePaletteData,X
    JSR WritePpuDataAndReturn
    INX
    DEY
    BNE UploadStagePaletteRow
    LDA #$23
    STA a:PPUADDR
    LDX #$C0
    STX a:PPUADDR
    LDY #$40

ClearStageAttributes:
    LDA #$00
    JSR WritePpuDataAndReturn
    DEY
    BNE ClearStageAttributes
    JSR RenderStageAndAllocateMarkers
    JSR ClearInvalidStagePrefixCells
    LDA #$23
    STA a:PPUADDR
    LDX #$80
    STX a:PPUADDR
    LDX #$20

DrawGroundTopBorder:
    LDA #$68
    JSR WritePpuDataAndReturn
    DEX
    BNE DrawGroundTopBorder
    LDX #$20

DrawGroundBottomBorder:
    LDA #$78
    JSR WritePpuDataAndReturn
    DEX
    BNE DrawGroundBottomBorder
    LDA #<StageScreenPackets
    STA $00
    LDA #>StageScreenPackets
    STA $01
    JSR WritePpuPacketList
    LDA TwoPlayerMode
    BEQ SelectRoundOverlay
    LDA #<(StageScreenPackets+71)
    STA $00
    LDA #>(StageScreenPackets+71)
    STA $01
    JSR WritePpuPacketList

SelectRoundOverlay:
    JSR GetCurrentBonusModeStep
    BEQ DrawNormalRoundOverlay
    LDA #<(StageScreenPackets+84)
    STA $00
    LDA #>(StageScreenPackets+84)
    STA $01
    JSR WritePpuPacketList
    JMP FinishStageHud

DrawNormalRoundOverlay:
    LDA #<(StageScreenPackets+152)
    STA $00
    LDA #>(StageScreenPackets+152)
    STA $01
    JSR WritePpuPacketList

FinishStageHud:
    JSR RenderHudValues
    JSR HideBonusEnemyTiles
    JSR HideBonusSpringTiles
    JMP EndPpuDrawing
; Packet lists: HUD +0, player-two HUD +71, bonus +84, normal +152
StageScreenPackets:
    .incbin "../../assets/generated/stage-screen-packets.bin"

RenderLivesTimerAndStage:
    LDX #$0E
    LDY #$05
    LDA SpareLivesCounter
    STA DecimalValueLo
    LDA #$00
    STA DecimalValueHi
    JSR RenderOneDecimalDigit
    LDX #$12
    LDY #$05
    LDA RoundTimerUnits
    STA DecimalValueLo
    JSR RenderTwoDigitByte
    LDX #$19
    LDY #$05
    LDA CurrentStage
    STA DecimalValueLo
    JSR RenderTwoDigitByte
    LDA BonusModeStep
    BEQ StageCountersReturn
    LDX #$0E
    LDY #$0F
    LDA RoundTimerUnits
    STA DecimalValueLo
    JSR RenderTwoDigitByte

StageCountersReturn:
    RTS

RenderPlayerAndHighScores:
    LDX #$04
    LDY #$03
    LDA PlayerOneScoreLo
    STA DecimalValueLo
    LDA PlayerOneScoreHi
    STA DecimalValueHi
    JSR RenderFourDecimalDigits
    LDX #$0E
    LDY #$03
    LDA HighScoreLo
    STA DecimalValueLo
    LDA HighScoreHi
    STA DecimalValueHi
    JSR RenderFourDecimalDigits
    LDA TwoPlayerMode
    BEQ HudScoresReturn
    LDX #$17
    LDY #$03
    LDA PlayerTwoScoreLo
    STA DecimalValueLo
    LDA PlayerTwoScoreHi
    STA DecimalValueHi
    JSR RenderFourDecimalDigits

HudScoresReturn:
    RTS

RenderTwoDigitByte:
    LDA #$00
    STA DecimalValueHi
    JSR RenderTwoDecimalDigits
    RTS

ClearInvalidStagePrefixCells:
    LDX #$00

CheckStagePrefixCell:
    LDA a:StageCellBuffer,X
    CMP #$0A
    BCC AdvanceStagePrefixCell
    LDA #$00
    STA a:StageCellBuffer,X

AdvanceStagePrefixCell:
    INX
    CPX #$D0
    BNE CheckStagePrefixCell
    RTS

RenderStageAndAllocateMarkers:
    LDA #$40
    STA $10
    LDA #$06
    STA $11
    LDA #$C8
    STA $16
    LDA #$23
    STA $17
    LDA #$40
    STA $02
    LDA #$07
    STA $03
    LDA #$90
    STA $04
    LDA #$07
    STA $05
    LDA #$E0
    STA $06
    LDA #$07
    STA $07
    LDA #$C6
    STA $08
    LDA #$00
    STA $09
    LDA #$00
    STA StageEnemyCount
    STA StageFruitCount
    STA StageSpringCount
    STA StagePlayerCount
    LDX #$0C
    LDA #$00

ClearRowMarkerCounts:
    STA RowMarkerCounts,X
    DEX
    BPL ClearRowMarkerCounts
    LDA #$04
    STA $42
    LDA #$06
    STA $43

RenderNextAttributeRow:
    LDA #$00
    STA $40
    LDA #$08
    STA $41

RenderNextAttributeBlock:
    JSR RenderFourCellAttributeBlock
    INC $10
    INC $10
    LDA $40
    CLC
    ADC #$04
    STA $40
    DEC $41
    BNE RenderNextAttributeBlock
    LDA $10
    CLC
    ADC #$10
    STA $10
    LDA $42
    CLC
    ADC #$04
    STA $42
    DEC $43
    BNE RenderNextAttributeRow
    LDA StageEnemyCount
    BEQ FlagMissingStageMarker
    LDA StageFruitCount
    BEQ FlagMissingStageMarker
    LDA StageSpringCount
    BEQ FlagMissingStageMarker
    LDA StagePlayerCount
    BEQ FlagMissingStageMarker
    LDA #$00
    STA $0F
    RTS

FlagMissingStageMarker:
    LDA #$01
    STA $0F
    RTS

RenderFourCellAttributeBlock:
    LDA #$00
    STA $44
    LDY #$00
    LDA ($10),Y
    JSR RenderAndValidateStageCell
    LDY #$00
    STA ($10),Y
    TXA
    AND #$03
    ORA $44
    STA $44
    INC $40
    INC $40
    LDY #$01
    LDA ($10),Y
    JSR RenderAndValidateStageCell
    LDY #$01
    STA ($10),Y
    TXA
    AND #$0C
    ORA $44
    STA $44
    INC $42
    INC $42
    LDY #$11
    LDA ($10),Y
    JSR RenderAndValidateStageCell
    LDY #$11
    STA ($10),Y
    TXA
    AND #$C0
    ORA $44
    STA $44
    DEC $40
    DEC $40
    LDY #$10
    LDA ($10),Y
    JSR RenderAndValidateStageCell
    LDY #$10
    STA ($10),Y
    TXA
    AND #$30
    ORA $44
    STA $44
    DEC $42
    DEC $42
    LDA $17
    STA a:PPUADDR
    LDA $16
    STA a:PPUADDR
    LDA $44
    JSR WritePpuDataAndReturn
    INC $16
    RTS

RenderAndValidateStageCell:
    AND #$0F
    STA $4E
    ASL A
    ASL A
    ASL A
    CLC
    ADC #<TerrainMetatileDescriptors
    STA $12
    STA $18
    LDA #>TerrainMetatileDescriptors
    ADC #$00
    STA $13
    STA $19
    LDA $4E
    CMP #$04
    BCC DrawTerrainDescriptor
    LDA #<TerrainMetatileDescriptors
    STA $12
    LDA #>TerrainMetatileDescriptors
    STA $13

DrawTerrainDescriptor:
    LDX $40
    LDY $42
    JSR SetPpuTileAddress
    LDY #$00
    LDA ($12),Y
    JSR WritePpuDataAndReturn
    INY
    LDA ($12),Y
    JSR WritePpuDataAndReturn
    LDX $40
    LDY $42
    INY
    JSR SetPpuTileAddress
    LDY #$02
    LDA ($12),Y
    JSR WritePpuDataAndReturn
    INY
    LDA ($12),Y
    JSR WritePpuDataAndReturn
    INY
    LDA ($12),Y
    STA $4F
    JSR AllocateStageMarker
    CPX #$00
    BEQ ReturnStageCellAndPalette
    LDA DesignReplacedCell
    CMP $4E
    BNE RenderAndValidateStageCell

ReturnStageCellAndPalette:
    LDX $4F
    LDA $4E
    RTS

AllocateStageMarker:
    LDA $4E
    CMP #$05
    BNE CheckFruitBMarker
    JMP AllocateFruitMarker

CheckFruitBMarker:
    CMP #$06
    BNE CheckSpringMarker
    JMP AllocateFruitMarker

CheckSpringMarker:
    CMP #$07
    BNE CheckEnemyMarker
    JMP AllocateSpringMarker

CheckEnemyMarker:
    CMP #$08
    BNE CheckPlayerMarker
    JMP AllocateEnemyMarker

CheckPlayerMarker:
    CMP #$09
    BNE ReturnPlainTerrainCell
    JMP AllocatePlayerMarker

ReturnPlainTerrainCell:
    LDX #$00
    RTS

AllocateEnemyMarker:
    LDA StageEnemyCount
    CMP #$03
    BNE CheckEnemyRowCapacity
    JMP RejectStageMarker

CheckEnemyRowCapacity:
    JSR GetRowMarkerCount
    CMP #$02
    BNE AppendEnemyMarker
    JMP RejectStageMarker

AppendEnemyMarker:
    INC StageEnemyCount
    LDA $02
    STA $0A
    LDA $03
    STA $0B
    JSR AppendMarkerMetasprite
    LDA $0A
    STA $02
    LDA $0B
    STA $03
    LDY #$00
    LDA $42
    ASL A
    ASL A
    ASL A
    STA ($08),Y
    LDY #$01
    LDA $40
    ASL A
    ASL A
    ASL A
    STA ($08),Y
    LDA $08
    CLC
    ADC #$02
    STA $08
    JMP CountAcceptedRowMarker

AllocateFruitMarker:
    LDA StageFruitCount
    CMP #$05
    BEQ RejectStageMarker
    JSR GetRowMarkerCount
    CMP #$02
    BEQ RejectStageMarker
    INC StageFruitCount
    LDA $04
    STA $0A
    LDA $05
    STA $0B
    JSR AppendMarkerMetasprite
    LDA $0A
    STA $04
    LDA $0B
    STA $05
    JMP CountAcceptedRowMarker

AllocateSpringMarker:
    LDA StageSpringCount
    CMP #$02
    BEQ RejectStageMarker
    JSR GetRowMarkerCount
    CMP #$02
    BEQ RejectStageMarker
    INC StageSpringCount
    LDA $06
    STA $0A
    LDA $07
    STA $0B
    JSR AppendMarkerMetasprite
    LDA $0A
    STA $06
    LDA $0B
    STA $07
    JMP CountAcceptedRowMarker

RejectStageMarker:
    LDX #$01
    RTS

CountAcceptedRowMarker:
    JSR GetRowMarkerCount
    INC RowMarkerCounts,X
    LDX #$00
    RTS

GetRowMarkerCount:
    LDA $42
    SEC
    SBC #$04
    LSR A
    TAX
    LDA RowMarkerCounts,X
    RTS

AppendMarkerMetasprite:
    JSR WorkTileToPixelCoordinates
    LDY #$00
    STA ($0A),Y
    LDY #$03
    TXA
    STA ($0A),Y
    INC $40
    JSR WorkTileToPixelCoordinates
    LDY #$04
    STA ($0A),Y
    LDY #$07
    TXA
    STA ($0A),Y
    INC $42
    JSR WorkTileToPixelCoordinates
    LDY #$08
    STA ($0A),Y
    LDY #$0B
    TXA
    STA ($0A),Y
    DEC $40
    JSR WorkTileToPixelCoordinates
    LDY #$0C
    STA ($0A),Y
    LDY #$0F
    TXA
    STA ($0A),Y
    DEC $42
    LDY #$00
    LDA ($18),Y
    LDY #$01
    STA ($0A),Y
    LDY #$01
    LDA ($18),Y
    LDY #$05
    STA ($0A),Y
    LDY #$03
    LDA ($18),Y
    LDY #$09
    STA ($0A),Y
    LDY #$02
    LDA ($18),Y
    LDY #$0D
    STA ($0A),Y
    LDY #$04
    LDA ($18),Y
    AND #$03
    LDY #$02
    STA ($0A),Y
    LDY #$06
    STA ($0A),Y
    LDY #$0A
    STA ($0A),Y
    LDY #$0E
    STA ($0A),Y
    LDA $0A
    CLC
    ADC #$10
    STA $0A
    LDA $0B
    ADC #$00
    STA $0B
    RTS

AllocatePlayerMarker:
    LDA StagePlayerCount
    BEQ CheckPlayerRowCapacity
    JMP RejectStageMarker

CheckPlayerRowCapacity:
    JSR GetRowMarkerCount
    CMP #$02
    BNE SetPlayerMarkerOam
    JMP RejectStageMarker

SetPlayerMarkerOam:
    INC StagePlayerCount
    JSR WorkTileToPixelCoordinates
    STA a:$0720
    STX a:$0723
    INC $40
    JSR WorkTileToPixelCoordinates
    STA a:$0724
    STX a:$0727
    INC $42
    JSR WorkTileToPixelCoordinates
    STA a:$0728
    STX a:$072B
    DEC $40
    JSR WorkTileToPixelCoordinates
    STA a:$072C
    STX a:$072F
    DEC $42
    LDA #$60
    JSR SetPlayerOamTiles
    LDA DesignMode
    BEQ SetPlayerMarkerPalette
    LDA #$86
    JSR SetPlayerOamTiles

SetPlayerMarkerPalette:
    LDA #$01
    STA a:$0722
    STA a:$0726
    STA a:$072A
    STA a:$072E
    JMP CountAcceptedRowMarker

WorkTileToPixelCoordinates:
    LDA $40
    ASL A
    ASL A
    ASL A
    TAX
    LDA $42
    ASL A
    ASL A
    ASL A
    TAY
    RTS

WorkPixelsToCellCoordinates:
    LDA WorkPositionX
    LSR A
    LSR A
    LSR A
    LSR A
    STA WorkPositionX
    LDA WorkPositionY
    LSR A
    LSR A
    LSR A
    LSR A
    STA WorkPositionY
    RTS
DesignEmptyDescriptor:
    .incbin "../../assets/generated/design-empty-descriptor.bin"

; Manifest-backed terrain-metatiles; original CPU $E8F5-$E914
TerrainMetatileDescriptors:
    .incbin "../../assets/generated/terrain-metatiles.bin", $0000, $0020
; Six descriptors for codes 4..9; native DESIGN skips code 4, whose role remains unqualified
MarkerDescriptors:
    .incbin "../../assets/generated/marker-descriptors.bin"
