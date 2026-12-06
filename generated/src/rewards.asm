; Ending and extra-life presentations; $C7C8-$C9A0
; Extra-life art has four eight-byte variants, four palettes and XY/run triples
; The tile writer stops on zero, not on a fixed tile count

ShowEndingPresentation:
    LDA SkipEndingPresentation  ; $C7C8: A5 CF
    BNE EndingPresentationReturn  ; $C7CA: D0 56
    JSR ClearNametableTiles  ; $C7CC: 20 4D EF
    JSR HideAllSprites  ; $C7CF: 20 AA EF
    JSR BeginPpuDrawing  ; $C7D2: 20 6C EF
    LDA #<EndingPackets  ; $C7D5: A9 23
    STA $00  ; $C7D7: 85 00
    LDA #>EndingPackets  ; $C7D9: A9 C8
    STA $01  ; $C7DB: 85 01
    JSR WritePpuPacketList  ; $C7DD: 20 28 EC
    LDX #$84  ; $C7E0: A2 84
    LDY #$70  ; $C7E2: A0 70
    JSR SetPlayerOamPosition  ; $C7E4: 20 FC DF
    LDA #$86  ; $C7E7: A9 86
    JSR SetPlayerOamTiles  ; $C7E9: 20 E8 DF
    LDA #$01  ; $C7EC: A9 01
    STA a:$0722  ; $C7EE: 8D 22 07
    STA a:$0726  ; $C7F1: 8D 26 07
    STA a:$072A  ; $C7F4: 8D 2A 07
    STA a:$072E  ; $C7F7: 8D 2E 07
    LDX #$7C  ; $C7FA: A2 7C
    LDY #$74  ; $C7FC: A0 74
    JSR DrawSingleRewardSprite  ; $C7FE: 20 83 CD
    LDX #$6C  ; $C801: A2 6C
    LDY #$70  ; $C803: A0 70
    JSR DrawGoalMetasprite  ; $C805: 20 4D CD
    LDA #$01  ; $C808: A9 01
    JSR BusyDelayUnits  ; $C80A: 20 0C C6
    JSR EndPpuDrawing  ; $C80D: 20 76 EF
    JSR InitInterleavedScoreAudio  ; $C810: 20 D4 F2
    JSR PlayTitleOrEndingTheme  ; $C813: 20 46 F0

WaitEndingTheme:
    LDA Pulse1Active  ; $C816: A5 34
    BNE WaitEndingTheme  ; $C818: D0 FC
    LDA #$04  ; $C81A: A9 04
    JSR BusyDelayUnits  ; $C81C: 20 0C C6
    JSR HideAllSprites  ; $C81F: 20 AA EF

EndingPresentationReturn:
    RTS  ; $C822: 60
EndingPackets:
    .incbin "assets/ending-packets.bin"

AwardExtraLife:
    LDA #$00  ; $C843: A9 00
    STA BonusModeStep  ; $C845: 85 8F
    JSR RenderHudValues  ; $C847: 20 69 C2
    JSR PublishAndWaitNmi  ; $C84A: 20 21 CD
    JSR BeginPpuDrawing  ; $C84D: 20 6C EF
    LDA #$3F  ; $C850: A9 3F
    STA a:PPUADDR  ; $C852: 8D 06 20
    LDX #$00  ; $C855: A2 00
    STX a:PPUADDR  ; $C857: 8E 06 20
    LDA #$04  ; $C85A: A9 04
    STA $44  ; $C85C: 85 44

SelectExtraLifePalette:
    LDA CurrentStage  ; $C85E: A5 20
    AND #$03  ; $C860: 29 03
    ASL A  ; $C862: 0A
    ASL A  ; $C863: 0A
    TAX  ; $C864: AA
    LDY #$04  ; $C865: A0 04

WriteExtraLifePalette:
    LDA a:ExtraLifePalettes,X  ; $C867: BD 51 C9
    JSR WritePpuDataAndReturn  ; $C86A: 20 26 C0
    INX  ; $C86D: E8
    DEY  ; $C86E: 88
    BNE WriteExtraLifePalette  ; $C86F: D0 F6
    DEC $44  ; $C871: C6 44
    BNE SelectExtraLifePalette  ; $C873: D0 E9
    LDA #$20  ; $C875: A9 20
    STA a:PPUADDR  ; $C877: 8D 06 20
    LDX #$C0  ; $C87A: A2 C0
    STX a:PPUADDR  ; $C87C: 8E 06 20
    LDY #$18  ; $C87F: A0 18

ClearExtraLifeRow:
    LDX #$20  ; $C881: A2 20

ClearExtraLifeTile:
    LDA #$20  ; $C883: A9 20
    JSR WritePpuDataAndReturn  ; $C885: 20 26 C0
    DEX  ; $C888: CA
    BNE ClearExtraLifeTile  ; $C889: D0 F8
    DEY  ; $C88B: 88
    BNE ClearExtraLifeRow  ; $C88C: D0 F3
    LDA #$00  ; $C88E: A9 00
    STA $44  ; $C890: 85 44
    LDA CurrentStage  ; $C892: A5 20
    AND #$03  ; $C894: 29 03
    ASL A  ; $C896: 0A
    ASL A  ; $C897: 0A
    ASL A  ; $C898: 0A
    STA $45  ; $C899: 85 45

