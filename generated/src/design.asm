; Original built-in DESIGN controls and cursor; $E135-$E3CC
; P1 A places; B cycles forward (with direction: backward); Select backward
; Start unwinds the native DESIGN call; P2 A+B clears the stage
; Direction handlers wrap columns 0..15 and rows 2..11
; Native write limits do not describe the offline Kit/Studio writer

RunNativeDesign:
    LDX #$00  ; $E135: A2 00

CopyDesignCursorOam:
    LDA a:DesignCursorInitialOam,X  ; $E137: BD AD E3
    STA a:$0280,X  ; $E13A: 9D 80 02
    INX  ; $E13D: E8
    CPX #$20  ; $E13E: E0 20
    BNE CopyDesignCursorOam  ; $E140: D0 F5
    LDA #$01  ; $E142: A9 01
    STA DesignMode  ; $E144: 85 8E
    LDA #$01  ; $E146: A9 01
    STA TwoPlayerMode  ; $E148: 85 E0
    LDA #$01  ; $E14A: A9 01
    STA CurrentStage  ; $E14C: 85 20
    LDA #$07  ; $E14E: A9 07
    STA WorkPositionX  ; $E150: 85 28
    LDA #$05  ; $E152: A9 05
    STA WorkPositionY  ; $E154: 85 29
    LDA #$00  ; $E156: A9 00
    STA DesignBrushCode  ; $E158: 85 2A
    JSR ClearNametableTiles  ; $E15A: 20 4D EF
    JSR LoadCurrentStageCells  ; $E15D: 20 75 E9
    JSR DrawStageAndHud  ; $E160: 20 CD E3
    JSR UpdateDesignCursorPosition  ; $E163: 20 0F E3
    JSR UpdateDesignBrushOam  ; $E166: 20 41 E2

PollNativeDesign:
    JSR LoadCurrentStageCells  ; $E169: 20 75 E9
    JSR PublishDesignCursorOam  ; $E16C: 20 82 E3
    LDA DesignActionLatch  ; $E16F: A5 9E
    BNE WaitDesignButtonsRelease  ; $E171: D0 3B
    LDA DesignClearLatch  ; $E173: A5 9F
    BNE WaitDesignButtonsRelease  ; $E175: D0 37
    LDA #$80  ; $E177: A9 80
    STA $00  ; $E179: 85 00
    LDY #$00  ; $E17B: A0 00

FindDesignButtonHandler:
    LDA Controller1Buttons  ; $E17D: A5 1A
    AND $00  ; $E17F: 25 00
    BNE DispatchDesignButton  ; $E181: D0 09
    INY  ; $E183: C8
    INY  ; $E184: C8
    LSR $00  ; $E185: 46 00
    BCC FindDesignButtonHandler  ; $E187: 90 F4
    JMP CheckDesignClearChord  ; $E189: 4C 9F E1

DispatchDesignButton:
    LDA a:DesignButtonHandlers,Y  ; $E18C: B9 C1 E1
    STA $00  ; $E18F: 85 00
    LDA a:DesignButtonHandlers+1,Y  ; $E191: B9 C2 E1
    STA $01  ; $E194: 85 01
    JSR CallDesignButtonHandler  ; $E196: 20 9C E1
    JMP CheckDesignClearChord  ; $E199: 4C 9F E1

CallDesignButtonHandler:
    JMP ($00)  ; $E19C: 6C 00 00

CheckDesignClearChord:
    LDA Controller2Buttons  ; $E19F: A5 1B
    AND #$80  ; $E1A1: 29 80
    BEQ WaitDesignButtonsRelease  ; $E1A3: F0 09
    LDA Controller2Buttons  ; $E1A5: A5 1B
    AND #$40  ; $E1A7: 29 40
    BEQ WaitDesignButtonsRelease  ; $E1A9: F0 03
    JSR ClearDesignStage  ; $E1AB: 20 02 E2

WaitDesignButtonsRelease:
    LDA Controller1Buttons  ; $E1AE: A5 1A
    BNE PollNativeDesign  ; $E1B0: D0 B7
    LDA Controller2Buttons  ; $E1B2: A5 1B
    BNE PollNativeDesign  ; $E1B4: D0 B3
    LDA #$00  ; $E1B6: A9 00
    STA DesignActionLatch  ; $E1B8: 85 9E
    LDA #$00  ; $E1BA: A9 00
    STA DesignClearLatch  ; $E1BC: 85 9F
    JMP PollNativeDesign  ; $E1BE: 4C 69 E1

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
    LDA #$00  ; $E1D1: A9 00
    STA DesignMode  ; $E1D3: 85 8E
    PLA  ; $E1D5: 68
    PLA  ; $E1D6: 68
    RTS  ; $E1D7: 60

