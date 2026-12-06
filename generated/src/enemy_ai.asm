; Native enemy route decisions; $D2BC-$D538
; Reads the active enemy work copy/OAM and player position, preserving caller X/Y
; Result in A/$0F: directional button bits and bit 7 jump request
; Terrain code 3 is climbable; route checks also use neighboring cells and grid alignment
; $5C holds forced downward routing; $5E remembers horizontal search direction

ChooseEnemyRoute:
    STX $C0  ; $D2BC: 86 C0
    STY $C1  ; $D2BE: 84 C1
    LDA #$00  ; $D2C0: A9 00
    STA $0F  ; $D2C2: 85 0F
    LDA $5F  ; $D2C4: A5 5F
    BNE Loc_B00_D2DA  ; $D2C6: D0 12
    LDX EnemyWorkX  ; $D2C8: A6 D3
    LDY EnemyWorkOam  ; $D2CA: A4 D0
    JSR ReadCenteredBodyCell  ; $D2CC: 20 7B E0
    BNE Loc_B00_D2DD  ; $D2CF: D0 0C
    LDX EnemyWorkX  ; $D2D1: A6 D3
    LDY EnemyWorkOam  ; $D2D3: A4 D0
    JSR ReadCenteredSupportCell  ; $D2D5: 20 42 E0
    BNE Loc_B00_D2DD  ; $D2D8: D0 03

Loc_B00_D2DA:
    JMP ReturnEnemyRoute  ; $D2DA: 4C 32 D5

Loc_B00_D2DD:
    LDA $5C  ; $D2DD: A5 5C
    BEQ ChooseEnemyPursuit  ; $D2DF: F0 3B
    LDA EnemyWorkOam  ; $D2E1: A5 D0
    CMP #$D0  ; $D2E3: C9 D0
    BEQ EnemyAtBottomBoundary  ; $D2E5: F0 1F
    LDA EnemyWorkOam  ; $D2E7: A5 D0
    AND #$0F  ; $D2E9: 29 0F
    BNE Loc_B00_D2F8  ; $D2EB: D0 0B
    LDX EnemyWorkX  ; $D2ED: A6 D3
    LDY EnemyWorkOam  ; $D2EF: A4 D0
    JSR ReadCenteredSupportCell  ; $D2F1: 20 42 E0
    CMP #$03  ; $D2F4: C9 03
    BNE Loc_B00_D2FF  ; $D2F6: D0 07

Loc_B00_D2F8:
    LDA #$04  ; $D2F8: A9 04
    STA $0F  ; $D2FA: 85 0F
    JMP ReturnEnemyRoute  ; $D2FC: 4C 32 D5

Loc_B00_D2FF:
    LDA #$00  ; $D2FF: A9 00
    STA $5C  ; $D301: 85 5C
    JMP ChooseEnemyPursuit  ; $D303: 4C 1C D3

EnemyAtBottomBoundary:
    JSR BeginEnemySinking  ; $D306: 20 46 D8
    LDA #$00  ; $D309: A9 00
    STA $0F  ; $D30B: 85 0F
    JMP ReturnEnemyRoute  ; $D30D: 4C 32 D5

CompareEnemyPlayerRows:
    LDA EnemyWorkOam  ; $D310: A5 D0
    SEC  ; $D312: 38
    SBC a:$0720  ; $D313: ED 20 07
    JSR AbsoluteByteMagnitude  ; $D316: 20 A1 D2
    CMP #$02  ; $D319: C9 02
    RTS  ; $D31B: 60

ChooseEnemyPursuit:
    JSR CompareEnemyPlayerRows  ; $D31C: 20 10 D3
    BCC Loc_B00_D324  ; $D31F: 90 03
    JMP ChooseEnemyVerticalPursuit  ; $D321: 4C C2 D3

