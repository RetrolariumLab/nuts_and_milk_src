; Stage/HUD rendering and marker allocation; $E3CD-$E944
; Eight-byte descriptors: four CHR tiles, replicated palette bits, three unused bytes
; Codes 0..3 draw terrain; 5/6 fruit, 7 spring, 8 enemy, 9 player allocate OAM
; Marker limits: three enemies, five fruit, two springs, one player, two markers per row
; The native initializer requires all four marker categories; invalid entries are rejected
; $40/$42 are 8-pixel tile coordinates, $10/$11 stage pointer, $16/$17 attribute pointer
; $12/$13 selects background; $18/$19 retains the marker descriptor
; $02-$0B are temporary OAM write pointers and are reused elsewhere

DrawStageAndHud:
    JSR HideAllSprites  ; $E3CD: 20 AA EF
    JSR BeginPpuDrawing  ; $E3D0: 20 6C EF
    LDA #$3F  ; $E3D3: A9 3F
    STA a:PPUADDR  ; $E3D5: 8D 06 20
    LDX #$00  ; $E3D8: A2 00
    STX a:PPUADDR  ; $E3DA: 8E 06 20
    LDX #$00  ; $E3DD: A2 00

UploadStageBasePalette:
    LDA a:MainPaletteData,X  ; $E3DF: BD 30 C0
    JSR WritePpuDataAndReturn  ; $E3E2: 20 26 C0
    INX  ; $E3E5: E8
    CPX #$20  ; $E3E6: E0 20
    BNE UploadStageBasePalette  ; $E3E8: D0 F5
    LDA #$3F  ; $E3EA: A9 3F
    STA a:PPUADDR  ; $E3EC: 8D 06 20
    LDX #$08  ; $E3EF: A2 08
    STX a:PPUADDR  ; $E3F1: 8E 06 20
    LDX CurrentStage  ; $E3F4: A6 20
    DEX  ; $E3F6: CA
    TXA  ; $E3F7: 8A
    AND #$03  ; $E3F8: 29 03
    ASL A  ; $E3FA: 0A
    ASL A  ; $E3FB: 0A
    ASL A  ; $E3FC: 0A
    TAX  ; $E3FD: AA
    LDY #$08  ; $E3FE: A0 08

UploadStagePaletteRow:
    LDA a:StagePaletteData,X  ; $E400: BD 50 C0
    JSR WritePpuDataAndReturn  ; $E403: 20 26 C0
    INX  ; $E406: E8
    DEY  ; $E407: 88
    BNE UploadStagePaletteRow  ; $E408: D0 F6
    LDA #$23  ; $E40A: A9 23
    STA a:PPUADDR  ; $E40C: 8D 06 20
    LDX #$C0  ; $E40F: A2 C0
    STX a:PPUADDR  ; $E411: 8E 06 20
    LDY #$40  ; $E414: A0 40

ClearStageAttributes:
    LDA #$00  ; $E416: A9 00
    JSR WritePpuDataAndReturn  ; $E418: 20 26 C0
    DEY  ; $E41B: 88
    BNE ClearStageAttributes  ; $E41C: D0 F8
    JSR RenderStageAndAllocateMarkers  ; $E41E: 20 C7 E5
    JSR ClearInvalidStagePrefixCells  ; $E421: 20 B3 E5
    LDA #$23  ; $E424: A9 23
    STA a:PPUADDR  ; $E426: 8D 06 20
    LDX #$80  ; $E429: A2 80
    STX a:PPUADDR  ; $E42B: 8E 06 20
    LDX #$20  ; $E42E: A2 20

DrawGroundTopBorder:
    LDA #$68  ; $E430: A9 68
    JSR WritePpuDataAndReturn  ; $E432: 20 26 C0
    DEX  ; $E435: CA
    BNE DrawGroundTopBorder  ; $E436: D0 F8
    LDX #$20  ; $E438: A2 20

