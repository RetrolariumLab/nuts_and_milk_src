; Title/menu and attract initialization; $EC73-$EF4C
; $A3-$A5 are a title-only idle countdown (also reused by actor code)
; Title choices encode player count and initial hard-loop selection

ShowTitleMenu:
    JSR HideAllSprites
    JSR ClearNametableTiles
    JSR BeginPpuDrawing
    LDA #$3F
    STA a:PPUADDR
    LDX #$00
    STX a:PPUADDR
    LDX #$00

WriteTitleBasePalette:
    LDA a:MainPaletteData,X
    JSR WritePpuDataAndReturn
    INX
    CPX #$20
    BNE WriteTitleBasePalette
    LDA #$3F
    STA a:PPUADDR
    LDX #$06
    STX a:PPUADDR
    LDA #$2A
    JSR WritePpuDataAndReturn
    LDA #$21
    JSR WritePpuDataAndReturn
    LDA #$3F
    STA a:PPUADDR
    LDX #$0D
    STX a:PPUADDR
    LDA #$26
    JSR WritePpuDataAndReturn
    LDA #$23
    STA a:PPUADDR
    LDX #$C0
    STX a:PPUADDR
    LDX #$20

WriteTitleTopAttributes:
    LDA #$55
    JSR WritePpuDataAndReturn
    DEX
    BNE WriteTitleTopAttributes
    LDX #$10

WriteTitleMiddleAttributes:
    LDA #$FF
    JSR WritePpuDataAndReturn
    DEX
    BNE WriteTitleMiddleAttributes
    LDX #$10

WriteTitleBottomAttributes:
    LDA #$5F
    JSR WritePpuDataAndReturn
    DEX
    BNE WriteTitleBottomAttributes
    LDA #<TitleScreenPackets
    STA $00
    LDA #>TitleScreenPackets
    STA $01
    JSR WritePpuPacketList
    JSR EndPpuDrawing
    JSR SilenceAllAudio
    LDA TitleVisitCycle
    BNE InitializeTitleSelection
    JSR InitInterleavedScoreAudio
    JSR PlayTitleOrEndingTheme

InitializeTitleSelection:
    LDA #$00
    STA AttractMode
    LDA #$04
    STA TitleIdleCounterHi
    LDA #$00
    STA TitleIdleCounterMid
    LDA #$00
    STA TitleIdleCounterLo
    LDA #$00
    STA ActivePlayer
    LDA TitleCursorY
    SEC
    SBC #$80
    LSR A
    LSR A
    LSR A
    LSR A
    STA TwoPlayerMode
    JSR DrawTitleCursor
    LDA #$01
    STA NmiFramePending

WaitTitleNmi:
    LDA NmiFramePending
    BNE WaitTitleNmi

WaitTitleButtonsRelease:
    LDA Controller1Buttons
    BNE WaitTitleButtonsRelease

PollTitleIdle:
    LDA TitleVisitCycle
    BNE CountTitleIdle
    LDA Pulse1Active
    BEQ StartAttractInputProgram
    JMP PollTitleButtons

CountTitleIdle:
    DEC TitleIdleCounterLo
    BNE PollTitleButtons
    DEC TitleIdleCounterMid
    BNE PollTitleButtons
    DEC TitleIdleCounterHi
    BNE PollTitleButtons

StartAttractInputProgram:
    LDA #$02
    STA AttractInputCursor
    LDA a:AttractInputProgram
    STA AttractInputButtons
    LDA a:AttractInputProgram+1
    STA AttractInputReadCountdown
    LDA #$00
    STA TwoPlayerMode
    LDA #$01
    STA AttractMode
    JSR HideAllSprites
    JSR SilenceAllAudio
    RTS

PollTitleButtons:
    JSR DrawTitleCursor
    LDA Controller1Buttons
    AND #$10
    BNE ConfirmTitleSelection
    LDA Controller1Buttons
    AND #$20
    BEQ PollTitleIdle
    LDY TwoPlayerMode
    LDX TitleCursorY
    CPY #$04
    BNE AdvanceTitleSelection
    LDY #$FF
    LDX #$70

AdvanceTitleSelection:
    TXA
    CLC
    ADC #$10
    STA TitleCursorY
    STA a:OamBuffer
    INY
    STY TwoPlayerMode

WaitTitleSelectRelease:
    LDA Controller1Buttons
    AND #$20
    BNE WaitTitleSelectRelease
    LDA #$04
    STA TitleIdleCounterHi
    JMP PollTitleIdle

ConfirmTitleSelection:
    JSR HideAllSprites
    JSR SilenceAllAudio
    LDA TwoPlayerMode
    CMP #$04
    BEQ EnterNativeDesign
    TAX
    LSR A
    STA TwoPlayerMode
    TXA
    AND #$01
    STA PlayerOneHardMode
    STA PlayerTwoHardMode
    LDA #$00
    STA AttractInputCursor
    LDA #$00
    STA AttractInputButtons
    LDA #$00
    STA AttractInputReadCountdown
    LDA #$00
    STA AttractMode
    LDA #$00
    STA PlayerOneScoreLo
    STA PlayerOneScoreHi
    STA PlayerTwoScoreLo
    STA PlayerTwoScoreHi
    RTS

EnterNativeDesign:
    JSR RunNativeDesign
    JMP ShowTitleMenu

DrawTitleCursor:
    LDA TitleCursorY
    STA a:OamBuffer
    LDA #$FE
    STA a:$0701
    LDA #$01
    STA a:$0702
    LDA #$38
    STA a:$0703
    RTS

; Manifest-backed title-screen; original CPU $EDDC-$EF4C
TitleScreenPackets:
    .incbin "../../assets/generated/title-screen.bin", $0000, $0171