Loc_B00_D324:
    LDA EnemyWorkX  ; $D324: A5 D3
    CMP a:$0723  ; $D326: CD 23 07
    BCC Loc_B00_D371  ; $D329: 90 46
    LDX EnemyWorkX  ; $D32B: A6 D3
    LDY EnemyWorkOam  ; $D32D: A4 D0
    JSR ReadCenteredBodyCell  ; $D32F: 20 7B E0
    BEQ Loc_B00_D338  ; $D332: F0 04
    CMP #$03  ; $D334: C9 03
    BNE BeginEnemyForcedDescent  ; $D336: D0 7F

Loc_B00_D338:
    LDA #$02  ; $D338: A9 02
    STA $0F  ; $D33A: 85 0F
    LDA EnemyWorkX  ; $D33C: A5 D3
    CMP #$10  ; $D33E: C9 10
    BCC RememberEnemyLeftDirection  ; $D340: 90 28
    LDX EnemyWorkX  ; $D342: A6 D3
    LDY EnemyWorkOam  ; $D344: A4 D0
    JSR ReadCenteredSupportCell  ; $D346: 20 42 E0
    LDY #$0F  ; $D349: A0 0F
    LDA ($00),Y  ; $D34B: B1 00
    BNE RememberEnemyLeftDirection  ; $D34D: D0 1B
    LDX EnemyWorkX  ; $D34F: A6 D3
    LDY EnemyWorkOam  ; $D351: A4 D0
    JSR ReadActorAboveCell  ; $D353: 20 AB E0
    BNE RememberEnemyLeftDirection  ; $D356: D0 12
    LDA EnemyWorkX  ; $D358: A5 D3
    AND #$0F  ; $D35A: 29 0F
    BNE RememberEnemyLeftDirection  ; $D35C: D0 0C
    LDA #$82  ; $D35E: A9 82
    STA $0F  ; $D360: 85 0F
    LDA #$02  ; $D362: A9 02
    STA $5B  ; $D364: 85 5B
    LDA #$02  ; $D366: A9 02
    STA $5A  ; $D368: 85 5A

RememberEnemyLeftDirection:
    LDA #$00  ; $D36A: A9 00
    STA $5E  ; $D36C: 85 5E
    JMP ReturnEnemyRoute  ; $D36E: 4C 32 D5

Loc_B00_D371:
    LDX EnemyWorkX  ; $D371: A6 D3
    LDY EnemyWorkOam  ; $D373: A4 D0
    JSR ReadCenteredBodyCell  ; $D375: 20 7B E0
    BEQ Loc_B00_D37E  ; $D378: F0 04
    CMP #$03  ; $D37A: C9 03
    BNE BeginEnemyForcedDescent  ; $D37C: D0 39

Loc_B00_D37E:
    LDA #$01  ; $D37E: A9 01
    STA $0F  ; $D380: 85 0F
    LDA #$E0  ; $D382: A9 E0
    CMP EnemyWorkX  ; $D384: C5 D3
    BCC RememberEnemyRightDirection  ; $D386: 90 28
    LDX EnemyWorkX  ; $D388: A6 D3
    LDY EnemyWorkOam  ; $D38A: A4 D0
    JSR ReadCenteredSupportCell  ; $D38C: 20 42 E0
    LDY #$11  ; $D38F: A0 11
    LDA ($00),Y  ; $D391: B1 00
    BNE RememberEnemyRightDirection  ; $D393: D0 1B
    LDX EnemyWorkX  ; $D395: A6 D3
    LDY EnemyWorkOam  ; $D397: A4 D0
    JSR ReadActorAboveCell  ; $D399: 20 AB E0
    BNE RememberEnemyRightDirection  ; $D39C: D0 12
    LDA EnemyWorkX  ; $D39E: A5 D3
    AND #$0F  ; $D3A0: 29 0F
    BNE RememberEnemyRightDirection  ; $D3A2: D0 0C
    LDA #$81  ; $D3A4: A9 81
    STA $0F  ; $D3A6: 85 0F
    LDA #$02  ; $D3A8: A9 02
    STA $5B  ; $D3AA: 85 5B
    LDA #$01  ; $D3AC: A9 01
    STA $5A  ; $D3AE: 85 5A