DrawGroundBottomBorder:
    LDA #$78  ; $E43A: A9 78
    JSR WritePpuDataAndReturn  ; $E43C: 20 26 C0
    DEX  ; $E43F: CA
    BNE DrawGroundBottomBorder  ; $E440: D0 F8
    LDA #<StageScreenPackets  ; $E442: A9 86
    STA $00  ; $E444: 85 00
    LDA #>StageScreenPackets  ; $E446: A9 E4
    STA $01  ; $E448: 85 01
    JSR WritePpuPacketList  ; $E44A: 20 28 EC
    LDA TwoPlayerMode  ; $E44D: A5 E0
    BEQ SelectRoundOverlay  ; $E44F: F0 0B
    LDA #<(StageScreenPackets+71)  ; $E451: A9 CD
    STA $00  ; $E453: 85 00
    LDA #>(StageScreenPackets+71)  ; $E455: A9 E4
    STA $01  ; $E457: 85 01
    JSR WritePpuPacketList  ; $E459: 20 28 EC

SelectRoundOverlay:
    JSR GetCurrentBonusModeStep  ; $E45C: 20 62 C2
    BEQ DrawNormalRoundOverlay  ; $E45F: F0 0E
    LDA #<(StageScreenPackets+84)  ; $E461: A9 DA
    STA $00  ; $E463: 85 00
    LDA #>(StageScreenPackets+84)  ; $E465: A9 E4
    STA $01  ; $E467: 85 01
    JSR WritePpuPacketList  ; $E469: 20 28 EC
    JMP FinishStageHud  ; $E46C: 4C 7A E4

DrawNormalRoundOverlay:
    LDA #<(StageScreenPackets+152)  ; $E46F: A9 1E
    STA $00  ; $E471: 85 00
    LDA #>(StageScreenPackets+152)  ; $E473: A9 E5
    STA $01  ; $E475: 85 01
    JSR WritePpuPacketList  ; $E477: 20 28 EC

FinishStageHud:
    JSR RenderHudValues  ; $E47A: 20 69 C2
    JSR HideBonusEnemyTiles  ; $E47D: 20 45 D5
    JSR HideBonusSpringTiles  ; $E480: 20 E0 D1
    JMP EndPpuDrawing  ; $E483: 4C 76 EF
; Packet lists: HUD +0, player-two HUD +71, bonus +84, normal +152
StageScreenPackets:
    .incbin "assets/stage-screen-packets.bin"

RenderLivesTimerAndStage:
    LDX #$0E  ; $E544: A2 0E
    LDY #$05  ; $E546: A0 05
    LDA SpareLivesCounter  ; $E548: A5 22
    STA DecimalValueLo  ; $E54A: 85 B6
    LDA #$00  ; $E54C: A9 00
    STA DecimalValueHi  ; $E54E: 85 B7
    JSR RenderOneDecimalDigit  ; $E550: 20 29 C7
    LDX #$12  ; $E553: A2 12
    LDY #$05  ; $E555: A0 05
    LDA RoundTimerUnits  ; $E557: A5 21
    STA DecimalValueLo  ; $E559: 85 B6
    JSR RenderTwoDigitByte  ; $E55B: 20 AB E5
    LDX #$19  ; $E55E: A2 19
    LDY #$05  ; $E560: A0 05
    LDA CurrentStage  ; $E562: A5 20
    STA DecimalValueLo  ; $E564: 85 B6
    JSR RenderTwoDigitByte  ; $E566: 20 AB E5
    LDA BonusModeStep  ; $E569: A5 8F
    BEQ StageCountersReturn  ; $E56B: F0 0B
    LDX #$0E  ; $E56D: A2 0E
    LDY #$0F  ; $E56F: A0 0F
    LDA RoundTimerUnits  ; $E571: A5 21
    STA DecimalValueLo  ; $E573: 85 B6
    JSR RenderTwoDigitByte  ; $E575: 20 AB E5

StageCountersReturn:
    RTS  ; $E578: 60

