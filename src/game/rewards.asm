; Ending and extra-life presentations; $C7C8-$C9A0
; Extra-life art has four eight-byte variants, four palettes and XY/run triples
; The tile writer stops on zero, not on a fixed tile count

ShowEndingPresentation:
    LDA SkipEndingPresentation
    BNE EndingPresentationReturn
    JSR ClearNametableTiles
    JSR HideAllSprites
    JSR BeginPpuDrawing
    LDA #<EndingPackets
    STA $00
    LDA #>EndingPackets
    STA $01
    JSR WritePpuPacketList
    LDX #$84
    LDY #$70
    JSR SetPlayerOamPosition
    LDA #$86
    JSR SetPlayerOamTiles
    LDA #$01
    STA a:$0722
    STA a:$0726
    STA a:$072A
    STA a:$072E
    LDX #$7C
    LDY #$74
    JSR DrawSingleRewardSprite
    LDX #$6C
    LDY #$70
    JSR DrawGoalMetasprite
    LDA #$01
    JSR BusyDelayUnits
    JSR EndPpuDrawing
    JSR InitInterleavedScoreAudio
    JSR PlayTitleOrEndingTheme

WaitEndingTheme:
    LDA Pulse1Active
    BNE WaitEndingTheme
    LDA #$04
    JSR BusyDelayUnits
    JSR HideAllSprites

EndingPresentationReturn:
    RTS
EndingPackets:
    .incbin "../../assets/generated/ending-packets.bin"

AwardExtraLife:
    LDA #$00
    STA BonusModeStep
    JSR RenderHudValues
    JSR PublishAndWaitNmi
    JSR BeginPpuDrawing
    LDA #$3F
    STA a:PPUADDR
    LDX #$00
    STX a:PPUADDR
    LDA #$04
    STA $44

SelectExtraLifePalette:
    LDA CurrentStage
    AND #$03
    ASL A
    ASL A
    TAX
    LDY #$04

WriteExtraLifePalette:
    LDA a:ExtraLifePalettes,X
    JSR WritePpuDataAndReturn
    INX
    DEY
    BNE WriteExtraLifePalette
    DEC $44
    BNE SelectExtraLifePalette
    LDA #$20
    STA a:PPUADDR
    LDX #$C0
    STX a:PPUADDR
    LDY #$18

ClearExtraLifeRow:
    LDX #$20

ClearExtraLifeTile:
    LDA #$20
    JSR WritePpuDataAndReturn
    DEX
    BNE ClearExtraLifeTile
    DEY
    BNE ClearExtraLifeRow
    LDA #$00
    STA $44
    LDA CurrentStage
    AND #$03
    ASL A
    ASL A
    ASL A
    STA $45

ReadExtraLifeLayout:
    LDY $44
    LDA a:ExtraLifeLayout,Y
    STA $40
    BEQ FinishExtraLifePresentation
    LDA a:ExtraLifeLayout+1,Y
    STA $42
    LDA a:ExtraLifeLayout+2,Y
    STA $46

DrawExtraLifeArtPair:
    LDX $40
    LDY $42
    JSR ComputePpuTileAddress
    LDA $00
    STA $02
    LDA $01
    STA $03
    LDA #<ExtraLifeTiles
    STA $00
    LDA #>ExtraLifeTiles
    STA $01
    LDA $00
    CLC
    ADC $45
    STA $00
    LDA $01
    ADC #$00
    STA $01
    JSR WriteZeroTerminatedTiles
    LDX $40
    LDY $42
    INY
    JSR ComputePpuTileAddress
    LDA $00
    STA $02
    LDA $01
    STA $03
    LDA #<(ExtraLifeTiles+4)
    STA $00
    LDA #>(ExtraLifeTiles+4)
    STA $01
    LDA $00
    CLC
    ADC $45
    STA $00
    LDA $01
    ADC #$00
    STA $01
    JSR WriteZeroTerminatedTiles
    INC $40
    INC $40
    DEC $46
    BNE DrawExtraLifeArtPair
    INC $44
    INC $44
    INC $44
    JMP ReadExtraLifeLayout

FinishExtraLifePresentation:
    LDA #$01
    JSR BusyDelayUnits
    JSR EndPpuDrawing
    JSR PlayExtraLifeTheme
    LDA #$14
    JSR BusyDelayUnits
    LDX SpareLivesCounter
    CPX #$09
    BEQ StoreExtraLifeCount
    INX

StoreExtraLifeCount:
    STX SpareLivesCounter
    LDA ActivePlayer
    BNE StorePlayerTwoExtraLife
    STX PlayerOneSpareLives
    RTS

StorePlayerTwoExtraLife:
    STX PlayerTwoSpareLives
    RTS
ExtraLifeTiles:
    .incbin "../../assets/generated/extra-life-tiles.bin"
ExtraLifePalettes:
    .incbin "../../assets/generated/extra-life-palettes.bin"
ExtraLifeLayout:
    .incbin "../../assets/generated/extra-life-layout.bin"

WriteZeroTerminatedTiles:
    LDA $03
    STA a:PPUADDR
    LDA $02
    STA a:PPUADDR
    LDY #$00

WriteNextZeroTerminatedTile:
    LDA ($00),Y
    BEQ ZeroTerminatedTilesReturn
    JSR WritePpuDataAndReturn
    INY
    JMP WriteNextZeroTerminatedTile

ZeroTerminatedTilesReturn:
    RTS
