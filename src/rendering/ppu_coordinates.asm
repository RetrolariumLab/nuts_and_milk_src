; Nametable zero coordinate helpers; $E945-$E974
; Input X=tile column, Y=tile row; output $00/$01 = $2000 + Y*32 + X

SetPpuTileAddress:
    JSR ComputePpuTileAddress
    LDA $01
    STA a:PPUADDR
    LDA $00
    STA a:PPUADDR
    RTS

ComputePpuTileAddress:
    STY $00
    LDA #$00
    ASL $00
    ROL A
    ASL $00
    ROL A
    ASL $00
    ROL A
    ASL $00
    ROL A
    ASL $00
    ROL A
    STA $01
    TXA
    CLC
    ADC $00
    STA $00
    LDA $01
    ADC #$20
    STA $01
    RTS