RenderPlayerAndHighScores:
    LDX #$04  ; $E579: A2 04
    LDY #$03  ; $E57B: A0 03
    LDA PlayerOneScoreLo  ; $E57D: A5 B8
    STA DecimalValueLo  ; $E57F: 85 B6
    LDA PlayerOneScoreHi  ; $E581: A5 B9
    STA DecimalValueHi  ; $E583: 85 B7
    JSR RenderFourDecimalDigits  ; $E585: 20 0D C7
    LDX #$0E  ; $E588: A2 0E
    LDY #$03  ; $E58A: A0 03
    LDA HighScoreLo  ; $E58C: A5 BA
    STA DecimalValueLo  ; $E58E: 85 B6
    LDA HighScoreHi  ; $E590: A5 BB
    STA DecimalValueHi  ; $E592: 85 B7
    JSR RenderFourDecimalDigits  ; $E594: 20 0D C7
    LDA TwoPlayerMode  ; $E597: A5 E0
    BEQ HudScoresReturn  ; $E599: F0 0F
    LDX #$17  ; $E59B: A2 17
    LDY #$03  ; $E59D: A0 03
    LDA PlayerTwoScoreLo  ; $E59F: A5 BC
    STA DecimalValueLo  ; $E5A1: 85 B6
    LDA PlayerTwoScoreHi  ; $E5A3: A5 BD
    STA DecimalValueHi  ; $E5A5: 85 B7
    JSR RenderFourDecimalDigits  ; $E5A7: 20 0D C7

HudScoresReturn:
    RTS  ; $E5AA: 60

RenderTwoDigitByte:
    LDA #$00  ; $E5AB: A9 00
    STA DecimalValueHi  ; $E5AD: 85 B7
    JSR RenderTwoDecimalDigits  ; $E5AF: 20 1B C7
    RTS  ; $E5B2: 60

ClearInvalidStagePrefixCells:
    LDX #$00  ; $E5B3: A2 00

CheckStagePrefixCell:
    LDA a:StageCellBuffer,X  ; $E5B5: BD 00 06
    CMP #$0A  ; $E5B8: C9 0A
    BCC AdvanceStagePrefixCell  ; $E5BA: 90 05
    LDA #$00  ; $E5BC: A9 00
    STA a:StageCellBuffer,X  ; $E5BE: 9D 00 06

AdvanceStagePrefixCell:
    INX  ; $E5C1: E8
    CPX #$D0  ; $E5C2: E0 D0
    BNE CheckStagePrefixCell  ; $E5C4: D0 EF
    RTS  ; $E5C6: 60

RenderStageAndAllocateMarkers:
    LDA #$40  ; $E5C7: A9 40
    STA $10  ; $E5C9: 85 10
    LDA #$06  ; $E5CB: A9 06
    STA $11  ; $E5CD: 85 11
    LDA #$C8  ; $E5CF: A9 C8
    STA $16  ; $E5D1: 85 16
    LDA #$23  ; $E5D3: A9 23
    STA $17  ; $E5D5: 85 17
    LDA #$40  ; $E5D7: A9 40
    STA $02  ; $E5D9: 85 02
    LDA #$07  ; $E5DB: A9 07
    STA $03  ; $E5DD: 85 03
    LDA #$90  ; $E5DF: A9 90
    STA $04  ; $E5E1: 85 04
    LDA #$07  ; $E5E3: A9 07
    STA $05  ; $E5E5: 85 05
    LDA #$E0  ; $E5E7: A9 E0
    STA $06  ; $E5E9: 85 06
    LDA #$07  ; $E5EB: A9 07
    STA $07  ; $E5ED: 85 07
    LDA #$C6  ; $E5EF: A9 C6
    STA $08  ; $E5F1: 85 08
    LDA #$00  ; $E5F3: A9 00
    STA $09  ; $E5F5: 85 09
    LDA #$00  ; $E5F7: A9 00
    STA StageEnemyCount  ; $E5F9: 85 2B
    STA StageFruitCount  ; $E5FB: 85 2C
    STA StageSpringCount  ; $E5FD: 85 2D
    STA StagePlayerCount  ; $E5FF: 85 2E
    LDX #$0C  ; $E601: A2 0C
    LDA #$00  ; $E603: A9 00

ClearRowMarkerCounts:
    STA $90,X  ; $E605: 95 90
    DEX  ; $E607: CA
    BPL ClearRowMarkerCounts  ; $E608: 10 FB
    LDA #$04  ; $E60A: A9 04
    STA $42  ; $E60C: 85 42
    LDA #$06  ; $E60E: A9 06
    STA $43  ; $E610: 85 43

RenderNextAttributeRow:
    LDA #$00  ; $E612: A9 00
    STA $40  ; $E614: 85 40
    LDA #$08  ; $E616: A9 08
    STA $41  ; $E618: 85 41

