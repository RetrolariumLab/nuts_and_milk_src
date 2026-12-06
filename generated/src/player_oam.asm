; Player-specific OAM tile and XY writers; $DFE8-$E01C
; The player occupies OAM $0720-$072F; X/Y are top-left pixel coordinates

SetPlayerOamTiles:
    TAX  ; $DFE8: AA
    STX a:$0721  ; $DFE9: 8E 21 07
    INX  ; $DFEC: E8
    STX a:$0725  ; $DFED: 8E 25 07
    CLC  ; $DFF0: 18
    ADC #$10  ; $DFF1: 69 10
    STA a:$072D  ; $DFF3: 8D 2D 07
    TAX  ; $DFF6: AA
    INX  ; $DFF7: E8
    STX a:$0729  ; $DFF8: 8E 29 07
    RTS  ; $DFFB: 60

SetPlayerOamPosition:
    STX a:$0723  ; $DFFC: 8E 23 07
    STX a:$072F  ; $DFFF: 8E 2F 07
    TXA  ; $E002: 8A
    CLC  ; $E003: 18
    ADC #$08  ; $E004: 69 08
    STA a:$0727  ; $E006: 8D 27 07
    STA a:$072B  ; $E009: 8D 2B 07
    STY a:$0720  ; $E00C: 8C 20 07
    STY a:$0724  ; $E00F: 8C 24 07
    TYA  ; $E012: 98
    CLC  ; $E013: 18
    ADC #$08  ; $E014: 69 08
    STA a:$0728  ; $E016: 8D 28 07
    STA a:$072C  ; $E019: 8D 2C 07
    RTS  ; $E01C: 60
