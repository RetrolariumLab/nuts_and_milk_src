; Three enemy state records, collisions, motion and work-OAM setters; $D539-$DA79
; Each native slot is eight state bytes at $60/$68/$70, copied through $58-$5F
; A sixteen-byte OAM work record at $D0 is copied from/to OAM $40/$50/$60
; Normal enemies update every third frame; round-clear poses use the half-rate phase
; State $5F distinguishes normal, timed disabled/sinking and hit/fall handling
; Shared work bytes have phase-dependent roles outside this module

ResetEnemyStates:
    LDX #$58  ; $D539: A2 58
    LDY #$20  ; $D53B: A0 20
    JSR ClearZeroPageRange  ; $D53D: 20 34 CD
    LDA #$00  ; $D540: A9 00
    STA EnemyThirdRatePhase  ; $D542: 85 9B
    RTS  ; $D544: 60

HideBonusEnemyTiles:
    LDA BonusModeStep  ; $D545: A5 8F
    BEQ BonusEnemyTilesReturn  ; $D547: F0 15
    LDA #$60  ; $D549: A9 60
    LDY #$40  ; $D54B: A0 40
    JSR SetMetaspriteTiles  ; $D54D: 20 A1 D1
    LDA #$60  ; $D550: A9 60
    LDY #$50  ; $D552: A0 50
    JSR SetMetaspriteTiles  ; $D554: 20 A1 D1
    LDA #$60  ; $D557: A9 60
    LDY #$60  ; $D559: A0 60
    JSR SetMetaspriteTiles  ; $D55B: 20 A1 D1

BonusEnemyTilesReturn:
    RTS  ; $D55E: 60

UpdateAllEnemies:
    LDA RoundComplete  ; $D55F: A5 E5
    BEQ AdvanceEnemyThirdRatePhase  ; $D561: F0 05
    LDA PlayerHalfRatePhase  ; $D563: A5 9A
    BEQ SelectEnemyStateArray  ; $D565: F0 11
    RTS  ; $D567: 60

AdvanceEnemyThirdRatePhase:
    LDA EnemyThirdRatePhase  ; $D568: A5 9B
    CLC  ; $D56A: 18
    ADC #$01  ; $D56B: 69 01
    STA EnemyThirdRatePhase  ; $D56D: 85 9B
    CMP #$03  ; $D56F: C9 03
    BEQ ResetEnemyThirdRatePhase  ; $D571: F0 01
    RTS  ; $D573: 60

ResetEnemyThirdRatePhase:
    LDA #$00  ; $D574: A9 00
    STA EnemyThirdRatePhase  ; $D576: 85 9B

SelectEnemyStateArray:
    LDA #$60  ; $D578: A9 60
    STA $06  ; $D57A: 85 06
    LDA #$00  ; $D57C: A9 00
    STA $07  ; $D57E: 85 07
    LDA #$40  ; $D580: A9 40
    STA $08  ; $D582: 85 08
    LDA #$07  ; $D584: A9 07
    STA $09  ; $D586: 85 09
    LDA #$00  ; $D588: A9 00
    STA $0D  ; $D58A: 85 0D
    LDA StageEnemyCount  ; $D58C: A5 2B
    STA $49  ; $D58E: 85 49
    LDA #$00  ; $D590: A9 00
    STA $E7  ; $D592: 85 E7

UpdateNextEnemySlot:
    LDX #$00  ; $D594: A2 00
    LDY #$00  ; $D596: A0 00

CopyEnemyStateToWork:
    LDA ($06),Y  ; $D598: B1 06
    STA $58,X  ; $D59A: 95 58
    INY  ; $D59C: C8
    INX  ; $D59D: E8
    CPY #$08  ; $D59E: C0 08
    BNE CopyEnemyStateToWork  ; $D5A0: D0 F6
    LDY #$00  ; $D5A2: A0 00

CopyEnemyOamToWork:
    LDA ($08),Y  ; $D5A4: B1 08
    STA a:EnemyWorkOam,Y  ; $D5A6: 99 D0 00
    INY  ; $D5A9: C8
    CPY #$10  ; $D5AA: C0 10
    BNE CopyEnemyOamToWork  ; $D5AC: D0 F6
    LDA EnemyWorkX  ; $D5AE: A5 D3
    STA $C2  ; $D5B0: 85 C2
    LDA EnemyWorkOam  ; $D5B2: A5 D0
    STA $C3  ; $D5B4: 85 C3
    JSR UpdateOneEnemyMotion  ; $D5B6: 20 F4 D6
    JSR CheckEnemyPairCollision  ; $D5B9: 20 79 D6
    JSR CheckEnemyPlayerCollision  ; $D5BC: 20 47 D6
    JSR CheckPlayerOverEnemyReward  ; $D5BF: 20 F3 D5
    LDX #$00  ; $D5C2: A2 00
    LDY #$00  ; $D5C4: A0 00

CopyEnemyStateFromWork:
    LDA $58,X  ; $D5C6: B5 58
    STA ($06),Y  ; $D5C8: 91 06
    INY  ; $D5CA: C8
    INX  ; $D5CB: E8
    CPY #$08  ; $D5CC: C0 08
    BNE CopyEnemyStateFromWork  ; $D5CE: D0 F6
    LDY #$00  ; $D5D0: A0 00

