; Native 16x16 four-sprite OAM setters; $D191-$D1D3
; Y selects a 16-byte OAM record; A supplies Y, CHR base, attributes or X
; Native tile order is TL, TR, BR, BL; forced absolute addressing is preserved

SetMetaspriteY:
    STA a:OamBuffer,Y
    STA a:$0704,Y
    CLC
    ADC #$08
    STA a:$0708,Y
    STA a:$070C,Y
    RTS

SetMetaspriteTiles:
    STA a:$0701,Y
    CLC
    ADC #$01
    STA a:$0705,Y
    CLC
    ADC #$0F
    STA a:$070D,Y
    CLC
    ADC #$01
    STA a:$0709,Y
    RTS

SetMetaspriteAttributes:
    STA a:$0702,Y
    STA a:$0706,Y
    STA a:$070A,Y
    STA a:$070E,Y
    RTS

SetMetaspriteX:
    STA a:$0703,Y
    STA a:$070F,Y
    CLC
    ADC #$08
    STA a:$0707,Y
    STA a:$070B,Y
    RTS