; These two native helpers are absent from the eight-entry DESIGN button table
; Keep the exact special case for stage index 1; do not infer a generic wrap rule
DesignIncrementStageUnused:
    LDX CurrentStage  ; $E1D8: A6 20
    CPX #$01  ; $E1DA: E0 01
    BNE DesignIncrementStageStore  ; $E1DC: D0 02
    LDX #$00  ; $E1DE: A2 00
DesignIncrementStageStore:
    INX  ; $E1E0: E8
    STX CurrentStage  ; $E1E1: 86 20
    LDA #$01  ; $E1E3: A9 01
    STA DesignClearLatch  ; $E1E5: 85 9F
    JSR LoadCurrentStageCells  ; $E1E7: 20 75 E9
    JMP PrepareDesignStageSave  ; $E1EA: 4C B1 E2

DesignDecrementStageUnused:
    LDX CurrentStage  ; $E1ED: A6 20
    CPX #$01  ; $E1EF: E0 01
    BNE DesignDecrementStageStore  ; $E1F1: D0 02
    LDX #$02  ; $E1F3: A2 02
DesignDecrementStageStore:
    DEX  ; $E1F5: CA
    STX CurrentStage  ; $E1F6: 86 20
    LDA #$01  ; $E1F8: A9 01
    STA DesignClearLatch  ; $E1FA: 85 9F
    JSR LoadCurrentStageCells  ; $E1FC: 20 75 E9
    JMP PrepareDesignStageSave  ; $E1FF: 4C B1 E2

ClearDesignStage:
    JSR LoadCurrentStageCells  ; $E202: 20 75 E9
    LDX #$00  ; $E205: A2 00
    TXA  ; $E207: 8A

ClearDesignStageByte:
    STA a:StageCellBuffer,X  ; $E208: 9D 00 06
    INX  ; $E20B: E8
    BNE ClearDesignStageByte  ; $E20C: D0 FA
    LDA #$01  ; $E20E: A9 01
    STA DesignClearLatch  ; $E210: 85 9F
    JMP PrepareDesignStageSave  ; $E212: 4C B1 E2

DesignNextCellType:
    LDA Controller1Buttons  ; $E215: A5 1A
    AND #$0F  ; $E217: 29 0F
    BNE DesignPreviousCellType  ; $E219: D0 13
    LDX DesignBrushCode  ; $E21B: A6 2A
    CPX #$09  ; $E21D: E0 09
    BNE IncrementDesignCellType  ; $E21F: D0 02
    LDX #$FF  ; $E221: A2 FF

IncrementDesignCellType:
    INX  ; $E223: E8
    CPX #$04  ; $E224: E0 04
    BNE StoreNextDesignCellType  ; $E226: D0 01
    INX  ; $E228: E8

StoreNextDesignCellType:
    STX DesignBrushCode  ; $E229: 86 2A
    JMP UpdateDesignBrushOam  ; $E22B: 4C 41 E2

DesignPreviousCellType:
    LDX DesignBrushCode  ; $E22E: A6 2A
    CPX #$00  ; $E230: E0 00
    BNE DecrementDesignCellType  ; $E232: D0 02
    LDX #$0A  ; $E234: A2 0A

DecrementDesignCellType:
    DEX  ; $E236: CA
    CPX #$04  ; $E237: E0 04
    BNE StorePreviousDesignCellType  ; $E239: D0 01
    DEX  ; $E23B: CA

StorePreviousDesignCellType:
    STX DesignBrushCode  ; $E23C: 86 2A
    JMP UpdateDesignBrushOam  ; $E23E: 4C 41 E2

UpdateDesignBrushOam:
    LDA DesignBrushCode  ; $E241: A5 2A
    BNE SelectDesignBrushDescriptor  ; $E243: D0 0B
    LDA #<DesignEmptyDescriptor  ; $E245: A9 ED
    STA $00  ; $E247: 85 00
    LDA #>DesignEmptyDescriptor  ; $E249: A9 E8
    STA $01  ; $E24B: 85 01
    JMP CopyDesignBrushTiles  ; $E24D: 4C 60 E2

SelectDesignBrushDescriptor:
    LDA DesignBrushCode  ; $E250: A5 2A
    ASL A  ; $E252: 0A
    ASL A  ; $E253: 0A
    ASL A  ; $E254: 0A
    CLC  ; $E255: 18
    ADC #<TerrainMetatileDescriptors  ; $E256: 69 F5
    STA $00  ; $E258: 85 00
    LDA #>TerrainMetatileDescriptors  ; $E25A: A9 E8
    ADC #$00  ; $E25C: 69 00
    STA $01  ; $E25E: 85 01