CopyEnemyOamFromWork:
    LDA a:EnemyWorkOam,Y  ; $D5D2: B9 D0 00
    STA ($08),Y  ; $D5D5: 91 08
    INY  ; $D5D7: C8
    CPY #$10  ; $D5D8: C0 10
    BNE CopyEnemyOamFromWork  ; $D5DA: D0 F6
    LDA $06  ; $D5DC: A5 06
    CLC  ; $D5DE: 18
    ADC #$08  ; $D5DF: 69 08
    STA $06  ; $D5E1: 85 06
    LDA $08  ; $D5E3: A5 08
    CLC  ; $D5E5: 18
    ADC #$10  ; $D5E6: 69 10
    STA $08  ; $D5E8: 85 08
    INC $0D  ; $D5EA: E6 0D
    INC $0D  ; $D5EC: E6 0D
    DEC $49  ; $D5EE: C6 49
    BNE UpdateNextEnemySlot  ; $D5F0: D0 A2
    RTS  ; $D5F2: 60

CheckPlayerOverEnemyReward:
    LDA $5F  ; $D5F3: A5 5F
    ORA PlayerDeathState  ; $D5F5: 05 57
    BNE EnemyRewardReturn  ; $D5F7: D0 4D
    LDA PlayerAirborne  ; $D5F9: A5 50
    BEQ EnemyRewardReturn  ; $D5FB: F0 49
    LDA $8C  ; $D5FD: A5 8C
    BNE EnemyRewardReturn  ; $D5FF: D0 45
    LDA EnemyWorkX  ; $D601: A5 D3
    SEC  ; $D603: 38
    SBC a:$0723  ; $D604: ED 23 07
    JSR AbsoluteByteMagnitude  ; $D607: 20 A1 D2
    TAX  ; $D60A: AA
    LDA EnemyWorkOam  ; $D60B: A5 D0
    SEC  ; $D60D: 38
    SBC a:$0720  ; $D60E: ED 20 07
    SEC  ; $D611: 38
    SBC #$10  ; $D612: E9 10
    JSR AbsoluteByteMagnitude  ; $D614: 20 A1 D2
    TAY  ; $D617: A8
    CPX #$0C  ; $D618: E0 0C
    BCS EnemyRewardReturn  ; $D61A: B0 2A
    CPY #$08  ; $D61C: C0 08
    BCS EnemyRewardReturn  ; $D61E: B0 26
    LDX EnemyWorkX  ; $D620: A6 D3
    LDA EnemyWorkOam  ; $D622: A5 D0
    SEC  ; $D624: 38
    SBC #$08  ; $D625: E9 08
    TAY  ; $D627: A8
    JSR SetTransientPairPosition  ; $D628: 20 23 D0
    LDA #$00  ; $D62B: A9 00
    STA a:$0712  ; $D62D: 8D 12 07
    STA a:$0716  ; $D630: 8D 16 07
    LDA #$EA  ; $D633: A9 EA
    JSR SetTransientPairTiles  ; $D635: 20 34 D0
    LDA #$01  ; $D638: A9 01
    STA $8C  ; $D63A: 85 8C
    LDA #$00  ; $D63C: A9 00
    STA $8D  ; $D63E: 85 8D
    JSR PlayRewardOrActorHitEffect  ; $D640: 20 B1 F0
    JSR AddOneScoreUnit  ; $D643: 20 9C C6

EnemyRewardReturn:
    RTS  ; $D646: 60

CheckEnemyPlayerCollision:
    LDA $5F  ; $D647: A5 5F
    ORA PlayerDeathState  ; $D649: 05 57
    BNE EnemyPlayerCollisionReturn  ; $D64B: D0 2B
    LDA EnemyWorkX  ; $D64D: A5 D3
    SEC  ; $D64F: 38
    SBC a:$0723  ; $D650: ED 23 07
    JSR AbsoluteByteMagnitude  ; $D653: 20 A1 D2
    TAX  ; $D656: AA
    LDA EnemyWorkOam  ; $D657: A5 D0
    SEC  ; $D659: 38
    SBC a:$0720  ; $D65A: ED 20 07
    JSR AbsoluteByteMagnitude  ; $D65D: 20 A1 D2
    TAY  ; $D660: A8
    CPX #$0A  ; $D661: E0 0A
    BCS EnemyPlayerCollisionReturn  ; $D663: B0 13
    CPY #$0A  ; $D665: C0 0A
    BCS EnemyPlayerCollisionReturn  ; $D667: B0 0F

BeginPlayerHitFall:
    LDA #$02  ; $D669: A9 02
    STA PlayerDeathState  ; $D66B: 85 57
    LDA #$03  ; $D66D: A9 03
    STA PlayerVerticalMotionIndex  ; $D66F: 85 51
    LDA #$14  ; $D671: A9 14
    STA PlayerDeathCountdown  ; $D673: 85 55
    JSR PlayHitDeathEffect  ; $D675: 20 E8 F0

EnemyPlayerCollisionReturn:
    RTS  ; $D678: 60