RenderNextAttributeBlock:
    JSR RenderFourCellAttributeBlock  ; $E61A: 20 58 E6
    INC $10  ; $E61D: E6 10
    INC $10  ; $E61F: E6 10
    LDA $40  ; $E621: A5 40
    CLC  ; $E623: 18
    ADC #$04  ; $E624: 69 04
    STA $40  ; $E626: 85 40
    DEC $41  ; $E628: C6 41
    BNE RenderNextAttributeBlock  ; $E62A: D0 EE
    LDA $10  ; $E62C: A5 10
    CLC  ; $E62E: 18
    ADC #$10  ; $E62F: 69 10
    STA $10  ; $E631: 85 10
    LDA $42  ; $E633: A5 42
    CLC  ; $E635: 18
    ADC #$04  ; $E636: 69 04
    STA $42  ; $E638: 85 42
    DEC $43  ; $E63A: C6 43
    BNE RenderNextAttributeRow  ; $E63C: D0 D4
    LDA StageEnemyCount  ; $E63E: A5 2B
    BEQ FlagMissingStageMarker  ; $E640: F0 11
    LDA StageFruitCount  ; $E642: A5 2C
    BEQ FlagMissingStageMarker  ; $E644: F0 0D
    LDA StageSpringCount  ; $E646: A5 2D
    BEQ FlagMissingStageMarker  ; $E648: F0 09
    LDA StagePlayerCount  ; $E64A: A5 2E
    BEQ FlagMissingStageMarker  ; $E64C: F0 05
    LDA #$00  ; $E64E: A9 00
    STA $0F  ; $E650: 85 0F
    RTS  ; $E652: 60

FlagMissingStageMarker:
    LDA #$01  ; $E653: A9 01
    STA $0F  ; $E655: 85 0F
    RTS  ; $E657: 60

RenderFourCellAttributeBlock:
    LDA #$00  ; $E658: A9 00
    STA $44  ; $E65A: 85 44
    LDY #$00  ; $E65C: A0 00
    LDA ($10),Y  ; $E65E: B1 10
    JSR RenderAndValidateStageCell  ; $E660: 20 C6 E6
    LDY #$00  ; $E663: A0 00
    STA ($10),Y  ; $E665: 91 10
    TXA  ; $E667: 8A
    AND #$03  ; $E668: 29 03
    ORA $44  ; $E66A: 05 44
    STA $44  ; $E66C: 85 44
    INC $40  ; $E66E: E6 40
    INC $40  ; $E670: E6 40
    LDY #$01  ; $E672: A0 01
    LDA ($10),Y  ; $E674: B1 10
    JSR RenderAndValidateStageCell  ; $E676: 20 C6 E6
    LDY #$01  ; $E679: A0 01
    STA ($10),Y  ; $E67B: 91 10
    TXA  ; $E67D: 8A
    AND #$0C  ; $E67E: 29 0C
    ORA $44  ; $E680: 05 44
    STA $44  ; $E682: 85 44
    INC $42  ; $E684: E6 42
    INC $42  ; $E686: E6 42
    LDY #$11  ; $E688: A0 11
    LDA ($10),Y  ; $E68A: B1 10
    JSR RenderAndValidateStageCell  ; $E68C: 20 C6 E6
    LDY #$11  ; $E68F: A0 11
    STA ($10),Y  ; $E691: 91 10
    TXA  ; $E693: 8A
    AND #$C0  ; $E694: 29 C0
    ORA $44  ; $E696: 05 44
    STA $44  ; $E698: 85 44
    DEC $40  ; $E69A: C6 40
    DEC $40  ; $E69C: C6 40
    LDY #$10  ; $E69E: A0 10
    LDA ($10),Y  ; $E6A0: B1 10
    JSR RenderAndValidateStageCell  ; $E6A2: 20 C6 E6
    LDY #$10  ; $E6A5: A0 10
    STA ($10),Y  ; $E6A7: 91 10
    TXA  ; $E6A9: 8A
    AND #$30  ; $E6AA: 29 30
    ORA $44  ; $E6AC: 05 44
    STA $44  ; $E6AE: 85 44
    DEC $42  ; $E6B0: C6 42
    DEC $42  ; $E6B2: C6 42
    LDA $17  ; $E6B4: A5 17
    STA a:PPUADDR  ; $E6B6: 8D 06 20
    LDA $16  ; $E6B9: A5 16
    STA a:PPUADDR  ; $E6BB: 8D 06 20
    LDA $44  ; $E6BE: A5 44
    JSR WritePpuDataAndReturn  ; $E6C0: 20 26 C0
    INC $16  ; $E6C3: E6 16
    RTS  ; $E6C5: 60