RememberEnemyRightDirection:
    LDA #$01  ; $D3B0: A9 01
    STA $5E  ; $D3B2: 85 5E
    JMP ReturnEnemyRoute  ; $D3B4: 4C 32 D5

BeginEnemyForcedDescent:
    LDA #$01  ; $D3B7: A9 01
    STA $5C  ; $D3B9: 85 5C
    LDA #$04  ; $D3BB: A9 04
    STA $0F  ; $D3BD: 85 0F
    JMP ReturnEnemyRoute  ; $D3BF: 4C 32 D5

ChooseEnemyVerticalPursuit:
    LDA EnemyWorkOam  ; $D3C2: A5 D0
    CMP a:$0720  ; $D3C4: CD 20 07
    BCC ChooseEnemyDescent  ; $D3C7: 90 7B
    LDX EnemyWorkX  ; $D3C9: A6 D3
    LDY EnemyWorkOam  ; $D3CB: A4 D0
    JSR ReadCenteredBodyCell  ; $D3CD: 20 7B E0
    CMP #$03  ; $D3D0: C9 03
    BNE Loc_B00_D40D  ; $D3D2: D0 39
    LDA EnemyWorkX  ; $D3D4: A5 D3
    SEC  ; $D3D6: 38
    SBC a:$0723  ; $D3D7: ED 23 07
    JSR AbsoluteByteMagnitude  ; $D3DA: 20 A1 D2
    CMP #$10  ; $D3DD: C9 10
    BCC AlignEnemyForClimb  ; $D3DF: 90 18
    LDX EnemyWorkX  ; $D3E1: A6 D3
    LDY EnemyWorkOam  ; $D3E3: A4 D0
    JSR ReadActorAboveCell  ; $D3E5: 20 AB E0
    BEQ ChooseEnemyClimbUp  ; $D3E8: F0 1C
    CMP #$03  ; $D3EA: C9 03
    BEQ AlignEnemyForClimb  ; $D3EC: F0 0B
    LDA #$01  ; $D3EE: A9 01
    STA $5C  ; $D3F0: 85 5C
    LDA #$04  ; $D3F2: A9 04
    STA $0F  ; $D3F4: 85 0F
    JMP ReturnEnemyRoute  ; $D3F6: 4C 32 D5

AlignEnemyForClimb:
    LDA EnemyWorkX  ; $D3F9: A5 D3
    CLC  ; $D3FB: 18
    ADC #$08  ; $D3FC: 69 08
    AND #$F0  ; $D3FE: 29 F0
    TAX  ; $D400: AA
    LDY EnemyWorkOam  ; $D401: A4 D0
    JSR SetEnemyWorkPosition  ; $D403: 20 61 DA

ChooseEnemyClimbUp:
    LDA #$08  ; $D406: A9 08
    STA $0F  ; $D408: 85 0F
    JMP ReturnEnemyRoute  ; $D40A: 4C 32 D5

Loc_B00_D40D:
    LDX EnemyWorkX  ; $D40D: A6 D3
    LDY EnemyWorkOam  ; $D40F: A4 D0
    JSR ReadActorAboveCell  ; $D411: 20 AB E0
    CMP #$03  ; $D414: C9 03
    BNE ChooseEnemyHorizontalSearch  ; $D416: D0 63
    LDX EnemyWorkX  ; $D418: A6 D3
    LDY EnemyWorkOam  ; $D41A: A4 D0
    JSR ReadCenteredSupportCell  ; $D41C: 20 42 E0
    CMP #$03  ; $D41F: C9 03
    BEQ ChooseEnemyHorizontalSearch  ; $D421: F0 58
    LDA PlayerAirborne  ; $D423: A5 50
    BEQ Loc_B00_D42A  ; $D425: F0 03
    JMP Loc_B00_D324  ; $D427: 4C 24 D3