CheckEnemyPairCollision:
    LDA $E7  ; $D679: A5 E7
    ORA $5F  ; $D67B: 05 5F
    ORA $58  ; $D67D: 05 58
    BNE EnemyPairCollisionReturn  ; $D67F: D0 69
    LDA #$40  ; $D681: A9 40
    STA $0A  ; $D683: 85 0A
    LDA #$07  ; $D685: A9 07
    STA $0B  ; $D687: 85 0B
    LDA #$60  ; $D689: A9 60
    STA $10  ; $D68B: 85 10
    LDA #$00  ; $D68D: A9 00
    STA $11  ; $D68F: 85 11
    LDA StageEnemyCount  ; $D691: A5 2B
    STA $0C  ; $D693: 85 0C

CompareNextEnemyPair:
    LDA $0C  ; $D695: A5 0C
    CMP $49  ; $D697: C5 49
    BEQ AdvanceEnemyPairCursor  ; $D699: F0 3D
    LDY #$07  ; $D69B: A0 07
    LDA ($10),Y  ; $D69D: B1 10
    BNE AdvanceEnemyPairCursor  ; $D69F: D0 37
    LDY #$00  ; $D6A1: A0 00
    LDA ($10),Y  ; $D6A3: B1 10
    BNE AdvanceEnemyPairCursor  ; $D6A5: D0 31
    LDY #$03  ; $D6A7: A0 03
    LDA ($0A),Y  ; $D6A9: B1 0A
    SEC  ; $D6AB: 38
    SBC EnemyWorkX  ; $D6AC: E5 D3
    JSR AbsoluteByteMagnitude  ; $D6AE: 20 A1 D2
    TAX  ; $D6B1: AA
    LDY #$00  ; $D6B2: A0 00
    LDA ($0A),Y  ; $D6B4: B1 0A
    SEC  ; $D6B6: 38
    SBC EnemyWorkOam  ; $D6B7: E5 D0
    JSR AbsoluteByteMagnitude  ; $D6B9: 20 A1 D2
    TAY  ; $D6BC: A8
    CPX #$0E  ; $D6BD: E0 0E
    BCS AdvanceEnemyPairCursor  ; $D6BF: B0 17
    CPY #$0E  ; $D6C1: C0 0E
    BCS AdvanceEnemyPairCursor  ; $D6C3: B0 13
    LDX $C2  ; $D6C5: A6 C2
    LDY $C3  ; $D6C7: A4 C3
    JSR SetEnemyWorkPosition  ; $D6C9: 20 61 DA
    LDX $5A  ; $D6CC: A6 5A
    LDA a:EnemyOppositeDirections,X  ; $D6CE: BD EB D6
    STA $5A  ; $D6D1: 85 5A
    LDA #$01  ; $D6D3: A9 01
    STA $E7  ; $D6D5: 85 E7
    RTS  ; $D6D7: 60

AdvanceEnemyPairCursor:
    LDA $0A  ; $D6D8: A5 0A
    CLC  ; $D6DA: 18
    ADC #$10  ; $D6DB: 69 10
    STA $0A  ; $D6DD: 85 0A
    LDA $10  ; $D6DF: A5 10
    CLC  ; $D6E1: 18
    ADC #$08  ; $D6E2: 69 08
    STA $10  ; $D6E4: 85 10
    DEC $0C  ; $D6E6: C6 0C
    BNE CompareNextEnemyPair  ; $D6E8: D0 AB

EnemyPairCollisionReturn:
    RTS  ; $D6EA: 60
EnemyOppositeDirections:
    .incbin "assets/enemy-direction-opposites.bin"

UpdateOneEnemyMotion:
    LDA $5F  ; $D6F4: A5 5F
    BNE Loc_B00_D6FB  ; $D6F6: D0 03
    JMP Loc_B00_D7A9  ; $D6F8: 4C A9 D7

Loc_B00_D6FB:
    CMP #$02  ; $D6FB: C9 02
    BEQ Loc_B00_D779  ; $D6FD: F0 7A
    DEC $5D  ; $D6FF: C6 5D
    BEQ Loc_B00_D751  ; $D701: F0 4E
    LDA $5D  ; $D703: A5 5D
    LDX #$66  ; $D705: A2 66
    CMP #$0A  ; $D707: C9 0A
    BCC Loc_B00_D730  ; $D709: 90 25
    LDX #$64  ; $D70B: A2 64
    CMP #$14  ; $D70D: C9 14
    BCC Loc_B00_D730  ; $D70F: 90 1F
    LDX #$60  ; $D711: A2 60
    CMP #$23  ; $D713: C9 23
    BCC Loc_B00_D730  ; $D715: 90 19
    LDX #$00  ; $D717: A2 00
    CMP #$28  ; $D719: C9 28
    BCC Loc_B00_D72B  ; $D71B: 90 0E
    LDX #$02  ; $D71D: A2 02
    CMP #$2D  ; $D71F: C9 2D
    BCC Loc_B00_D72B  ; $D721: 90 08
    LDX #$06  ; $D723: A2 06
    CMP #$63  ; $D725: C9 63
    BCC Loc_B00_D72B  ; $D727: 90 02
    LDX #$60  ; $D729: A2 60