RenderAndValidateStageCell:
    AND #$0F  ; $E6C6: 29 0F
    STA $4E  ; $E6C8: 85 4E
    ASL A  ; $E6CA: 0A
    ASL A  ; $E6CB: 0A
    ASL A  ; $E6CC: 0A
    CLC  ; $E6CD: 18
    ADC #<TerrainMetatileDescriptors  ; $E6CE: 69 F5
    STA $12  ; $E6D0: 85 12
    STA $18  ; $E6D2: 85 18
    LDA #>TerrainMetatileDescriptors  ; $E6D4: A9 E8
    ADC #$00  ; $E6D6: 69 00
    STA $13  ; $E6D8: 85 13
    STA $19  ; $E6DA: 85 19
    LDA $4E  ; $E6DC: A5 4E
    CMP #$04  ; $E6DE: C9 04
    BCC DrawTerrainDescriptor  ; $E6E0: 90 08
    LDA #<TerrainMetatileDescriptors  ; $E6E2: A9 F5
    STA $12  ; $E6E4: 85 12
    LDA #>TerrainMetatileDescriptors  ; $E6E6: A9 E8
    STA $13  ; $E6E8: 85 13

DrawTerrainDescriptor:
    LDX $40  ; $E6EA: A6 40
    LDY $42  ; $E6EC: A4 42
    JSR SetPpuTileAddress  ; $E6EE: 20 45 E9
    LDY #$00  ; $E6F1: A0 00
    LDA ($12),Y  ; $E6F3: B1 12
    JSR WritePpuDataAndReturn  ; $E6F5: 20 26 C0
    INY  ; $E6F8: C8
    LDA ($12),Y  ; $E6F9: B1 12
    JSR WritePpuDataAndReturn  ; $E6FB: 20 26 C0
    LDX $40  ; $E6FE: A6 40
    LDY $42  ; $E700: A4 42
    INY  ; $E702: C8
    JSR SetPpuTileAddress  ; $E703: 20 45 E9
    LDY #$02  ; $E706: A0 02
    LDA ($12),Y  ; $E708: B1 12
    JSR WritePpuDataAndReturn  ; $E70A: 20 26 C0
    INY  ; $E70D: C8
    LDA ($12),Y  ; $E70E: B1 12
    JSR WritePpuDataAndReturn  ; $E710: 20 26 C0
    INY  ; $E713: C8
    LDA ($12),Y  ; $E714: B1 12
    STA $4F  ; $E716: 85 4F
    JSR AllocateStageMarker  ; $E718: 20 2A E7
    CPX #$00  ; $E71B: E0 00
    BEQ ReturnStageCellAndPalette  ; $E71D: F0 06
    LDA $9D  ; $E71F: A5 9D
    CMP $4E  ; $E721: C5 4E
    BNE RenderAndValidateStageCell  ; $E723: D0 A1

ReturnStageCellAndPalette:
    LDX $4F  ; $E725: A6 4F
    LDA $4E  ; $E727: A5 4E
    RTS  ; $E729: 60

AllocateStageMarker:
    LDA $4E  ; $E72A: A5 4E
    CMP #$05  ; $E72C: C9 05
    BNE CheckFruitBMarker  ; $E72E: D0 03
    JMP AllocateFruitMarker  ; $E730: 4C 96 E7

CheckFruitBMarker:
    CMP #$06  ; $E733: C9 06
    BNE CheckSpringMarker  ; $E735: D0 03
    JMP AllocateFruitMarker  ; $E737: 4C 96 E7

CheckSpringMarker:
    CMP #$07  ; $E73A: C9 07
    BNE CheckEnemyMarker  ; $E73C: D0 03
    JMP AllocateSpringMarker  ; $E73E: 4C BB E7

CheckEnemyMarker:
    CMP #$08  ; $E741: C9 08
    BNE CheckPlayerMarker  ; $E743: D0 03
    JMP AllocateEnemyMarker  ; $E745: 4C 52 E7

