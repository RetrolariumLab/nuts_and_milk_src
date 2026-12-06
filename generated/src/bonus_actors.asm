; Bonus goal, reward presentation and four hazards; $CD94-$D03D
; Hazard state is four bytes per slot at $78; $58-$5B is a shared working copy
; Configuration: sixteen initial state bytes, four Y, CHR, attributes and X bytes
; Hazard sprites occupy OAM $30-$3F; motion alternates 40 up/down updates

UpdateBonusGoal:
    LDA PlayerHalfRatePhase  ; $CD94: A5 9A
    BEQ Loc_B00_CD99  ; $CD96: F0 01
    RTS  ; $CD98: 60

Loc_B00_CD99:
    LDA BonusModeStep  ; $CD99: A5 8F
    BNE Loc_B00_CD9E  ; $CD9B: D0 01

Loc_B00_CD9D:
    RTS  ; $CD9D: 60

Loc_B00_CD9E:
    LDA PlayerDeathState  ; $CD9E: A5 57
    BNE Loc_B00_CD9D  ; $CDA0: D0 FB
    LDA GoalState  ; $CDA2: A5 A8
    BNE Loc_B00_CDAF  ; $CDA4: D0 09
    LDA #$01  ; $CDA6: A9 01
    STA GoalState  ; $CDA8: 85 A8
    LDA #$50  ; $CDAA: A9 50
    STA a:$0780  ; $CDAC: 8D 80 07

Loc_B00_CDAF:
    INC BonusGoalPhase  ; $CDAF: E6 A9
    LDA BonusGoalPhase  ; $CDB1: A5 A9
    AND #$0F  ; $CDB3: 29 0F
    TAX  ; $CDB5: AA
    LDA a:BonusGoalBobDeltas,X  ; $CDB6: BD 4F CE
    CLC  ; $CDB9: 18
    ADC a:$0780  ; $CDBA: 6D 80 07
    TAY  ; $CDBD: A8
    LDX #$70  ; $CDBE: A2 70
    JSR DrawGoalMetasprite  ; $CDC0: 20 4D CD
    INC GoalIndicatorPhase  ; $CDC3: E6 AA
    LDA GoalIndicatorPhase  ; $CDC5: A5 AA
    AND #$3F  ; $CDC7: 29 3F
    CMP #$20  ; $CDC9: C9 20
    BCC Loc_B00_CDD7  ; $CDCB: 90 0A
    LDX #$80  ; $CDCD: A2 80
    LDY #$44  ; $CDCF: A0 44
    JSR DrawGoalIndicator  ; $CDD1: 20 68 CD
    JMP Loc_B00_CDDC  ; $CDD4: 4C DC CD

Loc_B00_CDD7:
    LDA #$70  ; $CDD7: A9 70
    JSR HideMetasprite  ; $CDD9: 20 3D CD

Loc_B00_CDDC:
    LDA a:$0723  ; $CDDC: AD 23 07
    SEC  ; $CDDF: 38
    SBC a:$0783  ; $CDE0: ED 83 07
    JSR AbsoluteByteMagnitude  ; $CDE3: 20 A1 D2
    TAX  ; $CDE6: AA
    LDA a:$0720  ; $CDE7: AD 20 07
    SEC  ; $CDEA: 38
    SBC a:$0780  ; $CDEB: ED 80 07
    JSR AbsoluteByteMagnitude  ; $CDEE: 20 A1 D2
    TAY  ; $CDF1: A8
    CPX #$0E  ; $CDF2: E0 0E
    BCS Loc_B00_CE4E  ; $CDF4: B0 58
    CPY #$0E  ; $CDF6: C0 0E
    BCS Loc_B00_CE4E  ; $CDF8: B0 54
    JSR InitGameplayAudio  ; $CDFA: 20 DC F2
    LDA #$30  ; $CDFD: A9 30
    JSR HideMetasprite  ; $CDFF: 20 3D CD
    LDA #$70  ; $CE02: A9 70
    JSR HideMetasprite  ; $CE04: 20 3D CD
    LDX #$84  ; $CE07: A2 84
    LDY #$50  ; $CE09: A0 50
    JSR SetPlayerOamPosition  ; $CE0B: 20 FC DF
    LDA #$86  ; $CE0E: A9 86
    JSR SetPlayerOamTiles  ; $CE10: 20 E8 DF
    LDX #$7C  ; $CE13: A2 7C
    LDY #$54  ; $CE15: A0 54
    JSR DrawSingleRewardSprite  ; $CE17: 20 83 CD
    LDX #$6C  ; $CE1A: A2 6C
    LDY #$50  ; $CE1C: A0 50
    JSR DrawGoalMetasprite  ; $CE1E: 20 4D CD
    JSR ClearLandingContactSprite  ; $CE21: 20 F0 CA
    JSR HideAllFruitSprites  ; $CE24: 20 68 D0
    JSR ResetHelicopter  ; $CE27: 20 A1 C9
    LDA #$02  ; $CE2A: A9 02
    JSR BusyDelayUnits  ; $CE2C: 20 0C C6
    JSR DrawBonusReward  ; $CE2F: 20 5F CE
    JSR PlayCollectRewardEffect  ; $CE32: 20 9A F0
    LDA #$03  ; $CE35: A9 03
    JSR BusyDelayUnits  ; $CE37: 20 0C C6
    JSR DrawBonusRewardGroup  ; $CE3A: 20 88 CE
    JSR PlayRewardOrActorHitEffect  ; $CE3D: 20 B1 F0
    LDA #$04  ; $CE40: A9 04
    JSR BusyDelayUnits  ; $CE42: 20 0C C6
    JSR InitInterleavedScoreAudio  ; $CE45: 20 D4 F2
    JSR AwardExtraLife  ; $CE48: 20 43 C8
    JMP FinishCurrentRound  ; $CE4B: 4C 77 C2

