; Reset, the NMI frame service and its queued PPU packet header
; Native span: $C000-$C1AA

ResetEntry:
    JMP InitializeRamAfterReset

; Original program credit/version bytes; private extraction
ProgramCredit:
    .incbin "../../assets/generated/program-credit.bin"

WritePpuDataAndReturn:
    STA a:PPUDATA
    RTS
    .res 6, $00  ; Reserved bytes before the native palette table

; Manifest-backed palette-base; original CPU $C030-$C04F
MainPaletteData:
    .incbin "../../assets/generated/palette-base.bin", $0000, $0020

; Manifest-backed palette-stages; original CPU $C050-$C06F
StagePaletteData:
    .incbin "../../assets/generated/palette-stages.bin", $0000, $0020

; Eighteen (button mask, read countdown) records, not an algorithmic demo
; Countdown zero underflows to 255 and therefore lasts 256 control reads
AttractInputProgram:
    .incbin "../../assets/generated/attract-input-program.bin"

; Reset enters with no stack assumptions; clear zero page and runtime pages
InitializeRamAfterReset:
    LDX #$FF
    TXS
    LDA #$00
    TAX

ClearZeroPageLoop:
    STA $00,X
    INX
    CPX #$E8
    BNE ClearZeroPageLoop
    LDA #$00
    TAX

ClearRuntimePagesLoop:
    JSR ClearRuntimePagesAtX
    STA a:DesignStageBuffer,X
    INX
    BNE ClearRuntimePagesLoop
    JMP InitializeNewSession

; Called by reset with A=0; X selects one offset in each runtime page
ClearRuntimePagesAtX:
    STA a:PpuQueueBuffer,X
    STA a:$0300,X
    STA a:DesignRecordBuffer,X
    STA a:StageCellBuffer,X
    STA a:OamBuffer,X
    RTS

; Save A/X/Y, upload OAM and pending PPU packets, then poll controllers
NmiInterrupt:
    STA NmiSavedA
    STX NmiSavedX
    STY NmiSavedY
    LDA #$00
    STA a:OAMADDR
    LDA #$07
    STA a:OAMDMA
    LDA #$00
    STA NmiFramePending
    LDA #$00
    STA NmiPacketPtrLo
    LDA #$02
    STA NmiPacketPtrHi
    LDY #$00
    LDA (NmiPacketPtrLo),Y
    BEQ PollControllersInNmi
    LDA #$00
    STA (NmiPacketPtrLo),Y
    INY

NextNmiPpuCommand:
    LDA (NmiPacketPtrLo),Y
    TAX
    AND #$C0
    BEQ ResetPpuQueueWriteIndex
    CMP #$80
    BEQ ReadNmiPpuWriteHeader
    JMP ResetPpuQueueWriteIndex

ReadNmiPpuWriteHeader:
    JSR ReadNmiPpuPacketHeader
    TAX

CopyNmiPpuBytes:
    LDA (NmiPacketPtrLo),Y
    JSR WritePpuDataAndReturn
    INY
    DEX
    BNE CopyNmiPpuBytes
    JMP NextNmiPpuCommand

ResetPpuQueueWriteIndex:
    LDA #$01
    STA PpuQueueWriteIndex

PollControllersInNmi:
    LDA #$01
    STA a:PAD1
    LDA #$00
    STA a:PAD1
    LDX #$00
    LDY #$08

ReadController1Bit:
    TXA
    ASL A
    TAX
    LDA a:PAD1
    AND #$01
    BEQ NextController1Bit
    INX

NextController1Bit:
    DEY
    BNE ReadController1Bit
    STX Controller1Buttons
    LDX #$00
    LDY #$08

ReadController2Bit:
    TXA
    ASL A
    TAX
    LDA a:PAD2
    AND #$01
    BEQ NextController2Bit
    INX

NextController2Bit:
    DEY
    BNE ReadController2Bit
    STX Controller2Buttons
    LDA ScreenShakePhase
    BEQ AdvanceAudioInNmi
    CMP #$02
    BEQ ReturnScreenShakeScroll
    LDX a:$0723
    LDY a:$0720
    INY
    INY
    JSR SetPlayerOamPosition
    DEC ScreenShakeY
    DEC ScreenShakeY
    LDA ScreenShakeY
    CMP #$F9
    BNE ApplyScreenShakeScroll
    INC ScreenShakePhase
    JMP ApplyScreenShakeScroll

ReturnScreenShakeScroll:
    LDX a:$0723
    LDY a:$0720
    DEY
    JSR SetPlayerOamPosition
    INC ScreenShakeY
    LDA ScreenShakeY
    CMP #$FF
    BNE ApplyScreenShakeScroll
    LDA #$00
    STA ScreenShakePhase

ApplyScreenShakeScroll:
    LDA #$00
    STA a:PPUSCROLL
    LDA ScreenShakeY
    STA a:PPUSCROLL

AdvanceAudioInNmi:
    JSR UpdatePulse1Stream
    JSR UpdatePulse2Stream
    JSR UpdateTriangleStream
    JSR UpdateDrowningNoise
    LDA NmiSavedA
    LDX NmiSavedX
    LDY NmiSavedY
    RTI

ReadNmiPpuPacketHeader:
    TXA
    AND #$3F
    STA NmiPacketLength
    INY
    LDA (NmiPacketPtrLo),Y
    PHA
    INY
    LDA (NmiPacketPtrLo),Y
    TAX
    PLA
    INY
    STA a:PPUADDR
    STX a:PPUADDR
    JSR RestoreDefaultScroll
    LDA NmiPacketLength
    RTS
