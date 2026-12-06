; Zero-page range clear and goal/reward OAM helpers; $CD34-$CD93
; ClearZeroPageRange uses X=start and Y=count; count must be nonzero
; HideMetasprite accepts the OAM byte offset in A

ClearZeroPageRange:
    LDA #$00
    STA $00,X
    INX
    DEY
    BNE ClearZeroPageRange
    RTS

HideMetasprite:
    TAY
    LDA #$F8
    JSR SetMetaspriteY
    JSR SetMetaspriteTiles
    JSR SetMetaspriteAttributes
    JSR SetMetaspriteX
    RTS

DrawGoalMetasprite:
    STX $40
    STY $42
    LDY #$80
    LDA $42
    JSR SetMetaspriteY
    LDA #$E0
    JSR SetMetaspriteTiles
    LDA #$21
    JSR SetMetaspriteAttributes
    LDA $40
    JSR SetMetaspriteX
    RTS

DrawGoalIndicator:
    STX $40
    STY $42
    LDY #$70
    LDA $42
    JSR SetMetaspriteY
    LDA #$E2
    JSR SetMetaspriteTiles
    LDA #$00
    JSR SetMetaspriteAttributes
    LDA $40
    JSR SetMetaspriteX
    RTS

DrawSingleRewardSprite:
    STX a:$071B
    STY a:$0718
    LDA #$EF
    STA a:$0719
    LDA #$01
    STA a:$071A
    RTS
