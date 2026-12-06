; Reset, the NMI frame service and its queued PPU packet header
; Native span: $C000-$C1AA

ResetEntry:
    JMP InitializeRamAfterReset  ; $C000: 4C 94 C0

; Original program credit/version bytes; private extraction
ProgramCredit:
    .incbin "assets/program-credit.bin"

WritePpuDataAndReturn:
    STA a:PPUDATA  ; $C026: 8D 07 20
    RTS  ; $C029: 60
    .res 6, $00  ; Reserved bytes before the native palette table

; Manifest-backed palette-base; original CPU $C030-$C04F
MainPaletteData:
    .incbin "assets/palette-base.bin", $0000, $0020

; Manifest-backed palette-stages; original CPU $C050-$C06F
StagePaletteData:
    .incbin "assets/palette-stages.bin", $0000, $0020

; Eighteen (button mask, read countdown) records, not an algorithmic demo
; Countdown zero underflows to 255 and therefore lasts 256 control reads
AttractInputProgram:
    .incbin "assets/attract-input-program.bin"

; Reset enters with no stack assumptions; clear zero page and runtime pages
InitializeRamAfterReset:
    LDX #$FF  ; $C094: A2 FF
    TXS  ; $C096: 9A
    LDA #$00  ; $C097: A9 00
    TAX  ; $C099: AA

ClearZeroPageLoop:
    STA $00,X  ; $C09A: 95 00
    INX  ; $C09C: E8
    CPX #$E8  ; $C09D: E0 E8
    BNE ClearZeroPageLoop  ; $C09F: D0 F9
    LDA #$00  ; $C0A1: A9 00
    TAX  ; $C0A3: AA

ClearRuntimePagesLoop:
    JSR ClearRuntimePagesAtX  ; $C0A4: 20 B0 C0
    STA a:DesignStageBuffer,X  ; $C0A7: 9D 00 05
    INX  ; $C0AA: E8
    BNE ClearRuntimePagesLoop  ; $C0AB: D0 F7
    JMP InitializeNewSession  ; $C0AD: 4C AB C1

; Called by reset with A=0; X selects one offset in each runtime page
ClearRuntimePagesAtX:
    STA a:PpuQueueBuffer,X  ; $C0B0: 9D 00 02
    STA a:$0300,X  ; $C0B3: 9D 00 03
    STA a:DesignRecordBuffer,X  ; $C0B6: 9D 00 04
    STA a:StageCellBuffer,X  ; $C0B9: 9D 00 06
    STA a:OamBuffer,X  ; $C0BC: 9D 00 07
    RTS  ; $C0BF: 60

; Save A/X/Y, upload OAM and pending PPU packets, then poll controllers
NmiInterrupt:
    STA NmiSavedA  ; $C0C0: 85 1C
    STX NmiSavedX  ; $C0C2: 86 1D
    STY NmiSavedY  ; $C0C4: 84 1E
    LDA #$00  ; $C0C6: A9 00
    STA a:OAMADDR  ; $C0C8: 8D 03 20
    LDA #$07  ; $C0CB: A9 07
    STA a:OAMDMA  ; $C0CD: 8D 14 40
    LDA #$00  ; $C0D0: A9 00
    STA NmiFramePending  ; $C0D2: 85 26
    LDA #$00  ; $C0D4: A9 00
    STA NmiPacketPtrLo  ; $C0D6: 85 14
    LDA #$02  ; $C0D8: A9 02
    STA NmiPacketPtrHi  ; $C0DA: 85 15
    LDY #$00  ; $C0DC: A0 00
    LDA (NmiPacketPtrLo),Y  ; $C0DE: B1 14
    BEQ PollControllersInNmi  ; $C0E0: F0 27
    LDA #$00  ; $C0E2: A9 00
    STA (NmiPacketPtrLo),Y  ; $C0E4: 91 14
    INY  ; $C0E6: C8

NextNmiPpuCommand:
    LDA (NmiPacketPtrLo),Y  ; $C0E7: B1 14
    TAX  ; $C0E9: AA
    AND #$C0  ; $C0EA: 29 C0
    BEQ ResetPpuQueueWriteIndex  ; $C0EC: F0 17
    CMP #$80  ; $C0EE: C9 80
    BEQ ReadNmiPpuWriteHeader  ; $C0F0: F0 03
    JMP ResetPpuQueueWriteIndex  ; $C0F2: 4C 05 C1

ReadNmiPpuWriteHeader:
    JSR ReadNmiPpuPacketHeader  ; $C0F5: 20 90 C1
    TAX  ; $C0F8: AA

CopyNmiPpuBytes:
    LDA (NmiPacketPtrLo),Y  ; $C0F9: B1 14
    JSR WritePpuDataAndReturn  ; $C0FB: 20 26 C0
    INY  ; $C0FE: C8
    DEX  ; $C0FF: CA
    BNE CopyNmiPpuBytes  ; $C100: D0 F7
    JMP NextNmiPpuCommand  ; $C102: 4C E7 C0

