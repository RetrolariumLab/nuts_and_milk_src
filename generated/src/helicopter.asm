; Hard-loop helicopter: spawn, motion and collision; $C9A1-$CAEF
; Four state bytes hold active/hit state, direction, motion index and reused timer/frame
; Two five-byte spawn configurations are selected against the player X midpoint

ResetHelicopter:
    LDX #$AC  ; $C9A1: A2 AC
    LDY #$04  ; $C9A3: A0 04
    JSR ClearZeroPageRange  ; $C9A5: 20 34 CD
    LDA #$00  ; $C9A8: A9 00
    JSR HideMetasprite  ; $C9AA: 20 3D CD
    RTS  ; $C9AD: 60

UpdateHelicopter:
    LDA PlayerDeathState  ; $C9AE: A5 57
    BNE Loc_B00_C9C8  ; $C9B0: D0 16
    LDA RoundComplete  ; $C9B2: A5 E5
    BNE ResetHelicopter  ; $C9B4: D0 EB
    LDA EnemyThirdRatePhase  ; $C9B6: A5 9B
    BNE Loc_B00_C9C8  ; $C9B8: D0 0E
    LDA ActivePlayer  ; $C9BA: A5 E1
    BEQ Loc_B00_C9C4  ; $C9BC: F0 06
    LDA PlayerTwoHardMode  ; $C9BE: A5 E9
    BEQ Loc_B00_C9C8  ; $C9C0: F0 06
    BNE Loc_B00_C9C9  ; $C9C2: D0 05

Loc_B00_C9C4:
    LDA PlayerOneHardMode  ; $C9C4: A5 E8
    BNE Loc_B00_C9C9  ; $C9C6: D0 01

Loc_B00_C9C8:
    RTS  ; $C9C8: 60

Loc_B00_C9C9:
    LDA HelicopterState  ; $C9C9: A5 AC
    BNE Loc_B00_CA13  ; $C9CB: D0 46
    INC HelicopterTimerOrFrame  ; $C9CD: E6 AF
    LDA HelicopterTimerOrFrame  ; $C9CF: A5 AF
    CMP #$64  ; $C9D1: C9 64
    BNE Loc_B00_CA12  ; $C9D3: D0 3D
    LDX #$00  ; $C9D5: A2 00
    LDA a:$0723  ; $C9D7: AD 23 07
    CMP #$78  ; $C9DA: C9 78
    BCC Loc_B00_C9E0  ; $C9DC: 90 02
    LDX #$05  ; $C9DE: A2 05

Loc_B00_C9E0:
    LDA a:HelicopterConfigurations,X  ; $C9E0: BD B6 CA
    STA HelicopterDirection  ; $C9E3: 85 AD
    LDA a:HelicopterConfigurations+3,X  ; $C9E5: BD B9 CA
    STA HelicopterMotionIndex  ; $C9E8: 85 AE
    LDA #$01  ; $C9EA: A9 01
    STA HelicopterState  ; $C9EC: 85 AC
    LDA #$02  ; $C9EE: A9 02
    STA HelicopterTimerOrFrame  ; $C9F0: 85 AF
    LDY #$00  ; $C9F2: A0 00
    LDA a:HelicopterConfigurations+1,X  ; $C9F4: BD B7 CA
    JSR SetMetaspriteX  ; $C9F7: 20 C4 D1
    LDA a:HelicopterConfigurations+2,X  ; $C9FA: BD B8 CA
    JSR SetMetaspriteTiles  ; $C9FD: 20 A1 D1
    LDA a:$0720  ; $CA00: AD 20 07
    CMP #$30  ; $CA03: C9 30
    BCS Loc_B00_CA09  ; $CA05: B0 02
    LDA #$30  ; $CA07: A9 30

Loc_B00_CA09:
    JSR SetMetaspriteY  ; $CA09: 20 91 D1
    LDA a:HelicopterConfigurations+4,X  ; $CA0C: BD BA CA
    JSR SetMetaspriteAttributes  ; $CA0F: 20 B7 D1

Loc_B00_CA12:
    RTS  ; $CA12: 60

Loc_B00_CA13:
    CMP #$02  ; $CA13: C9 02
    BEQ Loc_B00_CA69  ; $CA15: F0 52
    JSR CheckHelicopterCollision  ; $CA17: 20 79 CA
    LDA HelicopterState  ; $CA1A: A5 AC
    CMP #$02  ; $CA1C: C9 02
    BEQ Loc_B00_CA69  ; $CA1E: F0 49
    LDY #$00  ; $CA20: A0 00
    LDX a:$0703  ; $CA22: AE 03 07
    LDA HelicopterDirection  ; $CA25: A5 AD
    BEQ Loc_B00_CA30  ; $CA27: F0 07
    INX  ; $CA29: E8
    CPX #$F0  ; $CA2A: E0 F0
    BNE Loc_B00_CA35  ; $CA2C: D0 07
    BEQ Loc_B00_CA65  ; $CA2E: F0 35