Loc_B00_CE4E:
    RTS  ; $CE4E: 60
BonusGoalBobDeltas:
    .incbin "assets/bonus-goal-bob-deltas.bin"

DrawBonusReward:
    JSR HideSingleRewardSprite  ; $CE5F: 20 79 CE
    LDY #$40  ; $CE62: A0 40
    LDA #$48  ; $CE64: A9 48
    JSR SetMetaspriteY  ; $CE66: 20 91 D1
    LDA #$08  ; $CE69: A9 08
    JSR SetMetaspriteTiles  ; $CE6B: 20 A1 D1
    LDA #$01  ; $CE6E: A9 01
    JSR SetMetaspriteAttributes  ; $CE70: 20 B7 D1
    LDA #$78  ; $CE73: A9 78
    JSR SetMetaspriteX  ; $CE75: 20 C4 D1
    RTS  ; $CE78: 60

HideSingleRewardSprite:
    LDA #$F8  ; $CE79: A9 F8
    STA a:$0718  ; $CE7B: 8D 18 07
    STA a:$0719  ; $CE7E: 8D 19 07
    STA a:$071A  ; $CE81: 8D 1A 07
    STA a:$071B  ; $CE84: 8D 1B 07
    RTS  ; $CE87: 60

DrawBonusRewardGroup:
    LDY #$40  ; $CE88: A0 40
    LDX #$00  ; $CE8A: A2 00

Loc_B00_CE8C:
    LDA a:BonusRewardOamFields,X  ; $CE8C: BD AF CE
    JSR SetMetaspriteY  ; $CE8F: 20 91 D1
    LDA a:BonusRewardOamFields+4,X  ; $CE92: BD B3 CE
    JSR SetMetaspriteTiles  ; $CE95: 20 A1 D1
    LDA a:BonusRewardOamFields+8,X  ; $CE98: BD B7 CE
    JSR SetMetaspriteAttributes  ; $CE9B: 20 B7 D1
    LDA a:BonusRewardOamFields+12,X  ; $CE9E: BD BB CE
    JSR SetMetaspriteX  ; $CEA1: 20 C4 D1
    TYA  ; $CEA4: 98
    CLC  ; $CEA5: 18
    ADC #$10  ; $CEA6: 69 10
    TAY  ; $CEA8: A8
    INX  ; $CEA9: E8
    CPX #$04  ; $CEAA: E0 04
    BNE Loc_B00_CE8C  ; $CEAC: D0 DE
    RTS  ; $CEAE: 60
BonusRewardOamFields:
    .incbin "assets/bonus-reward-oam.bin"

ResetBonusHazards:
    LDX #$00  ; $CEBF: A2 00

Loc_B00_CEC1:
    LDA a:BonusHazardConfiguration,X  ; $CEC1: BD CC CE
    STA $78,X  ; $CEC4: 95 78
    INX  ; $CEC6: E8
    CPX #$10  ; $CEC7: E0 10
    BNE Loc_B00_CEC1  ; $CEC9: D0 F6
    RTS  ; $CECB: 60
BonusHazardConfiguration:
    .incbin "assets/bonus-hazard-config.bin"

UpdateBonusHazards:
    LDA PlayerHalfRatePhase  ; $CEEC: A5 9A
    BEQ Loc_B00_CEF1  ; $CEEE: F0 01
    RTS  ; $CEF0: 60

Loc_B00_CEF1:
    LDA BonusModeStep  ; $CEF1: A5 8F
    BNE Loc_B00_CEF6  ; $CEF3: D0 01
    RTS  ; $CEF5: 60