ResetPpuQueueWriteIndex:
    LDA #$01  ; $C105: A9 01
    STA PpuQueueWriteIndex  ; $C107: 85 27

PollControllersInNmi:
    LDA #$01  ; $C109: A9 01
    STA a:PAD1  ; $C10B: 8D 16 40
    LDA #$00  ; $C10E: A9 00
    STA a:PAD1  ; $C110: 8D 16 40
    LDX #$00  ; $C113: A2 00
    LDY #$08  ; $C115: A0 08

ReadController1Bit:
    TXA  ; $C117: 8A
    ASL A  ; $C118: 0A
    TAX  ; $C119: AA
    LDA a:PAD1  ; $C11A: AD 16 40
    AND #$01  ; $C11D: 29 01
    BEQ NextController1Bit  ; $C11F: F0 01
    INX  ; $C121: E8

NextController1Bit:
    DEY  ; $C122: 88
    BNE ReadController1Bit  ; $C123: D0 F2
    STX Controller1Buttons  ; $C125: 86 1A
    LDX #$00  ; $C127: A2 00
    LDY #$08  ; $C129: A0 08

ReadController2Bit:
    TXA  ; $C12B: 8A
    ASL A  ; $C12C: 0A
    TAX  ; $C12D: AA
    LDA a:PAD2  ; $C12E: AD 17 40
    AND #$01  ; $C131: 29 01
    BEQ NextController2Bit  ; $C133: F0 01
    INX  ; $C135: E8

NextController2Bit:
    DEY  ; $C136: 88
    BNE ReadController2Bit  ; $C137: D0 F2
    STX Controller2Buttons  ; $C139: 86 1B
    LDA ScreenShakePhase  ; $C13B: A5 CC
    BEQ AdvanceAudioInNmi  ; $C13D: F0 3E
    CMP #$02  ; $C13F: C9 02
    BEQ ReturnScreenShakeScroll  ; $C141: F0 1A
    LDX a:$0723  ; $C143: AE 23 07
    LDY a:$0720  ; $C146: AC 20 07
    INY  ; $C149: C8
    INY  ; $C14A: C8
    JSR SetPlayerOamPosition  ; $C14B: 20 FC DF
    DEC ScreenShakeY  ; $C14E: C6 CD
    DEC ScreenShakeY  ; $C150: C6 CD
    LDA ScreenShakeY  ; $C152: A5 CD
    CMP #$F9  ; $C154: C9 F9
    BNE ApplyScreenShakeScroll  ; $C156: D0 1B
    INC ScreenShakePhase  ; $C158: E6 CC
    JMP ApplyScreenShakeScroll  ; $C15A: 4C 73 C1

ReturnScreenShakeScroll:
    LDX a:$0723  ; $C15D: AE 23 07
    LDY a:$0720  ; $C160: AC 20 07
    DEY  ; $C163: 88
    JSR SetPlayerOamPosition  ; $C164: 20 FC DF
    INC ScreenShakeY  ; $C167: E6 CD
    LDA ScreenShakeY  ; $C169: A5 CD
    CMP #$FF  ; $C16B: C9 FF
    BNE ApplyScreenShakeScroll  ; $C16D: D0 04
    LDA #$00  ; $C16F: A9 00
    STA ScreenShakePhase  ; $C171: 85 CC

ApplyScreenShakeScroll:
    LDA #$00  ; $C173: A9 00
    STA a:PPUSCROLL  ; $C175: 8D 05 20
    LDA ScreenShakeY  ; $C178: A5 CD
    STA a:PPUSCROLL  ; $C17A: 8D 05 20

AdvanceAudioInNmi:
    JSR UpdatePulse1Stream  ; $C17D: 20 A7 F1
    JSR UpdatePulse2Stream  ; $C180: 20 F2 F1
    JSR UpdateTriangleStream  ; $C183: 20 3D F2
    JSR UpdateDrowningNoise  ; $C186: 20 A4 F2
    LDA NmiSavedA  ; $C189: A5 1C
    LDX NmiSavedX  ; $C18B: A6 1D
    LDY NmiSavedY  ; $C18D: A4 1E
    RTI  ; $C18F: 40

ReadNmiPpuPacketHeader:
    TXA  ; $C190: 8A
    AND #$3F  ; $C191: 29 3F
    STA NmiPacketLength  ; $C193: 85 1F
    INY  ; $C195: C8
    LDA (NmiPacketPtrLo),Y  ; $C196: B1 14
    PHA  ; $C198: 48
    INY  ; $C199: C8
    LDA (NmiPacketPtrLo),Y  ; $C19A: B1 14
    TAX  ; $C19C: AA
    PLA  ; $C19D: 68
    INY  ; $C19E: C8
    STA a:PPUADDR  ; $C19F: 8D 06 20
    STX a:PPUADDR  ; $C1A2: 8E 06 20
    JSR RestoreDefaultScroll  ; $C1A5: 20 83 EF
    LDA NmiPacketLength  ; $C1A8: A5 1F
    RTS  ; $C1AA: 60
