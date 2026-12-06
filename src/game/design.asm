; Original built-in DESIGN controls and cursor; $E135-$E3CC
; P1 A places; B cycles forward (with direction: backward); Select backward
; Start unwinds the native DESIGN call; P2 A+B clears the stage
; Direction handlers wrap columns 0..15 and rows 2..11
; Native write limits do not describe the offline Kit/Studio writer

RunNativeDesign:
    LDX #$00

CopyDesignCursorOam:
    LDA a:DesignCursorInitialOam,X
    STA a:$0280,X
    INX
    CPX #$20
    BNE CopyDesignCursorOam
    LDA #$01
    STA DesignMode
    LDA #$01
    STA TwoPlayerMode
    LDA #$01
    STA CurrentStage
    LDA #$07
    STA WorkPositionX
    LDA #$05
    STA WorkPositionY
    LDA #$00
    STA DesignBrushCode
    JSR ClearNametableTiles
    JSR LoadCurrentStageCells
    JSR DrawStageAndHud
    JSR UpdateDesignCursorPosition
    JSR UpdateDesignBrushOam

PollNativeDesign:
    JSR LoadCurrentStageCells
    JSR PublishDesignCursorOam
    LDA DesignActionLatch
    BNE WaitDesignButtonsRelease
    LDA DesignClearLatch
    BNE WaitDesignButtonsRelease
    LDA #$80
    STA $00
    LDY #$00

FindDesignButtonHandler:
    LDA Controller1Buttons
    AND $00
    BNE DispatchDesignButton
    INY
    INY
    LSR $00
    BCC FindDesignButtonHandler
    JMP CheckDesignClearChord

DispatchDesignButton:
    LDA a:DesignButtonHandlers,Y
    STA $00
    LDA a:DesignButtonHandlers+1,Y
    STA $01
    JSR CallDesignButtonHandler
    JMP CheckDesignClearChord

CallDesignButtonHandler:
    JMP ($00)

CheckDesignClearChord:
    LDA Controller2Buttons
    AND #$80
    BEQ WaitDesignButtonsRelease
    LDA Controller2Buttons
    AND #$40
    BEQ WaitDesignButtonsRelease
    JSR ClearDesignStage

WaitDesignButtonsRelease:
    LDA Controller1Buttons
    BNE PollNativeDesign
    LDA Controller2Buttons
    BNE PollNativeDesign
    LDA #$00
    STA DesignActionLatch
    LDA #$00
    STA DesignClearLatch
    JMP PollNativeDesign

DesignButtonHandlers:
    .addr PlaceDesignBrushCell
    .addr DesignNextCellType
    .addr DesignPreviousCellType
    .addr ExitNativeDesign
    .addr DesignMoveUp
    .addr DesignMoveDown
    .addr DesignMoveLeft
    .addr DesignMoveRight

ExitNativeDesign:
    LDA #$00
    STA DesignMode
    PLA
    PLA
    RTS

; These two native helpers are absent from the eight-entry DESIGN button table
; Keep the exact special case for stage index 1; do not infer a generic wrap rule
DesignIncrementStageUnused:
    LDX CurrentStage
    CPX #$01
    BNE DesignIncrementStageStore
    LDX #$00
DesignIncrementStageStore:
    INX
    STX CurrentStage
    LDA #$01
    STA DesignClearLatch
    JSR LoadCurrentStageCells
    JMP PrepareDesignStageSave

DesignDecrementStageUnused:
    LDX CurrentStage
    CPX #$01
    BNE DesignDecrementStageStore
    LDX #$02
DesignDecrementStageStore:
    DEX
    STX CurrentStage
    LDA #$01
    STA DesignClearLatch
    JSR LoadCurrentStageCells
    JMP PrepareDesignStageSave

ClearDesignStage:
    JSR LoadCurrentStageCells
    LDX #$00
    TXA

ClearDesignStageByte:
    STA a:StageCellBuffer,X
    INX
    BNE ClearDesignStageByte
    LDA #$01
    STA DesignClearLatch
    JMP PrepareDesignStageSave

DesignNextCellType:
    LDA Controller1Buttons
    AND #$0F
    BNE DesignPreviousCellType
    LDX DesignBrushCode
    CPX #$09
    BNE IncrementDesignCellType
    LDX #$FF

IncrementDesignCellType:
    INX
    CPX #$04
    BNE StoreNextDesignCellType
    INX

StoreNextDesignCellType:
    STX DesignBrushCode
    JMP UpdateDesignBrushOam

DesignPreviousCellType:
    LDX DesignBrushCode
    CPX #$00
    BNE DecrementDesignCellType
    LDX #$0A

DecrementDesignCellType:
    DEX
    CPX #$04
    BNE StorePreviousDesignCellType
    DEX

StorePreviousDesignCellType:
    STX DesignBrushCode
    JMP UpdateDesignBrushOam