Loc_B00_D42A:
    LDA EnemyWorkX  ; $D42A: A5 D3
    AND #$0F  ; $D42C: 29 0F
    BNE ChooseEnemyHorizontalSearch  ; $D42E: D0 4B
    LDA #$00  ; $D430: A9 00
    STA $5B  ; $D432: 85 5B
    LDA #$08  ; $D434: A9 08
    STA $5A  ; $D436: 85 5A
    LDA #$8E  ; $D438: A9 8E
    JSR SetEnemyWorkTiles  ; $D43A: 20 45 DA
    LDA #$80  ; $D43D: A9 80
    STA $0F  ; $D43F: 85 0F
    JMP ReturnEnemyRoute  ; $D441: 4C 32 D5

ChooseEnemyDescent:
    LDX EnemyWorkX  ; $D444: A6 D3
    LDY EnemyWorkOam  ; $D446: A4 D0
    JSR ReadCenteredBodyCell  ; $D448: 20 7B E0
    CMP #$03  ; $D44B: C9 03
    BNE Loc_B00_D463  ; $D44D: D0 14
    LDX EnemyWorkX  ; $D44F: A6 D3
    LDY EnemyWorkOam  ; $D451: A4 D0
    JSR ReadCenteredSupportCell  ; $D453: 20 42 E0
    BEQ Loc_B00_D45C  ; $D456: F0 04
    CMP #$03  ; $D458: C9 03
    BNE ChooseEnemyHorizontalSearch  ; $D45A: D0 1F

Loc_B00_D45C:
    LDA #$04  ; $D45C: A9 04
    STA $0F  ; $D45E: 85 0F
    JMP ReturnEnemyRoute  ; $D460: 4C 32 D5

Loc_B00_D463:
    LDA EnemyWorkX  ; $D463: A5 D3
    AND #$0F  ; $D465: 29 0F
    BNE ChooseEnemyHorizontalSearch  ; $D467: D0 12
    LDX EnemyWorkX  ; $D469: A6 D3
    LDY EnemyWorkOam  ; $D46B: A4 D0
    JSR ReadCenteredSupportCell  ; $D46D: 20 42 E0
    CMP #$03  ; $D470: C9 03
    BNE ChooseEnemyHorizontalSearch  ; $D472: D0 07
    LDA #$04  ; $D474: A9 04
    STA $0F  ; $D476: 85 0F
    JMP ReturnEnemyRoute  ; $D478: 4C 32 D5

ChooseEnemyHorizontalSearch:
    LDA $5E  ; $D47B: A5 5E
    BNE SearchEnemyRight  ; $D47D: D0 5E
    LDA #$02  ; $D47F: A9 02
    STA $0F  ; $D481: 85 0F
    LDA EnemyWorkX  ; $D483: A5 D3
    CMP #$08  ; $D485: C9 08
    BCS Loc_B00_D48C  ; $D487: B0 03
    JMP ReverseEnemySearchDirection  ; $D489: 4C D4 D4

Loc_B00_D48C:
    LDX EnemyWorkX  ; $D48C: A6 D3
    LDY EnemyWorkOam  ; $D48E: A4 D0
    JSR ReadCenteredSupportCell  ; $D490: 20 42 E0
    LDY #$0F  ; $D493: A0 0F
    LDA ($00),Y  ; $D495: B1 00
    BNE Loc_B00_D4B4  ; $D497: D0 1B
    LDX EnemyWorkX  ; $D499: A6 D3
    LDY EnemyWorkOam  ; $D49B: A4 D0
    JSR ReadActorAboveCell  ; $D49D: 20 AB E0
    BNE Loc_B00_D4B4  ; $D4A0: D0 12
    LDA EnemyWorkX  ; $D4A2: A5 D3
    AND #$0F  ; $D4A4: 29 0F
    BNE Loc_B00_D4C7  ; $D4A6: D0 1F
    LDA #$82  ; $D4A8: A9 82
    STA $0F  ; $D4AA: 85 0F
    LDA #$02  ; $D4AC: A9 02
    STA $5B  ; $D4AE: 85 5B
    LDA #$02  ; $D4B0: A9 02
    STA $5A  ; $D4B2: 85 5A