ReadExtraLifeLayout:
    LDY $44  ; $C89B: A4 44
    LDA a:ExtraLifeLayout,Y  ; $C89D: B9 61 C9
    STA $40  ; $C8A0: 85 40
    BEQ FinishExtraLifePresentation  ; $C8A2: F0 6A
    LDA a:ExtraLifeLayout+1,Y  ; $C8A4: B9 62 C9
    STA $42  ; $C8A7: 85 42
    LDA a:ExtraLifeLayout+2,Y  ; $C8A9: B9 63 C9
    STA $46  ; $C8AC: 85 46

DrawExtraLifeArtPair:
    LDX $40  ; $C8AE: A6 40
    LDY $42  ; $C8B0: A4 42
    JSR ComputePpuTileAddress  ; $C8B2: 20 53 E9
    LDA $00  ; $C8B5: A5 00
    STA $02  ; $C8B7: 85 02
    LDA $01  ; $C8B9: A5 01
    STA $03  ; $C8BB: 85 03
    LDA #<ExtraLifeTiles  ; $C8BD: A9 31
    STA $00  ; $C8BF: 85 00
    LDA #>ExtraLifeTiles  ; $C8C1: A9 C9
    STA $01  ; $C8C3: 85 01
    LDA $00  ; $C8C5: A5 00
    CLC  ; $C8C7: 18
    ADC $45  ; $C8C8: 65 45
    STA $00  ; $C8CA: 85 00
    LDA $01  ; $C8CC: A5 01
    ADC #$00  ; $C8CE: 69 00
    STA $01  ; $C8D0: 85 01
    JSR WriteZeroTerminatedTiles  ; $C8D2: 20 89 C9
    LDX $40  ; $C8D5: A6 40
    LDY $42  ; $C8D7: A4 42
    INY  ; $C8D9: C8
    JSR ComputePpuTileAddress  ; $C8DA: 20 53 E9
    LDA $00  ; $C8DD: A5 00
    STA $02  ; $C8DF: 85 02
    LDA $01  ; $C8E1: A5 01
    STA $03  ; $C8E3: 85 03
    LDA #<(ExtraLifeTiles+4)  ; $C8E5: A9 35
    STA $00  ; $C8E7: 85 00
    LDA #>(ExtraLifeTiles+4)  ; $C8E9: A9 C9
    STA $01  ; $C8EB: 85 01
    LDA $00  ; $C8ED: A5 00
    CLC  ; $C8EF: 18
    ADC $45  ; $C8F0: 65 45
    STA $00  ; $C8F2: 85 00
    LDA $01  ; $C8F4: A5 01
    ADC #$00  ; $C8F6: 69 00
    STA $01  ; $C8F8: 85 01
    JSR WriteZeroTerminatedTiles  ; $C8FA: 20 89 C9
    INC $40  ; $C8FD: E6 40
    INC $40  ; $C8FF: E6 40
    DEC $46  ; $C901: C6 46
    BNE DrawExtraLifeArtPair  ; $C903: D0 A9
    INC $44  ; $C905: E6 44
    INC $44  ; $C907: E6 44
    INC $44  ; $C909: E6 44
    JMP ReadExtraLifeLayout  ; $C90B: 4C 9B C8

FinishExtraLifePresentation:
    LDA #$01  ; $C90E: A9 01
    JSR BusyDelayUnits  ; $C910: 20 0C C6
    JSR EndPpuDrawing  ; $C913: 20 76 EF
    JSR PlayExtraLifeTheme  ; $C916: 20 64 F0
    LDA #$14  ; $C919: A9 14
    JSR BusyDelayUnits  ; $C91B: 20 0C C6
    LDX SpareLivesCounter  ; $C91E: A6 22
    CPX #$09  ; $C920: E0 09
    BEQ StoreExtraLifeCount  ; $C922: F0 01
    INX  ; $C924: E8

StoreExtraLifeCount:
    STX SpareLivesCounter  ; $C925: 86 22
    LDA ActivePlayer  ; $C927: A5 E1
    BNE StorePlayerTwoExtraLife  ; $C929: D0 03
    STX PlayerOneSpareLives  ; $C92B: 86 BE
    RTS  ; $C92D: 60

StorePlayerTwoExtraLife:
    STX PlayerTwoSpareLives  ; $C92E: 86 BF
    RTS  ; $C930: 60
ExtraLifeTiles:
    .incbin "assets/extra-life-tiles.bin"
ExtraLifePalettes:
    .incbin "assets/extra-life-palettes.bin"
ExtraLifeLayout:
    .incbin "assets/extra-life-layout.bin"

WriteZeroTerminatedTiles:
    LDA $03  ; $C989: A5 03
    STA a:PPUADDR  ; $C98B: 8D 06 20
    LDA $02  ; $C98E: A5 02
    STA a:PPUADDR  ; $C990: 8D 06 20
    LDY #$00  ; $C993: A0 00

WriteNextZeroTerminatedTile:
    LDA ($00),Y  ; $C995: B1 00
    BEQ ZeroTerminatedTilesReturn  ; $C997: F0 07
    JSR WritePpuDataAndReturn  ; $C999: 20 26 C0
    INY  ; $C99C: C8
    JMP WriteNextZeroTerminatedTile  ; $C99D: 4C 95 C9

ZeroTerminatedTilesReturn:
    RTS  ; $C9A0: 60
