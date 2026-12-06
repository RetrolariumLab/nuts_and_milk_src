; PPU rendering/vblank controls and OAM clearing; $EF4D-$EFE2

ClearNametableTiles:
    JSR BeginPpuDrawing  ; $EF4D: 20 6C EF
    LDA #$20  ; $EF50: A9 20
    STA a:PPUADDR  ; $EF52: 8D 06 20
    LDX #$00  ; $EF55: A2 00
    STX a:PPUADDR  ; $EF57: 8E 06 20
    LDX #$C0  ; $EF5A: A2 C0
    LDY #$04  ; $EF5C: A0 04

ClearNametableByte:
    LDA #$20  ; $EF5E: A9 20
    JSR WritePpuDataAndReturn  ; $EF60: 20 26 C0
    DEX  ; $EF63: CA
    BNE ClearNametableByte  ; $EF64: D0 F8
    DEY  ; $EF66: 88
    BNE ClearNametableByte  ; $EF67: D0 F5
    JMP EndPpuDrawing  ; $EF69: 4C 76 EF

BeginPpuDrawing:
    LDA #$01  ; $EF6C: A9 01
    STA DirectPpuDrawing  ; $EF6E: 85 E6
    JSR ClearPpuQueueAndDisableNmi  ; $EF70: 20 D0 EF
    JMP HidePictureAtVblank  ; $EF73: 4C A1 EF

EndPpuDrawing:
    LDA #$00  ; $EF76: A9 00
    STA DirectPpuDrawing  ; $EF78: 85 E6
    JSR RestoreDefaultScroll  ; $EF7A: 20 83 EF
    JSR UploadOamAndShowPicture  ; $EF7D: 20 8E EF
    JMP EnableNmiAtVblank  ; $EF80: 4C C7 EF

RestoreDefaultScroll:
    LDA #$00  ; $EF83: A9 00
    STA a:PPUSCROLL  ; $EF85: 8D 05 20
    LDA #$FF  ; $EF88: A9 FF
    STA a:PPUSCROLL  ; $EF8A: 8D 05 20
    RTS  ; $EF8D: 60

UploadOamAndShowPicture:
    JSR WaitFreshVblankStart  ; $EF8E: 20 BC EF
    LDA #$00  ; $EF91: A9 00
    STA a:OAMADDR  ; $EF93: 8D 03 20
    LDA #$07  ; $EF96: A9 07
    STA a:OAMDMA  ; $EF98: 8D 14 40
    LDA #$1E  ; $EF9B: A9 1E
    STA a:PPUMASK  ; $EF9D: 8D 01 20
    RTS  ; $EFA0: 60

HidePictureAtVblank:
    JSR WaitFreshVblankStart  ; $EFA1: 20 BC EF
    LDA #$00  ; $EFA4: A9 00
    STA a:PPUMASK  ; $EFA6: 8D 01 20
    RTS  ; $EFA9: 60

HideAllSprites:
    LDA #$00  ; $EFAA: A9 00
    STA $10  ; $EFAC: 85 10
    LDA #$07  ; $EFAE: A9 07
    STA $11  ; $EFB0: 85 11
    LDY #$00  ; $EFB2: A0 00
    LDA #$F8  ; $EFB4: A9 F8

HideSpritesByte:
    STA ($10),Y  ; $EFB6: 91 10
    INY  ; $EFB8: C8
    BNE HideSpritesByte  ; $EFB9: D0 FB
    RTS  ; $EFBB: 60

WaitFreshVblankStart:
    LDA a:PPUSTATUS  ; $EFBC: AD 02 20
    BMI WaitFreshVblankStart  ; $EFBF: 30 FB

AwaitNextVblank:
    LDA a:PPUSTATUS  ; $EFC1: AD 02 20
    BPL AwaitNextVblank  ; $EFC4: 10 FB
    RTS  ; $EFC6: 60

EnableNmiAtVblank:
    JSR WaitFreshVblankStart  ; $EFC7: 20 BC EF
    LDA #$90  ; $EFCA: A9 90
    STA a:PPUCTRL  ; $EFCC: 8D 00 20
    RTS  ; $EFCF: 60

ClearPpuQueueAndDisableNmi:
    LDA #$00  ; $EFD0: A9 00
    STA a:PpuQueuePending  ; $EFD2: 8D 00 02
    STA a:PpuQueueBuffer+1  ; $EFD5: 8D 01 02

PpuQueueClearSpin:
    LDA a:PpuQueuePending  ; $EFD8: AD 00 02
    BNE PpuQueueClearSpin  ; $EFDB: D0 FB
    LDA #$10  ; $EFDD: A9 10
    STA a:PPUCTRL  ; $EFDF: 8D 00 20
    RTS  ; $EFE2: 60