Loc_B00_CA30:
    DEX  ; $CA30: CA
    CPX #$00  ; $CA31: E0 00
    BEQ Loc_B00_CA65  ; $CA33: F0 30

Loc_B00_CA35:
    TXA  ; $CA35: 8A
    JSR SetMetaspriteX  ; $CA36: 20 C4 D1
    LDX HelicopterMotionIndex  ; $CA39: A6 AE
    CPX #$2F  ; $CA3B: E0 2F
    BNE Loc_B00_CA41  ; $CA3D: D0 02
    LDX #$FF  ; $CA3F: A2 FF

Loc_B00_CA41:
    INX  ; $CA41: E8
    STX HelicopterMotionIndex  ; $CA42: 86 AE
    LDA a:OamBuffer  ; $CA44: AD 00 07
    CLC  ; $CA47: 18
    ADC a:HelicopterMotionDeltas,X  ; $CA48: 7D C0 CA
    JSR SetMetaspriteY  ; $CA4B: 20 91 D1
    LDX HelicopterTimerOrFrame  ; $CA4E: A6 AF
    CPX #$06  ; $CA50: E0 06
    BNE Loc_B00_CA56  ; $CA52: D0 02
    LDX #$00  ; $CA54: A2 00

Loc_B00_CA56:
    INX  ; $CA56: E8
    INX  ; $CA57: E8
    STX HelicopterTimerOrFrame  ; $CA58: 86 AF
    LDA a:$0701  ; $CA5A: AD 01 07
    AND #$F8  ; $CA5D: 29 F8
    ORA HelicopterTimerOrFrame  ; $CA5F: 05 AF
    JSR SetMetaspriteTiles  ; $CA61: 20 A1 D1
    RTS  ; $CA64: 60

Loc_B00_CA65:
    JSR ResetHelicopter  ; $CA65: 20 A1 C9
    RTS  ; $CA68: 60

Loc_B00_CA69:
    DEC HelicopterTimerOrFrame  ; $CA69: C6 AF
    BNE Loc_B00_CA71  ; $CA6B: D0 04
    JSR ResetHelicopter  ; $CA6D: 20 A1 C9
    RTS  ; $CA70: 60

Loc_B00_CA71:
    LDY #$00  ; $CA71: A0 00
    LDA #$EC  ; $CA73: A9 EC
    JSR SetMetaspriteTiles  ; $CA75: 20 A1 D1
    RTS  ; $CA78: 60

CheckHelicopterCollision:
    LDA HelicopterState  ; $CA79: A5 AC
    BEQ Loc_B00_CAB5  ; $CA7B: F0 38
    LDA PlayerDeathState  ; $CA7D: A5 57
    BNE Loc_B00_CAB5  ; $CA7F: D0 34
    LDA a:$0703  ; $CA81: AD 03 07
    SEC  ; $CA84: 38
    SBC a:$0723  ; $CA85: ED 23 07
    JSR AbsoluteByteMagnitude  ; $CA88: 20 A1 D2
    TAX  ; $CA8B: AA
    LDA a:OamBuffer  ; $CA8C: AD 00 07
    SEC  ; $CA8F: 38
    SBC a:$0720  ; $CA90: ED 20 07
    JSR AbsoluteByteMagnitude  ; $CA93: 20 A1 D2
    TAY  ; $CA96: A8
    CPX #$0A  ; $CA97: E0 0A
    BCS Loc_B00_CAB5  ; $CA99: B0 1A
    CPY #$0A  ; $CA9B: C0 0A
    BCS Loc_B00_CAB5  ; $CA9D: B0 16
    LDA a:$0702  ; $CA9F: AD 02 07
    BEQ Loc_B00_CAA7  ; $CAA2: F0 03
    JMP BeginPlayerHitFall  ; $CAA4: 4C 69 D6

Loc_B00_CAA7:
    LDA #$14  ; $CAA7: A9 14
    STA HelicopterTimerOrFrame  ; $CAA9: 85 AF
    LDA #$02  ; $CAAB: A9 02
    STA HelicopterState  ; $CAAD: 85 AC
    JSR PlayRewardOrActorHitEffect  ; $CAAF: 20 B1 F0
    JSR AddFiveScoreUnits  ; $CAB2: 20 A6 C6

Loc_B00_CAB5:
    RTS  ; $CAB5: 60

; Manifest-backed actor-configurations; original CPU $CAB6-$CABF
HelicopterConfigurations:
    .incbin "assets/actor-configurations.bin", $0000, $000A

; Manifest-backed actor-motion; original CPU $CAC0-$CAEF
HelicopterMotionDeltas:
    .incbin "assets/actor-motion.bin", $0000, $0030