CheckPlayerMarker:
    CMP #$09  ; $E748: C9 09
    BNE ReturnPlainTerrainCell  ; $E74A: D0 03
    JMP AllocatePlayerMarker  ; $E74C: 4C 71 E8

ReturnPlainTerrainCell:
    LDX #$00  ; $E74F: A2 00
    RTS  ; $E751: 60

AllocateEnemyMarker:
    LDA StageEnemyCount  ; $E752: A5 2B
    CMP #$03  ; $E754: C9 03
    BNE CheckEnemyRowCapacity  ; $E756: D0 03
    JMP RejectStageMarker  ; $E758: 4C E0 E7

CheckEnemyRowCapacity:
    JSR GetRowMarkerCount  ; $E75B: 20 EB E7
    CMP #$02  ; $E75E: C9 02
    BNE AppendEnemyMarker  ; $E760: D0 03
    JMP RejectStageMarker  ; $E762: 4C E0 E7

AppendEnemyMarker:
    INC StageEnemyCount  ; $E765: E6 2B
    LDA $02  ; $E767: A5 02
    STA $0A  ; $E769: 85 0A
    LDA $03  ; $E76B: A5 03
    STA $0B  ; $E76D: 85 0B
    JSR AppendMarkerMetasprite  ; $E76F: 20 F5 E7
    LDA $0A  ; $E772: A5 0A
    STA $02  ; $E774: 85 02
    LDA $0B  ; $E776: A5 0B
    STA $03  ; $E778: 85 03
    LDY #$00  ; $E77A: A0 00
    LDA $42  ; $E77C: A5 42
    ASL A  ; $E77E: 0A
    ASL A  ; $E77F: 0A
    ASL A  ; $E780: 0A
    STA ($08),Y  ; $E781: 91 08
    LDY #$01  ; $E783: A0 01
    LDA $40  ; $E785: A5 40
    ASL A  ; $E787: 0A
    ASL A  ; $E788: 0A
    ASL A  ; $E789: 0A
    STA ($08),Y  ; $E78A: 91 08
    LDA $08  ; $E78C: A5 08
    CLC  ; $E78E: 18
    ADC #$02  ; $E78F: 69 02
    STA $08  ; $E791: 85 08
    JMP CountAcceptedRowMarker  ; $E793: 4C E3 E7

AllocateFruitMarker:
    LDA StageFruitCount  ; $E796: A5 2C
    CMP #$05  ; $E798: C9 05
    BEQ RejectStageMarker  ; $E79A: F0 44
    JSR GetRowMarkerCount  ; $E79C: 20 EB E7
    CMP #$02  ; $E79F: C9 02
    BEQ RejectStageMarker  ; $E7A1: F0 3D
    INC StageFruitCount  ; $E7A3: E6 2C
    LDA $04  ; $E7A5: A5 04
    STA $0A  ; $E7A7: 85 0A
    LDA $05  ; $E7A9: A5 05
    STA $0B  ; $E7AB: 85 0B
    JSR AppendMarkerMetasprite  ; $E7AD: 20 F5 E7
    LDA $0A  ; $E7B0: A5 0A
    STA $04  ; $E7B2: 85 04
    LDA $0B  ; $E7B4: A5 0B
    STA $05  ; $E7B6: 85 05
    JMP CountAcceptedRowMarker  ; $E7B8: 4C E3 E7

AllocateSpringMarker:
    LDA StageSpringCount  ; $E7BB: A5 2D
    CMP #$02  ; $E7BD: C9 02
    BEQ RejectStageMarker  ; $E7BF: F0 1F
    JSR GetRowMarkerCount  ; $E7C1: 20 EB E7
    CMP #$02  ; $E7C4: C9 02
    BEQ RejectStageMarker  ; $E7C6: F0 18
    INC StageSpringCount  ; $E7C8: E6 2D
    LDA $06  ; $E7CA: A5 06
    STA $0A  ; $E7CC: 85 0A
    LDA $07  ; $E7CE: A5 07
    STA $0B  ; $E7D0: 85 0B
    JSR AppendMarkerMetasprite  ; $E7D2: 20 F5 E7
    LDA $0A  ; $E7D5: A5 0A
    STA $06  ; $E7D7: 85 06
    LDA $0B  ; $E7D9: A5 0B
    STA $07  ; $E7DB: 85 07
    JMP CountAcceptedRowMarker  ; $E7DD: 4C E3 E7

