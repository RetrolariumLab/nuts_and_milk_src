; Native enemy route decisions; $D2BC-$D538
; Reads the active enemy work copy/OAM and player position, preserving caller X/Y
; Result in A/$0F: directional button bits and bit 7 jump request
; Terrain code 3 is climbable; route checks also use neighboring cells and grid alignment
; $5C holds forced downward routing; $5E remembers horizontal search direction

ChooseEnemyRoute:
    STX EnemyRouteSavedX
    STY EnemyRouteSavedY
    LDA #$00
    STA EnemyRouteButtons
    LDA EnemyLifeState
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
    LDA EnemyForcedDescent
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
    CMP #TerrainLadder
    BNE Loc_B00_D2FF

Loc_B00_D2F8:
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

Loc_B00_D2FF:
    LDA #$00
    STA EnemyForcedDescent
    JMP ChooseEnemyPursuit

EnemyAtBottomBoundary:
    JSR BeginEnemySinking
    LDA #$00
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

CompareEnemyPlayerRows:
    LDA EnemyWorkOam
    SEC
    SBC a:PlayerOamY
    JSR AbsoluteByteMagnitude
    CMP #$02
    RTS

ChooseEnemyPursuit:
    JSR CompareEnemyPlayerRows
    BCC Loc_B00_D324
    JMP ChooseEnemyVerticalPursuit

Loc_B00_D324:
    LDA EnemyWorkX
    CMP a:PlayerOamX
    BCC Loc_B00_D371
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ Loc_B00_D338
    CMP #TerrainLadder
    BNE BeginEnemyForcedDescent

Loc_B00_D338:
    LDA #RouteLeft
    STA EnemyRouteButtons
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
    LDA #(RouteJump|RouteLeft)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$02
    STA EnemyDirection

RememberEnemyLeftDirection:
    LDA #$00
    STA EnemySearchDirection
    JMP ReturnEnemyRoute

Loc_B00_D371:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ Loc_B00_D37E
    CMP #TerrainLadder
    BNE BeginEnemyForcedDescent

Loc_B00_D37E:
    LDA #RouteRight
    STA EnemyRouteButtons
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
    LDA #(RouteJump|RouteRight)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$01
    STA EnemyDirection

RememberEnemyRightDirection:
    LDA #$01
    STA EnemySearchDirection
    JMP ReturnEnemyRoute

BeginEnemyForcedDescent:
    LDA #$01
    STA EnemyForcedDescent
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

ChooseEnemyVerticalPursuit:
    LDA EnemyWorkOam
    CMP a:PlayerOamY
    BCC ChooseEnemyDescent
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #TerrainLadder
    BNE Loc_B00_D40D
    LDA EnemyWorkX
    SEC
    SBC a:PlayerOamX
    JSR AbsoluteByteMagnitude
    CMP #$10
    BCC AlignEnemyForClimb
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BEQ ChooseEnemyClimbUp
    CMP #TerrainLadder
    BEQ AlignEnemyForClimb
    LDA #$01
    STA EnemyForcedDescent
    LDA #RouteDown
    STA EnemyRouteButtons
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
    LDA #RouteUp
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

Loc_B00_D40D:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    CMP #TerrainLadder
    BNE ChooseEnemyHorizontalSearch
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #TerrainLadder
    BEQ ChooseEnemyHorizontalSearch
    LDA PlayerAirborne
    BEQ Loc_B00_D42A
    JMP Loc_B00_D324

Loc_B00_D42A:
    LDA EnemyWorkX
    AND #$0F
    BNE ChooseEnemyHorizontalSearch
    LDA #$00
    STA EnemyHorizontalSpeed
    LDA #$08
    STA EnemyDirection
    LDA #$8E
    JSR SetEnemyWorkTiles
    LDA #RouteJump
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

ChooseEnemyDescent:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    CMP #TerrainLadder
    BNE Loc_B00_D463
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ Loc_B00_D45C
    CMP #TerrainLadder
    BNE ChooseEnemyHorizontalSearch

Loc_B00_D45C:
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

Loc_B00_D463:
    LDA EnemyWorkX
    AND #$0F
    BNE ChooseEnemyHorizontalSearch
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #TerrainLadder
    BNE ChooseEnemyHorizontalSearch
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

ChooseEnemyHorizontalSearch:
    LDA EnemySearchDirection
    BNE SearchEnemyRight
    LDA #RouteLeft
    STA EnemyRouteButtons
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
    LDA #(RouteJump|RouteLeft)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$02
    STA EnemyDirection

Loc_B00_D4B4:
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D4C7
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorLeftCell
    BEQ Loc_B00_D4C7
    CMP #TerrainLadder
    BNE ReverseEnemySearchDirection

Loc_B00_D4C7:
    LDX EnemyWorkX
    LDA EnemyWorkOam
    AND #$F0
    TAY
    JSR SetEnemyWorkPosition
    JMP ReturnEnemyRoute

ReverseEnemySearchDirection:
    LDA EnemySearchDirection
    EOR #$01
    STA EnemySearchDirection
    JMP ReturnEnemyRoute

SearchEnemyRight:
    LDA #RouteRight
    STA EnemyRouteButtons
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
    LDA #(RouteJump|RouteRight)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$01
    STA EnemyDirection

Loc_B00_D512:
    LDA EnemyWorkX
    AND #$0F
    BNE Loc_B00_D525
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorRightCell
    BEQ Loc_B00_D525
    CMP #TerrainLadder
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
    LDA EnemyRouteButtons
    RTS
