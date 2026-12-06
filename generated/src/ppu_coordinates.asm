; Nametable zero coordinate helpers; $E945-$E974
; Input X=tile column, Y=tile row; output $00/$01 = $2000 + Y*32 + X

SetPpuTileAddress:
    JSR ComputePpuTileAddress  ; $E945: 20 53 E9
    LDA $01  ; $E948: A5 01
    STA a:PPUADDR  ; $E94A: 8D 06 20
    LDA $00  ; $E94D: A5 00
    STA a:PPUADDR  ; $E94F: 8D 06 20
    RTS  ; $E952: 60

ComputePpuTileAddress:
    STY $00  ; $E953: 84 00
    LDA #$00  ; $E955: A9 00
    ASL $00  ; $E957: 06 00
    ROL A  ; $E959: 2A
    ASL $00  ; $E95A: 06 00
    ROL A  ; $E95C: 2A
    ASL $00  ; $E95D: 06 00
    ROL A  ; $E95F: 2A
    ASL $00  ; $E960: 06 00
    ROL A  ; $E962: 2A
    ASL $00  ; $E963: 06 00
    ROL A  ; $E965: 2A
    STA $01  ; $E966: 85 01
    TXA  ; $E968: 8A
    CLC  ; $E969: 18
    ADC $00  ; $E96A: 65 00
    STA $00  ; $E96C: 85 00
    LDA $01  ; $E96E: A5 01
    ADC #$20  ; $E970: 69 20
    STA $01  ; $E972: 85 01
    RTS  ; $E974: 60