UpdateDesignBrushOam:
    LDA DesignBrushCode
    BNE SelectDesignBrushDescriptor
    LDA #<DesignEmptyDescriptor
    STA $00
    LDA #>DesignEmptyDescriptor
    STA $01
    JMP CopyDesignBrushTiles

SelectDesignBrushDescriptor:
    LDA DesignBrushCode
    ASL A
    ASL A
    ASL A
    CLC
    ADC #<TerrainMetatileDescriptors
    STA $00
    LDA #>TerrainMetatileDescriptors
    ADC #$00
    STA $01

CopyDesignBrushTiles:
    LDY #$00
    LDA ($00),Y
    STA a:$0291
    INY
    LDA ($00),Y
    STA a:$0295
    INY
    LDA ($00),Y
    STA a:$0299
    INY
    LDA ($00),Y
    STA a:$029D
    LDX #$02
    LDA DesignBrushCode
    CMP #$08
    BCC SetDesignBrushPalette
    AND #$01
    TAX

SetDesignBrushPalette:
    TXA
    STA a:$0292
    STA a:$0296
    STA a:$029A
    STA a:$029E
    JSR DesignNoOperation
    JSR PublishHudValues
    LDA #$01
    STA DesignActionLatch
    RTS

DesignNoOperation:
    RTS

PlaceDesignBrushCell:
    JSR LoadCurrentStageCells
    JSR GetWorkStageCellPointer
    LDY #$00
    LDA ($00),Y
    STA DesignReplacedCell
    LDA DesignBrushCode
    STA ($00),Y
    LDA #$01
    STA DesignActionLatch

PrepareDesignStageSave:
    JSR GetCurrentBonusModeStep
    BNE CommitDesignStage
    LDA #$00
    STA a:$0642
    STA a:$0643
    STA a:$0644
    STA a:$0652
    STA a:$0653
    STA a:$0654

CommitDesignStage:
    JSR DrawStageAndHud
    JSR SaveDesignStage
    JSR DesignNoOperation
    JSR PublishHudValues
    RTS

DesignMoveUp:
    LDX WorkPositionY
    CPX #$02
    BNE DesignDecrementRow
    LDX #$0C

DesignDecrementRow:
    DEX
    STX WorkPositionY
    JMP UpdateDesignCursorPosition

DesignMoveDown:
    LDX WorkPositionY
    CPX #$0B
    BNE DesignIncrementRow
    LDX #$01

DesignIncrementRow:
    INX
    STX WorkPositionY
    JMP UpdateDesignCursorPosition

DesignMoveLeft:
    LDX WorkPositionX
    CPX #$00
    BNE DesignDecrementColumn
    LDX #$10

DesignDecrementColumn:
    DEX
    STX WorkPositionX
    JMP UpdateDesignCursorPosition

DesignMoveRight:
    LDX WorkPositionX
    CPX #$0F
    BNE DesignIncrementColumn
    LDX #$FF

DesignIncrementColumn:
    INX
    STX WorkPositionX
    JMP UpdateDesignCursorPosition

UpdateDesignCursorPosition:
    LDA WorkPositionX
    STA $40
    LDA WorkPositionY
    STA $42
    ASL $40
    ASL $42
    JSR DesignTileToScreenPixels
    STY a:$0280
    STX a:$0283
    STY a:$0290
    STX a:$0293
    INC $40
    JSR DesignTileToScreenPixels
    STY a:$0284
    STX a:$0287
    STY a:$0294
    STX a:$0297
    INC $42
    JSR DesignTileToScreenPixels
    STY a:$028C
    STX a:$028F
    STY a:$029C
    STX a:$029F
    DEC $40
    JSR DesignTileToScreenPixels
    STY a:$0288
    STX a:$028B
    STY a:$0298
    STX a:$029B
    DEC $42
    LDA #$01
    STA DesignActionLatch
    RTS

DesignTileToScreenPixels:
    JSR WorkTileToPixelCoordinates
    TYA
    CLC
    ADC #$20
    TAY
    RTS

GetWorkStageCellPointer:
    LDA WorkPositionY
    ASL A
    ASL A
    ASL A
    ASL A
    CLC
    ADC #$40
    CLC
    ADC WorkPositionX
    STA $00
    LDA #$06
    ADC #$00
    STA $01
    RTS

PublishDesignCursorOam:
    LDX #$00
    LDY #$00

CopyDesignCursorToOam:
    LDA a:$0280,Y
    STA a:OamBuffer,X
    INX
    INY
    CPY #$20
    BNE CopyDesignCursorToOam
    LDX #$FF
    INC $4D
    LDA $4D
    AND #$7F
    CMP #$40
    BCC SetDesignCursorBlink
    LDX #$20

SetDesignCursorBlink:
    STX a:$0281
    STX a:$0285
    STX a:$0289
    STX a:$028D
    RTS
DesignCursorInitialOam:
    .incbin "../../assets/generated/design-cursor-oam.bin"
