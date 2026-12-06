; Zero-page range clear and goal/reward OAM helpers; $CD34-$CD93
; ClearZeroPageRange uses X=start and Y=count; count must be nonzero
; HideMetasprite accepts the OAM byte offset in A

ClearZeroPageRange:
    LDA #$00  ; $CD34: A9 00
    STA $00,X  ; $CD36: 95 00
    INX  ; $CD38: E8
    DEY  ; $CD39: 88
    BNE ClearZeroPageRange  ; $CD3A: D0 F8
    RTS  ; $CD3C: 60

HideMetasprite:
    TAY  ; $CD3D: A8
    LDA #$F8  ; $CD3E: A9 F8
    JSR SetMetaspriteY  ; $CD40: 20 91 D1
    JSR SetMetaspriteTiles  ; $CD43: 20 A1 D1
    JSR SetMetaspriteAttributes  ; $CD46: 20 B7 D1
    JSR SetMetaspriteX  ; $CD49: 20 C4 D1
    RTS  ; $CD4C: 60

DrawGoalMetasprite:
    STX $40  ; $CD4D: 86 40
    STY $42  ; $CD4F: 84 42
    LDY #$80  ; $CD51: A0 80
    LDA $42  ; $CD53: A5 42
    JSR SetMetaspriteY  ; $CD55: 20 91 D1
    LDA #$E0  ; $CD58: A9 E0
    JSR SetMetaspriteTiles  ; $CD5A: 20 A1 D1
    LDA #$21  ; $CD5D: A9 21
    JSR SetMetaspriteAttributes  ; $CD5F: 20 B7 D1
    LDA $40  ; $CD62: A5 40
    JSR SetMetaspriteX  ; $CD64: 20 C4 D1
    RTS  ; $CD67: 60

DrawGoalIndicator:
    STX $40  ; $CD68: 86 40
    STY $42  ; $CD6A: 84 42
    LDY #$70  ; $CD6C: A0 70
    LDA $42  ; $CD6E: A5 42
    JSR SetMetaspriteY  ; $CD70: 20 91 D1
    LDA #$E2  ; $CD73: A9 E2
    JSR SetMetaspriteTiles  ; $CD75: 20 A1 D1
    LDA #$00  ; $CD78: A9 00
    JSR SetMetaspriteAttributes  ; $CD7A: 20 B7 D1
    LDA $40  ; $CD7D: A5 40
    JSR SetMetaspriteX  ; $CD7F: 20 C4 D1
    RTS  ; $CD82: 60

DrawSingleRewardSprite:
    STX a:$071B  ; $CD83: 8E 1B 07
    STY a:$0718  ; $CD86: 8C 18 07
    LDA #$EF  ; $CD89: A9 EF
    STA a:$0719  ; $CD8B: 8D 19 07
    LDA #$01  ; $CD8E: A9 01
    STA a:$071A  ; $CD90: 8D 1A 07
    RTS  ; $CD93: 60