RejectStageMarker:
    LDX #$01  ; $E7E0: A2 01
    RTS  ; $E7E2: 60

CountAcceptedRowMarker:
    JSR GetRowMarkerCount  ; $E7E3: 20 EB E7
    INC $90,X  ; $E7E6: F6 90
    LDX #$00  ; $E7E8: A2 00
    RTS  ; $E7EA: 60

GetRowMarkerCount:
    LDA $42  ; $E7EB: A5 42
    SEC  ; $E7ED: 38
    SBC #$04  ; $E7EE: E9 04
    LSR A  ; $E7F0: 4A
    TAX  ; $E7F1: AA
    LDA $90,X  ; $E7F2: B5 90
    RTS  ; $E7F4: 60

AppendMarkerMetasprite:
    JSR WorkTileToPixelCoordinates  ; $E7F5: 20 CF E8
    LDY #$00  ; $E7F8: A0 00
    STA ($0A),Y  ; $E7FA: 91 0A
    LDY #$03  ; $E7FC: A0 03
    TXA  ; $E7FE: 8A
    STA ($0A),Y  ; $E7FF: 91 0A
    INC $40  ; $E801: E6 40
    JSR WorkTileToPixelCoordinates  ; $E803: 20 CF E8
    LDY #$04  ; $E806: A0 04
    STA ($0A),Y  ; $E808: 91 0A
    LDY #$07  ; $E80A: A0 07
    TXA  ; $E80C: 8A
    STA ($0A),Y  ; $E80D: 91 0A
    INC $42  ; $E80F: E6 42
    JSR WorkTileToPixelCoordinates  ; $E811: 20 CF E8
    LDY #$08  ; $E814: A0 08
    STA ($0A),Y  ; $E816: 91 0A
    LDY #$0B  ; $E818: A0 0B
    TXA  ; $E81A: 8A
    STA ($0A),Y  ; $E81B: 91 0A
    DEC $40  ; $E81D: C6 40
    JSR WorkTileToPixelCoordinates  ; $E81F: 20 CF E8
    LDY #$0C  ; $E822: A0 0C
    STA ($0A),Y  ; $E824: 91 0A
    LDY #$0F  ; $E826: A0 0F
    TXA  ; $E828: 8A
    STA ($0A),Y  ; $E829: 91 0A
    DEC $42  ; $E82B: C6 42
    LDY #$00  ; $E82D: A0 00
    LDA ($18),Y  ; $E82F: B1 18
    LDY #$01  ; $E831: A0 01
    STA ($0A),Y  ; $E833: 91 0A
    LDY #$01  ; $E835: A0 01
    LDA ($18),Y  ; $E837: B1 18
    LDY #$05  ; $E839: A0 05
    STA ($0A),Y  ; $E83B: 91 0A
    LDY #$03  ; $E83D: A0 03
    LDA ($18),Y  ; $E83F: B1 18
    LDY #$09  ; $E841: A0 09
    STA ($0A),Y  ; $E843: 91 0A
    LDY #$02  ; $E845: A0 02
    LDA ($18),Y  ; $E847: B1 18
    LDY #$0D  ; $E849: A0 0D
    STA ($0A),Y  ; $E84B: 91 0A
    LDY #$04  ; $E84D: A0 04
    LDA ($18),Y  ; $E84F: B1 18
    AND #$03  ; $E851: 29 03
    LDY #$02  ; $E853: A0 02
    STA ($0A),Y  ; $E855: 91 0A
    LDY #$06  ; $E857: A0 06
    STA ($0A),Y  ; $E859: 91 0A
    LDY #$0A  ; $E85B: A0 0A
    STA ($0A),Y  ; $E85D: 91 0A
    LDY #$0E  ; $E85F: A0 0E
    STA ($0A),Y  ; $E861: 91 0A
    LDA $0A  ; $E863: A5 0A
    CLC  ; $E865: 18
    ADC #$10  ; $E866: 69 10
    STA $0A  ; $E868: 85 0A
    LDA $0B  ; $E86A: A5 0B
    ADC #$00  ; $E86C: 69 00
    STA $0B  ; $E86E: 85 0B
    RTS  ; $E870: 60