Loc_B00_D72B:
    TXA  ; $D72B: 8A
    JSR SetEnemyWorkTiles  ; $D72C: 20 45 DA
    RTS  ; $D72F: 60

Loc_B00_D730:
    LDA RoundComplete  ; $D730: A5 E5
    BEQ Loc_B00_D741  ; $D732: F0 0D
    LDA #$60  ; $D734: A9 60
    JSR SetEnemyWorkTiles  ; $D736: 20 45 DA
    LDX #$F8  ; $D739: A2 F8
    LDY #$F8  ; $D73B: A0 F8
    JSR SetEnemyWorkPosition  ; $D73D: 20 61 DA
    RTS  ; $D740: 60

Loc_B00_D741:
    TXA  ; $D741: 8A
    JSR SetEnemyWorkTiles  ; $D742: 20 45 DA
    LDX $0D  ; $D745: A6 0D
    LDA $C6,X  ; $D747: B5 C6
    TAY  ; $D749: A8
    LDA $C7,X  ; $D74A: B5 C7
    TAX  ; $D74C: AA
    JSR SetEnemyWorkPosition  ; $D74D: 20 61 DA
    RTS  ; $D750: 60

Loc_B00_D751:
    LDA RoundComplete  ; $D751: A5 E5
    BEQ Loc_B00_D75A  ; $D753: F0 05
    INC RoundComplete  ; $D755: E6 E5
    JMP Loc_B00_D778  ; $D757: 4C 78 D7

Loc_B00_D75A:
    LDA a:MarkerDescriptors+32  ; $D75A: AD 35 E9
    JSR SetEnemyWorkTiles  ; $D75D: 20 45 DA
    LDA #$00  ; $D760: A9 00
    STA $58  ; $D762: 85 58
    LDA #$00  ; $D764: A9 00
    STA $59  ; $D766: 85 59
    LDA #$04  ; $D768: A9 04
    STA $5A  ; $D76A: 85 5A
    LDA #$00  ; $D76C: A9 00
    STA $5B  ; $D76E: 85 5B
    LDA #$00  ; $D770: A9 00
    STA $5C  ; $D772: 85 5C
    LDA #$00  ; $D774: A9 00
    STA $5F  ; $D776: 85 5F

Loc_B00_D778:
    RTS  ; $D778: 60

Loc_B00_D779:
    LDA $5D  ; $D779: A5 5D
    BEQ Loc_B00_D782  ; $D77B: F0 05
    DEC $5D  ; $D77D: C6 5D
    JMP Loc_B00_D794  ; $D77F: 4C 94 D7

Loc_B00_D782:
    LDX $59  ; $D782: A6 59
    CPX #$12  ; $D784: E0 12
    BEQ Loc_B00_D78A  ; $D786: F0 02
    INC $59  ; $D788: E6 59

Loc_B00_D78A:
    LDA EnemyWorkOam  ; $D78A: A5 D0
    JSR ApplyVerticalMotionDelta  ; $D78C: 20 AB D2
    LDX EnemyWorkX  ; $D78F: A6 D3
    JSR SetEnemyWorkPosition  ; $D791: 20 61 DA

Loc_B00_D794:
    LDA #$6C  ; $D794: A9 6C
    JSR SetEnemyWorkTiles  ; $D796: 20 45 DA
    LDA EnemyWorkOam  ; $D799: A5 D0
    CMP #$D8  ; $D79B: C9 D8
    BCC Loc_B00_D7A8  ; $D79D: 90 09
    LDA $59  ; $D79F: A5 59
    CMP #$0B  ; $D7A1: C9 0B
    BCC Loc_B00_D7A8  ; $D7A3: 90 03
    JMP Loc_B00_D840  ; $D7A5: 4C 40 D8

Loc_B00_D7A8:
    RTS  ; $D7A8: 60

Loc_B00_D7A9:
    LDA PlayerDeathState  ; $D7A9: A5 57
    BNE Loc_B00_D778  ; $D7AB: D0 CB
    LDA #$00  ; $D7AD: A9 00
    STA $48  ; $D7AF: 85 48
    LDX EnemyWorkX  ; $D7B1: A6 D3
    LDY EnemyWorkOam  ; $D7B3: A4 D0
    STX $4A  ; $D7B5: 86 4A
    STY $4B  ; $D7B7: 84 4B
    LDA $58  ; $D7B9: A5 58
    BNE Loc_B00_D829  ; $D7BB: D0 6C
    CPY #$D0  ; $D7BD: C0 D0
    BCC Loc_B00_D7C8  ; $D7BF: 90 07
    CPY #$E0  ; $D7C1: C0 E0
    BCS Loc_B00_D7C8  ; $D7C3: B0 03
    JMP BeginEnemySinking  ; $D7C5: 4C 46 D8

