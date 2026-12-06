; Native enemy route decisions; $D2BC-$D538
; Reads the active enemy work copy/OAM and player position, preserving caller X/Y
; Result in A/$0F: directional button bits and bit 7 jump request
; Terrain code 3 is climbable; route checks also use neighboring cells and grid alignment
; $5C holds forced downward routing; $5E remembers horizontal search direction

ChooseEnemyRoute:
    STX EnemyRouteSavedX
    STY EnemyRouteSavedY
    LDA #$00
    STA $0F
    LDA $5F
    BNE Loc_B00_D2DA
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BNE Loc_B00_D2DD
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE Loc_B00_D2DD

Loc_B00_D2DA:
    JMP ReturnEnemyRoute

Loc_B00_D2DD:
    LDA $5C
    BEQ ChooseEnemyPursuit
    LDA EnemyWorkOam
    CMP #$D0
    BEQ EnemyAtBottomBoundary
    LDA EnemyWorkOam
    AND #$0F
    BNE Loc_B00_D2F8
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #$03
    BNE Loc_B00_D2FF

Loc_B00_D2F8:
    LDA #$04
    STA $0F
    JMP ReturnEnemyRoute

Loc_B00_D2FF:
    LDA #$00
    STA $5C
    JMP ChooseEnemyPursuit

EnemyAtBottomBoundary:
    JSR BeginEnemySinking
    LDA #$00
    STA $0F
    JMP ReturnEnemyRoute

CompareEnemyPlayerRows:
    LDA EnemyWorkOam
    SEC
    SBC a:$0720
    JSR AbsoluteByteMagnitude
    CMP #$02
    RTS

ChooseEnemyPursuit:
    JSR CompareEnemyPlayerRows
    BCC Loc_B00_D324
    JMP ChooseEnemyVerticalPursuit

Loc_B00_D324:
    LDA EnemyWorkX
    CMP a:$0723
    BCC Loc_B00_D371
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ Loc_B00_D338
    CMP #$03
    BNE BeginEnemyForcedDescent

Loc_B00_D338:
    LDA #$02
    STA $0F
    LDA EnemyWorkX
    CMP #$10
    BCC RememberEnemyLeftDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$0F
    LDA ($00),Y
    BNE RememberEnemyLeftDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE RememberEnemyLeftDirection
    LDA EnemyWorkX
    AND #$0F
    BNE RememberEnemyLeftDirection
    LDA #$82
    STA $0F
    LDA #$02
    STA $5B
    LDA #$02
    STA $5A

RememberEnemyLeftDirection:
    LDA #$00
    STA $5E
    JMP ReturnEnemyRoute

Loc_B00_D371:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ Loc_B00_D37E
    CMP #$03
    BNE BeginEnemyForcedDescent

Loc_B00_D37E:
    LDA #$01
    STA $0F
    LDA #$E0
    CMP EnemyWorkX
    BCC RememberEnemyRightDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$11
    LDA ($00),Y
    BNE RememberEnemyRightDirection
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE RememberEnemyRightDirection
    LDA EnemyWorkX
    AND #$0F
    BNE RememberEnemyRightDirection
    LDA #$81
    STA $0F
    LDA #$02
    STA $5B
    LDA #$01
    STA $5A

RememberEnemyRightDirection:
    LDA #$01
    STA $5E
    JMP ReturnEnemyRoute

BeginEnemyForcedDescent:
    LDA #$01
    STA $5C
    LDA #$04
    STA $0F
    JMP ReturnEnemyRoute

ChooseEnemyVerticalPursuit:
    LDA EnemyWorkOam
    CMP a:$0720
    BCC ChooseEnemyDescent
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #$03
    BNE Loc_B00_D40D
    LDA EnemyWorkX
    SEC
    SBC a:$0723
    JSR AbsoluteByteMagnitude
    CMP #$10
    BCC AlignEnemyForClimb
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BEQ ChooseEnemyClimbUp
    CMP #$03
    BEQ AlignEnemyForClimb
    LDA #$01
    STA $5C
    LDA #$04
    STA $0F
    JMP ReturnEnemyRoute

AlignEnemyForClimb:
    LDA EnemyWorkX
    CLC
    ADC #$08
    AND #$F0
    TAX
    LDY EnemyWorkOam
    JSR SetEnemyWorkPosition

ChooseEnemyClimbUp:
    LDA #$08
    STA $0F
    JMP ReturnEnemyRoute

Loc_B00_D40D:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    CMP #$03
    BNE ChooseEnemyHorizontalSearch
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #$03
    BEQ ChooseEnemyHorizontalSearch
    LDA PlayerAirborne
    BEQ Loc_B00_D42A
    JMP Loc_B00_D324

Loc_B00_D42A:
    LDA EnemyWorkX
    AND #$0F
    BNE ChooseEnemyHorizontalSearch
    LDA #$00
    STA $5B
    LDA #$08
    STA $5A
    LDA #$8E
    JSR SetEnemyWorkTiles
    LDA #$80
    STA $0F
    JMP ReturnEnemyRoute

ChooseEnemyDescent:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #$03
    BNE Loc_B00_D463
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ Loc_B00_D45C
    CMP #$03
    BNE ChooseEnemyHorizontalSearch

Loc_B00_D45C:
    LDA #$04
    STA $0F
    JMP ReturnEnemyRoute

Loc_B00_D463:
    LDA EnemyWorkX
    AND #$0F
    BNE ChooseEnemyHorizontalSearch
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #$03
    BNE ChooseEnemyHorizontalSearch
    LDA #$04
    STA $0F
    JMP ReturnEnemyRoute

ChooseEnemyHorizontalSearch:
    LDA $5E
    BNE SearchEnemyRight
    LDA #$02
    STA $0F
    LDA EnemyWorkX
    CMP #$08
    BCS Loc_B00_D48C
    JMP ReverseEnemySearchDirection

Loc_B00_D48C:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$0F
    LDA ($00),Y
    BNE Loc_B00_D4B4
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE Loc_B00_D4B4
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D4C7
    LDA #$82
    STA $0F
    LDA #$02
    STA $5B
    LDA #$02
    STA $5A

Loc_B00_D4B4:
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D4C7
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorLeftCell
    BEQ Loc_B00_D4C7
    CMP #$03
    BNE ReverseEnemySearchDirection

Loc_B00_D4C7:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F0
    TAY
    JSR SetEnemyWorkPosition
    JMP ReturnEnemyRoute

ReverseEnemySearchDirection:
    LDA $5E
    EOR #$01
    STA $5E
    JMP ReturnEnemyRoute

SearchEnemyRight:
    LDA #$01
    STA $0F
    LDA EnemyWorkX
    CMP #$E8
    BCC Loc_B00_D4EA
    JMP ReverseEnemySearchDirection

Loc_B00_D4EA:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$11
    LDA ($00),Y
    BNE Loc_B00_D512
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE Loc_B00_D512
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D525
    LDA #$81
    STA $0F
    LDA #$02
    STA $5B
    LDA #$01
    STA $5A

Loc_B00_D512:
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D525
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorRightCell
    BEQ Loc_B00_D525
    CMP #$03
    BNE ReverseEnemySearchDirection

Loc_B00_D525:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F0
    TAY
    JSR SetEnemyWorkPosition
    JMP ReturnEnemyRoute

ReturnEnemyRoute:
    LDX EnemyRouteSavedX
    LDY EnemyRouteSavedY
    LDA $0F
    RTS