AllocatePlayerMarker:
    LDA StagePlayerCount  ; $E871: A5 2E
    BEQ CheckPlayerRowCapacity  ; $E873: F0 03
    JMP RejectStageMarker  ; $E875: 4C E0 E7

CheckPlayerRowCapacity:
    JSR GetRowMarkerCount  ; $E878: 20 EB E7
    CMP #$02  ; $E87B: C9 02
    BNE SetPlayerMarkerOam  ; $E87D: D0 03
    JMP RejectStageMarker  ; $E87F: 4C E0 E7

SetPlayerMarkerOam:
    INC StagePlayerCount  ; $E882: E6 2E
    JSR WorkTileToPixelCoordinates  ; $E884: 20 CF E8
    STA a:$0720  ; $E887: 8D 20 07
    STX a:$0723  ; $E88A: 8E 23 07
    INC $40  ; $E88D: E6 40
    JSR WorkTileToPixelCoordinates  ; $E88F: 20 CF E8
    STA a:$0724  ; $E892: 8D 24 07
    STX a:$0727  ; $E895: 8E 27 07
    INC $42  ; $E898: E6 42
    JSR WorkTileToPixelCoordinates  ; $E89A: 20 CF E8
    STA a:$0728  ; $E89D: 8D 28 07
    STX a:$072B  ; $E8A0: 8E 2B 07
    DEC $40  ; $E8A3: C6 40
    JSR WorkTileToPixelCoordinates  ; $E8A5: 20 CF E8
    STA a:$072C  ; $E8A8: 8D 2C 07
    STX a:$072F  ; $E8AB: 8E 2F 07
    DEC $42  ; $E8AE: C6 42
    LDA #$60  ; $E8B0: A9 60
    JSR SetPlayerOamTiles  ; $E8B2: 20 E8 DF
    LDA DesignMode  ; $E8B5: A5 8E
    BEQ SetPlayerMarkerPalette  ; $E8B7: F0 05
    LDA #$86  ; $E8B9: A9 86
    JSR SetPlayerOamTiles  ; $E8BB: 20 E8 DF

SetPlayerMarkerPalette:
    LDA #$01  ; $E8BE: A9 01
    STA a:$0722  ; $E8C0: 8D 22 07
    STA a:$0726  ; $E8C3: 8D 26 07
    STA a:$072A  ; $E8C6: 8D 2A 07
    STA a:$072E  ; $E8C9: 8D 2E 07
    JMP CountAcceptedRowMarker  ; $E8CC: 4C E3 E7

WorkTileToPixelCoordinates:
    LDA $40  ; $E8CF: A5 40
    ASL A  ; $E8D1: 0A
    ASL A  ; $E8D2: 0A
    ASL A  ; $E8D3: 0A
    TAX  ; $E8D4: AA
    LDA $42  ; $E8D5: A5 42
    ASL A  ; $E8D7: 0A
    ASL A  ; $E8D8: 0A
    ASL A  ; $E8D9: 0A
    TAY  ; $E8DA: A8
    RTS  ; $E8DB: 60

WorkPixelsToCellCoordinates:
    LDA WorkPositionX  ; $E8DC: A5 28
    LSR A  ; $E8DE: 4A
    LSR A  ; $E8DF: 4A
    LSR A  ; $E8E0: 4A
    LSR A  ; $E8E1: 4A
    STA WorkPositionX  ; $E8E2: 85 28
    LDA WorkPositionY  ; $E8E4: A5 29
    LSR A  ; $E8E6: 4A
    LSR A  ; $E8E7: 4A
    LSR A  ; $E8E8: 4A
    LSR A  ; $E8E9: 4A
    STA WorkPositionY  ; $E8EA: 85 29
    RTS  ; $E8EC: 60
DesignEmptyDescriptor:
    .incbin "assets/design-empty-descriptor.bin"

; Manifest-backed terrain-metatiles; original CPU $E8F5-$E914
TerrainMetatileDescriptors:
    .incbin "assets/terrain-metatiles.bin", $0000, $0020
; Six descriptors for codes 4..9; native DESIGN skips code 4, whose role remains unqualified
MarkerDescriptors:
    .incbin "assets/marker-descriptors.bin"