Loc_B00_CEF6:
    LDA PlayerDeathState  ; $CEF6: A5 57
    BNE Loc_B00_CF36  ; $CEF8: D0 3C
    LDA #$00  ; $CEFA: A9 00
    STA $44  ; $CEFC: 85 44
    LDA #$00  ; $CEFE: A9 00
    STA $45  ; $CF00: 85 45
    LDA BonusModeStep  ; $CF02: A5 8F
    STA $47  ; $CF04: 85 47

Loc_B00_CF06:
    LDX $44  ; $CF06: A6 44
    LDY #$00  ; $CF08: A0 00

Loc_B00_CF0A:
    LDA $78,X  ; $CF0A: B5 78
    STA a:$58,Y  ; $CF0C: 99 58 00
    INX  ; $CF0F: E8
    INY  ; $CF10: C8
    CPY #$04  ; $CF11: C0 04
    BNE Loc_B00_CF0A  ; $CF13: D0 F5
    JSR UpdateOneBonusHazard  ; $CF15: 20 37 CF
    LDX $44  ; $CF18: A6 44
    LDY #$00  ; $CF1A: A0 00

Loc_B00_CF1C:
    LDA a:$58,Y  ; $CF1C: B9 58 00
    STA $78,X  ; $CF1F: 95 78
    INX  ; $CF21: E8
    INY  ; $CF22: C8
    CPY #$04  ; $CF23: C0 04
    BNE Loc_B00_CF1C  ; $CF25: D0 F5
    LDA $44  ; $CF27: A5 44
    CLC  ; $CF29: 18
    ADC #$04  ; $CF2A: 69 04
    STA $44  ; $CF2C: 85 44
    INC $45  ; $CF2E: E6 45
    LDA $45  ; $CF30: A5 45
    CMP $47  ; $CF32: C5 47
    BNE Loc_B00_CF06  ; $CF34: D0 D0

Loc_B00_CF36:
    RTS  ; $CF36: 60

UpdateOneBonusHazard:
    LDA $58  ; $CF37: A5 58
    BNE Loc_B00_CF78  ; $CF39: D0 3D
    INC $5A  ; $CF3B: E6 5A
    LDA $5A  ; $CF3D: A5 5A
    CMP #$64  ; $CF3F: C9 64
    BNE Loc_B00_CF67  ; $CF41: D0 24
    LDY $45  ; $CF43: A4 45
    LDX $44  ; $CF45: A6 44
    LDA a:BonusHazardConfiguration+16,Y  ; $CF47: B9 DC CE
    STA a:$0730,X  ; $CF4A: 9D 30 07
    LDA a:BonusHazardConfiguration+20,Y  ; $CF4D: B9 E0 CE
    STA a:$0731,X  ; $CF50: 9D 31 07
    LDA a:BonusHazardConfiguration+24,Y  ; $CF53: B9 E4 CE
    STA a:$0732,X  ; $CF56: 9D 32 07
    LDA a:BonusHazardConfiguration+28,Y  ; $CF59: B9 E8 CE
    STA a:$0733,X  ; $CF5C: 9D 33 07
    LDA #$01  ; $CF5F: A9 01
    STA $58  ; $CF61: 85 58
    LDA #$00  ; $CF63: A9 00
    STA $5A  ; $CF65: 85 5A

Loc_B00_CF67:
    RTS  ; $CF67: 60

Loc_B00_CF68:
    LDX $44  ; $CF68: A6 44
    LDA #$60  ; $CF6A: A9 60
    STA a:$0731,X  ; $CF6C: 9D 31 07
    LDA #$00  ; $CF6F: A9 00
    STA $58  ; $CF71: 85 58
    LDA #$00  ; $CF73: A9 00
    STA $5A  ; $CF75: 85 5A
    RTS  ; $CF77: 60

Loc_B00_CF78:
    JSR CheckBonusHazardCollision  ; $CF78: 20 D2 CF
    LDX $44  ; $CF7B: A6 44
    LDA a:$0731,X  ; $CF7D: BD 31 07
    CLC  ; $CF80: 18
    ADC #$01  ; $CF81: 69 01
    AND #$F3  ; $CF83: 29 F3
    STA a:$0731,X  ; $CF85: 9D 31 07
    LDA $59  ; $CF88: A5 59
    BEQ Loc_B00_CF99  ; $CF8A: F0 0D
    INC a:$0733,X  ; $CF8C: FE 33 07
    LDA a:$0733,X  ; $CF8F: BD 33 07
    CMP #$F8  ; $CF92: C9 F8
    BNE Loc_B00_CFA4  ; $CF94: D0 0E
    JMP Loc_B00_CF68  ; $CF96: 4C 68 CF