CopyDesignBrushTiles:
    LDY #$00  ; $E260: A0 00
    LDA ($00),Y  ; $E262: B1 00
    STA a:$0291  ; $E264: 8D 91 02
    INY  ; $E267: C8
    LDA ($00),Y  ; $E268: B1 00
    STA a:$0295  ; $E26A: 8D 95 02
    INY  ; $E26D: C8
    LDA ($00),Y  ; $E26E: B1 00
    STA a:$0299  ; $E270: 8D 99 02
    INY  ; $E273: C8
    LDA ($00),Y  ; $E274: B1 00
    STA a:$029D  ; $E276: 8D 9D 02
    LDX #$02  ; $E279: A2 02
    LDA DesignBrushCode  ; $E27B: A5 2A
    CMP #$08  ; $E27D: C9 08
    BCC SetDesignBrushPalette  ; $E27F: 90 03
    AND #$01  ; $E281: 29 01
    TAX  ; $E283: AA

SetDesignBrushPalette:
    TXA  ; $E284: 8A
    STA a:$0292  ; $E285: 8D 92 02
    STA a:$0296  ; $E288: 8D 96 02
    STA a:$029A  ; $E28B: 8D 9A 02
    STA a:$029E  ; $E28E: 8D 9E 02
    JSR DesignNoOperation  ; $E291: 20 9C E2
    JSR PublishHudValues  ; $E294: 20 70 C2
    LDA #$01  ; $E297: A9 01
    STA DesignActionLatch  ; $E299: 85 9E
    RTS  ; $E29B: 60

DesignNoOperation:
    RTS  ; $E29C: 60

PlaceDesignBrushCell:
    JSR LoadCurrentStageCells  ; $E29D: 20 75 E9
    JSR GetWorkStageCellPointer  ; $E2A0: 20 6D E3
    LDY #$00  ; $E2A3: A0 00
    LDA ($00),Y  ; $E2A5: B1 00
    STA DesignReplacedCell  ; $E2A7: 85 9D
    LDA DesignBrushCode  ; $E2A9: A5 2A
    STA ($00),Y  ; $E2AB: 91 00
    LDA #$01  ; $E2AD: A9 01
    STA DesignActionLatch  ; $E2AF: 85 9E

PrepareDesignStageSave:
    JSR GetCurrentBonusModeStep  ; $E2B1: 20 62 C2
    BNE CommitDesignStage  ; $E2B4: D0 14
    LDA #$00  ; $E2B6: A9 00
    STA a:$0642  ; $E2B8: 8D 42 06
    STA a:$0643  ; $E2BB: 8D 43 06
    STA a:$0644  ; $E2BE: 8D 44 06
    STA a:$0652  ; $E2C1: 8D 52 06
    STA a:$0653  ; $E2C4: 8D 53 06
    STA a:$0654  ; $E2C7: 8D 54 06

CommitDesignStage:
    JSR DrawStageAndHud  ; $E2CA: 20 CD E3
    JSR SaveDesignStage  ; $E2CD: 20 13 EA
    JSR DesignNoOperation  ; $E2D0: 20 9C E2
    JSR PublishHudValues  ; $E2D3: 20 70 C2
    RTS  ; $E2D6: 60

DesignMoveUp:
    LDX WorkPositionY  ; $E2D7: A6 29
    CPX #$02  ; $E2D9: E0 02
    BNE DesignDecrementRow  ; $E2DB: D0 02
    LDX #$0C  ; $E2DD: A2 0C

DesignDecrementRow:
    DEX  ; $E2DF: CA
    STX WorkPositionY  ; $E2E0: 86 29
    JMP UpdateDesignCursorPosition  ; $E2E2: 4C 0F E3

DesignMoveDown:
    LDX WorkPositionY  ; $E2E5: A6 29
    CPX #$0B  ; $E2E7: E0 0B
    BNE DesignIncrementRow  ; $E2E9: D0 02
    LDX #$01  ; $E2EB: A2 01

DesignIncrementRow:
    INX  ; $E2ED: E8
    STX WorkPositionY  ; $E2EE: 86 29
    JMP UpdateDesignCursorPosition  ; $E2F0: 4C 0F E3

DesignMoveLeft:
    LDX WorkPositionX  ; $E2F3: A6 28
    CPX #$00  ; $E2F5: E0 00
    BNE DesignDecrementColumn  ; $E2F7: D0 02
    LDX #$10  ; $E2F9: A2 10

DesignDecrementColumn:
    DEX  ; $E2FB: CA
    STX WorkPositionX  ; $E2FC: 86 28
    JMP UpdateDesignCursorPosition  ; $E2FE: 4C 0F E3

