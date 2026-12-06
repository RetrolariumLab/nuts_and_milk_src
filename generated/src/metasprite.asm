; Native 16x16 four-sprite OAM setters; $D191-$D1D3
; Y selects a 16-byte OAM record; A supplies Y, CHR base, attributes or X
; Native tile order is TL, TR, BR, BL; forced absolute addressing is preserved

SetMetaspriteY:
    STA a:OamBuffer,Y  ; $D191: 99 00 07
    STA a:$0704,Y  ; $D194: 99 04 07
    CLC  ; $D197: 18
    ADC #$08  ; $D198: 69 08
    STA a:$0708,Y  ; $D19A: 99 08 07
    STA a:$070C,Y  ; $D19D: 99 0C 07
    RTS  ; $D1A0: 60

SetMetaspriteTiles:
    STA a:$0701,Y  ; $D1A1: 99 01 07
    CLC  ; $D1A4: 18
    ADC #$01  ; $D1A5: 69 01
    STA a:$0705,Y  ; $D1A7: 99 05 07
    CLC  ; $D1AA: 18
    ADC #$0F  ; $D1AB: 69 0F
    STA a:$070D,Y  ; $D1AD: 99 0D 07
    CLC  ; $D1B0: 18
    ADC #$01  ; $D1B1: 69 01
    STA a:$0709,Y  ; $D1B3: 99 09 07
    RTS  ; $D1B6: 60

SetMetaspriteAttributes:
    STA a:$0702,Y  ; $D1B7: 99 02 07
    STA a:$0706,Y  ; $D1BA: 99 06 07
    STA a:$070A,Y  ; $D1BD: 99 0A 07
    STA a:$070E,Y  ; $D1C0: 99 0E 07
    RTS  ; $D1C3: 60

SetMetaspriteX:
    STA a:$0703,Y  ; $D1C4: 99 03 07
    STA a:$070F,Y  ; $D1C7: 99 0F 07
    CLC  ; $D1CA: 18
    ADC #$08  ; $D1CB: 69 08
    STA a:$0707,Y  ; $D1CD: 99 07 07
    STA a:$070B,Y  ; $D1D0: 99 0B 07
    RTS  ; $D1D3: 60