Loc_B00_D7C8:
    JSR ChooseEnemyRoute  ; $D7C8: 20 BC D2
    AND #$0F  ; $D7CB: 29 0F
    BEQ Loc_B00_D81B  ; $D7CD: F0 4C
    PHA  ; $D7CF: 48
    STA $5A  ; $D7D0: 85 5A
    CMP #$03  ; $D7D2: C9 03
    BCC Loc_B00_D80F  ; $D7D4: 90 39
    LDA #$00  ; $D7D6: A9 00
    STA $5B  ; $D7D8: 85 5B
    LDX EnemyWorkX  ; $D7DA: A6 D3
    LDY EnemyWorkOam  ; $D7DC: A4 D0
    JSR ReadCenteredBodyCell  ; $D7DE: 20 7B E0
    CMP #$03  ; $D7E1: C9 03
    BNE Loc_B00_D808  ; $D7E3: D0 23
    LDX EnemyWorkX  ; $D7E5: A6 D3
    LDY EnemyWorkOam  ; $D7E7: A4 D0
    JSR ReadActorLeftCell  ; $D7E9: 20 BF E0
    CMP #$03  ; $D7EC: C9 03
    BNE Loc_B00_D7FB  ; $D7EE: D0 0B
    LDX EnemyWorkX  ; $D7F0: A6 D3
    LDY EnemyWorkOam  ; $D7F2: A4 D0
    JSR ReadActorRightCell  ; $D7F4: 20 C7 E0
    CMP #$03  ; $D7F7: C9 03
    BEQ Loc_B00_D808  ; $D7F9: F0 0D

Loc_B00_D7FB:
    LDA EnemyWorkX  ; $D7FB: A5 D3
    CLC  ; $D7FD: 18
    ADC #$08  ; $D7FE: 69 08
    AND #$F0  ; $D800: 29 F0
    TAX  ; $D802: AA
    LDY EnemyWorkOam  ; $D803: A4 D0
    JSR SetEnemyWorkPosition  ; $D805: 20 61 DA

Loc_B00_D808:
    LDX EnemyWorkX  ; $D808: A6 D3
    LDY EnemyWorkOam  ; $D80A: A4 D0
    JMP Loc_B00_D817  ; $D80C: 4C 17 D8

Loc_B00_D80F:
    LDA $5B  ; $D80F: A5 5B
    CMP #$02  ; $D811: C9 02
    BEQ Loc_B00_D817  ; $D813: F0 02
    INC $5B  ; $D815: E6 5B

Loc_B00_D817:
    PLA  ; $D817: 68
    JMP Loc_B00_D85C  ; $D818: 4C 5C D8

Loc_B00_D81B:
    LDA #$00  ; $D81B: A9 00
    STA $5B  ; $D81D: 85 5B
    LDA EnemyWorkTile  ; $D81F: A5 D1
    AND #$F8  ; $D821: 29 F8
    CLC  ; $D823: 18
    ADC #$06  ; $D824: 69 06
    JMP Loc_B00_D89C  ; $D826: 4C 9C D8

Loc_B00_D829:
    LDX $59  ; $D829: A6 59
    CPX #$12  ; $D82B: E0 12
    BEQ Loc_B00_D831  ; $D82D: F0 02
    INC $59  ; $D82F: E6 59

Loc_B00_D831:
    LDA EnemyWorkOam  ; $D831: A5 D0
    JSR ApplyVerticalMotionDelta  ; $D833: 20 AB D2
    LDX EnemyWorkX  ; $D836: A6 D3
    CPY #$D0  ; $D838: C0 D0
    BCC Loc_B00_D856  ; $D83A: 90 1A
    CPY #$E0  ; $D83C: C0 E0
    BCS Loc_B00_D856  ; $D83E: B0 16

Loc_B00_D840:
    LDA $59  ; $D840: A5 59
    CMP #$0F  ; $D842: C9 0F
    BCC Loc_B00_D855  ; $D844: 90 0F

BeginEnemySinking:
    LDA #$01  ; $D846: A9 01
    STA $5F  ; $D848: 85 5F
    LDA #$32  ; $D84A: A9 32
    STA $5D  ; $D84C: 85 5D
    LDX EnemyWorkX  ; $D84E: A6 D3
    LDY #$D8  ; $D850: A0 D8
    JSR SetEnemyWorkPosition  ; $D852: 20 61 DA

Loc_B00_D855:
    RTS  ; $D855: 60

Loc_B00_D856:
    LDA #$01  ; $D856: A9 01
    STA $48  ; $D858: 85 48
    LDA $5A  ; $D85A: A5 5A

Loc_B00_D85C:
    STA $44  ; $D85C: 85 44
    LDA EnemyWorkTile  ; $D85E: A5 D1
    STA $45  ; $D860: 85 45
    LDA $5A  ; $D862: A5 5A
    STA $46  ; $D864: 85 46
    LDA #$02  ; $D866: A9 02
    STA $47  ; $D868: 85 47
    LDA $58  ; $D86A: A5 58
    BEQ Loc_B00_D872  ; $D86C: F0 04
    LDA $5B  ; $D86E: A5 5B
    STA $47  ; $D870: 85 47

Loc_B00_D872:
    JSR ApplyDirectionalMotion  ; $D872: 20 D6 E0
    LDA $45  ; $D875: A5 45
    STA EnemyWorkTile  ; $D877: 85 D1
    LDA $46  ; $D879: A5 46
    STA $5A  ; $D87B: 85 5A
    JSR SetEnemyWorkPosition  ; $D87D: 20 61 DA
    LDA $58  ; $D880: A5 58
    BEQ Loc_B00_D88D  ; $D882: F0 09
    LDA EnemyWorkTile  ; $D884: A5 D1
    AND #$FB  ; $D886: 29 FB
    ORA #$02  ; $D888: 09 02
    JMP Loc_B00_D89C  ; $D88A: 4C 9C D8

