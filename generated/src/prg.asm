; Maintained ca65 source, bootstrapped from reviewed generic-003 facts.
; Do not regenerate over hand edits. Unannotated ranges remain explicit raw data.
; Native asset payloads are split through assets/manifest.json, never tracked here.

.setcpu "6502"

.include "src/hardware.inc"
.include "src/ram.inc"

.segment "PRG"

ResetEntry:
    JMP InitializeRamAfterReset            ; $C000: 4C 94 C0
    .incbin "assets/program-credit.bin", $0000, $0023
WritePpuDataAndReturn:
    STA a:PPUDATA                  ; $C026: 8D 07 20
    RTS                          ; $C029: 60
    .res $06, $00
MainPaletteData:
    .incbin "assets/palette-base.bin", $0000, $0020

; Manifest-backed palette-stages; original CPU $C050-$C06F.
StagePaletteData:
    .incbin "assets/palette-stages.bin", $0000, $0020
    .incbin "assets/attract-input-program.bin", $0000, $0024
InitializeRamAfterReset:
    LDX #$FF                     ; $C094: A2 FF
    TXS                          ; $C096: 9A
    LDA #$00                     ; $C097: A9 00
    TAX                          ; $C099: AA

ClearZeroPageLoop:
    STA $00,X                    ; $C09A: 95 00
    INX                          ; $C09C: E8
    CPX #$E8                     ; $C09D: E0 E8
    BNE ClearZeroPageLoop             ; $C09F: D0 F9
    LDA #$00                     ; $C0A1: A9 00
    TAX                          ; $C0A3: AA

ClearRuntimePagesLoop:
    JSR ClearRuntimePagesAtX            ; $C0A4: 20 B0 C0
    STA a:$0500,X                ; $C0A7: 9D 00 05
    INX                          ; $C0AA: E8
    BNE ClearRuntimePagesLoop             ; $C0AB: D0 F7
    JMP Func_B00_C1AB            ; $C0AD: 4C AB C1

; Called by reset with A=0; X selects one offset in each runtime page.
ClearRuntimePagesAtX:
    STA a:$0200,X                ; $C0B0: 9D 00 02
    STA a:$0300,X                ; $C0B3: 9D 00 03
    STA a:$0400,X                ; $C0B6: 9D 00 04
    STA a:$0600,X                ; $C0B9: 9D 00 06
    STA a:$0700,X                ; $C0BC: 9D 00 07
    RTS                          ; $C0BF: 60

; Save A/X/Y, upload OAM and pending PPU packets, then poll controllers.
NmiInterrupt:
    STA NmiSavedA                      ; $C0C0: 85 1C
    STX NmiSavedX                      ; $C0C2: 86 1D
    STY NmiSavedY                      ; $C0C4: 84 1E
    LDA #$00                     ; $C0C6: A9 00
    STA a:OAMADDR                  ; $C0C8: 8D 03 20
    LDA #$07                     ; $C0CB: A9 07
    STA a:OAMDMA                  ; $C0CD: 8D 14 40
    LDA #$00                     ; $C0D0: A9 00
    STA NmiFramePending                      ; $C0D2: 85 26
    LDA #$00                     ; $C0D4: A9 00
    STA NmiPacketPtrLo                      ; $C0D6: 85 14
    LDA #$02                     ; $C0D8: A9 02
    STA NmiPacketPtrHi                      ; $C0DA: 85 15
    LDY #$00                     ; $C0DC: A0 00
    LDA (NmiPacketPtrLo),Y                  ; $C0DE: B1 14
    BEQ PollControllersInNmi             ; $C0E0: F0 27
    LDA #$00                     ; $C0E2: A9 00
    STA (NmiPacketPtrLo),Y                  ; $C0E4: 91 14
    INY                          ; $C0E6: C8

NextNmiPpuCommand:
    LDA (NmiPacketPtrLo),Y                  ; $C0E7: B1 14
    TAX                          ; $C0E9: AA
    AND #$C0                     ; $C0EA: 29 C0
    BEQ MarkPpuQueueComplete             ; $C0EC: F0 17
    CMP #$80                     ; $C0EE: C9 80
    BEQ ReadNmiPpuWriteHeader             ; $C0F0: F0 03
    JMP MarkPpuQueueComplete             ; $C0F2: 4C 05 C1

ReadNmiPpuWriteHeader:
    JSR ReadNmiPpuPacketHeader            ; $C0F5: 20 90 C1
    TAX                          ; $C0F8: AA

CopyNmiPpuBytes:
    LDA (NmiPacketPtrLo),Y                  ; $C0F9: B1 14
    JSR WritePpuDataAndReturn            ; $C0FB: 20 26 C0
    INY                          ; $C0FE: C8
    DEX                          ; $C0FF: CA
    BNE CopyNmiPpuBytes             ; $C100: D0 F7
    JMP NextNmiPpuCommand             ; $C102: 4C E7 C0

MarkPpuQueueComplete:
    LDA #$01                     ; $C105: A9 01
    STA PpuQueueComplete                      ; $C107: 85 27

PollControllersInNmi:
    LDA #$01                     ; $C109: A9 01
    STA a:PAD1                  ; $C10B: 8D 16 40
    LDA #$00                     ; $C10E: A9 00
    STA a:PAD1                  ; $C110: 8D 16 40
    LDX #$00                     ; $C113: A2 00
    LDY #$08                     ; $C115: A0 08

ReadController1Bit:
    TXA                          ; $C117: 8A
    ASL A                        ; $C118: 0A
    TAX                          ; $C119: AA
    LDA a:PAD1                  ; $C11A: AD 16 40
    AND #$01                     ; $C11D: 29 01
    BEQ NextController1Bit             ; $C11F: F0 01
    INX                          ; $C121: E8

NextController1Bit:
    DEY                          ; $C122: 88
    BNE ReadController1Bit             ; $C123: D0 F2
    STX Controller1Buttons                      ; $C125: 86 1A
    LDX #$00                     ; $C127: A2 00
    LDY #$08                     ; $C129: A0 08

ReadController2Bit:
    TXA                          ; $C12B: 8A
    ASL A                        ; $C12C: 0A
    TAX                          ; $C12D: AA
    LDA a:PAD2                  ; $C12E: AD 17 40
    AND #$01                     ; $C131: 29 01
    BEQ NextController2Bit             ; $C133: F0 01
    INX                          ; $C135: E8

NextController2Bit:
    DEY                          ; $C136: 88
    BNE ReadController2Bit             ; $C137: D0 F2
    STX Controller2Buttons                      ; $C139: 86 1B
    LDA ScreenShakePhase                      ; $C13B: A5 CC
    BEQ AdvanceAudioInNmi             ; $C13D: F0 3E
    CMP #$02                     ; $C13F: C9 02
    BEQ ReturnScreenShakeScroll             ; $C141: F0 1A
    LDX a:$0723                  ; $C143: AE 23 07
    LDY a:$0720                  ; $C146: AC 20 07
    INY                          ; $C149: C8
    INY                          ; $C14A: C8
    JSR Func_B00_DFFC            ; $C14B: 20 FC DF
    DEC ScreenShakeY                      ; $C14E: C6 CD
    DEC ScreenShakeY                      ; $C150: C6 CD
    LDA ScreenShakeY                      ; $C152: A5 CD
    CMP #$F9                     ; $C154: C9 F9
    BNE ApplyScreenShakeScroll             ; $C156: D0 1B
    INC ScreenShakePhase                      ; $C158: E6 CC
    JMP ApplyScreenShakeScroll             ; $C15A: 4C 73 C1

ReturnScreenShakeScroll:
    LDX a:$0723                  ; $C15D: AE 23 07
    LDY a:$0720                  ; $C160: AC 20 07
    DEY                          ; $C163: 88
    JSR Func_B00_DFFC            ; $C164: 20 FC DF
    INC ScreenShakeY                      ; $C167: E6 CD
    LDA ScreenShakeY                      ; $C169: A5 CD
    CMP #$FF                     ; $C16B: C9 FF
    BNE ApplyScreenShakeScroll             ; $C16D: D0 04
    LDA #$00                     ; $C16F: A9 00
    STA ScreenShakePhase                      ; $C171: 85 CC

ApplyScreenShakeScroll:
    LDA #$00                     ; $C173: A9 00
    STA a:PPUSCROLL                  ; $C175: 8D 05 20
    LDA ScreenShakeY                      ; $C178: A5 CD
    STA a:PPUSCROLL                  ; $C17A: 8D 05 20

AdvanceAudioInNmi:
    JSR Func_B00_F1A7            ; $C17D: 20 A7 F1
    JSR Func_B00_F1F2            ; $C180: 20 F2 F1
    JSR Func_B00_F23D            ; $C183: 20 3D F2
    JSR Func_B00_F2A4            ; $C186: 20 A4 F2
    LDA NmiSavedA                      ; $C189: A5 1C
    LDX NmiSavedX                      ; $C18B: A6 1D
    LDY NmiSavedY                      ; $C18D: A4 1E
    RTI                          ; $C18F: 40

ReadNmiPpuPacketHeader:
    TXA                          ; $C190: 8A
    AND #$3F                     ; $C191: 29 3F
    STA NmiPacketLength                      ; $C193: 85 1F
    INY                          ; $C195: C8
    LDA (NmiPacketPtrLo),Y                  ; $C196: B1 14
    PHA                          ; $C198: 48
    INY                          ; $C199: C8
    LDA (NmiPacketPtrLo),Y                  ; $C19A: B1 14
    TAX                          ; $C19C: AA
    PLA                          ; $C19D: 68
    INY                          ; $C19E: C8
    STA a:PPUADDR                  ; $C19F: 8D 06 20
    STX a:PPUADDR                  ; $C1A2: 8E 06 20
    JSR Func_B00_EF83            ; $C1A5: 20 83 EF
    LDA NmiPacketLength                      ; $C1A8: A5 1F
    RTS                          ; $C1AA: 60

Func_B00_C1AB:
    LDX #$FF                     ; $C1AB: A2 FF
    TXS                          ; $C1AD: 9A
    LDA #$10                     ; $C1AE: A9 10
    STA a:PPUCTRL                  ; $C1B0: 8D 00 20
    LDA #$01                     ; $C1B3: A9 01
    STA PpuQueueComplete                      ; $C1B5: 85 27
    LDA #$00                     ; $C1B7: A9 00
    STA a:$0200                  ; $C1B9: 8D 00 02
    JSR Func_B00_EFAA            ; $C1BC: 20 AA EF
    JSR Func_B00_F31B            ; $C1BF: 20 1B F3
    LDA #$01                     ; $C1C2: A9 01
    STA $20                      ; $C1C4: 85 20
    JSR Func_B00_E984            ; $C1C6: 20 84 E9
    LDX #$00                     ; $C1C9: A2 00

Loc_B00_C1CB:
    LDA a:$0600,X                ; $C1CB: BD 00 06
    STA a:$0500,X                ; $C1CE: 9D 00 05
    INX                          ; $C1D1: E8
    BNE Loc_B00_C1CB             ; $C1D2: D0 F7
    LDA #$00                     ; $C1D4: A9 00
    STA $BA                      ; $C1D6: 85 BA
    STA $BB                      ; $C1D8: 85 BB
    LDA #$00                     ; $C1DA: A9 00
    STA $B8                      ; $C1DC: 85 B8
    STA $B9                      ; $C1DE: 85 B9
    STA $BC                      ; $C1E0: 85 BC
    STA $BD                      ; $C1E2: 85 BD
    LDA #$03                     ; $C1E4: A9 03
    STA $EB                      ; $C1E6: 85 EB
    LDA #$80                     ; $C1E8: A9 80
    STA $2F                      ; $C1EA: 85 2F
    JMP Func_B00_C1EF            ; $C1EC: 4C EF C1

Func_B00_C1EF:
    LDX #$FF                     ; $C1EF: A2 FF
    TXS                          ; $C1F1: 9A
    LDA #$10                     ; $C1F2: A9 10
    STA a:PPUCTRL                  ; $C1F4: 8D 00 20
    LDA #$00                     ; $C1F7: A9 00
    TAX                          ; $C1F9: AA

Loc_B00_C1FA:
    STA $00,X                    ; $C1FA: 95 00
    INX                          ; $C1FC: E8
    CPX #$2F                     ; $C1FD: E0 2F
    BNE Loc_B00_C1FA             ; $C1FF: D0 F9
    INX                          ; $C201: E8

Loc_B00_C202:
    STA $00,X                    ; $C202: 95 00
    INX                          ; $C204: E8
    CPX #$B8                     ; $C205: E0 B8
    BNE Loc_B00_C202             ; $C207: D0 F9
    INX                          ; $C209: E8
    INX                          ; $C20A: E8
    INX                          ; $C20B: E8
    INX                          ; $C20C: E8
    INX                          ; $C20D: E8
    INX                          ; $C20E: E8

Loc_B00_C20F:
    STA $00,X                    ; $C20F: 95 00
    INX                          ; $C211: E8
    CPX #$E8                     ; $C212: E0 E8
    BNE Loc_B00_C20F             ; $C214: D0 F9
    LDA #$00                     ; $C216: A9 00
    TAX                          ; $C218: AA

Loc_B00_C219:
    JSR ClearRuntimePagesAtX            ; $C219: 20 B0 C0
    INX                          ; $C21C: E8
    BNE Loc_B00_C219             ; $C21D: D0 FA
    LDA #$01                     ; $C21F: A9 01
    STA PpuQueueComplete                      ; $C221: 85 27
    LDA #$00                     ; $C223: A9 00
    STA a:$0200                  ; $C225: 8D 00 02
    JSR Func_B00_EFAA            ; $C228: 20 AA EF
    LDA $EB                      ; $C22B: A5 EB
    CLC                          ; $C22D: 18
    ADC #$01                     ; $C22E: 69 01
    AND #$03                     ; $C230: 29 03
    STA $EB                      ; $C232: 85 EB
    LDA #$00                     ; $C234: A9 00
    STA $E8                      ; $C236: 85 E8
    STA $E9                      ; $C238: 85 E9
    JSR Func_B00_EC73            ; $C23A: 20 73 EC
    LDA #$01                     ; $C23D: A9 01
    LDX $A7                      ; $C23F: A6 A7
    BEQ Loc_B00_C245             ; $C241: F0 02
    LDA #$0A                     ; $C243: A9 0A

Loc_B00_C245:
    STA $C4                      ; $C245: 85 C4
    STA $C5                      ; $C247: 85 C5
    STA $20                      ; $C249: 85 20
    LDA #$02                     ; $C24B: A9 02
    STA $BE                      ; $C24D: 85 BE
    STA $BF                      ; $C24F: 85 BF
    STA $22                      ; $C251: 85 22
    LDA #$01                     ; $C253: A9 01
    STA $E5                      ; $C255: 85 E5
    LDA #$00                     ; $C257: A9 00
    STA $E2                      ; $C259: 85 E2
    STA $CE                      ; $C25B: 85 CE
    STA $CF                      ; $C25D: 85 CF
    JMP Loc_B00_C30C             ; $C25F: 4C 0C C3

Func_B00_C262:
    LDX $20                      ; $C262: A6 20
    DEX                          ; $C264: CA
    LDA a:$C492,X                ; $C265: BD 92 C4
    RTS                          ; $C268: 60

Func_B00_C269:
    JSR Func_B00_E544            ; $C269: 20 44 E5
    JSR Func_B00_E579            ; $C26C: 20 79 E5
    RTS                          ; $C26F: 60

Func_B00_C270:
    JSR Func_B00_C269            ; $C270: 20 69 C2
    JSR Func_B00_EC08            ; $C273: 20 08 EC
    RTS                          ; $C276: 60

Func_B00_C277:
    LDX #$FF                     ; $C277: A2 FF
    TXS                          ; $C279: 9A
    JSR Func_B00_EC08            ; $C27A: 20 08 EC
    LDA #$01                     ; $C27D: A9 01
    STA NmiFramePending                      ; $C27F: 85 26
    STA $E5                      ; $C281: 85 E5

Loc_B00_C283:
    LDA NmiFramePending                      ; $C283: A5 26
    BNE Loc_B00_C283             ; $C285: D0 FC
    JSR Func_B00_C6B5            ; $C287: 20 B5 C6
    LDA #$00                     ; $C28A: A9 00
    STA $8F                      ; $C28C: 85 8F
    JSR Func_B00_C269            ; $C28E: 20 69 C2
    JSR Func_B00_CD21            ; $C291: 20 21 CD
    JSR Func_B00_C262            ; $C294: 20 62 C2
    BNE Loc_B00_C2C2             ; $C297: D0 29
    JSR Func_B00_CCAF            ; $C299: 20 AF CC
    JSR Func_B00_EC08            ; $C29C: 20 08 EC
    LDA #$20                     ; $C29F: A9 20
    JSR Func_B00_CD3D            ; $C2A1: 20 3D CD
    LDA #$80                     ; $C2A4: A9 80
    JSR Func_B00_CD3D            ; $C2A6: 20 3D CD
    JSR Func_B00_CE79            ; $C2A9: 20 79 CE
    LDY #$40                     ; $C2AC: A0 40
    LDA #$20                     ; $C2AE: A9 20
    JSR Func_B00_D191            ; $C2B0: 20 91 D1
    LDA #$08                     ; $C2B3: A9 08
    JSR Func_B00_D1A1            ; $C2B5: 20 A1 D1
    LDA #$01                     ; $C2B8: A9 01
    JSR Func_B00_D1B7            ; $C2BA: 20 B7 D1
    LDA #$44                     ; $C2BD: A9 44
    JSR Func_B00_D1C4            ; $C2BF: 20 C4 D1

Loc_B00_C2C2:
    LDA #$0C                     ; $C2C2: A9 0C
    JSR Func_B00_C60C            ; $C2C4: 20 0C C6

Loc_B00_C2C7:
    LDA $34                      ; $C2C7: A5 34
    BNE Loc_B00_C2C7             ; $C2C9: D0 FC

Loc_B00_C2CB:
    JSR Func_B00_EFAA            ; $C2CB: 20 AA EF
    LDA $E1                      ; $C2CE: A5 E1
    BEQ Loc_B00_C2ED             ; $C2D0: F0 1B
    LDX $C5                      ; $C2D2: A6 C5
    CPX #$32                     ; $C2D4: E0 32
    BNE Loc_B00_C2E1             ; $C2D6: D0 09
    JSR Func_B00_C7C8            ; $C2D8: 20 C8 C7
    LDX #$00                     ; $C2DB: A2 00
    LDA #$01                     ; $C2DD: A9 01
    STA $E9                      ; $C2DF: 85 E9

Loc_B00_C2E1:
    INX                          ; $C2E1: E8
    STX $C5                      ; $C2E2: 86 C5
    STX $20                      ; $C2E4: 86 20
    LDA $BF                      ; $C2E6: A5 BF
    STA $22                      ; $C2E8: 85 22
    JMP Loc_B00_C349             ; $C2EA: 4C 49 C3

Loc_B00_C2ED:
    LDX $C4                      ; $C2ED: A6 C4
    CPX #$32                     ; $C2EF: E0 32
    BNE Loc_B00_C2FC             ; $C2F1: D0 09
    JSR Func_B00_C7C8            ; $C2F3: 20 C8 C7
    LDX #$00                     ; $C2F6: A2 00
    LDA #$01                     ; $C2F8: A9 01
    STA $E8                      ; $C2FA: 85 E8

Loc_B00_C2FC:
    INX                          ; $C2FC: E8
    STX $C4                      ; $C2FD: 86 C4
    STX $20                      ; $C2FF: 86 20
    LDA $BE                      ; $C301: A5 BE
    STA $22                      ; $C303: 85 22
    JMP Loc_B00_C349             ; $C305: 4C 49 C3

Func_B00_C308:
    LDA #$00                     ; $C308: A9 00
    STA $E5                      ; $C30A: 85 E5

Loc_B00_C30C:
    LDX #$FF                     ; $C30C: A2 FF
    TXS                          ; $C30E: 9A
    JSR Func_B00_EFAA            ; $C30F: 20 AA EF
    LDA $E0                      ; $C312: A5 E0
    BEQ Loc_B00_C341             ; $C314: F0 2B
    LDA $E1                      ; $C316: A5 E1
    BEQ Loc_B00_C32B             ; $C318: F0 11
    LDA $BF                      ; $C31A: A5 BF
    BMI Loc_B00_C32F             ; $C31C: 30 11

Loc_B00_C31E:
    LDA $BF                      ; $C31E: A5 BF
    STA $22                      ; $C320: 85 22
    LDA $C5                      ; $C322: A5 C5
    STA $20                      ; $C324: 85 20
    LDA #$01                     ; $C326: A9 01
    JMP Loc_B00_C339             ; $C328: 4C 39 C3

Loc_B00_C32B:
    LDA $BE                      ; $C32B: A5 BE
    BMI Loc_B00_C31E             ; $C32D: 30 EF

Loc_B00_C32F:
    LDA $BE                      ; $C32F: A5 BE
    STA $22                      ; $C331: 85 22
    LDA $C4                      ; $C333: A5 C4
    STA $20                      ; $C335: 85 20
    LDA #$00                     ; $C337: A9 00

Loc_B00_C339:
    STA $E1                      ; $C339: 85 E1
    JSR Func_B00_C438            ; $C33B: 20 38 C4
    JMP Loc_B00_C349             ; $C33E: 4C 49 C3

Loc_B00_C341:
    LDA $BE                      ; $C341: A5 BE
    STA $22                      ; $C343: 85 22
    LDA $C4                      ; $C345: A5 C4
    STA $20                      ; $C347: 85 20

Loc_B00_C349:
    LDX #$05                     ; $C349: A2 05
    LDA $20                      ; $C34B: A5 20
    CMP #$07                     ; $C34D: C9 07
    BCS Loc_B00_C353             ; $C34F: B0 02
    TAX                          ; $C351: AA
    DEX                          ; $C352: CA

Loc_B00_C353:
    LDA a:$C48C,X                ; $C353: BD 8C C4
    STA $21                      ; $C356: 85 21
    LDA #$00                     ; $C358: A9 00
    STA $E3                      ; $C35A: 85 E3
    STA ScreenShakePhase                      ; $C35C: 85 CC
    JSR Func_B00_C410            ; $C35E: 20 10 C4
    JSR Func_B00_EF4D            ; $C361: 20 4D EF
    LDA #$01                     ; $C364: A9 01
    JSR Func_B00_C60C            ; $C366: 20 0C C6
    JSR Func_B00_C262            ; $C369: 20 62 C2
    STA $8F                      ; $C36C: 85 8F
    JSR Func_B00_E975            ; $C36E: 20 75 E9
    JSR Func_B00_E3CD            ; $C371: 20 CD E3
    LDA $0F                      ; $C374: A5 0F
    BEQ Loc_B00_C397             ; $C376: F0 1F
    JSR Func_B00_EF4D            ; $C378: 20 4D EF
    JSR Func_B00_EFAA            ; $C37B: 20 AA EF
    JSR Func_B00_EF6C            ; $C37E: 20 6C EF
    LDA #$00                     ; $C381: A9 00
    STA $00                      ; $C383: 85 00
    LDA #$C4                     ; $C385: A9 C4
    STA $01                      ; $C387: 85 01
    JSR Func_B00_EC28            ; $C389: 20 28 EC
    JSR Func_B00_EF76            ; $C38C: 20 76 EF
    LDA #$14                     ; $C38F: A9 14
    JSR Func_B00_C60C            ; $C391: 20 0C C6
    JMP Func_B00_C1EF            ; $C394: 4C EF C1

Loc_B00_C397:
    JSR Func_B00_DA7A            ; $C397: 20 7A DA
    JSR Func_B00_D539            ; $C39A: 20 39 D5
    JSR Func_B00_D1D4            ; $C39D: 20 D4 D1
    JSR Func_B00_D05C            ; $C3A0: 20 5C D0
    JSR Func_B00_CEBF            ; $C3A3: 20 BF CE
    JSR Func_B00_CBA7            ; $C3A6: 20 A7 CB
    JSR Func_B00_CAF0            ; $C3A9: 20 F0 CA
    JSR Func_B00_C9A1            ; $C3AC: 20 A1 C9
    JSR Func_B00_D03E            ; $C3AF: 20 3E D0
    LDA $A7                      ; $C3B2: A5 A7
    BNE Loc_B00_C3CC             ; $C3B4: D0 16
    LDA $E5                      ; $C3B6: A5 E5
    BEQ Loc_B00_C3C0             ; $C3B8: F0 06
    LDA $8F                      ; $C3BA: A5 8F
    BNE Loc_B00_C3D1             ; $C3BC: D0 13
    BEQ Loc_B00_C3C4             ; $C3BE: F0 04

Loc_B00_C3C0:
    LDA $CE                      ; $C3C0: A5 CE
    BEQ Loc_B00_C3CC             ; $C3C2: F0 08

Loc_B00_C3C4:
    JSR Func_B00_F163            ; $C3C4: 20 63 F1
    LDA #$08                     ; $C3C7: A9 08
    JSR Func_B00_C60C            ; $C3C9: 20 0C C6

Loc_B00_C3CC:
    LDA #$02                     ; $C3CC: A9 02
    JSR Func_B00_C60C            ; $C3CE: 20 0C C6

Loc_B00_C3D1:
    LDA #$86                     ; $C3D1: A9 86
    JSR Func_B00_DFE8            ; $C3D3: 20 E8 DF
    LDA #$02                     ; $C3D6: A9 02
    JSR Func_B00_C60C            ; $C3D8: 20 0C C6
    LDA $8F                      ; $C3DB: A5 8F
    STA $CE                      ; $C3DD: 85 CE
    LDA #$01                     ; $C3DF: A9 01
    STA $24                      ; $C3E1: 85 24
    LDA #$00                     ; $C3E3: A9 00
    STA $E5                      ; $C3E5: 85 E5
    STA $3F                      ; $C3E7: 85 3F
    LDA $A7                      ; $C3E9: A5 A7
    BNE Loc_B00_C3FD             ; $C3EB: D0 10
    JSR Func_B00_F2DC            ; $C3ED: 20 DC F2
    LDA $8F                      ; $C3F0: A5 8F
    BNE Loc_B00_C3FA             ; $C3F2: D0 06
    JSR Func_B00_F01B            ; $C3F4: 20 1B F0
    JMP Func_B00_C4C4            ; $C3F7: 4C C4 C4

Loc_B00_C3FA:
    JSR Func_B00_F039            ; $C3FA: 20 39 F0

Loc_B00_C3FD:
    JMP Func_B00_C4C4            ; $C3FD: 4C C4 C4
    .incbin "assets/round-error-packets.bin", $0000, $0010
Func_B00_C410:
    JSR Func_B00_C262            ; $C410: 20 62 C2
    BEQ Loc_B00_C437             ; $C413: F0 22
    JSR Func_B00_EF4D            ; $C415: 20 4D EF
    JSR Func_B00_EFAA            ; $C418: 20 AA EF
    JSR Func_B00_EF6C            ; $C41B: 20 6C EF
    LDA #$7B                     ; $C41E: A9 7B
    STA $00                      ; $C420: 85 00
    LDA #$C4                     ; $C422: A9 C4
    STA $01                      ; $C424: 85 01
    JSR Func_B00_EC28            ; $C426: 20 28 EC
    JSR Func_B00_EF76            ; $C429: 20 76 EF
    JSR Func_B00_F2D4            ; $C42C: 20 D4 F2
    JSR Func_B00_F004            ; $C42F: 20 04 F0
    LDA #$07                     ; $C432: A9 07
    JSR Func_B00_C60C            ; $C434: 20 0C C6

Loc_B00_C437:
    RTS                          ; $C437: 60

Func_B00_C438:
    JSR Func_B00_EF4D            ; $C438: 20 4D EF
    JSR Func_B00_EFAA            ; $C43B: 20 AA EF
    JSR Func_B00_EF6C            ; $C43E: 20 6C EF
    LDA #$61                     ; $C441: A9 61
    STA $00                      ; $C443: 85 00
    LDA #$C4                     ; $C445: A9 C4
    STA $01                      ; $C447: 85 01
    LDA $E1                      ; $C449: A5 E1
    BEQ Loc_B00_C455             ; $C44B: F0 08
    LDA #$6E                     ; $C44D: A9 6E
    STA $00                      ; $C44F: 85 00
    LDA #$C4                     ; $C451: A9 C4
    STA $01                      ; $C453: 85 01

Loc_B00_C455:
    JSR Func_B00_EC28            ; $C455: 20 28 EC
    JSR Func_B00_EF76            ; $C458: 20 76 EF
    LDA #$08                     ; $C45B: A9 08
    JSR Func_B00_C60C            ; $C45D: 20 0C C6
    RTS                          ; $C460: 60
    .incbin "assets/round-transition-packets.bin", $0000, $002B
StageTimerUnits:
    .incbin "assets/stage-timers.bin", $0000, $0006

; Manifest-backed stage-bonus-steps; original CPU $C492-$C4C3.
StageBonusSteps:
    .incbin "assets/stage-bonus-steps.bin", $0000, $0032
Func_B00_C4C4:
    LDX #$FF                     ; $C4C4: A2 FF
    TXS                          ; $C4C6: 9A
    LDA #$01                     ; $C4C7: A9 01
    STA NmiFramePending                      ; $C4C9: 85 26
    LDA $A7                      ; $C4CB: A5 A7
    BNE Loc_B00_C4F5             ; $C4CD: D0 26
    LDA Controller1Buttons                      ; $C4CF: A5 1A
    AND #$10                     ; $C4D1: 29 10
    BNE Loc_B00_C4FB             ; $C4D3: D0 26
    LDA $E1                      ; $C4D5: A5 E1
    BNE Loc_B00_C4E8             ; $C4D7: D0 0F
    LDA Controller1Buttons                      ; $C4D9: A5 1A
    ORA Controller2Buttons                      ; $C4DB: 05 1B
    AND #$C0                     ; $C4DD: 29 C0
    BNE Loc_B00_C4FB             ; $C4DF: D0 1A
    LDA #$00                     ; $C4E1: A9 00
    STA $24                      ; $C4E3: 85 24
    JMP Loc_B00_C4FB             ; $C4E5: 4C FB C4

Loc_B00_C4E8:
    LDA Controller2Buttons                      ; $C4E8: A5 1B
    AND #$C0                     ; $C4EA: 29 C0
    BNE Loc_B00_C4FB             ; $C4EC: D0 0D
    LDA #$00                     ; $C4EE: A9 00
    STA $24                      ; $C4F0: 85 24
    JMP Loc_B00_C4FB             ; $C4F2: 4C FB C4

Loc_B00_C4F5:
    LDA #$00                     ; $C4F5: A9 00
    STA $24                      ; $C4F7: 85 24
    STA $25                      ; $C4F9: 85 25

Loc_B00_C4FB:
    JSR Func_B00_DAC9            ; $C4FB: 20 C9 DA
    JSR Func_B00_D55F            ; $C4FE: 20 5F D5
    JSR Func_B00_D1F3            ; $C501: 20 F3 D1
    JSR Func_B00_D082            ; $C504: 20 82 D0
    JSR Func_B00_CEEC            ; $C507: 20 EC CE
    JSR Func_B00_C9AE            ; $C50A: 20 AE C9
    JSR Func_B00_CBB9            ; $C50D: 20 B9 CB
    JSR Func_B00_CD94            ; $C510: 20 94 CD
    JSR Func_B00_CB6A            ; $C513: 20 6A CB
    JSR Func_B00_D008            ; $C516: 20 08 D0
    JSR Func_B00_CB5E            ; $C519: 20 5E CB
    JSR Func_B00_C270            ; $C51C: 20 70 C2

Loc_B00_C51F:
    LDA NmiFramePending                      ; $C51F: A5 26
    BNE Loc_B00_C51F             ; $C521: D0 FC
    LDX $E5                      ; $C523: A6 E5
    DEX                          ; $C525: CA
    CPX $2B                      ; $C526: E4 2B
    BNE Loc_B00_C52D             ; $C528: D0 03
    JMP Func_B00_C277            ; $C52A: 4C 77 C2

Loc_B00_C52D:
    JSR Func_B00_C68C            ; $C52D: 20 8C C6
    JSR Func_B00_C549            ; $C530: 20 49 C5
    LDA $A7                      ; $C533: A5 A7
    BEQ Loc_B00_C546             ; $C535: F0 0F
    LDA Controller1Buttons                      ; $C537: A5 1A
    AND #$10                     ; $C539: 29 10
    BNE Loc_B00_C543             ; $C53B: D0 06
    LDA Controller1Buttons                      ; $C53D: A5 1A
    AND #$20                     ; $C53F: 29 20
    BEQ Loc_B00_C546             ; $C541: F0 03

Loc_B00_C543:
    JMP Func_B00_C1EF            ; $C543: 4C EF C1

Loc_B00_C546:
    JMP Func_B00_C4C4            ; $C546: 4C C4 C4

Func_B00_C549:
    LDA $A7                      ; $C549: A5 A7
    BNE Loc_B00_C55F             ; $C54B: D0 12
    LDA $34                      ; $C54D: A5 34
    ORA $38                      ; $C54F: 05 38
    BNE Loc_B00_C55F             ; $C551: D0 0C
    LDA Controller1Buttons                      ; $C553: A5 1A
    AND #$10                     ; $C555: 29 10
    BNE Loc_B00_C579             ; $C557: D0 20
    LDA Controller1Buttons                      ; $C559: A5 1A
    AND #$20                     ; $C55B: 29 20
    BNE Loc_B00_C560             ; $C55D: D0 01

Loc_B00_C55F:
    RTS                          ; $C55F: 60

Loc_B00_C560:
    JSR Func_B00_F31B            ; $C560: 20 1B F3

Loc_B00_C563:
    LDA Controller1Buttons                      ; $C563: A5 1A
    AND #$10                     ; $C565: 29 10
    BNE Loc_B00_C576             ; $C567: D0 0D
    LDA Controller1Buttons                      ; $C569: A5 1A
    AND #$20                     ; $C56B: 29 20
    BNE Loc_B00_C563             ; $C56D: D0 F4
    LDA #$01                     ; $C56F: A9 01
    STA $CF                      ; $C571: 85 CF
    JMP Loc_B00_C2CB             ; $C573: 4C CB C2

Loc_B00_C576:
    JMP Func_B00_DB52            ; $C576: 4C 52 DB

Loc_B00_C579:
    LDA $24                      ; $C579: A5 24
    BNE Loc_B00_C55F             ; $C57B: D0 E2
    JSR Func_B00_F2D4            ; $C57D: 20 D4 F2
    LDA #$07                     ; $C580: A9 07
    STA a:APUSTATUS                  ; $C582: 8D 15 40
    JSR Func_B00_F08D            ; $C585: 20 8D F0
    LDX #$00                     ; $C588: A2 00

Loc_B00_C58A:
    LDA a:$0700,X                ; $C58A: BD 00 07
    STA a:$0400,X                ; $C58D: 9D 00 04
    INX                          ; $C590: E8
    BNE Loc_B00_C58A             ; $C591: D0 F7
    LDX #$00                     ; $C593: A2 00

Loc_B00_C595:
    LDA #$F8                     ; $C595: A9 F8
    STA a:$0700,X                ; $C597: 9D 00 07
    INX                          ; $C59A: E8
    BNE Loc_B00_C595             ; $C59B: D0 F8

Loc_B00_C59D:
    LDA Controller1Buttons                      ; $C59D: A5 1A
    AND #$10                     ; $C59F: 29 10
    BNE Loc_B00_C59D             ; $C5A1: D0 FA

Loc_B00_C5A3:
    LDA Controller1Buttons                      ; $C5A3: A5 1A
    AND #$10                     ; $C5A5: 29 10
    BEQ Loc_B00_C5A3             ; $C5A7: F0 FA
    LDX #$00                     ; $C5A9: A2 00

Loc_B00_C5AB:
    LDA a:$0400,X                ; $C5AB: BD 00 04
    STA a:$0700,X                ; $C5AE: 9D 00 07
    INX                          ; $C5B1: E8
    BNE Loc_B00_C5AB             ; $C5B2: D0 F7

Loc_B00_C5B4:
    LDA Controller1Buttons                      ; $C5B4: A5 1A
    AND #$10                     ; $C5B6: 29 10
    BNE Loc_B00_C5B4             ; $C5B8: D0 FA
    LDA Controller1Buttons                      ; $C5BA: A5 1A
    CMP #$E2                     ; $C5BC: C9 E2
    BNE Loc_B00_C5C6             ; $C5BE: D0 06
    LDA Controller2Buttons                      ; $C5C0: A5 1B
    CMP #$41                     ; $C5C2: C9 41
    BEQ Loc_B00_C5DE             ; $C5C4: F0 18

Loc_B00_C5C6:
    JSR Func_B00_F08D            ; $C5C6: 20 8D F0
    LDA #$05                     ; $C5C9: A9 05
    JSR Func_B00_C60C            ; $C5CB: 20 0C C6
    JSR Func_B00_F2DC            ; $C5CE: 20 DC F2
    LDA $E5                      ; $C5D1: A5 E5
    BNE Loc_B00_C5DD             ; $C5D3: D0 08
    LDA $57                      ; $C5D5: A5 57
    BNE Loc_B00_C5DD             ; $C5D7: D0 04
    LDA #$01                     ; $C5D9: A9 01
    STA $3C                      ; $C5DB: 85 3C

Loc_B00_C5DD:
    RTS                          ; $C5DD: 60

Loc_B00_C5DE:
    JSR Func_B00_F31B            ; $C5DE: 20 1B F3
    JSR Func_B00_EFAA            ; $C5E1: 20 AA EF
    JSR Func_B00_EF4D            ; $C5E4: 20 4D EF
    JSR Func_B00_EF6C            ; $C5E7: 20 6C EF
    LDA #$21                     ; $C5EA: A9 21
    STA a:PPUADDR                  ; $C5EC: 8D 06 20
    LDX #$E0                     ; $C5EF: A2 E0
    STX a:PPUADDR                  ; $C5F1: 8E 06 20
    LDX #$00                     ; $C5F4: A2 00

Loc_B00_C5F6:
    LDA a:$C003,X                ; $C5F6: BD 03 C0
    JSR WritePpuDataAndReturn            ; $C5F9: 20 26 C0
    INX                          ; $C5FC: E8
    CPX #$20                     ; $C5FD: E0 20
    BNE Loc_B00_C5F6             ; $C5FF: D0 F5
    JSR Func_B00_EF76            ; $C601: 20 76 EF
    LDA #$14                     ; $C604: A9 14
    JSR Func_B00_C60C            ; $C606: 20 0C C6
    JMP Loc_B00_C2CB             ; $C609: 4C CB C2

Func_B00_C60C:
    LDY #$00                     ; $C60C: A0 00

Loc_B00_C60E:
    JSR Func_B00_C617            ; $C60E: 20 17 C6
    SEC                          ; $C611: 38
    SBC #$01                     ; $C612: E9 01
    BNE Loc_B00_C60E             ; $C614: D0 F8
    RTS                          ; $C616: 60

Func_B00_C617:
    LDX #$00                     ; $C617: A2 00

Loc_B00_C619:
    DEX                          ; $C619: CA
    BNE Loc_B00_C619             ; $C61A: D0 FD
    DEY                          ; $C61C: 88
    BNE Loc_B00_C619             ; $C61D: D0 FA
    RTS                          ; $C61F: 60

Func_B00_C620:
    LDA $A7                      ; $C620: A5 A7
    BEQ Loc_B00_C641             ; $C622: F0 1D
    TYA                          ; $C624: 98
    PHA                          ; $C625: 48
    LDA $A2                      ; $C626: A5 A2
    BNE Loc_B00_C63A             ; $C628: D0 10
    LDY $A0                      ; $C62A: A4 A0
    LDA a:$C070,Y                ; $C62C: B9 70 C0
    STA $A1                      ; $C62F: 85 A1
    LDA a:$C071,Y                ; $C631: B9 71 C0
    STA $A2                      ; $C634: 85 A2
    INY                          ; $C636: C8
    INY                          ; $C637: C8
    STY $A0                      ; $C638: 84 A0

Loc_B00_C63A:
    DEC $A2                      ; $C63A: C6 A2
    PLA                          ; $C63C: 68
    TAY                          ; $C63D: A8
    LDA $A1                      ; $C63E: A5 A1
    RTS                          ; $C640: 60

Loc_B00_C641:
    LDA $A8                      ; $C641: A5 A8
    CMP #$02                     ; $C643: C9 02
    BEQ Loc_B00_C689             ; $C645: F0 42
    LDA $E0                      ; $C647: A5 E0
    BNE Loc_B00_C652             ; $C649: D0 07
    LDA Controller1Buttons                      ; $C64B: A5 1A
    BNE Loc_B00_C65B             ; $C64D: D0 0C
    JMP Loc_B00_C656             ; $C64F: 4C 56 C6

Loc_B00_C652:
    LDA $E1                      ; $C652: A5 E1
    BEQ Loc_B00_C65B             ; $C654: F0 05

Loc_B00_C656:
    LDA Controller2Buttons                      ; $C656: A5 1B
    JMP Loc_B00_C65D             ; $C658: 4C 5D C6

Loc_B00_C65B:
    LDA Controller1Buttons                      ; $C65B: A5 1A

Loc_B00_C65D:
    STA $EA                      ; $C65D: 85 EA
    AND #$40                     ; $C65F: 29 40
    ASL A                        ; $C661: 0A
    ORA $EA                      ; $C662: 05 EA
    PHA                          ; $C664: 48
    TXA                          ; $C665: 8A
    PHA                          ; $C666: 48
    TYA                          ; $C667: 98
    PHA                          ; $C668: 48
    LDA a:$0720                  ; $C669: AD 20 07
    AND #$0F                     ; $C66C: 29 0F
    BNE Loc_B00_C67B             ; $C66E: D0 0B
    LDX a:$0723                  ; $C670: AE 23 07
    LDY a:$0720                  ; $C673: AC 20 07
    JSR Func_B00_E056            ; $C676: 20 56 E0
    BEQ Loc_B00_C681             ; $C679: F0 06

Loc_B00_C67B:
    PLA                          ; $C67B: 68
    TAY                          ; $C67C: A8
    PLA                          ; $C67D: 68
    TAX                          ; $C67E: AA
    PLA                          ; $C67F: 68
    RTS                          ; $C680: 60

Loc_B00_C681:
    PLA                          ; $C681: 68
    TAY                          ; $C682: A8
    PLA                          ; $C683: 68
    TAX                          ; $C684: AA
    PLA                          ; $C685: 68
    AND #$F7                     ; $C686: 29 F7
    RTS                          ; $C688: 60

Loc_B00_C689:
    LDA #$00                     ; $C689: A9 00
    RTS                          ; $C68B: 60

Func_B00_C68C:
    LDA Controller1Buttons                      ; $C68C: A5 1A
    ORA Controller2Buttons                      ; $C68E: 05 1B
    BEQ Loc_B00_C699             ; $C690: F0 07
    LDA $23                      ; $C692: A5 23
    CLC                          ; $C694: 18
    ADC #$03                     ; $C695: 69 03
    STA $23                      ; $C697: 85 23

Loc_B00_C699:
    INC $23                      ; $C699: E6 23
    RTS                          ; $C69B: 60

Func_B00_C69C:
    LDA #$01                     ; $C69C: A9 01
    JMP Func_B00_C6BA            ; $C69E: 4C BA C6
; Dormant native helper retained as instructions during payload-history cleanup
    LDA #$02
    JMP $C6BA
Func_B00_C6A6:
    LDA #$05                     ; $C6A6: A9 05
    JMP Func_B00_C6BA            ; $C6A8: 4C BA C6

Func_B00_C6AB:
    LDA #$08                     ; $C6AB: A9 08
    JMP Func_B00_C6BA            ; $C6AD: 4C BA C6
; Dormant native helper retained as instructions during payload-history cleanup
    LDA #$10
    JMP $C6BA
Func_B00_C6B5:
    LDA $21                      ; $C6B5: A5 21
    JMP Func_B00_C6BA            ; $C6B7: 4C BA C6

Func_B00_C6BA:
    STA $A6                      ; $C6BA: 85 A6
    LDA $A7                      ; $C6BC: A5 A7
    BNE Loc_B00_C6E4             ; $C6BE: D0 24
    LDA $E1                      ; $C6C0: A5 E1
    BEQ Loc_B00_C6D4             ; $C6C2: F0 10
    LDA $BC                      ; $C6C4: A5 BC
    CLC                          ; $C6C6: 18
    ADC $A6                      ; $C6C7: 65 A6
    STA $BC                      ; $C6C9: 85 BC
    LDA $BD                      ; $C6CB: A5 BD
    ADC #$00                     ; $C6CD: 69 00
    STA $BD                      ; $C6CF: 85 BD
    JMP Loc_B00_C6F9             ; $C6D1: 4C F9 C6

Loc_B00_C6D4:
    LDA $B8                      ; $C6D4: A5 B8
    CLC                          ; $C6D6: 18
    ADC $A6                      ; $C6D7: 65 A6
    STA $B8                      ; $C6D9: 85 B8
    LDA $B9                      ; $C6DB: A5 B9
    ADC #$00                     ; $C6DD: 69 00
    STA $B9                      ; $C6DF: 85 B9
    JMP Loc_B00_C6E5             ; $C6E1: 4C E5 C6

Loc_B00_C6E4:
    RTS                          ; $C6E4: 60

Loc_B00_C6E5:
    LDA $B8                      ; $C6E5: A5 B8
    SEC                          ; $C6E7: 38
    SBC $BA                      ; $C6E8: E5 BA
    LDA $B9                      ; $C6EA: A5 B9
    SBC $BB                      ; $C6EC: E5 BB
    BCC Loc_B00_C6F8             ; $C6EE: 90 08
    LDA $B8                      ; $C6F0: A5 B8
    STA $BA                      ; $C6F2: 85 BA
    LDA $B9                      ; $C6F4: A5 B9
    STA $BB                      ; $C6F6: 85 BB

Loc_B00_C6F8:
    RTS                          ; $C6F8: 60

Loc_B00_C6F9:
    LDA $BC                      ; $C6F9: A5 BC
    SEC                          ; $C6FB: 38
    SBC $BA                      ; $C6FC: E5 BA
    LDA $BD                      ; $C6FE: A5 BD
    SBC $BB                      ; $C700: E5 BB
    BCC Loc_B00_C70C             ; $C702: 90 08
    LDA $BC                      ; $C704: A5 BC
    STA $BA                      ; $C706: 85 BA
    LDA $BD                      ; $C708: A5 BD
    STA $BB                      ; $C70A: 85 BB

Loc_B00_C70C:
    RTS                          ; $C70C: 60

Func_B00_C70D:
    JSR Func_B00_C73E            ; $C70D: 20 3E C7
    LDA #$B1                     ; $C710: A9 B1
    STA $00                      ; $C712: 85 00
    LDA #$00                     ; $C714: A9 00
    STA $01                      ; $C716: 85 01
    JMP Loc_B00_C734             ; $C718: 4C 34 C7

Func_B00_C71B:
    JSR Func_B00_C73E            ; $C71B: 20 3E C7
    LDA #$B3                     ; $C71E: A9 B3
    STA $00                      ; $C720: 85 00
    LDA #$00                     ; $C722: A9 00
    STA $01                      ; $C724: 85 01
    JMP Loc_B00_C734             ; $C726: 4C 34 C7

Func_B00_C729:
    JSR Func_B00_C73E            ; $C729: 20 3E C7
    LDA #$B4                     ; $C72C: A9 B4
    STA $00                      ; $C72E: 85 00
    LDA #$00                     ; $C730: A9 00
    STA $01                      ; $C732: 85 01

Loc_B00_C734:
    LDA $E6                      ; $C734: A5 E6
    BEQ Loc_B00_C73B             ; $C736: F0 03
    JMP Func_B00_EC5B            ; $C738: 4C 5B EC

Loc_B00_C73B:
    JMP Func_B00_EBD7            ; $C73B: 4C D7 EB

Func_B00_C73E:
    TXA                          ; $C73E: 8A
    PHA                          ; $C73F: 48
    TYA                          ; $C740: 98
    PHA                          ; $C741: 48
    LDA $B6                      ; $C742: A5 B6
    STA $00                      ; $C744: 85 00
    LDA $B7                      ; $C746: A5 B7
    STA $01                      ; $C748: 85 01
    LDA #$BE                     ; $C74A: A9 BE
    STA $02                      ; $C74C: 85 02
    LDA #$C7                     ; $C74E: A9 C7
    STA $03                      ; $C750: 85 03
    LDA #$B0                     ; $C752: A9 B0
    STA $06                      ; $C754: 85 06
    LDA #$00                     ; $C756: A9 00
    STA $07                      ; $C758: 85 07
    LDX #$05                     ; $C75A: A2 05

Loc_B00_C75C:
    LDA #$00                     ; $C75C: A9 00
    STA $08                      ; $C75E: 85 08
    LDY #$00                     ; $C760: A0 00
    LDA ($02),Y                  ; $C762: B1 02
    STA $04                      ; $C764: 85 04
    INY                          ; $C766: C8
    LDA ($02),Y                  ; $C767: B1 02
    STA $05                      ; $C769: 85 05

Loc_B00_C76B:
    LDA $00                      ; $C76B: A5 00
    SEC                          ; $C76D: 38
    SBC $04                      ; $C76E: E5 04
    STA $00                      ; $C770: 85 00
    LDA $01                      ; $C772: A5 01
    SBC $05                      ; $C774: E5 05
    STA $01                      ; $C776: 85 01
    BCC Loc_B00_C77F             ; $C778: 90 05
    INC $08                      ; $C77A: E6 08
    JMP Loc_B00_C76B             ; $C77C: 4C 6B C7

Loc_B00_C77F:
    LDA $00                      ; $C77F: A5 00
    CLC                          ; $C781: 18
    ADC $04                      ; $C782: 65 04
    STA $00                      ; $C784: 85 00
    LDA $01                      ; $C786: A5 01
    ADC $05                      ; $C788: 65 05
    STA $01                      ; $C78A: 85 01
    LDY #$00                     ; $C78C: A0 00
    LDA $08                      ; $C78E: A5 08
    ORA #$30                     ; $C790: 09 30
    STA ($06),Y                  ; $C792: 91 06
    LDA $02                      ; $C794: A5 02
    CLC                          ; $C796: 18
    ADC #$02                     ; $C797: 69 02
    STA $02                      ; $C799: 85 02
    LDA $03                      ; $C79B: A5 03
    ADC #$00                     ; $C79D: 69 00
    STA $03                      ; $C79F: 85 03
    INC $06                      ; $C7A1: E6 06
    BNE Loc_B00_C7A7             ; $C7A3: D0 02
    INC $07                      ; $C7A5: E6 07

Loc_B00_C7A7:
    DEX                          ; $C7A7: CA
    BNE Loc_B00_C75C             ; $C7A8: D0 B2
    LDA #$00                     ; $C7AA: A9 00
    STA $B5                      ; $C7AC: 85 B5
    PLA                          ; $C7AE: 68
    TAY                          ; $C7AF: A8
    PLA                          ; $C7B0: 68
    TAX                          ; $C7B1: AA
    JSR Func_B00_E953            ; $C7B2: 20 53 E9
    LDA $00                      ; $C7B5: A5 00
    STA $02                      ; $C7B7: 85 02
    LDA $01                      ; $C7B9: A5 01
    STA $03                      ; $C7BB: 85 03
    RTS                          ; $C7BD: 60
    .incbin "assets/decimal-divisors.bin", $0000, $000A
Func_B00_C7C8:
    LDA $CF                      ; $C7C8: A5 CF
    BNE Loc_B00_C822             ; $C7CA: D0 56
    JSR Func_B00_EF4D            ; $C7CC: 20 4D EF
    JSR Func_B00_EFAA            ; $C7CF: 20 AA EF
    JSR Func_B00_EF6C            ; $C7D2: 20 6C EF
    LDA #$23                     ; $C7D5: A9 23
    STA $00                      ; $C7D7: 85 00
    LDA #$C8                     ; $C7D9: A9 C8
    STA $01                      ; $C7DB: 85 01
    JSR Func_B00_EC28            ; $C7DD: 20 28 EC
    LDX #$84                     ; $C7E0: A2 84
    LDY #$70                     ; $C7E2: A0 70
    JSR Func_B00_DFFC            ; $C7E4: 20 FC DF
    LDA #$86                     ; $C7E7: A9 86
    JSR Func_B00_DFE8            ; $C7E9: 20 E8 DF
    LDA #$01                     ; $C7EC: A9 01
    STA a:$0722                  ; $C7EE: 8D 22 07
    STA a:$0726                  ; $C7F1: 8D 26 07
    STA a:$072A                  ; $C7F4: 8D 2A 07
    STA a:$072E                  ; $C7F7: 8D 2E 07
    LDX #$7C                     ; $C7FA: A2 7C
    LDY #$74                     ; $C7FC: A0 74
    JSR Func_B00_CD83            ; $C7FE: 20 83 CD
    LDX #$6C                     ; $C801: A2 6C
    LDY #$70                     ; $C803: A0 70
    JSR Func_B00_CD4D            ; $C805: 20 4D CD
    LDA #$01                     ; $C808: A9 01
    JSR Func_B00_C60C            ; $C80A: 20 0C C6
    JSR Func_B00_EF76            ; $C80D: 20 76 EF
    JSR Func_B00_F2D4            ; $C810: 20 D4 F2
    JSR Func_B00_F046            ; $C813: 20 46 F0

Loc_B00_C816:
    LDA $34                      ; $C816: A5 34
    BNE Loc_B00_C816             ; $C818: D0 FC
    LDA #$04                     ; $C81A: A9 04
    JSR Func_B00_C60C            ; $C81C: 20 0C C6
    JSR Func_B00_EFAA            ; $C81F: 20 AA EF

Loc_B00_C822:
    RTS                          ; $C822: 60
    .incbin "assets/ending-packets.bin", $0000, $0020
Func_B00_C843:
    LDA #$00                     ; $C843: A9 00
    STA $8F                      ; $C845: 85 8F
    JSR Func_B00_C269            ; $C847: 20 69 C2
    JSR Func_B00_CD21            ; $C84A: 20 21 CD
    JSR Func_B00_EF6C            ; $C84D: 20 6C EF
    LDA #$3F                     ; $C850: A9 3F
    STA a:PPUADDR                  ; $C852: 8D 06 20
    LDX #$00                     ; $C855: A2 00
    STX a:PPUADDR                  ; $C857: 8E 06 20
    LDA #$04                     ; $C85A: A9 04
    STA $44                      ; $C85C: 85 44

Loc_B00_C85E:
    LDA $20                      ; $C85E: A5 20
    AND #$03                     ; $C860: 29 03
    ASL A                        ; $C862: 0A
    ASL A                        ; $C863: 0A
    TAX                          ; $C864: AA
    LDY #$04                     ; $C865: A0 04

Loc_B00_C867:
    LDA a:$C951,X                ; $C867: BD 51 C9
    JSR WritePpuDataAndReturn            ; $C86A: 20 26 C0
    INX                          ; $C86D: E8
    DEY                          ; $C86E: 88
    BNE Loc_B00_C867             ; $C86F: D0 F6
    DEC $44                      ; $C871: C6 44
    BNE Loc_B00_C85E             ; $C873: D0 E9
    LDA #$20                     ; $C875: A9 20
    STA a:PPUADDR                  ; $C877: 8D 06 20
    LDX #$C0                     ; $C87A: A2 C0
    STX a:PPUADDR                  ; $C87C: 8E 06 20
    LDY #$18                     ; $C87F: A0 18

Loc_B00_C881:
    LDX #$20                     ; $C881: A2 20

Loc_B00_C883:
    LDA #$20                     ; $C883: A9 20
    JSR WritePpuDataAndReturn            ; $C885: 20 26 C0
    DEX                          ; $C888: CA
    BNE Loc_B00_C883             ; $C889: D0 F8
    DEY                          ; $C88B: 88
    BNE Loc_B00_C881             ; $C88C: D0 F3
    LDA #$00                     ; $C88E: A9 00
    STA $44                      ; $C890: 85 44
    LDA $20                      ; $C892: A5 20
    AND #$03                     ; $C894: 29 03
    ASL A                        ; $C896: 0A
    ASL A                        ; $C897: 0A
    ASL A                        ; $C898: 0A
    STA $45                      ; $C899: 85 45

Loc_B00_C89B:
    LDY $44                      ; $C89B: A4 44
    LDA a:$C961,Y                ; $C89D: B9 61 C9
    STA $40                      ; $C8A0: 85 40
    BEQ Loc_B00_C90E             ; $C8A2: F0 6A
    LDA a:$C962,Y                ; $C8A4: B9 62 C9
    STA $42                      ; $C8A7: 85 42
    LDA a:$C963,Y                ; $C8A9: B9 63 C9
    STA $46                      ; $C8AC: 85 46

Loc_B00_C8AE:
    LDX $40                      ; $C8AE: A6 40
    LDY $42                      ; $C8B0: A4 42
    JSR Func_B00_E953            ; $C8B2: 20 53 E9
    LDA $00                      ; $C8B5: A5 00
    STA $02                      ; $C8B7: 85 02
    LDA $01                      ; $C8B9: A5 01
    STA $03                      ; $C8BB: 85 03
    LDA #$31                     ; $C8BD: A9 31
    STA $00                      ; $C8BF: 85 00
    LDA #$C9                     ; $C8C1: A9 C9
    STA $01                      ; $C8C3: 85 01
    LDA $00                      ; $C8C5: A5 00
    CLC                          ; $C8C7: 18
    ADC $45                      ; $C8C8: 65 45
    STA $00                      ; $C8CA: 85 00
    LDA $01                      ; $C8CC: A5 01
    ADC #$00                     ; $C8CE: 69 00
    STA $01                      ; $C8D0: 85 01
    JSR Func_B00_C989            ; $C8D2: 20 89 C9
    LDX $40                      ; $C8D5: A6 40
    LDY $42                      ; $C8D7: A4 42
    INY                          ; $C8D9: C8
    JSR Func_B00_E953            ; $C8DA: 20 53 E9
    LDA $00                      ; $C8DD: A5 00
    STA $02                      ; $C8DF: 85 02
    LDA $01                      ; $C8E1: A5 01
    STA $03                      ; $C8E3: 85 03
    LDA #$35                     ; $C8E5: A9 35
    STA $00                      ; $C8E7: 85 00
    LDA #$C9                     ; $C8E9: A9 C9
    STA $01                      ; $C8EB: 85 01
    LDA $00                      ; $C8ED: A5 00
    CLC                          ; $C8EF: 18
    ADC $45                      ; $C8F0: 65 45
    STA $00                      ; $C8F2: 85 00
    LDA $01                      ; $C8F4: A5 01
    ADC #$00                     ; $C8F6: 69 00
    STA $01                      ; $C8F8: 85 01
    JSR Func_B00_C989            ; $C8FA: 20 89 C9
    INC $40                      ; $C8FD: E6 40
    INC $40                      ; $C8FF: E6 40
    DEC $46                      ; $C901: C6 46
    BNE Loc_B00_C8AE             ; $C903: D0 A9
    INC $44                      ; $C905: E6 44
    INC $44                      ; $C907: E6 44
    INC $44                      ; $C909: E6 44
    JMP Loc_B00_C89B             ; $C90B: 4C 9B C8

Loc_B00_C90E:
    LDA #$01                     ; $C90E: A9 01
    JSR Func_B00_C60C            ; $C910: 20 0C C6
    JSR Func_B00_EF76            ; $C913: 20 76 EF
    JSR Func_B00_F064            ; $C916: 20 64 F0
    LDA #$14                     ; $C919: A9 14
    JSR Func_B00_C60C            ; $C91B: 20 0C C6
    LDX $22                      ; $C91E: A6 22
    CPX #$09                     ; $C920: E0 09
    BEQ Loc_B00_C925             ; $C922: F0 01
    INX                          ; $C924: E8

Loc_B00_C925:
    STX $22                      ; $C925: 86 22
    LDA $E1                      ; $C927: A5 E1
    BNE Loc_B00_C92E             ; $C929: D0 03
    STX $BE                      ; $C92B: 86 BE
    RTS                          ; $C92D: 60

Loc_B00_C92E:
    STX $BF                      ; $C92E: 86 BF
    RTS                          ; $C930: 60
    .incbin "assets/extra-life-tiles.bin", $0000, $0020
    .incbin "assets/extra-life-palettes.bin", $0000, $0010
    .incbin "assets/extra-life-layout.bin", $0000, $0028
Func_B00_C989:
    LDA $03                      ; $C989: A5 03
    STA a:PPUADDR                  ; $C98B: 8D 06 20
    LDA $02                      ; $C98E: A5 02
    STA a:PPUADDR                  ; $C990: 8D 06 20
    LDY #$00                     ; $C993: A0 00

Loc_B00_C995:
    LDA ($00),Y                  ; $C995: B1 00
    BEQ Loc_B00_C9A0             ; $C997: F0 07
    JSR WritePpuDataAndReturn            ; $C999: 20 26 C0
    INY                          ; $C99C: C8
    JMP Loc_B00_C995             ; $C99D: 4C 95 C9

Loc_B00_C9A0:
    RTS                          ; $C9A0: 60

Func_B00_C9A1:
    LDX #$AC                     ; $C9A1: A2 AC
    LDY #$04                     ; $C9A3: A0 04
    JSR Func_B00_CD34            ; $C9A5: 20 34 CD
    LDA #$00                     ; $C9A8: A9 00
    JSR Func_B00_CD3D            ; $C9AA: 20 3D CD
    RTS                          ; $C9AD: 60

Func_B00_C9AE:
    LDA $57                      ; $C9AE: A5 57
    BNE Loc_B00_C9C8             ; $C9B0: D0 16
    LDA $E5                      ; $C9B2: A5 E5
    BNE Func_B00_C9A1            ; $C9B4: D0 EB
    LDA $9B                      ; $C9B6: A5 9B
    BNE Loc_B00_C9C8             ; $C9B8: D0 0E
    LDA $E1                      ; $C9BA: A5 E1
    BEQ Loc_B00_C9C4             ; $C9BC: F0 06
    LDA $E9                      ; $C9BE: A5 E9
    BEQ Loc_B00_C9C8             ; $C9C0: F0 06
    BNE Loc_B00_C9C9             ; $C9C2: D0 05

Loc_B00_C9C4:
    LDA $E8                      ; $C9C4: A5 E8
    BNE Loc_B00_C9C9             ; $C9C6: D0 01

Loc_B00_C9C8:
    RTS                          ; $C9C8: 60

Loc_B00_C9C9:
    LDA $AC                      ; $C9C9: A5 AC
    BNE Loc_B00_CA13             ; $C9CB: D0 46
    INC $AF                      ; $C9CD: E6 AF
    LDA $AF                      ; $C9CF: A5 AF
    CMP #$64                     ; $C9D1: C9 64
    BNE Loc_B00_CA12             ; $C9D3: D0 3D
    LDX #$00                     ; $C9D5: A2 00
    LDA a:$0723                  ; $C9D7: AD 23 07
    CMP #$78                     ; $C9DA: C9 78
    BCC Loc_B00_C9E0             ; $C9DC: 90 02
    LDX #$05                     ; $C9DE: A2 05

Loc_B00_C9E0:
    LDA a:$CAB6,X                ; $C9E0: BD B6 CA
    STA $AD                      ; $C9E3: 85 AD
    LDA a:$CAB9,X                ; $C9E5: BD B9 CA
    STA $AE                      ; $C9E8: 85 AE
    LDA #$01                     ; $C9EA: A9 01
    STA $AC                      ; $C9EC: 85 AC
    LDA #$02                     ; $C9EE: A9 02
    STA $AF                      ; $C9F0: 85 AF
    LDY #$00                     ; $C9F2: A0 00
    LDA a:$CAB7,X                ; $C9F4: BD B7 CA
    JSR Func_B00_D1C4            ; $C9F7: 20 C4 D1
    LDA a:$CAB8,X                ; $C9FA: BD B8 CA
    JSR Func_B00_D1A1            ; $C9FD: 20 A1 D1
    LDA a:$0720                  ; $CA00: AD 20 07
    CMP #$30                     ; $CA03: C9 30
    BCS Loc_B00_CA09             ; $CA05: B0 02
    LDA #$30                     ; $CA07: A9 30

Loc_B00_CA09:
    JSR Func_B00_D191            ; $CA09: 20 91 D1
    LDA a:$CABA,X                ; $CA0C: BD BA CA
    JSR Func_B00_D1B7            ; $CA0F: 20 B7 D1

Loc_B00_CA12:
    RTS                          ; $CA12: 60

Loc_B00_CA13:
    CMP #$02                     ; $CA13: C9 02
    BEQ Loc_B00_CA69             ; $CA15: F0 52
    JSR Func_B00_CA79            ; $CA17: 20 79 CA
    LDA $AC                      ; $CA1A: A5 AC
    CMP #$02                     ; $CA1C: C9 02
    BEQ Loc_B00_CA69             ; $CA1E: F0 49
    LDY #$00                     ; $CA20: A0 00
    LDX a:$0703                  ; $CA22: AE 03 07
    LDA $AD                      ; $CA25: A5 AD
    BEQ Loc_B00_CA30             ; $CA27: F0 07
    INX                          ; $CA29: E8
    CPX #$F0                     ; $CA2A: E0 F0
    BNE Loc_B00_CA35             ; $CA2C: D0 07
    BEQ Loc_B00_CA65             ; $CA2E: F0 35

Loc_B00_CA30:
    DEX                          ; $CA30: CA
    CPX #$00                     ; $CA31: E0 00
    BEQ Loc_B00_CA65             ; $CA33: F0 30

Loc_B00_CA35:
    TXA                          ; $CA35: 8A
    JSR Func_B00_D1C4            ; $CA36: 20 C4 D1
    LDX $AE                      ; $CA39: A6 AE
    CPX #$2F                     ; $CA3B: E0 2F
    BNE Loc_B00_CA41             ; $CA3D: D0 02
    LDX #$FF                     ; $CA3F: A2 FF

Loc_B00_CA41:
    INX                          ; $CA41: E8
    STX $AE                      ; $CA42: 86 AE
    LDA a:$0700                  ; $CA44: AD 00 07
    CLC                          ; $CA47: 18
    ADC a:$CAC0,X                ; $CA48: 7D C0 CA
    JSR Func_B00_D191            ; $CA4B: 20 91 D1
    LDX $AF                      ; $CA4E: A6 AF
    CPX #$06                     ; $CA50: E0 06
    BNE Loc_B00_CA56             ; $CA52: D0 02
    LDX #$00                     ; $CA54: A2 00

Loc_B00_CA56:
    INX                          ; $CA56: E8
    INX                          ; $CA57: E8
    STX $AF                      ; $CA58: 86 AF
    LDA a:$0701                  ; $CA5A: AD 01 07
    AND #$F8                     ; $CA5D: 29 F8
    ORA $AF                      ; $CA5F: 05 AF
    JSR Func_B00_D1A1            ; $CA61: 20 A1 D1
    RTS                          ; $CA64: 60

Loc_B00_CA65:
    JSR Func_B00_C9A1            ; $CA65: 20 A1 C9
    RTS                          ; $CA68: 60

Loc_B00_CA69:
    DEC $AF                      ; $CA69: C6 AF
    BNE Loc_B00_CA71             ; $CA6B: D0 04
    JSR Func_B00_C9A1            ; $CA6D: 20 A1 C9
    RTS                          ; $CA70: 60

Loc_B00_CA71:
    LDY #$00                     ; $CA71: A0 00
    LDA #$EC                     ; $CA73: A9 EC
    JSR Func_B00_D1A1            ; $CA75: 20 A1 D1
    RTS                          ; $CA78: 60

Func_B00_CA79:
    LDA $AC                      ; $CA79: A5 AC
    BEQ Loc_B00_CAB5             ; $CA7B: F0 38
    LDA $57                      ; $CA7D: A5 57
    BNE Loc_B00_CAB5             ; $CA7F: D0 34
    LDA a:$0703                  ; $CA81: AD 03 07
    SEC                          ; $CA84: 38
    SBC a:$0723                  ; $CA85: ED 23 07
    JSR Func_B00_D2A1            ; $CA88: 20 A1 D2
    TAX                          ; $CA8B: AA
    LDA a:$0700                  ; $CA8C: AD 00 07
    SEC                          ; $CA8F: 38
    SBC a:$0720                  ; $CA90: ED 20 07
    JSR Func_B00_D2A1            ; $CA93: 20 A1 D2
    TAY                          ; $CA96: A8
    CPX #$0A                     ; $CA97: E0 0A
    BCS Loc_B00_CAB5             ; $CA99: B0 1A
    CPY #$0A                     ; $CA9B: C0 0A
    BCS Loc_B00_CAB5             ; $CA9D: B0 16
    LDA a:$0702                  ; $CA9F: AD 02 07
    BEQ Loc_B00_CAA7             ; $CAA2: F0 03
    JMP Loc_B00_D669             ; $CAA4: 4C 69 D6

Loc_B00_CAA7:
    LDA #$14                     ; $CAA7: A9 14
    STA $AF                      ; $CAA9: 85 AF
    LDA #$02                     ; $CAAB: A9 02
    STA $AC                      ; $CAAD: 85 AC
    JSR Func_B00_F0B1            ; $CAAF: 20 B1 F0
    JSR Func_B00_C6A6            ; $CAB2: 20 A6 C6

Loc_B00_CAB5:
    RTS                          ; $CAB5: 60

; Manifest-backed actor-configurations; original CPU $CAB6-$CABF.
HelicopterConfigurations:
    .incbin "assets/actor-configurations.bin", $0000, $000A

; Manifest-backed actor-motion; original CPU $CAC0-$CAEF.
HelicopterMotionDeltas:
    .incbin "assets/actor-motion.bin", $0000, $0030
Func_B00_CAF0:
    LDA #$F8                     ; $CAF0: A9 F8
    STA a:$071C                  ; $CAF2: 8D 1C 07
    STA a:$071D                  ; $CAF5: 8D 1D 07
    STA a:$071E                  ; $CAF8: 8D 1E 07
    STA a:$071F                  ; $CAFB: 8D 1F 07
    LDA #$00                     ; $CAFE: A9 00
    STA $9C                      ; $CB00: 85 9C
    STA $9D                      ; $CB02: 85 9D
    RTS                          ; $CB04: 60

Func_B00_CB05:
    LDA $53                      ; $CB05: A5 53
    BEQ Loc_B00_CB5D             ; $CB07: F0 54
    LDA a:$0720                  ; $CB09: AD 20 07
    AND #$0F                     ; $CB0C: 29 0F
    BNE Loc_B00_CB5D             ; $CB0E: D0 4D
    LDX a:$0723                  ; $CB10: AE 23 07
    LDY a:$0720                  ; $CB13: AC 20 07
    JSR Func_B00_E01D            ; $CB16: 20 1D E0
    CMP #$01                     ; $CB19: C9 01
    BEQ Loc_B00_CB21             ; $CB1B: F0 04
    CMP #$02                     ; $CB1D: C9 02
    BNE Loc_B00_CB5D             ; $CB1F: D0 3C

Loc_B00_CB21:
    LDA a:$0721                  ; $CB21: AD 21 07
    CMP #$80                     ; $CB24: C9 80
    BCC Loc_B00_CB5D             ; $CB26: 90 35
    AND #$08                     ; $CB28: 29 08
    BEQ Loc_B00_CB37             ; $CB2A: F0 0B
    LDA a:$0723                  ; $CB2C: AD 23 07
    CLC                          ; $CB2F: 18
    ADC #$0E                     ; $CB30: 69 0E
    LDX #$7E                     ; $CB32: A2 7E
    JMP Loc_B00_CB3F             ; $CB34: 4C 3F CB

Loc_B00_CB37:
    LDA a:$0723                  ; $CB37: AD 23 07
    SEC                          ; $CB3A: 38
    SBC #$06                     ; $CB3B: E9 06
    LDX #$6E                     ; $CB3D: A2 6E

Loc_B00_CB3F:
    STA a:$071F                  ; $CB3F: 8D 1F 07
    LDA a:$0720                  ; $CB42: AD 20 07
    AND #$F0                     ; $CB45: 29 F0
    CLC                          ; $CB47: 18
    ADC #$08                     ; $CB48: 69 08
    STA a:$071C                  ; $CB4A: 8D 1C 07
    STX a:$071D                  ; $CB4D: 8E 1D 07
    LDA #$00                     ; $CB50: A9 00
    STA a:$071E                  ; $CB52: 8D 1E 07
    LDA #$01                     ; $CB55: A9 01
    STA $9C                      ; $CB57: 85 9C
    LDA #$05                     ; $CB59: A9 05
    STA $9D                      ; $CB5B: 85 9D

Loc_B00_CB5D:
    RTS                          ; $CB5D: 60

Func_B00_CB5E:
    LDA $9C                      ; $CB5E: A5 9C
    BEQ Loc_B00_CB69             ; $CB60: F0 07
    DEC $9D                      ; $CB62: C6 9D
    BNE Loc_B00_CB69             ; $CB64: D0 03
    JSR Func_B00_CAF0            ; $CB66: 20 F0 CA

Loc_B00_CB69:
    RTS                          ; $CB69: 60

Func_B00_CB6A:
    LDA $9A                      ; $CB6A: A5 9A
    BEQ Loc_B00_CB6F             ; $CB6C: F0 01
    RTS                          ; $CB6E: 60

Loc_B00_CB6F:
    LDA $E5                      ; $CB6F: A5 E5
    BNE Loc_B00_CBA0             ; $CB71: D0 2D
    LDA $57                      ; $CB73: A5 57
    BNE Loc_B00_CBA0             ; $CB75: D0 29
    LDA $8F                      ; $CB77: A5 8F
    BEQ Loc_B00_CB84             ; $CB79: F0 09
    LDX $E3                      ; $CB7B: A6 E3
    CPX #$0A                     ; $CB7D: E0 0A
    BNE Loc_B00_CB8C             ; $CB7F: D0 0B
    JMP Loc_B00_CB8A             ; $CB81: 4C 8A CB

Loc_B00_CB84:
    LDX $E3                      ; $CB84: A6 E3
    CPX #$64                     ; $CB86: E0 64
    BNE Loc_B00_CB8C             ; $CB88: D0 02

Loc_B00_CB8A:
    LDX #$FF                     ; $CB8A: A2 FF

Loc_B00_CB8C:
    INX                          ; $CB8C: E8
    STX $E3                      ; $CB8D: 86 E3
    CPX #$00                     ; $CB8F: E0 00
    BNE Loc_B00_CBA0             ; $CB91: D0 0D
    DEC $21                      ; $CB93: C6 21
    LDA $21                      ; $CB95: A5 21
    BEQ Loc_B00_CBA1             ; $CB97: F0 08
    CMP #$0A                     ; $CB99: C9 0A
    BCS Loc_B00_CBA0             ; $CB9B: B0 03
    JSR Func_B00_F080            ; $CB9D: 20 80 F0

Loc_B00_CBA0:
    RTS                          ; $CBA0: 60

Loc_B00_CBA1:
    JSR Func_B00_C270            ; $CBA1: 20 70 C2
    JMP Loc_B00_D669             ; $CBA4: 4C 69 D6

Func_B00_CBA7:
    LDA #$70                     ; $CBA7: A9 70
    JSR Func_B00_CD3D            ; $CBA9: 20 3D CD
    LDA #$80                     ; $CBAC: A9 80
    JSR Func_B00_CD3D            ; $CBAE: 20 3D CD
    LDX #$A8                     ; $CBB1: A2 A8
    LDY #$04                     ; $CBB3: A0 04
    JSR Func_B00_CD34            ; $CBB5: 20 34 CD

Loc_B00_CBB8:
    RTS                          ; $CBB8: 60

Func_B00_CBB9:
    LDA $9A                      ; $CBB9: A5 9A
    BEQ Loc_B00_CBBE             ; $CBBB: F0 01
    RTS                          ; $CBBD: 60

Loc_B00_CBBE:
    LDA $8F                      ; $CBBE: A5 8F
    BEQ Loc_B00_CBC3             ; $CBC0: F0 01

Loc_B00_CBC2:
    RTS                          ; $CBC2: 60

Loc_B00_CBC3:
    LDA $E5                      ; $CBC3: A5 E5
    BNE Loc_B00_CBC2             ; $CBC5: D0 FB
    LDA $57                      ; $CBC7: A5 57
    BNE Loc_B00_CBC2             ; $CBC9: D0 F7
    LDA $E4                      ; $CBCB: A5 E4
    CMP $2C                      ; $CBCD: C5 2C
    BNE Loc_B00_CBB8             ; $CBCF: D0 E7
    JSR Func_B00_CC79            ; $CBD1: 20 79 CC
    LDX #$30                     ; $CBD4: A2 30
    LDY #$30                     ; $CBD6: A0 30
    JSR Func_B00_CD4D            ; $CBD8: 20 4D CD
    INC $AA                      ; $CBDB: E6 AA
    LDA $AA                      ; $CBDD: A5 AA
    AND #$3F                     ; $CBDF: 29 3F
    CMP #$20                     ; $CBE1: C9 20
    BCC Loc_B00_CBEF             ; $CBE3: 90 0A
    LDX #$48                     ; $CBE5: A2 48
    LDY #$20                     ; $CBE7: A0 20
    JSR Func_B00_CD68            ; $CBE9: 20 68 CD
    JMP Loc_B00_CBF4             ; $CBEC: 4C F4 CB

Loc_B00_CBEF:
    LDA #$70                     ; $CBEF: A9 70
    JSR Func_B00_CD3D            ; $CBF1: 20 3D CD

Loc_B00_CBF4:
    LDA a:$0723                  ; $CBF4: AD 23 07
    SEC                          ; $CBF7: 38
    SBC a:$0783                  ; $CBF8: ED 83 07
    JSR Func_B00_D2A1            ; $CBFB: 20 A1 D2
    TAX                          ; $CBFE: AA
    LDA a:$0720                  ; $CBFF: AD 20 07
    SEC                          ; $CC02: 38
    SBC a:$0780                  ; $CC03: ED 80 07
    JSR Func_B00_D2A1            ; $CC06: 20 A1 D2
    TAY                          ; $CC09: A8
    CPX #$0E                     ; $CC0A: E0 0E
    BCS Loc_B00_CC41             ; $CC0C: B0 33
    CPY #$0E                     ; $CC0E: C0 0E
    BCS Loc_B00_CC41             ; $CC10: B0 2F
    LDA #$70                     ; $CC12: A9 70
    JSR Func_B00_CD3D            ; $CC14: 20 3D CD
    LDX #$3C                     ; $CC17: A2 3C
    LDY #$30                     ; $CC19: A0 30
    JSR Func_B00_DFFC            ; $CC1B: 20 FC DF
    LDA #$86                     ; $CC1E: A9 86
    JSR Func_B00_DFE8            ; $CC20: 20 E8 DF
    LDX #$34                     ; $CC23: A2 34
    LDY #$34                     ; $CC25: A0 34
    JSR Func_B00_CD83            ; $CC27: 20 83 CD
    LDX #$24                     ; $CC2A: A2 24
    LDY #$30                     ; $CC2C: A0 30
    JSR Func_B00_CD4D            ; $CC2E: 20 4D CD
    JSR Func_B00_CCF8            ; $CC31: 20 F8 CC
    JSR Func_B00_CAF0            ; $CC34: 20 F0 CA
    JSR Func_B00_CC42            ; $CC37: 20 42 CC
    LDA #$01                     ; $CC3A: A9 01
    STA $E5                      ; $CC3C: 85 E5
    JSR Func_B00_F144            ; $CC3E: 20 44 F1

Loc_B00_CC41:
    RTS                          ; $CC41: 60

Func_B00_CC42:
    LDA $60                      ; $CC42: A5 60
    CMP #$02                     ; $CC44: C9 02
    BEQ Loc_B00_CC54             ; $CC46: F0 0C
    LDA #$02                     ; $CC48: A9 02
    STA $67                      ; $CC4A: 85 67
    LDA #$0B                     ; $CC4C: A9 0B
    STA $61                      ; $CC4E: 85 61
    LDA #$14                     ; $CC50: A9 14
    STA $65                      ; $CC52: 85 65

Loc_B00_CC54:
    LDA $68                      ; $CC54: A5 68
    CMP #$02                     ; $CC56: C9 02
    BEQ Loc_B00_CC66             ; $CC58: F0 0C
    LDA #$02                     ; $CC5A: A9 02
    STA $6F                      ; $CC5C: 85 6F
    LDA #$0B                     ; $CC5E: A9 0B
    STA $69                      ; $CC60: 85 69
    LDA #$14                     ; $CC62: A9 14
    STA $6D                      ; $CC64: 85 6D

Loc_B00_CC66:
    LDA $70                      ; $CC66: A5 70
    CMP #$02                     ; $CC68: C9 02
    BEQ Loc_B00_CC78             ; $CC6A: F0 0C
    LDA #$02                     ; $CC6C: A9 02
    STA $77                      ; $CC6E: 85 77
    LDA #$0B                     ; $CC70: A9 0B
    STA $71                      ; $CC72: 85 71
    LDA #$14                     ; $CC74: A9 14
    STA $75                      ; $CC76: 85 75

Loc_B00_CC78:
    RTS                          ; $CC78: 60

Func_B00_CC79:
    LDA $A8                      ; $CC79: A5 A8
    BEQ Loc_B00_CC7E             ; $CC7B: F0 01
    RTS                          ; $CC7D: 60

Loc_B00_CC7E:
    LDA #$01                     ; $CC7E: A9 01
    STA $A8                      ; $CC80: 85 A8
    JSR Func_B00_CD21            ; $CC82: 20 21 CD
    LDA #$C4                     ; $CC85: A9 C4
    STA $02                      ; $CC87: 85 02
    LDA #$20                     ; $CC89: A9 20
    STA $03                      ; $CC8B: 85 03
    LDA #$DC                     ; $CC8D: A9 DC
    STA $00                      ; $CC8F: 85 00
    LDA #$CC                     ; $CC91: A9 CC
    STA $01                      ; $CC93: 85 01
    JSR Func_B00_EBD7            ; $CC95: 20 D7 EB
    LDA #$E4                     ; $CC98: A9 E4
    STA $02                      ; $CC9A: 85 02
    LDA #$20                     ; $CC9C: A9 20
    STA $03                      ; $CC9E: 85 03
    LDA #$E3                     ; $CCA0: A9 E3
    STA $00                      ; $CCA2: 85 00
    LDA #$CC                     ; $CCA4: A9 CC
    STA $01                      ; $CCA6: 85 01
    JSR Func_B00_EBD7            ; $CCA8: 20 D7 EB
    JSR Func_B00_CD21            ; $CCAB: 20 21 CD
    RTS                          ; $CCAE: 60

Func_B00_CCAF:
    JSR Func_B00_CD21            ; $CCAF: 20 21 CD
    LDA #$C4                     ; $CCB2: A9 C4
    STA $02                      ; $CCB4: 85 02
    LDA #$20                     ; $CCB6: A9 20
    STA $03                      ; $CCB8: 85 03
    LDA #$EA                     ; $CCBA: A9 EA
    STA $00                      ; $CCBC: 85 00
    LDA #$CC                     ; $CCBE: A9 CC
    STA $01                      ; $CCC0: 85 01
    JSR Func_B00_EBD7            ; $CCC2: 20 D7 EB
    LDA #$E4                     ; $CCC5: A9 E4
    STA $02                      ; $CCC7: 85 02
    LDA #$20                     ; $CCC9: A9 20
    STA $03                      ; $CCCB: 85 03
    LDA #$F1                     ; $CCCD: A9 F1
    STA $00                      ; $CCCF: 85 00
    LDA #$CC                     ; $CCD1: A9 CC
    STA $01                      ; $CCD3: 85 01
    JSR Func_B00_EBD7            ; $CCD5: 20 D7 EB
    JSR Func_B00_CD21            ; $CCD8: 20 21 CD
    RTS                          ; $CCDB: 60
    .incbin "assets/goal-banner-rows.bin", $0000, $001C
Func_B00_CCF8:
    JSR Func_B00_CD21            ; $CCF8: 20 21 CD
    LDA #$C4                     ; $CCFB: A9 C4
    STA $02                      ; $CCFD: 85 02
    LDA #$20                     ; $CCFF: A9 20
    STA $03                      ; $CD01: 85 03
    JSR Func_B00_CD15            ; $CD03: 20 15 CD
    LDA #$E4                     ; $CD06: A9 E4
    STA $02                      ; $CD08: 85 02
    LDA #$20                     ; $CD0A: A9 20
    STA $03                      ; $CD0C: 85 03
    JSR Func_B00_CD15            ; $CD0E: 20 15 CD
    JSR Func_B00_CD21            ; $CD11: 20 21 CD
    RTS                          ; $CD14: 60

Func_B00_CD15:
    LDA #$2D                     ; $CD15: A9 2D
    STA $00                      ; $CD17: 85 00
    LDA #$CD                     ; $CD19: A9 CD
    STA $01                      ; $CD1B: 85 01
    JSR Func_B00_EBD7            ; $CD1D: 20 D7 EB
    RTS                          ; $CD20: 60

Func_B00_CD21:
    JSR Func_B00_EC08            ; $CD21: 20 08 EC
    LDA #$01                     ; $CD24: A9 01
    STA NmiFramePending                      ; $CD26: 85 26

Loc_B00_CD28:
    LDA NmiFramePending                      ; $CD28: A5 26
    BNE Loc_B00_CD28             ; $CD2A: D0 FC
    RTS                          ; $CD2C: 60
    .incbin "assets/blank-banner-row.bin", $0000, $0007
Func_B00_CD34:
    LDA #$00                     ; $CD34: A9 00
    STA $00,X                    ; $CD36: 95 00
    INX                          ; $CD38: E8
    DEY                          ; $CD39: 88
    BNE Func_B00_CD34            ; $CD3A: D0 F8
    RTS                          ; $CD3C: 60

Func_B00_CD3D:
    TAY                          ; $CD3D: A8
    LDA #$F8                     ; $CD3E: A9 F8
    JSR Func_B00_D191            ; $CD40: 20 91 D1
    JSR Func_B00_D1A1            ; $CD43: 20 A1 D1
    JSR Func_B00_D1B7            ; $CD46: 20 B7 D1
    JSR Func_B00_D1C4            ; $CD49: 20 C4 D1
    RTS                          ; $CD4C: 60

Func_B00_CD4D:
    STX $40                      ; $CD4D: 86 40
    STY $42                      ; $CD4F: 84 42
    LDY #$80                     ; $CD51: A0 80
    LDA $42                      ; $CD53: A5 42
    JSR Func_B00_D191            ; $CD55: 20 91 D1
    LDA #$E0                     ; $CD58: A9 E0
    JSR Func_B00_D1A1            ; $CD5A: 20 A1 D1
    LDA #$21                     ; $CD5D: A9 21
    JSR Func_B00_D1B7            ; $CD5F: 20 B7 D1
    LDA $40                      ; $CD62: A5 40
    JSR Func_B00_D1C4            ; $CD64: 20 C4 D1
    RTS                          ; $CD67: 60

Func_B00_CD68:
    STX $40                      ; $CD68: 86 40
    STY $42                      ; $CD6A: 84 42
    LDY #$70                     ; $CD6C: A0 70
    LDA $42                      ; $CD6E: A5 42
    JSR Func_B00_D191            ; $CD70: 20 91 D1
    LDA #$E2                     ; $CD73: A9 E2
    JSR Func_B00_D1A1            ; $CD75: 20 A1 D1
    LDA #$00                     ; $CD78: A9 00
    JSR Func_B00_D1B7            ; $CD7A: 20 B7 D1
    LDA $40                      ; $CD7D: A5 40
    JSR Func_B00_D1C4            ; $CD7F: 20 C4 D1
    RTS                          ; $CD82: 60

Func_B00_CD83:
    STX a:$071B                  ; $CD83: 8E 1B 07
    STY a:$0718                  ; $CD86: 8C 18 07
    LDA #$EF                     ; $CD89: A9 EF
    STA a:$0719                  ; $CD8B: 8D 19 07
    LDA #$01                     ; $CD8E: A9 01
    STA a:$071A                  ; $CD90: 8D 1A 07
    RTS                          ; $CD93: 60

Func_B00_CD94:
    LDA $9A                      ; $CD94: A5 9A
    BEQ Loc_B00_CD99             ; $CD96: F0 01
    RTS                          ; $CD98: 60

Loc_B00_CD99:
    LDA $8F                      ; $CD99: A5 8F
    BNE Loc_B00_CD9E             ; $CD9B: D0 01

Loc_B00_CD9D:
    RTS                          ; $CD9D: 60

Loc_B00_CD9E:
    LDA $57                      ; $CD9E: A5 57
    BNE Loc_B00_CD9D             ; $CDA0: D0 FB
    LDA $A8                      ; $CDA2: A5 A8
    BNE Loc_B00_CDAF             ; $CDA4: D0 09
    LDA #$01                     ; $CDA6: A9 01
    STA $A8                      ; $CDA8: 85 A8
    LDA #$50                     ; $CDAA: A9 50
    STA a:$0780                  ; $CDAC: 8D 80 07

Loc_B00_CDAF:
    INC $A9                      ; $CDAF: E6 A9
    LDA $A9                      ; $CDB1: A5 A9
    AND #$0F                     ; $CDB3: 29 0F
    TAX                          ; $CDB5: AA
    LDA a:$CE4F,X                ; $CDB6: BD 4F CE
    CLC                          ; $CDB9: 18
    ADC a:$0780                  ; $CDBA: 6D 80 07
    TAY                          ; $CDBD: A8
    LDX #$70                     ; $CDBE: A2 70
    JSR Func_B00_CD4D            ; $CDC0: 20 4D CD
    INC $AA                      ; $CDC3: E6 AA
    LDA $AA                      ; $CDC5: A5 AA
    AND #$3F                     ; $CDC7: 29 3F
    CMP #$20                     ; $CDC9: C9 20
    BCC Loc_B00_CDD7             ; $CDCB: 90 0A
    LDX #$80                     ; $CDCD: A2 80
    LDY #$44                     ; $CDCF: A0 44
    JSR Func_B00_CD68            ; $CDD1: 20 68 CD
    JMP Loc_B00_CDDC             ; $CDD4: 4C DC CD

Loc_B00_CDD7:
    LDA #$70                     ; $CDD7: A9 70
    JSR Func_B00_CD3D            ; $CDD9: 20 3D CD

Loc_B00_CDDC:
    LDA a:$0723                  ; $CDDC: AD 23 07
    SEC                          ; $CDDF: 38
    SBC a:$0783                  ; $CDE0: ED 83 07
    JSR Func_B00_D2A1            ; $CDE3: 20 A1 D2
    TAX                          ; $CDE6: AA
    LDA a:$0720                  ; $CDE7: AD 20 07
    SEC                          ; $CDEA: 38
    SBC a:$0780                  ; $CDEB: ED 80 07
    JSR Func_B00_D2A1            ; $CDEE: 20 A1 D2
    TAY                          ; $CDF1: A8
    CPX #$0E                     ; $CDF2: E0 0E
    BCS Loc_B00_CE4E             ; $CDF4: B0 58
    CPY #$0E                     ; $CDF6: C0 0E
    BCS Loc_B00_CE4E             ; $CDF8: B0 54
    JSR Func_B00_F2DC            ; $CDFA: 20 DC F2
    LDA #$30                     ; $CDFD: A9 30
    JSR Func_B00_CD3D            ; $CDFF: 20 3D CD
    LDA #$70                     ; $CE02: A9 70
    JSR Func_B00_CD3D            ; $CE04: 20 3D CD
    LDX #$84                     ; $CE07: A2 84
    LDY #$50                     ; $CE09: A0 50
    JSR Func_B00_DFFC            ; $CE0B: 20 FC DF
    LDA #$86                     ; $CE0E: A9 86
    JSR Func_B00_DFE8            ; $CE10: 20 E8 DF
    LDX #$7C                     ; $CE13: A2 7C
    LDY #$54                     ; $CE15: A0 54
    JSR Func_B00_CD83            ; $CE17: 20 83 CD
    LDX #$6C                     ; $CE1A: A2 6C
    LDY #$50                     ; $CE1C: A0 50
    JSR Func_B00_CD4D            ; $CE1E: 20 4D CD
    JSR Func_B00_CAF0            ; $CE21: 20 F0 CA
    JSR Func_B00_D068            ; $CE24: 20 68 D0
    JSR Func_B00_C9A1            ; $CE27: 20 A1 C9
    LDA #$02                     ; $CE2A: A9 02
    JSR Func_B00_C60C            ; $CE2C: 20 0C C6
    JSR Func_B00_CE5F            ; $CE2F: 20 5F CE
    JSR Func_B00_F09A            ; $CE32: 20 9A F0
    LDA #$03                     ; $CE35: A9 03
    JSR Func_B00_C60C            ; $CE37: 20 0C C6
    JSR Func_B00_CE88            ; $CE3A: 20 88 CE
    JSR Func_B00_F0B1            ; $CE3D: 20 B1 F0
    LDA #$04                     ; $CE40: A9 04
    JSR Func_B00_C60C            ; $CE42: 20 0C C6
    JSR Func_B00_F2D4            ; $CE45: 20 D4 F2
    JSR Func_B00_C843            ; $CE48: 20 43 C8
    JMP Func_B00_C277            ; $CE4B: 4C 77 C2

Loc_B00_CE4E:
    RTS                          ; $CE4E: 60
    .incbin "assets/bonus-goal-bob-deltas.bin", $0000, $0010
Func_B00_CE5F:
    JSR Func_B00_CE79            ; $CE5F: 20 79 CE
    LDY #$40                     ; $CE62: A0 40
    LDA #$48                     ; $CE64: A9 48
    JSR Func_B00_D191            ; $CE66: 20 91 D1
    LDA #$08                     ; $CE69: A9 08
    JSR Func_B00_D1A1            ; $CE6B: 20 A1 D1
    LDA #$01                     ; $CE6E: A9 01
    JSR Func_B00_D1B7            ; $CE70: 20 B7 D1
    LDA #$78                     ; $CE73: A9 78
    JSR Func_B00_D1C4            ; $CE75: 20 C4 D1
    RTS                          ; $CE78: 60

Func_B00_CE79:
    LDA #$F8                     ; $CE79: A9 F8
    STA a:$0718                  ; $CE7B: 8D 18 07
    STA a:$0719                  ; $CE7E: 8D 19 07
    STA a:$071A                  ; $CE81: 8D 1A 07
    STA a:$071B                  ; $CE84: 8D 1B 07
    RTS                          ; $CE87: 60

Func_B00_CE88:
    LDY #$40                     ; $CE88: A0 40
    LDX #$00                     ; $CE8A: A2 00

Loc_B00_CE8C:
    LDA a:$CEAF,X                ; $CE8C: BD AF CE
    JSR Func_B00_D191            ; $CE8F: 20 91 D1
    LDA a:$CEB3,X                ; $CE92: BD B3 CE
    JSR Func_B00_D1A1            ; $CE95: 20 A1 D1
    LDA a:$CEB7,X                ; $CE98: BD B7 CE
    JSR Func_B00_D1B7            ; $CE9B: 20 B7 D1
    LDA a:$CEBB,X                ; $CE9E: BD BB CE
    JSR Func_B00_D1C4            ; $CEA1: 20 C4 D1
    TYA                          ; $CEA4: 98
    CLC                          ; $CEA5: 18
    ADC #$10                     ; $CEA6: 69 10
    TAY                          ; $CEA8: A8
    INX                          ; $CEA9: E8
    CPX #$04                     ; $CEAA: E0 04
    BNE Loc_B00_CE8C             ; $CEAC: D0 DE
    RTS                          ; $CEAE: 60
    .incbin "assets/bonus-reward-oam.bin", $0000, $0010
Func_B00_CEBF:
    LDX #$00                     ; $CEBF: A2 00

Loc_B00_CEC1:
    LDA a:$CECC,X                ; $CEC1: BD CC CE
    STA $78,X                    ; $CEC4: 95 78
    INX                          ; $CEC6: E8
    CPX #$10                     ; $CEC7: E0 10
    BNE Loc_B00_CEC1             ; $CEC9: D0 F6
    RTS                          ; $CECB: 60
    .incbin "assets/bonus-hazard-config.bin", $0000, $0020
Func_B00_CEEC:
    LDA $9A                      ; $CEEC: A5 9A
    BEQ Loc_B00_CEF1             ; $CEEE: F0 01
    RTS                          ; $CEF0: 60

Loc_B00_CEF1:
    LDA $8F                      ; $CEF1: A5 8F
    BNE Loc_B00_CEF6             ; $CEF3: D0 01
    RTS                          ; $CEF5: 60

Loc_B00_CEF6:
    LDA $57                      ; $CEF6: A5 57
    BNE Loc_B00_CF36             ; $CEF8: D0 3C
    LDA #$00                     ; $CEFA: A9 00
    STA $44                      ; $CEFC: 85 44
    LDA #$00                     ; $CEFE: A9 00
    STA $45                      ; $CF00: 85 45
    LDA $8F                      ; $CF02: A5 8F
    STA $47                      ; $CF04: 85 47

Loc_B00_CF06:
    LDX $44                      ; $CF06: A6 44
    LDY #$00                     ; $CF08: A0 00

Loc_B00_CF0A:
    LDA $78,X                    ; $CF0A: B5 78
    STA a:$58,Y                  ; $CF0C: 99 58 00
    INX                          ; $CF0F: E8
    INY                          ; $CF10: C8
    CPY #$04                     ; $CF11: C0 04
    BNE Loc_B00_CF0A             ; $CF13: D0 F5
    JSR Func_B00_CF37            ; $CF15: 20 37 CF
    LDX $44                      ; $CF18: A6 44
    LDY #$00                     ; $CF1A: A0 00

Loc_B00_CF1C:
    LDA a:$58,Y                  ; $CF1C: B9 58 00
    STA $78,X                    ; $CF1F: 95 78
    INX                          ; $CF21: E8
    INY                          ; $CF22: C8
    CPY #$04                     ; $CF23: C0 04
    BNE Loc_B00_CF1C             ; $CF25: D0 F5
    LDA $44                      ; $CF27: A5 44
    CLC                          ; $CF29: 18
    ADC #$04                     ; $CF2A: 69 04
    STA $44                      ; $CF2C: 85 44
    INC $45                      ; $CF2E: E6 45
    LDA $45                      ; $CF30: A5 45
    CMP $47                      ; $CF32: C5 47
    BNE Loc_B00_CF06             ; $CF34: D0 D0

Loc_B00_CF36:
    RTS                          ; $CF36: 60

Func_B00_CF37:
    LDA $58                      ; $CF37: A5 58
    BNE Loc_B00_CF78             ; $CF39: D0 3D
    INC $5A                      ; $CF3B: E6 5A
    LDA $5A                      ; $CF3D: A5 5A
    CMP #$64                     ; $CF3F: C9 64
    BNE Loc_B00_CF67             ; $CF41: D0 24
    LDY $45                      ; $CF43: A4 45
    LDX $44                      ; $CF45: A6 44
    LDA a:$CEDC,Y                ; $CF47: B9 DC CE
    STA a:$0730,X                ; $CF4A: 9D 30 07
    LDA a:$CEE0,Y                ; $CF4D: B9 E0 CE
    STA a:$0731,X                ; $CF50: 9D 31 07
    LDA a:$CEE4,Y                ; $CF53: B9 E4 CE
    STA a:$0732,X                ; $CF56: 9D 32 07
    LDA a:$CEE8,Y                ; $CF59: B9 E8 CE
    STA a:$0733,X                ; $CF5C: 9D 33 07
    LDA #$01                     ; $CF5F: A9 01
    STA $58                      ; $CF61: 85 58
    LDA #$00                     ; $CF63: A9 00
    STA $5A                      ; $CF65: 85 5A

Loc_B00_CF67:
    RTS                          ; $CF67: 60

Loc_B00_CF68:
    LDX $44                      ; $CF68: A6 44
    LDA #$60                     ; $CF6A: A9 60
    STA a:$0731,X                ; $CF6C: 9D 31 07
    LDA #$00                     ; $CF6F: A9 00
    STA $58                      ; $CF71: 85 58
    LDA #$00                     ; $CF73: A9 00
    STA $5A                      ; $CF75: 85 5A
    RTS                          ; $CF77: 60

Loc_B00_CF78:
    JSR Func_B00_CFD2            ; $CF78: 20 D2 CF
    LDX $44                      ; $CF7B: A6 44
    LDA a:$0731,X                ; $CF7D: BD 31 07
    CLC                          ; $CF80: 18
    ADC #$01                     ; $CF81: 69 01
    AND #$F3                     ; $CF83: 29 F3
    STA a:$0731,X                ; $CF85: 9D 31 07
    LDA $59                      ; $CF88: A5 59
    BEQ Loc_B00_CF99             ; $CF8A: F0 0D
    INC a:$0733,X                ; $CF8C: FE 33 07
    LDA a:$0733,X                ; $CF8F: BD 33 07
    CMP #$F8                     ; $CF92: C9 F8
    BNE Loc_B00_CFA4             ; $CF94: D0 0E
    JMP Loc_B00_CF68             ; $CF96: 4C 68 CF

Loc_B00_CF99:
    DEC a:$0733,X                ; $CF99: DE 33 07
    LDA a:$0733,X                ; $CF9C: BD 33 07
    BNE Loc_B00_CFA4             ; $CF9F: D0 03
    JMP Loc_B00_CF68             ; $CFA1: 4C 68 CF

Loc_B00_CFA4:
    LDA $5B                      ; $CFA4: A5 5B
    BEQ Loc_B00_CFBE             ; $CFA6: F0 16
    INC a:$0730,X                ; $CFA8: FE 30 07
    INC $5A                      ; $CFAB: E6 5A
    LDA $5A                      ; $CFAD: A5 5A
    CMP #$28                     ; $CFAF: C9 28
    BNE Loc_B00_CFD1             ; $CFB1: D0 1E
    LDA #$00                     ; $CFB3: A9 00
    STA $5A                      ; $CFB5: 85 5A
    LDA #$00                     ; $CFB7: A9 00
    STA $5B                      ; $CFB9: 85 5B
    JMP Loc_B00_CFD1             ; $CFBB: 4C D1 CF

Loc_B00_CFBE:
    DEC a:$0730,X                ; $CFBE: DE 30 07
    INC $5A                      ; $CFC1: E6 5A
    LDA $5A                      ; $CFC3: A5 5A
    CMP #$28                     ; $CFC5: C9 28
    BNE Loc_B00_CFD1             ; $CFC7: D0 08
    LDA #$00                     ; $CFC9: A9 00
    STA $5A                      ; $CFCB: 85 5A
    LDA #$01                     ; $CFCD: A9 01
    STA $5B                      ; $CFCF: 85 5B

Loc_B00_CFD1:
    RTS                          ; $CFD1: 60

Func_B00_CFD2:
    LDX $44                      ; $CFD2: A6 44
    LDA a:$0723                  ; $CFD4: AD 23 07
    CLC                          ; $CFD7: 18
    ADC #$08                     ; $CFD8: 69 08
    STA $46                      ; $CFDA: 85 46
    LDA a:$0733,X                ; $CFDC: BD 33 07
    CLC                          ; $CFDF: 18
    ADC #$04                     ; $CFE0: 69 04
    SEC                          ; $CFE2: 38
    SBC $46                      ; $CFE3: E5 46
    JSR Func_B00_D2A1            ; $CFE5: 20 A1 D2
    CMP #$08                     ; $CFE8: C9 08
    BCS Loc_B00_D007             ; $CFEA: B0 1B
    LDA a:$0720                  ; $CFEC: AD 20 07
    CLC                          ; $CFEF: 18
    ADC #$08                     ; $CFF0: 69 08
    STA $46                      ; $CFF2: 85 46
    LDA a:$0730,X                ; $CFF4: BD 30 07
    CLC                          ; $CFF7: 18
    ADC #$04                     ; $CFF8: 69 04
    SEC                          ; $CFFA: 38
    SBC $46                      ; $CFFB: E5 46
    JSR Func_B00_D2A1            ; $CFFD: 20 A1 D2
    CMP #$08                     ; $D000: C9 08
    BCS Loc_B00_D007             ; $D002: B0 03
    JMP Loc_B00_D669             ; $D004: 4C 69 D6

Loc_B00_D007:
    RTS                          ; $D007: 60

Func_B00_D008:
    LDA $9A                      ; $D008: A5 9A
    BEQ Loc_B00_D00D             ; $D00A: F0 01
    RTS                          ; $D00C: 60

Loc_B00_D00D:
    LDA $8C                      ; $D00D: A5 8C
    BEQ Loc_B00_D022             ; $D00F: F0 11
    INC $8D                      ; $D011: E6 8D
    LDA $8D                      ; $D013: A5 8D
    CMP #$0A                     ; $D015: C9 0A
    BNE Loc_B00_D022             ; $D017: D0 09
    LDA #$60                     ; $D019: A9 60
    JSR Func_B00_D034            ; $D01B: 20 34 D0
    LDA #$00                     ; $D01E: A9 00
    STA $8C                      ; $D020: 85 8C

Loc_B00_D022:
    RTS                          ; $D022: 60

Func_B00_D023:
    STX a:$0713                  ; $D023: 8E 13 07
    TXA                          ; $D026: 8A
    CLC                          ; $D027: 18
    ADC #$08                     ; $D028: 69 08
    STA a:$0717                  ; $D02A: 8D 17 07
    STY a:$0710                  ; $D02D: 8C 10 07
    STY a:$0714                  ; $D030: 8C 14 07
    RTS                          ; $D033: 60

Func_B00_D034:
    STA a:$0711                  ; $D034: 8D 11 07
    CLC                          ; $D037: 18
    ADC #$01                     ; $D038: 69 01
    STA a:$0715                  ; $D03A: 8D 15 07
    RTS                          ; $D03D: 60

Func_B00_D03E:
    LDX #$00                     ; $D03E: A2 00

Loc_B00_D040:
    LDA a:$0600,X                ; $D040: BD 00 06
    CMP #$05                     ; $D043: C9 05
    BEQ Loc_B00_D053             ; $D045: F0 0C
    CMP #$06                     ; $D047: C9 06
    BEQ Loc_B00_D053             ; $D049: F0 08
    CMP #$08                     ; $D04B: C9 08
    BEQ Loc_B00_D053             ; $D04D: F0 04
    CMP #$09                     ; $D04F: C9 09
    BNE Loc_B00_D058             ; $D051: D0 05

Loc_B00_D053:
    LDA #$00                     ; $D053: A9 00
    STA a:$0600,X                ; $D055: 9D 00 06

Loc_B00_D058:
    INX                          ; $D058: E8
    BNE Loc_B00_D040             ; $D059: D0 E5
    RTS                          ; $D05B: 60

Func_B00_D05C:
    LDX #$90                     ; $D05C: A2 90
    LDY #$0A                     ; $D05E: A0 0A
    JSR Func_B00_CD34            ; $D060: 20 34 CD
    LDA #$00                     ; $D063: A9 00
    STA $E4                      ; $D065: 85 E4
    RTS                          ; $D067: 60

Func_B00_D068:
    LDA #$90                     ; $D068: A9 90
    JSR Func_B00_CD3D            ; $D06A: 20 3D CD
    LDA #$A0                     ; $D06D: A9 A0
    JSR Func_B00_CD3D            ; $D06F: 20 3D CD
    LDA #$B0                     ; $D072: A9 B0
    JSR Func_B00_CD3D            ; $D074: 20 3D CD
    LDA #$C0                     ; $D077: A9 C0
    JSR Func_B00_CD3D            ; $D079: 20 3D CD
    LDA #$D0                     ; $D07C: A9 D0
    JSR Func_B00_CD3D            ; $D07E: 20 3D CD
    RTS                          ; $D081: 60

Func_B00_D082:
    LDA $9A                      ; $D082: A5 9A
    BEQ Loc_B00_D087             ; $D084: F0 01
    RTS                          ; $D086: 60

Loc_B00_D087:
    LDA #$90                     ; $D087: A9 90
    STA $06                      ; $D089: 85 06
    LDA #$00                     ; $D08B: A9 00
    STA $07                      ; $D08D: 85 07
    LDA #$90                     ; $D08F: A9 90
    STA $08                      ; $D091: 85 08
    LDA #$07                     ; $D093: A9 07
    STA $09                      ; $D095: 85 09
    LDA $2C                      ; $D097: A5 2C
    STA $49                      ; $D099: 85 49

Loc_B00_D09B:
    LDY #$00                     ; $D09B: A0 00
    LDA ($06),Y                  ; $D09D: B1 06
    STA $58                      ; $D09F: 85 58
    INY                          ; $D0A1: C8
    LDA ($06),Y                  ; $D0A2: B1 06
    STA $59                      ; $D0A4: 85 59
    LDY #$03                     ; $D0A6: A0 03

Loc_B00_D0A8:
    LDA ($08),Y                  ; $D0A8: B1 08
    STA a:$5A,Y                  ; $D0AA: 99 5A 00
    DEY                          ; $D0AD: 88
    BPL Loc_B00_D0A8             ; $D0AE: 10 F8
    JSR Func_B00_D0DB            ; $D0B0: 20 DB D0
    LDY #$00                     ; $D0B3: A0 00
    LDA $58                      ; $D0B5: A5 58
    STA ($06),Y                  ; $D0B7: 91 06
    INY                          ; $D0B9: C8
    LDA $59                      ; $D0BA: A5 59
    STA ($06),Y                  ; $D0BC: 91 06
    LDY #$03                     ; $D0BE: A0 03

Loc_B00_D0C0:
    LDA a:$5A,Y                  ; $D0C0: B9 5A 00
    STA ($08),Y                  ; $D0C3: 91 08
    DEY                          ; $D0C5: 88
    BPL Loc_B00_D0C0             ; $D0C6: 10 F8
    LDA $06                      ; $D0C8: A5 06
    CLC                          ; $D0CA: 18
    ADC #$02                     ; $D0CB: 69 02
    STA $06                      ; $D0CD: 85 06
    LDA $08                      ; $D0CF: A5 08
    CLC                          ; $D0D1: 18
    ADC #$10                     ; $D0D2: 69 10
    STA $08                      ; $D0D4: 85 08
    DEC $49                      ; $D0D6: C6 49
    BNE Loc_B00_D09B             ; $D0D8: D0 C1
    RTS                          ; $D0DA: 60

Func_B00_D0DB:
    LDA $58                      ; $D0DB: A5 58
    BNE Loc_B00_D117             ; $D0DD: D0 38
    LDA $57                      ; $D0DF: A5 57
    BNE Loc_B00_D116             ; $D0E1: D0 33
    LDA $E5                      ; $D0E3: A5 E5
    BNE Loc_B00_D116             ; $D0E5: D0 2F
    JSR Func_B00_D15D            ; $D0E7: 20 5D D1
    LDA $5D                      ; $D0EA: A5 5D
    SEC                          ; $D0EC: 38
    SBC a:$0723                  ; $D0ED: ED 23 07
    JSR Func_B00_D2A1            ; $D0F0: 20 A1 D2
    TAX                          ; $D0F3: AA
    LDA $5A                      ; $D0F4: A5 5A
    SEC                          ; $D0F6: 38
    SBC a:$0720                  ; $D0F7: ED 20 07
    JSR Func_B00_D2A1            ; $D0FA: 20 A1 D2
    TAY                          ; $D0FD: A8
    CPX #$0C                     ; $D0FE: E0 0C
    BCS Loc_B00_D116             ; $D100: B0 14
    CPY #$0C                     ; $D102: C0 0C
    BCS Loc_B00_D116             ; $D104: B0 10
    LDA #$01                     ; $D106: A9 01
    STA $58                      ; $D108: 85 58
    LDA #$1E                     ; $D10A: A9 1E
    STA $59                      ; $D10C: 85 59
    JSR Func_B00_F09A            ; $D10E: 20 9A F0
    JSR Func_B00_C6AB            ; $D111: 20 AB C6
    INC $E4                      ; $D114: E6 E4

Loc_B00_D116:
    RTS                          ; $D116: 60

Loc_B00_D117:
    LDA $59                      ; $D117: A5 59
    BEQ Loc_B00_D157             ; $D119: F0 3C
    DEC $59                      ; $D11B: C6 59
    LDX #$60                     ; $D11D: A2 60
    CMP #$01                     ; $D11F: C9 01
    BEQ Loc_B00_D13D             ; $D121: F0 1A
    LDX #$CC                     ; $D123: A2 CC
    CMP #$0F                     ; $D125: C9 0F
    BCC Loc_B00_D13D             ; $D127: 90 14
    LDX #$CA                     ; $D129: A2 CA
    CMP #$15                     ; $D12B: C9 15
    BCC Loc_B00_D13D             ; $D12D: 90 0E
    LDX #$C8                     ; $D12F: A2 C8
    CMP #$18                     ; $D131: C9 18
    BCC Loc_B00_D13D             ; $D133: 90 08
    LDX #$C6                     ; $D135: A2 C6
    CMP #$1B                     ; $D137: C9 1B
    BCC Loc_B00_D13D             ; $D139: 90 02
    LDX #$C4                     ; $D13B: A2 C4

Loc_B00_D13D:
    TXA                          ; $D13D: 8A
    LDY $08                      ; $D13E: A4 08
    STA $5B                      ; $D140: 85 5B
    JSR Func_B00_D1A1            ; $D142: 20 A1 D1
    LDA #$02                     ; $D145: A9 02
    STA $5C                      ; $D147: 85 5C
    JSR Func_B00_D1B7            ; $D149: 20 B7 D1
    LDA $5A                      ; $D14C: A5 5A
    SEC                          ; $D14E: 38
    SBC #$01                     ; $D14F: E9 01
    STA $5A                      ; $D151: 85 5A
    JSR Func_B00_D191            ; $D153: 20 91 D1
    RTS                          ; $D156: 60

Loc_B00_D157:
    LDA $08                      ; $D157: A5 08
    JSR Func_B00_CD3D            ; $D159: 20 3D CD
    RTS                          ; $D15C: 60

Func_B00_D15D:
    LDA $8F                      ; $D15D: A5 8F
    BEQ Loc_B00_D190             ; $D15F: F0 2F
    LDA $59                      ; $D161: A5 59
    BEQ Loc_B00_D17C             ; $D163: F0 17
    LDA $5A                      ; $D165: A5 5A
    CLC                          ; $D167: 18
    ADC $8F                      ; $D168: 65 8F
    STA $5A                      ; $D16A: 85 5A
    LDY $08                      ; $D16C: A4 08
    JSR Func_B00_D191            ; $D16E: 20 91 D1
    CMP #$A0                     ; $D171: C9 A0
    BCC Loc_B00_D190             ; $D173: 90 1B
    LDA #$00                     ; $D175: A9 00
    STA $59                      ; $D177: 85 59
    JMP Loc_B00_D190             ; $D179: 4C 90 D1

Loc_B00_D17C:
    LDA $5A                      ; $D17C: A5 5A
    SEC                          ; $D17E: 38
    SBC $8F                      ; $D17F: E5 8F
    STA $5A                      ; $D181: 85 5A
    LDY $08                      ; $D183: A4 08
    JSR Func_B00_D191            ; $D185: 20 91 D1
    CMP #$60                     ; $D188: C9 60
    BCS Loc_B00_D190             ; $D18A: B0 04
    LDA #$01                     ; $D18C: A9 01
    STA $59                      ; $D18E: 85 59

Loc_B00_D190:
    RTS                          ; $D190: 60

Func_B00_D191:
    STA a:$0700,Y                ; $D191: 99 00 07
    STA a:$0704,Y                ; $D194: 99 04 07
    CLC                          ; $D197: 18
    ADC #$08                     ; $D198: 69 08
    STA a:$0708,Y                ; $D19A: 99 08 07
    STA a:$070C,Y                ; $D19D: 99 0C 07
    RTS                          ; $D1A0: 60

Func_B00_D1A1:
    STA a:$0701,Y                ; $D1A1: 99 01 07
    CLC                          ; $D1A4: 18
    ADC #$01                     ; $D1A5: 69 01
    STA a:$0705,Y                ; $D1A7: 99 05 07
    CLC                          ; $D1AA: 18
    ADC #$0F                     ; $D1AB: 69 0F
    STA a:$070D,Y                ; $D1AD: 99 0D 07
    CLC                          ; $D1B0: 18
    ADC #$01                     ; $D1B1: 69 01
    STA a:$0709,Y                ; $D1B3: 99 09 07
    RTS                          ; $D1B6: 60

Func_B00_D1B7:
    STA a:$0702,Y                ; $D1B7: 99 02 07
    STA a:$0706,Y                ; $D1BA: 99 06 07
    STA a:$070A,Y                ; $D1BD: 99 0A 07
    STA a:$070E,Y                ; $D1C0: 99 0E 07
    RTS                          ; $D1C3: 60

Func_B00_D1C4:
    STA a:$0703,Y                ; $D1C4: 99 03 07
    STA a:$070F,Y                ; $D1C7: 99 0F 07
    CLC                          ; $D1CA: 18
    ADC #$08                     ; $D1CB: 69 08
    STA a:$0707,Y                ; $D1CD: 99 07 07
    STA a:$070B,Y                ; $D1D0: 99 0B 07
    RTS                          ; $D1D3: 60

Func_B00_D1D4:
    LDX #$00                     ; $D1D4: A2 00
    TXA                          ; $D1D6: 8A
    LDY #$04                     ; $D1D7: A0 04

Loc_B00_D1D9:
    STA $88,X                    ; $D1D9: 95 88
    INX                          ; $D1DB: E8
    DEY                          ; $D1DC: 88
    BNE Loc_B00_D1D9             ; $D1DD: D0 FA
    RTS                          ; $D1DF: 60

Func_B00_D1E0:
    LDA $8F                      ; $D1E0: A5 8F
    BEQ Loc_B00_D1F2             ; $D1E2: F0 0E
    LDA #$60                     ; $D1E4: A9 60
    LDY #$E0                     ; $D1E6: A0 E0
    JSR Func_B00_D1A1            ; $D1E8: 20 A1 D1
    LDA #$60                     ; $D1EB: A9 60
    LDY #$F0                     ; $D1ED: A0 F0
    JSR Func_B00_D1A1            ; $D1EF: 20 A1 D1

Loc_B00_D1F2:
    RTS                          ; $D1F2: 60

Func_B00_D1F3:
    LDA $9A                      ; $D1F3: A5 9A
    BEQ Loc_B00_D1F8             ; $D1F5: F0 01
    RTS                          ; $D1F7: 60

Loc_B00_D1F8:
    LDA #$88                     ; $D1F8: A9 88
    STA $02                      ; $D1FA: 85 02
    LDA #$00                     ; $D1FC: A9 00
    STA $03                      ; $D1FE: 85 03
    LDA #$E0                     ; $D200: A9 E0
    STA $45                      ; $D202: 85 45
    LDA #$02                     ; $D204: A9 02
    STA $46                      ; $D206: 85 46

Loc_B00_D208:
    JSR Func_B00_D21E            ; $D208: 20 1E D2
    LDA $02                      ; $D20B: A5 02
    CLC                          ; $D20D: 18
    ADC #$02                     ; $D20E: 69 02
    STA $02                      ; $D210: 85 02
    LDA $45                      ; $D212: A5 45
    CLC                          ; $D214: 18
    ADC #$10                     ; $D215: 69 10
    STA $45                      ; $D217: 85 45
    DEC $46                      ; $D219: C6 46
    BNE Loc_B00_D208             ; $D21B: D0 EB
    RTS                          ; $D21D: 60

Func_B00_D21E:
    LDY #$00                     ; $D21E: A0 00
    LDA ($02),Y                  ; $D220: B1 02
    BEQ Loc_B00_D23A             ; $D222: F0 16
    INY                          ; $D224: C8
    LDA ($02),Y                  ; $D225: B1 02
    SEC                          ; $D227: 38
    SBC #$01                     ; $D228: E9 01
    STA ($02),Y                  ; $D22A: 91 02
    BNE Loc_B00_D23A             ; $D22C: D0 0C
    DEY                          ; $D22E: 88
    LDA #$00                     ; $D22F: A9 00
    STA ($02),Y                  ; $D231: 91 02
    LDA #$C0                     ; $D233: A9 C0
    LDY $45                      ; $D235: A4 45
    JSR Func_B00_D1A1            ; $D237: 20 A1 D1

Loc_B00_D23A:
    RTS                          ; $D23A: 60

Func_B00_D23B:
    LDA #$88                     ; $D23B: A9 88
    STA $02                      ; $D23D: 85 02
    LDA #$00                     ; $D23F: A9 00
    STA $03                      ; $D241: 85 03
    LDA #$E0                     ; $D243: A9 E0
    STA $45                      ; $D245: 85 45
    LDA #$02                     ; $D247: A9 02
    STA $46                      ; $D249: 85 46
    LDA #$01                     ; $D24B: A9 01
    STA $44                      ; $D24D: 85 44

Loc_B00_D24F:
    JSR Func_B00_D267            ; $D24F: 20 67 D2
    LDA $02                      ; $D252: A5 02
    CLC                          ; $D254: 18
    ADC #$02                     ; $D255: 69 02
    STA $02                      ; $D257: 85 02
    LDA $45                      ; $D259: A5 45
    CLC                          ; $D25B: 18
    ADC #$10                     ; $D25C: 69 10
    STA $45                      ; $D25E: 85 45
    DEC $46                      ; $D260: C6 46
    BNE Loc_B00_D24F             ; $D262: D0 EB
    LDA $44                      ; $D264: A5 44
    RTS                          ; $D266: 60

Func_B00_D267:
    LDY #$00                     ; $D267: A0 00
    LDA ($02),Y                  ; $D269: B1 02
    BNE Loc_B00_D2A0             ; $D26B: D0 33
    LDY $45                      ; $D26D: A4 45
    LDA $28                      ; $D26F: A5 28
    CLC                          ; $D271: 18
    ADC #$08                     ; $D272: 69 08
    AND #$F0                     ; $D274: 29 F0
    CMP a:$0703,Y                ; $D276: D9 03 07
    BNE Loc_B00_D2A0             ; $D279: D0 25
    LDA $29                      ; $D27B: A5 29
    CLC                          ; $D27D: 18
    ADC #$10                     ; $D27E: 69 10
    AND #$F0                     ; $D280: 29 F0
    CMP a:$0700,Y                ; $D282: D9 00 07
    BNE Loc_B00_D2A0             ; $D285: D0 19
    LDY #$00                     ; $D287: A0 00
    LDA #$01                     ; $D289: A9 01
    STA ($02),Y                  ; $D28B: 91 02
    INY                          ; $D28D: C8
    LDA #$03                     ; $D28E: A9 03
    STA ($02),Y                  ; $D290: 91 02
    LDA #$C2                     ; $D292: A9 C2
    LDY $45                      ; $D294: A4 45
    JSR Func_B00_D1A1            ; $D296: 20 A1 D1
    LDA #$00                     ; $D299: A9 00
    STA $44                      ; $D29B: 85 44
    JSR Func_B00_F0C8            ; $D29D: 20 C8 F0

Loc_B00_D2A0:
    RTS                          ; $D2A0: 60

Func_B00_D2A1:
    CMP #$80                     ; $D2A1: C9 80
    BCC Loc_B00_D2AA             ; $D2A3: 90 05
    EOR #$FF                     ; $D2A5: 49 FF
    CLC                          ; $D2A7: 18
    ADC #$01                     ; $D2A8: 69 01

Loc_B00_D2AA:
    RTS                          ; $D2AA: 60

Func_B00_D2AB:
    CLC                          ; $D2AB: 18
    ADC a:PtrTable_B00_DFD5,X    ; $D2AC: 7D D5 DF
    TAY                          ; $D2AF: A8
    CPX #$0B                     ; $D2B0: E0 0B
    BCS Loc_B00_D2BB             ; $D2B2: B0 07
    CMP #$C8                     ; $D2B4: C9 C8
    BCC Loc_B00_D2BB             ; $D2B6: 90 03
    LDA #$00                     ; $D2B8: A9 00
    TAY                          ; $D2BA: A8

Loc_B00_D2BB:
    RTS                          ; $D2BB: 60

Func_B00_D2BC:
    STX $C0                      ; $D2BC: 86 C0
    STY $C1                      ; $D2BE: 84 C1
    LDA #$00                     ; $D2C0: A9 00
    STA $0F                      ; $D2C2: 85 0F
    LDA $5F                      ; $D2C4: A5 5F
    BNE Loc_B00_D2DA             ; $D2C6: D0 12
    LDX $D3                      ; $D2C8: A6 D3
    LDY $D0                      ; $D2CA: A4 D0
    JSR Func_B00_E07B            ; $D2CC: 20 7B E0
    BNE Loc_B00_D2DD             ; $D2CF: D0 0C
    LDX $D3                      ; $D2D1: A6 D3
    LDY $D0                      ; $D2D3: A4 D0
    JSR Func_B00_E042            ; $D2D5: 20 42 E0
    BNE Loc_B00_D2DD             ; $D2D8: D0 03

Loc_B00_D2DA:
    JMP Func_B00_D532            ; $D2DA: 4C 32 D5

Loc_B00_D2DD:
    LDA $5C                      ; $D2DD: A5 5C
    BEQ Func_B00_D31C            ; $D2DF: F0 3B
    LDA $D0                      ; $D2E1: A5 D0
    CMP #$D0                     ; $D2E3: C9 D0
    BEQ Loc_B00_D306             ; $D2E5: F0 1F
    LDA $D0                      ; $D2E7: A5 D0
    AND #$0F                     ; $D2E9: 29 0F
    BNE Loc_B00_D2F8             ; $D2EB: D0 0B
    LDX $D3                      ; $D2ED: A6 D3
    LDY $D0                      ; $D2EF: A4 D0
    JSR Func_B00_E042            ; $D2F1: 20 42 E0
    CMP #$03                     ; $D2F4: C9 03
    BNE Loc_B00_D2FF             ; $D2F6: D0 07

Loc_B00_D2F8:
    LDA #$04                     ; $D2F8: A9 04
    STA $0F                      ; $D2FA: 85 0F
    JMP Func_B00_D532            ; $D2FC: 4C 32 D5

Loc_B00_D2FF:
    LDA #$00                     ; $D2FF: A9 00
    STA $5C                      ; $D301: 85 5C
    JMP Func_B00_D31C            ; $D303: 4C 1C D3

Loc_B00_D306:
    JSR Func_B00_D846            ; $D306: 20 46 D8
    LDA #$00                     ; $D309: A9 00
    STA $0F                      ; $D30B: 85 0F
    JMP Func_B00_D532            ; $D30D: 4C 32 D5

Func_B00_D310:
    LDA $D0                      ; $D310: A5 D0
    SEC                          ; $D312: 38
    SBC a:$0720                  ; $D313: ED 20 07
    JSR Func_B00_D2A1            ; $D316: 20 A1 D2
    CMP #$02                     ; $D319: C9 02
    RTS                          ; $D31B: 60

Func_B00_D31C:
    JSR Func_B00_D310            ; $D31C: 20 10 D3
    BCC Loc_B00_D324             ; $D31F: 90 03
    JMP Loc_B00_D3C2             ; $D321: 4C C2 D3

Loc_B00_D324:
    LDA $D3                      ; $D324: A5 D3
    CMP a:$0723                  ; $D326: CD 23 07
    BCC Loc_B00_D371             ; $D329: 90 46
    LDX $D3                      ; $D32B: A6 D3
    LDY $D0                      ; $D32D: A4 D0
    JSR Func_B00_E07B            ; $D32F: 20 7B E0
    BEQ Loc_B00_D338             ; $D332: F0 04
    CMP #$03                     ; $D334: C9 03
    BNE Loc_B00_D3B7             ; $D336: D0 7F

Loc_B00_D338:
    LDA #$02                     ; $D338: A9 02
    STA $0F                      ; $D33A: 85 0F
    LDA $D3                      ; $D33C: A5 D3
    CMP #$10                     ; $D33E: C9 10
    BCC Loc_B00_D36A             ; $D340: 90 28
    LDX $D3                      ; $D342: A6 D3
    LDY $D0                      ; $D344: A4 D0
    JSR Func_B00_E042            ; $D346: 20 42 E0
    LDY #$0F                     ; $D349: A0 0F
    LDA ($00),Y                  ; $D34B: B1 00
    BNE Loc_B00_D36A             ; $D34D: D0 1B
    LDX $D3                      ; $D34F: A6 D3
    LDY $D0                      ; $D351: A4 D0
    JSR Func_B00_E0AB            ; $D353: 20 AB E0
    BNE Loc_B00_D36A             ; $D356: D0 12
    LDA $D3                      ; $D358: A5 D3
    AND #$0F                     ; $D35A: 29 0F
    BNE Loc_B00_D36A             ; $D35C: D0 0C
    LDA #$82                     ; $D35E: A9 82
    STA $0F                      ; $D360: 85 0F
    LDA #$02                     ; $D362: A9 02
    STA $5B                      ; $D364: 85 5B
    LDA #$02                     ; $D366: A9 02
    STA $5A                      ; $D368: 85 5A

Loc_B00_D36A:
    LDA #$00                     ; $D36A: A9 00
    STA $5E                      ; $D36C: 85 5E
    JMP Func_B00_D532            ; $D36E: 4C 32 D5

Loc_B00_D371:
    LDX $D3                      ; $D371: A6 D3
    LDY $D0                      ; $D373: A4 D0
    JSR Func_B00_E07B            ; $D375: 20 7B E0
    BEQ Loc_B00_D37E             ; $D378: F0 04
    CMP #$03                     ; $D37A: C9 03
    BNE Loc_B00_D3B7             ; $D37C: D0 39

Loc_B00_D37E:
    LDA #$01                     ; $D37E: A9 01
    STA $0F                      ; $D380: 85 0F
    LDA #$E0                     ; $D382: A9 E0
    CMP $D3                      ; $D384: C5 D3
    BCC Loc_B00_D3B0             ; $D386: 90 28
    LDX $D3                      ; $D388: A6 D3
    LDY $D0                      ; $D38A: A4 D0
    JSR Func_B00_E042            ; $D38C: 20 42 E0
    LDY #$11                     ; $D38F: A0 11
    LDA ($00),Y                  ; $D391: B1 00
    BNE Loc_B00_D3B0             ; $D393: D0 1B
    LDX $D3                      ; $D395: A6 D3
    LDY $D0                      ; $D397: A4 D0
    JSR Func_B00_E0AB            ; $D399: 20 AB E0
    BNE Loc_B00_D3B0             ; $D39C: D0 12
    LDA $D3                      ; $D39E: A5 D3
    AND #$0F                     ; $D3A0: 29 0F
    BNE Loc_B00_D3B0             ; $D3A2: D0 0C
    LDA #$81                     ; $D3A4: A9 81
    STA $0F                      ; $D3A6: 85 0F
    LDA #$02                     ; $D3A8: A9 02
    STA $5B                      ; $D3AA: 85 5B
    LDA #$01                     ; $D3AC: A9 01
    STA $5A                      ; $D3AE: 85 5A

Loc_B00_D3B0:
    LDA #$01                     ; $D3B0: A9 01
    STA $5E                      ; $D3B2: 85 5E
    JMP Func_B00_D532            ; $D3B4: 4C 32 D5

Loc_B00_D3B7:
    LDA #$01                     ; $D3B7: A9 01
    STA $5C                      ; $D3B9: 85 5C
    LDA #$04                     ; $D3BB: A9 04
    STA $0F                      ; $D3BD: 85 0F
    JMP Func_B00_D532            ; $D3BF: 4C 32 D5

Loc_B00_D3C2:
    LDA $D0                      ; $D3C2: A5 D0
    CMP a:$0720                  ; $D3C4: CD 20 07
    BCC Loc_B00_D444             ; $D3C7: 90 7B
    LDX $D3                      ; $D3C9: A6 D3
    LDY $D0                      ; $D3CB: A4 D0
    JSR Func_B00_E07B            ; $D3CD: 20 7B E0
    CMP #$03                     ; $D3D0: C9 03
    BNE Loc_B00_D40D             ; $D3D2: D0 39
    LDA $D3                      ; $D3D4: A5 D3
    SEC                          ; $D3D6: 38
    SBC a:$0723                  ; $D3D7: ED 23 07
    JSR Func_B00_D2A1            ; $D3DA: 20 A1 D2
    CMP #$10                     ; $D3DD: C9 10
    BCC Loc_B00_D3F9             ; $D3DF: 90 18
    LDX $D3                      ; $D3E1: A6 D3
    LDY $D0                      ; $D3E3: A4 D0
    JSR Func_B00_E0AB            ; $D3E5: 20 AB E0
    BEQ Loc_B00_D406             ; $D3E8: F0 1C
    CMP #$03                     ; $D3EA: C9 03
    BEQ Loc_B00_D3F9             ; $D3EC: F0 0B
    LDA #$01                     ; $D3EE: A9 01
    STA $5C                      ; $D3F0: 85 5C
    LDA #$04                     ; $D3F2: A9 04
    STA $0F                      ; $D3F4: 85 0F
    JMP Func_B00_D532            ; $D3F6: 4C 32 D5

Loc_B00_D3F9:
    LDA $D3                      ; $D3F9: A5 D3
    CLC                          ; $D3FB: 18
    ADC #$08                     ; $D3FC: 69 08
    AND #$F0                     ; $D3FE: 29 F0
    TAX                          ; $D400: AA
    LDY $D0                      ; $D401: A4 D0
    JSR Func_B00_DA61            ; $D403: 20 61 DA

Loc_B00_D406:
    LDA #$08                     ; $D406: A9 08
    STA $0F                      ; $D408: 85 0F
    JMP Func_B00_D532            ; $D40A: 4C 32 D5

Loc_B00_D40D:
    LDX $D3                      ; $D40D: A6 D3
    LDY $D0                      ; $D40F: A4 D0
    JSR Func_B00_E0AB            ; $D411: 20 AB E0
    CMP #$03                     ; $D414: C9 03
    BNE Loc_B00_D47B             ; $D416: D0 63
    LDX $D3                      ; $D418: A6 D3
    LDY $D0                      ; $D41A: A4 D0
    JSR Func_B00_E042            ; $D41C: 20 42 E0
    CMP #$03                     ; $D41F: C9 03
    BEQ Loc_B00_D47B             ; $D421: F0 58
    LDA $50                      ; $D423: A5 50
    BEQ Loc_B00_D42A             ; $D425: F0 03
    JMP Loc_B00_D324             ; $D427: 4C 24 D3

Loc_B00_D42A:
    LDA $D3                      ; $D42A: A5 D3
    AND #$0F                     ; $D42C: 29 0F
    BNE Loc_B00_D47B             ; $D42E: D0 4B
    LDA #$00                     ; $D430: A9 00
    STA $5B                      ; $D432: 85 5B
    LDA #$08                     ; $D434: A9 08
    STA $5A                      ; $D436: 85 5A
    LDA #$8E                     ; $D438: A9 8E
    JSR Func_B00_DA45            ; $D43A: 20 45 DA
    LDA #$80                     ; $D43D: A9 80
    STA $0F                      ; $D43F: 85 0F
    JMP Func_B00_D532            ; $D441: 4C 32 D5

Loc_B00_D444:
    LDX $D3                      ; $D444: A6 D3
    LDY $D0                      ; $D446: A4 D0
    JSR Func_B00_E07B            ; $D448: 20 7B E0
    CMP #$03                     ; $D44B: C9 03
    BNE Loc_B00_D463             ; $D44D: D0 14
    LDX $D3                      ; $D44F: A6 D3
    LDY $D0                      ; $D451: A4 D0
    JSR Func_B00_E042            ; $D453: 20 42 E0
    BEQ Loc_B00_D45C             ; $D456: F0 04
    CMP #$03                     ; $D458: C9 03
    BNE Loc_B00_D47B             ; $D45A: D0 1F

Loc_B00_D45C:
    LDA #$04                     ; $D45C: A9 04
    STA $0F                      ; $D45E: 85 0F
    JMP Func_B00_D532            ; $D460: 4C 32 D5

Loc_B00_D463:
    LDA $D3                      ; $D463: A5 D3
    AND #$0F                     ; $D465: 29 0F
    BNE Loc_B00_D47B             ; $D467: D0 12
    LDX $D3                      ; $D469: A6 D3
    LDY $D0                      ; $D46B: A4 D0
    JSR Func_B00_E042            ; $D46D: 20 42 E0
    CMP #$03                     ; $D470: C9 03
    BNE Loc_B00_D47B             ; $D472: D0 07
    LDA #$04                     ; $D474: A9 04
    STA $0F                      ; $D476: 85 0F
    JMP Func_B00_D532            ; $D478: 4C 32 D5

Loc_B00_D47B:
    LDA $5E                      ; $D47B: A5 5E
    BNE Loc_B00_D4DD             ; $D47D: D0 5E
    LDA #$02                     ; $D47F: A9 02
    STA $0F                      ; $D481: 85 0F
    LDA $D3                      ; $D483: A5 D3
    CMP #$08                     ; $D485: C9 08
    BCS Loc_B00_D48C             ; $D487: B0 03
    JMP Loc_B00_D4D4             ; $D489: 4C D4 D4

Loc_B00_D48C:
    LDX $D3                      ; $D48C: A6 D3
    LDY $D0                      ; $D48E: A4 D0
    JSR Func_B00_E042            ; $D490: 20 42 E0
    LDY #$0F                     ; $D493: A0 0F
    LDA ($00),Y                  ; $D495: B1 00
    BNE Loc_B00_D4B4             ; $D497: D0 1B
    LDX $D3                      ; $D499: A6 D3
    LDY $D0                      ; $D49B: A4 D0
    JSR Func_B00_E0AB            ; $D49D: 20 AB E0
    BNE Loc_B00_D4B4             ; $D4A0: D0 12
    LDA $D3                      ; $D4A2: A5 D3
    AND #$0F                     ; $D4A4: 29 0F
    BNE Loc_B00_D4C7             ; $D4A6: D0 1F
    LDA #$82                     ; $D4A8: A9 82
    STA $0F                      ; $D4AA: 85 0F
    LDA #$02                     ; $D4AC: A9 02
    STA $5B                      ; $D4AE: 85 5B
    LDA #$02                     ; $D4B0: A9 02
    STA $5A                      ; $D4B2: 85 5A

Loc_B00_D4B4:
    LDA $D3                      ; $D4B4: A5 D3
    AND #$0F                     ; $D4B6: 29 0F
    BNE Loc_B00_D4C7             ; $D4B8: D0 0D
    LDX $D3                      ; $D4BA: A6 D3
    LDY $D0                      ; $D4BC: A4 D0
    JSR Func_B00_E0BF            ; $D4BE: 20 BF E0
    BEQ Loc_B00_D4C7             ; $D4C1: F0 04
    CMP #$03                     ; $D4C3: C9 03
    BNE Loc_B00_D4D4             ; $D4C5: D0 0D

Loc_B00_D4C7:
    LDX $D3                      ; $D4C7: A6 D3
    LDA $D0                      ; $D4C9: A5 D0
    AND #$F0                     ; $D4CB: 29 F0
    TAY                          ; $D4CD: A8
    JSR Func_B00_DA61            ; $D4CE: 20 61 DA
    JMP Func_B00_D532            ; $D4D1: 4C 32 D5

Loc_B00_D4D4:
    LDA $5E                      ; $D4D4: A5 5E
    EOR #$01                     ; $D4D6: 49 01
    STA $5E                      ; $D4D8: 85 5E
    JMP Func_B00_D532            ; $D4DA: 4C 32 D5

Loc_B00_D4DD:
    LDA #$01                     ; $D4DD: A9 01
    STA $0F                      ; $D4DF: 85 0F
    LDA $D3                      ; $D4E1: A5 D3
    CMP #$E8                     ; $D4E3: C9 E8
    BCC Loc_B00_D4EA             ; $D4E5: 90 03
    JMP Loc_B00_D4D4             ; $D4E7: 4C D4 D4

Loc_B00_D4EA:
    LDX $D3                      ; $D4EA: A6 D3
    LDY $D0                      ; $D4EC: A4 D0
    JSR Func_B00_E042            ; $D4EE: 20 42 E0
    LDY #$11                     ; $D4F1: A0 11
    LDA ($00),Y                  ; $D4F3: B1 00
    BNE Loc_B00_D512             ; $D4F5: D0 1B
    LDX $D3                      ; $D4F7: A6 D3
    LDY $D0                      ; $D4F9: A4 D0
    JSR Func_B00_E0AB            ; $D4FB: 20 AB E0
    BNE Loc_B00_D512             ; $D4FE: D0 12
    LDA $D3                      ; $D500: A5 D3
    AND #$0F                     ; $D502: 29 0F
    BNE Loc_B00_D525             ; $D504: D0 1F
    LDA #$81                     ; $D506: A9 81
    STA $0F                      ; $D508: 85 0F
    LDA #$02                     ; $D50A: A9 02
    STA $5B                      ; $D50C: 85 5B
    LDA #$01                     ; $D50E: A9 01
    STA $5A                      ; $D510: 85 5A

Loc_B00_D512:
    LDA $D3                      ; $D512: A5 D3
    AND #$0F                     ; $D514: 29 0F
    BNE Loc_B00_D525             ; $D516: D0 0D
    LDX $D3                      ; $D518: A6 D3
    LDY $D0                      ; $D51A: A4 D0
    JSR Func_B00_E0C7            ; $D51C: 20 C7 E0
    BEQ Loc_B00_D525             ; $D51F: F0 04
    CMP #$03                     ; $D521: C9 03
    BNE Loc_B00_D4D4             ; $D523: D0 AF

Loc_B00_D525:
    LDX $D3                      ; $D525: A6 D3
    LDA $D0                      ; $D527: A5 D0
    AND #$F0                     ; $D529: 29 F0
    TAY                          ; $D52B: A8
    JSR Func_B00_DA61            ; $D52C: 20 61 DA
    JMP Func_B00_D532            ; $D52F: 4C 32 D5

Func_B00_D532:
    LDX $C0                      ; $D532: A6 C0
    LDY $C1                      ; $D534: A4 C1
    LDA $0F                      ; $D536: A5 0F
    RTS                          ; $D538: 60

Func_B00_D539:
    LDX #$58                     ; $D539: A2 58
    LDY #$20                     ; $D53B: A0 20
    JSR Func_B00_CD34            ; $D53D: 20 34 CD
    LDA #$00                     ; $D540: A9 00
    STA $9B                      ; $D542: 85 9B
    RTS                          ; $D544: 60

Func_B00_D545:
    LDA $8F                      ; $D545: A5 8F
    BEQ Loc_B00_D55E             ; $D547: F0 15
    LDA #$60                     ; $D549: A9 60
    LDY #$40                     ; $D54B: A0 40
    JSR Func_B00_D1A1            ; $D54D: 20 A1 D1
    LDA #$60                     ; $D550: A9 60
    LDY #$50                     ; $D552: A0 50
    JSR Func_B00_D1A1            ; $D554: 20 A1 D1
    LDA #$60                     ; $D557: A9 60
    LDY #$60                     ; $D559: A0 60
    JSR Func_B00_D1A1            ; $D55B: 20 A1 D1

Loc_B00_D55E:
    RTS                          ; $D55E: 60

Func_B00_D55F:
    LDA $E5                      ; $D55F: A5 E5
    BEQ Loc_B00_D568             ; $D561: F0 05
    LDA $9A                      ; $D563: A5 9A
    BEQ Loc_B00_D578             ; $D565: F0 11
    RTS                          ; $D567: 60

Loc_B00_D568:
    LDA $9B                      ; $D568: A5 9B
    CLC                          ; $D56A: 18
    ADC #$01                     ; $D56B: 69 01
    STA $9B                      ; $D56D: 85 9B
    CMP #$03                     ; $D56F: C9 03
    BEQ Loc_B00_D574             ; $D571: F0 01
    RTS                          ; $D573: 60

Loc_B00_D574:
    LDA #$00                     ; $D574: A9 00
    STA $9B                      ; $D576: 85 9B

Loc_B00_D578:
    LDA #$60                     ; $D578: A9 60
    STA $06                      ; $D57A: 85 06
    LDA #$00                     ; $D57C: A9 00
    STA $07                      ; $D57E: 85 07
    LDA #$40                     ; $D580: A9 40
    STA $08                      ; $D582: 85 08
    LDA #$07                     ; $D584: A9 07
    STA $09                      ; $D586: 85 09
    LDA #$00                     ; $D588: A9 00
    STA $0D                      ; $D58A: 85 0D
    LDA $2B                      ; $D58C: A5 2B
    STA $49                      ; $D58E: 85 49
    LDA #$00                     ; $D590: A9 00
    STA $E7                      ; $D592: 85 E7

Loc_B00_D594:
    LDX #$00                     ; $D594: A2 00
    LDY #$00                     ; $D596: A0 00

Loc_B00_D598:
    LDA ($06),Y                  ; $D598: B1 06
    STA $58,X                    ; $D59A: 95 58
    INY                          ; $D59C: C8
    INX                          ; $D59D: E8
    CPY #$08                     ; $D59E: C0 08
    BNE Loc_B00_D598             ; $D5A0: D0 F6
    LDY #$00                     ; $D5A2: A0 00

Loc_B00_D5A4:
    LDA ($08),Y                  ; $D5A4: B1 08
    STA a:$D0,Y                  ; $D5A6: 99 D0 00
    INY                          ; $D5A9: C8
    CPY #$10                     ; $D5AA: C0 10
    BNE Loc_B00_D5A4             ; $D5AC: D0 F6
    LDA $D3                      ; $D5AE: A5 D3
    STA $C2                      ; $D5B0: 85 C2
    LDA $D0                      ; $D5B2: A5 D0
    STA $C3                      ; $D5B4: 85 C3
    JSR Func_B00_D6F4            ; $D5B6: 20 F4 D6
    JSR Func_B00_D679            ; $D5B9: 20 79 D6
    JSR Func_B00_D647            ; $D5BC: 20 47 D6
    JSR Func_B00_D5F3            ; $D5BF: 20 F3 D5
    LDX #$00                     ; $D5C2: A2 00
    LDY #$00                     ; $D5C4: A0 00

Loc_B00_D5C6:
    LDA $58,X                    ; $D5C6: B5 58
    STA ($06),Y                  ; $D5C8: 91 06
    INY                          ; $D5CA: C8
    INX                          ; $D5CB: E8
    CPY #$08                     ; $D5CC: C0 08
    BNE Loc_B00_D5C6             ; $D5CE: D0 F6
    LDY #$00                     ; $D5D0: A0 00

Loc_B00_D5D2:
    LDA a:$D0,Y                  ; $D5D2: B9 D0 00
    STA ($08),Y                  ; $D5D5: 91 08
    INY                          ; $D5D7: C8
    CPY #$10                     ; $D5D8: C0 10
    BNE Loc_B00_D5D2             ; $D5DA: D0 F6
    LDA $06                      ; $D5DC: A5 06
    CLC                          ; $D5DE: 18
    ADC #$08                     ; $D5DF: 69 08
    STA $06                      ; $D5E1: 85 06
    LDA $08                      ; $D5E3: A5 08
    CLC                          ; $D5E5: 18
    ADC #$10                     ; $D5E6: 69 10
    STA $08                      ; $D5E8: 85 08
    INC $0D                      ; $D5EA: E6 0D
    INC $0D                      ; $D5EC: E6 0D
    DEC $49                      ; $D5EE: C6 49
    BNE Loc_B00_D594             ; $D5F0: D0 A2
    RTS                          ; $D5F2: 60

Func_B00_D5F3:
    LDA $5F                      ; $D5F3: A5 5F
    ORA $57                      ; $D5F5: 05 57
    BNE Loc_B00_D646             ; $D5F7: D0 4D
    LDA $50                      ; $D5F9: A5 50
    BEQ Loc_B00_D646             ; $D5FB: F0 49
    LDA $8C                      ; $D5FD: A5 8C
    BNE Loc_B00_D646             ; $D5FF: D0 45
    LDA $D3                      ; $D601: A5 D3
    SEC                          ; $D603: 38
    SBC a:$0723                  ; $D604: ED 23 07
    JSR Func_B00_D2A1            ; $D607: 20 A1 D2
    TAX                          ; $D60A: AA
    LDA $D0                      ; $D60B: A5 D0
    SEC                          ; $D60D: 38
    SBC a:$0720                  ; $D60E: ED 20 07
    SEC                          ; $D611: 38
    SBC #$10                     ; $D612: E9 10
    JSR Func_B00_D2A1            ; $D614: 20 A1 D2
    TAY                          ; $D617: A8
    CPX #$0C                     ; $D618: E0 0C
    BCS Loc_B00_D646             ; $D61A: B0 2A
    CPY #$08                     ; $D61C: C0 08
    BCS Loc_B00_D646             ; $D61E: B0 26
    LDX $D3                      ; $D620: A6 D3
    LDA $D0                      ; $D622: A5 D0
    SEC                          ; $D624: 38
    SBC #$08                     ; $D625: E9 08
    TAY                          ; $D627: A8
    JSR Func_B00_D023            ; $D628: 20 23 D0
    LDA #$00                     ; $D62B: A9 00
    STA a:$0712                  ; $D62D: 8D 12 07
    STA a:$0716                  ; $D630: 8D 16 07
    LDA #$EA                     ; $D633: A9 EA
    JSR Func_B00_D034            ; $D635: 20 34 D0
    LDA #$01                     ; $D638: A9 01
    STA $8C                      ; $D63A: 85 8C
    LDA #$00                     ; $D63C: A9 00
    STA $8D                      ; $D63E: 85 8D
    JSR Func_B00_F0B1            ; $D640: 20 B1 F0
    JSR Func_B00_C69C            ; $D643: 20 9C C6

Loc_B00_D646:
    RTS                          ; $D646: 60

Func_B00_D647:
    LDA $5F                      ; $D647: A5 5F
    ORA $57                      ; $D649: 05 57
    BNE Loc_B00_D678             ; $D64B: D0 2B
    LDA $D3                      ; $D64D: A5 D3
    SEC                          ; $D64F: 38
    SBC a:$0723                  ; $D650: ED 23 07
    JSR Func_B00_D2A1            ; $D653: 20 A1 D2
    TAX                          ; $D656: AA
    LDA $D0                      ; $D657: A5 D0
    SEC                          ; $D659: 38
    SBC a:$0720                  ; $D65A: ED 20 07
    JSR Func_B00_D2A1            ; $D65D: 20 A1 D2
    TAY                          ; $D660: A8
    CPX #$0A                     ; $D661: E0 0A
    BCS Loc_B00_D678             ; $D663: B0 13
    CPY #$0A                     ; $D665: C0 0A
    BCS Loc_B00_D678             ; $D667: B0 0F

Loc_B00_D669:
    LDA #$02                     ; $D669: A9 02
    STA $57                      ; $D66B: 85 57
    LDA #$03                     ; $D66D: A9 03
    STA $51                      ; $D66F: 85 51
    LDA #$14                     ; $D671: A9 14
    STA $55                      ; $D673: 85 55
    JSR Func_B00_F0E8            ; $D675: 20 E8 F0

Loc_B00_D678:
    RTS                          ; $D678: 60

Func_B00_D679:
    LDA $E7                      ; $D679: A5 E7
    ORA $5F                      ; $D67B: 05 5F
    ORA $58                      ; $D67D: 05 58
    BNE Loc_B00_D6EA             ; $D67F: D0 69
    LDA #$40                     ; $D681: A9 40
    STA $0A                      ; $D683: 85 0A
    LDA #$07                     ; $D685: A9 07
    STA $0B                      ; $D687: 85 0B
    LDA #$60                     ; $D689: A9 60
    STA $10                      ; $D68B: 85 10
    LDA #$00                     ; $D68D: A9 00
    STA $11                      ; $D68F: 85 11
    LDA $2B                      ; $D691: A5 2B
    STA $0C                      ; $D693: 85 0C

Loc_B00_D695:
    LDA $0C                      ; $D695: A5 0C
    CMP $49                      ; $D697: C5 49
    BEQ Loc_B00_D6D8             ; $D699: F0 3D
    LDY #$07                     ; $D69B: A0 07
    LDA ($10),Y                  ; $D69D: B1 10
    BNE Loc_B00_D6D8             ; $D69F: D0 37
    LDY #$00                     ; $D6A1: A0 00
    LDA ($10),Y                  ; $D6A3: B1 10
    BNE Loc_B00_D6D8             ; $D6A5: D0 31
    LDY #$03                     ; $D6A7: A0 03
    LDA ($0A),Y                  ; $D6A9: B1 0A
    SEC                          ; $D6AB: 38
    SBC $D3                      ; $D6AC: E5 D3
    JSR Func_B00_D2A1            ; $D6AE: 20 A1 D2
    TAX                          ; $D6B1: AA
    LDY #$00                     ; $D6B2: A0 00
    LDA ($0A),Y                  ; $D6B4: B1 0A
    SEC                          ; $D6B6: 38
    SBC $D0                      ; $D6B7: E5 D0
    JSR Func_B00_D2A1            ; $D6B9: 20 A1 D2
    TAY                          ; $D6BC: A8
    CPX #$0E                     ; $D6BD: E0 0E
    BCS Loc_B00_D6D8             ; $D6BF: B0 17
    CPY #$0E                     ; $D6C1: C0 0E
    BCS Loc_B00_D6D8             ; $D6C3: B0 13
    LDX $C2                      ; $D6C5: A6 C2
    LDY $C3                      ; $D6C7: A4 C3
    JSR Func_B00_DA61            ; $D6C9: 20 61 DA
    LDX $5A                      ; $D6CC: A6 5A
    LDA a:$D6EB,X                ; $D6CE: BD EB D6
    STA $5A                      ; $D6D1: 85 5A
    LDA #$01                     ; $D6D3: A9 01
    STA $E7                      ; $D6D5: 85 E7
    RTS                          ; $D6D7: 60

Loc_B00_D6D8:
    LDA $0A                      ; $D6D8: A5 0A
    CLC                          ; $D6DA: 18
    ADC #$10                     ; $D6DB: 69 10
    STA $0A                      ; $D6DD: 85 0A
    LDA $10                      ; $D6DF: A5 10
    CLC                          ; $D6E1: 18
    ADC #$08                     ; $D6E2: 69 08
    STA $10                      ; $D6E4: 85 10
    DEC $0C                      ; $D6E6: C6 0C
    BNE Loc_B00_D695             ; $D6E8: D0 AB

Loc_B00_D6EA:
    RTS                          ; $D6EA: 60
    .incbin "assets/enemy-direction-opposites.bin", $0000, $0009
Func_B00_D6F4:
    LDA $5F                      ; $D6F4: A5 5F
    BNE Loc_B00_D6FB             ; $D6F6: D0 03
    JMP Loc_B00_D7A9             ; $D6F8: 4C A9 D7

Loc_B00_D6FB:
    CMP #$02                     ; $D6FB: C9 02
    BEQ Loc_B00_D779             ; $D6FD: F0 7A
    DEC $5D                      ; $D6FF: C6 5D
    BEQ Loc_B00_D751             ; $D701: F0 4E
    LDA $5D                      ; $D703: A5 5D
    LDX #$66                     ; $D705: A2 66
    CMP #$0A                     ; $D707: C9 0A
    BCC Loc_B00_D730             ; $D709: 90 25
    LDX #$64                     ; $D70B: A2 64
    CMP #$14                     ; $D70D: C9 14
    BCC Loc_B00_D730             ; $D70F: 90 1F
    LDX #$60                     ; $D711: A2 60
    CMP #$23                     ; $D713: C9 23
    BCC Loc_B00_D730             ; $D715: 90 19
    LDX #$00                     ; $D717: A2 00
    CMP #$28                     ; $D719: C9 28
    BCC Loc_B00_D72B             ; $D71B: 90 0E
    LDX #$02                     ; $D71D: A2 02
    CMP #$2D                     ; $D71F: C9 2D
    BCC Loc_B00_D72B             ; $D721: 90 08
    LDX #$06                     ; $D723: A2 06
    CMP #$63                     ; $D725: C9 63
    BCC Loc_B00_D72B             ; $D727: 90 02
    LDX #$60                     ; $D729: A2 60

Loc_B00_D72B:
    TXA                          ; $D72B: 8A
    JSR Func_B00_DA45            ; $D72C: 20 45 DA
    RTS                          ; $D72F: 60

Loc_B00_D730:
    LDA $E5                      ; $D730: A5 E5
    BEQ Loc_B00_D741             ; $D732: F0 0D
    LDA #$60                     ; $D734: A9 60
    JSR Func_B00_DA45            ; $D736: 20 45 DA
    LDX #$F8                     ; $D739: A2 F8
    LDY #$F8                     ; $D73B: A0 F8
    JSR Func_B00_DA61            ; $D73D: 20 61 DA
    RTS                          ; $D740: 60

Loc_B00_D741:
    TXA                          ; $D741: 8A
    JSR Func_B00_DA45            ; $D742: 20 45 DA
    LDX $0D                      ; $D745: A6 0D
    LDA $C6,X                    ; $D747: B5 C6
    TAY                          ; $D749: A8
    LDA $C7,X                    ; $D74A: B5 C7
    TAX                          ; $D74C: AA
    JSR Func_B00_DA61            ; $D74D: 20 61 DA
    RTS                          ; $D750: 60

Loc_B00_D751:
    LDA $E5                      ; $D751: A5 E5
    BEQ Loc_B00_D75A             ; $D753: F0 05
    INC $E5                      ; $D755: E6 E5
    JMP Loc_B00_D778             ; $D757: 4C 78 D7

Loc_B00_D75A:
    LDA a:$E935                  ; $D75A: AD 35 E9
    JSR Func_B00_DA45            ; $D75D: 20 45 DA
    LDA #$00                     ; $D760: A9 00
    STA $58                      ; $D762: 85 58
    LDA #$00                     ; $D764: A9 00
    STA $59                      ; $D766: 85 59
    LDA #$04                     ; $D768: A9 04
    STA $5A                      ; $D76A: 85 5A
    LDA #$00                     ; $D76C: A9 00
    STA $5B                      ; $D76E: 85 5B
    LDA #$00                     ; $D770: A9 00
    STA $5C                      ; $D772: 85 5C
    LDA #$00                     ; $D774: A9 00
    STA $5F                      ; $D776: 85 5F

Loc_B00_D778:
    RTS                          ; $D778: 60

Loc_B00_D779:
    LDA $5D                      ; $D779: A5 5D
    BEQ Loc_B00_D782             ; $D77B: F0 05
    DEC $5D                      ; $D77D: C6 5D
    JMP Loc_B00_D794             ; $D77F: 4C 94 D7

Loc_B00_D782:
    LDX $59                      ; $D782: A6 59
    CPX #$12                     ; $D784: E0 12
    BEQ Loc_B00_D78A             ; $D786: F0 02
    INC $59                      ; $D788: E6 59

Loc_B00_D78A:
    LDA $D0                      ; $D78A: A5 D0
    JSR Func_B00_D2AB            ; $D78C: 20 AB D2
    LDX $D3                      ; $D78F: A6 D3
    JSR Func_B00_DA61            ; $D791: 20 61 DA

Loc_B00_D794:
    LDA #$6C                     ; $D794: A9 6C
    JSR Func_B00_DA45            ; $D796: 20 45 DA
    LDA $D0                      ; $D799: A5 D0
    CMP #$D8                     ; $D79B: C9 D8
    BCC Loc_B00_D7A8             ; $D79D: 90 09
    LDA $59                      ; $D79F: A5 59
    CMP #$0B                     ; $D7A1: C9 0B
    BCC Loc_B00_D7A8             ; $D7A3: 90 03
    JMP Loc_B00_D840             ; $D7A5: 4C 40 D8

Loc_B00_D7A8:
    RTS                          ; $D7A8: 60

Loc_B00_D7A9:
    LDA $57                      ; $D7A9: A5 57
    BNE Loc_B00_D778             ; $D7AB: D0 CB
    LDA #$00                     ; $D7AD: A9 00
    STA $48                      ; $D7AF: 85 48
    LDX $D3                      ; $D7B1: A6 D3
    LDY $D0                      ; $D7B3: A4 D0
    STX $4A                      ; $D7B5: 86 4A
    STY $4B                      ; $D7B7: 84 4B
    LDA $58                      ; $D7B9: A5 58
    BNE Loc_B00_D829             ; $D7BB: D0 6C
    CPY #$D0                     ; $D7BD: C0 D0
    BCC Loc_B00_D7C8             ; $D7BF: 90 07
    CPY #$E0                     ; $D7C1: C0 E0
    BCS Loc_B00_D7C8             ; $D7C3: B0 03
    JMP Func_B00_D846            ; $D7C5: 4C 46 D8

Loc_B00_D7C8:
    JSR Func_B00_D2BC            ; $D7C8: 20 BC D2
    AND #$0F                     ; $D7CB: 29 0F
    BEQ Loc_B00_D81B             ; $D7CD: F0 4C
    PHA                          ; $D7CF: 48
    STA $5A                      ; $D7D0: 85 5A
    CMP #$03                     ; $D7D2: C9 03
    BCC Loc_B00_D80F             ; $D7D4: 90 39
    LDA #$00                     ; $D7D6: A9 00
    STA $5B                      ; $D7D8: 85 5B
    LDX $D3                      ; $D7DA: A6 D3
    LDY $D0                      ; $D7DC: A4 D0
    JSR Func_B00_E07B            ; $D7DE: 20 7B E0
    CMP #$03                     ; $D7E1: C9 03
    BNE Loc_B00_D808             ; $D7E3: D0 23
    LDX $D3                      ; $D7E5: A6 D3
    LDY $D0                      ; $D7E7: A4 D0
    JSR Func_B00_E0BF            ; $D7E9: 20 BF E0
    CMP #$03                     ; $D7EC: C9 03
    BNE Loc_B00_D7FB             ; $D7EE: D0 0B
    LDX $D3                      ; $D7F0: A6 D3
    LDY $D0                      ; $D7F2: A4 D0
    JSR Func_B00_E0C7            ; $D7F4: 20 C7 E0
    CMP #$03                     ; $D7F7: C9 03
    BEQ Loc_B00_D808             ; $D7F9: F0 0D

Loc_B00_D7FB:
    LDA $D3                      ; $D7FB: A5 D3
    CLC                          ; $D7FD: 18
    ADC #$08                     ; $D7FE: 69 08
    AND #$F0                     ; $D800: 29 F0
    TAX                          ; $D802: AA
    LDY $D0                      ; $D803: A4 D0
    JSR Func_B00_DA61            ; $D805: 20 61 DA

Loc_B00_D808:
    LDX $D3                      ; $D808: A6 D3
    LDY $D0                      ; $D80A: A4 D0
    JMP Loc_B00_D817             ; $D80C: 4C 17 D8

Loc_B00_D80F:
    LDA $5B                      ; $D80F: A5 5B
    CMP #$02                     ; $D811: C9 02
    BEQ Loc_B00_D817             ; $D813: F0 02
    INC $5B                      ; $D815: E6 5B

Loc_B00_D817:
    PLA                          ; $D817: 68
    JMP Loc_B00_D85C             ; $D818: 4C 5C D8

Loc_B00_D81B:
    LDA #$00                     ; $D81B: A9 00
    STA $5B                      ; $D81D: 85 5B
    LDA $D1                      ; $D81F: A5 D1
    AND #$F8                     ; $D821: 29 F8
    CLC                          ; $D823: 18
    ADC #$06                     ; $D824: 69 06
    JMP Loc_B00_D89C             ; $D826: 4C 9C D8

Loc_B00_D829:
    LDX $59                      ; $D829: A6 59
    CPX #$12                     ; $D82B: E0 12
    BEQ Loc_B00_D831             ; $D82D: F0 02
    INC $59                      ; $D82F: E6 59

Loc_B00_D831:
    LDA $D0                      ; $D831: A5 D0
    JSR Func_B00_D2AB            ; $D833: 20 AB D2
    LDX $D3                      ; $D836: A6 D3
    CPY #$D0                     ; $D838: C0 D0
    BCC Loc_B00_D856             ; $D83A: 90 1A
    CPY #$E0                     ; $D83C: C0 E0
    BCS Loc_B00_D856             ; $D83E: B0 16

Loc_B00_D840:
    LDA $59                      ; $D840: A5 59
    CMP #$0F                     ; $D842: C9 0F
    BCC Loc_B00_D855             ; $D844: 90 0F

Func_B00_D846:
    LDA #$01                     ; $D846: A9 01
    STA $5F                      ; $D848: 85 5F
    LDA #$32                     ; $D84A: A9 32
    STA $5D                      ; $D84C: 85 5D
    LDX $D3                      ; $D84E: A6 D3
    LDY #$D8                     ; $D850: A0 D8
    JSR Func_B00_DA61            ; $D852: 20 61 DA

Loc_B00_D855:
    RTS                          ; $D855: 60

Loc_B00_D856:
    LDA #$01                     ; $D856: A9 01
    STA $48                      ; $D858: 85 48
    LDA $5A                      ; $D85A: A5 5A

Loc_B00_D85C:
    STA $44                      ; $D85C: 85 44
    LDA $D1                      ; $D85E: A5 D1
    STA $45                      ; $D860: 85 45
    LDA $5A                      ; $D862: A5 5A
    STA $46                      ; $D864: 85 46
    LDA #$02                     ; $D866: A9 02
    STA $47                      ; $D868: 85 47
    LDA $58                      ; $D86A: A5 58
    BEQ Loc_B00_D872             ; $D86C: F0 04
    LDA $5B                      ; $D86E: A5 5B
    STA $47                      ; $D870: 85 47

Loc_B00_D872:
    JSR Func_B00_E0D6            ; $D872: 20 D6 E0
    LDA $45                      ; $D875: A5 45
    STA $D1                      ; $D877: 85 D1
    LDA $46                      ; $D879: A5 46
    STA $5A                      ; $D87B: 85 5A
    JSR Func_B00_DA61            ; $D87D: 20 61 DA
    LDA $58                      ; $D880: A5 58
    BEQ Loc_B00_D88D             ; $D882: F0 09
    LDA $D1                      ; $D884: A5 D1
    AND #$FB                     ; $D886: 29 FB
    ORA #$02                     ; $D888: 09 02
    JMP Loc_B00_D89C             ; $D88A: 4C 9C D8

Loc_B00_D88D:
    LDA $D1                      ; $D88D: A5 D1
    CLC                          ; $D88F: 18
    ADC #$02                     ; $D890: 69 02
    AND #$06                     ; $D892: 29 06
    STA $44                      ; $D894: 85 44
    LDA $D1                      ; $D896: A5 D1
    AND #$F8                     ; $D898: 29 F8
    ORA $44                      ; $D89A: 05 44

Loc_B00_D89C:
    JSR Func_B00_DA45            ; $D89C: 20 45 DA
    JSR Func_B00_D8AC            ; $D89F: 20 AC D8
    JSR Func_B00_D922            ; $D8A2: 20 22 D9
    JSR Func_B00_D9DD            ; $D8A5: 20 DD D9
    JSR Func_B00_DA1A            ; $D8A8: 20 1A DA
    RTS                          ; $D8AB: 60

Func_B00_D8AC:
    LDA $58                      ; $D8AC: A5 58
    BNE Loc_B00_D8E3             ; $D8AE: D0 33
    LDX $D3                      ; $D8B0: A6 D3
    LDY $D0                      ; $D8B2: A4 D0
    JSR Func_B00_E042            ; $D8B4: 20 42 E0
    BEQ Loc_B00_D8E4             ; $D8B7: F0 2B
    CMP #$03                     ; $D8B9: C9 03
    BEQ Loc_B00_D8E3             ; $D8BB: F0 26
    LDX $D3                      ; $D8BD: A6 D3
    LDY $D0                      ; $D8BF: A4 D0
    JSR Func_B00_E08F            ; $D8C1: 20 8F E0
    CMP #$03                     ; $D8C4: C9 03
    BEQ Loc_B00_D8D9             ; $D8C6: F0 11
    LDA $5A                      ; $D8C8: A5 5A
    CMP #$04                     ; $D8CA: C9 04
    BNE Loc_B00_D8D9             ; $D8CC: D0 0B
    LDX $4A                      ; $D8CE: A6 4A
    LDA $D0                      ; $D8D0: A5 D0
    AND #$F8                     ; $D8D2: 29 F8
    TAY                          ; $D8D4: A8
    JSR Func_B00_DA61            ; $D8D5: 20 61 DA
    RTS                          ; $D8D8: 60

Loc_B00_D8D9:
    LDX $D3                      ; $D8D9: A6 D3
    LDA $D0                      ; $D8DB: A5 D0
    AND #$F8                     ; $D8DD: 29 F8
    TAY                          ; $D8DF: A8
    JSR Func_B00_DA61            ; $D8E0: 20 61 DA

Loc_B00_D8E3:
    RTS                          ; $D8E3: 60

Loc_B00_D8E4:
    LDX $D3                      ; $D8E4: A6 D3
    LDY $D0                      ; $D8E6: A4 D0
    JSR Func_B00_E08F            ; $D8E8: 20 8F E0
    CMP #$03                     ; $D8EB: C9 03
    BEQ Loc_B00_D8E3             ; $D8ED: F0 F4
    LDA $5A                      ; $D8EF: A5 5A
    CMP #$03                     ; $D8F1: C9 03
    BCS Loc_B00_D909             ; $D8F3: B0 14
    LDX $D3                      ; $D8F5: A6 D3
    LDY $D0                      ; $D8F7: A4 D0
    JSR Func_B00_E08F            ; $D8F9: 20 8F E0
    BEQ Loc_B00_D909             ; $D8FC: F0 0B
    CMP #$03                     ; $D8FE: C9 03
    BEQ Loc_B00_D909             ; $D900: F0 07
    LDX $4A                      ; $D902: A6 4A
    LDY $4B                      ; $D904: A4 4B
    JMP Func_B00_DA61            ; $D906: 4C 61 DA

Loc_B00_D909:
    LDA $5B                      ; $D909: A5 5B
    CMP #$02                     ; $D90B: C9 02
    BCS Loc_B00_D919             ; $D90D: B0 0A
    LDA $5A                      ; $D90F: A5 5A
    CMP #$08                     ; $D911: C9 08
    BEQ Loc_B00_D919             ; $D913: F0 04
    LDA #$04                     ; $D915: A9 04
    STA $5A                      ; $D917: 85 5A

Loc_B00_D919:
    LDA #$01                     ; $D919: A9 01
    STA $58                      ; $D91B: 85 58
    LDA #$0B                     ; $D91D: A9 0B
    STA $59                      ; $D91F: 85 59
    RTS                          ; $D921: 60

Func_B00_D922:
    LDA $58                      ; $D922: A5 58
    BEQ Loc_B00_D984             ; $D924: F0 5E
    LDX $D3                      ; $D926: A6 D3
    LDY $D0                      ; $D928: A4 D0
    JSR Func_B00_E08F            ; $D92A: 20 8F E0
    BEQ Loc_B00_D957             ; $D92D: F0 28
    CMP #$03                     ; $D92F: C9 03
    BEQ Loc_B00_D957             ; $D931: F0 24
    LDX $4A                      ; $D933: A6 4A
    LDY $4B                      ; $D935: A4 4B
    JSR Func_B00_DA61            ; $D937: 20 61 DA
    LDX $D3                      ; $D93A: A6 D3
    LDY $D0                      ; $D93C: A4 D0
    JSR Func_B00_E042            ; $D93E: 20 42 E0
    BNE Loc_B00_D96A             ; $D941: D0 27
    LDA $D1                      ; $D943: A5 D1
    AND #$FB                     ; $D945: 29 FB
    ORA #$02                     ; $D947: 09 02
    JSR Func_B00_DA45            ; $D949: 20 45 DA
    LDA #$01                     ; $D94C: A9 01
    STA $58                      ; $D94E: 85 58
    LDA #$0B                     ; $D950: A9 0B
    STA $59                      ; $D952: 85 59
    JMP Loc_B00_D980             ; $D954: 4C 80 D9

Loc_B00_D957:
    LDX $D3                      ; $D957: A6 D3
    LDY $D0                      ; $D959: A4 D0
    JSR Func_B00_E042            ; $D95B: 20 42 E0
    BEQ Loc_B00_D984             ; $D95E: F0 24
    CMP #$07                     ; $D960: C9 07
    BEQ Loc_B00_D985             ; $D962: F0 21
    LDA $59                      ; $D964: A5 59
    CMP #$0B                     ; $D966: C9 0B
    BCC Loc_B00_D974             ; $D968: 90 0A

Loc_B00_D96A:
    LDX $D3                      ; $D96A: A6 D3
    LDA $D0                      ; $D96C: A5 D0
    AND #$F8                     ; $D96E: 29 F8
    TAY                          ; $D970: A8
    JSR Func_B00_DA61            ; $D971: 20 61 DA

Loc_B00_D974:
    LDA #$00                     ; $D974: A9 00
    STA $58                      ; $D976: 85 58
    JSR Func_B00_D2BC            ; $D978: 20 BC D2
    AND #$80                     ; $D97B: 29 80
    BEQ Loc_B00_D980             ; $D97D: F0 01
    RTS                          ; $D97F: 60

Loc_B00_D980:
    LDA #$00                     ; $D980: A9 00
    STA $5B                      ; $D982: 85 5B

Loc_B00_D984:
    RTS                          ; $D984: 60

Loc_B00_D985:
    LDX $D3                      ; $D985: A6 D3
    LDA $D0                      ; $D987: A5 D0
    AND #$F0                     ; $D989: 29 F0
    TAY                          ; $D98B: A8
    JSR Func_B00_DA61            ; $D98C: 20 61 DA
    LDA $D3                      ; $D98F: A5 D3
    STA $28                      ; $D991: 85 28
    LDA $D0                      ; $D993: A5 D0
    STA $29                      ; $D995: 85 29
    JSR Func_B00_D23B            ; $D997: 20 3B D2
    BNE Loc_B00_D9D3             ; $D99A: D0 37
    LDX #$00                     ; $D99C: A2 00
    JSR Func_B00_D2BC            ; $D99E: 20 BC D2
    AND #$02                     ; $D9A1: 29 02
    BEQ Loc_B00_D9AD             ; $D9A3: F0 08
    JSR Func_B00_D9D4            ; $D9A5: 20 D4 D9
    LDX #$02                     ; $D9A8: A2 02
    JMP Loc_B00_D9B9             ; $D9AA: 4C B9 D9

Loc_B00_D9AD:
    JSR Func_B00_D2BC            ; $D9AD: 20 BC D2
    AND #$01                     ; $D9B0: 29 01
    BEQ Loc_B00_D9B9             ; $D9B2: F0 05
    JSR Func_B00_D9D4            ; $D9B4: 20 D4 D9
    LDX #$01                     ; $D9B7: A2 01

Loc_B00_D9B9:
    STX $5A                      ; $D9B9: 86 5A
    LDX #$03                     ; $D9BB: A2 03
    JSR Func_B00_D2BC            ; $D9BD: 20 BC D2
    AND #$80                     ; $D9C0: 29 80
    BEQ Loc_B00_D9C6             ; $D9C2: F0 02
    LDX #$00                     ; $D9C4: A2 00

Loc_B00_D9C6:
    STX $59                      ; $D9C6: 86 59
    LDX $D3                      ; $D9C8: A6 D3
    LDA $D0                      ; $D9CA: A5 D0
    CLC                          ; $D9CC: 18
    ADC #$04                     ; $D9CD: 69 04
    TAY                          ; $D9CF: A8
    JSR Func_B00_DA61            ; $D9D0: 20 61 DA

Loc_B00_D9D3:
    RTS                          ; $D9D3: 60

Func_B00_D9D4:
    LDA $5B                      ; $D9D4: A5 5B
    BNE Loc_B00_D9DC             ; $D9D6: D0 04
    LDA #$01                     ; $D9D8: A9 01
    STA $5B                      ; $D9DA: 85 5B

Loc_B00_D9DC:
    RTS                          ; $D9DC: 60

Func_B00_D9DD:
    LDA $58                      ; $D9DD: A5 58
    BNE Loc_B00_DA19             ; $D9DF: D0 38
    LDX $D3                      ; $D9E1: A6 D3
    LDY $D0                      ; $D9E3: A4 D0
    JSR Func_B00_E08F            ; $D9E5: 20 8F E0
    BEQ Loc_B00_DA19             ; $D9E8: F0 2F
    CMP #$03                     ; $D9EA: C9 03
    BEQ Loc_B00_DA19             ; $D9EC: F0 2B
    LDX $4A                      ; $D9EE: A6 4A
    LDY $4B                      ; $D9F0: A4 4B
    JSR Func_B00_DA61            ; $D9F2: 20 61 DA
    LDA $5E                      ; $D9F5: A5 5E
    EOR #$01                     ; $D9F7: 49 01
    STA $5E                      ; $D9F9: 85 5E
    LDX $D3                      ; $D9FB: A6 D3
    LDY $D0                      ; $D9FD: A4 D0
    JSR Func_B00_E042            ; $D9FF: 20 42 E0
    BNE Loc_B00_DA19             ; $DA02: D0 15
    LDA $D1                      ; $DA04: A5 D1
    AND #$FB                     ; $DA06: 29 FB
    ORA #$02                     ; $DA08: 09 02
    JSR Func_B00_DA45            ; $DA0A: 20 45 DA
    LDA #$01                     ; $DA0D: A9 01
    STA $58                      ; $DA0F: 85 58
    LDA #$0B                     ; $DA11: A9 0B
    STA $59                      ; $DA13: 85 59
    LDA #$00                     ; $DA15: A9 00
    STA $5B                      ; $DA17: 85 5B

Loc_B00_DA19:
    RTS                          ; $DA19: 60

Func_B00_DA1A:
    LDA $58                      ; $DA1A: A5 58
    BNE Loc_B00_DA44             ; $DA1C: D0 26
    JSR Func_B00_D2BC            ; $DA1E: 20 BC D2
    AND #$80                     ; $DA21: 29 80
    BEQ Loc_B00_DA44             ; $DA23: F0 1F
    LDX $D3                      ; $DA25: A6 D3
    LDY $D0                      ; $DA27: A4 D0
    JSR Func_B00_E042            ; $DA29: 20 42 E0
    CMP #$01                     ; $DA2C: C9 01
    BEQ Loc_B00_DA38             ; $DA2E: F0 08
    CMP #$02                     ; $DA30: C9 02
    BEQ Loc_B00_DA38             ; $DA32: F0 04
    CMP #$07                     ; $DA34: C9 07
    BNE Loc_B00_DA44             ; $DA36: D0 0C

Loc_B00_DA38:
    LDA #$01                     ; $DA38: A9 01
    STA $58                      ; $DA3A: 85 58
    LDA #$03                     ; $DA3C: A9 03
    STA $59                      ; $DA3E: 85 59
    LDA #$01                     ; $DA40: A9 01
    STA $48                      ; $DA42: 85 48

Loc_B00_DA44:
    RTS                          ; $DA44: 60

Func_B00_DA45:
    PHA                          ; $DA45: 48
    LDA $8F                      ; $DA46: A5 8F
    BEQ Loc_B00_DA50             ; $DA48: F0 06
    PLA                          ; $DA4A: 68
    LDA #$60                     ; $DA4B: A9 60
    JMP Loc_B00_DA51             ; $DA4D: 4C 51 DA

Loc_B00_DA50:
    PLA                          ; $DA50: 68

Loc_B00_DA51:
    TAX                          ; $DA51: AA
    STX $D1                      ; $DA52: 86 D1
    INX                          ; $DA54: E8
    STX $D5                      ; $DA55: 86 D5
    CLC                          ; $DA57: 18
    ADC #$10                     ; $DA58: 69 10
    STA $DD                      ; $DA5A: 85 DD
    TAX                          ; $DA5C: AA
    INX                          ; $DA5D: E8
    STX $D9                      ; $DA5E: 86 D9
    RTS                          ; $DA60: 60

Func_B00_DA61:
    STX $D3                      ; $DA61: 86 D3
    STX $DF                      ; $DA63: 86 DF
    TXA                          ; $DA65: 8A
    CLC                          ; $DA66: 18
    ADC #$08                     ; $DA67: 69 08
    STA $D7                      ; $DA69: 85 D7
    STA $DB                      ; $DA6B: 85 DB
    STY $D0                      ; $DA6D: 84 D0
    STY $D4                      ; $DA6F: 84 D4
    TYA                          ; $DA71: 98
    CLC                          ; $DA72: 18
    ADC #$08                     ; $DA73: 69 08
    STA $D8                      ; $DA75: 85 D8
    STA $DC                      ; $DA77: 85 DC
    RTS                          ; $DA79: 60

Func_B00_DA7A:
    LDX #$50                     ; $DA7A: A2 50
    LDY #$08                     ; $DA7C: A0 08
    JSR Func_B00_CD34            ; $DA7E: 20 34 CD
    LDA #$00                     ; $DA81: A9 00
    STA $9A                      ; $DA83: 85 9A
    STA $EC                      ; $DA85: 85 EC
    RTS                          ; $DA87: 60
    .incbin "assets/game-over-strings.bin", $0000, $0041
Func_B00_DAC9:
    LDA $9A                      ; $DAC9: A5 9A
    CLC                          ; $DACB: 18
    ADC #$01                     ; $DACC: 69 01
    AND #$01                     ; $DACE: 29 01
    STA $9A                      ; $DAD0: 85 9A
    BEQ Loc_B00_DAD5             ; $DAD2: F0 01
    RTS                          ; $DAD4: 60

Loc_B00_DAD5:
    LDA #$00                     ; $DAD5: A9 00
    STA $9A                      ; $DAD7: 85 9A
    LDA $E5                      ; $DAD9: A5 E5
    BEQ Loc_B00_DADE             ; $DADB: F0 01
    RTS                          ; $DADD: 60

Loc_B00_DADE:
    LDA $57                      ; $DADE: A5 57
    BNE Loc_B00_DAE5             ; $DAE0: D0 03
    JMP Func_B00_DC52            ; $DAE2: 4C 52 DC

Loc_B00_DAE5:
    CMP #$02                     ; $DAE5: C9 02
    BEQ Loc_B00_DB1F             ; $DAE7: F0 36
    DEC $55                      ; $DAE9: C6 55
    BEQ Func_B00_DB52            ; $DAEB: F0 65
    LDA $55                      ; $DAED: A5 55
    CMP #$19                     ; $DAEF: C9 19
    BNE Loc_B00_DAF8             ; $DAF1: D0 05
    PHA                          ; $DAF3: 48
    JSR Func_B00_F182            ; $DAF4: 20 82 F1
    PLA                          ; $DAF7: 68

Loc_B00_DAF8:
    LDX #$60                     ; $DAF8: A2 60
    CMP #$23                     ; $DAFA: C9 23
    BCC Loc_B00_DB0C             ; $DAFC: 90 0E
    LDX #$00                     ; $DAFE: A2 00
    CMP #$28                     ; $DB00: C9 28
    BCC Loc_B00_DB0C             ; $DB02: 90 08
    LDX #$02                     ; $DB04: A2 02
    CMP #$2D                     ; $DB06: C9 2D
    BCC Loc_B00_DB0C             ; $DB08: 90 02
    LDX #$06                     ; $DB0A: A2 06

Loc_B00_DB0C:
    TXA                          ; $DB0C: 8A
    JSR Func_B00_DFE8            ; $DB0D: 20 E8 DF
    LDA #$00                     ; $DB10: A9 00
    STA a:$0722                  ; $DB12: 8D 22 07
    STA a:$0726                  ; $DB15: 8D 26 07
    STA a:$072A                  ; $DB18: 8D 2A 07
    STA a:$072E                  ; $DB1B: 8D 2E 07
    RTS                          ; $DB1E: 60

Loc_B00_DB1F:
    LDA $55                      ; $DB1F: A5 55
    BEQ Loc_B00_DB28             ; $DB21: F0 05
    DEC $55                      ; $DB23: C6 55
    JMP Loc_B00_DB3C             ; $DB25: 4C 3C DB

Loc_B00_DB28:
    LDX $51                      ; $DB28: A6 51
    CPX #$12                     ; $DB2A: E0 12
    BEQ Loc_B00_DB30             ; $DB2C: F0 02
    INC $51                      ; $DB2E: E6 51

Loc_B00_DB30:
    LDA a:$0720                  ; $DB30: AD 20 07
    JSR Func_B00_D2AB            ; $DB33: 20 AB D2
    LDX a:$0723                  ; $DB36: AE 23 07
    JSR Func_B00_DFFC            ; $DB39: 20 FC DF

Loc_B00_DB3C:
    LDA #$6C                     ; $DB3C: A9 6C
    JSR Func_B00_DFE8            ; $DB3E: 20 E8 DF
    LDA a:$0720                  ; $DB41: AD 20 07
    CMP #$D8                     ; $DB44: C9 D8
    BCC Loc_B00_DB51             ; $DB46: 90 09
    LDA $51                      ; $DB48: A5 51
    CMP #$0B                     ; $DB4A: C9 0B
    BCC Loc_B00_DB51             ; $DB4C: 90 03
    JMP Loc_B00_DD2C             ; $DB4E: 4C 2C DD

Loc_B00_DB51:
    RTS                          ; $DB51: 60

Func_B00_DB52:
    LDA $A7                      ; $DB52: A5 A7
    BEQ Loc_B00_DB59             ; $DB54: F0 03
    JMP Func_B00_C1EF            ; $DB56: 4C EF C1

Loc_B00_DB59:
    LDA $8F                      ; $DB59: A5 8F
    BEQ Loc_B00_DB76             ; $DB5B: F0 19
    JSR Func_B00_EFAA            ; $DB5D: 20 AA EF
    LDA #$BC                     ; $DB60: A9 BC
    STA $00                      ; $DB62: 85 00
    LDA #$DA                     ; $DB64: A9 DA
    STA $01                      ; $DB66: 85 01
    LDA #$2A                     ; $DB68: A9 2A
    STA $02                      ; $DB6A: 85 02
    LDA #$21                     ; $DB6C: A9 21
    STA $03                      ; $DB6E: 85 03
    JSR Func_B00_EBD7            ; $DB70: 20 D7 EB
    JMP Func_B00_DC26            ; $DB73: 4C 26 DC

Loc_B00_DB76:
    LDA $E0                      ; $DB76: A5 E0
    BNE Loc_B00_DBC1             ; $DB78: D0 47
    DEC $BE                      ; $DB7A: C6 BE
    BPL Loc_B00_DBBE             ; $DB7C: 10 40
    LDA #$FF                     ; $DB7E: A9 FF
    STA $E2                      ; $DB80: 85 E2

Loc_B00_DB82:
    JSR Func_B00_EFAA            ; $DB82: 20 AA EF
    LDA #$AF                     ; $DB85: A9 AF
    STA $00                      ; $DB87: 85 00
    LDA #$DA                     ; $DB89: A9 DA
    STA $01                      ; $DB8B: 85 01
    LDA #$CA                     ; $DB8D: A9 CA
    STA $02                      ; $DB8F: 85 02
    LDA #$21                     ; $DB91: A9 21
    STA $03                      ; $DB93: 85 03
    JSR Func_B00_EBD7            ; $DB95: 20 D7 EB
    LDA #$88                     ; $DB98: A9 88
    STA $00                      ; $DB9A: 85 00
    LDA #$DA                     ; $DB9C: A9 DA
    STA $01                      ; $DB9E: 85 01
    LDA #$EA                     ; $DBA0: A9 EA
    STA $02                      ; $DBA2: 85 02
    LDA #$21                     ; $DBA4: A9 21
    STA $03                      ; $DBA6: 85 03
    JSR Func_B00_EBD7            ; $DBA8: 20 D7 EB
    LDA #$AF                     ; $DBAB: A9 AF
    STA $00                      ; $DBAD: 85 00
    LDA #$DA                     ; $DBAF: A9 DA
    STA $01                      ; $DBB1: 85 01
    LDA #$0A                     ; $DBB3: A9 0A
    STA $02                      ; $DBB5: 85 02
    LDA #$22                     ; $DBB7: A9 22
    STA $03                      ; $DBB9: 85 03
    JSR Func_B00_EBD7            ; $DBBB: 20 D7 EB

Loc_B00_DBBE:
    JMP Func_B00_DC26            ; $DBBE: 4C 26 DC

Loc_B00_DBC1:
    LDA $E1                      ; $DBC1: A5 E1
    BNE Loc_B00_DBE4             ; $DBC3: D0 1F
    LDA #$01                     ; $DBC5: A9 01
    STA $E1                      ; $DBC7: 85 E1
    DEC $BE                      ; $DBC9: C6 BE
    BPL Loc_B00_DBBE             ; $DBCB: 10 F1
    LDA $E2                      ; $DBCD: A5 E2
    ORA #$F0                     ; $DBCF: 09 F0
    STA $E2                      ; $DBD1: 85 E2
    JSR Func_B00_DC03            ; $DBD3: 20 03 DC
    LDA #$95                     ; $DBD6: A9 95
    STA $00                      ; $DBD8: 85 00
    LDA #$DA                     ; $DBDA: A9 DA
    STA $01                      ; $DBDC: 85 01
    JSR Func_B00_DC17            ; $DBDE: 20 17 DC
    JMP Loc_B00_DB82             ; $DBE1: 4C 82 DB

Loc_B00_DBE4:
    LDA #$00                     ; $DBE4: A9 00
    STA $E1                      ; $DBE6: 85 E1
    DEC $BF                      ; $DBE8: C6 BF
    BPL Loc_B00_DBBE             ; $DBEA: 10 D2
    LDA $E2                      ; $DBEC: A5 E2
    ORA #$0F                     ; $DBEE: 09 0F
    STA $E2                      ; $DBF0: 85 E2
    JSR Func_B00_DC03            ; $DBF2: 20 03 DC
    LDA #$A2                     ; $DBF5: A9 A2
    STA $00                      ; $DBF7: 85 00
    LDA #$DA                     ; $DBF9: A9 DA
    STA $01                      ; $DBFB: 85 01
    JSR Func_B00_DC17            ; $DBFD: 20 17 DC
    JMP Loc_B00_DB82             ; $DC00: 4C 82 DB

Func_B00_DC03:
    LDA #$AF                     ; $DC03: A9 AF
    STA $00                      ; $DC05: 85 00
    LDA #$DA                     ; $DC07: A9 DA
    STA $01                      ; $DC09: 85 01
    LDA #$8A                     ; $DC0B: A9 8A
    STA $02                      ; $DC0D: 85 02
    LDA #$21                     ; $DC0F: A9 21
    STA $03                      ; $DC11: 85 03
    JSR Func_B00_EBD7            ; $DC13: 20 D7 EB
    RTS                          ; $DC16: 60

Func_B00_DC17:
    LDA #$AA                     ; $DC17: A9 AA
    STA $02                      ; $DC19: 85 02
    LDA #$21                     ; $DC1B: A9 21
    STA $03                      ; $DC1D: 85 03
    JSR Func_B00_EBD7            ; $DC1F: 20 D7 EB
    JSR Func_B00_CD21            ; $DC22: 20 21 CD
    RTS                          ; $DC25: 60

Func_B00_DC26:
    JSR Func_B00_CD21            ; $DC26: 20 21 CD
    LDA #$00                     ; $DC29: A9 00
    STA $8F                      ; $DC2B: 85 8F
    JSR Func_B00_C270            ; $DC2D: 20 70 C2
    LDA #$07                     ; $DC30: A9 07
    JSR Func_B00_C60C            ; $DC32: 20 0C C6
    LDA $E2                      ; $DC35: A5 E2
    BEQ Loc_B00_DC47             ; $DC37: F0 0E
    LDA #$14                     ; $DC39: A9 14
    JSR Func_B00_C60C            ; $DC3B: 20 0C C6
    LDA $E2                      ; $DC3E: A5 E2
    CMP #$FF                     ; $DC40: C9 FF
    BNE Loc_B00_DC47             ; $DC42: D0 03
    JMP Func_B00_C1EF            ; $DC44: 4C EF C1

Loc_B00_DC47:
    JSR Func_B00_C262            ; $DC47: 20 62 C2
    BEQ Loc_B00_DC4F             ; $DC4A: F0 03
    JMP Loc_B00_C2C2             ; $DC4C: 4C C2 C2

Loc_B00_DC4F:
    JMP Func_B00_C308            ; $DC4F: 4C 08 C3

Func_B00_DC52:
    LDA #$00                     ; $DC52: A9 00
    STA $48                      ; $DC54: 85 48
    LDX a:$0723                  ; $DC56: AE 23 07
    LDY a:$0720                  ; $DC59: AC 20 07
    STX $4A                      ; $DC5C: 86 4A
    STY $4B                      ; $DC5E: 84 4B
    LDA $50                      ; $DC60: A5 50
    BEQ Loc_B00_DC67             ; $DC62: F0 03
    JMP Loc_B00_DD05             ; $DC64: 4C 05 DD

Loc_B00_DC67:
    CPY #$D0                     ; $DC67: C0 D0
    BCC Loc_B00_DC72             ; $DC69: 90 07
    CPY #$E0                     ; $DC6B: C0 E0
    BCS Loc_B00_DC72             ; $DC6D: B0 03
    JMP Loc_B00_DD2C             ; $DC6F: 4C 2C DD

Loc_B00_DC72:
    LDA a:$0721                  ; $DC72: AD 21 07
    CMP #$80                     ; $DC75: C9 80
    BCS Loc_B00_DC95             ; $DC77: B0 1C
    LDA #$4E                     ; $DC79: A9 4E
    JSR Func_B00_DFE8            ; $DC7B: 20 E8 DF
    INC $A3                      ; $DC7E: E6 A3
    LDA $A3                      ; $DC80: A5 A3
    CMP #$14                     ; $DC82: C9 14
    BCC Loc_B00_DCF2             ; $DC84: 90 6C
    JSR Func_B00_C620            ; $DC86: 20 20 C6
    AND #$C0                     ; $DC89: 29 C0
    BEQ Loc_B00_DCF2             ; $DC8B: F0 65
    LDA #$86                     ; $DC8D: A9 86
    JSR Func_B00_DFE8            ; $DC8F: 20 E8 DF
    JMP Loc_B00_DCF2             ; $DC92: 4C F2 DC

Loc_B00_DC95:
    JSR Func_B00_C620            ; $DC95: 20 20 C6
    AND #$0F                     ; $DC98: 29 0F
    BEQ Loc_B00_DCF2             ; $DC9A: F0 56
    PHA                          ; $DC9C: 48
    STA $52                      ; $DC9D: 85 52
    CMP #$03                     ; $DC9F: C9 03
    BCC Loc_B00_DCE6             ; $DCA1: 90 43
    LDA #$00                     ; $DCA3: A9 00
    STA $53                      ; $DCA5: 85 53
    LDX a:$0723                  ; $DCA7: AE 23 07
    LDY a:$0720                  ; $DCAA: AC 20 07
    JSR Func_B00_E056            ; $DCAD: 20 56 E0
    CMP #$03                     ; $DCB0: C9 03
    BNE Loc_B00_DCDD             ; $DCB2: D0 29
    LDX a:$0723                  ; $DCB4: AE 23 07
    LDY a:$0720                  ; $DCB7: AC 20 07
    JSR Func_B00_E0BF            ; $DCBA: 20 BF E0
    CMP #$03                     ; $DCBD: C9 03
    BNE Loc_B00_DCCE             ; $DCBF: D0 0D
    LDX a:$0723                  ; $DCC1: AE 23 07
    LDY a:$0720                  ; $DCC4: AC 20 07
    JSR Func_B00_E0C7            ; $DCC7: 20 C7 E0
    CMP #$03                     ; $DCCA: C9 03
    BEQ Loc_B00_DCDD             ; $DCCC: F0 0F

Loc_B00_DCCE:
    LDA a:$0723                  ; $DCCE: AD 23 07
    CLC                          ; $DCD1: 18
    ADC #$08                     ; $DCD2: 69 08
    AND #$F0                     ; $DCD4: 29 F0
    TAX                          ; $DCD6: AA
    LDY a:$0720                  ; $DCD7: AC 20 07
    JSR Func_B00_DFFC            ; $DCDA: 20 FC DF

Loc_B00_DCDD:
    LDX a:$0723                  ; $DCDD: AE 23 07
    LDY a:$0720                  ; $DCE0: AC 20 07
    JMP Loc_B00_DCEE             ; $DCE3: 4C EE DC

Loc_B00_DCE6:
    LDA $53                      ; $DCE6: A5 53
    CMP #$02                     ; $DCE8: C9 02
    BEQ Loc_B00_DCEE             ; $DCEA: F0 02
    INC $53                      ; $DCEC: E6 53

Loc_B00_DCEE:
    PLA                          ; $DCEE: 68
    JMP Loc_B00_DD49             ; $DCEF: 4C 49 DD

Loc_B00_DCF2:
    LDA #$00                     ; $DCF2: A9 00
    STA $53                      ; $DCF4: 85 53
    LDA a:$0721                  ; $DCF6: AD 21 07
    CMP #$80                     ; $DCF9: C9 80
    BCC Loc_B00_DD02             ; $DCFB: 90 05
    AND #$F8                     ; $DCFD: 29 F8
    CLC                          ; $DCFF: 18
    ADC #$06                     ; $DD00: 69 06

Loc_B00_DD02:
    JMP Loc_B00_DD96             ; $DD02: 4C 96 DD

Loc_B00_DD05:
    LDX $51                      ; $DD05: A6 51
    CPX #$12                     ; $DD07: E0 12
    BNE Loc_B00_DD19             ; $DD09: D0 0E
    INC $EC                      ; $DD0B: E6 EC
    LDA $EC                      ; $DD0D: A5 EC
    CMP #$05                     ; $DD0F: C9 05
    BNE Loc_B00_DD16             ; $DD11: D0 03
    JSR Func_B00_EFED            ; $DD13: 20 ED EF

Loc_B00_DD16:
    JMP Loc_B00_DD1B             ; $DD16: 4C 1B DD

Loc_B00_DD19:
    INC $51                      ; $DD19: E6 51

Loc_B00_DD1B:
    LDA a:$0720                  ; $DD1B: AD 20 07
    JSR Func_B00_D2AB            ; $DD1E: 20 AB D2
    LDX a:$0723                  ; $DD21: AE 23 07
    CPY #$D0                     ; $DD24: C0 D0
    BCC Loc_B00_DD43             ; $DD26: 90 1B
    CPY #$E0                     ; $DD28: C0 E0
    BCS Loc_B00_DD43             ; $DD2A: B0 17

Loc_B00_DD2C:
    LDA #$01                     ; $DD2C: A9 01
    STA $57                      ; $DD2E: 85 57
    LDA #$32                     ; $DD30: A9 32
    STA $55                      ; $DD32: 85 55
    LDX a:$0723                  ; $DD34: AE 23 07
    LDY #$D8                     ; $DD37: A0 D8
    JSR Func_B00_DFFC            ; $DD39: 20 FC DF
    LDA #$00                     ; $DD3C: A9 00
    STA $34                      ; $DD3E: 85 34
    STA $3C                      ; $DD40: 85 3C
    RTS                          ; $DD42: 60

Loc_B00_DD43:
    LDA #$01                     ; $DD43: A9 01
    STA $48                      ; $DD45: 85 48
    LDA $52                      ; $DD47: A5 52

Loc_B00_DD49:
    STA $44                      ; $DD49: 85 44
    LDA a:$0721                  ; $DD4B: AD 21 07
    STA $45                      ; $DD4E: 85 45
    LDA $52                      ; $DD50: A5 52
    STA $46                      ; $DD52: 85 46
    LDA #$02                     ; $DD54: A9 02
    STA $47                      ; $DD56: 85 47
    LDA $50                      ; $DD58: A5 50
    BEQ Loc_B00_DD60             ; $DD5A: F0 04
    LDA $53                      ; $DD5C: A5 53
    STA $47                      ; $DD5E: 85 47

Loc_B00_DD60:
    JSR Func_B00_E0D6            ; $DD60: 20 D6 E0
    LDA $45                      ; $DD63: A5 45
    STA a:$0721                  ; $DD65: 8D 21 07
    LDA $46                      ; $DD68: A5 46
    STA $52                      ; $DD6A: 85 52
    JSR Func_B00_DFFC            ; $DD6C: 20 FC DF
    LDA $50                      ; $DD6F: A5 50
    BEQ Loc_B00_DD81             ; $DD71: F0 0E
    LDA a:$0721                  ; $DD73: AD 21 07
    CMP #$80                     ; $DD76: C9 80
    BCC Loc_B00_DD96             ; $DD78: 90 1C
    AND #$FB                     ; $DD7A: 29 FB
    ORA #$02                     ; $DD7C: 09 02
    JMP Loc_B00_DD96             ; $DD7E: 4C 96 DD

Loc_B00_DD81:
    LDA a:$0721                  ; $DD81: AD 21 07
    CMP #$80                     ; $DD84: C9 80
    BCC Loc_B00_DD96             ; $DD86: 90 0E
    CLC                          ; $DD88: 18
    ADC #$02                     ; $DD89: 69 02
    AND #$06                     ; $DD8B: 29 06
    STA $44                      ; $DD8D: 85 44
    LDA a:$0721                  ; $DD8F: AD 21 07
    AND #$F8                     ; $DD92: 29 F8
    ORA $44                      ; $DD94: 05 44

Loc_B00_DD96:
    TAX                          ; $DD96: AA
    LDA $EC                      ; $DD97: A5 EC
    CMP #$07                     ; $DD99: C9 07
    BCC Loc_B00_DDA4             ; $DD9B: 90 07
    AND #$03                     ; $DD9D: 29 03
    TAX                          ; $DD9F: AA
    LDA a:$DDB5,X                ; $DDA0: BD B5 DD
    TAX                          ; $DDA3: AA

Loc_B00_DDA4:
    TXA                          ; $DDA4: 8A
    JSR Func_B00_DFE8            ; $DDA5: 20 E8 DF
    JSR Func_B00_DDC2            ; $DDA8: 20 C2 DD
    JSR Func_B00_DE47            ; $DDAB: 20 47 DE
    JSR Func_B00_DF56            ; $DDAE: 20 56 DF
    JSR Func_B00_DF96            ; $DDB1: 20 96 DF
    RTS                          ; $DDB4: 60
    .incbin "assets/player-pose-maps.bin", $0000, $000D
Func_B00_DDC2:
    LDA ScreenShakePhase                      ; $DDC2: A5 CC
    BNE Loc_B00_DE04             ; $DDC4: D0 3E
    LDA $50                      ; $DDC6: A5 50
    BNE Loc_B00_DE04             ; $DDC8: D0 3A
    LDX a:$0723                  ; $DDCA: AE 23 07
    LDY a:$0720                  ; $DDCD: AC 20 07
    JSR Func_B00_E01D            ; $DDD0: 20 1D E0
    BEQ Loc_B00_DE05             ; $DDD3: F0 30
    CMP #$03                     ; $DDD5: C9 03
    BEQ Loc_B00_DE04             ; $DDD7: F0 2B
    LDX a:$0723                  ; $DDD9: AE 23 07
    LDY a:$0720                  ; $DDDC: AC 20 07
    JSR Func_B00_E056            ; $DDDF: 20 56 E0
    CMP #$03                     ; $DDE2: C9 03
    BEQ Loc_B00_DDF8             ; $DDE4: F0 12
    LDA $52                      ; $DDE6: A5 52
    CMP #$04                     ; $DDE8: C9 04
    BNE Loc_B00_DDF8             ; $DDEA: D0 0C
    LDX $4A                      ; $DDEC: A6 4A
    LDA a:$0720                  ; $DDEE: AD 20 07
    AND #$F8                     ; $DDF1: 29 F8
    TAY                          ; $DDF3: A8
    JSR Func_B00_DFFC            ; $DDF4: 20 FC DF
    RTS                          ; $DDF7: 60

Loc_B00_DDF8:
    LDX a:$0723                  ; $DDF8: AE 23 07
    LDA a:$0720                  ; $DDFB: AD 20 07
    AND #$F8                     ; $DDFE: 29 F8
    TAY                          ; $DE00: A8
    JSR Func_B00_DFFC            ; $DE01: 20 FC DF

Loc_B00_DE04:
    RTS                          ; $DE04: 60

Loc_B00_DE05:
    LDX a:$0723                  ; $DE05: AE 23 07
    LDY a:$0720                  ; $DE08: AC 20 07
    JSR Func_B00_E056            ; $DE0B: 20 56 E0
    CMP #$03                     ; $DE0E: C9 03
    BEQ Loc_B00_DE04             ; $DE10: F0 F2
    LDA $52                      ; $DE12: A5 52
    CMP #$03                     ; $DE14: C9 03
    BCS Loc_B00_DE2E             ; $DE16: B0 16
    LDX a:$0723                  ; $DE18: AE 23 07
    LDY a:$0720                  ; $DE1B: AC 20 07
    JSR Func_B00_E056            ; $DE1E: 20 56 E0
    BEQ Loc_B00_DE2E             ; $DE21: F0 0B
    CMP #$03                     ; $DE23: C9 03
    BEQ Loc_B00_DE2E             ; $DE25: F0 07
    LDX $4A                      ; $DE27: A6 4A
    LDY $4B                      ; $DE29: A4 4B
    JMP Func_B00_DFFC            ; $DE2B: 4C FC DF

Loc_B00_DE2E:
    LDA $53                      ; $DE2E: A5 53
    CMP #$02                     ; $DE30: C9 02
    BCS Loc_B00_DE3E             ; $DE32: B0 0A
    LDA $52                      ; $DE34: A5 52
    CMP #$08                     ; $DE36: C9 08
    BEQ Loc_B00_DE3E             ; $DE38: F0 04
    LDA #$04                     ; $DE3A: A9 04
    STA $52                      ; $DE3C: 85 52

Loc_B00_DE3E:
    LDA #$01                     ; $DE3E: A9 01
    STA $50                      ; $DE40: 85 50
    LDA #$0B                     ; $DE42: A9 0B
    STA $51                      ; $DE44: 85 51

Loc_B00_DE46:
    RTS                          ; $DE46: 60

Func_B00_DE47:
    LDA $50                      ; $DE47: A5 50
    BEQ Loc_B00_DE46             ; $DE49: F0 FB
    LDX a:$0723                  ; $DE4B: AE 23 07
    LDY a:$0720                  ; $DE4E: AC 20 07
    JSR Func_B00_E056            ; $DE51: 20 56 E0
    BEQ Loc_B00_DE90             ; $DE54: F0 3A
    CMP #$03                     ; $DE56: C9 03
    BEQ Loc_B00_DE85             ; $DE58: F0 2B
    LDX $4A                      ; $DE5A: A6 4A
    LDY $4B                      ; $DE5C: A4 4B
    JSR Func_B00_DFFC            ; $DE5E: 20 FC DF
    LDX a:$0723                  ; $DE61: AE 23 07
    LDY a:$0720                  ; $DE64: AC 20 07
    JSR Func_B00_E01D            ; $DE67: 20 1D E0
    BNE Loc_B00_DEAC             ; $DE6A: D0 40
    LDA a:$0721                  ; $DE6C: AD 21 07
    CMP #$80                     ; $DE6F: C9 80
    BCC Loc_B00_DE7A             ; $DE71: 90 07
    AND #$FB                     ; $DE73: 29 FB
    ORA #$02                     ; $DE75: 09 02
    JSR Func_B00_DFE8            ; $DE77: 20 E8 DF

Loc_B00_DE7A:
    LDA #$01                     ; $DE7A: A9 01
    STA $50                      ; $DE7C: 85 50
    LDA #$0B                     ; $DE7E: A9 0B
    STA $51                      ; $DE80: 85 51
    JMP Loc_B00_DED5             ; $DE82: 4C D5 DE

Loc_B00_DE85:
    LDX $52                      ; $DE85: A6 52
    LDA a:$DDB9,X                ; $DE87: BD B9 DD
    JSR Func_B00_DFE8            ; $DE8A: 20 E8 DF
    JSR Func_B00_EFE8            ; $DE8D: 20 E8 EF

Loc_B00_DE90:
    LDX a:$0723                  ; $DE90: AE 23 07
    LDY a:$0720                  ; $DE93: AC 20 07
    JSR Func_B00_E01D            ; $DE96: 20 1D E0
    BEQ Loc_B00_DED9             ; $DE99: F0 3E
    CMP #$07                     ; $DE9B: C9 07
    BEQ Loc_B00_DEE9             ; $DE9D: F0 4A
    CMP #$03                     ; $DE9F: C9 03
    BEQ Loc_B00_DEA6             ; $DEA1: F0 03
    JSR Func_B00_F128            ; $DEA3: 20 28 F1

Loc_B00_DEA6:
    LDA $51                      ; $DEA6: A5 51
    CMP #$0B                     ; $DEA8: C9 0B
    BCC Loc_B00_DEBB             ; $DEAA: 90 0F

Loc_B00_DEAC:
    LDX a:$0723                  ; $DEAC: AE 23 07
    LDA a:$0720                  ; $DEAF: AD 20 07
    AND #$F8                     ; $DEB2: 29 F8
    TAY                          ; $DEB4: A8
    JSR Func_B00_DFFC            ; $DEB5: 20 FC DF
    JSR Func_B00_CB05            ; $DEB8: 20 05 CB

Loc_B00_DEBB:
    LDA #$00                     ; $DEBB: A9 00
    STA $50                      ; $DEBD: 85 50
    STA $EC                      ; $DEBF: 85 EC
    STA $A3                      ; $DEC1: 85 A3
    LDA a:$0721                  ; $DEC3: AD 21 07
    CMP #$80                     ; $DEC6: C9 80
    BCC Loc_B00_DEDE             ; $DEC8: 90 14
    JSR Func_B00_C620            ; $DECA: 20 20 C6
    AND #$80                     ; $DECD: 29 80
    BEQ Loc_B00_DED5             ; $DECF: F0 04
    LDA $24                      ; $DED1: A5 24
    BEQ Loc_B00_DEDA             ; $DED3: F0 05

Loc_B00_DED5:
    LDA #$00                     ; $DED5: A9 00
    STA $53                      ; $DED7: 85 53

Loc_B00_DED9:
    RTS                          ; $DED9: 60

Loc_B00_DEDA:
    JSR Func_B00_F10C            ; $DEDA: 20 0C F1
    RTS                          ; $DEDD: 60

Loc_B00_DEDE:
    LDA #$FF                     ; $DEDE: A9 FF
    STA ScreenShakeY                      ; $DEE0: 85 CD
    LDA #$01                     ; $DEE2: A9 01
    STA ScreenShakePhase                      ; $DEE4: 85 CC
    JMP Loc_B00_DED5             ; $DEE6: 4C D5 DE

Loc_B00_DEE9:
    LDX a:$0723                  ; $DEE9: AE 23 07
    LDA a:$0720                  ; $DEEC: AD 20 07
    AND #$F0                     ; $DEEF: 29 F0
    TAY                          ; $DEF1: A8
    JSR Func_B00_DFFC            ; $DEF2: 20 FC DF
    LDA a:$0723                  ; $DEF5: AD 23 07
    STA $28                      ; $DEF8: 85 28
    LDA a:$0720                  ; $DEFA: AD 20 07
    STA $29                      ; $DEFD: 85 29
    JSR Func_B00_D23B            ; $DEFF: 20 3B D2
    BNE Loc_B00_DF4C             ; $DF02: D0 48
    LDX $52                      ; $DF04: A6 52
    JSR Func_B00_C620            ; $DF06: 20 20 C6
    AND #$02                     ; $DF09: 29 02
    BEQ Loc_B00_DF15             ; $DF0B: F0 08
    JSR Func_B00_DF4D            ; $DF0D: 20 4D DF
    LDX #$02                     ; $DF10: A2 02
    JMP Loc_B00_DF21             ; $DF12: 4C 21 DF

Loc_B00_DF15:
    JSR Func_B00_C620            ; $DF15: 20 20 C6
    AND #$01                     ; $DF18: 29 01
    BEQ Loc_B00_DF21             ; $DF1A: F0 05
    JSR Func_B00_DF4D            ; $DF1C: 20 4D DF
    LDX #$01                     ; $DF1F: A2 01

Loc_B00_DF21:
    STX $52                      ; $DF21: 86 52
    LDX #$03                     ; $DF23: A2 03
    LDA a:$0721                  ; $DF25: AD 21 07
    CMP #$80                     ; $DF28: C9 80
    BCC Loc_B00_DF3D             ; $DF2A: 90 11
    JSR Func_B00_C620            ; $DF2C: 20 20 C6
    AND #$80                     ; $DF2F: 29 80
    BEQ Loc_B00_DF3D             ; $DF31: F0 0A
    LDA $24                      ; $DF33: A5 24
    BNE Loc_B00_DF3D             ; $DF35: D0 06
    LDA #$01                     ; $DF37: A9 01
    STA $24                      ; $DF39: 85 24
    LDX #$00                     ; $DF3B: A2 00

Loc_B00_DF3D:
    STX $51                      ; $DF3D: 86 51
    LDX a:$0723                  ; $DF3F: AE 23 07
    LDA a:$0720                  ; $DF42: AD 20 07
    CLC                          ; $DF45: 18
    ADC #$04                     ; $DF46: 69 04
    TAY                          ; $DF48: A8
    JSR Func_B00_DFFC            ; $DF49: 20 FC DF

Loc_B00_DF4C:
    RTS                          ; $DF4C: 60

Func_B00_DF4D:
    LDA $53                      ; $DF4D: A5 53
    BNE Loc_B00_DF55             ; $DF4F: D0 04
    LDA #$01                     ; $DF51: A9 01
    STA $53                      ; $DF53: 85 53

Loc_B00_DF55:
    RTS                          ; $DF55: 60

Func_B00_DF56:
    LDA $50                      ; $DF56: A5 50
    BNE Loc_B00_DF95             ; $DF58: D0 3B
    LDX a:$0723                  ; $DF5A: AE 23 07
    LDY a:$0720                  ; $DF5D: AC 20 07
    JSR Func_B00_E056            ; $DF60: 20 56 E0
    BEQ Loc_B00_DF95             ; $DF63: F0 30
    CMP #$03                     ; $DF65: C9 03
    BEQ Loc_B00_DF95             ; $DF67: F0 2C
    LDX $4A                      ; $DF69: A6 4A
    LDY $4B                      ; $DF6B: A4 4B
    JSR Func_B00_DFFC            ; $DF6D: 20 FC DF
    LDX a:$0723                  ; $DF70: AE 23 07
    LDY a:$0720                  ; $DF73: AC 20 07
    JSR Func_B00_E01D            ; $DF76: 20 1D E0
    BNE Loc_B00_DF95             ; $DF79: D0 1A
    LDA a:$0721                  ; $DF7B: AD 21 07
    CMP #$80                     ; $DF7E: C9 80
    BCC Loc_B00_DF89             ; $DF80: 90 07
    AND #$FB                     ; $DF82: 29 FB
    ORA #$02                     ; $DF84: 09 02
    JSR Func_B00_DFE8            ; $DF86: 20 E8 DF

Loc_B00_DF89:
    LDA #$01                     ; $DF89: A9 01
    STA $50                      ; $DF8B: 85 50
    LDA #$0B                     ; $DF8D: A9 0B
    STA $51                      ; $DF8F: 85 51
    LDA #$00                     ; $DF91: A9 00
    STA $53                      ; $DF93: 85 53

Loc_B00_DF95:
    RTS                          ; $DF95: 60

Func_B00_DF96:
    LDA $50                      ; $DF96: A5 50
    BNE Loc_B00_DFD4             ; $DF98: D0 3A
    LDA a:$0721                  ; $DF9A: AD 21 07
    CMP #$80                     ; $DF9D: C9 80
    BCC Loc_B00_DFD4             ; $DF9F: 90 33
    JSR Func_B00_C620            ; $DFA1: 20 20 C6
    AND #$80                     ; $DFA4: 29 80
    BEQ Loc_B00_DFD4             ; $DFA6: F0 2C
    LDA $24                      ; $DFA8: A5 24
    BNE Loc_B00_DFD4             ; $DFAA: D0 28
    LDA #$01                     ; $DFAC: A9 01
    STA $24                      ; $DFAE: 85 24
    LDX a:$0723                  ; $DFB0: AE 23 07
    LDY a:$0720                  ; $DFB3: AC 20 07
    JSR Func_B00_E01D            ; $DFB6: 20 1D E0
    CMP #$01                     ; $DFB9: C9 01
    BEQ Loc_B00_DFC5             ; $DFBB: F0 08
    CMP #$02                     ; $DFBD: C9 02
    BEQ Loc_B00_DFC5             ; $DFBF: F0 04
    CMP #$07                     ; $DFC1: C9 07
    BNE Loc_B00_DFD4             ; $DFC3: D0 0F

Loc_B00_DFC5:
    LDA #$01                     ; $DFC5: A9 01
    STA $50                      ; $DFC7: 85 50
    LDA #$03                     ; $DFC9: A9 03
    STA $51                      ; $DFCB: 85 51
    LDA #$01                     ; $DFCD: A9 01
    STA $48                      ; $DFCF: 85 48
    JSR Func_B00_F10C            ; $DFD1: 20 0C F1

Loc_B00_DFD4:
    RTS                          ; $DFD4: 60

PtrTable_B00_DFD5:
    .incbin "assets/vertical-motion-deltas.bin", $0000, $0013
Func_B00_DFE8:
    TAX                          ; $DFE8: AA
    STX a:$0721                  ; $DFE9: 8E 21 07
    INX                          ; $DFEC: E8
    STX a:$0725                  ; $DFED: 8E 25 07
    CLC                          ; $DFF0: 18
    ADC #$10                     ; $DFF1: 69 10
    STA a:$072D                  ; $DFF3: 8D 2D 07
    TAX                          ; $DFF6: AA
    INX                          ; $DFF7: E8
    STX a:$0729                  ; $DFF8: 8E 29 07
    RTS                          ; $DFFB: 60

Func_B00_DFFC:
    STX a:$0723                  ; $DFFC: 8E 23 07
    STX a:$072F                  ; $DFFF: 8E 2F 07
    TXA                          ; $E002: 8A
    CLC                          ; $E003: 18
    ADC #$08                     ; $E004: 69 08
    STA a:$0727                  ; $E006: 8D 27 07
    STA a:$072B                  ; $E009: 8D 2B 07
    STY a:$0720                  ; $E00C: 8C 20 07
    STY a:$0724                  ; $E00F: 8C 24 07
    TYA                          ; $E012: 98
    CLC                          ; $E013: 18
    ADC #$08                     ; $E014: 69 08
    STA a:$0728                  ; $E016: 8D 28 07
    STA a:$072C                  ; $E019: 8D 2C 07
    RTS                          ; $E01C: 60

Func_B00_E01D:
    LDA $53                      ; $E01D: A5 53
    BEQ Func_B00_E042            ; $E01F: F0 21
    LDA a:$0721                  ; $E021: AD 21 07
    CMP #$80                     ; $E024: C9 80
    BCC Func_B00_E042            ; $E026: 90 1A
    LDA $52                      ; $E028: A5 52
    CMP #$03                     ; $E02A: C9 03
    BCS Func_B00_E042            ; $E02C: B0 14
    CMP #$02                     ; $E02E: C9 02
    BNE Loc_B00_E039             ; $E030: D0 07
    TXA                          ; $E032: 8A
    CLC                          ; $E033: 18
    ADC #$0B                     ; $E034: 69 0B
    JMP Loc_B00_E03D             ; $E036: 4C 3D E0

Loc_B00_E039:
    TXA                          ; $E039: 8A
    CLC                          ; $E03A: 18
    ADC #$04                     ; $E03B: 69 04

Loc_B00_E03D:
    STA $28                      ; $E03D: 85 28
    JMP Loc_B00_E048             ; $E03F: 4C 48 E0

Func_B00_E042:
    TXA                          ; $E042: 8A
    CLC                          ; $E043: 18
    ADC #$08                     ; $E044: 69 08
    STA $28                      ; $E046: 85 28

Loc_B00_E048:
    TYA                          ; $E048: 98
    SEC                          ; $E049: 38
    SBC #$20                     ; $E04A: E9 20
    STA $29                      ; $E04C: 85 29
    JSR Func_B00_E0CF            ; $E04E: 20 CF E0
    LDY #$10                     ; $E051: A0 10
    LDA ($00),Y                  ; $E053: B1 00
    RTS                          ; $E055: 60

Func_B00_E056:
    LDA $53                      ; $E056: A5 53
    BEQ Func_B00_E07B            ; $E058: F0 21
    LDA a:$0721                  ; $E05A: AD 21 07
    CMP #$80                     ; $E05D: C9 80
    BCC Func_B00_E07B            ; $E05F: 90 1A
    LDA $52                      ; $E061: A5 52
    CMP #$03                     ; $E063: C9 03
    BCS Func_B00_E07B            ; $E065: B0 14
    CMP #$02                     ; $E067: C9 02
    BNE Loc_B00_E072             ; $E069: D0 07
    TXA                          ; $E06B: 8A
    CLC                          ; $E06C: 18
    ADC #$06                     ; $E06D: 69 06
    JMP Loc_B00_E076             ; $E06F: 4C 76 E0

Loc_B00_E072:
    TXA                          ; $E072: 8A
    CLC                          ; $E073: 18
    ADC #$09                     ; $E074: 69 09

Loc_B00_E076:
    STA $28                      ; $E076: 85 28
    JMP Loc_B00_E081             ; $E078: 4C 81 E0

Func_B00_E07B:
    TXA                          ; $E07B: 8A
    CLC                          ; $E07C: 18
    ADC #$08                     ; $E07D: 69 08
    STA $28                      ; $E07F: 85 28

Loc_B00_E081:
    TYA                          ; $E081: 98
    SEC                          ; $E082: 38
    SBC #$18                     ; $E083: E9 18
    STA $29                      ; $E085: 85 29
    JSR Func_B00_E0CF            ; $E087: 20 CF E0
    LDY #$00                     ; $E08A: A0 00
    LDA ($00),Y                  ; $E08C: B1 00
    RTS                          ; $E08E: 60

Func_B00_E08F:
    LDA $5B                      ; $E08F: A5 5B
    BEQ Func_B00_E07B            ; $E091: F0 E8
    LDA $5A                      ; $E093: A5 5A
    CMP #$03                     ; $E095: C9 03
    BCS Func_B00_E07B            ; $E097: B0 E2
    CMP #$02                     ; $E099: C9 02
    BNE Loc_B00_E0A4             ; $E09B: D0 07
    TXA                          ; $E09D: 8A
    CLC                          ; $E09E: 18
    ADC #$06                     ; $E09F: 69 06
    JMP Loc_B00_E076             ; $E0A1: 4C 76 E0

Loc_B00_E0A4:
    TXA                          ; $E0A4: 8A
    CLC                          ; $E0A5: 18
    ADC #$0A                     ; $E0A6: 69 0A
    JMP Loc_B00_E076             ; $E0A8: 4C 76 E0

Func_B00_E0AB:
    TXA                          ; $E0AB: 8A
    CLC                          ; $E0AC: 18
    ADC #$08                     ; $E0AD: 69 08
    STA $28                      ; $E0AF: 85 28
    TYA                          ; $E0B1: 98
    SEC                          ; $E0B2: 38
    SBC #$28                     ; $E0B3: E9 28
    STA $29                      ; $E0B5: 85 29
    JSR Func_B00_E0CF            ; $E0B7: 20 CF E0
    LDY #$00                     ; $E0BA: A0 00
    LDA ($00),Y                  ; $E0BC: B1 00
    RTS                          ; $E0BE: 60

Func_B00_E0BF:
    JSR Func_B00_E07B            ; $E0BF: 20 7B E0
    DEC $00                      ; $E0C2: C6 00
    LDA ($00),Y                  ; $E0C4: B1 00
    RTS                          ; $E0C6: 60

Func_B00_E0C7:
    JSR Func_B00_E07B            ; $E0C7: 20 7B E0
    INC $00                      ; $E0CA: E6 00
    LDA ($00),Y                  ; $E0CC: B1 00
    RTS                          ; $E0CE: 60

Func_B00_E0CF:
    JSR Func_B00_E8DC            ; $E0CF: 20 DC E8
    JSR Func_B00_E36D            ; $E0D2: 20 6D E3
    RTS                          ; $E0D5: 60

Func_B00_E0D6:
    LDA $44                      ; $E0D6: A5 44
    AND #$02                     ; $E0D8: 29 02
    BNE Loc_B00_E111             ; $E0DA: D0 35
    LDA $44                      ; $E0DC: A5 44
    AND #$01                     ; $E0DE: 29 01
    BNE Loc_B00_E123             ; $E0E0: D0 41
    LDA $48                      ; $E0E2: A5 48
    BNE Loc_B00_E0F2             ; $E0E4: D0 0C
    LDA $44                      ; $E0E6: A5 44
    AND #$04                     ; $E0E8: 29 04
    BNE Loc_B00_E102             ; $E0EA: D0 16
    LDA $44                      ; $E0EC: A5 44
    AND #$08                     ; $E0EE: 29 08
    BNE Loc_B00_E0F3             ; $E0F0: D0 01

Loc_B00_E0F2:
    RTS                          ; $E0F2: 60

Loc_B00_E0F3:
    DEY                          ; $E0F3: 88
    DEY                          ; $E0F4: 88
    LDA $45                      ; $E0F5: A5 45
    AND #$C7                     ; $E0F7: 29 C7
    ORA #$08                     ; $E0F9: 09 08
    STA $45                      ; $E0FB: 85 45
    LDA #$08                     ; $E0FD: A9 08
    STA $46                      ; $E0FF: 85 46
    RTS                          ; $E101: 60

Loc_B00_E102:
    INY                          ; $E102: C8
    INY                          ; $E103: C8
    LDA $45                      ; $E104: A5 45
    AND #$C7                     ; $E106: 29 C7
    ORA #$00                     ; $E108: 09 00
    STA $45                      ; $E10A: 85 45
    LDA #$04                     ; $E10C: A9 04
    STA $46                      ; $E10E: 85 46
    RTS                          ; $E110: 60

Loc_B00_E111:
    TXA                          ; $E111: 8A
    SEC                          ; $E112: 38
    SBC $47                      ; $E113: E5 47
    TAX                          ; $E115: AA
    LDA $45                      ; $E116: A5 45
    AND #$C7                     ; $E118: 29 C7
    ORA #$28                     ; $E11A: 09 28
    STA $45                      ; $E11C: 85 45
    LDA #$02                     ; $E11E: A9 02
    STA $46                      ; $E120: 85 46
    RTS                          ; $E122: 60

Loc_B00_E123:
    TXA                          ; $E123: 8A
    CLC                          ; $E124: 18
    ADC $47                      ; $E125: 65 47
    TAX                          ; $E127: AA
    LDA $45                      ; $E128: A5 45
    AND #$C7                     ; $E12A: 29 C7
    ORA #$20                     ; $E12C: 09 20
    STA $45                      ; $E12E: 85 45
    LDA #$01                     ; $E130: A9 01
    STA $46                      ; $E132: 85 46
    RTS                          ; $E134: 60

Func_B00_E135:
    LDX #$00                     ; $E135: A2 00

Loc_B00_E137:
    LDA a:$E3AD,X                ; $E137: BD AD E3
    STA a:$0280,X                ; $E13A: 9D 80 02
    INX                          ; $E13D: E8
    CPX #$20                     ; $E13E: E0 20
    BNE Loc_B00_E137             ; $E140: D0 F5
    LDA #$01                     ; $E142: A9 01
    STA $8E                      ; $E144: 85 8E
    LDA #$01                     ; $E146: A9 01
    STA $E0                      ; $E148: 85 E0
    LDA #$01                     ; $E14A: A9 01
    STA $20                      ; $E14C: 85 20
    LDA #$07                     ; $E14E: A9 07
    STA $28                      ; $E150: 85 28
    LDA #$05                     ; $E152: A9 05
    STA $29                      ; $E154: 85 29
    LDA #$00                     ; $E156: A9 00
    STA $2A                      ; $E158: 85 2A
    JSR Func_B00_EF4D            ; $E15A: 20 4D EF
    JSR Func_B00_E975            ; $E15D: 20 75 E9
    JSR Func_B00_E3CD            ; $E160: 20 CD E3
    JSR Func_B00_E30F            ; $E163: 20 0F E3
    JSR Func_B00_E241            ; $E166: 20 41 E2

Loc_B00_E169:
    JSR Func_B00_E975            ; $E169: 20 75 E9
    JSR Func_B00_E382            ; $E16C: 20 82 E3
    LDA $9E                      ; $E16F: A5 9E
    BNE Loc_B00_E1AE             ; $E171: D0 3B
    LDA $9F                      ; $E173: A5 9F
    BNE Loc_B00_E1AE             ; $E175: D0 37
    LDA #$80                     ; $E177: A9 80
    STA $00                      ; $E179: 85 00
    LDY #$00                     ; $E17B: A0 00

Loc_B00_E17D:
    LDA Controller1Buttons                      ; $E17D: A5 1A
    AND $00                      ; $E17F: 25 00
    BNE Loc_B00_E18C             ; $E181: D0 09
    INY                          ; $E183: C8
    INY                          ; $E184: C8
    LSR $00                      ; $E185: 46 00
    BCC Loc_B00_E17D             ; $E187: 90 F4
    JMP Func_B00_E19F            ; $E189: 4C 9F E1

Loc_B00_E18C:
    LDA a:PtrTable_B00_E1C1,Y    ; $E18C: B9 C1 E1
    STA $00                      ; $E18F: 85 00
    LDA a:$E1C2,Y                ; $E191: B9 C2 E1
    STA $01                      ; $E194: 85 01
    JSR Func_B00_E19C            ; $E196: 20 9C E1
    JMP Func_B00_E19F            ; $E199: 4C 9F E1

Func_B00_E19C:
    JMP ($00)                    ; $E19C: 6C 00 00

Func_B00_E19F:
    LDA Controller2Buttons                      ; $E19F: A5 1B
    AND #$80                     ; $E1A1: 29 80
    BEQ Loc_B00_E1AE             ; $E1A3: F0 09
    LDA Controller2Buttons                      ; $E1A5: A5 1B
    AND #$40                     ; $E1A7: 29 40
    BEQ Loc_B00_E1AE             ; $E1A9: F0 03
    JSR Func_B00_E202            ; $E1AB: 20 02 E2

Loc_B00_E1AE:
    LDA Controller1Buttons                      ; $E1AE: A5 1A
    BNE Loc_B00_E169             ; $E1B0: D0 B7
    LDA Controller2Buttons                      ; $E1B2: A5 1B
    BNE Loc_B00_E169             ; $E1B4: D0 B3
    LDA #$00                     ; $E1B6: A9 00
    STA $9E                      ; $E1B8: 85 9E
    LDA #$00                     ; $E1BA: A9 00
    STA $9F                      ; $E1BC: 85 9F
    JMP Loc_B00_E169             ; $E1BE: 4C 69 E1

PtrTable_B00_E1C1:
    .addr Loc_B00_E29D
    .addr Loc_B00_E215
    .addr Loc_B00_E22E
    .addr Loc_B00_E1D1
    .addr Loc_B00_E2D7
    .addr Loc_B00_E2E5
    .addr Loc_B00_E2F3
    .addr Loc_B00_E301

Loc_B00_E1D1:
    LDA #$00                     ; $E1D1: A9 00
    STA $8E                      ; $E1D3: 85 8E
    PLA                          ; $E1D5: 68
    PLA                          ; $E1D6: 68
    RTS                          ; $E1D7: 60
; Dormant native helper retained as instructions during payload-history cleanup
    LDX $20
    CPX #$01
    BNE *+4
    LDX #$00
    INX
    STX $20
    LDA #$01
    STA $9F
    JSR $E975
    JMP $E2B1
; Dormant native helper retained as instructions during payload-history cleanup
    LDX $20
    CPX #$01
    BNE *+4
    LDX #$02
    DEX
    STX $20
    LDA #$01
    STA $9F
    JSR $E975
    JMP $E2B1
Func_B00_E202:
    JSR Func_B00_E975            ; $E202: 20 75 E9
    LDX #$00                     ; $E205: A2 00
    TXA                          ; $E207: 8A

Loc_B00_E208:
    STA a:$0600,X                ; $E208: 9D 00 06
    INX                          ; $E20B: E8
    BNE Loc_B00_E208             ; $E20C: D0 FA
    LDA #$01                     ; $E20E: A9 01
    STA $9F                      ; $E210: 85 9F
    JMP Loc_B00_E2B1             ; $E212: 4C B1 E2

Loc_B00_E215:
    LDA Controller1Buttons                      ; $E215: A5 1A
    AND #$0F                     ; $E217: 29 0F
    BNE Loc_B00_E22E             ; $E219: D0 13
    LDX $2A                      ; $E21B: A6 2A
    CPX #$09                     ; $E21D: E0 09
    BNE Loc_B00_E223             ; $E21F: D0 02
    LDX #$FF                     ; $E221: A2 FF

Loc_B00_E223:
    INX                          ; $E223: E8
    CPX #$04                     ; $E224: E0 04
    BNE Loc_B00_E229             ; $E226: D0 01
    INX                          ; $E228: E8

Loc_B00_E229:
    STX $2A                      ; $E229: 86 2A
    JMP Func_B00_E241            ; $E22B: 4C 41 E2

Loc_B00_E22E:
    LDX $2A                      ; $E22E: A6 2A
    CPX #$00                     ; $E230: E0 00
    BNE Loc_B00_E236             ; $E232: D0 02
    LDX #$0A                     ; $E234: A2 0A

Loc_B00_E236:
    DEX                          ; $E236: CA
    CPX #$04                     ; $E237: E0 04
    BNE Loc_B00_E23C             ; $E239: D0 01
    DEX                          ; $E23B: CA

Loc_B00_E23C:
    STX $2A                      ; $E23C: 86 2A
    JMP Func_B00_E241            ; $E23E: 4C 41 E2

Func_B00_E241:
    LDA $2A                      ; $E241: A5 2A
    BNE Loc_B00_E250             ; $E243: D0 0B
    LDA #$ED                     ; $E245: A9 ED
    STA $00                      ; $E247: 85 00
    LDA #$E8                     ; $E249: A9 E8
    STA $01                      ; $E24B: 85 01
    JMP Loc_B00_E260             ; $E24D: 4C 60 E2

Loc_B00_E250:
    LDA $2A                      ; $E250: A5 2A
    ASL A                        ; $E252: 0A
    ASL A                        ; $E253: 0A
    ASL A                        ; $E254: 0A
    CLC                          ; $E255: 18
    ADC #$F5                     ; $E256: 69 F5
    STA $00                      ; $E258: 85 00
    LDA #$E8                     ; $E25A: A9 E8
    ADC #$00                     ; $E25C: 69 00
    STA $01                      ; $E25E: 85 01

Loc_B00_E260:
    LDY #$00                     ; $E260: A0 00
    LDA ($00),Y                  ; $E262: B1 00
    STA a:$0291                  ; $E264: 8D 91 02
    INY                          ; $E267: C8
    LDA ($00),Y                  ; $E268: B1 00
    STA a:$0295                  ; $E26A: 8D 95 02
    INY                          ; $E26D: C8
    LDA ($00),Y                  ; $E26E: B1 00
    STA a:$0299                  ; $E270: 8D 99 02
    INY                          ; $E273: C8
    LDA ($00),Y                  ; $E274: B1 00
    STA a:$029D                  ; $E276: 8D 9D 02
    LDX #$02                     ; $E279: A2 02
    LDA $2A                      ; $E27B: A5 2A
    CMP #$08                     ; $E27D: C9 08
    BCC Loc_B00_E284             ; $E27F: 90 03
    AND #$01                     ; $E281: 29 01
    TAX                          ; $E283: AA

Loc_B00_E284:
    TXA                          ; $E284: 8A
    STA a:$0292                  ; $E285: 8D 92 02
    STA a:$0296                  ; $E288: 8D 96 02
    STA a:$029A                  ; $E28B: 8D 9A 02
    STA a:$029E                  ; $E28E: 8D 9E 02
    JSR Func_B00_E29C            ; $E291: 20 9C E2
    JSR Func_B00_C270            ; $E294: 20 70 C2
    LDA #$01                     ; $E297: A9 01
    STA $9E                      ; $E299: 85 9E
    RTS                          ; $E29B: 60

Func_B00_E29C:
    RTS                          ; $E29C: 60

Loc_B00_E29D:
    JSR Func_B00_E975            ; $E29D: 20 75 E9
    JSR Func_B00_E36D            ; $E2A0: 20 6D E3
    LDY #$00                     ; $E2A3: A0 00
    LDA ($00),Y                  ; $E2A5: B1 00
    STA $9D                      ; $E2A7: 85 9D
    LDA $2A                      ; $E2A9: A5 2A
    STA ($00),Y                  ; $E2AB: 91 00
    LDA #$01                     ; $E2AD: A9 01
    STA $9E                      ; $E2AF: 85 9E

Loc_B00_E2B1:
    JSR Func_B00_C262            ; $E2B1: 20 62 C2
    BNE Loc_B00_E2CA             ; $E2B4: D0 14
    LDA #$00                     ; $E2B6: A9 00
    STA a:$0642                  ; $E2B8: 8D 42 06
    STA a:$0643                  ; $E2BB: 8D 43 06
    STA a:$0644                  ; $E2BE: 8D 44 06
    STA a:$0652                  ; $E2C1: 8D 52 06
    STA a:$0653                  ; $E2C4: 8D 53 06
    STA a:$0654                  ; $E2C7: 8D 54 06

Loc_B00_E2CA:
    JSR Func_B00_E3CD            ; $E2CA: 20 CD E3
    JSR Func_B00_EA13            ; $E2CD: 20 13 EA
    JSR Func_B00_E29C            ; $E2D0: 20 9C E2
    JSR Func_B00_C270            ; $E2D3: 20 70 C2
    RTS                          ; $E2D6: 60

Loc_B00_E2D7:
    LDX $29                      ; $E2D7: A6 29
    CPX #$02                     ; $E2D9: E0 02
    BNE Loc_B00_E2DF             ; $E2DB: D0 02
    LDX #$0C                     ; $E2DD: A2 0C

Loc_B00_E2DF:
    DEX                          ; $E2DF: CA
    STX $29                      ; $E2E0: 86 29
    JMP Func_B00_E30F            ; $E2E2: 4C 0F E3

Loc_B00_E2E5:
    LDX $29                      ; $E2E5: A6 29
    CPX #$0B                     ; $E2E7: E0 0B
    BNE Loc_B00_E2ED             ; $E2E9: D0 02
    LDX #$01                     ; $E2EB: A2 01

Loc_B00_E2ED:
    INX                          ; $E2ED: E8
    STX $29                      ; $E2EE: 86 29
    JMP Func_B00_E30F            ; $E2F0: 4C 0F E3

Loc_B00_E2F3:
    LDX $28                      ; $E2F3: A6 28
    CPX #$00                     ; $E2F5: E0 00
    BNE Loc_B00_E2FB             ; $E2F7: D0 02
    LDX #$10                     ; $E2F9: A2 10

Loc_B00_E2FB:
    DEX                          ; $E2FB: CA
    STX $28                      ; $E2FC: 86 28
    JMP Func_B00_E30F            ; $E2FE: 4C 0F E3

Loc_B00_E301:
    LDX $28                      ; $E301: A6 28
    CPX #$0F                     ; $E303: E0 0F
    BNE Loc_B00_E309             ; $E305: D0 02
    LDX #$FF                     ; $E307: A2 FF

Loc_B00_E309:
    INX                          ; $E309: E8
    STX $28                      ; $E30A: 86 28
    JMP Func_B00_E30F            ; $E30C: 4C 0F E3

Func_B00_E30F:
    LDA $28                      ; $E30F: A5 28
    STA $40                      ; $E311: 85 40
    LDA $29                      ; $E313: A5 29
    STA $42                      ; $E315: 85 42
    ASL $40                      ; $E317: 06 40
    ASL $42                      ; $E319: 06 42
    JSR Func_B00_E364            ; $E31B: 20 64 E3
    STY a:$0280                  ; $E31E: 8C 80 02
    STX a:$0283                  ; $E321: 8E 83 02
    STY a:$0290                  ; $E324: 8C 90 02
    STX a:$0293                  ; $E327: 8E 93 02
    INC $40                      ; $E32A: E6 40
    JSR Func_B00_E364            ; $E32C: 20 64 E3
    STY a:$0284                  ; $E32F: 8C 84 02
    STX a:$0287                  ; $E332: 8E 87 02
    STY a:$0294                  ; $E335: 8C 94 02
    STX a:$0297                  ; $E338: 8E 97 02
    INC $42                      ; $E33B: E6 42
    JSR Func_B00_E364            ; $E33D: 20 64 E3
    STY a:$028C                  ; $E340: 8C 8C 02
    STX a:$028F                  ; $E343: 8E 8F 02
    STY a:$029C                  ; $E346: 8C 9C 02
    STX a:$029F                  ; $E349: 8E 9F 02
    DEC $40                      ; $E34C: C6 40
    JSR Func_B00_E364            ; $E34E: 20 64 E3
    STY a:$0288                  ; $E351: 8C 88 02
    STX a:$028B                  ; $E354: 8E 8B 02
    STY a:$0298                  ; $E357: 8C 98 02
    STX a:$029B                  ; $E35A: 8E 9B 02
    DEC $42                      ; $E35D: C6 42
    LDA #$01                     ; $E35F: A9 01
    STA $9E                      ; $E361: 85 9E
    RTS                          ; $E363: 60

Func_B00_E364:
    JSR Func_B00_E8CF            ; $E364: 20 CF E8
    TYA                          ; $E367: 98
    CLC                          ; $E368: 18
    ADC #$20                     ; $E369: 69 20
    TAY                          ; $E36B: A8
    RTS                          ; $E36C: 60

Func_B00_E36D:
    LDA $29                      ; $E36D: A5 29
    ASL A                        ; $E36F: 0A
    ASL A                        ; $E370: 0A
    ASL A                        ; $E371: 0A
    ASL A                        ; $E372: 0A
    CLC                          ; $E373: 18
    ADC #$40                     ; $E374: 69 40
    CLC                          ; $E376: 18
    ADC $28                      ; $E377: 65 28
    STA $00                      ; $E379: 85 00
    LDA #$06                     ; $E37B: A9 06
    ADC #$00                     ; $E37D: 69 00
    STA $01                      ; $E37F: 85 01
    RTS                          ; $E381: 60

Func_B00_E382:
    LDX #$00                     ; $E382: A2 00
    LDY #$00                     ; $E384: A0 00

Loc_B00_E386:
    LDA a:$0280,Y                ; $E386: B9 80 02
    STA a:$0700,X                ; $E389: 9D 00 07
    INX                          ; $E38C: E8
    INY                          ; $E38D: C8
    CPY #$20                     ; $E38E: C0 20
    BNE Loc_B00_E386             ; $E390: D0 F4
    LDX #$FF                     ; $E392: A2 FF
    INC $4D                      ; $E394: E6 4D
    LDA $4D                      ; $E396: A5 4D
    AND #$7F                     ; $E398: 29 7F
    CMP #$40                     ; $E39A: C9 40
    BCC Loc_B00_E3A0             ; $E39C: 90 02
    LDX #$20                     ; $E39E: A2 20

Loc_B00_E3A0:
    STX a:$0281                  ; $E3A0: 8E 81 02
    STX a:$0285                  ; $E3A3: 8E 85 02
    STX a:$0289                  ; $E3A6: 8E 89 02
    STX a:$028D                  ; $E3A9: 8E 8D 02
    RTS                          ; $E3AC: 60
    .incbin "assets/design-cursor-oam.bin", $0000, $0020
Func_B00_E3CD:
    JSR Func_B00_EFAA            ; $E3CD: 20 AA EF
    JSR Func_B00_EF6C            ; $E3D0: 20 6C EF
    LDA #$3F                     ; $E3D3: A9 3F
    STA a:PPUADDR                  ; $E3D5: 8D 06 20
    LDX #$00                     ; $E3D8: A2 00
    STX a:PPUADDR                  ; $E3DA: 8E 06 20
    LDX #$00                     ; $E3DD: A2 00

Loc_B00_E3DF:
    LDA a:$C030,X                ; $E3DF: BD 30 C0
    JSR WritePpuDataAndReturn            ; $E3E2: 20 26 C0
    INX                          ; $E3E5: E8
    CPX #$20                     ; $E3E6: E0 20
    BNE Loc_B00_E3DF             ; $E3E8: D0 F5
    LDA #$3F                     ; $E3EA: A9 3F
    STA a:PPUADDR                  ; $E3EC: 8D 06 20
    LDX #$08                     ; $E3EF: A2 08
    STX a:PPUADDR                  ; $E3F1: 8E 06 20
    LDX $20                      ; $E3F4: A6 20
    DEX                          ; $E3F6: CA
    TXA                          ; $E3F7: 8A
    AND #$03                     ; $E3F8: 29 03
    ASL A                        ; $E3FA: 0A
    ASL A                        ; $E3FB: 0A
    ASL A                        ; $E3FC: 0A
    TAX                          ; $E3FD: AA
    LDY #$08                     ; $E3FE: A0 08

Loc_B00_E400:
    LDA a:$C050,X                ; $E400: BD 50 C0
    JSR WritePpuDataAndReturn            ; $E403: 20 26 C0
    INX                          ; $E406: E8
    DEY                          ; $E407: 88
    BNE Loc_B00_E400             ; $E408: D0 F6
    LDA #$23                     ; $E40A: A9 23
    STA a:PPUADDR                  ; $E40C: 8D 06 20
    LDX #$C0                     ; $E40F: A2 C0
    STX a:PPUADDR                  ; $E411: 8E 06 20
    LDY #$40                     ; $E414: A0 40

Loc_B00_E416:
    LDA #$00                     ; $E416: A9 00
    JSR WritePpuDataAndReturn            ; $E418: 20 26 C0
    DEY                          ; $E41B: 88
    BNE Loc_B00_E416             ; $E41C: D0 F8
    JSR Func_B00_E5C7            ; $E41E: 20 C7 E5
    JSR Func_B00_E5B3            ; $E421: 20 B3 E5
    LDA #$23                     ; $E424: A9 23
    STA a:PPUADDR                  ; $E426: 8D 06 20
    LDX #$80                     ; $E429: A2 80
    STX a:PPUADDR                  ; $E42B: 8E 06 20
    LDX #$20                     ; $E42E: A2 20

Loc_B00_E430:
    LDA #$68                     ; $E430: A9 68
    JSR WritePpuDataAndReturn            ; $E432: 20 26 C0
    DEX                          ; $E435: CA
    BNE Loc_B00_E430             ; $E436: D0 F8
    LDX #$20                     ; $E438: A2 20

Loc_B00_E43A:
    LDA #$78                     ; $E43A: A9 78
    JSR WritePpuDataAndReturn            ; $E43C: 20 26 C0
    DEX                          ; $E43F: CA
    BNE Loc_B00_E43A             ; $E440: D0 F8
    LDA #$86                     ; $E442: A9 86
    STA $00                      ; $E444: 85 00
    LDA #$E4                     ; $E446: A9 E4
    STA $01                      ; $E448: 85 01
    JSR Func_B00_EC28            ; $E44A: 20 28 EC
    LDA $E0                      ; $E44D: A5 E0
    BEQ Loc_B00_E45C             ; $E44F: F0 0B
    LDA #$CD                     ; $E451: A9 CD
    STA $00                      ; $E453: 85 00
    LDA #$E4                     ; $E455: A9 E4
    STA $01                      ; $E457: 85 01
    JSR Func_B00_EC28            ; $E459: 20 28 EC

Loc_B00_E45C:
    JSR Func_B00_C262            ; $E45C: 20 62 C2
    BEQ Loc_B00_E46F             ; $E45F: F0 0E
    LDA #$DA                     ; $E461: A9 DA
    STA $00                      ; $E463: 85 00
    LDA #$E4                     ; $E465: A9 E4
    STA $01                      ; $E467: 85 01
    JSR Func_B00_EC28            ; $E469: 20 28 EC
    JMP Loc_B00_E47A             ; $E46C: 4C 7A E4

Loc_B00_E46F:
    LDA #$1E                     ; $E46F: A9 1E
    STA $00                      ; $E471: 85 00
    LDA #$E5                     ; $E473: A9 E5
    STA $01                      ; $E475: 85 01
    JSR Func_B00_EC28            ; $E477: 20 28 EC

Loc_B00_E47A:
    JSR Func_B00_C269            ; $E47A: 20 69 C2
    JSR Func_B00_D545            ; $E47D: 20 45 D5
    JSR Func_B00_D1E0            ; $E480: 20 E0 D1
    JMP Func_B00_EF76            ; $E483: 4C 76 EF
    .incbin "assets/stage-screen-packets.bin", $0000, $00BE
Func_B00_E544:
    LDX #$0E                     ; $E544: A2 0E
    LDY #$05                     ; $E546: A0 05
    LDA $22                      ; $E548: A5 22
    STA $B6                      ; $E54A: 85 B6
    LDA #$00                     ; $E54C: A9 00
    STA $B7                      ; $E54E: 85 B7
    JSR Func_B00_C729            ; $E550: 20 29 C7
    LDX #$12                     ; $E553: A2 12
    LDY #$05                     ; $E555: A0 05
    LDA $21                      ; $E557: A5 21
    STA $B6                      ; $E559: 85 B6
    JSR Func_B00_E5AB            ; $E55B: 20 AB E5
    LDX #$19                     ; $E55E: A2 19
    LDY #$05                     ; $E560: A0 05
    LDA $20                      ; $E562: A5 20
    STA $B6                      ; $E564: 85 B6
    JSR Func_B00_E5AB            ; $E566: 20 AB E5
    LDA $8F                      ; $E569: A5 8F
    BEQ Loc_B00_E578             ; $E56B: F0 0B
    LDX #$0E                     ; $E56D: A2 0E
    LDY #$0F                     ; $E56F: A0 0F
    LDA $21                      ; $E571: A5 21
    STA $B6                      ; $E573: 85 B6
    JSR Func_B00_E5AB            ; $E575: 20 AB E5

Loc_B00_E578:
    RTS                          ; $E578: 60

Func_B00_E579:
    LDX #$04                     ; $E579: A2 04
    LDY #$03                     ; $E57B: A0 03
    LDA $B8                      ; $E57D: A5 B8
    STA $B6                      ; $E57F: 85 B6
    LDA $B9                      ; $E581: A5 B9
    STA $B7                      ; $E583: 85 B7
    JSR Func_B00_C70D            ; $E585: 20 0D C7
    LDX #$0E                     ; $E588: A2 0E
    LDY #$03                     ; $E58A: A0 03
    LDA $BA                      ; $E58C: A5 BA
    STA $B6                      ; $E58E: 85 B6
    LDA $BB                      ; $E590: A5 BB
    STA $B7                      ; $E592: 85 B7
    JSR Func_B00_C70D            ; $E594: 20 0D C7
    LDA $E0                      ; $E597: A5 E0
    BEQ Loc_B00_E5AA             ; $E599: F0 0F
    LDX #$17                     ; $E59B: A2 17
    LDY #$03                     ; $E59D: A0 03
    LDA $BC                      ; $E59F: A5 BC
    STA $B6                      ; $E5A1: 85 B6
    LDA $BD                      ; $E5A3: A5 BD
    STA $B7                      ; $E5A5: 85 B7
    JSR Func_B00_C70D            ; $E5A7: 20 0D C7

Loc_B00_E5AA:
    RTS                          ; $E5AA: 60

Func_B00_E5AB:
    LDA #$00                     ; $E5AB: A9 00
    STA $B7                      ; $E5AD: 85 B7
    JSR Func_B00_C71B            ; $E5AF: 20 1B C7
    RTS                          ; $E5B2: 60

Func_B00_E5B3:
    LDX #$00                     ; $E5B3: A2 00

Loc_B00_E5B5:
    LDA a:$0600,X                ; $E5B5: BD 00 06
    CMP #$0A                     ; $E5B8: C9 0A
    BCC Loc_B00_E5C1             ; $E5BA: 90 05
    LDA #$00                     ; $E5BC: A9 00
    STA a:$0600,X                ; $E5BE: 9D 00 06

Loc_B00_E5C1:
    INX                          ; $E5C1: E8
    CPX #$D0                     ; $E5C2: E0 D0
    BNE Loc_B00_E5B5             ; $E5C4: D0 EF
    RTS                          ; $E5C6: 60

Func_B00_E5C7:
    LDA #$40                     ; $E5C7: A9 40
    STA $10                      ; $E5C9: 85 10
    LDA #$06                     ; $E5CB: A9 06
    STA $11                      ; $E5CD: 85 11
    LDA #$C8                     ; $E5CF: A9 C8
    STA $16                      ; $E5D1: 85 16
    LDA #$23                     ; $E5D3: A9 23
    STA $17                      ; $E5D5: 85 17
    LDA #$40                     ; $E5D7: A9 40
    STA $02                      ; $E5D9: 85 02
    LDA #$07                     ; $E5DB: A9 07
    STA $03                      ; $E5DD: 85 03
    LDA #$90                     ; $E5DF: A9 90
    STA $04                      ; $E5E1: 85 04
    LDA #$07                     ; $E5E3: A9 07
    STA $05                      ; $E5E5: 85 05
    LDA #$E0                     ; $E5E7: A9 E0
    STA $06                      ; $E5E9: 85 06
    LDA #$07                     ; $E5EB: A9 07
    STA $07                      ; $E5ED: 85 07
    LDA #$C6                     ; $E5EF: A9 C6
    STA $08                      ; $E5F1: 85 08
    LDA #$00                     ; $E5F3: A9 00
    STA $09                      ; $E5F5: 85 09
    LDA #$00                     ; $E5F7: A9 00
    STA $2B                      ; $E5F9: 85 2B
    STA $2C                      ; $E5FB: 85 2C
    STA $2D                      ; $E5FD: 85 2D
    STA $2E                      ; $E5FF: 85 2E
    LDX #$0C                     ; $E601: A2 0C
    LDA #$00                     ; $E603: A9 00

Loc_B00_E605:
    STA $90,X                    ; $E605: 95 90
    DEX                          ; $E607: CA
    BPL Loc_B00_E605             ; $E608: 10 FB
    LDA #$04                     ; $E60A: A9 04
    STA $42                      ; $E60C: 85 42
    LDA #$06                     ; $E60E: A9 06
    STA $43                      ; $E610: 85 43

Loc_B00_E612:
    LDA #$00                     ; $E612: A9 00
    STA $40                      ; $E614: 85 40
    LDA #$08                     ; $E616: A9 08
    STA $41                      ; $E618: 85 41

Loc_B00_E61A:
    JSR Func_B00_E658            ; $E61A: 20 58 E6
    INC $10                      ; $E61D: E6 10
    INC $10                      ; $E61F: E6 10
    LDA $40                      ; $E621: A5 40
    CLC                          ; $E623: 18
    ADC #$04                     ; $E624: 69 04
    STA $40                      ; $E626: 85 40
    DEC $41                      ; $E628: C6 41
    BNE Loc_B00_E61A             ; $E62A: D0 EE
    LDA $10                      ; $E62C: A5 10
    CLC                          ; $E62E: 18
    ADC #$10                     ; $E62F: 69 10
    STA $10                      ; $E631: 85 10
    LDA $42                      ; $E633: A5 42
    CLC                          ; $E635: 18
    ADC #$04                     ; $E636: 69 04
    STA $42                      ; $E638: 85 42
    DEC $43                      ; $E63A: C6 43
    BNE Loc_B00_E612             ; $E63C: D0 D4
    LDA $2B                      ; $E63E: A5 2B
    BEQ Loc_B00_E653             ; $E640: F0 11
    LDA $2C                      ; $E642: A5 2C
    BEQ Loc_B00_E653             ; $E644: F0 0D
    LDA $2D                      ; $E646: A5 2D
    BEQ Loc_B00_E653             ; $E648: F0 09
    LDA $2E                      ; $E64A: A5 2E
    BEQ Loc_B00_E653             ; $E64C: F0 05
    LDA #$00                     ; $E64E: A9 00
    STA $0F                      ; $E650: 85 0F
    RTS                          ; $E652: 60

Loc_B00_E653:
    LDA #$01                     ; $E653: A9 01
    STA $0F                      ; $E655: 85 0F
    RTS                          ; $E657: 60

Func_B00_E658:
    LDA #$00                     ; $E658: A9 00
    STA $44                      ; $E65A: 85 44
    LDY #$00                     ; $E65C: A0 00
    LDA ($10),Y                  ; $E65E: B1 10
    JSR Func_B00_E6C6            ; $E660: 20 C6 E6
    LDY #$00                     ; $E663: A0 00
    STA ($10),Y                  ; $E665: 91 10
    TXA                          ; $E667: 8A
    AND #$03                     ; $E668: 29 03
    ORA $44                      ; $E66A: 05 44
    STA $44                      ; $E66C: 85 44
    INC $40                      ; $E66E: E6 40
    INC $40                      ; $E670: E6 40
    LDY #$01                     ; $E672: A0 01
    LDA ($10),Y                  ; $E674: B1 10
    JSR Func_B00_E6C6            ; $E676: 20 C6 E6
    LDY #$01                     ; $E679: A0 01
    STA ($10),Y                  ; $E67B: 91 10
    TXA                          ; $E67D: 8A
    AND #$0C                     ; $E67E: 29 0C
    ORA $44                      ; $E680: 05 44
    STA $44                      ; $E682: 85 44
    INC $42                      ; $E684: E6 42
    INC $42                      ; $E686: E6 42
    LDY #$11                     ; $E688: A0 11
    LDA ($10),Y                  ; $E68A: B1 10
    JSR Func_B00_E6C6            ; $E68C: 20 C6 E6
    LDY #$11                     ; $E68F: A0 11
    STA ($10),Y                  ; $E691: 91 10
    TXA                          ; $E693: 8A
    AND #$C0                     ; $E694: 29 C0
    ORA $44                      ; $E696: 05 44
    STA $44                      ; $E698: 85 44
    DEC $40                      ; $E69A: C6 40
    DEC $40                      ; $E69C: C6 40
    LDY #$10                     ; $E69E: A0 10
    LDA ($10),Y                  ; $E6A0: B1 10
    JSR Func_B00_E6C6            ; $E6A2: 20 C6 E6
    LDY #$10                     ; $E6A5: A0 10
    STA ($10),Y                  ; $E6A7: 91 10
    TXA                          ; $E6A9: 8A
    AND #$30                     ; $E6AA: 29 30
    ORA $44                      ; $E6AC: 05 44
    STA $44                      ; $E6AE: 85 44
    DEC $42                      ; $E6B0: C6 42
    DEC $42                      ; $E6B2: C6 42
    LDA $17                      ; $E6B4: A5 17
    STA a:PPUADDR                  ; $E6B6: 8D 06 20
    LDA $16                      ; $E6B9: A5 16
    STA a:PPUADDR                  ; $E6BB: 8D 06 20
    LDA $44                      ; $E6BE: A5 44
    JSR WritePpuDataAndReturn            ; $E6C0: 20 26 C0
    INC $16                      ; $E6C3: E6 16
    RTS                          ; $E6C5: 60

Func_B00_E6C6:
    AND #$0F                     ; $E6C6: 29 0F
    STA $4E                      ; $E6C8: 85 4E
    ASL A                        ; $E6CA: 0A
    ASL A                        ; $E6CB: 0A
    ASL A                        ; $E6CC: 0A
    CLC                          ; $E6CD: 18
    ADC #$F5                     ; $E6CE: 69 F5
    STA $12                      ; $E6D0: 85 12
    STA $18                      ; $E6D2: 85 18
    LDA #$E8                     ; $E6D4: A9 E8
    ADC #$00                     ; $E6D6: 69 00
    STA $13                      ; $E6D8: 85 13
    STA $19                      ; $E6DA: 85 19
    LDA $4E                      ; $E6DC: A5 4E
    CMP #$04                     ; $E6DE: C9 04
    BCC Loc_B00_E6EA             ; $E6E0: 90 08
    LDA #$F5                     ; $E6E2: A9 F5
    STA $12                      ; $E6E4: 85 12
    LDA #$E8                     ; $E6E6: A9 E8
    STA $13                      ; $E6E8: 85 13

Loc_B00_E6EA:
    LDX $40                      ; $E6EA: A6 40
    LDY $42                      ; $E6EC: A4 42
    JSR Func_B00_E945            ; $E6EE: 20 45 E9
    LDY #$00                     ; $E6F1: A0 00
    LDA ($12),Y                  ; $E6F3: B1 12
    JSR WritePpuDataAndReturn            ; $E6F5: 20 26 C0
    INY                          ; $E6F8: C8
    LDA ($12),Y                  ; $E6F9: B1 12
    JSR WritePpuDataAndReturn            ; $E6FB: 20 26 C0
    LDX $40                      ; $E6FE: A6 40
    LDY $42                      ; $E700: A4 42
    INY                          ; $E702: C8
    JSR Func_B00_E945            ; $E703: 20 45 E9
    LDY #$02                     ; $E706: A0 02
    LDA ($12),Y                  ; $E708: B1 12
    JSR WritePpuDataAndReturn            ; $E70A: 20 26 C0
    INY                          ; $E70D: C8
    LDA ($12),Y                  ; $E70E: B1 12
    JSR WritePpuDataAndReturn            ; $E710: 20 26 C0
    INY                          ; $E713: C8
    LDA ($12),Y                  ; $E714: B1 12
    STA $4F                      ; $E716: 85 4F
    JSR Func_B00_E72A            ; $E718: 20 2A E7
    CPX #$00                     ; $E71B: E0 00
    BEQ Loc_B00_E725             ; $E71D: F0 06
    LDA $9D                      ; $E71F: A5 9D
    CMP $4E                      ; $E721: C5 4E
    BNE Func_B00_E6C6            ; $E723: D0 A1

Loc_B00_E725:
    LDX $4F                      ; $E725: A6 4F
    LDA $4E                      ; $E727: A5 4E
    RTS                          ; $E729: 60

Func_B00_E72A:
    LDA $4E                      ; $E72A: A5 4E
    CMP #$05                     ; $E72C: C9 05
    BNE Loc_B00_E733             ; $E72E: D0 03
    JMP Loc_B00_E796             ; $E730: 4C 96 E7

Loc_B00_E733:
    CMP #$06                     ; $E733: C9 06
    BNE Loc_B00_E73A             ; $E735: D0 03
    JMP Loc_B00_E796             ; $E737: 4C 96 E7

Loc_B00_E73A:
    CMP #$07                     ; $E73A: C9 07
    BNE Loc_B00_E741             ; $E73C: D0 03
    JMP Loc_B00_E7BB             ; $E73E: 4C BB E7

Loc_B00_E741:
    CMP #$08                     ; $E741: C9 08
    BNE Loc_B00_E748             ; $E743: D0 03
    JMP Loc_B00_E752             ; $E745: 4C 52 E7

Loc_B00_E748:
    CMP #$09                     ; $E748: C9 09
    BNE Loc_B00_E74F             ; $E74A: D0 03
    JMP Func_B00_E871            ; $E74C: 4C 71 E8

Loc_B00_E74F:
    LDX #$00                     ; $E74F: A2 00
    RTS                          ; $E751: 60

Loc_B00_E752:
    LDA $2B                      ; $E752: A5 2B
    CMP #$03                     ; $E754: C9 03
    BNE Loc_B00_E75B             ; $E756: D0 03
    JMP Func_B00_E7E0            ; $E758: 4C E0 E7

Loc_B00_E75B:
    JSR Func_B00_E7EB            ; $E75B: 20 EB E7
    CMP #$02                     ; $E75E: C9 02
    BNE Loc_B00_E765             ; $E760: D0 03
    JMP Func_B00_E7E0            ; $E762: 4C E0 E7

Loc_B00_E765:
    INC $2B                      ; $E765: E6 2B
    LDA $02                      ; $E767: A5 02
    STA $0A                      ; $E769: 85 0A
    LDA $03                      ; $E76B: A5 03
    STA $0B                      ; $E76D: 85 0B
    JSR Func_B00_E7F5            ; $E76F: 20 F5 E7
    LDA $0A                      ; $E772: A5 0A
    STA $02                      ; $E774: 85 02
    LDA $0B                      ; $E776: A5 0B
    STA $03                      ; $E778: 85 03
    LDY #$00                     ; $E77A: A0 00
    LDA $42                      ; $E77C: A5 42
    ASL A                        ; $E77E: 0A
    ASL A                        ; $E77F: 0A
    ASL A                        ; $E780: 0A
    STA ($08),Y                  ; $E781: 91 08
    LDY #$01                     ; $E783: A0 01
    LDA $40                      ; $E785: A5 40
    ASL A                        ; $E787: 0A
    ASL A                        ; $E788: 0A
    ASL A                        ; $E789: 0A
    STA ($08),Y                  ; $E78A: 91 08
    LDA $08                      ; $E78C: A5 08
    CLC                          ; $E78E: 18
    ADC #$02                     ; $E78F: 69 02
    STA $08                      ; $E791: 85 08
    JMP Func_B00_E7E3            ; $E793: 4C E3 E7

Loc_B00_E796:
    LDA $2C                      ; $E796: A5 2C
    CMP #$05                     ; $E798: C9 05
    BEQ Func_B00_E7E0            ; $E79A: F0 44
    JSR Func_B00_E7EB            ; $E79C: 20 EB E7
    CMP #$02                     ; $E79F: C9 02
    BEQ Func_B00_E7E0            ; $E7A1: F0 3D
    INC $2C                      ; $E7A3: E6 2C
    LDA $04                      ; $E7A5: A5 04
    STA $0A                      ; $E7A7: 85 0A
    LDA $05                      ; $E7A9: A5 05
    STA $0B                      ; $E7AB: 85 0B
    JSR Func_B00_E7F5            ; $E7AD: 20 F5 E7
    LDA $0A                      ; $E7B0: A5 0A
    STA $04                      ; $E7B2: 85 04
    LDA $0B                      ; $E7B4: A5 0B
    STA $05                      ; $E7B6: 85 05
    JMP Func_B00_E7E3            ; $E7B8: 4C E3 E7

Loc_B00_E7BB:
    LDA $2D                      ; $E7BB: A5 2D
    CMP #$02                     ; $E7BD: C9 02
    BEQ Func_B00_E7E0            ; $E7BF: F0 1F
    JSR Func_B00_E7EB            ; $E7C1: 20 EB E7
    CMP #$02                     ; $E7C4: C9 02
    BEQ Func_B00_E7E0            ; $E7C6: F0 18
    INC $2D                      ; $E7C8: E6 2D
    LDA $06                      ; $E7CA: A5 06
    STA $0A                      ; $E7CC: 85 0A
    LDA $07                      ; $E7CE: A5 07
    STA $0B                      ; $E7D0: 85 0B
    JSR Func_B00_E7F5            ; $E7D2: 20 F5 E7
    LDA $0A                      ; $E7D5: A5 0A
    STA $06                      ; $E7D7: 85 06
    LDA $0B                      ; $E7D9: A5 0B
    STA $07                      ; $E7DB: 85 07
    JMP Func_B00_E7E3            ; $E7DD: 4C E3 E7

Func_B00_E7E0:
    LDX #$01                     ; $E7E0: A2 01
    RTS                          ; $E7E2: 60

Func_B00_E7E3:
    JSR Func_B00_E7EB            ; $E7E3: 20 EB E7
    INC $90,X                    ; $E7E6: F6 90
    LDX #$00                     ; $E7E8: A2 00
    RTS                          ; $E7EA: 60

Func_B00_E7EB:
    LDA $42                      ; $E7EB: A5 42
    SEC                          ; $E7ED: 38
    SBC #$04                     ; $E7EE: E9 04
    LSR A                        ; $E7F0: 4A
    TAX                          ; $E7F1: AA
    LDA $90,X                    ; $E7F2: B5 90
    RTS                          ; $E7F4: 60

Func_B00_E7F5:
    JSR Func_B00_E8CF            ; $E7F5: 20 CF E8
    LDY #$00                     ; $E7F8: A0 00
    STA ($0A),Y                  ; $E7FA: 91 0A
    LDY #$03                     ; $E7FC: A0 03
    TXA                          ; $E7FE: 8A
    STA ($0A),Y                  ; $E7FF: 91 0A
    INC $40                      ; $E801: E6 40
    JSR Func_B00_E8CF            ; $E803: 20 CF E8
    LDY #$04                     ; $E806: A0 04
    STA ($0A),Y                  ; $E808: 91 0A
    LDY #$07                     ; $E80A: A0 07
    TXA                          ; $E80C: 8A
    STA ($0A),Y                  ; $E80D: 91 0A
    INC $42                      ; $E80F: E6 42
    JSR Func_B00_E8CF            ; $E811: 20 CF E8
    LDY #$08                     ; $E814: A0 08
    STA ($0A),Y                  ; $E816: 91 0A
    LDY #$0B                     ; $E818: A0 0B
    TXA                          ; $E81A: 8A
    STA ($0A),Y                  ; $E81B: 91 0A
    DEC $40                      ; $E81D: C6 40
    JSR Func_B00_E8CF            ; $E81F: 20 CF E8
    LDY #$0C                     ; $E822: A0 0C
    STA ($0A),Y                  ; $E824: 91 0A
    LDY #$0F                     ; $E826: A0 0F
    TXA                          ; $E828: 8A
    STA ($0A),Y                  ; $E829: 91 0A
    DEC $42                      ; $E82B: C6 42
    LDY #$00                     ; $E82D: A0 00
    LDA ($18),Y                  ; $E82F: B1 18
    LDY #$01                     ; $E831: A0 01
    STA ($0A),Y                  ; $E833: 91 0A
    LDY #$01                     ; $E835: A0 01
    LDA ($18),Y                  ; $E837: B1 18
    LDY #$05                     ; $E839: A0 05
    STA ($0A),Y                  ; $E83B: 91 0A
    LDY #$03                     ; $E83D: A0 03
    LDA ($18),Y                  ; $E83F: B1 18
    LDY #$09                     ; $E841: A0 09
    STA ($0A),Y                  ; $E843: 91 0A
    LDY #$02                     ; $E845: A0 02
    LDA ($18),Y                  ; $E847: B1 18
    LDY #$0D                     ; $E849: A0 0D
    STA ($0A),Y                  ; $E84B: 91 0A
    LDY #$04                     ; $E84D: A0 04
    LDA ($18),Y                  ; $E84F: B1 18
    AND #$03                     ; $E851: 29 03
    LDY #$02                     ; $E853: A0 02
    STA ($0A),Y                  ; $E855: 91 0A
    LDY #$06                     ; $E857: A0 06
    STA ($0A),Y                  ; $E859: 91 0A
    LDY #$0A                     ; $E85B: A0 0A
    STA ($0A),Y                  ; $E85D: 91 0A
    LDY #$0E                     ; $E85F: A0 0E
    STA ($0A),Y                  ; $E861: 91 0A
    LDA $0A                      ; $E863: A5 0A
    CLC                          ; $E865: 18
    ADC #$10                     ; $E866: 69 10
    STA $0A                      ; $E868: 85 0A
    LDA $0B                      ; $E86A: A5 0B
    ADC #$00                     ; $E86C: 69 00
    STA $0B                      ; $E86E: 85 0B
    RTS                          ; $E870: 60

Func_B00_E871:
    LDA $2E                      ; $E871: A5 2E
    BEQ Loc_B00_E878             ; $E873: F0 03
    JMP Func_B00_E7E0            ; $E875: 4C E0 E7

Loc_B00_E878:
    JSR Func_B00_E7EB            ; $E878: 20 EB E7
    CMP #$02                     ; $E87B: C9 02
    BNE Loc_B00_E882             ; $E87D: D0 03
    JMP Func_B00_E7E0            ; $E87F: 4C E0 E7

Loc_B00_E882:
    INC $2E                      ; $E882: E6 2E
    JSR Func_B00_E8CF            ; $E884: 20 CF E8
    STA a:$0720                  ; $E887: 8D 20 07
    STX a:$0723                  ; $E88A: 8E 23 07
    INC $40                      ; $E88D: E6 40
    JSR Func_B00_E8CF            ; $E88F: 20 CF E8
    STA a:$0724                  ; $E892: 8D 24 07
    STX a:$0727                  ; $E895: 8E 27 07
    INC $42                      ; $E898: E6 42
    JSR Func_B00_E8CF            ; $E89A: 20 CF E8
    STA a:$0728                  ; $E89D: 8D 28 07
    STX a:$072B                  ; $E8A0: 8E 2B 07
    DEC $40                      ; $E8A3: C6 40
    JSR Func_B00_E8CF            ; $E8A5: 20 CF E8
    STA a:$072C                  ; $E8A8: 8D 2C 07
    STX a:$072F                  ; $E8AB: 8E 2F 07
    DEC $42                      ; $E8AE: C6 42
    LDA #$60                     ; $E8B0: A9 60
    JSR Func_B00_DFE8            ; $E8B2: 20 E8 DF
    LDA $8E                      ; $E8B5: A5 8E
    BEQ Loc_B00_E8BE             ; $E8B7: F0 05
    LDA #$86                     ; $E8B9: A9 86
    JSR Func_B00_DFE8            ; $E8BB: 20 E8 DF

Loc_B00_E8BE:
    LDA #$01                     ; $E8BE: A9 01
    STA a:$0722                  ; $E8C0: 8D 22 07
    STA a:$0726                  ; $E8C3: 8D 26 07
    STA a:$072A                  ; $E8C6: 8D 2A 07
    STA a:$072E                  ; $E8C9: 8D 2E 07
    JMP Func_B00_E7E3            ; $E8CC: 4C E3 E7

Func_B00_E8CF:
    LDA $40                      ; $E8CF: A5 40
    ASL A                        ; $E8D1: 0A
    ASL A                        ; $E8D2: 0A
    ASL A                        ; $E8D3: 0A
    TAX                          ; $E8D4: AA
    LDA $42                      ; $E8D5: A5 42
    ASL A                        ; $E8D7: 0A
    ASL A                        ; $E8D8: 0A
    ASL A                        ; $E8D9: 0A
    TAY                          ; $E8DA: A8
    RTS                          ; $E8DB: 60

Func_B00_E8DC:
    LDA $28                      ; $E8DC: A5 28
    LSR A                        ; $E8DE: 4A
    LSR A                        ; $E8DF: 4A
    LSR A                        ; $E8E0: 4A
    LSR A                        ; $E8E1: 4A
    STA $28                      ; $E8E2: 85 28
    LDA $29                      ; $E8E4: A5 29
    LSR A                        ; $E8E6: 4A
    LSR A                        ; $E8E7: 4A
    LSR A                        ; $E8E8: 4A
    LSR A                        ; $E8E9: 4A
    STA $29                      ; $E8EA: 85 29
    RTS                          ; $E8EC: 60
    .incbin "assets/design-empty-descriptor.bin", $0000, $0008
TerrainMetatileDescriptors:
    .incbin "assets/terrain-metatiles.bin", $0000, $0020
    .incbin "assets/marker-descriptors.bin", $0000, $0030
Func_B00_E945:
    JSR Func_B00_E953            ; $E945: 20 53 E9
    LDA $01                      ; $E948: A5 01
    STA a:PPUADDR                  ; $E94A: 8D 06 20
    LDA $00                      ; $E94D: A5 00
    STA a:PPUADDR                  ; $E94F: 8D 06 20
    RTS                          ; $E952: 60

Func_B00_E953:
    STY $00                      ; $E953: 84 00
    LDA #$00                     ; $E955: A9 00
    ASL $00                      ; $E957: 06 00
    ROL A                        ; $E959: 2A
    ASL $00                      ; $E95A: 06 00
    ROL A                        ; $E95C: 2A
    ASL $00                      ; $E95D: 06 00
    ROL A                        ; $E95F: 2A
    ASL $00                      ; $E960: 06 00
    ROL A                        ; $E962: 2A
    ASL $00                      ; $E963: 06 00
    ROL A                        ; $E965: 2A
    STA $01                      ; $E966: 85 01
    TXA                          ; $E968: 8A
    CLC                          ; $E969: 18
    ADC $00                      ; $E96A: 65 00
    STA $00                      ; $E96C: 85 00
    LDA $01                      ; $E96E: A5 01
    ADC #$20                     ; $E970: 69 20
    STA $01                      ; $E972: 85 01
    RTS                          ; $E974: 60

Func_B00_E975:
    LDX $20                      ; $E975: A6 20
    DEX                          ; $E977: CA
    BNE Func_B00_E984            ; $E978: D0 0A

Loc_B00_E97A:
    LDA a:$0500,X                ; $E97A: BD 00 05
    STA a:$0600,X                ; $E97D: 9D 00 06
    INX                          ; $E980: E8
    BNE Loc_B00_E97A             ; $E981: D0 F7
    RTS                          ; $E983: 60

; Level record reader: $20 selects one sequential 16x11 record from PRG $F600. Header positions at offsets 1..11 overlay marker codes on the RLE terrain.
Func_B00_E984:
    JSR Func_B00_EBB9            ; $E984: 20 B9 EB
    LDX #$00                     ; $E987: A2 00
    LDY #$B0                     ; $E989: A0 B0
    STY $05                      ; $E98B: 84 05
    LDY #$0D                     ; $E98D: A0 0D
    STY $04                      ; $E98F: 84 04

Loc_B00_E991:
    LDY $04                      ; $E991: A4 04
    LDA ($00),Y                  ; $E993: B1 00
    STA $08                      ; $E995: 85 08
    INC $04                      ; $E997: E6 04

Loc_B00_E999:
    LDA #$00                     ; $E999: A9 00
    STA $07                      ; $E99B: 85 07
    STA $06                      ; $E99D: 85 06
    LSR $08                      ; $E99F: 46 08
    ROR $06                      ; $E9A1: 66 06
    LSR $08                      ; $E9A3: 46 08
    ROL $06                      ; $E9A5: 26 06
    ROL $06                      ; $E9A7: 26 06
    LSR $08                      ; $E9A9: 46 08
    ROR $07                      ; $E9AB: 66 07
    LSR $08                      ; $E9AD: 46 08
    ROL $07                      ; $E9AF: 26 07
    ROL $07                      ; $E9B1: 26 07
    INC $07                      ; $E9B3: E6 07

Loc_B00_E9B5:
    DEC $05                      ; $E9B5: C6 05
    LDY $05                      ; $E9B7: A4 05
    LDA $06                      ; $E9B9: A5 06
    STA a:$0650,Y                ; $E9BB: 99 50 06
    TYA                          ; $E9BE: 98
    BEQ Loc_B00_E9CD             ; $E9BF: F0 0C
    DEC $07                      ; $E9C1: C6 07
    BNE Loc_B00_E9B5             ; $E9C3: D0 F0
    INX                          ; $E9C5: E8
    TXA                          ; $E9C6: 8A
    AND #$01                     ; $E9C7: 29 01
    BEQ Loc_B00_E991             ; $E9C9: F0 C6
    BNE Loc_B00_E999             ; $E9CB: D0 CC

Loc_B00_E9CD:
    LDY #$01                     ; $E9CD: A0 01
    STY $04                      ; $E9CF: 84 04
    LDA #$00                     ; $E9D1: A9 00
    STA $05                      ; $E9D3: 85 05
    LDA #$09                     ; $E9D5: A9 09
    STA $08                      ; $E9D7: 85 08
    LDX #$01                     ; $E9D9: A2 01
    JSR Func_B00_E9F8            ; $E9DB: 20 F8 E9
    DEC $08                      ; $E9DE: C6 08
    LDX #$03                     ; $E9E0: A2 03
    JSR Func_B00_E9F8            ; $E9E2: 20 F8 E9
    DEC $08                      ; $E9E5: C6 08
    LDX #$02                     ; $E9E7: A2 02
    JSR Func_B00_E9F8            ; $E9E9: 20 F8 E9
    DEC $08                      ; $E9EC: C6 08
    DEC $08                      ; $E9EE: C6 08
    LDY #$0C                     ; $E9F0: A0 0C
    LDA ($00),Y                  ; $E9F2: B1 00
    STA $05                      ; $E9F4: 85 05
    LDX #$05                     ; $E9F6: A2 05

Func_B00_E9F8:
    LDY $04                      ; $E9F8: A4 04
    LDA ($00),Y                  ; $E9FA: B1 00
    TAY                          ; $E9FC: A8
    INY                          ; $E9FD: C8
    BNE Loc_B00_EA06             ; $E9FE: D0 06

Loc_B00_EA00:
    INC $04                      ; $EA00: E6 04
    DEX                          ; $EA02: CA
    BNE Func_B00_E9F8            ; $EA03: D0 F3
    RTS                          ; $EA05: 60

Loc_B00_EA06:
    DEY                          ; $EA06: 88
    LDA $08                      ; $EA07: A5 08
    ROL $05                      ; $EA09: 26 05
    ADC #$00                     ; $EA0B: 69 00
    STA a:$0650,Y                ; $EA0D: 99 50 06
    JMP Loc_B00_EA00             ; $EA10: 4C 00 EA

Func_B00_EA13:
    LDX $20                      ; $EA13: A6 20
    DEX                          ; $EA15: CA
    BNE Loc_B00_EA22             ; $EA16: D0 0A

Loc_B00_EA18:
    LDA a:$0600,X                ; $EA18: BD 00 06
    STA a:$0500,X                ; $EA1B: 9D 00 05
    INX                          ; $EA1E: E8
    BNE Loc_B00_EA18             ; $EA1F: D0 F7
    RTS                          ; $EA21: 60

Loc_B00_EA22:
    LDY #$01                     ; $EA22: A0 01
    LDA #$09                     ; $EA24: A9 09
    LDX #$01                     ; $EA26: A2 01
    JSR Func_B00_EB92            ; $EA28: 20 92 EB
    LDA #$08                     ; $EA2B: A9 08
    LDX #$03                     ; $EA2D: A2 03
    JSR Func_B00_EB92            ; $EA2F: 20 92 EB
    LDA #$07                     ; $EA32: A9 07
    LDX #$02                     ; $EA34: A2 02
    JSR Func_B00_EB92            ; $EA36: 20 92 EB
    LDA #$B0                     ; $EA39: A9 B0
    STA $05                      ; $EA3B: 85 05
    LDA #$06                     ; $EA3D: A9 06
    STA $06                      ; $EA3F: 85 06
    LDA #$80                     ; $EA41: A9 80
    STA $07                      ; $EA43: 85 07
    LDA #$00                     ; $EA45: A9 00
    STA a:$040C                  ; $EA47: 8D 0C 04
    LDX #$05                     ; $EA4A: A2 05

Loc_B00_EA4C:
    LDA $06                      ; $EA4C: A5 06
    JSR Func_B00_EB8A            ; $EA4E: 20 8A EB
    BCS Loc_B00_EA66             ; $EA51: B0 13
    STA a:$0400,Y                ; $EA53: 99 00 04
    INY                          ; $EA56: C8
    LDA $07                      ; $EA57: A5 07
    ORA a:$040C                  ; $EA59: 0D 0C 04
    STA a:$040C                  ; $EA5C: 8D 0C 04
    LSR $07                      ; $EA5F: 46 07
    DEX                          ; $EA61: CA
    BNE Loc_B00_EA4C             ; $EA62: D0 E8
    BEQ Loc_B00_EA7F             ; $EA64: F0 19

Loc_B00_EA66:
    LDA #$B0                     ; $EA66: A9 B0
    STA $05                      ; $EA68: 85 05
    LDA #$00                     ; $EA6A: A9 00
    STA $07                      ; $EA6C: 85 07
    DEC $06                      ; $EA6E: C6 06
    LDA $06                      ; $EA70: A5 06
    CMP #$04                     ; $EA72: C9 04
    BNE Loc_B00_EA4C             ; $EA74: D0 D6

Loc_B00_EA76:
    LDA #$FF                     ; $EA76: A9 FF
    STA a:$0400,Y                ; $EA78: 99 00 04
    INY                          ; $EA7B: C8
    DEX                          ; $EA7C: CA
    BNE Loc_B00_EA76             ; $EA7D: D0 F7

Loc_B00_EA7F:
    INY                          ; $EA7F: C8
    LDA #$00                     ; $EA80: A9 00
    STA $06                      ; $EA82: 85 06
    STA $08                      ; $EA84: 85 08
    TAX                          ; $EA86: AA
    LDA #$B0                     ; $EA87: A9 B0
    STA $05                      ; $EA89: 85 05
    STY $04                      ; $EA8B: 84 04
    LDA #$00                     ; $EA8D: A9 00
    STA $07                      ; $EA8F: 85 07

Loc_B00_EA91:
    DEC $05                      ; $EA91: C6 05
    LDY $05                      ; $EA93: A4 05
    LDA a:$0650,Y                ; $EA95: B9 50 06
    TAY                          ; $EA98: A8
    CMP #$04                     ; $EA99: C9 04
    BCS Loc_B00_EAA5             ; $EA9B: B0 08
    CMP $06                      ; $EA9D: C5 06
    BEQ Loc_B00_EAA5             ; $EA9F: F0 04
    INC $05                      ; $EAA1: E6 05
    BNE Loc_B00_EAB3             ; $EAA3: D0 0E

Loc_B00_EAA5:
    INC $07                      ; $EAA5: E6 07
    LDA $07                      ; $EAA7: A5 07
    CMP #$04                     ; $EAA9: C9 04
    BEQ Loc_B00_EABD             ; $EAAB: F0 10
    LDY $05                      ; $EAAD: A4 05
    BEQ Loc_B00_EABD             ; $EAAF: F0 0C
    BNE Loc_B00_EA91             ; $EAB1: D0 DE

Loc_B00_EAB3:
    LDA $07                      ; $EAB3: A5 07
    BNE Loc_B00_EABD             ; $EAB5: D0 06
    STY $06                      ; $EAB7: 84 06
    BEQ Loc_B00_EA91             ; $EAB9: F0 D6
    INC $05                      ; $EABB: E6 05

Loc_B00_EABD:
    DEC $07                      ; $EABD: C6 07
    LSR $06                      ; $EABF: 46 06
    ROR $08                      ; $EAC1: 66 08
    LSR $06                      ; $EAC3: 46 06
    ROR $08                      ; $EAC5: 66 08
    LSR $07                      ; $EAC7: 46 07
    ROR $08                      ; $EAC9: 66 08
    LSR $07                      ; $EACB: 46 07
    ROR $08                      ; $EACD: 66 08
    LDA #$00                     ; $EACF: A9 00
    STA $07                      ; $EAD1: 85 07
    INX                          ; $EAD3: E8
    TXA                          ; $EAD4: 8A
    AND #$01                     ; $EAD5: 29 01
    BEQ Loc_B00_EADF             ; $EAD7: F0 06
    LDY $05                      ; $EAD9: A4 05
    BEQ Loc_B00_EABD             ; $EADB: F0 E0
    BNE Loc_B00_EA91             ; $EADD: D0 B2

Loc_B00_EADF:
    LDY $04                      ; $EADF: A4 04
    LDA $08                      ; $EAE1: A5 08
    STA a:$0400,Y                ; $EAE3: 99 00 04
    INC $04                      ; $EAE6: E6 04
    LDY $05                      ; $EAE8: A4 05
    BEQ Loc_B00_EAEE             ; $EAEA: F0 02
    BNE Loc_B00_EA91             ; $EAEC: D0 A3

Loc_B00_EAEE:
    LDA $04                      ; $EAEE: A5 04
    STA a:$0400                  ; $EAF0: 8D 00 04
    JSR Func_B00_EBB9            ; $EAF3: 20 B9 EB
    LDX #$00                     ; $EAF6: A2 00
    LDA a:$0400                  ; $EAF8: AD 00 04
    SEC                          ; $EAFB: 38
    SBC ($00,X)                  ; $EAFC: E1 00
    BEQ Loc_B00_EB79             ; $EAFE: F0 79
    BCS Loc_B00_EB4B             ; $EB00: B0 49
    STA $04                      ; $EB02: 85 04
    LDA #$00                     ; $EB04: A9 00
    SEC                          ; $EB06: 38
    SBC $04                      ; $EB07: E5 04
    STA $04                      ; $EB09: 85 04
    LDA #$F8                     ; $EB0B: A9 F8
    STA $02                      ; $EB0D: 85 02
    LDA #$FF                     ; $EB0F: A9 FF
    STA $03                      ; $EB11: 85 03
    INC $20                      ; $EB13: E6 20
    JSR Func_B00_EBB9            ; $EB15: 20 B9 EB
    DEC $20                      ; $EB18: C6 20
    LDA $00                      ; $EB1A: A5 00
    SEC                          ; $EB1C: 38
    SBC $04                      ; $EB1D: E5 04
    STA $00                      ; $EB1F: 85 00
    LDA $01                      ; $EB21: A5 01
    SBC #$00                     ; $EB23: E9 00
    STA $01                      ; $EB25: 85 01
    LDY $04                      ; $EB27: A4 04
    LDX #$00                     ; $EB29: A2 00
    LDA $00                      ; $EB2B: A5 00
    BNE Loc_B00_EB31             ; $EB2D: D0 02
    DEC $01                      ; $EB2F: C6 01

Loc_B00_EB31:
    DEC $00                      ; $EB31: C6 00

Loc_B00_EB33:
    INC $00                      ; $EB33: E6 00
    BNE Loc_B00_EB39             ; $EB35: D0 02
    INC $01                      ; $EB37: E6 01

Loc_B00_EB39:
    LDA ($00),Y                  ; $EB39: B1 00
    STA ($00,X)                  ; $EB3B: 81 00
    LDA $01                      ; $EB3D: A5 01
    CMP $03                      ; $EB3F: C5 03
    BNE Loc_B00_EB33             ; $EB41: D0 F0
    LDA $00                      ; $EB43: A5 00
    CMP $02                      ; $EB45: C5 02
    BNE Loc_B00_EB33             ; $EB47: D0 EA
    BEQ Loc_B00_EB79             ; $EB49: F0 2E

Loc_B00_EB4B:
    STA $04                      ; $EB4B: 85 04
    JSR Func_B00_EBB9            ; $EB4D: 20 B9 EB
    LDA #$F8                     ; $EB50: A9 F8
    SEC                          ; $EB52: 38
    SBC $04                      ; $EB53: E5 04
    STA $02                      ; $EB55: 85 02
    LDA #$FF                     ; $EB57: A9 FF
    SBC #$00                     ; $EB59: E9 00
    STA $03                      ; $EB5B: 85 03
    LDX #$00                     ; $EB5D: A2 00
    LDY $04                      ; $EB5F: A4 04

Loc_B00_EB61:
    LDA ($02,X)                  ; $EB61: A1 02
    STA ($02),Y                  ; $EB63: 91 02
    LDA $02                      ; $EB65: A5 02
    BNE Loc_B00_EB6B             ; $EB67: D0 02
    DEC $03                      ; $EB69: C6 03

Loc_B00_EB6B:
    DEC $02                      ; $EB6B: C6 02
    LDA $01                      ; $EB6D: A5 01
    CMP $03                      ; $EB6F: C5 03
    BNE Loc_B00_EB61             ; $EB71: D0 EE
    LDA $00                      ; $EB73: A5 00
    CMP $02                      ; $EB75: C5 02
    BNE Loc_B00_EB61             ; $EB77: D0 E8

Loc_B00_EB79:
    JSR Func_B00_EBB9            ; $EB79: 20 B9 EB
    LDY #$00                     ; $EB7C: A0 00

Loc_B00_EB7E:
    LDA a:$0400,Y                ; $EB7E: B9 00 04
    STA ($00),Y                  ; $EB81: 91 00
    INY                          ; $EB83: C8
    CPY a:$0400                  ; $EB84: CC 00 04
    BNE Loc_B00_EB7E             ; $EB87: D0 F5
    RTS                          ; $EB89: 60

Func_B00_EB8A:
    STY $04                      ; $EB8A: 84 04
    JSR Func_B00_EBA5            ; $EB8C: 20 A5 EB
    LDY $04                      ; $EB8F: A4 04
    RTS                          ; $EB91: 60

Func_B00_EB92:
    PHA                          ; $EB92: 48
    LDA #$B0                     ; $EB93: A9 B0
    STA $05                      ; $EB95: 85 05
    PLA                          ; $EB97: 68

Loc_B00_EB98:
    PHA                          ; $EB98: 48
    JSR Func_B00_EB8A            ; $EB99: 20 8A EB
    STA a:$0400,Y                ; $EB9C: 99 00 04
    INY                          ; $EB9F: C8
    PLA                          ; $EBA0: 68
    DEX                          ; $EBA1: CA
    BNE Loc_B00_EB98             ; $EBA2: D0 F4
    RTS                          ; $EBA4: 60

Func_B00_EBA5:
    LDY $05                      ; $EBA5: A4 05
    BNE Loc_B00_EBAD             ; $EBA7: D0 04
    LDA #$FF                     ; $EBA9: A9 FF
    SEC                          ; $EBAB: 38
    RTS                          ; $EBAC: 60

Loc_B00_EBAD:
    DEC $05                      ; $EBAD: C6 05
    LDY $05                      ; $EBAF: A4 05
    CMP a:$0650,Y                ; $EBB1: D9 50 06
    BNE Func_B00_EBA5            ; $EBB4: D0 EF
    TYA                          ; $EBB6: 98
    CLC                          ; $EBB7: 18
    RTS                          ; $EBB8: 60

; Stage-selection path caps the one-based stage index at $32 (50 records). Level record pool starts at CPU $F600/file $3610; each record is size-prefixed, 13-byte header plus packed 4-bit RLE.
Func_B00_EBB9:
    LDY #$00                     ; $EBB9: A0 00
    LDA #$00                     ; $EBBB: A9 00
    STA $00                      ; $EBBD: 85 00
    LDA #$F6                     ; $EBBF: A9 F6
    STA $01                      ; $EBC1: 85 01
    LDX $20                      ; $EBC3: A6 20

Loc_B00_EBC5:
    DEX                          ; $EBC5: CA
    BNE Loc_B00_EBC9             ; $EBC6: D0 01
    RTS                          ; $EBC8: 60

Loc_B00_EBC9:
    LDA ($00),Y                  ; $EBC9: B1 00
    CLC                          ; $EBCB: 18
    ADC $00                      ; $EBCC: 65 00
    STA $00                      ; $EBCE: 85 00
    BCC Loc_B00_EBD4             ; $EBD0: 90 02
    INC $01                      ; $EBD2: E6 01

Loc_B00_EBD4:
    JMP Loc_B00_EBC5             ; $EBD4: 4C C5 EB

Func_B00_EBD7:
    LDA a:$0200                  ; $EBD7: AD 00 02
    BNE Func_B00_EBD7            ; $EBDA: D0 FB
    LDY #$00                     ; $EBDC: A0 00

Loc_B00_EBDE:
    LDA ($00),Y                  ; $EBDE: B1 00
    BEQ Loc_B00_EBE5             ; $EBE0: F0 03
    INY                          ; $EBE2: C8
    BNE Loc_B00_EBDE             ; $EBE3: D0 F9

Loc_B00_EBE5:
    STY $0F                      ; $EBE5: 84 0F
    LDX PpuQueueComplete                      ; $EBE7: A6 27
    TYA                          ; $EBE9: 98
    ORA #$80                     ; $EBEA: 09 80
    JSR Func_B00_EC17            ; $EBEC: 20 17 EC
    LDA $03                      ; $EBEF: A5 03
    JSR Func_B00_EC17            ; $EBF1: 20 17 EC
    LDA $02                      ; $EBF4: A5 02
    JSR Func_B00_EC17            ; $EBF6: 20 17 EC
    LDY #$00                     ; $EBF9: A0 00

Loc_B00_EBFB:
    LDA ($00),Y                  ; $EBFB: B1 00
    JSR Func_B00_EC17            ; $EBFD: 20 17 EC
    INY                          ; $EC00: C8
    CPY $0F                      ; $EC01: C4 0F
    BNE Loc_B00_EBFB             ; $EC03: D0 F6
    STX PpuQueueComplete                      ; $EC05: 86 27
    RTS                          ; $EC07: 60

Func_B00_EC08:
    LDX PpuQueueComplete                      ; $EC08: A6 27
    LDA #$00                     ; $EC0A: A9 00
    JSR Func_B00_EC17            ; $EC0C: 20 17 EC
    STX PpuQueueComplete                      ; $EC0F: 86 27
    LDA #$01                     ; $EC11: A9 01
    STA a:$0200                  ; $EC13: 8D 00 02
    RTS                          ; $EC16: 60

Func_B00_EC17:
    STA a:$0200,X                ; $EC17: 9D 00 02
    INX                          ; $EC1A: E8
    CPX #$40                     ; $EC1B: E0 40
    BEQ Loc_B00_EC20             ; $EC1D: F0 01
    RTS                          ; $EC1F: 60

Loc_B00_EC20:
    LDA #$00                     ; $EC20: A9 00
    STA a:$0201                  ; $EC22: 8D 01 02
    LDX #$02                     ; $EC25: A2 02
    RTS                          ; $EC27: 60

Func_B00_EC28:
    LDY #$00                     ; $EC28: A0 00
    LDA ($00),Y                  ; $EC2A: B1 00
    STA $02                      ; $EC2C: 85 02
    INY                          ; $EC2E: C8
    LDA ($00),Y                  ; $EC2F: B1 00
    STA $03                      ; $EC31: 85 03
    INY                          ; $EC33: C8
    AND $02                      ; $EC34: 25 02
    CMP #$FF                     ; $EC36: C9 FF
    BEQ Loc_B00_EC5A             ; $EC38: F0 20
    LDA $03                      ; $EC3A: A5 03
    STA a:PPUADDR                  ; $EC3C: 8D 06 20
    LDA $02                      ; $EC3F: A5 02
    STA a:PPUADDR                  ; $EC41: 8D 06 20

Loc_B00_EC44:
    LDA ($00),Y                  ; $EC44: B1 00
    BEQ Loc_B00_EC4E             ; $EC46: F0 06
    JSR WritePpuDataAndReturn            ; $EC48: 20 26 C0
    INY                          ; $EC4B: C8
    BNE Loc_B00_EC44             ; $EC4C: D0 F6

Loc_B00_EC4E:
    TYA                          ; $EC4E: 98
    SEC                          ; $EC4F: 38
    ADC $00                      ; $EC50: 65 00
    STA $00                      ; $EC52: 85 00
    BCC Func_B00_EC28            ; $EC54: 90 D2
    INC $01                      ; $EC56: E6 01
    BNE Func_B00_EC28            ; $EC58: D0 CE

Loc_B00_EC5A:
    RTS                          ; $EC5A: 60

Func_B00_EC5B:
    LDA $03                      ; $EC5B: A5 03
    STA a:PPUADDR                  ; $EC5D: 8D 06 20
    LDA $02                      ; $EC60: A5 02
    STA a:PPUADDR                  ; $EC62: 8D 06 20
    LDY #$00                     ; $EC65: A0 00

Loc_B00_EC67:
    LDA ($00),Y                  ; $EC67: B1 00
    BEQ Loc_B00_EC72             ; $EC69: F0 07
    JSR WritePpuDataAndReturn            ; $EC6B: 20 26 C0
    INY                          ; $EC6E: C8
    JMP Loc_B00_EC67             ; $EC6F: 4C 67 EC

Loc_B00_EC72:
    RTS                          ; $EC72: 60

Func_B00_EC73:
    JSR Func_B00_EFAA            ; $EC73: 20 AA EF
    JSR Func_B00_EF4D            ; $EC76: 20 4D EF
    JSR Func_B00_EF6C            ; $EC79: 20 6C EF
    LDA #$3F                     ; $EC7C: A9 3F
    STA a:PPUADDR                  ; $EC7E: 8D 06 20
    LDX #$00                     ; $EC81: A2 00
    STX a:PPUADDR                  ; $EC83: 8E 06 20
    LDX #$00                     ; $EC86: A2 00

Loc_B00_EC88:
    LDA a:$C030,X                ; $EC88: BD 30 C0
    JSR WritePpuDataAndReturn            ; $EC8B: 20 26 C0
    INX                          ; $EC8E: E8
    CPX #$20                     ; $EC8F: E0 20
    BNE Loc_B00_EC88             ; $EC91: D0 F5
    LDA #$3F                     ; $EC93: A9 3F
    STA a:PPUADDR                  ; $EC95: 8D 06 20
    LDX #$06                     ; $EC98: A2 06
    STX a:PPUADDR                  ; $EC9A: 8E 06 20
    LDA #$2A                     ; $EC9D: A9 2A
    JSR WritePpuDataAndReturn            ; $EC9F: 20 26 C0
    LDA #$21                     ; $ECA2: A9 21
    JSR WritePpuDataAndReturn            ; $ECA4: 20 26 C0
    LDA #$3F                     ; $ECA7: A9 3F
    STA a:PPUADDR                  ; $ECA9: 8D 06 20
    LDX #$0D                     ; $ECAC: A2 0D
    STX a:PPUADDR                  ; $ECAE: 8E 06 20
    LDA #$26                     ; $ECB1: A9 26
    JSR WritePpuDataAndReturn            ; $ECB3: 20 26 C0
    LDA #$23                     ; $ECB6: A9 23
    STA a:PPUADDR                  ; $ECB8: 8D 06 20
    LDX #$C0                     ; $ECBB: A2 C0
    STX a:PPUADDR                  ; $ECBD: 8E 06 20
    LDX #$20                     ; $ECC0: A2 20

Loc_B00_ECC2:
    LDA #$55                     ; $ECC2: A9 55
    JSR WritePpuDataAndReturn            ; $ECC4: 20 26 C0
    DEX                          ; $ECC7: CA
    BNE Loc_B00_ECC2             ; $ECC8: D0 F8
    LDX #$10                     ; $ECCA: A2 10

Loc_B00_ECCC:
    LDA #$FF                     ; $ECCC: A9 FF
    JSR WritePpuDataAndReturn            ; $ECCE: 20 26 C0
    DEX                          ; $ECD1: CA
    BNE Loc_B00_ECCC             ; $ECD2: D0 F8
    LDX #$10                     ; $ECD4: A2 10

Loc_B00_ECD6:
    LDA #$5F                     ; $ECD6: A9 5F
    JSR WritePpuDataAndReturn            ; $ECD8: 20 26 C0
    DEX                          ; $ECDB: CA
    BNE Loc_B00_ECD6             ; $ECDC: D0 F8
    LDA #$DC                     ; $ECDE: A9 DC
    STA $00                      ; $ECE0: 85 00
    LDA #$ED                     ; $ECE2: A9 ED
    STA $01                      ; $ECE4: 85 01
    JSR Func_B00_EC28            ; $ECE6: 20 28 EC
    JSR Func_B00_EF76            ; $ECE9: 20 76 EF
    JSR Func_B00_F31B            ; $ECEC: 20 1B F3
    LDA $EB                      ; $ECEF: A5 EB
    BNE Loc_B00_ECF9             ; $ECF1: D0 06
    JSR Func_B00_F2D4            ; $ECF3: 20 D4 F2
    JSR Func_B00_F046            ; $ECF6: 20 46 F0

Loc_B00_ECF9:
    LDA #$00                     ; $ECF9: A9 00
    STA $A7                      ; $ECFB: 85 A7
    LDA #$04                     ; $ECFD: A9 04
    STA $A3                      ; $ECFF: 85 A3
    LDA #$00                     ; $ED01: A9 00
    STA $A4                      ; $ED03: 85 A4
    LDA #$00                     ; $ED05: A9 00
    STA $A5                      ; $ED07: 85 A5
    LDA #$00                     ; $ED09: A9 00
    STA $E1                      ; $ED0B: 85 E1
    LDA $2F                      ; $ED0D: A5 2F
    SEC                          ; $ED0F: 38
    SBC #$80                     ; $ED10: E9 80
    LSR A                        ; $ED12: 4A
    LSR A                        ; $ED13: 4A
    LSR A                        ; $ED14: 4A
    LSR A                        ; $ED15: 4A
    STA $E0                      ; $ED16: 85 E0
    JSR Func_B00_EDC7            ; $ED18: 20 C7 ED
    LDA #$01                     ; $ED1B: A9 01
    STA NmiFramePending                      ; $ED1D: 85 26

Loc_B00_ED1F:
    LDA NmiFramePending                      ; $ED1F: A5 26
    BNE Loc_B00_ED1F             ; $ED21: D0 FC

Loc_B00_ED23:
    LDA Controller1Buttons                      ; $ED23: A5 1A
    BNE Loc_B00_ED23             ; $ED25: D0 FC

Loc_B00_ED27:
    LDA $EB                      ; $ED27: A5 EB
    BNE Loc_B00_ED32             ; $ED29: D0 07
    LDA $34                      ; $ED2B: A5 34
    BEQ Loc_B00_ED3E             ; $ED2D: F0 0F
    JMP Loc_B00_ED5B             ; $ED2F: 4C 5B ED

Loc_B00_ED32:
    DEC $A5                      ; $ED32: C6 A5
    BNE Loc_B00_ED5B             ; $ED34: D0 25
    DEC $A4                      ; $ED36: C6 A4
    BNE Loc_B00_ED5B             ; $ED38: D0 21
    DEC $A3                      ; $ED3A: C6 A3
    BNE Loc_B00_ED5B             ; $ED3C: D0 1D

Loc_B00_ED3E:
    LDA #$02                     ; $ED3E: A9 02
    STA $A0                      ; $ED40: 85 A0
    LDA a:$C070                  ; $ED42: AD 70 C0
    STA $A1                      ; $ED45: 85 A1
    LDA a:$C071                  ; $ED47: AD 71 C0
    STA $A2                      ; $ED4A: 85 A2
    LDA #$00                     ; $ED4C: A9 00
    STA $E0                      ; $ED4E: 85 E0
    LDA #$01                     ; $ED50: A9 01
    STA $A7                      ; $ED52: 85 A7
    JSR Func_B00_EFAA            ; $ED54: 20 AA EF
    JSR Func_B00_F31B            ; $ED57: 20 1B F3
    RTS                          ; $ED5A: 60

Loc_B00_ED5B:
    JSR Func_B00_EDC7            ; $ED5B: 20 C7 ED
    LDA Controller1Buttons                      ; $ED5E: A5 1A
    AND #$10                     ; $ED60: 29 10
    BNE Loc_B00_ED8F             ; $ED62: D0 2B
    LDA Controller1Buttons                      ; $ED64: A5 1A
    AND #$20                     ; $ED66: 29 20
    BEQ Loc_B00_ED27             ; $ED68: F0 BD
    LDY $E0                      ; $ED6A: A4 E0
    LDX $2F                      ; $ED6C: A6 2F
    CPY #$04                     ; $ED6E: C0 04
    BNE Loc_B00_ED76             ; $ED70: D0 04
    LDY #$FF                     ; $ED72: A0 FF
    LDX #$70                     ; $ED74: A2 70

Loc_B00_ED76:
    TXA                          ; $ED76: 8A
    CLC                          ; $ED77: 18
    ADC #$10                     ; $ED78: 69 10
    STA $2F                      ; $ED7A: 85 2F
    STA a:$0700                  ; $ED7C: 8D 00 07
    INY                          ; $ED7F: C8
    STY $E0                      ; $ED80: 84 E0

Loc_B00_ED82:
    LDA Controller1Buttons                      ; $ED82: A5 1A
    AND #$20                     ; $ED84: 29 20
    BNE Loc_B00_ED82             ; $ED86: D0 FA
    LDA #$04                     ; $ED88: A9 04
    STA $A3                      ; $ED8A: 85 A3
    JMP Loc_B00_ED27             ; $ED8C: 4C 27 ED

Loc_B00_ED8F:
    JSR Func_B00_EFAA            ; $ED8F: 20 AA EF
    JSR Func_B00_F31B            ; $ED92: 20 1B F3
    LDA $E0                      ; $ED95: A5 E0
    CMP #$04                     ; $ED97: C9 04
    BEQ Loc_B00_EDC1             ; $ED99: F0 26
    TAX                          ; $ED9B: AA
    LSR A                        ; $ED9C: 4A
    STA $E0                      ; $ED9D: 85 E0
    TXA                          ; $ED9F: 8A
    AND #$01                     ; $EDA0: 29 01
    STA $E8                      ; $EDA2: 85 E8
    STA $E9                      ; $EDA4: 85 E9
    LDA #$00                     ; $EDA6: A9 00
    STA $A0                      ; $EDA8: 85 A0
    LDA #$00                     ; $EDAA: A9 00
    STA $A1                      ; $EDAC: 85 A1
    LDA #$00                     ; $EDAE: A9 00
    STA $A2                      ; $EDB0: 85 A2
    LDA #$00                     ; $EDB2: A9 00
    STA $A7                      ; $EDB4: 85 A7
    LDA #$00                     ; $EDB6: A9 00
    STA $B8                      ; $EDB8: 85 B8
    STA $B9                      ; $EDBA: 85 B9
    STA $BC                      ; $EDBC: 85 BC
    STA $BD                      ; $EDBE: 85 BD
    RTS                          ; $EDC0: 60

Loc_B00_EDC1:
    JSR Func_B00_E135            ; $EDC1: 20 35 E1
    JMP Func_B00_EC73            ; $EDC4: 4C 73 EC

Func_B00_EDC7:
    LDA $2F                      ; $EDC7: A5 2F
    STA a:$0700                  ; $EDC9: 8D 00 07
    LDA #$FE                     ; $EDCC: A9 FE
    STA a:$0701                  ; $EDCE: 8D 01 07
    LDA #$01                     ; $EDD1: A9 01
    STA a:$0702                  ; $EDD3: 8D 02 07
    LDA #$38                     ; $EDD6: A9 38
    STA a:$0703                  ; $EDD8: 8D 03 07
    RTS                          ; $EDDB: 60

; Manifest-backed title-screen; original CPU $EDDC-$EF4C.
TitleScreenPackets:
    .incbin "assets/title-screen.bin", $0000, $0171
Func_B00_EF4D:
    JSR Func_B00_EF6C            ; $EF4D: 20 6C EF
    LDA #$20                     ; $EF50: A9 20
    STA a:PPUADDR                  ; $EF52: 8D 06 20
    LDX #$00                     ; $EF55: A2 00
    STX a:PPUADDR                  ; $EF57: 8E 06 20
    LDX #$C0                     ; $EF5A: A2 C0
    LDY #$04                     ; $EF5C: A0 04

Loc_B00_EF5E:
    LDA #$20                     ; $EF5E: A9 20
    JSR WritePpuDataAndReturn            ; $EF60: 20 26 C0
    DEX                          ; $EF63: CA
    BNE Loc_B00_EF5E             ; $EF64: D0 F8
    DEY                          ; $EF66: 88
    BNE Loc_B00_EF5E             ; $EF67: D0 F5
    JMP Func_B00_EF76            ; $EF69: 4C 76 EF

Func_B00_EF6C:
    LDA #$01                     ; $EF6C: A9 01
    STA $E6                      ; $EF6E: 85 E6
    JSR Func_B00_EFD0            ; $EF70: 20 D0 EF
    JMP Func_B00_EFA1            ; $EF73: 4C A1 EF

Func_B00_EF76:
    LDA #$00                     ; $EF76: A9 00
    STA $E6                      ; $EF78: 85 E6
    JSR Func_B00_EF83            ; $EF7A: 20 83 EF
    JSR Func_B00_EF8E            ; $EF7D: 20 8E EF
    JMP Func_B00_EFC7            ; $EF80: 4C C7 EF

Func_B00_EF83:
    LDA #$00                     ; $EF83: A9 00
    STA a:PPUSCROLL                  ; $EF85: 8D 05 20
    LDA #$FF                     ; $EF88: A9 FF
    STA a:PPUSCROLL                  ; $EF8A: 8D 05 20
    RTS                          ; $EF8D: 60

Func_B00_EF8E:
    JSR Func_B00_EFBC            ; $EF8E: 20 BC EF
    LDA #$00                     ; $EF91: A9 00
    STA a:OAMADDR                  ; $EF93: 8D 03 20
    LDA #$07                     ; $EF96: A9 07
    STA a:OAMDMA                  ; $EF98: 8D 14 40
    LDA #$1E                     ; $EF9B: A9 1E
    STA a:PPUMASK                  ; $EF9D: 8D 01 20
    RTS                          ; $EFA0: 60

Func_B00_EFA1:
    JSR Func_B00_EFBC            ; $EFA1: 20 BC EF
    LDA #$00                     ; $EFA4: A9 00
    STA a:PPUMASK                  ; $EFA6: 8D 01 20
    RTS                          ; $EFA9: 60

Func_B00_EFAA:
    LDA #$00                     ; $EFAA: A9 00
    STA $10                      ; $EFAC: 85 10
    LDA #$07                     ; $EFAE: A9 07
    STA $11                      ; $EFB0: 85 11
    LDY #$00                     ; $EFB2: A0 00
    LDA #$F8                     ; $EFB4: A9 F8

Loc_B00_EFB6:
    STA ($10),Y                  ; $EFB6: 91 10
    INY                          ; $EFB8: C8
    BNE Loc_B00_EFB6             ; $EFB9: D0 FB
    RTS                          ; $EFBB: 60

Func_B00_EFBC:
    LDA a:PPUSTATUS                  ; $EFBC: AD 02 20
    BMI Func_B00_EFBC            ; $EFBF: 30 FB

Loc_B00_EFC1:
    LDA a:PPUSTATUS                  ; $EFC1: AD 02 20
    BPL Loc_B00_EFC1             ; $EFC4: 10 FB
    RTS                          ; $EFC6: 60

Func_B00_EFC7:
    JSR Func_B00_EFBC            ; $EFC7: 20 BC EF
    LDA #$90                     ; $EFCA: A9 90
    STA a:PPUCTRL                  ; $EFCC: 8D 00 20
    RTS                          ; $EFCF: 60

Func_B00_EFD0:
    LDA #$00                     ; $EFD0: A9 00
    STA a:$0200                  ; $EFD2: 8D 00 02
    STA a:$0201                  ; $EFD5: 8D 01 02

Loc_B00_EFD8:
    LDA a:$0200                  ; $EFD8: AD 00 02
    BNE Loc_B00_EFD8             ; $EFDB: D0 FB
    LDA #$10                     ; $EFDD: A9 10
    STA a:PPUCTRL                  ; $EFDF: 8D 00 20
    RTS                          ; $EFE2: 60
; Dormant native helper retained as instructions during payload-history cleanup
    LDA #$00
    STA $34
    RTS
Func_B00_EFE8:
    LDA #$00                     ; $EFE8: A9 00
    STA $38                      ; $EFEA: 85 38
    RTS                          ; $EFEC: 60

Func_B00_EFED:
    PHA                          ; $EFED: 48
    LDA $A7                      ; $EFEE: A5 A7
    BNE Loc_B00_F002             ; $EFF0: D0 10
    LDA #$DA                     ; $EFF2: A9 DA
    STA $36                      ; $EFF4: 85 36
    LDA #$F5                     ; $EFF6: A9 F5
    STA $37                      ; $EFF8: 85 37
    LDA #$01                     ; $EFFA: A9 01
    STA $38                      ; $EFFC: 85 38
    LDA #$02                     ; $EFFE: A9 02
    STA $39                      ; $F000: 85 39

Loc_B00_F002:
    PLA                          ; $F002: 68
    RTS                          ; $F003: 60

Func_B00_F004:
    LDA #$B9                     ; $F004: A9 B9
    STA $32                      ; $F006: 85 32
    LDA #$F5                     ; $F008: A9 F5
    STA $33                      ; $F00A: 85 33
    LDA #$BA                     ; $F00C: A9 BA
    STA $36                      ; $F00E: 85 36
    LDA #$F5                     ; $F010: A9 F5
    STA $37                      ; $F012: 85 37

Func_B00_F014:
    LDA #$01                     ; $F014: A9 01
    STA $34                      ; $F016: 85 34
    STA $38                      ; $F018: 85 38
    RTS                          ; $F01A: 60

Func_B00_F01B:
    LDA $20                      ; $F01B: A5 20
    AND #$01                     ; $F01D: 29 01
    BNE Loc_B00_F02C             ; $F01F: D0 0B
    LDA #$44                     ; $F021: A9 44
    STA $3A                      ; $F023: 85 3A
    LDA #$F5                     ; $F025: A9 F5
    STA $3B                      ; $F027: 85 3B
    JMP Loc_B00_F034             ; $F029: 4C 34 F0

Loc_B00_F02C:
    LDA #$03                     ; $F02C: A9 03
    STA $3A                      ; $F02E: 85 3A
    LDA #$F5                     ; $F030: A9 F5
    STA $3B                      ; $F032: 85 3B

Loc_B00_F034:
    LDA #$01                     ; $F034: A9 01
    STA $3C                      ; $F036: 85 3C
    RTS                          ; $F038: 60

Func_B00_F039:
    LDA #$7B                     ; $F039: A9 7B
    STA $3A                      ; $F03B: 85 3A
    LDA #$F3                     ; $F03D: A9 F3
    STA $3B                      ; $F03F: 85 3B
    LDA #$01                     ; $F041: A9 01
    STA $3C                      ; $F043: 85 3C
    RTS                          ; $F045: 60

Func_B00_F046:
    LDA #$7A                     ; $F046: A9 7A
    STA $32                      ; $F048: 85 32
    LDA #$F3                     ; $F04A: A9 F3
    STA $33                      ; $F04C: 85 33
    LDA #$7B                     ; $F04E: A9 7B
    STA $36                      ; $F050: 85 36
    LDA #$F3                     ; $F052: A9 F3
    STA $37                      ; $F054: 85 37
    LDA #$7C                     ; $F056: A9 7C
    STA $3A                      ; $F058: 85 3A
    LDA #$F3                     ; $F05A: A9 F3
    STA $3B                      ; $F05C: 85 3B

Func_B00_F05E:
    JSR Func_B00_F014            ; $F05E: 20 14 F0
    STA $3C                      ; $F061: 85 3C
    RTS                          ; $F063: 60

Func_B00_F064:
    LDA #$DA                     ; $F064: A9 DA
    STA $32                      ; $F066: 85 32
    LDA #$F3                     ; $F068: A9 F3
    STA $33                      ; $F06A: 85 33
    LDA #$DB                     ; $F06C: A9 DB
    STA $36                      ; $F06E: 85 36
    LDA #$F3                     ; $F070: A9 F3
    STA $37                      ; $F072: 85 37
    LDA #$DC                     ; $F074: A9 DC
    STA $3A                      ; $F076: 85 3A
    LDA #$F3                     ; $F078: A9 F3
    STA $3B                      ; $F07A: 85 3B
    JSR Func_B00_F05E            ; $F07C: 20 5E F0
    RTS                          ; $F07F: 60

Func_B00_F080:
    LDA #$B6                     ; $F080: A9 B6
    STA $32                      ; $F082: 85 32
    LDA #$F5                     ; $F084: A9 F5
    STA $33                      ; $F086: 85 33
    LDA #$01                     ; $F088: A9 01
    STA $34                      ; $F08A: 85 34
    RTS                          ; $F08C: 60

Func_B00_F08D:
    LDA #$AA                     ; $F08D: A9 AA
    STA $32                      ; $F08F: 85 32
    LDA #$F5                     ; $F091: A9 F5
    STA $33                      ; $F093: 85 33
    LDA #$01                     ; $F095: A9 01
    STA $34                      ; $F097: 85 34
    RTS                          ; $F099: 60

Func_B00_F09A:
    PHA                          ; $F09A: 48
    LDA $A7                      ; $F09B: A5 A7
    BNE Loc_B00_F0AF             ; $F09D: D0 10
    LDA #$85                     ; $F09F: A9 85
    STA $32                      ; $F0A1: 85 32
    LDA #$F5                     ; $F0A3: A9 F5
    STA $33                      ; $F0A5: 85 33
    LDA #$01                     ; $F0A7: A9 01
    STA $34                      ; $F0A9: 85 34
    LDA #$04                     ; $F0AB: A9 04
    STA $35                      ; $F0AD: 85 35

Loc_B00_F0AF:
    PLA                          ; $F0AF: 68
    RTS                          ; $F0B0: 60

Func_B00_F0B1:
    PHA                          ; $F0B1: 48
    LDA $A7                      ; $F0B2: A5 A7
    BNE Loc_B00_F0C6             ; $F0B4: D0 10
    LDA #$8B                     ; $F0B6: A9 8B
    STA $32                      ; $F0B8: 85 32
    LDA #$F5                     ; $F0BA: A9 F5
    STA $33                      ; $F0BC: 85 33
    LDA #$01                     ; $F0BE: A9 01
    STA $34                      ; $F0C0: 85 34
    LDA #$04                     ; $F0C2: A9 04
    STA $35                      ; $F0C4: 85 35

Loc_B00_F0C6:
    PLA                          ; $F0C6: 68
    RTS                          ; $F0C7: 60

Func_B00_F0C8:
    PHA                          ; $F0C8: 48
    LDA $A7                      ; $F0C9: A5 A7
    BNE Loc_B00_F0E6             ; $F0CB: D0 19
    LDA $38                      ; $F0CD: A5 38
    BNE Loc_B00_F0E6             ; $F0CF: D0 15
    LDA #$94                     ; $F0D1: A9 94
    STA $36                      ; $F0D3: 85 36
    LDA #$F5                     ; $F0D5: A9 F5
    STA $37                      ; $F0D7: 85 37
    LDA #$01                     ; $F0D9: A9 01
    STA $38                      ; $F0DB: 85 38
    LDA #$02                     ; $F0DD: A9 02
    STA $39                      ; $F0DF: 85 39
    LDA #$AC                     ; $F0E1: A9 AC
    STA a:PULSE2_SWEEP                  ; $F0E3: 8D 05 40

Loc_B00_F0E6:
    PLA                          ; $F0E6: 68
    RTS                          ; $F0E7: 60

Func_B00_F0E8:
    PHA                          ; $F0E8: 48
    LDA $A7                      ; $F0E9: A5 A7
    BNE Loc_B00_F10A             ; $F0EB: D0 1D
    LDA #$00                     ; $F0ED: A9 00
    STA $3C                      ; $F0EF: 85 3C
    LDA #$01                     ; $F0F1: A9 01
    STA $3F                      ; $F0F3: 85 3F
    LDA #$99                     ; $F0F5: A9 99
    STA $36                      ; $F0F7: 85 36
    LDA #$F5                     ; $F0F9: A9 F5
    STA $37                      ; $F0FB: 85 37
    LDA #$01                     ; $F0FD: A9 01
    STA $38                      ; $F0FF: 85 38
    LDA #$02                     ; $F101: A9 02
    STA $39                      ; $F103: 85 39
    LDA #$AC                     ; $F105: A9 AC
    STA a:PULSE2_SWEEP                  ; $F107: 8D 05 40

Loc_B00_F10A:
    PLA                          ; $F10A: 68
    RTS                          ; $F10B: 60

Func_B00_F10C:
    PHA                          ; $F10C: 48
    LDA $A7                      ; $F10D: A5 A7
    BNE Loc_B00_F126             ; $F10F: D0 15
    LDA #$91                     ; $F111: A9 91
    STA $36                      ; $F113: 85 36
    LDA #$F5                     ; $F115: A9 F5
    STA $37                      ; $F117: 85 37
    LDA #$01                     ; $F119: A9 01
    STA $38                      ; $F11B: 85 38
    LDA #$02                     ; $F11D: A9 02
    STA $39                      ; $F11F: 85 39
    LDA #$AC                     ; $F121: A9 AC
    STA a:PULSE2_SWEEP                  ; $F123: 8D 05 40

Loc_B00_F126:
    PLA                          ; $F126: 68
    RTS                          ; $F127: 60

Func_B00_F128:
    PHA                          ; $F128: 48
    LDA $A7                      ; $F129: A5 A7
    BNE Loc_B00_F142             ; $F12B: D0 15
    LDA #$97                     ; $F12D: A9 97
    STA $36                      ; $F12F: 85 36
    LDA #$F5                     ; $F131: A9 F5
    STA $37                      ; $F133: 85 37
    LDA #$01                     ; $F135: A9 01
    STA $38                      ; $F137: 85 38
    LDA #$02                     ; $F139: A9 02
    STA $39                      ; $F13B: 85 39
    LDA #$B3                     ; $F13D: A9 B3
    STA a:PULSE2_SWEEP                  ; $F13F: 8D 05 40

Loc_B00_F142:
    PLA                          ; $F142: 68
    RTS                          ; $F143: 60

Func_B00_F144:
    JSR Func_B00_F2D4            ; $F144: 20 D4 F2
    LDA #$3D                     ; $F147: A9 3D
    STA $32                      ; $F149: 85 32
    LDA #$F4                     ; $F14B: A9 F4
    STA $33                      ; $F14D: 85 33
    LDA #$3E                     ; $F14F: A9 3E
    STA $36                      ; $F151: 85 36
    LDA #$F4                     ; $F153: A9 F4
    STA $37                      ; $F155: 85 37
    LDA #$3F                     ; $F157: A9 3F
    STA $3A                      ; $F159: 85 3A
    LDA #$F4                     ; $F15B: A9 F4
    STA $3B                      ; $F15D: 85 3B
    JSR Func_B00_F05E            ; $F15F: 20 5E F0
    RTS                          ; $F162: 60

Func_B00_F163:
    JSR Func_B00_F2D4            ; $F163: 20 D4 F2
    LDA #$9D                     ; $F166: A9 9D
    STA $32                      ; $F168: 85 32
    LDA #$F4                     ; $F16A: A9 F4
    STA $33                      ; $F16C: 85 33
    LDA #$9E                     ; $F16E: A9 9E
    STA $36                      ; $F170: 85 36
    LDA #$F4                     ; $F172: A9 F4
    STA $37                      ; $F174: 85 37
    LDA #$9F                     ; $F176: A9 9F
    STA $3A                      ; $F178: 85 3A
    LDA #$F4                     ; $F17A: A9 F4
    STA $3B                      ; $F17C: 85 3B
    JSR Func_B00_F05E            ; $F17E: 20 5E F0
    RTS                          ; $F181: 60

Func_B00_F182:
    PHA                          ; $F182: 48
    LDA $A7                      ; $F183: A5 A7
    BNE Loc_B00_F1A5             ; $F185: D0 1E
    JSR Func_B00_F2D4            ; $F187: 20 D4 F2
    LDA #$D0                     ; $F18A: A9 D0
    STA $32                      ; $F18C: 85 32
    LDA #$F4                     ; $F18E: A9 F4
    STA $33                      ; $F190: 85 33
    LDA #$D1                     ; $F192: A9 D1
    STA $36                      ; $F194: 85 36
    LDA #$F4                     ; $F196: A9 F4
    STA $37                      ; $F198: 85 37
    LDA #$D2                     ; $F19A: A9 D2
    STA $3A                      ; $F19C: 85 3A
    LDA #$F4                     ; $F19E: A9 F4
    STA $3B                      ; $F1A0: 85 3B
    JSR Func_B00_F05E            ; $F1A2: 20 5E F0

Loc_B00_F1A5:
    PLA                          ; $F1A5: 68
    RTS                          ; $F1A6: 60

Func_B00_F1A7:
    LDA $34                      ; $F1A7: A5 34
    BNE Loc_B00_F1AC             ; $F1A9: D0 01
    RTS                          ; $F1AB: 60

Loc_B00_F1AC:
    LDX #$05                     ; $F1AC: A2 05
    LDA $3E                      ; $F1AE: A5 3E
    BEQ Loc_B00_F1B4             ; $F1B0: F0 02
    LDX #$09                     ; $F1B2: A2 09

Loc_B00_F1B4:
    INC $35                      ; $F1B4: E6 35
    CPX $35                      ; $F1B6: E4 35
    BEQ Loc_B00_F1BB             ; $F1B8: F0 01
    RTS                          ; $F1BA: 60

Loc_B00_F1BB:
    LDA #$00                     ; $F1BB: A9 00
    STA $35                      ; $F1BD: 85 35
    LDY #$00                     ; $F1BF: A0 00
    LDA ($32),Y                  ; $F1C1: B1 32
    BNE Loc_B00_F1CA             ; $F1C3: D0 05
    LDA #$00                     ; $F1C5: A9 00
    STA $34                      ; $F1C7: 85 34
    RTS                          ; $F1C9: 60

Loc_B00_F1CA:
    JSR Func_B00_F329            ; $F1CA: 20 29 F3
    BEQ Loc_B00_F1DB             ; $F1CD: F0 0C
    LDA $30                      ; $F1CF: A5 30
    STA a:PULSE1_TIMER_LO                  ; $F1D1: 8D 02 40
    LDA $31                      ; $F1D4: A5 31
    ORA #$20                     ; $F1D6: 09 20
    STA a:PULSE1_TIMER_HI                  ; $F1D8: 8D 03 40

Loc_B00_F1DB:
    LDA $3E                      ; $F1DB: A5 3E
    BEQ Loc_B00_F1EB             ; $F1DD: F0 0C
    INC $32                      ; $F1DF: E6 32
    BNE Loc_B00_F1E5             ; $F1E1: D0 02
    INC $33                      ; $F1E3: E6 33

Loc_B00_F1E5:
    INC $32                      ; $F1E5: E6 32
    BNE Loc_B00_F1EB             ; $F1E7: D0 02
    INC $33                      ; $F1E9: E6 33

Loc_B00_F1EB:
    INC $32                      ; $F1EB: E6 32
    BNE Loc_B00_F1F1             ; $F1ED: D0 02
    INC $33                      ; $F1EF: E6 33

Loc_B00_F1F1:
    RTS                          ; $F1F1: 60

Func_B00_F1F2:
    LDA $38                      ; $F1F2: A5 38
    BNE Loc_B00_F1F7             ; $F1F4: D0 01
    RTS                          ; $F1F6: 60

Loc_B00_F1F7:
    LDX #$03                     ; $F1F7: A2 03
    LDA $3E                      ; $F1F9: A5 3E
    BEQ Loc_B00_F1FF             ; $F1FB: F0 02
    LDX #$09                     ; $F1FD: A2 09

Loc_B00_F1FF:
    INC $39                      ; $F1FF: E6 39
    CPX $39                      ; $F201: E4 39
    BEQ Loc_B00_F206             ; $F203: F0 01
    RTS                          ; $F205: 60

Loc_B00_F206:
    LDA #$00                     ; $F206: A9 00
    STA $39                      ; $F208: 85 39
    LDY #$00                     ; $F20A: A0 00
    LDA ($36),Y                  ; $F20C: B1 36
    BNE Loc_B00_F215             ; $F20E: D0 05
    LDA #$00                     ; $F210: A9 00
    STA $38                      ; $F212: 85 38
    RTS                          ; $F214: 60

Loc_B00_F215:
    JSR Func_B00_F329            ; $F215: 20 29 F3
    BEQ Loc_B00_F226             ; $F218: F0 0C
    LDA $30                      ; $F21A: A5 30
    STA a:PULSE2_TIMER_LO                  ; $F21C: 8D 06 40
    LDA $31                      ; $F21F: A5 31
    ORA #$20                     ; $F221: 09 20
    STA a:PULSE2_TIMER_HI                  ; $F223: 8D 07 40

Loc_B00_F226:
    LDA $3E                      ; $F226: A5 3E
    BEQ Loc_B00_F236             ; $F228: F0 0C
    INC $36                      ; $F22A: E6 36
    BNE Loc_B00_F230             ; $F22C: D0 02
    INC $37                      ; $F22E: E6 37

Loc_B00_F230:
    INC $36                      ; $F230: E6 36
    BNE Loc_B00_F236             ; $F232: D0 02
    INC $37                      ; $F234: E6 37

Loc_B00_F236:
    INC $36                      ; $F236: E6 36
    BNE Loc_B00_F23C             ; $F238: D0 02
    INC $37                      ; $F23A: E6 37

Loc_B00_F23C:
    RTS                          ; $F23C: 60

Func_B00_F23D:
    LDA $3C                      ; $F23D: A5 3C
    BNE Loc_B00_F242             ; $F23F: D0 01
    RTS                          ; $F241: 60

Loc_B00_F242:
    LDX #$09                     ; $F242: A2 09
    INC $3D                      ; $F244: E6 3D
    CPX $3D                      ; $F246: E4 3D
    BEQ Loc_B00_F24B             ; $F248: F0 01
    RTS                          ; $F24A: 60

Loc_B00_F24B:
    LDA #$00                     ; $F24B: A9 00
    STA $3D                      ; $F24D: 85 3D

Loc_B00_F24F:
    LDY #$00                     ; $F24F: A0 00
    LDA ($3A),Y                  ; $F251: B1 3A
    BNE Loc_B00_F26F             ; $F253: D0 1A
    LDA $8F                      ; $F255: A5 8F
    BNE Loc_B00_F25F             ; $F257: D0 06
    JSR Func_B00_F01B            ; $F259: 20 1B F0
    JMP Loc_B00_F262             ; $F25C: 4C 62 F2

Loc_B00_F25F:
    JSR Func_B00_F039            ; $F25F: 20 39 F0

Loc_B00_F262:
    LDA $3F                      ; $F262: A5 3F
    BNE Loc_B00_F26A             ; $F264: D0 04
    LDA $3E                      ; $F266: A5 3E
    BEQ Loc_B00_F24F             ; $F268: F0 E5

Loc_B00_F26A:
    LDA #$00                     ; $F26A: A9 00
    STA $3C                      ; $F26C: 85 3C
    RTS                          ; $F26E: 60

Loc_B00_F26F:
    JSR Func_B00_F329            ; $F26F: 20 29 F3
    BEQ Loc_B00_F289             ; $F272: F0 15
    LDA $30                      ; $F274: A5 30
    STA a:TRIANGLE_TIMER_LO                  ; $F276: 8D 0A 40
    LDA $31                      ; $F279: A5 31
    ORA #$10                     ; $F27B: 09 10
    STA a:TRIANGLE_TIMER_HI                  ; $F27D: 8D 0B 40
    LDA $57                      ; $F280: A5 57
    BNE Loc_B00_F289             ; $F282: D0 05
    LDA #$01                     ; $F284: A9 01
    STA a:NOISE_LENGTH                  ; $F286: 8D 0F 40

Loc_B00_F289:
    LDA $8F                      ; $F289: A5 8F
    BNE Loc_B00_F291             ; $F28B: D0 04
    LDA $3E                      ; $F28D: A5 3E
    BEQ Loc_B00_F29D             ; $F28F: F0 0C

Loc_B00_F291:
    INC $3A                      ; $F291: E6 3A
    BNE Loc_B00_F297             ; $F293: D0 02
    INC $3B                      ; $F295: E6 3B

Loc_B00_F297:
    INC $3A                      ; $F297: E6 3A
    BNE Loc_B00_F29D             ; $F299: D0 02
    INC $3B                      ; $F29B: E6 3B

Loc_B00_F29D:
    INC $3A                      ; $F29D: E6 3A
    BNE Loc_B00_F2A3             ; $F29F: D0 02
    INC $3B                      ; $F2A1: E6 3B

Loc_B00_F2A3:
    RTS                          ; $F2A3: 60

Func_B00_F2A4:
    LDA $A7                      ; $F2A4: A5 A7
    BNE Loc_B00_F2D0             ; $F2A6: D0 28
    LDX $57                      ; $F2A8: A6 57
    DEX                          ; $F2AA: CA
    BNE Loc_B00_F2D0             ; $F2AB: D0 23
    LDA $55                      ; $F2AD: A5 55
    LDX #$02                     ; $F2AF: A2 02
    CMP #$31                     ; $F2B1: C9 31
    BEQ Loc_B00_F2C0             ; $F2B3: F0 0B
    DEX                          ; $F2B5: CA
    CMP #$2E                     ; $F2B6: C9 2E
    BEQ Loc_B00_F2C0             ; $F2B8: F0 06
    DEX                          ; $F2BA: CA
    CMP #$2B                     ; $F2BB: C9 2B
    BEQ Loc_B00_F2C0             ; $F2BD: F0 01
    RTS                          ; $F2BF: 60

Loc_B00_F2C0:
    LDA #$0A                     ; $F2C0: A9 0A
    STA a:NOISE_CTRL                  ; $F2C2: 8D 0C 40
    LDA a:$F2D1,X                ; $F2C5: BD D1 F2
    STA a:NOISE_PERIOD                  ; $F2C8: 8D 0E 40
    LDA #$40                     ; $F2CB: A9 40
    STA a:NOISE_LENGTH                  ; $F2CD: 8D 0F 40

Loc_B00_F2D0:
    RTS                          ; $F2D0: 60
    .incbin "assets/noise-splash-periods.bin", $0000, $0003
Func_B00_F2D4:
    JSR Func_B00_F2E4            ; $F2D4: 20 E4 F2
    LDA #$01                     ; $F2D7: A9 01
    STA $3E                      ; $F2D9: 85 3E
    RTS                          ; $F2DB: 60

Func_B00_F2DC:
    JSR Func_B00_F2E4            ; $F2DC: 20 E4 F2
    LDA #$00                     ; $F2DF: A9 00
    STA $3E                      ; $F2E1: 85 3E
    RTS                          ; $F2E3: 60

Func_B00_F2E4:
    LDA #$0F                     ; $F2E4: A9 0F
    STA a:APUSTATUS                  ; $F2E6: 8D 15 40
    LDA #$00                     ; $F2E9: A9 00
    STA $35                      ; $F2EB: 85 35
    STA $34                      ; $F2ED: 85 34
    STA $39                      ; $F2EF: 85 39
    STA $38                      ; $F2F1: 85 38
    STA $3D                      ; $F2F3: 85 3D
    STA $3C                      ; $F2F5: 85 3C
    LDA #$CA                     ; $F2F7: A9 CA
    STA a:PULSE1_CTRL                  ; $F2F9: 8D 00 40
    LDA #$00                     ; $F2FC: A9 00
    STA a:PULSE1_SWEEP                  ; $F2FE: 8D 01 40
    LDA #$C4                     ; $F301: A9 C4
    STA a:PULSE2_CTRL                  ; $F303: 8D 04 40
    LDA #$00                     ; $F306: A9 00
    STA a:PULSE2_SWEEP                  ; $F308: 8D 05 40
    LDA #$20                     ; $F30B: A9 20
    STA a:TRIANGLE_LINEAR                  ; $F30D: 8D 08 40
    LDA #$00                     ; $F310: A9 00
    STA a:NOISE_CTRL                  ; $F312: 8D 0C 40
    LDA #$00                     ; $F315: A9 00
    STA a:NOISE_PERIOD                  ; $F317: 8D 0E 40
    RTS                          ; $F31A: 60

Func_B00_F31B:
    LDA #$00                     ; $F31B: A9 00
    STA a:APUSTATUS                  ; $F31D: 8D 15 40
    LDA #$00                     ; $F320: A9 00
    STA $34                      ; $F322: 85 34
    STA $38                      ; $F324: 85 38
    STA $3C                      ; $F326: 85 3C
    RTS                          ; $F328: 60

Func_B00_F329:
    LDX #$00                     ; $F329: A2 00
    STX $30                      ; $F32B: 86 30
    STX $31                      ; $F32D: 86 31
    CMP #$81                     ; $F32F: C9 81
    BEQ Loc_B00_F35D             ; $F331: F0 2A
    PHA                          ; $F333: 48
    AND #$0F                     ; $F334: 29 0F
    ASL A                        ; $F336: 0A
    CLC                          ; $F337: 18
    ADC #$62                     ; $F338: 69 62
    STA $30                      ; $F33A: 85 30
    LDA #$F3                     ; $F33C: A9 F3
    ADC #$00                     ; $F33E: 69 00
    STA $31                      ; $F340: 85 31
    LDY #$00                     ; $F342: A0 00
    LDA ($30),Y                  ; $F344: B1 30
    TAX                          ; $F346: AA
    INY                          ; $F347: C8
    LDA ($30),Y                  ; $F348: B1 30
    STA $31                      ; $F34A: 85 31
    STX $30                      ; $F34C: 86 30
    PLA                          ; $F34E: 68
    LSR A                        ; $F34F: 4A
    LSR A                        ; $F350: 4A
    LSR A                        ; $F351: 4A
    LSR A                        ; $F352: 4A
    TAX                          ; $F353: AA
    BEQ Loc_B00_F35D             ; $F354: F0 07

Loc_B00_F356:
    LSR $31                      ; $F356: 46 31
    ROR $30                      ; $F358: 66 30
    DEX                          ; $F35A: CA
    BNE Loc_B00_F356             ; $F35B: D0 F9

Loc_B00_F35D:
    LDA $30                      ; $F35D: A5 30
    ORA $31                      ; $F35F: 05 31
    RTS                          ; $F361: 60
    .incbin "assets/audio-base-periods.bin", $0000, $0018
AudioScoreData:
    .incbin "assets/music.bin", $0000, $0269
    .res $1D, $FF
StageRecords:
    .incbin "assets/levels.bin", $0000, $02F0
Data_B00_F8F0:
    .incbin "assets/levels.bin", $02F0, $0008
Data_B00_F8F8:
    .incbin "assets/levels.bin", $02F8, $0503
Data_B00_FDFB:
    .incbin "assets/levels.bin", $07FB, $0103
Data_B00_FEFE:
    .incbin "assets/levels.bin", $08FE, $00AD
    .incbin "assets/reserved-prg-tail.bin", $0000, $004E
IrqReturn:
    RTI                          ; $FFF9: 40
NmiVector:
    .addr NmiInterrupt

ResetVector:
    .addr ResetEntry

IrqVector:
    .addr IrqReturn
