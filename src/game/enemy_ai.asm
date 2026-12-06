; Native enemy route decisions; $D2BC-$D538
; Reads the active enemy work copy/OAM and player position, preserving caller X/Y
; Result in A/EnemyRouteButtons: direction bits and bit 7 jump request
; X/Y are restored; shared cell-query scratch is clobbered
; Route selection may update direction, speed, forced descent and search side
; Terrain code 3 is climbable; route checks also use neighboring cells and grid alignment
; $5C holds forced downward routing; $5E remembers horizontal search direction

ChooseEnemyRoute:
    STX EnemyRouteSavedX
    STY EnemyRouteSavedY
    LDA #$00
    STA EnemyRouteButtons
    LDA EnemyLifeState
    BNE StopEnemyRouting
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BNE CheckEnemyForcedRoute
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BNE CheckEnemyForcedRoute

StopEnemyRouting:
    JMP ReturnEnemyRoute

CheckEnemyForcedRoute:
    LDA EnemyForcedDescent
    BEQ ChooseEnemyPursuit
    LDA EnemyWorkOam
    CMP #$D0
    BEQ EnemyAtBottomBoundary
    LDA EnemyWorkOam
    AND #$0F
    BNE KeepEnemyDescending
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    CMP #TerrainLadder
    BNE ClearEnemyForcedDescent

KeepEnemyDescending:
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

ClearEnemyForcedDescent:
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
    BCC CompareEnemyHorizontalPosition
    JMP ChooseEnemyVerticalPursuit

CompareEnemyHorizontalPosition:
    LDA EnemyWorkX
    CMP a:PlayerOamX
    BCC SeekEnemyRight
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ SeekEnemyLeft
    CMP #TerrainLadder
    BNE BeginEnemyForcedDescent

SeekEnemyLeft:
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

SeekEnemyRight:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredBodyCell
    BEQ ChooseEnemyRightRoute
    CMP #TerrainLadder
    BNE BeginEnemyForcedDescent

ChooseEnemyRightRoute:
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
    BNE CheckEnemyLadderAbove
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

CheckEnemyLadderAbove:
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
    BEQ StartEnemyClimbJump
    JMP CompareEnemyHorizontalPosition

StartEnemyClimbJump:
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
    BNE CheckEnemyAlignedDescent
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    BEQ ChooseEnemyDownRoute
    CMP #TerrainLadder
    BNE ChooseEnemyHorizontalSearch

ChooseEnemyDownRoute:
    LDA #RouteDown
    STA EnemyRouteButtons
    JMP ReturnEnemyRoute

CheckEnemyAlignedDescent:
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
    BCS ProbeEnemySearchLeft
    JMP ReverseEnemySearchDirection

ProbeEnemySearchLeft:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$0F
    LDA ($00),Y
    BNE CheckEnemyLeftObstruction
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE CheckEnemyLeftObstruction
    LDA EnemyWorkX
    AND #$0F
    BNE AlignEnemySearchLeft
    LDA #(RouteJump|RouteLeft)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$02
    STA EnemyDirection

CheckEnemyLeftObstruction:
    LDA EnemyWorkX
    AND #$0F
    BNE AlignEnemySearchLeft
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorLeftCell
    BEQ AlignEnemySearchLeft
    CMP #TerrainLadder
    BNE ReverseEnemySearchDirection

AlignEnemySearchLeft:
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
    BCC ProbeEnemySearchRight
    JMP ReverseEnemySearchDirection

ProbeEnemySearchRight:
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadCenteredSupportCell
    LDY #$11
    LDA ($00),Y
    BNE CheckEnemyRightObstruction
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorAboveCell
    BNE CheckEnemyRightObstruction
    LDA EnemyWorkX
    AND #$0F
    BNE AlignEnemySearchRight
    LDA #(RouteJump|RouteRight)
    STA EnemyRouteButtons
    LDA #$02
    STA EnemyHorizontalSpeed
    LDA #$01
    STA EnemyDirection

CheckEnemyRightObstruction:
    LDA EnemyWorkX
    AND #$0F
    BNE AlignEnemySearchRight
    LDX EnemyWorkX
    LDY EnemyWorkOam
    JSR ReadActorRightCell
    BEQ AlignEnemySearchRight
    CMP #TerrainLadder
    BNE ReverseEnemySearchDirection

AlignEnemySearchRight:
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