Loc_B00_D88D:
    LDA EnemyWorkTile  ; $D88D: A5 D1
    CLC  ; $D88F: 18
    ADC #$02  ; $D890: 69 02
    AND #$06  ; $D892: 29 06
    STA $44  ; $D894: 85 44
    LDA EnemyWorkTile  ; $D896: A5 D1
    AND #$F8  ; $D898: 29 F8
    ORA $44  ; $D89A: 05 44

Loc_B00_D89C:
    JSR SetEnemyWorkTiles  ; $D89C: 20 45 DA
    JSR CheckEnemyFloorSupport  ; $D89F: 20 AC D8
    JSR ResolveEnemyLanding  ; $D8A2: 20 22 D9
    JSR ResolveEnemyBlockedMotion  ; $D8A5: 20 DD D9
    JSR StartEnemyRouteJump  ; $D8A8: 20 1A DA
    RTS  ; $D8AB: 60

CheckEnemyFloorSupport:
    LDA $58  ; $D8AC: A5 58
    BNE Loc_B00_D8E3  ; $D8AE: D0 33
    LDX EnemyWorkX  ; $D8B0: A6 D3
    LDY EnemyWorkOam  ; $D8B2: A4 D0
    JSR ReadCenteredSupportCell  ; $D8B4: 20 42 E0
    BEQ Loc_B00_D8E4  ; $D8B7: F0 2B
    CMP #$03  ; $D8B9: C9 03
    BEQ Loc_B00_D8E3  ; $D8BB: F0 26
    LDX EnemyWorkX  ; $D8BD: A6 D3
    LDY EnemyWorkOam  ; $D8BF: A4 D0
    JSR ReadEnemyBodyCell  ; $D8C1: 20 8F E0
    CMP #$03  ; $D8C4: C9 03
    BEQ Loc_B00_D8D9  ; $D8C6: F0 11
    LDA $5A  ; $D8C8: A5 5A
    CMP #$04  ; $D8CA: C9 04
    BNE Loc_B00_D8D9  ; $D8CC: D0 0B
    LDX $4A  ; $D8CE: A6 4A
    LDA EnemyWorkOam  ; $D8D0: A5 D0
    AND #$F8  ; $D8D2: 29 F8
    TAY  ; $D8D4: A8
    JSR SetEnemyWorkPosition  ; $D8D5: 20 61 DA
    RTS  ; $D8D8: 60

Loc_B00_D8D9:
    LDX EnemyWorkX  ; $D8D9: A6 D3
    LDA EnemyWorkOam  ; $D8DB: A5 D0
    AND #$F8  ; $D8DD: 29 F8
    TAY  ; $D8DF: A8
    JSR SetEnemyWorkPosition  ; $D8E0: 20 61 DA

Loc_B00_D8E3:
    RTS  ; $D8E3: 60

Loc_B00_D8E4:
    LDX EnemyWorkX  ; $D8E4: A6 D3
    LDY EnemyWorkOam  ; $D8E6: A4 D0
    JSR ReadEnemyBodyCell  ; $D8E8: 20 8F E0
    CMP #$03  ; $D8EB: C9 03
    BEQ Loc_B00_D8E3  ; $D8ED: F0 F4
    LDA $5A  ; $D8EF: A5 5A
    CMP #$03  ; $D8F1: C9 03
    BCS Loc_B00_D909  ; $D8F3: B0 14
    LDX EnemyWorkX  ; $D8F5: A6 D3
    LDY EnemyWorkOam  ; $D8F7: A4 D0
    JSR ReadEnemyBodyCell  ; $D8F9: 20 8F E0
    BEQ Loc_B00_D909  ; $D8FC: F0 0B
    CMP #$03  ; $D8FE: C9 03
    BEQ Loc_B00_D909  ; $D900: F0 07
    LDX $4A  ; $D902: A6 4A
    LDY $4B  ; $D904: A4 4B
    JMP SetEnemyWorkPosition  ; $D906: 4C 61 DA

Loc_B00_D909:
    LDA $5B  ; $D909: A5 5B
    CMP #$02  ; $D90B: C9 02
    BCS Loc_B00_D919  ; $D90D: B0 0A
    LDA $5A  ; $D90F: A5 5A
    CMP #$08  ; $D911: C9 08
    BEQ Loc_B00_D919  ; $D913: F0 04
    LDA #$04  ; $D915: A9 04
    STA $5A  ; $D917: 85 5A

Loc_B00_D919:
    LDA #$01  ; $D919: A9 01
    STA $58  ; $D91B: 85 58
    LDA #$0B  ; $D91D: A9 0B
    STA $59  ; $D91F: 85 59
    RTS  ; $D921: 60

