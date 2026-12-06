; Title/menu and attract initialization; $EC73-$EF4C
; $A3-$A5 are a title-only idle countdown (also reused by actor code)
; Title choices encode player count and initial hard-loop selection

ShowTitleMenu:
    JSR HideAllSprites  ; $EC73: 20 AA EF
    JSR ClearNametableTiles  ; $EC76: 20 4D EF
    JSR BeginPpuDrawing  ; $EC79: 20 6C EF
    LDA #$3F  ; $EC7C: A9 3F
    STA a:PPUADDR  ; $EC7E: 8D 06 20
    LDX #$00  ; $EC81: A2 00
    STX a:PPUADDR  ; $EC83: 8E 06 20
    LDX #$00  ; $EC86: A2 00

WriteTitleBasePalette:
    LDA a:MainPaletteData,X  ; $EC88: BD 30 C0
    JSR WritePpuDataAndReturn  ; $EC8B: 20 26 C0
    INX  ; $EC8E: E8
    CPX #$20  ; $EC8F: E0 20
    BNE WriteTitleBasePalette  ; $EC91: D0 F5
    LDA #$3F  ; $EC93: A9 3F
    STA a:PPUADDR  ; $EC95: 8D 06 20
    LDX #$06  ; $EC98: A2 06
    STX a:PPUADDR  ; $EC9A: 8E 06 20
    LDA #$2A  ; $EC9D: A9 2A
    JSR WritePpuDataAndReturn  ; $EC9F: 20 26 C0
    LDA #$21  ; $ECA2: A9 21
    JSR WritePpuDataAndReturn  ; $ECA4: 20 26 C0
    LDA #$3F  ; $ECA7: A9 3F
    STA a:PPUADDR  ; $ECA9: 8D 06 20
    LDX #$0D  ; $ECAC: A2 0D
    STX a:PPUADDR  ; $ECAE: 8E 06 20
    LDA #$26  ; $ECB1: A9 26
    JSR WritePpuDataAndReturn  ; $ECB3: 20 26 C0
    LDA #$23  ; $ECB6: A9 23
    STA a:PPUADDR  ; $ECB8: 8D 06 20
    LDX #$C0  ; $ECBB: A2 C0
    STX a:PPUADDR  ; $ECBD: 8E 06 20
    LDX #$20  ; $ECC0: A2 20

WriteTitleTopAttributes:
    LDA #$55  ; $ECC2: A9 55
    JSR WritePpuDataAndReturn  ; $ECC4: 20 26 C0
    DEX  ; $ECC7: CA
    BNE WriteTitleTopAttributes  ; $ECC8: D0 F8
    LDX #$10  ; $ECCA: A2 10

WriteTitleMiddleAttributes:
    LDA #$FF  ; $ECCC: A9 FF
    JSR WritePpuDataAndReturn  ; $ECCE: 20 26 C0
    DEX  ; $ECD1: CA
    BNE WriteTitleMiddleAttributes  ; $ECD2: D0 F8
    LDX #$10  ; $ECD4: A2 10

WriteTitleBottomAttributes:
    LDA #$5F  ; $ECD6: A9 5F
    JSR WritePpuDataAndReturn  ; $ECD8: 20 26 C0
    DEX  ; $ECDB: CA
    BNE WriteTitleBottomAttributes  ; $ECDC: D0 F8
    LDA #<TitleScreenPackets  ; $ECDE: A9 DC
    STA $00  ; $ECE0: 85 00
    LDA #>TitleScreenPackets  ; $ECE2: A9 ED
    STA $01  ; $ECE4: 85 01
    JSR WritePpuPacketList  ; $ECE6: 20 28 EC
    JSR EndPpuDrawing  ; $ECE9: 20 76 EF
    JSR SilenceAllAudio  ; $ECEC: 20 1B F3
    LDA TitleVisitCycle  ; $ECEF: A5 EB
    BNE InitializeTitleSelection  ; $ECF1: D0 06
    JSR InitInterleavedScoreAudio  ; $ECF3: 20 D4 F2
    JSR PlayTitleOrEndingTheme  ; $ECF6: 20 46 F0

InitializeTitleSelection:
    LDA #$00  ; $ECF9: A9 00
    STA AttractMode  ; $ECFB: 85 A7
    LDA #$04  ; $ECFD: A9 04
    STA $A3  ; $ECFF: 85 A3
    LDA #$00  ; $ED01: A9 00
    STA $A4  ; $ED03: 85 A4
    LDA #$00  ; $ED05: A9 00
    STA $A5  ; $ED07: 85 A5
    LDA #$00  ; $ED09: A9 00
    STA ActivePlayer  ; $ED0B: 85 E1
    LDA TitleCursorY  ; $ED0D: A5 2F
    SEC  ; $ED0F: 38
    SBC #$80  ; $ED10: E9 80
    LSR A  ; $ED12: 4A
    LSR A  ; $ED13: 4A
    LSR A  ; $ED14: 4A
    LSR A  ; $ED15: 4A
    STA TwoPlayerMode  ; $ED16: 85 E0
    JSR DrawTitleCursor  ; $ED18: 20 C7 ED
    LDA #$01  ; $ED1B: A9 01
    STA NmiFramePending  ; $ED1D: 85 26

WaitTitleNmi:
    LDA NmiFramePending  ; $ED1F: A5 26
    BNE WaitTitleNmi  ; $ED21: D0 FC

WaitTitleButtonsRelease:
    LDA Controller1Buttons  ; $ED23: A5 1A
    BNE WaitTitleButtonsRelease  ; $ED25: D0 FC

