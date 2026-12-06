; PPU rendering/vblank controls and OAM clearing; $EF4D-$EFE2

ClearNametableTiles:
    JSR BeginPpuDrawing
    LDA #$20
    STA a:PPUADDR
    LDX #$00
    STX a:PPUADDR
    LDX #$C0
    LDY #$04

ClearNametableByte:
    LDA #$20
    JSR WritePpuDataAndReturn
    DEX
    BNE ClearNametableByte
    DEY
    BNE ClearNametableByte
    JMP EndPpuDrawing

BeginPpuDrawing:
    LDA #$01
    STA DirectPpuDrawing
    JSR ClearPpuQueueAndDisableNmi
    JMP HidePictureAtVblank

EndPpuDrawing:
    LDA #$00
    STA DirectPpuDrawing
    JSR RestoreDefaultScroll
    JSR UploadOamAndShowPicture
    JMP EnableNmiAtVblank

RestoreDefaultScroll:
    LDA #$00
    STA a:PPUSCROLL
    LDA #$FF
    STA a:PPUSCROLL
    RTS

UploadOamAndShowPicture:
    JSR WaitFreshVblankStart
    LDA #$00
    STA a:OAMADDR
    LDA #$07
    STA a:OAMDMA
    LDA #$1E
    STA a:PPUMASK
    RTS

HidePictureAtVblank:
    JSR WaitFreshVblankStart
    LDA #$00
    STA a:PPUMASK
    RTS

HideAllSprites:
    LDA #$00
    STA $10
    LDA #$07
    STA $11
    LDY #$00
    LDA #$F8

HideSpritesByte:
    STA ($10),Y
    INY
    BNE HideSpritesByte
    RTS

WaitFreshVblankStart:
    LDA a:PPUSTATUS
    BMI WaitFreshVblankStart

AwaitNextVblank:
    LDA a:PPUSTATUS
    BPL AwaitNextVblank
    RTS

EnableNmiAtVblank:
    JSR WaitFreshVblankStart
    LDA #$90
    STA a:PPUCTRL
    RTS

ClearPpuQueueAndDisableNmi:
    LDA #$00
    STA a:PpuQueuePending
    STA a:PpuQueueBuffer+1

PpuQueueClearSpin:
    LDA a:PpuQueuePending
    BNE PpuQueueClearSpin
    LDA #$10
    STA a:PPUCTRL
    RTS