ResolveEnemyLanding:
    LDA $58  ; $D922: A5 58
    BEQ Loc_B00_D984  ; $D924: F0 5E
    LDX EnemyWorkX  ; $D926: A6 D3
    LDY EnemyWorkOam  ; $D928: A4 D0
    JSR ReadEnemyBodyCell  ; $D92A: 20 8F E0
    BEQ Loc_B00_D957  ; $D92D: F0 28
    CMP #$03  ; $D92F: C9 03
    BEQ Loc_B00_D957  ; $D931: F0 24
    LDX $4A  ; $D933: A6 4A
    LDY $4B  ; $D935: A4 4B
    JSR SetEnemyWorkPosition  ; $D937: 20 61 DA
    LDX EnemyWorkX  ; $D93A: A6 D3
    LDY EnemyWorkOam  ; $D93C: A4 D0
    JSR ReadCenteredSupportCell  ; $D93E: 20 42 E0
    BNE Loc_B00_D96A  ; $D941: D0 27
    LDA EnemyWorkTile  ; $D943: A5 D1
    AND #$FB  ; $D945: 29 FB
    ORA #$02  ; $D947: 09 02
    JSR SetEnemyWorkTiles  ; $D949: 20 45 DA
    LDA #$01  ; $D94C: A9 01
    STA $58  ; $D94E: 85 58
    LDA #$0B  ; $D950: A9 0B
    STA $59  ; $D952: 85 59
    JMP Loc_B00_D980  ; $D954: 4C 80 D9

Loc_B00_D957:
    LDX EnemyWorkX  ; $D957: A6 D3
    LDY EnemyWorkOam  ; $D959: A4 D0
    JSR ReadCenteredSupportCell  ; $D95B: 20 42 E0
    BEQ Loc_B00_D984  ; $D95E: F0 24
    CMP #$07  ; $D960: C9 07
    BEQ Loc_B00_D985  ; $D962: F0 21
    LDA $59  ; $D964: A5 59
    CMP #$0B  ; $D966: C9 0B
    BCC Loc_B00_D974  ; $D968: 90 0A

Loc_B00_D96A:
    LDX EnemyWorkX  ; $D96A: A6 D3
    LDA EnemyWorkOam  ; $D96C: A5 D0
    AND #$F8  ; $D96E: 29 F8
    TAY  ; $D970: A8
    JSR SetEnemyWorkPosition  ; $D971: 20 61 DA

Loc_B00_D974:
    LDA #$00  ; $D974: A9 00
    STA $58  ; $D976: 85 58
    JSR ChooseEnemyRoute  ; $D978: 20 BC D2
    AND #$80  ; $D97B: 29 80
    BEQ Loc_B00_D980  ; $D97D: F0 01
    RTS  ; $D97F: 60

Loc_B00_D980:
    LDA #$00  ; $D980: A9 00
    STA $5B  ; $D982: 85 5B

Loc_B00_D984:
    RTS  ; $D984: 60

Loc_B00_D985:
    LDX EnemyWorkX  ; $D985: A6 D3
    LDA EnemyWorkOam  ; $D987: A5 D0
    AND #$F0  ; $D989: 29 F0
    TAY  ; $D98B: A8
    JSR SetEnemyWorkPosition  ; $D98C: 20 61 DA
    LDA EnemyWorkX  ; $D98F: A5 D3
    STA WorkPositionX  ; $D991: 85 28
    LDA EnemyWorkOam  ; $D993: A5 D0
    STA WorkPositionY  ; $D995: 85 29
    JSR TryTriggerSpring  ; $D997: 20 3B D2
    BNE Loc_B00_D9D3  ; $D99A: D0 37
    LDX #$00  ; $D99C: A2 00
    JSR ChooseEnemyRoute  ; $D99E: 20 BC D2
    AND #$02  ; $D9A1: 29 02
    BEQ Loc_B00_D9AD  ; $D9A3: F0 08
    JSR EnsureEnemyHorizontalSpeed  ; $D9A5: 20 D4 D9
    LDX #$02  ; $D9A8: A2 02
    JMP Loc_B00_D9B9  ; $D9AA: 4C B9 D9

Loc_B00_D9AD:
    JSR ChooseEnemyRoute  ; $D9AD: 20 BC D2
    AND #$01  ; $D9B0: 29 01
    BEQ Loc_B00_D9B9  ; $D9B2: F0 05
    JSR EnsureEnemyHorizontalSpeed  ; $D9B4: 20 D4 D9
    LDX #$01  ; $D9B7: A2 01

Loc_B00_D9B9:
    STX $5A  ; $D9B9: 86 5A
    LDX #$03  ; $D9BB: A2 03
    JSR ChooseEnemyRoute  ; $D9BD: 20 BC D2
    AND #$80  ; $D9C0: 29 80
    BEQ Loc_B00_D9C6  ; $D9C2: F0 02
    LDX #$00  ; $D9C4: A2 00

Loc_B00_D9C6:
    STX $59  ; $D9C6: 86 59
    LDX EnemyWorkX  ; $D9C8: A6 D3
    LDA EnemyWorkOam  ; $D9CA: A5 D0
    CLC  ; $D9CC: 18
    ADC #$04  ; $D9CD: 69 04
    TAY  ; $D9CF: A8
    JSR SetEnemyWorkPosition  ; $D9D0: 20 61 DA

Loc_B00_D9D3:
    RTS  ; $D9D3: 60