DesignMoveRight:
    LDX WorkPositionX  ; $E301: A6 28
    CPX #$0F  ; $E303: E0 0F
    BNE DesignIncrementColumn  ; $E305: D0 02
    LDX #$FF  ; $E307: A2 FF

DesignIncrementColumn:
    INX  ; $E309: E8
    STX WorkPositionX  ; $E30A: 86 28
    JMP UpdateDesignCursorPosition  ; $E30C: 4C 0F E3

UpdateDesignCursorPosition:
    LDA WorkPositionX  ; $E30F: A5 28
    STA $40  ; $E311: 85 40
    LDA WorkPositionY  ; $E313: A5 29
    STA $42  ; $E315: 85 42
    ASL $40  ; $E317: 06 40
    ASL $42  ; $E319: 06 42
    JSR DesignTileToScreenPixels  ; $E31B: 20 64 E3
    STY a:$0280  ; $E31E: 8C 80 02
    STX a:$0283  ; $E321: 8E 83 02
    STY a:$0290  ; $E324: 8C 90 02
    STX a:$0293  ; $E327: 8E 93 02
    INC $40  ; $E32A: E6 40
    JSR DesignTileToScreenPixels  ; $E32C: 20 64 E3
    STY a:$0284  ; $E32F: 8C 84 02
    STX a:$0287  ; $E332: 8E 87 02
    STY a:$0294  ; $E335: 8C 94 02
    STX a:$0297  ; $E338: 8E 97 02
    INC $42  ; $E33B: E6 42
    JSR DesignTileToScreenPixels  ; $E33D: 20 64 E3
    STY a:$028C  ; $E340: 8C 8C 02
    STX a:$028F  ; $E343: 8E 8F 02
    STY a:$029C  ; $E346: 8C 9C 02
    STX a:$029F  ; $E349: 8E 9F 02
    DEC $40  ; $E34C: C6 40
    JSR DesignTileToScreenPixels  ; $E34E: 20 64 E3
    STY a:$0288  ; $E351: 8C 88 02
    STX a:$028B  ; $E354: 8E 8B 02
    STY a:$0298  ; $E357: 8C 98 02
    STX a:$029B  ; $E35A: 8E 9B 02
    DEC $42  ; $E35D: C6 42
    LDA #$01  ; $E35F: A9 01
    STA DesignActionLatch  ; $E361: 85 9E
    RTS  ; $E363: 60

DesignTileToScreenPixels:
    JSR WorkTileToPixelCoordinates  ; $E364: 20 CF E8
    TYA  ; $E367: 98
    CLC  ; $E368: 18
    ADC #$20  ; $E369: 69 20
    TAY  ; $E36B: A8
    RTS  ; $E36C: 60

GetWorkStageCellPointer:
    LDA WorkPositionY  ; $E36D: A5 29
    ASL A  ; $E36F: 0A
    ASL A  ; $E370: 0A
    ASL A  ; $E371: 0A
    ASL A  ; $E372: 0A
    CLC  ; $E373: 18
    ADC #$40  ; $E374: 69 40
    CLC  ; $E376: 18
    ADC WorkPositionX  ; $E377: 65 28
    STA $00  ; $E379: 85 00
    LDA #$06  ; $E37B: A9 06
    ADC #$00  ; $E37D: 69 00
    STA $01  ; $E37F: 85 01
    RTS  ; $E381: 60

PublishDesignCursorOam:
    LDX #$00  ; $E382: A2 00
    LDY #$00  ; $E384: A0 00

CopyDesignCursorToOam:
    LDA a:$0280,Y  ; $E386: B9 80 02
    STA a:OamBuffer,X  ; $E389: 9D 00 07
    INX  ; $E38C: E8
    INY  ; $E38D: C8
    CPY #$20  ; $E38E: C0 20
    BNE CopyDesignCursorToOam  ; $E390: D0 F4
    LDX #$FF  ; $E392: A2 FF
    INC $4D  ; $E394: E6 4D
    LDA $4D  ; $E396: A5 4D
    AND #$7F  ; $E398: 29 7F
    CMP #$40  ; $E39A: C9 40
    BCC SetDesignCursorBlink  ; $E39C: 90 02
    LDX #$20  ; $E39E: A2 20

SetDesignCursorBlink:
    STX a:$0281  ; $E3A0: 8E 81 02
    STX a:$0285  ; $E3A3: 8E 85 02
    STX a:$0289  ; $E3A6: 8E 89 02
    STX a:$028D  ; $E3A9: 8E 8D 02
    RTS  ; $E3AC: 60
DesignCursorInitialOam:
    .incbin "assets/design-cursor-oam.bin"
