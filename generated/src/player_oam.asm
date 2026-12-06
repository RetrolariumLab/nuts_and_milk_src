; Player-specific OAM tile and XY writers; $DFE8-$E01C
; The player occupies OAM $0720-$072F; X/Y are top-left pixel coordinates

SetPlayerOamTiles:
    TAX
    STX a:$0721
    INX
    STX a:$0725
    CLC
    ADC #$10
    STA a:$072D
    TAX
    INX
    STX a:$0729
    RTS

SetPlayerOamPosition:
    STX a:$0723
    STX a:$072F
    TXA
    CLC
    ADC #$08
    STA a:$0727
    STA a:$072B
    STY a:$0720
    STY a:$0724
    TYA
    CLC
    ADC #$08
    STA a:$0728
    STA a:$072C
    RTS