EnsureEnemyHorizontalSpeed:
    LDA $5B  ; $D9D4: A5 5B
    BNE Loc_B00_D9DC  ; $D9D6: D0 04
    LDA #$01  ; $D9D8: A9 01
    STA $5B  ; $D9DA: 85 5B

Loc_B00_D9DC:
    RTS  ; $D9DC: 60

ResolveEnemyBlockedMotion:
    LDA $58  ; $D9DD: A5 58
    BNE Loc_B00_DA19  ; $D9DF: D0 38
    LDX EnemyWorkX  ; $D9E1: A6 D3
    LDY EnemyWorkOam  ; $D9E3: A4 D0
    JSR ReadEnemyBodyCell  ; $D9E5: 20 8F E0
    BEQ Loc_B00_DA19  ; $D9E8: F0 2F
    CMP #$03  ; $D9EA: C9 03
    BEQ Loc_B00_DA19  ; $D9EC: F0 2B
    LDX $4A  ; $D9EE: A6 4A
    LDY $4B  ; $D9F0: A4 4B
    JSR SetEnemyWorkPosition  ; $D9F2: 20 61 DA
    LDA $5E  ; $D9F5: A5 5E
    EOR #$01  ; $D9F7: 49 01
    STA $5E  ; $D9F9: 85 5E
    LDX EnemyWorkX  ; $D9FB: A6 D3
    LDY EnemyWorkOam  ; $D9FD: A4 D0
    JSR ReadCenteredSupportCell  ; $D9FF: 20 42 E0
    BNE Loc_B00_DA19  ; $DA02: D0 15
    LDA EnemyWorkTile  ; $DA04: A5 D1
    AND #$FB  ; $DA06: 29 FB
    ORA #$02  ; $DA08: 09 02
    JSR SetEnemyWorkTiles  ; $DA0A: 20 45 DA
    LDA #$01  ; $DA0D: A9 01
    STA $58  ; $DA0F: 85 58
    LDA #$0B  ; $DA11: A9 0B
    STA $59  ; $DA13: 85 59
    LDA #$00  ; $DA15: A9 00
    STA $5B  ; $DA17: 85 5B

Loc_B00_DA19:
    RTS  ; $DA19: 60

StartEnemyRouteJump:
    LDA $58  ; $DA1A: A5 58
    BNE Loc_B00_DA44  ; $DA1C: D0 26
    JSR ChooseEnemyRoute  ; $DA1E: 20 BC D2
    AND #$80  ; $DA21: 29 80
    BEQ Loc_B00_DA44  ; $DA23: F0 1F
    LDX EnemyWorkX  ; $DA25: A6 D3
    LDY EnemyWorkOam  ; $DA27: A4 D0
    JSR ReadCenteredSupportCell  ; $DA29: 20 42 E0
    CMP #$01  ; $DA2C: C9 01
    BEQ Loc_B00_DA38  ; $DA2E: F0 08
    CMP #$02  ; $DA30: C9 02
    BEQ Loc_B00_DA38  ; $DA32: F0 04
    CMP #$07  ; $DA34: C9 07
    BNE Loc_B00_DA44  ; $DA36: D0 0C

Loc_B00_DA38:
    LDA #$01  ; $DA38: A9 01
    STA $58  ; $DA3A: 85 58
    LDA #$03  ; $DA3C: A9 03
    STA $59  ; $DA3E: 85 59
    LDA #$01  ; $DA40: A9 01
    STA $48  ; $DA42: 85 48

Loc_B00_DA44:
    RTS  ; $DA44: 60

SetEnemyWorkTiles:
    PHA  ; $DA45: 48
    LDA BonusModeStep  ; $DA46: A5 8F
    BEQ Loc_B00_DA50  ; $DA48: F0 06
    PLA  ; $DA4A: 68
    LDA #$60  ; $DA4B: A9 60
    JMP Loc_B00_DA51  ; $DA4D: 4C 51 DA

Loc_B00_DA50:
    PLA  ; $DA50: 68

Loc_B00_DA51:
    TAX  ; $DA51: AA
    STX EnemyWorkTile  ; $DA52: 86 D1
    INX  ; $DA54: E8
    STX $D5  ; $DA55: 86 D5
    CLC  ; $DA57: 18
    ADC #$10  ; $DA58: 69 10
    STA $DD  ; $DA5A: 85 DD
    TAX  ; $DA5C: AA
    INX  ; $DA5D: E8
    STX $D9  ; $DA5E: 86 D9
    RTS  ; $DA60: 60

SetEnemyWorkPosition:
    STX EnemyWorkX  ; $DA61: 86 D3
    STX $DF  ; $DA63: 86 DF
    TXA  ; $DA65: 8A
    CLC  ; $DA66: 18
    ADC #$08  ; $DA67: 69 08
    STA $D7  ; $DA69: 85 D7
    STA $DB  ; $DA6B: 85 DB
    STY EnemyWorkOam  ; $DA6D: 84 D0
    STY $D4  ; $DA6F: 84 D4
    TYA  ; $DA71: 98
    CLC  ; $DA72: 18
    ADC #$08  ; $DA73: 69 08
    STA $D8  ; $DA75: 85 D8
    STA $DC  ; $DA77: 85 DC
    RTS  ; $DA79: 60