Loc_B00_CF99:
    DEC a:$0733,X  ; $CF99: DE 33 07
    LDA a:$0733,X  ; $CF9C: BD 33 07
    BNE Loc_B00_CFA4  ; $CF9F: D0 03
    JMP Loc_B00_CF68  ; $CFA1: 4C 68 CF

Loc_B00_CFA4:
    LDA $5B  ; $CFA4: A5 5B
    BEQ Loc_B00_CFBE  ; $CFA6: F0 16
    INC a:$0730,X  ; $CFA8: FE 30 07
    INC $5A  ; $CFAB: E6 5A
    LDA $5A  ; $CFAD: A5 5A
    CMP #$28  ; $CFAF: C9 28
    BNE Loc_B00_CFD1  ; $CFB1: D0 1E
    LDA #$00  ; $CFB3: A9 00
    STA $5A  ; $CFB5: 85 5A
    LDA #$00  ; $CFB7: A9 00
    STA $5B  ; $CFB9: 85 5B
    JMP Loc_B00_CFD1  ; $CFBB: 4C D1 CF

Loc_B00_CFBE:
    DEC a:$0730,X  ; $CFBE: DE 30 07
    INC $5A  ; $CFC1: E6 5A
    LDA $5A  ; $CFC3: A5 5A
    CMP #$28  ; $CFC5: C9 28
    BNE Loc_B00_CFD1  ; $CFC7: D0 08
    LDA #$00  ; $CFC9: A9 00
    STA $5A  ; $CFCB: 85 5A
    LDA #$01  ; $CFCD: A9 01
    STA $5B  ; $CFCF: 85 5B

Loc_B00_CFD1:
    RTS  ; $CFD1: 60

CheckBonusHazardCollision:
    LDX $44  ; $CFD2: A6 44
    LDA a:$0723  ; $CFD4: AD 23 07
    CLC  ; $CFD7: 18
    ADC #$08  ; $CFD8: 69 08
    STA $46  ; $CFDA: 85 46
    LDA a:$0733,X  ; $CFDC: BD 33 07
    CLC  ; $CFDF: 18
    ADC #$04  ; $CFE0: 69 04
    SEC  ; $CFE2: 38
    SBC $46  ; $CFE3: E5 46
    JSR AbsoluteByteMagnitude  ; $CFE5: 20 A1 D2
    CMP #$08  ; $CFE8: C9 08
    BCS Loc_B00_D007  ; $CFEA: B0 1B
    LDA a:$0720  ; $CFEC: AD 20 07
    CLC  ; $CFEF: 18
    ADC #$08  ; $CFF0: 69 08
    STA $46  ; $CFF2: 85 46
    LDA a:$0730,X  ; $CFF4: BD 30 07
    CLC  ; $CFF7: 18
    ADC #$04  ; $CFF8: 69 04
    SEC  ; $CFFA: 38
    SBC $46  ; $CFFB: E5 46
    JSR AbsoluteByteMagnitude  ; $CFFD: 20 A1 D2
    CMP #$08  ; $D000: C9 08
    BCS Loc_B00_D007  ; $D002: B0 03
    JMP BeginPlayerHitFall  ; $D004: 4C 69 D6

Loc_B00_D007:
    RTS  ; $D007: 60

UpdateTransientSpritePair:
    LDA PlayerHalfRatePhase  ; $D008: A5 9A
    BEQ Loc_B00_D00D  ; $D00A: F0 01
    RTS  ; $D00C: 60

Loc_B00_D00D:
    LDA $8C  ; $D00D: A5 8C
    BEQ Loc_B00_D022  ; $D00F: F0 11
    INC $8D  ; $D011: E6 8D
    LDA $8D  ; $D013: A5 8D
    CMP #$0A  ; $D015: C9 0A
    BNE Loc_B00_D022  ; $D017: D0 09
    LDA #$60  ; $D019: A9 60
    JSR SetTransientPairTiles  ; $D01B: 20 34 D0
    LDA #$00  ; $D01E: A9 00
    STA $8C  ; $D020: 85 8C

Loc_B00_D022:
    RTS  ; $D022: 60

SetTransientPairPosition:
    STX a:$0713  ; $D023: 8E 13 07
    TXA  ; $D026: 8A
    CLC  ; $D027: 18
    ADC #$08  ; $D028: 69 08
    STA a:$0717  ; $D02A: 8D 17 07
    STY a:$0710  ; $D02D: 8C 10 07
    STY a:$0714  ; $D030: 8C 14 07
    RTS  ; $D033: 60

SetTransientPairTiles:
    STA a:$0711  ; $D034: 8D 11 07
    CLC  ; $D037: 18
    ADC #$01  ; $D038: 69 01
    STA a:$0715  ; $D03A: 8D 15 07
    RTS  ; $D03D: 60