Loc_B00_D4B4:
    LDA EnemyWorkX  ; $D4B4: A5 D3
    AND #$0F  ; $D4B6: 29 0F
    BNE Loc_B00_D4C7  ; $D4B8: D0 0D
    LDX EnemyWorkX  ; $D4BA: A6 D3
    LDY EnemyWorkOam  ; $D4BC: A4 D0
    JSR ReadActorLeftCell  ; $D4BE: 20 BF E0
    BEQ Loc_B00_D4C7  ; $D4C1: F0 04
    CMP #$03  ; $D4C3: C9 03
    BNE ReverseEnemySearchDirection  ; $D4C5: D0 0D

Loc_B00_D4C7:
    LDX EnemyWorkX  ; $D4C7: A6 D3
    LDA EnemyWorkOam  ; $D4C9: A5 D0
    AND #$F0  ; $D4CB: 29 F0
    TAY  ; $D4CD: A8
    JSR SetEnemyWorkPosition  ; $D4CE: 20 61 DA
    JMP ReturnEnemyRoute  ; $D4D1: 4C 32 D5

ReverseEnemySearchDirection:
    LDA $5E  ; $D4D4: A5 5E
    EOR #$01  ; $D4D6: 49 01
    STA $5E  ; $D4D8: 85 5E
    JMP ReturnEnemyRoute  ; $D4DA: 4C 32 D5

SearchEnemyRight:
    LDA #$01  ; $D4DD: A9 01
    STA $0F  ; $D4DF: 85 0F
    LDA EnemyWorkX  ; $D4E1: A5 D3
    CMP #$E8  ; $D4E3: C9 E8
    BCC Loc_B00_D4EA  ; $D4E5: 90 03
    JMP ReverseEnemySearchDirection  ; $D4E7: 4C D4 D4

Loc_B00_D4EA:
    LDX EnemyWorkX  ; $D4EA: A6 D3
    LDY EnemyWorkOam  ; $D4EC: A4 D0
    JSR ReadCenteredSupportCell  ; $D4EE: 20 42 E0
    LDY #$11  ; $D4F1: A0 11
    LDA ($00),Y  ; $D4F3: B1 00
    BNE Loc_B00_D512  ; $D4F5: D0 1B
    LDX EnemyWorkX  ; $D4F7: A6 D3
    LDY EnemyWorkOam  ; $D4F9: A4 D0
    JSR ReadActorAboveCell  ; $D4FB: 20 AB E0
    BNE Loc_B00_D512  ; $D4FE: D0 12
    LDA EnemyWorkX  ; $D500: A5 D3
    AND #$0F  ; $D502: 29 0F
    BNE Loc_B00_D525  ; $D504: D0 1F
    LDA #$81  ; $D506: A9 81
    STA $0F  ; $D508: 85 0F
    LDA #$02  ; $D50A: A9 02
    STA $5B  ; $D50C: 85 5B
    LDA #$01  ; $D50E: A9 01
    STA $5A  ; $D510: 85 5A

Loc_B00_D512:
    LDA EnemyWorkX  ; $D512: A5 D3
    AND #$0F  ; $D514: 29 0F
    BNE Loc_B00_D525  ; $D516: D0 0D
    LDX EnemyWorkX  ; $D518: A6 D3
    LDY EnemyWorkOam  ; $D51A: A4 D0
    JSR ReadActorRightCell  ; $D51C: 20 C7 E0
    BEQ Loc_B00_D525  ; $D51F: F0 04
    CMP #$03  ; $D521: C9 03
    BNE ReverseEnemySearchDirection  ; $D523: D0 AF

Loc_B00_D525:
    LDX EnemyWorkX  ; $D525: A6 D3
    LDA EnemyWorkOam  ; $D527: A5 D0
    AND #$F0  ; $D529: 29 F0
    TAY  ; $D52B: A8
    JSR SetEnemyWorkPosition  ; $D52C: 20 61 DA
    JMP ReturnEnemyRoute  ; $D52F: 4C 32 D5

ReturnEnemyRoute:
    LDX $C0  ; $D532: A6 C0
    LDY $C1  ; $D534: A4 C1
    LDA $0F  ; $D536: A5 0F
    RTS  ; $D538: 60