PollTitleIdle:
    LDA TitleVisitCycle  ; $ED27: A5 EB
    BNE CountTitleIdle  ; $ED29: D0 07
    LDA Pulse1Active  ; $ED2B: A5 34
    BEQ StartAttractInputProgram  ; $ED2D: F0 0F
    JMP PollTitleButtons  ; $ED2F: 4C 5B ED

CountTitleIdle:
    DEC $A5  ; $ED32: C6 A5
    BNE PollTitleButtons  ; $ED34: D0 25
    DEC $A4  ; $ED36: C6 A4
    BNE PollTitleButtons  ; $ED38: D0 21
    DEC $A3  ; $ED3A: C6 A3
    BNE PollTitleButtons  ; $ED3C: D0 1D

StartAttractInputProgram:
    LDA #$02  ; $ED3E: A9 02
    STA AttractInputCursor  ; $ED40: 85 A0
    LDA a:AttractInputProgram  ; $ED42: AD 70 C0
    STA AttractInputButtons  ; $ED45: 85 A1
    LDA a:AttractInputProgram+1  ; $ED47: AD 71 C0
    STA AttractInputReadCountdown  ; $ED4A: 85 A2
    LDA #$00  ; $ED4C: A9 00
    STA TwoPlayerMode  ; $ED4E: 85 E0
    LDA #$01  ; $ED50: A9 01
    STA AttractMode  ; $ED52: 85 A7
    JSR HideAllSprites  ; $ED54: 20 AA EF
    JSR SilenceAllAudio  ; $ED57: 20 1B F3
    RTS  ; $ED5A: 60

PollTitleButtons:
    JSR DrawTitleCursor  ; $ED5B: 20 C7 ED
    LDA Controller1Buttons  ; $ED5E: A5 1A
    AND #$10  ; $ED60: 29 10
    BNE ConfirmTitleSelection  ; $ED62: D0 2B
    LDA Controller1Buttons  ; $ED64: A5 1A
    AND #$20  ; $ED66: 29 20
    BEQ PollTitleIdle  ; $ED68: F0 BD
    LDY TwoPlayerMode  ; $ED6A: A4 E0
    LDX TitleCursorY  ; $ED6C: A6 2F
    CPY #$04  ; $ED6E: C0 04
    BNE AdvanceTitleSelection  ; $ED70: D0 04
    LDY #$FF  ; $ED72: A0 FF
    LDX #$70  ; $ED74: A2 70

AdvanceTitleSelection:
    TXA  ; $ED76: 8A
    CLC  ; $ED77: 18
    ADC #$10  ; $ED78: 69 10
    STA TitleCursorY  ; $ED7A: 85 2F
    STA a:OamBuffer  ; $ED7C: 8D 00 07
    INY  ; $ED7F: C8
    STY TwoPlayerMode  ; $ED80: 84 E0

WaitTitleSelectRelease:
    LDA Controller1Buttons  ; $ED82: A5 1A
    AND #$20  ; $ED84: 29 20
    BNE WaitTitleSelectRelease  ; $ED86: D0 FA
    LDA #$04  ; $ED88: A9 04
    STA $A3  ; $ED8A: 85 A3
    JMP PollTitleIdle  ; $ED8C: 4C 27 ED

ConfirmTitleSelection:
    JSR HideAllSprites  ; $ED8F: 20 AA EF
    JSR SilenceAllAudio  ; $ED92: 20 1B F3
    LDA TwoPlayerMode  ; $ED95: A5 E0
    CMP #$04  ; $ED97: C9 04
    BEQ EnterNativeDesign  ; $ED99: F0 26
    TAX  ; $ED9B: AA
    LSR A  ; $ED9C: 4A
    STA TwoPlayerMode  ; $ED9D: 85 E0
    TXA  ; $ED9F: 8A
    AND #$01  ; $EDA0: 29 01
    STA PlayerOneHardMode  ; $EDA2: 85 E8
    STA PlayerTwoHardMode  ; $EDA4: 85 E9
    LDA #$00  ; $EDA6: A9 00
    STA AttractInputCursor  ; $EDA8: 85 A0
    LDA #$00  ; $EDAA: A9 00
    STA AttractInputButtons  ; $EDAC: 85 A1
    LDA #$00  ; $EDAE: A9 00
    STA AttractInputReadCountdown  ; $EDB0: 85 A2
    LDA #$00  ; $EDB2: A9 00
    STA AttractMode  ; $EDB4: 85 A7
    LDA #$00  ; $EDB6: A9 00
    STA PlayerOneScoreLo  ; $EDB8: 85 B8
    STA PlayerOneScoreHi  ; $EDBA: 85 B9
    STA PlayerTwoScoreLo  ; $EDBC: 85 BC
    STA PlayerTwoScoreHi  ; $EDBE: 85 BD
    RTS  ; $EDC0: 60

EnterNativeDesign:
    JSR RunNativeDesign  ; $EDC1: 20 35 E1
    JMP ShowTitleMenu  ; $EDC4: 4C 73 EC

DrawTitleCursor:
    LDA TitleCursorY  ; $EDC7: A5 2F
    STA a:OamBuffer  ; $EDC9: 8D 00 07
    LDA #$FE  ; $EDCC: A9 FE
    STA a:$0701  ; $EDCE: 8D 01 07
    LDA #$01  ; $EDD1: A9 01
    STA a:$0702  ; $EDD3: 8D 02 07
    LDA #$38  ; $EDD6: A9 38
    STA a:$0703  ; $EDD8: 8D 03 07
    RTS  ; $EDDB: 60

; Manifest-backed title-screen; original CPU $EDDC-$EF4C
TitleScreenPackets:
    .incbin "assets/title-screen.bin", $0000, $0171
