; Maintained ca65 source, bootstrapped from reviewed generic-003 facts.
; Do not regenerate over hand edits. Unannotated ranges remain explicit raw data.
; Native asset payloads are split through assets/manifest.json, never tracked here.

.setcpu "6502"

.include "src/hardware.inc"
.include "src/ram.inc"

.segment "PRG"

.include "src/boot.asm"
.assert * = $C1AB, lderror, "Native boot span changed"

.include "src/game_flow.asm"
.assert * = $C4C4, lderror, "Native game_flow.asm span changed"

.include "src/main_loop.asm"
.assert * = $C60C, lderror, "Native main_loop.asm span changed"

.include "src/controls.asm"
.assert * = $C69C, lderror, "Native controls span changed"

.include "src/score.asm"
.assert * = $C7C8, lderror, "Native score.asm span changed"

.include "src/rewards.asm"
.assert * = $C9A1, lderror, "Native rewards.asm span changed"

Func_B00_C9A1:
    LDX #$AC                     ; $C9A1: A2 AC
    LDY #$04                     ; $C9A3: A0 04
    JSR Func_B00_CD34            ; $C9A5: 20 34 CD
    LDA #$00                     ; $C9A8: A9 00
    JSR Func_B00_CD3D            ; $C9AA: 20 3D CD
    RTS                          ; $C9AD: 60

Func_B00_C9AE:
    LDA $57                      ; $C9AE: A5 57
    BNE Loc_B00_C9C8             ; $C9B0: D0 16
    LDA RoundComplete                      ; $C9B2: A5 E5
    BNE Func_B00_C9A1            ; $C9B4: D0 EB
    LDA $9B                      ; $C9B6: A5 9B
    BNE Loc_B00_C9C8             ; $C9B8: D0 0E
    LDA ActivePlayer                      ; $C9BA: A5 E1
    BEQ Loc_B00_C9C4             ; $C9BC: F0 06
    LDA PlayerTwoHardMode                      ; $C9BE: A5 E9
    BEQ Loc_B00_C9C8             ; $C9C0: F0 06
    BNE Loc_B00_C9C9             ; $C9C2: D0 05

Loc_B00_C9C4:
    LDA PlayerOneHardMode                      ; $C9C4: A5 E8
    BNE Loc_B00_C9C9             ; $C9C6: D0 01

Loc_B00_C9C8:
    RTS                          ; $C9C8: 60

Loc_B00_C9C9:
    LDA $AC                      ; $C9C9: A5 AC
    BNE Loc_B00_CA13             ; $C9CB: D0 46
    INC $AF                      ; $C9CD: E6 AF
    LDA $AF                      ; $C9CF: A5 AF
    CMP #$64                     ; $C9D1: C9 64
    BNE Loc_B00_CA12             ; $C9D3: D0 3D
    LDX #$00                     ; $C9D5: A2 00
    LDA a:$0723                  ; $C9D7: AD 23 07
    CMP #$78                     ; $C9DA: C9 78
    BCC Loc_B00_C9E0             ; $C9DC: 90 02
    LDX #$05                     ; $C9DE: A2 05

Loc_B00_C9E0:
    LDA a:$CAB6,X                ; $C9E0: BD B6 CA
    STA $AD                      ; $C9E3: 85 AD
    LDA a:$CAB9,X                ; $C9E5: BD B9 CA
    STA $AE                      ; $C9E8: 85 AE
    LDA #$01                     ; $C9EA: A9 01
    STA $AC                      ; $C9EC: 85 AC
    LDA #$02                     ; $C9EE: A9 02
    STA $AF                      ; $C9F0: 85 AF
    LDY #$00                     ; $C9F2: A0 00
    LDA a:$CAB7,X                ; $C9F4: BD B7 CA
    JSR Func_B00_D1C4            ; $C9F7: 20 C4 D1
    LDA a:$CAB8,X                ; $C9FA: BD B8 CA
    JSR Func_B00_D1A1            ; $C9FD: 20 A1 D1
    LDA a:$0720                  ; $CA00: AD 20 07
    CMP #$30                     ; $CA03: C9 30
    BCS Loc_B00_CA09             ; $CA05: B0 02
    LDA #$30                     ; $CA07: A9 30

Loc_B00_CA09:
    JSR Func_B00_D191            ; $CA09: 20 91 D1
    LDA a:$CABA,X                ; $CA0C: BD BA CA
    JSR Func_B00_D1B7            ; $CA0F: 20 B7 D1

Loc_B00_CA12:
    RTS                          ; $CA12: 60

Loc_B00_CA13:
    CMP #$02                     ; $CA13: C9 02
    BEQ Loc_B00_CA69             ; $CA15: F0 52
    JSR Func_B00_CA79            ; $CA17: 20 79 CA
    LDA $AC                      ; $CA1A: A5 AC
    CMP #$02                     ; $CA1C: C9 02
    BEQ Loc_B00_CA69             ; $CA1E: F0 49
    LDY #$00                     ; $CA20: A0 00
    LDX a:$0703                  ; $CA22: AE 03 07
    LDA $AD                      ; $CA25: A5 AD
    BEQ Loc_B00_CA30             ; $CA27: F0 07
    INX                          ; $CA29: E8
    CPX #$F0                     ; $CA2A: E0 F0
    BNE Loc_B00_CA35             ; $CA2C: D0 07
    BEQ Loc_B00_CA65             ; $CA2E: F0 35

Loc_B00_CA30:
    DEX                          ; $CA30: CA
    CPX #$00                     ; $CA31: E0 00
    BEQ Loc_B00_CA65             ; $CA33: F0 30

Loc_B00_CA35:
    TXA                          ; $CA35: 8A
    JSR Func_B00_D1C4            ; $CA36: 20 C4 D1
    LDX $AE                      ; $CA39: A6 AE
    CPX #$2F                     ; $CA3B: E0 2F
    BNE Loc_B00_CA41             ; $CA3D: D0 02
    LDX #$FF                     ; $CA3F: A2 FF

Loc_B00_CA41:
    INX                          ; $CA41: E8
    STX $AE                      ; $CA42: 86 AE
    LDA a:OamBuffer                  ; $CA44: AD 00 07
    CLC                          ; $CA47: 18
    ADC a:$CAC0,X                ; $CA48: 7D C0 CA
    JSR Func_B00_D191            ; $CA4B: 20 91 D1
    LDX $AF                      ; $CA4E: A6 AF
    CPX #$06                     ; $CA50: E0 06
    BNE Loc_B00_CA56             ; $CA52: D0 02
    LDX #$00                     ; $CA54: A2 00

Loc_B00_CA56:
    INX                          ; $CA56: E8
    INX                          ; $CA57: E8
    STX $AF                      ; $CA58: 86 AF
    LDA a:$0701                  ; $CA5A: AD 01 07
    AND #$F8                     ; $CA5D: 29 F8
    ORA $AF                      ; $CA5F: 05 AF
    JSR Func_B00_D1A1            ; $CA61: 20 A1 D1
    RTS                          ; $CA64: 60

Loc_B00_CA65:
    JSR Func_B00_C9A1            ; $CA65: 20 A1 C9
    RTS                          ; $CA68: 60

Loc_B00_CA69:
    DEC $AF                      ; $CA69: C6 AF
    BNE Loc_B00_CA71             ; $CA6B: D0 04
    JSR Func_B00_C9A1            ; $CA6D: 20 A1 C9
    RTS                          ; $CA70: 60

Loc_B00_CA71:
    LDY #$00                     ; $CA71: A0 00
    LDA #$EC                     ; $CA73: A9 EC
    JSR Func_B00_D1A1            ; $CA75: 20 A1 D1
    RTS                          ; $CA78: 60

Func_B00_CA79:
    LDA $AC                      ; $CA79: A5 AC
    BEQ Loc_B00_CAB5             ; $CA7B: F0 38
    LDA $57                      ; $CA7D: A5 57
    BNE Loc_B00_CAB5             ; $CA7F: D0 34
    LDA a:$0703                  ; $CA81: AD 03 07
    SEC                          ; $CA84: 38
    SBC a:$0723                  ; $CA85: ED 23 07
    JSR AbsoluteByteMagnitude            ; $CA88: 20 A1 D2
    TAX                          ; $CA8B: AA
    LDA a:OamBuffer                  ; $CA8C: AD 00 07
    SEC                          ; $CA8F: 38
    SBC a:$0720                  ; $CA90: ED 20 07
    JSR AbsoluteByteMagnitude            ; $CA93: 20 A1 D2
    TAY                          ; $CA96: A8
    CPX #$0A                     ; $CA97: E0 0A
    BCS Loc_B00_CAB5             ; $CA99: B0 1A
    CPY #$0A                     ; $CA9B: C0 0A
    BCS Loc_B00_CAB5             ; $CA9D: B0 16
    LDA a:$0702                  ; $CA9F: AD 02 07
    BEQ Loc_B00_CAA7             ; $CAA2: F0 03
    JMP Loc_B00_D669             ; $CAA4: 4C 69 D6

Loc_B00_CAA7:
    LDA #$14                     ; $CAA7: A9 14
    STA $AF                      ; $CAA9: 85 AF
    LDA #$02                     ; $CAAB: A9 02
    STA $AC                      ; $CAAD: 85 AC
    JSR PlayRewardOrActorHitEffect            ; $CAAF: 20 B1 F0
    JSR AddFiveScoreUnits            ; $CAB2: 20 A6 C6

Loc_B00_CAB5:
    RTS                          ; $CAB5: 60

; Manifest-backed actor-configurations; original CPU $CAB6-$CABF.
HelicopterConfigurations:
    .incbin "assets/actor-configurations.bin", $0000, $000A

; Manifest-backed actor-motion; original CPU $CAC0-$CAEF.
HelicopterMotionDeltas:
    .incbin "assets/actor-motion.bin", $0000, $0030
Func_B00_CAF0:
    LDA #$F8                     ; $CAF0: A9 F8
    STA a:$071C                  ; $CAF2: 8D 1C 07
    STA a:$071D                  ; $CAF5: 8D 1D 07
    STA a:$071E                  ; $CAF8: 8D 1E 07
    STA a:$071F                  ; $CAFB: 8D 1F 07
    LDA #$00                     ; $CAFE: A9 00
    STA $9C                      ; $CB00: 85 9C
    STA $9D                      ; $CB02: 85 9D
    RTS                          ; $CB04: 60

Func_B00_CB05:
    LDA $53                      ; $CB05: A5 53
    BEQ Loc_B00_CB5D             ; $CB07: F0 54
    LDA a:$0720                  ; $CB09: AD 20 07
    AND #$0F                     ; $CB0C: 29 0F
    BNE Loc_B00_CB5D             ; $CB0E: D0 4D
    LDX a:$0723                  ; $CB10: AE 23 07
    LDY a:$0720                  ; $CB13: AC 20 07
    JSR Func_B00_E01D            ; $CB16: 20 1D E0
    CMP #$01                     ; $CB19: C9 01
    BEQ Loc_B00_CB21             ; $CB1B: F0 04
    CMP #$02                     ; $CB1D: C9 02
    BNE Loc_B00_CB5D             ; $CB1F: D0 3C

Loc_B00_CB21:
    LDA a:$0721                  ; $CB21: AD 21 07
    CMP #$80                     ; $CB24: C9 80
    BCC Loc_B00_CB5D             ; $CB26: 90 35
    AND #$08                     ; $CB28: 29 08
    BEQ Loc_B00_CB37             ; $CB2A: F0 0B
    LDA a:$0723                  ; $CB2C: AD 23 07
    CLC                          ; $CB2F: 18
    ADC #$0E                     ; $CB30: 69 0E
    LDX #$7E                     ; $CB32: A2 7E
    JMP Loc_B00_CB3F             ; $CB34: 4C 3F CB

Loc_B00_CB37:
    LDA a:$0723                  ; $CB37: AD 23 07
    SEC                          ; $CB3A: 38
    SBC #$06                     ; $CB3B: E9 06
    LDX #$6E                     ; $CB3D: A2 6E

Loc_B00_CB3F:
    STA a:$071F                  ; $CB3F: 8D 1F 07
    LDA a:$0720                  ; $CB42: AD 20 07
    AND #$F0                     ; $CB45: 29 F0
    CLC                          ; $CB47: 18
    ADC #$08                     ; $CB48: 69 08
    STA a:$071C                  ; $CB4A: 8D 1C 07
    STX a:$071D                  ; $CB4D: 8E 1D 07
    LDA #$00                     ; $CB50: A9 00
    STA a:$071E                  ; $CB52: 8D 1E 07
    LDA #$01                     ; $CB55: A9 01
    STA $9C                      ; $CB57: 85 9C
    LDA #$05                     ; $CB59: A9 05
    STA $9D                      ; $CB5B: 85 9D

Loc_B00_CB5D:
    RTS                          ; $CB5D: 60

Func_B00_CB5E:
    LDA $9C                      ; $CB5E: A5 9C
    BEQ Loc_B00_CB69             ; $CB60: F0 07
    DEC $9D                      ; $CB62: C6 9D
    BNE Loc_B00_CB69             ; $CB64: D0 03
    JSR Func_B00_CAF0            ; $CB66: 20 F0 CA

Loc_B00_CB69:
    RTS                          ; $CB69: 60

Func_B00_CB6A:
    LDA $9A                      ; $CB6A: A5 9A
    BEQ Loc_B00_CB6F             ; $CB6C: F0 01
    RTS                          ; $CB6E: 60

Loc_B00_CB6F:
    LDA RoundComplete                      ; $CB6F: A5 E5
    BNE Loc_B00_CBA0             ; $CB71: D0 2D
    LDA $57                      ; $CB73: A5 57
    BNE Loc_B00_CBA0             ; $CB75: D0 29
    LDA BonusModeStep                      ; $CB77: A5 8F
    BEQ Loc_B00_CB84             ; $CB79: F0 09
    LDX $E3                      ; $CB7B: A6 E3
    CPX #$0A                     ; $CB7D: E0 0A
    BNE Loc_B00_CB8C             ; $CB7F: D0 0B
    JMP Loc_B00_CB8A             ; $CB81: 4C 8A CB

Loc_B00_CB84:
    LDX $E3                      ; $CB84: A6 E3
    CPX #$64                     ; $CB86: E0 64
    BNE Loc_B00_CB8C             ; $CB88: D0 02

Loc_B00_CB8A:
    LDX #$FF                     ; $CB8A: A2 FF

Loc_B00_CB8C:
    INX                          ; $CB8C: E8
    STX $E3                      ; $CB8D: 86 E3
    CPX #$00                     ; $CB8F: E0 00
    BNE Loc_B00_CBA0             ; $CB91: D0 0D
    DEC RoundTimerUnits                      ; $CB93: C6 21
    LDA RoundTimerUnits                      ; $CB95: A5 21
    BEQ Loc_B00_CBA1             ; $CB97: F0 08
    CMP #$0A                     ; $CB99: C9 0A
    BCS Loc_B00_CBA0             ; $CB9B: B0 03
    JSR PlayTimerWarningEffect            ; $CB9D: 20 80 F0

Loc_B00_CBA0:
    RTS                          ; $CBA0: 60

Loc_B00_CBA1:
    JSR PublishHudValues            ; $CBA1: 20 70 C2
    JMP Loc_B00_D669             ; $CBA4: 4C 69 D6

Func_B00_CBA7:
    LDA #$70                     ; $CBA7: A9 70
    JSR Func_B00_CD3D            ; $CBA9: 20 3D CD
    LDA #$80                     ; $CBAC: A9 80
    JSR Func_B00_CD3D            ; $CBAE: 20 3D CD
    LDX #$A8                     ; $CBB1: A2 A8
    LDY #$04                     ; $CBB3: A0 04
    JSR Func_B00_CD34            ; $CBB5: 20 34 CD

Loc_B00_CBB8:
    RTS                          ; $CBB8: 60

Func_B00_CBB9:
    LDA $9A                      ; $CBB9: A5 9A
    BEQ Loc_B00_CBBE             ; $CBBB: F0 01
    RTS                          ; $CBBD: 60

Loc_B00_CBBE:
    LDA BonusModeStep                      ; $CBBE: A5 8F
    BEQ Loc_B00_CBC3             ; $CBC0: F0 01

Loc_B00_CBC2:
    RTS                          ; $CBC2: 60

Loc_B00_CBC3:
    LDA RoundComplete                      ; $CBC3: A5 E5
    BNE Loc_B00_CBC2             ; $CBC5: D0 FB
    LDA $57                      ; $CBC7: A5 57
    BNE Loc_B00_CBC2             ; $CBC9: D0 F7
    LDA $E4                      ; $CBCB: A5 E4
    CMP StageFruitCount                      ; $CBCD: C5 2C
    BNE Loc_B00_CBB8             ; $CBCF: D0 E7
    JSR Func_B00_CC79            ; $CBD1: 20 79 CC
    LDX #$30                     ; $CBD4: A2 30
    LDY #$30                     ; $CBD6: A0 30
    JSR Func_B00_CD4D            ; $CBD8: 20 4D CD
    INC $AA                      ; $CBDB: E6 AA
    LDA $AA                      ; $CBDD: A5 AA
    AND #$3F                     ; $CBDF: 29 3F
    CMP #$20                     ; $CBE1: C9 20
    BCC Loc_B00_CBEF             ; $CBE3: 90 0A
    LDX #$48                     ; $CBE5: A2 48
    LDY #$20                     ; $CBE7: A0 20
    JSR Func_B00_CD68            ; $CBE9: 20 68 CD
    JMP Loc_B00_CBF4             ; $CBEC: 4C F4 CB

Loc_B00_CBEF:
    LDA #$70                     ; $CBEF: A9 70
    JSR Func_B00_CD3D            ; $CBF1: 20 3D CD

Loc_B00_CBF4:
    LDA a:$0723                  ; $CBF4: AD 23 07
    SEC                          ; $CBF7: 38
    SBC a:$0783                  ; $CBF8: ED 83 07
    JSR AbsoluteByteMagnitude            ; $CBFB: 20 A1 D2
    TAX                          ; $CBFE: AA
    LDA a:$0720                  ; $CBFF: AD 20 07
    SEC                          ; $CC02: 38
    SBC a:$0780                  ; $CC03: ED 80 07
    JSR AbsoluteByteMagnitude            ; $CC06: 20 A1 D2
    TAY                          ; $CC09: A8
    CPX #$0E                     ; $CC0A: E0 0E
    BCS Loc_B00_CC41             ; $CC0C: B0 33
    CPY #$0E                     ; $CC0E: C0 0E
    BCS Loc_B00_CC41             ; $CC10: B0 2F
    LDA #$70                     ; $CC12: A9 70
    JSR Func_B00_CD3D            ; $CC14: 20 3D CD
    LDX #$3C                     ; $CC17: A2 3C
    LDY #$30                     ; $CC19: A0 30
    JSR Func_B00_DFFC            ; $CC1B: 20 FC DF
    LDA #$86                     ; $CC1E: A9 86
    JSR Func_B00_DFE8            ; $CC20: 20 E8 DF
    LDX #$34                     ; $CC23: A2 34
    LDY #$34                     ; $CC25: A0 34
    JSR Func_B00_CD83            ; $CC27: 20 83 CD
    LDX #$24                     ; $CC2A: A2 24
    LDY #$30                     ; $CC2C: A0 30
    JSR Func_B00_CD4D            ; $CC2E: 20 4D CD
    JSR Func_B00_CCF8            ; $CC31: 20 F8 CC
    JSR Func_B00_CAF0            ; $CC34: 20 F0 CA
    JSR Func_B00_CC42            ; $CC37: 20 42 CC
    LDA #$01                     ; $CC3A: A9 01
    STA RoundComplete                      ; $CC3C: 85 E5
    JSR PlayRoundClearTheme            ; $CC3E: 20 44 F1

Loc_B00_CC41:
    RTS                          ; $CC41: 60

Func_B00_CC42:
    LDA $60                      ; $CC42: A5 60
    CMP #$02                     ; $CC44: C9 02
    BEQ Loc_B00_CC54             ; $CC46: F0 0C
    LDA #$02                     ; $CC48: A9 02
    STA $67                      ; $CC4A: 85 67
    LDA #$0B                     ; $CC4C: A9 0B
    STA $61                      ; $CC4E: 85 61
    LDA #$14                     ; $CC50: A9 14
    STA $65                      ; $CC52: 85 65

Loc_B00_CC54:
    LDA $68                      ; $CC54: A5 68
    CMP #$02                     ; $CC56: C9 02
    BEQ Loc_B00_CC66             ; $CC58: F0 0C
    LDA #$02                     ; $CC5A: A9 02
    STA $6F                      ; $CC5C: 85 6F
    LDA #$0B                     ; $CC5E: A9 0B
    STA $69                      ; $CC60: 85 69
    LDA #$14                     ; $CC62: A9 14
    STA $6D                      ; $CC64: 85 6D

Loc_B00_CC66:
    LDA $70                      ; $CC66: A5 70
    CMP #$02                     ; $CC68: C9 02
    BEQ Loc_B00_CC78             ; $CC6A: F0 0C
    LDA #$02                     ; $CC6C: A9 02
    STA $77                      ; $CC6E: 85 77
    LDA #$0B                     ; $CC70: A9 0B
    STA $71                      ; $CC72: 85 71
    LDA #$14                     ; $CC74: A9 14
    STA $75                      ; $CC76: 85 75

Loc_B00_CC78:
    RTS                          ; $CC78: 60

Func_B00_CC79:
    LDA $A8                      ; $CC79: A5 A8
    BEQ Loc_B00_CC7E             ; $CC7B: F0 01
    RTS                          ; $CC7D: 60

Loc_B00_CC7E:
    LDA #$01                     ; $CC7E: A9 01
    STA $A8                      ; $CC80: 85 A8
    JSR Func_B00_CD21            ; $CC82: 20 21 CD
    LDA #$C4                     ; $CC85: A9 C4
    STA $02                      ; $CC87: 85 02
    LDA #$20                     ; $CC89: A9 20
    STA $03                      ; $CC8B: 85 03
    LDA #$DC                     ; $CC8D: A9 DC
    STA $00                      ; $CC8F: 85 00
    LDA #$CC                     ; $CC91: A9 CC
    STA $01                      ; $CC93: 85 01
    JSR QueuePpuString            ; $CC95: 20 D7 EB
    LDA #$E4                     ; $CC98: A9 E4
    STA $02                      ; $CC9A: 85 02
    LDA #$20                     ; $CC9C: A9 20
    STA $03                      ; $CC9E: 85 03
    LDA #$E3                     ; $CCA0: A9 E3
    STA $00                      ; $CCA2: 85 00
    LDA #$CC                     ; $CCA4: A9 CC
    STA $01                      ; $CCA6: 85 01
    JSR QueuePpuString            ; $CCA8: 20 D7 EB
    JSR Func_B00_CD21            ; $CCAB: 20 21 CD
    RTS                          ; $CCAE: 60

Func_B00_CCAF:
    JSR Func_B00_CD21            ; $CCAF: 20 21 CD
    LDA #$C4                     ; $CCB2: A9 C4
    STA $02                      ; $CCB4: 85 02
    LDA #$20                     ; $CCB6: A9 20
    STA $03                      ; $CCB8: 85 03
    LDA #$EA                     ; $CCBA: A9 EA
    STA $00                      ; $CCBC: 85 00
    LDA #$CC                     ; $CCBE: A9 CC
    STA $01                      ; $CCC0: 85 01
    JSR QueuePpuString            ; $CCC2: 20 D7 EB
    LDA #$E4                     ; $CCC5: A9 E4
    STA $02                      ; $CCC7: 85 02
    LDA #$20                     ; $CCC9: A9 20
    STA $03                      ; $CCCB: 85 03
    LDA #$F1                     ; $CCCD: A9 F1
    STA $00                      ; $CCCF: 85 00
    LDA #$CC                     ; $CCD1: A9 CC
    STA $01                      ; $CCD3: 85 01
    JSR QueuePpuString            ; $CCD5: 20 D7 EB
    JSR Func_B00_CD21            ; $CCD8: 20 21 CD
    RTS                          ; $CCDB: 60
    .incbin "assets/goal-banner-rows.bin", $0000, $001C
Func_B00_CCF8:
    JSR Func_B00_CD21            ; $CCF8: 20 21 CD
    LDA #$C4                     ; $CCFB: A9 C4
    STA $02                      ; $CCFD: 85 02
    LDA #$20                     ; $CCFF: A9 20
    STA $03                      ; $CD01: 85 03
    JSR Func_B00_CD15            ; $CD03: 20 15 CD
    LDA #$E4                     ; $CD06: A9 E4
    STA $02                      ; $CD08: 85 02
    LDA #$20                     ; $CD0A: A9 20
    STA $03                      ; $CD0C: 85 03
    JSR Func_B00_CD15            ; $CD0E: 20 15 CD
    JSR Func_B00_CD21            ; $CD11: 20 21 CD
    RTS                          ; $CD14: 60

Func_B00_CD15:
    LDA #$2D                     ; $CD15: A9 2D
    STA $00                      ; $CD17: 85 00
    LDA #$CD                     ; $CD19: A9 CD
    STA $01                      ; $CD1B: 85 01
    JSR QueuePpuString            ; $CD1D: 20 D7 EB
    RTS                          ; $CD20: 60

Func_B00_CD21:
    JSR PublishPpuQueue            ; $CD21: 20 08 EC
    LDA #$01                     ; $CD24: A9 01
    STA NmiFramePending                      ; $CD26: 85 26

Loc_B00_CD28:
    LDA NmiFramePending                      ; $CD28: A5 26
    BNE Loc_B00_CD28             ; $CD2A: D0 FC
    RTS                          ; $CD2C: 60
    .incbin "assets/blank-banner-row.bin", $0000, $0007
Func_B00_CD34:
    LDA #$00                     ; $CD34: A9 00
    STA $00,X                    ; $CD36: 95 00
    INX                          ; $CD38: E8
    DEY                          ; $CD39: 88
    BNE Func_B00_CD34            ; $CD3A: D0 F8
    RTS                          ; $CD3C: 60

Func_B00_CD3D:
    TAY                          ; $CD3D: A8
    LDA #$F8                     ; $CD3E: A9 F8
    JSR Func_B00_D191            ; $CD40: 20 91 D1
    JSR Func_B00_D1A1            ; $CD43: 20 A1 D1
    JSR Func_B00_D1B7            ; $CD46: 20 B7 D1
    JSR Func_B00_D1C4            ; $CD49: 20 C4 D1
    RTS                          ; $CD4C: 60

Func_B00_CD4D:
    STX $40                      ; $CD4D: 86 40
    STY $42                      ; $CD4F: 84 42
    LDY #$80                     ; $CD51: A0 80
    LDA $42                      ; $CD53: A5 42
    JSR Func_B00_D191            ; $CD55: 20 91 D1
    LDA #$E0                     ; $CD58: A9 E0
    JSR Func_B00_D1A1            ; $CD5A: 20 A1 D1
    LDA #$21                     ; $CD5D: A9 21
    JSR Func_B00_D1B7            ; $CD5F: 20 B7 D1
    LDA $40                      ; $CD62: A5 40
    JSR Func_B00_D1C4            ; $CD64: 20 C4 D1
    RTS                          ; $CD67: 60

Func_B00_CD68:
    STX $40                      ; $CD68: 86 40
    STY $42                      ; $CD6A: 84 42
    LDY #$70                     ; $CD6C: A0 70
    LDA $42                      ; $CD6E: A5 42
    JSR Func_B00_D191            ; $CD70: 20 91 D1
    LDA #$E2                     ; $CD73: A9 E2
    JSR Func_B00_D1A1            ; $CD75: 20 A1 D1
    LDA #$00                     ; $CD78: A9 00
    JSR Func_B00_D1B7            ; $CD7A: 20 B7 D1
    LDA $40                      ; $CD7D: A5 40
    JSR Func_B00_D1C4            ; $CD7F: 20 C4 D1
    RTS                          ; $CD82: 60

Func_B00_CD83:
    STX a:$071B                  ; $CD83: 8E 1B 07
    STY a:$0718                  ; $CD86: 8C 18 07
    LDA #$EF                     ; $CD89: A9 EF
    STA a:$0719                  ; $CD8B: 8D 19 07
    LDA #$01                     ; $CD8E: A9 01
    STA a:$071A                  ; $CD90: 8D 1A 07
    RTS                          ; $CD93: 60

Func_B00_CD94:
    LDA $9A                      ; $CD94: A5 9A
    BEQ Loc_B00_CD99             ; $CD96: F0 01
    RTS                          ; $CD98: 60

Loc_B00_CD99:
    LDA BonusModeStep                      ; $CD99: A5 8F
    BNE Loc_B00_CD9E             ; $CD9B: D0 01

Loc_B00_CD9D:
    RTS                          ; $CD9D: 60

Loc_B00_CD9E:
    LDA $57                      ; $CD9E: A5 57
    BNE Loc_B00_CD9D             ; $CDA0: D0 FB
    LDA $A8                      ; $CDA2: A5 A8
    BNE Loc_B00_CDAF             ; $CDA4: D0 09
    LDA #$01                     ; $CDA6: A9 01
    STA $A8                      ; $CDA8: 85 A8
    LDA #$50                     ; $CDAA: A9 50
    STA a:$0780                  ; $CDAC: 8D 80 07

Loc_B00_CDAF:
    INC $A9                      ; $CDAF: E6 A9
    LDA $A9                      ; $CDB1: A5 A9
    AND #$0F                     ; $CDB3: 29 0F
    TAX                          ; $CDB5: AA
    LDA a:$CE4F,X                ; $CDB6: BD 4F CE
    CLC                          ; $CDB9: 18
    ADC a:$0780                  ; $CDBA: 6D 80 07
    TAY                          ; $CDBD: A8
    LDX #$70                     ; $CDBE: A2 70
    JSR Func_B00_CD4D            ; $CDC0: 20 4D CD
    INC $AA                      ; $CDC3: E6 AA
    LDA $AA                      ; $CDC5: A5 AA
    AND #$3F                     ; $CDC7: 29 3F
    CMP #$20                     ; $CDC9: C9 20
    BCC Loc_B00_CDD7             ; $CDCB: 90 0A
    LDX #$80                     ; $CDCD: A2 80
    LDY #$44                     ; $CDCF: A0 44
    JSR Func_B00_CD68            ; $CDD1: 20 68 CD
    JMP Loc_B00_CDDC             ; $CDD4: 4C DC CD

Loc_B00_CDD7:
    LDA #$70                     ; $CDD7: A9 70
    JSR Func_B00_CD3D            ; $CDD9: 20 3D CD

Loc_B00_CDDC:
    LDA a:$0723                  ; $CDDC: AD 23 07
    SEC                          ; $CDDF: 38
    SBC a:$0783                  ; $CDE0: ED 83 07
    JSR AbsoluteByteMagnitude            ; $CDE3: 20 A1 D2
    TAX                          ; $CDE6: AA
    LDA a:$0720                  ; $CDE7: AD 20 07
    SEC                          ; $CDEA: 38
    SBC a:$0780                  ; $CDEB: ED 80 07
    JSR AbsoluteByteMagnitude            ; $CDEE: 20 A1 D2
    TAY                          ; $CDF1: A8
    CPX #$0E                     ; $CDF2: E0 0E
    BCS Loc_B00_CE4E             ; $CDF4: B0 58
    CPY #$0E                     ; $CDF6: C0 0E
    BCS Loc_B00_CE4E             ; $CDF8: B0 54
    JSR InitGameplayAudio            ; $CDFA: 20 DC F2
    LDA #$30                     ; $CDFD: A9 30
    JSR Func_B00_CD3D            ; $CDFF: 20 3D CD
    LDA #$70                     ; $CE02: A9 70
    JSR Func_B00_CD3D            ; $CE04: 20 3D CD
    LDX #$84                     ; $CE07: A2 84
    LDY #$50                     ; $CE09: A0 50
    JSR Func_B00_DFFC            ; $CE0B: 20 FC DF
    LDA #$86                     ; $CE0E: A9 86
    JSR Func_B00_DFE8            ; $CE10: 20 E8 DF
    LDX #$7C                     ; $CE13: A2 7C
    LDY #$54                     ; $CE15: A0 54
    JSR Func_B00_CD83            ; $CE17: 20 83 CD
    LDX #$6C                     ; $CE1A: A2 6C
    LDY #$50                     ; $CE1C: A0 50
    JSR Func_B00_CD4D            ; $CE1E: 20 4D CD
    JSR Func_B00_CAF0            ; $CE21: 20 F0 CA
    JSR Func_B00_D068            ; $CE24: 20 68 D0
    JSR Func_B00_C9A1            ; $CE27: 20 A1 C9
    LDA #$02                     ; $CE2A: A9 02
    JSR BusyDelayUnits            ; $CE2C: 20 0C C6
    JSR Func_B00_CE5F            ; $CE2F: 20 5F CE
    JSR PlayCollectRewardEffect            ; $CE32: 20 9A F0
    LDA #$03                     ; $CE35: A9 03
    JSR BusyDelayUnits            ; $CE37: 20 0C C6
    JSR Func_B00_CE88            ; $CE3A: 20 88 CE
    JSR PlayRewardOrActorHitEffect            ; $CE3D: 20 B1 F0
    LDA #$04                     ; $CE40: A9 04
    JSR BusyDelayUnits            ; $CE42: 20 0C C6
    JSR InitInterleavedScoreAudio            ; $CE45: 20 D4 F2
    JSR AwardExtraLife            ; $CE48: 20 43 C8
    JMP FinishCurrentRound            ; $CE4B: 4C 77 C2

Loc_B00_CE4E:
    RTS                          ; $CE4E: 60
    .incbin "assets/bonus-goal-bob-deltas.bin", $0000, $0010
Func_B00_CE5F:
    JSR Func_B00_CE79            ; $CE5F: 20 79 CE
    LDY #$40                     ; $CE62: A0 40
    LDA #$48                     ; $CE64: A9 48
    JSR Func_B00_D191            ; $CE66: 20 91 D1
    LDA #$08                     ; $CE69: A9 08
    JSR Func_B00_D1A1            ; $CE6B: 20 A1 D1
    LDA #$01                     ; $CE6E: A9 01
    JSR Func_B00_D1B7            ; $CE70: 20 B7 D1
    LDA #$78                     ; $CE73: A9 78
    JSR Func_B00_D1C4            ; $CE75: 20 C4 D1
    RTS                          ; $CE78: 60

Func_B00_CE79:
    LDA #$F8                     ; $CE79: A9 F8
    STA a:$0718                  ; $CE7B: 8D 18 07
    STA a:$0719                  ; $CE7E: 8D 19 07
    STA a:$071A                  ; $CE81: 8D 1A 07
    STA a:$071B                  ; $CE84: 8D 1B 07
    RTS                          ; $CE87: 60

Func_B00_CE88:
    LDY #$40                     ; $CE88: A0 40
    LDX #$00                     ; $CE8A: A2 00

Loc_B00_CE8C:
    LDA a:$CEAF,X                ; $CE8C: BD AF CE
    JSR Func_B00_D191            ; $CE8F: 20 91 D1
    LDA a:$CEB3,X                ; $CE92: BD B3 CE
    JSR Func_B00_D1A1            ; $CE95: 20 A1 D1
    LDA a:$CEB7,X                ; $CE98: BD B7 CE
    JSR Func_B00_D1B7            ; $CE9B: 20 B7 D1
    LDA a:$CEBB,X                ; $CE9E: BD BB CE
    JSR Func_B00_D1C4            ; $CEA1: 20 C4 D1
    TYA                          ; $CEA4: 98
    CLC                          ; $CEA5: 18
    ADC #$10                     ; $CEA6: 69 10
    TAY                          ; $CEA8: A8
    INX                          ; $CEA9: E8
    CPX #$04                     ; $CEAA: E0 04
    BNE Loc_B00_CE8C             ; $CEAC: D0 DE
    RTS                          ; $CEAE: 60
    .incbin "assets/bonus-reward-oam.bin", $0000, $0010
Func_B00_CEBF:
    LDX #$00                     ; $CEBF: A2 00

Loc_B00_CEC1:
    LDA a:$CECC,X                ; $CEC1: BD CC CE
    STA $78,X                    ; $CEC4: 95 78
    INX                          ; $CEC6: E8
    CPX #$10                     ; $CEC7: E0 10
    BNE Loc_B00_CEC1             ; $CEC9: D0 F6
    RTS                          ; $CECB: 60
    .incbin "assets/bonus-hazard-config.bin", $0000, $0020
Func_B00_CEEC:
    LDA $9A                      ; $CEEC: A5 9A
    BEQ Loc_B00_CEF1             ; $CEEE: F0 01
    RTS                          ; $CEF0: 60

Loc_B00_CEF1:
    LDA BonusModeStep                      ; $CEF1: A5 8F
    BNE Loc_B00_CEF6             ; $CEF3: D0 01
    RTS                          ; $CEF5: 60

Loc_B00_CEF6:
    LDA $57                      ; $CEF6: A5 57
    BNE Loc_B00_CF36             ; $CEF8: D0 3C
    LDA #$00                     ; $CEFA: A9 00
    STA $44                      ; $CEFC: 85 44
    LDA #$00                     ; $CEFE: A9 00
    STA $45                      ; $CF00: 85 45
    LDA BonusModeStep                      ; $CF02: A5 8F
    STA $47                      ; $CF04: 85 47

Loc_B00_CF06:
    LDX $44                      ; $CF06: A6 44
    LDY #$00                     ; $CF08: A0 00

Loc_B00_CF0A:
    LDA $78,X                    ; $CF0A: B5 78
    STA a:$58,Y                  ; $CF0C: 99 58 00
    INX                          ; $CF0F: E8
    INY                          ; $CF10: C8
    CPY #$04                     ; $CF11: C0 04
    BNE Loc_B00_CF0A             ; $CF13: D0 F5
    JSR Func_B00_CF37            ; $CF15: 20 37 CF
    LDX $44                      ; $CF18: A6 44
    LDY #$00                     ; $CF1A: A0 00

Loc_B00_CF1C:
    LDA a:$58,Y                  ; $CF1C: B9 58 00
    STA $78,X                    ; $CF1F: 95 78
    INX                          ; $CF21: E8
    INY                          ; $CF22: C8
    CPY #$04                     ; $CF23: C0 04
    BNE Loc_B00_CF1C             ; $CF25: D0 F5
    LDA $44                      ; $CF27: A5 44
    CLC                          ; $CF29: 18
    ADC #$04                     ; $CF2A: 69 04
    STA $44                      ; $CF2C: 85 44
    INC $45                      ; $CF2E: E6 45
    LDA $45                      ; $CF30: A5 45
    CMP $47                      ; $CF32: C5 47
    BNE Loc_B00_CF06             ; $CF34: D0 D0

Loc_B00_CF36:
    RTS                          ; $CF36: 60

Func_B00_CF37:
    LDA $58                      ; $CF37: A5 58
    BNE Loc_B00_CF78             ; $CF39: D0 3D
    INC $5A                      ; $CF3B: E6 5A
    LDA $5A                      ; $CF3D: A5 5A
    CMP #$64                     ; $CF3F: C9 64
    BNE Loc_B00_CF67             ; $CF41: D0 24
    LDY $45                      ; $CF43: A4 45
    LDX $44                      ; $CF45: A6 44
    LDA a:$CEDC,Y                ; $CF47: B9 DC CE
    STA a:$0730,X                ; $CF4A: 9D 30 07
    LDA a:$CEE0,Y                ; $CF4D: B9 E0 CE
    STA a:$0731,X                ; $CF50: 9D 31 07
    LDA a:$CEE4,Y                ; $CF53: B9 E4 CE
    STA a:$0732,X                ; $CF56: 9D 32 07
    LDA a:$CEE8,Y                ; $CF59: B9 E8 CE
    STA a:$0733,X                ; $CF5C: 9D 33 07
    LDA #$01                     ; $CF5F: A9 01
    STA $58                      ; $CF61: 85 58
    LDA #$00                     ; $CF63: A9 00
    STA $5A                      ; $CF65: 85 5A

Loc_B00_CF67:
    RTS                          ; $CF67: 60

Loc_B00_CF68:
    LDX $44                      ; $CF68: A6 44
    LDA #$60                     ; $CF6A: A9 60
    STA a:$0731,X                ; $CF6C: 9D 31 07
    LDA #$00                     ; $CF6F: A9 00
    STA $58                      ; $CF71: 85 58
    LDA #$00                     ; $CF73: A9 00
    STA $5A                      ; $CF75: 85 5A
    RTS                          ; $CF77: 60

Loc_B00_CF78:
    JSR Func_B00_CFD2            ; $CF78: 20 D2 CF
    LDX $44                      ; $CF7B: A6 44
    LDA a:$0731,X                ; $CF7D: BD 31 07
    CLC                          ; $CF80: 18
    ADC #$01                     ; $CF81: 69 01
    AND #$F3                     ; $CF83: 29 F3
    STA a:$0731,X                ; $CF85: 9D 31 07
    LDA $59                      ; $CF88: A5 59
    BEQ Loc_B00_CF99             ; $CF8A: F0 0D
    INC a:$0733,X                ; $CF8C: FE 33 07
    LDA a:$0733,X                ; $CF8F: BD 33 07
    CMP #$F8                     ; $CF92: C9 F8
    BNE Loc_B00_CFA4             ; $CF94: D0 0E
    JMP Loc_B00_CF68             ; $CF96: 4C 68 CF

Loc_B00_CF99:
    DEC a:$0733,X                ; $CF99: DE 33 07
    LDA a:$0733,X                ; $CF9C: BD 33 07
    BNE Loc_B00_CFA4             ; $CF9F: D0 03
    JMP Loc_B00_CF68             ; $CFA1: 4C 68 CF

Loc_B00_CFA4:
    LDA $5B                      ; $CFA4: A5 5B
    BEQ Loc_B00_CFBE             ; $CFA6: F0 16
    INC a:$0730,X                ; $CFA8: FE 30 07
    INC $5A                      ; $CFAB: E6 5A
    LDA $5A                      ; $CFAD: A5 5A
    CMP #$28                     ; $CFAF: C9 28
    BNE Loc_B00_CFD1             ; $CFB1: D0 1E
    LDA #$00                     ; $CFB3: A9 00
    STA $5A                      ; $CFB5: 85 5A
    LDA #$00                     ; $CFB7: A9 00
    STA $5B                      ; $CFB9: 85 5B
    JMP Loc_B00_CFD1             ; $CFBB: 4C D1 CF

Loc_B00_CFBE:
    DEC a:$0730,X                ; $CFBE: DE 30 07
    INC $5A                      ; $CFC1: E6 5A
    LDA $5A                      ; $CFC3: A5 5A
    CMP #$28                     ; $CFC5: C9 28
    BNE Loc_B00_CFD1             ; $CFC7: D0 08
    LDA #$00                     ; $CFC9: A9 00
    STA $5A                      ; $CFCB: 85 5A
    LDA #$01                     ; $CFCD: A9 01
    STA $5B                      ; $CFCF: 85 5B

Loc_B00_CFD1:
    RTS                          ; $CFD1: 60

Func_B00_CFD2:
    LDX $44                      ; $CFD2: A6 44
    LDA a:$0723                  ; $CFD4: AD 23 07
    CLC                          ; $CFD7: 18
    ADC #$08                     ; $CFD8: 69 08
    STA $46                      ; $CFDA: 85 46
    LDA a:$0733,X                ; $CFDC: BD 33 07
    CLC                          ; $CFDF: 18
    ADC #$04                     ; $CFE0: 69 04
    SEC                          ; $CFE2: 38
    SBC $46                      ; $CFE3: E5 46
    JSR AbsoluteByteMagnitude            ; $CFE5: 20 A1 D2
    CMP #$08                     ; $CFE8: C9 08
    BCS Loc_B00_D007             ; $CFEA: B0 1B
    LDA a:$0720                  ; $CFEC: AD 20 07
    CLC                          ; $CFEF: 18
    ADC #$08                     ; $CFF0: 69 08
    STA $46                      ; $CFF2: 85 46
    LDA a:$0730,X                ; $CFF4: BD 30 07
    CLC                          ; $CFF7: 18
    ADC #$04                     ; $CFF8: 69 04
    SEC                          ; $CFFA: 38
    SBC $46                      ; $CFFB: E5 46
    JSR AbsoluteByteMagnitude            ; $CFFD: 20 A1 D2
    CMP #$08                     ; $D000: C9 08
    BCS Loc_B00_D007             ; $D002: B0 03
    JMP Loc_B00_D669             ; $D004: 4C 69 D6

Loc_B00_D007:
    RTS                          ; $D007: 60

Func_B00_D008:
    LDA $9A                      ; $D008: A5 9A
    BEQ Loc_B00_D00D             ; $D00A: F0 01
    RTS                          ; $D00C: 60

Loc_B00_D00D:
    LDA $8C                      ; $D00D: A5 8C
    BEQ Loc_B00_D022             ; $D00F: F0 11
    INC $8D                      ; $D011: E6 8D
    LDA $8D                      ; $D013: A5 8D
    CMP #$0A                     ; $D015: C9 0A
    BNE Loc_B00_D022             ; $D017: D0 09
    LDA #$60                     ; $D019: A9 60
    JSR Func_B00_D034            ; $D01B: 20 34 D0
    LDA #$00                     ; $D01E: A9 00
    STA $8C                      ; $D020: 85 8C

Loc_B00_D022:
    RTS                          ; $D022: 60

Func_B00_D023:
    STX a:$0713                  ; $D023: 8E 13 07
    TXA                          ; $D026: 8A
    CLC                          ; $D027: 18
    ADC #$08                     ; $D028: 69 08
    STA a:$0717                  ; $D02A: 8D 17 07
    STY a:$0710                  ; $D02D: 8C 10 07
    STY a:$0714                  ; $D030: 8C 14 07
    RTS                          ; $D033: 60

Func_B00_D034:
    STA a:$0711                  ; $D034: 8D 11 07
    CLC                          ; $D037: 18
    ADC #$01                     ; $D038: 69 01
    STA a:$0715                  ; $D03A: 8D 15 07
    RTS                          ; $D03D: 60

Func_B00_D03E:
    LDX #$00                     ; $D03E: A2 00

Loc_B00_D040:
    LDA a:StageCellBuffer,X                ; $D040: BD 00 06
    CMP #$05                     ; $D043: C9 05
    BEQ Loc_B00_D053             ; $D045: F0 0C
    CMP #$06                     ; $D047: C9 06
    BEQ Loc_B00_D053             ; $D049: F0 08
    CMP #$08                     ; $D04B: C9 08
    BEQ Loc_B00_D053             ; $D04D: F0 04
    CMP #$09                     ; $D04F: C9 09
    BNE Loc_B00_D058             ; $D051: D0 05

Loc_B00_D053:
    LDA #$00                     ; $D053: A9 00
    STA a:StageCellBuffer,X                ; $D055: 9D 00 06

Loc_B00_D058:
    INX                          ; $D058: E8
    BNE Loc_B00_D040             ; $D059: D0 E5
    RTS                          ; $D05B: 60

Func_B00_D05C:
    LDX #$90                     ; $D05C: A2 90
    LDY #$0A                     ; $D05E: A0 0A
    JSR Func_B00_CD34            ; $D060: 20 34 CD
    LDA #$00                     ; $D063: A9 00
    STA $E4                      ; $D065: 85 E4
    RTS                          ; $D067: 60

Func_B00_D068:
    LDA #$90                     ; $D068: A9 90
    JSR Func_B00_CD3D            ; $D06A: 20 3D CD
    LDA #$A0                     ; $D06D: A9 A0
    JSR Func_B00_CD3D            ; $D06F: 20 3D CD
    LDA #$B0                     ; $D072: A9 B0
    JSR Func_B00_CD3D            ; $D074: 20 3D CD
    LDA #$C0                     ; $D077: A9 C0
    JSR Func_B00_CD3D            ; $D079: 20 3D CD
    LDA #$D0                     ; $D07C: A9 D0
    JSR Func_B00_CD3D            ; $D07E: 20 3D CD
    RTS                          ; $D081: 60

Func_B00_D082:
    LDA $9A                      ; $D082: A5 9A
    BEQ Loc_B00_D087             ; $D084: F0 01
    RTS                          ; $D086: 60

Loc_B00_D087:
    LDA #$90                     ; $D087: A9 90
    STA $06                      ; $D089: 85 06
    LDA #$00                     ; $D08B: A9 00
    STA $07                      ; $D08D: 85 07
    LDA #$90                     ; $D08F: A9 90
    STA $08                      ; $D091: 85 08
    LDA #$07                     ; $D093: A9 07
    STA $09                      ; $D095: 85 09
    LDA StageFruitCount                      ; $D097: A5 2C
    STA $49                      ; $D099: 85 49

Loc_B00_D09B:
    LDY #$00                     ; $D09B: A0 00
    LDA ($06),Y                  ; $D09D: B1 06
    STA $58                      ; $D09F: 85 58
    INY                          ; $D0A1: C8
    LDA ($06),Y                  ; $D0A2: B1 06
    STA $59                      ; $D0A4: 85 59
    LDY #$03                     ; $D0A6: A0 03

Loc_B00_D0A8:
    LDA ($08),Y                  ; $D0A8: B1 08
    STA a:$5A,Y                  ; $D0AA: 99 5A 00
    DEY                          ; $D0AD: 88
    BPL Loc_B00_D0A8             ; $D0AE: 10 F8
    JSR Func_B00_D0DB            ; $D0B0: 20 DB D0
    LDY #$00                     ; $D0B3: A0 00
    LDA $58                      ; $D0B5: A5 58
    STA ($06),Y                  ; $D0B7: 91 06
    INY                          ; $D0B9: C8
    LDA $59                      ; $D0BA: A5 59
    STA ($06),Y                  ; $D0BC: 91 06
    LDY #$03                     ; $D0BE: A0 03

Loc_B00_D0C0:
    LDA a:$5A,Y                  ; $D0C0: B9 5A 00
    STA ($08),Y                  ; $D0C3: 91 08
    DEY                          ; $D0C5: 88
    BPL Loc_B00_D0C0             ; $D0C6: 10 F8
    LDA $06                      ; $D0C8: A5 06
    CLC                          ; $D0CA: 18
    ADC #$02                     ; $D0CB: 69 02
    STA $06                      ; $D0CD: 85 06
    LDA $08                      ; $D0CF: A5 08
    CLC                          ; $D0D1: 18
    ADC #$10                     ; $D0D2: 69 10
    STA $08                      ; $D0D4: 85 08
    DEC $49                      ; $D0D6: C6 49
    BNE Loc_B00_D09B             ; $D0D8: D0 C1
    RTS                          ; $D0DA: 60

Func_B00_D0DB:
    LDA $58                      ; $D0DB: A5 58
    BNE Loc_B00_D117             ; $D0DD: D0 38
    LDA $57                      ; $D0DF: A5 57
    BNE Loc_B00_D116             ; $D0E1: D0 33
    LDA RoundComplete                      ; $D0E3: A5 E5
    BNE Loc_B00_D116             ; $D0E5: D0 2F
    JSR Func_B00_D15D            ; $D0E7: 20 5D D1
    LDA $5D                      ; $D0EA: A5 5D
    SEC                          ; $D0EC: 38
    SBC a:$0723                  ; $D0ED: ED 23 07
    JSR AbsoluteByteMagnitude            ; $D0F0: 20 A1 D2
    TAX                          ; $D0F3: AA
    LDA $5A                      ; $D0F4: A5 5A
    SEC                          ; $D0F6: 38
    SBC a:$0720                  ; $D0F7: ED 20 07
    JSR AbsoluteByteMagnitude            ; $D0FA: 20 A1 D2
    TAY                          ; $D0FD: A8
    CPX #$0C                     ; $D0FE: E0 0C
    BCS Loc_B00_D116             ; $D100: B0 14
    CPY #$0C                     ; $D102: C0 0C
    BCS Loc_B00_D116             ; $D104: B0 10
    LDA #$01                     ; $D106: A9 01
    STA $58                      ; $D108: 85 58
    LDA #$1E                     ; $D10A: A9 1E
    STA $59                      ; $D10C: 85 59
    JSR PlayCollectRewardEffect            ; $D10E: 20 9A F0
    JSR AddEightScoreUnits            ; $D111: 20 AB C6
    INC $E4                      ; $D114: E6 E4

Loc_B00_D116:
    RTS                          ; $D116: 60

Loc_B00_D117:
    LDA $59                      ; $D117: A5 59
    BEQ Loc_B00_D157             ; $D119: F0 3C
    DEC $59                      ; $D11B: C6 59
    LDX #$60                     ; $D11D: A2 60
    CMP #$01                     ; $D11F: C9 01
    BEQ Loc_B00_D13D             ; $D121: F0 1A
    LDX #$CC                     ; $D123: A2 CC
    CMP #$0F                     ; $D125: C9 0F
    BCC Loc_B00_D13D             ; $D127: 90 14
    LDX #$CA                     ; $D129: A2 CA
    CMP #$15                     ; $D12B: C9 15
    BCC Loc_B00_D13D             ; $D12D: 90 0E
    LDX #$C8                     ; $D12F: A2 C8
    CMP #$18                     ; $D131: C9 18
    BCC Loc_B00_D13D             ; $D133: 90 08
    LDX #$C6                     ; $D135: A2 C6
    CMP #$1B                     ; $D137: C9 1B
    BCC Loc_B00_D13D             ; $D139: 90 02
    LDX #$C4                     ; $D13B: A2 C4

Loc_B00_D13D:
    TXA                          ; $D13D: 8A
    LDY $08                      ; $D13E: A4 08
    STA $5B                      ; $D140: 85 5B
    JSR Func_B00_D1A1            ; $D142: 20 A1 D1
    LDA #$02                     ; $D145: A9 02
    STA $5C                      ; $D147: 85 5C
    JSR Func_B00_D1B7            ; $D149: 20 B7 D1
    LDA $5A                      ; $D14C: A5 5A
    SEC                          ; $D14E: 38
    SBC #$01                     ; $D14F: E9 01
    STA $5A                      ; $D151: 85 5A
    JSR Func_B00_D191            ; $D153: 20 91 D1
    RTS                          ; $D156: 60

Loc_B00_D157:
    LDA $08                      ; $D157: A5 08
    JSR Func_B00_CD3D            ; $D159: 20 3D CD
    RTS                          ; $D15C: 60

Func_B00_D15D:
    LDA BonusModeStep                      ; $D15D: A5 8F
    BEQ Loc_B00_D190             ; $D15F: F0 2F
    LDA $59                      ; $D161: A5 59
    BEQ Loc_B00_D17C             ; $D163: F0 17
    LDA $5A                      ; $D165: A5 5A
    CLC                          ; $D167: 18
    ADC BonusModeStep                      ; $D168: 65 8F
    STA $5A                      ; $D16A: 85 5A
    LDY $08                      ; $D16C: A4 08
    JSR Func_B00_D191            ; $D16E: 20 91 D1
    CMP #$A0                     ; $D171: C9 A0
    BCC Loc_B00_D190             ; $D173: 90 1B
    LDA #$00                     ; $D175: A9 00
    STA $59                      ; $D177: 85 59
    JMP Loc_B00_D190             ; $D179: 4C 90 D1

Loc_B00_D17C:
    LDA $5A                      ; $D17C: A5 5A
    SEC                          ; $D17E: 38
    SBC BonusModeStep                      ; $D17F: E5 8F
    STA $5A                      ; $D181: 85 5A
    LDY $08                      ; $D183: A4 08
    JSR Func_B00_D191            ; $D185: 20 91 D1
    CMP #$60                     ; $D188: C9 60
    BCS Loc_B00_D190             ; $D18A: B0 04
    LDA #$01                     ; $D18C: A9 01
    STA $59                      ; $D18E: 85 59

Loc_B00_D190:
    RTS                          ; $D190: 60

Func_B00_D191:
    STA a:OamBuffer,Y                ; $D191: 99 00 07
    STA a:$0704,Y                ; $D194: 99 04 07
    CLC                          ; $D197: 18
    ADC #$08                     ; $D198: 69 08
    STA a:$0708,Y                ; $D19A: 99 08 07
    STA a:$070C,Y                ; $D19D: 99 0C 07
    RTS                          ; $D1A0: 60

Func_B00_D1A1:
    STA a:$0701,Y                ; $D1A1: 99 01 07
    CLC                          ; $D1A4: 18
    ADC #$01                     ; $D1A5: 69 01
    STA a:$0705,Y                ; $D1A7: 99 05 07
    CLC                          ; $D1AA: 18
    ADC #$0F                     ; $D1AB: 69 0F
    STA a:$070D,Y                ; $D1AD: 99 0D 07
    CLC                          ; $D1B0: 18
    ADC #$01                     ; $D1B1: 69 01
    STA a:$0709,Y                ; $D1B3: 99 09 07
    RTS                          ; $D1B6: 60

Func_B00_D1B7:
    STA a:$0702,Y                ; $D1B7: 99 02 07
    STA a:$0706,Y                ; $D1BA: 99 06 07
    STA a:$070A,Y                ; $D1BD: 99 0A 07
    STA a:$070E,Y                ; $D1C0: 99 0E 07
    RTS                          ; $D1C3: 60

Func_B00_D1C4:
    STA a:$0703,Y                ; $D1C4: 99 03 07
    STA a:$070F,Y                ; $D1C7: 99 0F 07
    CLC                          ; $D1CA: 18
    ADC #$08                     ; $D1CB: 69 08
    STA a:$0707,Y                ; $D1CD: 99 07 07
    STA a:$070B,Y                ; $D1D0: 99 0B 07
    RTS                          ; $D1D3: 60

Func_B00_D1D4:
    LDX #$00                     ; $D1D4: A2 00
    TXA                          ; $D1D6: 8A
    LDY #$04                     ; $D1D7: A0 04

Loc_B00_D1D9:
    STA $88,X                    ; $D1D9: 95 88
    INX                          ; $D1DB: E8
    DEY                          ; $D1DC: 88
    BNE Loc_B00_D1D9             ; $D1DD: D0 FA
    RTS                          ; $D1DF: 60

Func_B00_D1E0:
    LDA BonusModeStep                      ; $D1E0: A5 8F
    BEQ Loc_B00_D1F2             ; $D1E2: F0 0E
    LDA #$60                     ; $D1E4: A9 60
    LDY #$E0                     ; $D1E6: A0 E0
    JSR Func_B00_D1A1            ; $D1E8: 20 A1 D1
    LDA #$60                     ; $D1EB: A9 60
    LDY #$F0                     ; $D1ED: A0 F0
    JSR Func_B00_D1A1            ; $D1EF: 20 A1 D1

Loc_B00_D1F2:
    RTS                          ; $D1F2: 60

Func_B00_D1F3:
    LDA $9A                      ; $D1F3: A5 9A
    BEQ Loc_B00_D1F8             ; $D1F5: F0 01
    RTS                          ; $D1F7: 60

Loc_B00_D1F8:
    LDA #$88                     ; $D1F8: A9 88
    STA $02                      ; $D1FA: 85 02
    LDA #$00                     ; $D1FC: A9 00
    STA $03                      ; $D1FE: 85 03
    LDA #$E0                     ; $D200: A9 E0
    STA $45                      ; $D202: 85 45
    LDA #$02                     ; $D204: A9 02
    STA $46                      ; $D206: 85 46

Loc_B00_D208:
    JSR Func_B00_D21E            ; $D208: 20 1E D2
    LDA $02                      ; $D20B: A5 02
    CLC                          ; $D20D: 18
    ADC #$02                     ; $D20E: 69 02
    STA $02                      ; $D210: 85 02
    LDA $45                      ; $D212: A5 45
    CLC                          ; $D214: 18
    ADC #$10                     ; $D215: 69 10
    STA $45                      ; $D217: 85 45
    DEC $46                      ; $D219: C6 46
    BNE Loc_B00_D208             ; $D21B: D0 EB
    RTS                          ; $D21D: 60

Func_B00_D21E:
    LDY #$00                     ; $D21E: A0 00
    LDA ($02),Y                  ; $D220: B1 02
    BEQ Loc_B00_D23A             ; $D222: F0 16
    INY                          ; $D224: C8
    LDA ($02),Y                  ; $D225: B1 02
    SEC                          ; $D227: 38
    SBC #$01                     ; $D228: E9 01
    STA ($02),Y                  ; $D22A: 91 02
    BNE Loc_B00_D23A             ; $D22C: D0 0C
    DEY                          ; $D22E: 88
    LDA #$00                     ; $D22F: A9 00
    STA ($02),Y                  ; $D231: 91 02
    LDA #$C0                     ; $D233: A9 C0
    LDY $45                      ; $D235: A4 45
    JSR Func_B00_D1A1            ; $D237: 20 A1 D1

Loc_B00_D23A:
    RTS                          ; $D23A: 60

Func_B00_D23B:
    LDA #$88                     ; $D23B: A9 88
    STA $02                      ; $D23D: 85 02
    LDA #$00                     ; $D23F: A9 00
    STA $03                      ; $D241: 85 03
    LDA #$E0                     ; $D243: A9 E0
    STA $45                      ; $D245: 85 45
    LDA #$02                     ; $D247: A9 02
    STA $46                      ; $D249: 85 46
    LDA #$01                     ; $D24B: A9 01
    STA $44                      ; $D24D: 85 44

Loc_B00_D24F:
    JSR Func_B00_D267            ; $D24F: 20 67 D2
    LDA $02                      ; $D252: A5 02
    CLC                          ; $D254: 18
    ADC #$02                     ; $D255: 69 02
    STA $02                      ; $D257: 85 02
    LDA $45                      ; $D259: A5 45
    CLC                          ; $D25B: 18
    ADC #$10                     ; $D25C: 69 10
    STA $45                      ; $D25E: 85 45
    DEC $46                      ; $D260: C6 46
    BNE Loc_B00_D24F             ; $D262: D0 EB
    LDA $44                      ; $D264: A5 44
    RTS                          ; $D266: 60

Func_B00_D267:
    LDY #$00                     ; $D267: A0 00
    LDA ($02),Y                  ; $D269: B1 02
    BNE Loc_B00_D2A0             ; $D26B: D0 33
    LDY $45                      ; $D26D: A4 45
    LDA WorkPositionX                      ; $D26F: A5 28
    CLC                          ; $D271: 18
    ADC #$08                     ; $D272: 69 08
    AND #$F0                     ; $D274: 29 F0
    CMP a:$0703,Y                ; $D276: D9 03 07
    BNE Loc_B00_D2A0             ; $D279: D0 25
    LDA WorkPositionY                      ; $D27B: A5 29
    CLC                          ; $D27D: 18
    ADC #$10                     ; $D27E: 69 10
    AND #$F0                     ; $D280: 29 F0
    CMP a:OamBuffer,Y                ; $D282: D9 00 07
    BNE Loc_B00_D2A0             ; $D285: D0 19
    LDY #$00                     ; $D287: A0 00
    LDA #$01                     ; $D289: A9 01
    STA ($02),Y                  ; $D28B: 91 02
    INY                          ; $D28D: C8
    LDA #$03                     ; $D28E: A9 03
    STA ($02),Y                  ; $D290: 91 02
    LDA #$C2                     ; $D292: A9 C2
    LDY $45                      ; $D294: A4 45
    JSR Func_B00_D1A1            ; $D296: 20 A1 D1
    LDA #$00                     ; $D299: A9 00
    STA $44                      ; $D29B: 85 44
    JSR PlayStunEnemyEffect            ; $D29D: 20 C8 F0

Loc_B00_D2A0:
    RTS                          ; $D2A0: 60

AbsoluteByteMagnitude:
    CMP #$80                     ; $D2A1: C9 80
    BCC AbsoluteByteMagnitudeDone             ; $D2A3: 90 05
    EOR #$FF                     ; $D2A5: 49 FF
    CLC                          ; $D2A7: 18
    ADC #$01                     ; $D2A8: 69 01

AbsoluteByteMagnitudeDone:
    RTS                          ; $D2AA: 60

ApplyVerticalMotionDelta:
    CLC                          ; $D2AB: 18
    ADC a:VerticalMotionDeltas,X    ; $D2AC: 7D D5 DF
    TAY                          ; $D2AF: A8
    CPX #$0B                     ; $D2B0: E0 0B
    BCS VerticalMotionDeltaDone             ; $D2B2: B0 07
    CMP #$C8                     ; $D2B4: C9 C8
    BCC VerticalMotionDeltaDone             ; $D2B6: 90 03
    LDA #$00                     ; $D2B8: A9 00
    TAY                          ; $D2BA: A8

VerticalMotionDeltaDone:
    RTS                          ; $D2BB: 60

Func_B00_D2BC:
    STX $C0                      ; $D2BC: 86 C0
    STY $C1                      ; $D2BE: 84 C1
    LDA #$00                     ; $D2C0: A9 00
    STA $0F                      ; $D2C2: 85 0F
    LDA $5F                      ; $D2C4: A5 5F
    BNE Loc_B00_D2DA             ; $D2C6: D0 12
    LDX $D3                      ; $D2C8: A6 D3
    LDY $D0                      ; $D2CA: A4 D0
    JSR Func_B00_E07B            ; $D2CC: 20 7B E0
    BNE Loc_B00_D2DD             ; $D2CF: D0 0C
    LDX $D3                      ; $D2D1: A6 D3
    LDY $D0                      ; $D2D3: A4 D0
    JSR Func_B00_E042            ; $D2D5: 20 42 E0
    BNE Loc_B00_D2DD             ; $D2D8: D0 03

Loc_B00_D2DA:
    JMP Func_B00_D532            ; $D2DA: 4C 32 D5

Loc_B00_D2DD:
    LDA $5C                      ; $D2DD: A5 5C
    BEQ Func_B00_D31C            ; $D2DF: F0 3B
    LDA $D0                      ; $D2E1: A5 D0
    CMP #$D0                     ; $D2E3: C9 D0
    BEQ Loc_B00_D306             ; $D2E5: F0 1F
    LDA $D0                      ; $D2E7: A5 D0
    AND #$0F                     ; $D2E9: 29 0F
    BNE Loc_B00_D2F8             ; $D2EB: D0 0B
    LDX $D3                      ; $D2ED: A6 D3
    LDY $D0                      ; $D2EF: A4 D0
    JSR Func_B00_E042            ; $D2F1: 20 42 E0
    CMP #$03                     ; $D2F4: C9 03
    BNE Loc_B00_D2FF             ; $D2F6: D0 07

Loc_B00_D2F8:
    LDA #$04                     ; $D2F8: A9 04
    STA $0F                      ; $D2FA: 85 0F
    JMP Func_B00_D532            ; $D2FC: 4C 32 D5

Loc_B00_D2FF:
    LDA #$00                     ; $D2FF: A9 00
    STA $5C                      ; $D301: 85 5C
    JMP Func_B00_D31C            ; $D303: 4C 1C D3

Loc_B00_D306:
    JSR Func_B00_D846            ; $D306: 20 46 D8
    LDA #$00                     ; $D309: A9 00
    STA $0F                      ; $D30B: 85 0F
    JMP Func_B00_D532            ; $D30D: 4C 32 D5

Func_B00_D310:
    LDA $D0                      ; $D310: A5 D0
    SEC                          ; $D312: 38
    SBC a:$0720                  ; $D313: ED 20 07
    JSR AbsoluteByteMagnitude            ; $D316: 20 A1 D2
    CMP #$02                     ; $D319: C9 02
    RTS                          ; $D31B: 60

Func_B00_D31C:
    JSR Func_B00_D310            ; $D31C: 20 10 D3
    BCC Loc_B00_D324             ; $D31F: 90 03
    JMP Loc_B00_D3C2             ; $D321: 4C C2 D3

Loc_B00_D324:
    LDA $D3                      ; $D324: A5 D3
    CMP a:$0723                  ; $D326: CD 23 07
    BCC Loc_B00_D371             ; $D329: 90 46
    LDX $D3                      ; $D32B: A6 D3
    LDY $D0                      ; $D32D: A4 D0
    JSR Func_B00_E07B            ; $D32F: 20 7B E0
    BEQ Loc_B00_D338             ; $D332: F0 04
    CMP #$03                     ; $D334: C9 03
    BNE Loc_B00_D3B7             ; $D336: D0 7F

Loc_B00_D338:
    LDA #$02                     ; $D338: A9 02
    STA $0F                      ; $D33A: 85 0F
    LDA $D3                      ; $D33C: A5 D3
    CMP #$10                     ; $D33E: C9 10
    BCC Loc_B00_D36A             ; $D340: 90 28
    LDX $D3                      ; $D342: A6 D3
    LDY $D0                      ; $D344: A4 D0
    JSR Func_B00_E042            ; $D346: 20 42 E0
    LDY #$0F                     ; $D349: A0 0F
    LDA ($00),Y                  ; $D34B: B1 00
    BNE Loc_B00_D36A             ; $D34D: D0 1B
    LDX $D3                      ; $D34F: A6 D3
    LDY $D0                      ; $D351: A4 D0
    JSR Func_B00_E0AB            ; $D353: 20 AB E0
    BNE Loc_B00_D36A             ; $D356: D0 12
    LDA $D3                      ; $D358: A5 D3
    AND #$0F                     ; $D35A: 29 0F
    BNE Loc_B00_D36A             ; $D35C: D0 0C
    LDA #$82                     ; $D35E: A9 82
    STA $0F                      ; $D360: 85 0F
    LDA #$02                     ; $D362: A9 02
    STA $5B                      ; $D364: 85 5B
    LDA #$02                     ; $D366: A9 02
    STA $5A                      ; $D368: 85 5A

Loc_B00_D36A:
    LDA #$00                     ; $D36A: A9 00
    STA $5E                      ; $D36C: 85 5E
    JMP Func_B00_D532            ; $D36E: 4C 32 D5

Loc_B00_D371:
    LDX $D3                      ; $D371: A6 D3
    LDY $D0                      ; $D373: A4 D0
    JSR Func_B00_E07B            ; $D375: 20 7B E0
    BEQ Loc_B00_D37E             ; $D378: F0 04
    CMP #$03                     ; $D37A: C9 03
    BNE Loc_B00_D3B7             ; $D37C: D0 39

Loc_B00_D37E:
    LDA #$01                     ; $D37E: A9 01
    STA $0F                      ; $D380: 85 0F
    LDA #$E0                     ; $D382: A9 E0
    CMP $D3                      ; $D384: C5 D3
    BCC Loc_B00_D3B0             ; $D386: 90 28
    LDX $D3                      ; $D388: A6 D3
    LDY $D0                      ; $D38A: A4 D0
    JSR Func_B00_E042            ; $D38C: 20 42 E0
    LDY #$11                     ; $D38F: A0 11
    LDA ($00),Y                  ; $D391: B1 00
    BNE Loc_B00_D3B0             ; $D393: D0 1B
    LDX $D3                      ; $D395: A6 D3
    LDY $D0                      ; $D397: A4 D0
    JSR Func_B00_E0AB            ; $D399: 20 AB E0
    BNE Loc_B00_D3B0             ; $D39C: D0 12
    LDA $D3                      ; $D39E: A5 D3
    AND #$0F                     ; $D3A0: 29 0F
    BNE Loc_B00_D3B0             ; $D3A2: D0 0C
    LDA #$81                     ; $D3A4: A9 81
    STA $0F                      ; $D3A6: 85 0F
    LDA #$02                     ; $D3A8: A9 02
    STA $5B                      ; $D3AA: 85 5B
    LDA #$01                     ; $D3AC: A9 01
    STA $5A                      ; $D3AE: 85 5A

Loc_B00_D3B0:
    LDA #$01                     ; $D3B0: A9 01
    STA $5E                      ; $D3B2: 85 5E
    JMP Func_B00_D532            ; $D3B4: 4C 32 D5

Loc_B00_D3B7:
    LDA #$01                     ; $D3B7: A9 01
    STA $5C                      ; $D3B9: 85 5C
    LDA #$04                     ; $D3BB: A9 04
    STA $0F                      ; $D3BD: 85 0F
    JMP Func_B00_D532            ; $D3BF: 4C 32 D5

Loc_B00_D3C2:
    LDA $D0                      ; $D3C2: A5 D0
    CMP a:$0720                  ; $D3C4: CD 20 07
    BCC Loc_B00_D444             ; $D3C7: 90 7B
    LDX $D3                      ; $D3C9: A6 D3
    LDY $D0                      ; $D3CB: A4 D0
    JSR Func_B00_E07B            ; $D3CD: 20 7B E0
    CMP #$03                     ; $D3D0: C9 03
    BNE Loc_B00_D40D             ; $D3D2: D0 39
    LDA $D3                      ; $D3D4: A5 D3
    SEC                          ; $D3D6: 38
    SBC a:$0723                  ; $D3D7: ED 23 07
    JSR AbsoluteByteMagnitude            ; $D3DA: 20 A1 D2
    CMP #$10                     ; $D3DD: C9 10
    BCC Loc_B00_D3F9             ; $D3DF: 90 18
    LDX $D3                      ; $D3E1: A6 D3
    LDY $D0                      ; $D3E3: A4 D0
    JSR Func_B00_E0AB            ; $D3E5: 20 AB E0
    BEQ Loc_B00_D406             ; $D3E8: F0 1C
    CMP #$03                     ; $D3EA: C9 03
    BEQ Loc_B00_D3F9             ; $D3EC: F0 0B
    LDA #$01                     ; $D3EE: A9 01
    STA $5C                      ; $D3F0: 85 5C
    LDA #$04                     ; $D3F2: A9 04
    STA $0F                      ; $D3F4: 85 0F
    JMP Func_B00_D532            ; $D3F6: 4C 32 D5

Loc_B00_D3F9:
    LDA $D3                      ; $D3F9: A5 D3
    CLC                          ; $D3FB: 18
    ADC #$08                     ; $D3FC: 69 08
    AND #$F0                     ; $D3FE: 29 F0
    TAX                          ; $D400: AA
    LDY $D0                      ; $D401: A4 D0
    JSR Func_B00_DA61            ; $D403: 20 61 DA

Loc_B00_D406:
    LDA #$08                     ; $D406: A9 08
    STA $0F                      ; $D408: 85 0F
    JMP Func_B00_D532            ; $D40A: 4C 32 D5

Loc_B00_D40D:
    LDX $D3                      ; $D40D: A6 D3
    LDY $D0                      ; $D40F: A4 D0
    JSR Func_B00_E0AB            ; $D411: 20 AB E0
    CMP #$03                     ; $D414: C9 03
    BNE Loc_B00_D47B             ; $D416: D0 63
    LDX $D3                      ; $D418: A6 D3
    LDY $D0                      ; $D41A: A4 D0
    JSR Func_B00_E042            ; $D41C: 20 42 E0
    CMP #$03                     ; $D41F: C9 03
    BEQ Loc_B00_D47B             ; $D421: F0 58
    LDA $50                      ; $D423: A5 50
    BEQ Loc_B00_D42A             ; $D425: F0 03
    JMP Loc_B00_D324             ; $D427: 4C 24 D3

Loc_B00_D42A:
    LDA $D3                      ; $D42A: A5 D3
    AND #$0F                     ; $D42C: 29 0F
    BNE Loc_B00_D47B             ; $D42E: D0 4B
    LDA #$00                     ; $D430: A9 00
    STA $5B                      ; $D432: 85 5B
    LDA #$08                     ; $D434: A9 08
    STA $5A                      ; $D436: 85 5A
    LDA #$8E                     ; $D438: A9 8E
    JSR Func_B00_DA45            ; $D43A: 20 45 DA
    LDA #$80                     ; $D43D: A9 80
    STA $0F                      ; $D43F: 85 0F
    JMP Func_B00_D532            ; $D441: 4C 32 D5

Loc_B00_D444:
    LDX $D3                      ; $D444: A6 D3
    LDY $D0                      ; $D446: A4 D0
    JSR Func_B00_E07B            ; $D448: 20 7B E0
    CMP #$03                     ; $D44B: C9 03
    BNE Loc_B00_D463             ; $D44D: D0 14
    LDX $D3                      ; $D44F: A6 D3
    LDY $D0                      ; $D451: A4 D0
    JSR Func_B00_E042            ; $D453: 20 42 E0
    BEQ Loc_B00_D45C             ; $D456: F0 04
    CMP #$03                     ; $D458: C9 03
    BNE Loc_B00_D47B             ; $D45A: D0 1F

Loc_B00_D45C:
    LDA #$04                     ; $D45C: A9 04
    STA $0F                      ; $D45E: 85 0F
    JMP Func_B00_D532            ; $D460: 4C 32 D5

Loc_B00_D463:
    LDA $D3                      ; $D463: A5 D3
    AND #$0F                     ; $D465: 29 0F
    BNE Loc_B00_D47B             ; $D467: D0 12
    LDX $D3                      ; $D469: A6 D3
    LDY $D0                      ; $D46B: A4 D0
    JSR Func_B00_E042            ; $D46D: 20 42 E0
    CMP #$03                     ; $D470: C9 03
    BNE Loc_B00_D47B             ; $D472: D0 07
    LDA #$04                     ; $D474: A9 04
    STA $0F                      ; $D476: 85 0F
    JMP Func_B00_D532            ; $D478: 4C 32 D5

Loc_B00_D47B:
    LDA $5E                      ; $D47B: A5 5E
    BNE Loc_B00_D4DD             ; $D47D: D0 5E
    LDA #$02                     ; $D47F: A9 02
    STA $0F                      ; $D481: 85 0F
    LDA $D3                      ; $D483: A5 D3
    CMP #$08                     ; $D485: C9 08
    BCS Loc_B00_D48C             ; $D487: B0 03
    JMP Loc_B00_D4D4             ; $D489: 4C D4 D4

Loc_B00_D48C:
    LDX $D3                      ; $D48C: A6 D3
    LDY $D0                      ; $D48E: A4 D0
    JSR Func_B00_E042            ; $D490: 20 42 E0
    LDY #$0F                     ; $D493: A0 0F
    LDA ($00),Y                  ; $D495: B1 00
    BNE Loc_B00_D4B4             ; $D497: D0 1B
    LDX $D3                      ; $D499: A6 D3
    LDY $D0                      ; $D49B: A4 D0
    JSR Func_B00_E0AB            ; $D49D: 20 AB E0
    BNE Loc_B00_D4B4             ; $D4A0: D0 12
    LDA $D3                      ; $D4A2: A5 D3
    AND #$0F                     ; $D4A4: 29 0F
    BNE Loc_B00_D4C7             ; $D4A6: D0 1F
    LDA #$82                     ; $D4A8: A9 82
    STA $0F                      ; $D4AA: 85 0F
    LDA #$02                     ; $D4AC: A9 02
    STA $5B                      ; $D4AE: 85 5B
    LDA #$02                     ; $D4B0: A9 02
    STA $5A                      ; $D4B2: 85 5A

Loc_B00_D4B4:
    LDA $D3                      ; $D4B4: A5 D3
    AND #$0F                     ; $D4B6: 29 0F
    BNE Loc_B00_D4C7             ; $D4B8: D0 0D
    LDX $D3                      ; $D4BA: A6 D3
    LDY $D0                      ; $D4BC: A4 D0
    JSR Func_B00_E0BF            ; $D4BE: 20 BF E0
    BEQ Loc_B00_D4C7             ; $D4C1: F0 04
    CMP #$03                     ; $D4C3: C9 03
    BNE Loc_B00_D4D4             ; $D4C5: D0 0D

Loc_B00_D4C7:
    LDX $D3                      ; $D4C7: A6 D3
    LDA $D0                      ; $D4C9: A5 D0
    AND #$F0                     ; $D4CB: 29 F0
    TAY                          ; $D4CD: A8
    JSR Func_B00_DA61            ; $D4CE: 20 61 DA
    JMP Func_B00_D532            ; $D4D1: 4C 32 D5

Loc_B00_D4D4:
    LDA $5E                      ; $D4D4: A5 5E
    EOR #$01                     ; $D4D6: 49 01
    STA $5E                      ; $D4D8: 85 5E
    JMP Func_B00_D532            ; $D4DA: 4C 32 D5

Loc_B00_D4DD:
    LDA #$01                     ; $D4DD: A9 01
    STA $0F                      ; $D4DF: 85 0F
    LDA $D3                      ; $D4E1: A5 D3
    CMP #$E8                     ; $D4E3: C9 E8
    BCC Loc_B00_D4EA             ; $D4E5: 90 03
    JMP Loc_B00_D4D4             ; $D4E7: 4C D4 D4

Loc_B00_D4EA:
    LDX $D3                      ; $D4EA: A6 D3
    LDY $D0                      ; $D4EC: A4 D0
    JSR Func_B00_E042            ; $D4EE: 20 42 E0
    LDY #$11                     ; $D4F1: A0 11
    LDA ($00),Y                  ; $D4F3: B1 00
    BNE Loc_B00_D512             ; $D4F5: D0 1B
    LDX $D3                      ; $D4F7: A6 D3
    LDY $D0                      ; $D4F9: A4 D0
    JSR Func_B00_E0AB            ; $D4FB: 20 AB E0
    BNE Loc_B00_D512             ; $D4FE: D0 12
    LDA $D3                      ; $D500: A5 D3
    AND #$0F                     ; $D502: 29 0F
    BNE Loc_B00_D525             ; $D504: D0 1F
    LDA #$81                     ; $D506: A9 81
    STA $0F                      ; $D508: 85 0F
    LDA #$02                     ; $D50A: A9 02
    STA $5B                      ; $D50C: 85 5B
    LDA #$01                     ; $D50E: A9 01
    STA $5A                      ; $D510: 85 5A

Loc_B00_D512:
    LDA $D3                      ; $D512: A5 D3
    AND #$0F                     ; $D514: 29 0F
    BNE Loc_B00_D525             ; $D516: D0 0D
    LDX $D3                      ; $D518: A6 D3
    LDY $D0                      ; $D51A: A4 D0
    JSR Func_B00_E0C7            ; $D51C: 20 C7 E0
    BEQ Loc_B00_D525             ; $D51F: F0 04
    CMP #$03                     ; $D521: C9 03
    BNE Loc_B00_D4D4             ; $D523: D0 AF

Loc_B00_D525:
    LDX $D3                      ; $D525: A6 D3
    LDA $D0                      ; $D527: A5 D0
    AND #$F0                     ; $D529: 29 F0
    TAY                          ; $D52B: A8
    JSR Func_B00_DA61            ; $D52C: 20 61 DA
    JMP Func_B00_D532            ; $D52F: 4C 32 D5

Func_B00_D532:
    LDX $C0                      ; $D532: A6 C0
    LDY $C1                      ; $D534: A4 C1
    LDA $0F                      ; $D536: A5 0F
    RTS                          ; $D538: 60

Func_B00_D539:
    LDX #$58                     ; $D539: A2 58
    LDY #$20                     ; $D53B: A0 20
    JSR Func_B00_CD34            ; $D53D: 20 34 CD
    LDA #$00                     ; $D540: A9 00
    STA $9B                      ; $D542: 85 9B
    RTS                          ; $D544: 60

Func_B00_D545:
    LDA BonusModeStep                      ; $D545: A5 8F
    BEQ Loc_B00_D55E             ; $D547: F0 15
    LDA #$60                     ; $D549: A9 60
    LDY #$40                     ; $D54B: A0 40
    JSR Func_B00_D1A1            ; $D54D: 20 A1 D1
    LDA #$60                     ; $D550: A9 60
    LDY #$50                     ; $D552: A0 50
    JSR Func_B00_D1A1            ; $D554: 20 A1 D1
    LDA #$60                     ; $D557: A9 60
    LDY #$60                     ; $D559: A0 60
    JSR Func_B00_D1A1            ; $D55B: 20 A1 D1

Loc_B00_D55E:
    RTS                          ; $D55E: 60

Func_B00_D55F:
    LDA RoundComplete                      ; $D55F: A5 E5
    BEQ Loc_B00_D568             ; $D561: F0 05
    LDA $9A                      ; $D563: A5 9A
    BEQ Loc_B00_D578             ; $D565: F0 11
    RTS                          ; $D567: 60

Loc_B00_D568:
    LDA $9B                      ; $D568: A5 9B
    CLC                          ; $D56A: 18
    ADC #$01                     ; $D56B: 69 01
    STA $9B                      ; $D56D: 85 9B
    CMP #$03                     ; $D56F: C9 03
    BEQ Loc_B00_D574             ; $D571: F0 01
    RTS                          ; $D573: 60

Loc_B00_D574:
    LDA #$00                     ; $D574: A9 00
    STA $9B                      ; $D576: 85 9B

Loc_B00_D578:
    LDA #$60                     ; $D578: A9 60
    STA $06                      ; $D57A: 85 06
    LDA #$00                     ; $D57C: A9 00
    STA $07                      ; $D57E: 85 07
    LDA #$40                     ; $D580: A9 40
    STA $08                      ; $D582: 85 08
    LDA #$07                     ; $D584: A9 07
    STA $09                      ; $D586: 85 09
    LDA #$00                     ; $D588: A9 00
    STA $0D                      ; $D58A: 85 0D
    LDA StageEnemyCount                      ; $D58C: A5 2B
    STA $49                      ; $D58E: 85 49
    LDA #$00                     ; $D590: A9 00
    STA $E7                      ; $D592: 85 E7

Loc_B00_D594:
    LDX #$00                     ; $D594: A2 00
    LDY #$00                     ; $D596: A0 00

Loc_B00_D598:
    LDA ($06),Y                  ; $D598: B1 06
    STA $58,X                    ; $D59A: 95 58
    INY                          ; $D59C: C8
    INX                          ; $D59D: E8
    CPY #$08                     ; $D59E: C0 08
    BNE Loc_B00_D598             ; $D5A0: D0 F6
    LDY #$00                     ; $D5A2: A0 00

Loc_B00_D5A4:
    LDA ($08),Y                  ; $D5A4: B1 08
    STA a:$D0,Y                  ; $D5A6: 99 D0 00
    INY                          ; $D5A9: C8
    CPY #$10                     ; $D5AA: C0 10
    BNE Loc_B00_D5A4             ; $D5AC: D0 F6
    LDA $D3                      ; $D5AE: A5 D3
    STA $C2                      ; $D5B0: 85 C2
    LDA $D0                      ; $D5B2: A5 D0
    STA $C3                      ; $D5B4: 85 C3
    JSR Func_B00_D6F4            ; $D5B6: 20 F4 D6
    JSR Func_B00_D679            ; $D5B9: 20 79 D6
    JSR Func_B00_D647            ; $D5BC: 20 47 D6
    JSR Func_B00_D5F3            ; $D5BF: 20 F3 D5
    LDX #$00                     ; $D5C2: A2 00
    LDY #$00                     ; $D5C4: A0 00

Loc_B00_D5C6:
    LDA $58,X                    ; $D5C6: B5 58
    STA ($06),Y                  ; $D5C8: 91 06
    INY                          ; $D5CA: C8
    INX                          ; $D5CB: E8
    CPY #$08                     ; $D5CC: C0 08
    BNE Loc_B00_D5C6             ; $D5CE: D0 F6
    LDY #$00                     ; $D5D0: A0 00

Loc_B00_D5D2:
    LDA a:$D0,Y                  ; $D5D2: B9 D0 00
    STA ($08),Y                  ; $D5D5: 91 08
    INY                          ; $D5D7: C8
    CPY #$10                     ; $D5D8: C0 10
    BNE Loc_B00_D5D2             ; $D5DA: D0 F6
    LDA $06                      ; $D5DC: A5 06
    CLC                          ; $D5DE: 18
    ADC #$08                     ; $D5DF: 69 08
    STA $06                      ; $D5E1: 85 06
    LDA $08                      ; $D5E3: A5 08
    CLC                          ; $D5E5: 18
    ADC #$10                     ; $D5E6: 69 10
    STA $08                      ; $D5E8: 85 08
    INC $0D                      ; $D5EA: E6 0D
    INC $0D                      ; $D5EC: E6 0D
    DEC $49                      ; $D5EE: C6 49
    BNE Loc_B00_D594             ; $D5F0: D0 A2
    RTS                          ; $D5F2: 60

Func_B00_D5F3:
    LDA $5F                      ; $D5F3: A5 5F
    ORA $57                      ; $D5F5: 05 57
    BNE Loc_B00_D646             ; $D5F7: D0 4D
    LDA $50                      ; $D5F9: A5 50
    BEQ Loc_B00_D646             ; $D5FB: F0 49
    LDA $8C                      ; $D5FD: A5 8C
    BNE Loc_B00_D646             ; $D5FF: D0 45
    LDA $D3                      ; $D601: A5 D3
    SEC                          ; $D603: 38
    SBC a:$0723                  ; $D604: ED 23 07
    JSR AbsoluteByteMagnitude            ; $D607: 20 A1 D2
    TAX                          ; $D60A: AA
    LDA $D0                      ; $D60B: A5 D0
    SEC                          ; $D60D: 38
    SBC a:$0720                  ; $D60E: ED 20 07
    SEC                          ; $D611: 38
    SBC #$10                     ; $D612: E9 10
    JSR AbsoluteByteMagnitude            ; $D614: 20 A1 D2
    TAY                          ; $D617: A8
    CPX #$0C                     ; $D618: E0 0C
    BCS Loc_B00_D646             ; $D61A: B0 2A
    CPY #$08                     ; $D61C: C0 08
    BCS Loc_B00_D646             ; $D61E: B0 26
    LDX $D3                      ; $D620: A6 D3
    LDA $D0                      ; $D622: A5 D0
    SEC                          ; $D624: 38
    SBC #$08                     ; $D625: E9 08
    TAY                          ; $D627: A8
    JSR Func_B00_D023            ; $D628: 20 23 D0
    LDA #$00                     ; $D62B: A9 00
    STA a:$0712                  ; $D62D: 8D 12 07
    STA a:$0716                  ; $D630: 8D 16 07
    LDA #$EA                     ; $D633: A9 EA
    JSR Func_B00_D034            ; $D635: 20 34 D0
    LDA #$01                     ; $D638: A9 01
    STA $8C                      ; $D63A: 85 8C
    LDA #$00                     ; $D63C: A9 00
    STA $8D                      ; $D63E: 85 8D
    JSR PlayRewardOrActorHitEffect            ; $D640: 20 B1 F0
    JSR AddOneScoreUnit            ; $D643: 20 9C C6

Loc_B00_D646:
    RTS                          ; $D646: 60

Func_B00_D647:
    LDA $5F                      ; $D647: A5 5F
    ORA $57                      ; $D649: 05 57
    BNE Loc_B00_D678             ; $D64B: D0 2B
    LDA $D3                      ; $D64D: A5 D3
    SEC                          ; $D64F: 38
    SBC a:$0723                  ; $D650: ED 23 07
    JSR AbsoluteByteMagnitude            ; $D653: 20 A1 D2
    TAX                          ; $D656: AA
    LDA $D0                      ; $D657: A5 D0
    SEC                          ; $D659: 38
    SBC a:$0720                  ; $D65A: ED 20 07
    JSR AbsoluteByteMagnitude            ; $D65D: 20 A1 D2
    TAY                          ; $D660: A8
    CPX #$0A                     ; $D661: E0 0A
    BCS Loc_B00_D678             ; $D663: B0 13
    CPY #$0A                     ; $D665: C0 0A
    BCS Loc_B00_D678             ; $D667: B0 0F

Loc_B00_D669:
    LDA #$02                     ; $D669: A9 02
    STA $57                      ; $D66B: 85 57
    LDA #$03                     ; $D66D: A9 03
    STA $51                      ; $D66F: 85 51
    LDA #$14                     ; $D671: A9 14
    STA $55                      ; $D673: 85 55
    JSR PlayHitDeathEffect            ; $D675: 20 E8 F0

Loc_B00_D678:
    RTS                          ; $D678: 60

Func_B00_D679:
    LDA $E7                      ; $D679: A5 E7
    ORA $5F                      ; $D67B: 05 5F
    ORA $58                      ; $D67D: 05 58
    BNE Loc_B00_D6EA             ; $D67F: D0 69
    LDA #$40                     ; $D681: A9 40
    STA $0A                      ; $D683: 85 0A
    LDA #$07                     ; $D685: A9 07
    STA $0B                      ; $D687: 85 0B
    LDA #$60                     ; $D689: A9 60
    STA $10                      ; $D68B: 85 10
    LDA #$00                     ; $D68D: A9 00
    STA $11                      ; $D68F: 85 11
    LDA StageEnemyCount                      ; $D691: A5 2B
    STA $0C                      ; $D693: 85 0C

Loc_B00_D695:
    LDA $0C                      ; $D695: A5 0C
    CMP $49                      ; $D697: C5 49
    BEQ Loc_B00_D6D8             ; $D699: F0 3D
    LDY #$07                     ; $D69B: A0 07
    LDA ($10),Y                  ; $D69D: B1 10
    BNE Loc_B00_D6D8             ; $D69F: D0 37
    LDY #$00                     ; $D6A1: A0 00
    LDA ($10),Y                  ; $D6A3: B1 10
    BNE Loc_B00_D6D8             ; $D6A5: D0 31
    LDY #$03                     ; $D6A7: A0 03
    LDA ($0A),Y                  ; $D6A9: B1 0A
    SEC                          ; $D6AB: 38
    SBC $D3                      ; $D6AC: E5 D3
    JSR AbsoluteByteMagnitude            ; $D6AE: 20 A1 D2
    TAX                          ; $D6B1: AA
    LDY #$00                     ; $D6B2: A0 00
    LDA ($0A),Y                  ; $D6B4: B1 0A
    SEC                          ; $D6B6: 38
    SBC $D0                      ; $D6B7: E5 D0
    JSR AbsoluteByteMagnitude            ; $D6B9: 20 A1 D2
    TAY                          ; $D6BC: A8
    CPX #$0E                     ; $D6BD: E0 0E
    BCS Loc_B00_D6D8             ; $D6BF: B0 17
    CPY #$0E                     ; $D6C1: C0 0E
    BCS Loc_B00_D6D8             ; $D6C3: B0 13
    LDX $C2                      ; $D6C5: A6 C2
    LDY $C3                      ; $D6C7: A4 C3
    JSR Func_B00_DA61            ; $D6C9: 20 61 DA
    LDX $5A                      ; $D6CC: A6 5A
    LDA a:$D6EB,X                ; $D6CE: BD EB D6
    STA $5A                      ; $D6D1: 85 5A
    LDA #$01                     ; $D6D3: A9 01
    STA $E7                      ; $D6D5: 85 E7
    RTS                          ; $D6D7: 60

Loc_B00_D6D8:
    LDA $0A                      ; $D6D8: A5 0A
    CLC                          ; $D6DA: 18
    ADC #$10                     ; $D6DB: 69 10
    STA $0A                      ; $D6DD: 85 0A
    LDA $10                      ; $D6DF: A5 10
    CLC                          ; $D6E1: 18
    ADC #$08                     ; $D6E2: 69 08
    STA $10                      ; $D6E4: 85 10
    DEC $0C                      ; $D6E6: C6 0C
    BNE Loc_B00_D695             ; $D6E8: D0 AB

Loc_B00_D6EA:
    RTS                          ; $D6EA: 60
    .incbin "assets/enemy-direction-opposites.bin", $0000, $0009
Func_B00_D6F4:
    LDA $5F                      ; $D6F4: A5 5F
    BNE Loc_B00_D6FB             ; $D6F6: D0 03
    JMP Loc_B00_D7A9             ; $D6F8: 4C A9 D7

Loc_B00_D6FB:
    CMP #$02                     ; $D6FB: C9 02
    BEQ Loc_B00_D779             ; $D6FD: F0 7A
    DEC $5D                      ; $D6FF: C6 5D
    BEQ Loc_B00_D751             ; $D701: F0 4E
    LDA $5D                      ; $D703: A5 5D
    LDX #$66                     ; $D705: A2 66
    CMP #$0A                     ; $D707: C9 0A
    BCC Loc_B00_D730             ; $D709: 90 25
    LDX #$64                     ; $D70B: A2 64
    CMP #$14                     ; $D70D: C9 14
    BCC Loc_B00_D730             ; $D70F: 90 1F
    LDX #$60                     ; $D711: A2 60
    CMP #$23                     ; $D713: C9 23
    BCC Loc_B00_D730             ; $D715: 90 19
    LDX #$00                     ; $D717: A2 00
    CMP #$28                     ; $D719: C9 28
    BCC Loc_B00_D72B             ; $D71B: 90 0E
    LDX #$02                     ; $D71D: A2 02
    CMP #$2D                     ; $D71F: C9 2D
    BCC Loc_B00_D72B             ; $D721: 90 08
    LDX #$06                     ; $D723: A2 06
    CMP #$63                     ; $D725: C9 63
    BCC Loc_B00_D72B             ; $D727: 90 02
    LDX #$60                     ; $D729: A2 60

Loc_B00_D72B:
    TXA                          ; $D72B: 8A
    JSR Func_B00_DA45            ; $D72C: 20 45 DA
    RTS                          ; $D72F: 60

Loc_B00_D730:
    LDA RoundComplete                      ; $D730: A5 E5
    BEQ Loc_B00_D741             ; $D732: F0 0D
    LDA #$60                     ; $D734: A9 60
    JSR Func_B00_DA45            ; $D736: 20 45 DA
    LDX #$F8                     ; $D739: A2 F8
    LDY #$F8                     ; $D73B: A0 F8
    JSR Func_B00_DA61            ; $D73D: 20 61 DA
    RTS                          ; $D740: 60

Loc_B00_D741:
    TXA                          ; $D741: 8A
    JSR Func_B00_DA45            ; $D742: 20 45 DA
    LDX $0D                      ; $D745: A6 0D
    LDA $C6,X                    ; $D747: B5 C6
    TAY                          ; $D749: A8
    LDA $C7,X                    ; $D74A: B5 C7
    TAX                          ; $D74C: AA
    JSR Func_B00_DA61            ; $D74D: 20 61 DA
    RTS                          ; $D750: 60

Loc_B00_D751:
    LDA RoundComplete                      ; $D751: A5 E5
    BEQ Loc_B00_D75A             ; $D753: F0 05
    INC RoundComplete                      ; $D755: E6 E5
    JMP Loc_B00_D778             ; $D757: 4C 78 D7

Loc_B00_D75A:
    LDA a:$E935                  ; $D75A: AD 35 E9
    JSR Func_B00_DA45            ; $D75D: 20 45 DA
    LDA #$00                     ; $D760: A9 00
    STA $58                      ; $D762: 85 58
    LDA #$00                     ; $D764: A9 00
    STA $59                      ; $D766: 85 59
    LDA #$04                     ; $D768: A9 04
    STA $5A                      ; $D76A: 85 5A
    LDA #$00                     ; $D76C: A9 00
    STA $5B                      ; $D76E: 85 5B
    LDA #$00                     ; $D770: A9 00
    STA $5C                      ; $D772: 85 5C
    LDA #$00                     ; $D774: A9 00
    STA $5F                      ; $D776: 85 5F

Loc_B00_D778:
    RTS                          ; $D778: 60

Loc_B00_D779:
    LDA $5D                      ; $D779: A5 5D
    BEQ Loc_B00_D782             ; $D77B: F0 05
    DEC $5D                      ; $D77D: C6 5D
    JMP Loc_B00_D794             ; $D77F: 4C 94 D7

Loc_B00_D782:
    LDX $59                      ; $D782: A6 59
    CPX #$12                     ; $D784: E0 12
    BEQ Loc_B00_D78A             ; $D786: F0 02
    INC $59                      ; $D788: E6 59

Loc_B00_D78A:
    LDA $D0                      ; $D78A: A5 D0
    JSR ApplyVerticalMotionDelta            ; $D78C: 20 AB D2
    LDX $D3                      ; $D78F: A6 D3
    JSR Func_B00_DA61            ; $D791: 20 61 DA

Loc_B00_D794:
    LDA #$6C                     ; $D794: A9 6C
    JSR Func_B00_DA45            ; $D796: 20 45 DA
    LDA $D0                      ; $D799: A5 D0
    CMP #$D8                     ; $D79B: C9 D8
    BCC Loc_B00_D7A8             ; $D79D: 90 09
    LDA $59                      ; $D79F: A5 59
    CMP #$0B                     ; $D7A1: C9 0B
    BCC Loc_B00_D7A8             ; $D7A3: 90 03
    JMP Loc_B00_D840             ; $D7A5: 4C 40 D8

Loc_B00_D7A8:
    RTS                          ; $D7A8: 60

Loc_B00_D7A9:
    LDA $57                      ; $D7A9: A5 57
    BNE Loc_B00_D778             ; $D7AB: D0 CB
    LDA #$00                     ; $D7AD: A9 00
    STA $48                      ; $D7AF: 85 48
    LDX $D3                      ; $D7B1: A6 D3
    LDY $D0                      ; $D7B3: A4 D0
    STX $4A                      ; $D7B5: 86 4A
    STY $4B                      ; $D7B7: 84 4B
    LDA $58                      ; $D7B9: A5 58
    BNE Loc_B00_D829             ; $D7BB: D0 6C
    CPY #$D0                     ; $D7BD: C0 D0
    BCC Loc_B00_D7C8             ; $D7BF: 90 07
    CPY #$E0                     ; $D7C1: C0 E0
    BCS Loc_B00_D7C8             ; $D7C3: B0 03
    JMP Func_B00_D846            ; $D7C5: 4C 46 D8

Loc_B00_D7C8:
    JSR Func_B00_D2BC            ; $D7C8: 20 BC D2
    AND #$0F                     ; $D7CB: 29 0F
    BEQ Loc_B00_D81B             ; $D7CD: F0 4C
    PHA                          ; $D7CF: 48
    STA $5A                      ; $D7D0: 85 5A
    CMP #$03                     ; $D7D2: C9 03
    BCC Loc_B00_D80F             ; $D7D4: 90 39
    LDA #$00                     ; $D7D6: A9 00
    STA $5B                      ; $D7D8: 85 5B
    LDX $D3                      ; $D7DA: A6 D3
    LDY $D0                      ; $D7DC: A4 D0
    JSR Func_B00_E07B            ; $D7DE: 20 7B E0
    CMP #$03                     ; $D7E1: C9 03
    BNE Loc_B00_D808             ; $D7E3: D0 23
    LDX $D3                      ; $D7E5: A6 D3
    LDY $D0                      ; $D7E7: A4 D0
    JSR Func_B00_E0BF            ; $D7E9: 20 BF E0
    CMP #$03                     ; $D7EC: C9 03
    BNE Loc_B00_D7FB             ; $D7EE: D0 0B
    LDX $D3                      ; $D7F0: A6 D3
    LDY $D0                      ; $D7F2: A4 D0
    JSR Func_B00_E0C7            ; $D7F4: 20 C7 E0
    CMP #$03                     ; $D7F7: C9 03
    BEQ Loc_B00_D808             ; $D7F9: F0 0D

Loc_B00_D7FB:
    LDA $D3                      ; $D7FB: A5 D3
    CLC                          ; $D7FD: 18
    ADC #$08                     ; $D7FE: 69 08
    AND #$F0                     ; $D800: 29 F0
    TAX                          ; $D802: AA
    LDY $D0                      ; $D803: A4 D0
    JSR Func_B00_DA61            ; $D805: 20 61 DA

Loc_B00_D808:
    LDX $D3                      ; $D808: A6 D3
    LDY $D0                      ; $D80A: A4 D0
    JMP Loc_B00_D817             ; $D80C: 4C 17 D8

Loc_B00_D80F:
    LDA $5B                      ; $D80F: A5 5B
    CMP #$02                     ; $D811: C9 02
    BEQ Loc_B00_D817             ; $D813: F0 02
    INC $5B                      ; $D815: E6 5B

Loc_B00_D817:
    PLA                          ; $D817: 68
    JMP Loc_B00_D85C             ; $D818: 4C 5C D8

Loc_B00_D81B:
    LDA #$00                     ; $D81B: A9 00
    STA $5B                      ; $D81D: 85 5B
    LDA $D1                      ; $D81F: A5 D1
    AND #$F8                     ; $D821: 29 F8
    CLC                          ; $D823: 18
    ADC #$06                     ; $D824: 69 06
    JMP Loc_B00_D89C             ; $D826: 4C 9C D8

Loc_B00_D829:
    LDX $59                      ; $D829: A6 59
    CPX #$12                     ; $D82B: E0 12
    BEQ Loc_B00_D831             ; $D82D: F0 02
    INC $59                      ; $D82F: E6 59

Loc_B00_D831:
    LDA $D0                      ; $D831: A5 D0
    JSR ApplyVerticalMotionDelta            ; $D833: 20 AB D2
    LDX $D3                      ; $D836: A6 D3
    CPY #$D0                     ; $D838: C0 D0
    BCC Loc_B00_D856             ; $D83A: 90 1A
    CPY #$E0                     ; $D83C: C0 E0
    BCS Loc_B00_D856             ; $D83E: B0 16

Loc_B00_D840:
    LDA $59                      ; $D840: A5 59
    CMP #$0F                     ; $D842: C9 0F
    BCC Loc_B00_D855             ; $D844: 90 0F

Func_B00_D846:
    LDA #$01                     ; $D846: A9 01
    STA $5F                      ; $D848: 85 5F
    LDA #$32                     ; $D84A: A9 32
    STA $5D                      ; $D84C: 85 5D
    LDX $D3                      ; $D84E: A6 D3
    LDY #$D8                     ; $D850: A0 D8
    JSR Func_B00_DA61            ; $D852: 20 61 DA

Loc_B00_D855:
    RTS                          ; $D855: 60

Loc_B00_D856:
    LDA #$01                     ; $D856: A9 01
    STA $48                      ; $D858: 85 48
    LDA $5A                      ; $D85A: A5 5A

Loc_B00_D85C:
    STA $44                      ; $D85C: 85 44
    LDA $D1                      ; $D85E: A5 D1
    STA $45                      ; $D860: 85 45
    LDA $5A                      ; $D862: A5 5A
    STA $46                      ; $D864: 85 46
    LDA #$02                     ; $D866: A9 02
    STA $47                      ; $D868: 85 47
    LDA $58                      ; $D86A: A5 58
    BEQ Loc_B00_D872             ; $D86C: F0 04
    LDA $5B                      ; $D86E: A5 5B
    STA $47                      ; $D870: 85 47

Loc_B00_D872:
    JSR Func_B00_E0D6            ; $D872: 20 D6 E0
    LDA $45                      ; $D875: A5 45
    STA $D1                      ; $D877: 85 D1
    LDA $46                      ; $D879: A5 46
    STA $5A                      ; $D87B: 85 5A
    JSR Func_B00_DA61            ; $D87D: 20 61 DA
    LDA $58                      ; $D880: A5 58
    BEQ Loc_B00_D88D             ; $D882: F0 09
    LDA $D1                      ; $D884: A5 D1
    AND #$FB                     ; $D886: 29 FB
    ORA #$02                     ; $D888: 09 02
    JMP Loc_B00_D89C             ; $D88A: 4C 9C D8

Loc_B00_D88D:
    LDA $D1                      ; $D88D: A5 D1
    CLC                          ; $D88F: 18
    ADC #$02                     ; $D890: 69 02
    AND #$06                     ; $D892: 29 06
    STA $44                      ; $D894: 85 44
    LDA $D1                      ; $D896: A5 D1
    AND #$F8                     ; $D898: 29 F8
    ORA $44                      ; $D89A: 05 44

Loc_B00_D89C:
    JSR Func_B00_DA45            ; $D89C: 20 45 DA
    JSR Func_B00_D8AC            ; $D89F: 20 AC D8
    JSR Func_B00_D922            ; $D8A2: 20 22 D9
    JSR Func_B00_D9DD            ; $D8A5: 20 DD D9
    JSR Func_B00_DA1A            ; $D8A8: 20 1A DA
    RTS                          ; $D8AB: 60

Func_B00_D8AC:
    LDA $58                      ; $D8AC: A5 58
    BNE Loc_B00_D8E3             ; $D8AE: D0 33
    LDX $D3                      ; $D8B0: A6 D3
    LDY $D0                      ; $D8B2: A4 D0
    JSR Func_B00_E042            ; $D8B4: 20 42 E0
    BEQ Loc_B00_D8E4             ; $D8B7: F0 2B
    CMP #$03                     ; $D8B9: C9 03
    BEQ Loc_B00_D8E3             ; $D8BB: F0 26
    LDX $D3                      ; $D8BD: A6 D3
    LDY $D0                      ; $D8BF: A4 D0
    JSR Func_B00_E08F            ; $D8C1: 20 8F E0
    CMP #$03                     ; $D8C4: C9 03
    BEQ Loc_B00_D8D9             ; $D8C6: F0 11
    LDA $5A                      ; $D8C8: A5 5A
    CMP #$04                     ; $D8CA: C9 04
    BNE Loc_B00_D8D9             ; $D8CC: D0 0B
    LDX $4A                      ; $D8CE: A6 4A
    LDA $D0                      ; $D8D0: A5 D0
    AND #$F8                     ; $D8D2: 29 F8
    TAY                          ; $D8D4: A8
    JSR Func_B00_DA61            ; $D8D5: 20 61 DA
    RTS                          ; $D8D8: 60

Loc_B00_D8D9:
    LDX $D3                      ; $D8D9: A6 D3
    LDA $D0                      ; $D8DB: A5 D0
    AND #$F8                     ; $D8DD: 29 F8
    TAY                          ; $D8DF: A8
    JSR Func_B00_DA61            ; $D8E0: 20 61 DA

Loc_B00_D8E3:
    RTS                          ; $D8E3: 60

Loc_B00_D8E4:
    LDX $D3                      ; $D8E4: A6 D3
    LDY $D0                      ; $D8E6: A4 D0
    JSR Func_B00_E08F            ; $D8E8: 20 8F E0
    CMP #$03                     ; $D8EB: C9 03
    BEQ Loc_B00_D8E3             ; $D8ED: F0 F4
    LDA $5A                      ; $D8EF: A5 5A
    CMP #$03                     ; $D8F1: C9 03
    BCS Loc_B00_D909             ; $D8F3: B0 14
    LDX $D3                      ; $D8F5: A6 D3
    LDY $D0                      ; $D8F7: A4 D0
    JSR Func_B00_E08F            ; $D8F9: 20 8F E0
    BEQ Loc_B00_D909             ; $D8FC: F0 0B
    CMP #$03                     ; $D8FE: C9 03
    BEQ Loc_B00_D909             ; $D900: F0 07
    LDX $4A                      ; $D902: A6 4A
    LDY $4B                      ; $D904: A4 4B
    JMP Func_B00_DA61            ; $D906: 4C 61 DA

Loc_B00_D909:
    LDA $5B                      ; $D909: A5 5B
    CMP #$02                     ; $D90B: C9 02
    BCS Loc_B00_D919             ; $D90D: B0 0A
    LDA $5A                      ; $D90F: A5 5A
    CMP #$08                     ; $D911: C9 08
    BEQ Loc_B00_D919             ; $D913: F0 04
    LDA #$04                     ; $D915: A9 04
    STA $5A                      ; $D917: 85 5A

Loc_B00_D919:
    LDA #$01                     ; $D919: A9 01
    STA $58                      ; $D91B: 85 58
    LDA #$0B                     ; $D91D: A9 0B
    STA $59                      ; $D91F: 85 59
    RTS                          ; $D921: 60

Func_B00_D922:
    LDA $58                      ; $D922: A5 58
    BEQ Loc_B00_D984             ; $D924: F0 5E
    LDX $D3                      ; $D926: A6 D3
    LDY $D0                      ; $D928: A4 D0
    JSR Func_B00_E08F            ; $D92A: 20 8F E0
    BEQ Loc_B00_D957             ; $D92D: F0 28
    CMP #$03                     ; $D92F: C9 03
    BEQ Loc_B00_D957             ; $D931: F0 24
    LDX $4A                      ; $D933: A6 4A
    LDY $4B                      ; $D935: A4 4B
    JSR Func_B00_DA61            ; $D937: 20 61 DA
    LDX $D3                      ; $D93A: A6 D3
    LDY $D0                      ; $D93C: A4 D0
    JSR Func_B00_E042            ; $D93E: 20 42 E0
    BNE Loc_B00_D96A             ; $D941: D0 27
    LDA $D1                      ; $D943: A5 D1
    AND #$FB                     ; $D945: 29 FB
    ORA #$02                     ; $D947: 09 02
    JSR Func_B00_DA45            ; $D949: 20 45 DA
    LDA #$01                     ; $D94C: A9 01
    STA $58                      ; $D94E: 85 58
    LDA #$0B                     ; $D950: A9 0B
    STA $59                      ; $D952: 85 59
    JMP Loc_B00_D980             ; $D954: 4C 80 D9

Loc_B00_D957:
    LDX $D3                      ; $D957: A6 D3
    LDY $D0                      ; $D959: A4 D0
    JSR Func_B00_E042            ; $D95B: 20 42 E0
    BEQ Loc_B00_D984             ; $D95E: F0 24
    CMP #$07                     ; $D960: C9 07
    BEQ Loc_B00_D985             ; $D962: F0 21
    LDA $59                      ; $D964: A5 59
    CMP #$0B                     ; $D966: C9 0B
    BCC Loc_B00_D974             ; $D968: 90 0A

Loc_B00_D96A:
    LDX $D3                      ; $D96A: A6 D3
    LDA $D0                      ; $D96C: A5 D0
    AND #$F8                     ; $D96E: 29 F8
    TAY                          ; $D970: A8
    JSR Func_B00_DA61            ; $D971: 20 61 DA

Loc_B00_D974:
    LDA #$00                     ; $D974: A9 00
    STA $58                      ; $D976: 85 58
    JSR Func_B00_D2BC            ; $D978: 20 BC D2
    AND #$80                     ; $D97B: 29 80
    BEQ Loc_B00_D980             ; $D97D: F0 01
    RTS                          ; $D97F: 60

Loc_B00_D980:
    LDA #$00                     ; $D980: A9 00
    STA $5B                      ; $D982: 85 5B

Loc_B00_D984:
    RTS                          ; $D984: 60

Loc_B00_D985:
    LDX $D3                      ; $D985: A6 D3
    LDA $D0                      ; $D987: A5 D0
    AND #$F0                     ; $D989: 29 F0
    TAY                          ; $D98B: A8
    JSR Func_B00_DA61            ; $D98C: 20 61 DA
    LDA $D3                      ; $D98F: A5 D3
    STA WorkPositionX                      ; $D991: 85 28
    LDA $D0                      ; $D993: A5 D0
    STA WorkPositionY                      ; $D995: 85 29
    JSR Func_B00_D23B            ; $D997: 20 3B D2
    BNE Loc_B00_D9D3             ; $D99A: D0 37
    LDX #$00                     ; $D99C: A2 00
    JSR Func_B00_D2BC            ; $D99E: 20 BC D2
    AND #$02                     ; $D9A1: 29 02
    BEQ Loc_B00_D9AD             ; $D9A3: F0 08
    JSR Func_B00_D9D4            ; $D9A5: 20 D4 D9
    LDX #$02                     ; $D9A8: A2 02
    JMP Loc_B00_D9B9             ; $D9AA: 4C B9 D9

Loc_B00_D9AD:
    JSR Func_B00_D2BC            ; $D9AD: 20 BC D2
    AND #$01                     ; $D9B0: 29 01
    BEQ Loc_B00_D9B9             ; $D9B2: F0 05
    JSR Func_B00_D9D4            ; $D9B4: 20 D4 D9
    LDX #$01                     ; $D9B7: A2 01

Loc_B00_D9B9:
    STX $5A                      ; $D9B9: 86 5A
    LDX #$03                     ; $D9BB: A2 03
    JSR Func_B00_D2BC            ; $D9BD: 20 BC D2
    AND #$80                     ; $D9C0: 29 80
    BEQ Loc_B00_D9C6             ; $D9C2: F0 02
    LDX #$00                     ; $D9C4: A2 00

Loc_B00_D9C6:
    STX $59                      ; $D9C6: 86 59
    LDX $D3                      ; $D9C8: A6 D3
    LDA $D0                      ; $D9CA: A5 D0
    CLC                          ; $D9CC: 18
    ADC #$04                     ; $D9CD: 69 04
    TAY                          ; $D9CF: A8
    JSR Func_B00_DA61            ; $D9D0: 20 61 DA

Loc_B00_D9D3:
    RTS                          ; $D9D3: 60

Func_B00_D9D4:
    LDA $5B                      ; $D9D4: A5 5B
    BNE Loc_B00_D9DC             ; $D9D6: D0 04
    LDA #$01                     ; $D9D8: A9 01
    STA $5B                      ; $D9DA: 85 5B

Loc_B00_D9DC:
    RTS                          ; $D9DC: 60

Func_B00_D9DD:
    LDA $58                      ; $D9DD: A5 58
    BNE Loc_B00_DA19             ; $D9DF: D0 38
    LDX $D3                      ; $D9E1: A6 D3
    LDY $D0                      ; $D9E3: A4 D0
    JSR Func_B00_E08F            ; $D9E5: 20 8F E0
    BEQ Loc_B00_DA19             ; $D9E8: F0 2F
    CMP #$03                     ; $D9EA: C9 03
    BEQ Loc_B00_DA19             ; $D9EC: F0 2B
    LDX $4A                      ; $D9EE: A6 4A
    LDY $4B                      ; $D9F0: A4 4B
    JSR Func_B00_DA61            ; $D9F2: 20 61 DA
    LDA $5E                      ; $D9F5: A5 5E
    EOR #$01                     ; $D9F7: 49 01
    STA $5E                      ; $D9F9: 85 5E
    LDX $D3                      ; $D9FB: A6 D3
    LDY $D0                      ; $D9FD: A4 D0
    JSR Func_B00_E042            ; $D9FF: 20 42 E0
    BNE Loc_B00_DA19             ; $DA02: D0 15
    LDA $D1                      ; $DA04: A5 D1
    AND #$FB                     ; $DA06: 29 FB
    ORA #$02                     ; $DA08: 09 02
    JSR Func_B00_DA45            ; $DA0A: 20 45 DA
    LDA #$01                     ; $DA0D: A9 01
    STA $58                      ; $DA0F: 85 58
    LDA #$0B                     ; $DA11: A9 0B
    STA $59                      ; $DA13: 85 59
    LDA #$00                     ; $DA15: A9 00
    STA $5B                      ; $DA17: 85 5B

Loc_B00_DA19:
    RTS                          ; $DA19: 60

Func_B00_DA1A:
    LDA $58                      ; $DA1A: A5 58
    BNE Loc_B00_DA44             ; $DA1C: D0 26
    JSR Func_B00_D2BC            ; $DA1E: 20 BC D2
    AND #$80                     ; $DA21: 29 80
    BEQ Loc_B00_DA44             ; $DA23: F0 1F
    LDX $D3                      ; $DA25: A6 D3
    LDY $D0                      ; $DA27: A4 D0
    JSR Func_B00_E042            ; $DA29: 20 42 E0
    CMP #$01                     ; $DA2C: C9 01
    BEQ Loc_B00_DA38             ; $DA2E: F0 08
    CMP #$02                     ; $DA30: C9 02
    BEQ Loc_B00_DA38             ; $DA32: F0 04
    CMP #$07                     ; $DA34: C9 07
    BNE Loc_B00_DA44             ; $DA36: D0 0C

Loc_B00_DA38:
    LDA #$01                     ; $DA38: A9 01
    STA $58                      ; $DA3A: 85 58
    LDA #$03                     ; $DA3C: A9 03
    STA $59                      ; $DA3E: 85 59
    LDA #$01                     ; $DA40: A9 01
    STA $48                      ; $DA42: 85 48

Loc_B00_DA44:
    RTS                          ; $DA44: 60

Func_B00_DA45:
    PHA                          ; $DA45: 48
    LDA BonusModeStep                      ; $DA46: A5 8F
    BEQ Loc_B00_DA50             ; $DA48: F0 06
    PLA                          ; $DA4A: 68
    LDA #$60                     ; $DA4B: A9 60
    JMP Loc_B00_DA51             ; $DA4D: 4C 51 DA

Loc_B00_DA50:
    PLA                          ; $DA50: 68

Loc_B00_DA51:
    TAX                          ; $DA51: AA
    STX $D1                      ; $DA52: 86 D1
    INX                          ; $DA54: E8
    STX $D5                      ; $DA55: 86 D5
    CLC                          ; $DA57: 18
    ADC #$10                     ; $DA58: 69 10
    STA $DD                      ; $DA5A: 85 DD
    TAX                          ; $DA5C: AA
    INX                          ; $DA5D: E8
    STX $D9                      ; $DA5E: 86 D9
    RTS                          ; $DA60: 60

Func_B00_DA61:
    STX $D3                      ; $DA61: 86 D3
    STX $DF                      ; $DA63: 86 DF
    TXA                          ; $DA65: 8A
    CLC                          ; $DA66: 18
    ADC #$08                     ; $DA67: 69 08
    STA $D7                      ; $DA69: 85 D7
    STA $DB                      ; $DA6B: 85 DB
    STY $D0                      ; $DA6D: 84 D0
    STY $D4                      ; $DA6F: 84 D4
    TYA                          ; $DA71: 98
    CLC                          ; $DA72: 18
    ADC #$08                     ; $DA73: 69 08
    STA $D8                      ; $DA75: 85 D8
    STA $DC                      ; $DA77: 85 DC
    RTS                          ; $DA79: 60

Func_B00_DA7A:
    LDX #$50                     ; $DA7A: A2 50
    LDY #$08                     ; $DA7C: A0 08
    JSR Func_B00_CD34            ; $DA7E: 20 34 CD
    LDA #$00                     ; $DA81: A9 00
    STA $9A                      ; $DA83: 85 9A
    STA $EC                      ; $DA85: 85 EC
    RTS                          ; $DA87: 60
    .incbin "assets/game-over-strings.bin", $0000, $0041
Func_B00_DAC9:
    LDA $9A                      ; $DAC9: A5 9A
    CLC                          ; $DACB: 18
    ADC #$01                     ; $DACC: 69 01
    AND #$01                     ; $DACE: 29 01
    STA $9A                      ; $DAD0: 85 9A
    BEQ Loc_B00_DAD5             ; $DAD2: F0 01
    RTS                          ; $DAD4: 60

Loc_B00_DAD5:
    LDA #$00                     ; $DAD5: A9 00
    STA $9A                      ; $DAD7: 85 9A
    LDA RoundComplete                      ; $DAD9: A5 E5
    BEQ Loc_B00_DADE             ; $DADB: F0 01
    RTS                          ; $DADD: 60

Loc_B00_DADE:
    LDA $57                      ; $DADE: A5 57
    BNE Loc_B00_DAE5             ; $DAE0: D0 03
    JMP Func_B00_DC52            ; $DAE2: 4C 52 DC

Loc_B00_DAE5:
    CMP #$02                     ; $DAE5: C9 02
    BEQ Loc_B00_DB1F             ; $DAE7: F0 36
    DEC $55                      ; $DAE9: C6 55
    BEQ Func_B00_DB52            ; $DAEB: F0 65
    LDA $55                      ; $DAED: A5 55
    CMP #$19                     ; $DAEF: C9 19
    BNE Loc_B00_DAF8             ; $DAF1: D0 05
    PHA                          ; $DAF3: 48
    JSR PlayLifeLostTheme            ; $DAF4: 20 82 F1
    PLA                          ; $DAF7: 68

Loc_B00_DAF8:
    LDX #$60                     ; $DAF8: A2 60
    CMP #$23                     ; $DAFA: C9 23
    BCC Loc_B00_DB0C             ; $DAFC: 90 0E
    LDX #$00                     ; $DAFE: A2 00
    CMP #$28                     ; $DB00: C9 28
    BCC Loc_B00_DB0C             ; $DB02: 90 08
    LDX #$02                     ; $DB04: A2 02
    CMP #$2D                     ; $DB06: C9 2D
    BCC Loc_B00_DB0C             ; $DB08: 90 02
    LDX #$06                     ; $DB0A: A2 06

Loc_B00_DB0C:
    TXA                          ; $DB0C: 8A
    JSR Func_B00_DFE8            ; $DB0D: 20 E8 DF
    LDA #$00                     ; $DB10: A9 00
    STA a:$0722                  ; $DB12: 8D 22 07
    STA a:$0726                  ; $DB15: 8D 26 07
    STA a:$072A                  ; $DB18: 8D 2A 07
    STA a:$072E                  ; $DB1B: 8D 2E 07
    RTS                          ; $DB1E: 60

Loc_B00_DB1F:
    LDA $55                      ; $DB1F: A5 55
    BEQ Loc_B00_DB28             ; $DB21: F0 05
    DEC $55                      ; $DB23: C6 55
    JMP Loc_B00_DB3C             ; $DB25: 4C 3C DB

Loc_B00_DB28:
    LDX $51                      ; $DB28: A6 51
    CPX #$12                     ; $DB2A: E0 12
    BEQ Loc_B00_DB30             ; $DB2C: F0 02
    INC $51                      ; $DB2E: E6 51

Loc_B00_DB30:
    LDA a:$0720                  ; $DB30: AD 20 07
    JSR ApplyVerticalMotionDelta            ; $DB33: 20 AB D2
    LDX a:$0723                  ; $DB36: AE 23 07
    JSR Func_B00_DFFC            ; $DB39: 20 FC DF

Loc_B00_DB3C:
    LDA #$6C                     ; $DB3C: A9 6C
    JSR Func_B00_DFE8            ; $DB3E: 20 E8 DF
    LDA a:$0720                  ; $DB41: AD 20 07
    CMP #$D8                     ; $DB44: C9 D8
    BCC Loc_B00_DB51             ; $DB46: 90 09
    LDA $51                      ; $DB48: A5 51
    CMP #$0B                     ; $DB4A: C9 0B
    BCC Loc_B00_DB51             ; $DB4C: 90 03
    JMP Loc_B00_DD2C             ; $DB4E: 4C 2C DD

Loc_B00_DB51:
    RTS                          ; $DB51: 60

Func_B00_DB52:
    LDA AttractMode                      ; $DB52: A5 A7
    BEQ Loc_B00_DB59             ; $DB54: F0 03
    JMP ReturnToTitleMenu            ; $DB56: 4C EF C1

Loc_B00_DB59:
    LDA BonusModeStep                      ; $DB59: A5 8F
    BEQ Loc_B00_DB76             ; $DB5B: F0 19
    JSR HideAllSprites            ; $DB5D: 20 AA EF
    LDA #$BC                     ; $DB60: A9 BC
    STA $00                      ; $DB62: 85 00
    LDA #$DA                     ; $DB64: A9 DA
    STA $01                      ; $DB66: 85 01
    LDA #$2A                     ; $DB68: A9 2A
    STA $02                      ; $DB6A: 85 02
    LDA #$21                     ; $DB6C: A9 21
    STA $03                      ; $DB6E: 85 03
    JSR QueuePpuString            ; $DB70: 20 D7 EB
    JMP Func_B00_DC26            ; $DB73: 4C 26 DC

Loc_B00_DB76:
    LDA TwoPlayerMode                      ; $DB76: A5 E0
    BNE Loc_B00_DBC1             ; $DB78: D0 47
    DEC PlayerOneSpareLives                      ; $DB7A: C6 BE
    BPL Loc_B00_DBBE             ; $DB7C: 10 40
    LDA #$FF                     ; $DB7E: A9 FF
    STA $E2                      ; $DB80: 85 E2

Loc_B00_DB82:
    JSR HideAllSprites            ; $DB82: 20 AA EF
    LDA #$AF                     ; $DB85: A9 AF
    STA $00                      ; $DB87: 85 00
    LDA #$DA                     ; $DB89: A9 DA
    STA $01                      ; $DB8B: 85 01
    LDA #$CA                     ; $DB8D: A9 CA
    STA $02                      ; $DB8F: 85 02
    LDA #$21                     ; $DB91: A9 21
    STA $03                      ; $DB93: 85 03
    JSR QueuePpuString            ; $DB95: 20 D7 EB
    LDA #$88                     ; $DB98: A9 88
    STA $00                      ; $DB9A: 85 00
    LDA #$DA                     ; $DB9C: A9 DA
    STA $01                      ; $DB9E: 85 01
    LDA #$EA                     ; $DBA0: A9 EA
    STA $02                      ; $DBA2: 85 02
    LDA #$21                     ; $DBA4: A9 21
    STA $03                      ; $DBA6: 85 03
    JSR QueuePpuString            ; $DBA8: 20 D7 EB
    LDA #$AF                     ; $DBAB: A9 AF
    STA $00                      ; $DBAD: 85 00
    LDA #$DA                     ; $DBAF: A9 DA
    STA $01                      ; $DBB1: 85 01
    LDA #$0A                     ; $DBB3: A9 0A
    STA $02                      ; $DBB5: 85 02
    LDA #$22                     ; $DBB7: A9 22
    STA $03                      ; $DBB9: 85 03
    JSR QueuePpuString            ; $DBBB: 20 D7 EB

Loc_B00_DBBE:
    JMP Func_B00_DC26            ; $DBBE: 4C 26 DC

Loc_B00_DBC1:
    LDA ActivePlayer                      ; $DBC1: A5 E1
    BNE Loc_B00_DBE4             ; $DBC3: D0 1F
    LDA #$01                     ; $DBC5: A9 01
    STA ActivePlayer                      ; $DBC7: 85 E1
    DEC PlayerOneSpareLives                      ; $DBC9: C6 BE
    BPL Loc_B00_DBBE             ; $DBCB: 10 F1
    LDA $E2                      ; $DBCD: A5 E2
    ORA #$F0                     ; $DBCF: 09 F0
    STA $E2                      ; $DBD1: 85 E2
    JSR Func_B00_DC03            ; $DBD3: 20 03 DC
    LDA #$95                     ; $DBD6: A9 95
    STA $00                      ; $DBD8: 85 00
    LDA #$DA                     ; $DBDA: A9 DA
    STA $01                      ; $DBDC: 85 01
    JSR Func_B00_DC17            ; $DBDE: 20 17 DC
    JMP Loc_B00_DB82             ; $DBE1: 4C 82 DB

Loc_B00_DBE4:
    LDA #$00                     ; $DBE4: A9 00
    STA ActivePlayer                      ; $DBE6: 85 E1
    DEC PlayerTwoSpareLives                      ; $DBE8: C6 BF
    BPL Loc_B00_DBBE             ; $DBEA: 10 D2
    LDA $E2                      ; $DBEC: A5 E2
    ORA #$0F                     ; $DBEE: 09 0F
    STA $E2                      ; $DBF0: 85 E2
    JSR Func_B00_DC03            ; $DBF2: 20 03 DC
    LDA #$A2                     ; $DBF5: A9 A2
    STA $00                      ; $DBF7: 85 00
    LDA #$DA                     ; $DBF9: A9 DA
    STA $01                      ; $DBFB: 85 01
    JSR Func_B00_DC17            ; $DBFD: 20 17 DC
    JMP Loc_B00_DB82             ; $DC00: 4C 82 DB

Func_B00_DC03:
    LDA #$AF                     ; $DC03: A9 AF
    STA $00                      ; $DC05: 85 00
    LDA #$DA                     ; $DC07: A9 DA
    STA $01                      ; $DC09: 85 01
    LDA #$8A                     ; $DC0B: A9 8A
    STA $02                      ; $DC0D: 85 02
    LDA #$21                     ; $DC0F: A9 21
    STA $03                      ; $DC11: 85 03
    JSR QueuePpuString            ; $DC13: 20 D7 EB
    RTS                          ; $DC16: 60

Func_B00_DC17:
    LDA #$AA                     ; $DC17: A9 AA
    STA $02                      ; $DC19: 85 02
    LDA #$21                     ; $DC1B: A9 21
    STA $03                      ; $DC1D: 85 03
    JSR QueuePpuString            ; $DC1F: 20 D7 EB
    JSR Func_B00_CD21            ; $DC22: 20 21 CD
    RTS                          ; $DC25: 60

Func_B00_DC26:
    JSR Func_B00_CD21            ; $DC26: 20 21 CD
    LDA #$00                     ; $DC29: A9 00
    STA BonusModeStep                      ; $DC2B: 85 8F
    JSR PublishHudValues            ; $DC2D: 20 70 C2
    LDA #$07                     ; $DC30: A9 07
    JSR BusyDelayUnits            ; $DC32: 20 0C C6
    LDA $E2                      ; $DC35: A5 E2
    BEQ Loc_B00_DC47             ; $DC37: F0 0E
    LDA #$14                     ; $DC39: A9 14
    JSR BusyDelayUnits            ; $DC3B: 20 0C C6
    LDA $E2                      ; $DC3E: A5 E2
    CMP #$FF                     ; $DC40: C9 FF
    BNE Loc_B00_DC47             ; $DC42: D0 03
    JMP ReturnToTitleMenu            ; $DC44: 4C EF C1

Loc_B00_DC47:
    JSR GetCurrentBonusModeStep            ; $DC47: 20 62 C2
    BEQ Loc_B00_DC4F             ; $DC4A: F0 03
    JMP DelayRoundClearPresentation             ; $DC4C: 4C C2 C2

Loc_B00_DC4F:
    JMP RestartAfterLostLife            ; $DC4F: 4C 08 C3

Func_B00_DC52:
    LDA #$00                     ; $DC52: A9 00
    STA $48                      ; $DC54: 85 48
    LDX a:$0723                  ; $DC56: AE 23 07
    LDY a:$0720                  ; $DC59: AC 20 07
    STX $4A                      ; $DC5C: 86 4A
    STY $4B                      ; $DC5E: 84 4B
    LDA $50                      ; $DC60: A5 50
    BEQ Loc_B00_DC67             ; $DC62: F0 03
    JMP Loc_B00_DD05             ; $DC64: 4C 05 DD

Loc_B00_DC67:
    CPY #$D0                     ; $DC67: C0 D0
    BCC Loc_B00_DC72             ; $DC69: 90 07
    CPY #$E0                     ; $DC6B: C0 E0
    BCS Loc_B00_DC72             ; $DC6D: B0 03
    JMP Loc_B00_DD2C             ; $DC6F: 4C 2C DD

Loc_B00_DC72:
    LDA a:$0721                  ; $DC72: AD 21 07
    CMP #$80                     ; $DC75: C9 80
    BCS Loc_B00_DC95             ; $DC77: B0 1C
    LDA #$4E                     ; $DC79: A9 4E
    JSR Func_B00_DFE8            ; $DC7B: 20 E8 DF
    INC $A3                      ; $DC7E: E6 A3
    LDA $A3                      ; $DC80: A5 A3
    CMP #$14                     ; $DC82: C9 14
    BCC Loc_B00_DCF2             ; $DC84: 90 6C
    JSR ReadGameplayControls            ; $DC86: 20 20 C6
    AND #$C0                     ; $DC89: 29 C0
    BEQ Loc_B00_DCF2             ; $DC8B: F0 65
    LDA #$86                     ; $DC8D: A9 86
    JSR Func_B00_DFE8            ; $DC8F: 20 E8 DF
    JMP Loc_B00_DCF2             ; $DC92: 4C F2 DC

Loc_B00_DC95:
    JSR ReadGameplayControls            ; $DC95: 20 20 C6
    AND #$0F                     ; $DC98: 29 0F
    BEQ Loc_B00_DCF2             ; $DC9A: F0 56
    PHA                          ; $DC9C: 48
    STA $52                      ; $DC9D: 85 52
    CMP #$03                     ; $DC9F: C9 03
    BCC Loc_B00_DCE6             ; $DCA1: 90 43
    LDA #$00                     ; $DCA3: A9 00
    STA $53                      ; $DCA5: 85 53
    LDX a:$0723                  ; $DCA7: AE 23 07
    LDY a:$0720                  ; $DCAA: AC 20 07
    JSR Func_B00_E056            ; $DCAD: 20 56 E0
    CMP #$03                     ; $DCB0: C9 03
    BNE Loc_B00_DCDD             ; $DCB2: D0 29
    LDX a:$0723                  ; $DCB4: AE 23 07
    LDY a:$0720                  ; $DCB7: AC 20 07
    JSR Func_B00_E0BF            ; $DCBA: 20 BF E0
    CMP #$03                     ; $DCBD: C9 03
    BNE Loc_B00_DCCE             ; $DCBF: D0 0D
    LDX a:$0723                  ; $DCC1: AE 23 07
    LDY a:$0720                  ; $DCC4: AC 20 07
    JSR Func_B00_E0C7            ; $DCC7: 20 C7 E0
    CMP #$03                     ; $DCCA: C9 03
    BEQ Loc_B00_DCDD             ; $DCCC: F0 0F

Loc_B00_DCCE:
    LDA a:$0723                  ; $DCCE: AD 23 07
    CLC                          ; $DCD1: 18
    ADC #$08                     ; $DCD2: 69 08
    AND #$F0                     ; $DCD4: 29 F0
    TAX                          ; $DCD6: AA
    LDY a:$0720                  ; $DCD7: AC 20 07
    JSR Func_B00_DFFC            ; $DCDA: 20 FC DF

Loc_B00_DCDD:
    LDX a:$0723                  ; $DCDD: AE 23 07
    LDY a:$0720                  ; $DCE0: AC 20 07
    JMP Loc_B00_DCEE             ; $DCE3: 4C EE DC

Loc_B00_DCE6:
    LDA $53                      ; $DCE6: A5 53
    CMP #$02                     ; $DCE8: C9 02
    BEQ Loc_B00_DCEE             ; $DCEA: F0 02
    INC $53                      ; $DCEC: E6 53

Loc_B00_DCEE:
    PLA                          ; $DCEE: 68
    JMP Loc_B00_DD49             ; $DCEF: 4C 49 DD

Loc_B00_DCF2:
    LDA #$00                     ; $DCF2: A9 00
    STA $53                      ; $DCF4: 85 53
    LDA a:$0721                  ; $DCF6: AD 21 07
    CMP #$80                     ; $DCF9: C9 80
    BCC Loc_B00_DD02             ; $DCFB: 90 05
    AND #$F8                     ; $DCFD: 29 F8
    CLC                          ; $DCFF: 18
    ADC #$06                     ; $DD00: 69 06

Loc_B00_DD02:
    JMP Loc_B00_DD96             ; $DD02: 4C 96 DD

Loc_B00_DD05:
    LDX $51                      ; $DD05: A6 51
    CPX #$12                     ; $DD07: E0 12
    BNE Loc_B00_DD19             ; $DD09: D0 0E
    INC $EC                      ; $DD0B: E6 EC
    LDA $EC                      ; $DD0D: A5 EC
    CMP #$05                     ; $DD0F: C9 05
    BNE Loc_B00_DD16             ; $DD11: D0 03
    JSR PlayLongFallEffect            ; $DD13: 20 ED EF

Loc_B00_DD16:
    JMP Loc_B00_DD1B             ; $DD16: 4C 1B DD

Loc_B00_DD19:
    INC $51                      ; $DD19: E6 51

Loc_B00_DD1B:
    LDA a:$0720                  ; $DD1B: AD 20 07
    JSR ApplyVerticalMotionDelta            ; $DD1E: 20 AB D2
    LDX a:$0723                  ; $DD21: AE 23 07
    CPY #$D0                     ; $DD24: C0 D0
    BCC Loc_B00_DD43             ; $DD26: 90 1B
    CPY #$E0                     ; $DD28: C0 E0
    BCS Loc_B00_DD43             ; $DD2A: B0 17

Loc_B00_DD2C:
    LDA #$01                     ; $DD2C: A9 01
    STA $57                      ; $DD2E: 85 57
    LDA #$32                     ; $DD30: A9 32
    STA $55                      ; $DD32: 85 55
    LDX a:$0723                  ; $DD34: AE 23 07
    LDY #$D8                     ; $DD37: A0 D8
    JSR Func_B00_DFFC            ; $DD39: 20 FC DF
    LDA #$00                     ; $DD3C: A9 00
    STA Pulse1Active                      ; $DD3E: 85 34
    STA TriangleActive                      ; $DD40: 85 3C
    RTS                          ; $DD42: 60

Loc_B00_DD43:
    LDA #$01                     ; $DD43: A9 01
    STA $48                      ; $DD45: 85 48
    LDA $52                      ; $DD47: A5 52

Loc_B00_DD49:
    STA $44                      ; $DD49: 85 44
    LDA a:$0721                  ; $DD4B: AD 21 07
    STA $45                      ; $DD4E: 85 45
    LDA $52                      ; $DD50: A5 52
    STA $46                      ; $DD52: 85 46
    LDA #$02                     ; $DD54: A9 02
    STA $47                      ; $DD56: 85 47
    LDA $50                      ; $DD58: A5 50
    BEQ Loc_B00_DD60             ; $DD5A: F0 04
    LDA $53                      ; $DD5C: A5 53
    STA $47                      ; $DD5E: 85 47

Loc_B00_DD60:
    JSR Func_B00_E0D6            ; $DD60: 20 D6 E0
    LDA $45                      ; $DD63: A5 45
    STA a:$0721                  ; $DD65: 8D 21 07
    LDA $46                      ; $DD68: A5 46
    STA $52                      ; $DD6A: 85 52
    JSR Func_B00_DFFC            ; $DD6C: 20 FC DF
    LDA $50                      ; $DD6F: A5 50
    BEQ Loc_B00_DD81             ; $DD71: F0 0E
    LDA a:$0721                  ; $DD73: AD 21 07
    CMP #$80                     ; $DD76: C9 80
    BCC Loc_B00_DD96             ; $DD78: 90 1C
    AND #$FB                     ; $DD7A: 29 FB
    ORA #$02                     ; $DD7C: 09 02
    JMP Loc_B00_DD96             ; $DD7E: 4C 96 DD

Loc_B00_DD81:
    LDA a:$0721                  ; $DD81: AD 21 07
    CMP #$80                     ; $DD84: C9 80
    BCC Loc_B00_DD96             ; $DD86: 90 0E
    CLC                          ; $DD88: 18
    ADC #$02                     ; $DD89: 69 02
    AND #$06                     ; $DD8B: 29 06
    STA $44                      ; $DD8D: 85 44
    LDA a:$0721                  ; $DD8F: AD 21 07
    AND #$F8                     ; $DD92: 29 F8
    ORA $44                      ; $DD94: 05 44

Loc_B00_DD96:
    TAX                          ; $DD96: AA
    LDA $EC                      ; $DD97: A5 EC
    CMP #$07                     ; $DD99: C9 07
    BCC Loc_B00_DDA4             ; $DD9B: 90 07
    AND #$03                     ; $DD9D: 29 03
    TAX                          ; $DD9F: AA
    LDA a:$DDB5,X                ; $DDA0: BD B5 DD
    TAX                          ; $DDA3: AA

Loc_B00_DDA4:
    TXA                          ; $DDA4: 8A
    JSR Func_B00_DFE8            ; $DDA5: 20 E8 DF
    JSR Func_B00_DDC2            ; $DDA8: 20 C2 DD
    JSR Func_B00_DE47            ; $DDAB: 20 47 DE
    JSR Func_B00_DF56            ; $DDAE: 20 56 DF
    JSR Func_B00_DF96            ; $DDB1: 20 96 DF
    RTS                          ; $DDB4: 60
    .incbin "assets/player-pose-maps.bin", $0000, $000D
Func_B00_DDC2:
    LDA ScreenShakePhase                      ; $DDC2: A5 CC
    BNE Loc_B00_DE04             ; $DDC4: D0 3E
    LDA $50                      ; $DDC6: A5 50
    BNE Loc_B00_DE04             ; $DDC8: D0 3A
    LDX a:$0723                  ; $DDCA: AE 23 07
    LDY a:$0720                  ; $DDCD: AC 20 07
    JSR Func_B00_E01D            ; $DDD0: 20 1D E0
    BEQ Loc_B00_DE05             ; $DDD3: F0 30
    CMP #$03                     ; $DDD5: C9 03
    BEQ Loc_B00_DE04             ; $DDD7: F0 2B
    LDX a:$0723                  ; $DDD9: AE 23 07
    LDY a:$0720                  ; $DDDC: AC 20 07
    JSR Func_B00_E056            ; $DDDF: 20 56 E0
    CMP #$03                     ; $DDE2: C9 03
    BEQ Loc_B00_DDF8             ; $DDE4: F0 12
    LDA $52                      ; $DDE6: A5 52
    CMP #$04                     ; $DDE8: C9 04
    BNE Loc_B00_DDF8             ; $DDEA: D0 0C
    LDX $4A                      ; $DDEC: A6 4A
    LDA a:$0720                  ; $DDEE: AD 20 07
    AND #$F8                     ; $DDF1: 29 F8
    TAY                          ; $DDF3: A8
    JSR Func_B00_DFFC            ; $DDF4: 20 FC DF
    RTS                          ; $DDF7: 60

Loc_B00_DDF8:
    LDX a:$0723                  ; $DDF8: AE 23 07
    LDA a:$0720                  ; $DDFB: AD 20 07
    AND #$F8                     ; $DDFE: 29 F8
    TAY                          ; $DE00: A8
    JSR Func_B00_DFFC            ; $DE01: 20 FC DF

Loc_B00_DE04:
    RTS                          ; $DE04: 60

Loc_B00_DE05:
    LDX a:$0723                  ; $DE05: AE 23 07
    LDY a:$0720                  ; $DE08: AC 20 07
    JSR Func_B00_E056            ; $DE0B: 20 56 E0
    CMP #$03                     ; $DE0E: C9 03
    BEQ Loc_B00_DE04             ; $DE10: F0 F2
    LDA $52                      ; $DE12: A5 52
    CMP #$03                     ; $DE14: C9 03
    BCS Loc_B00_DE2E             ; $DE16: B0 16
    LDX a:$0723                  ; $DE18: AE 23 07
    LDY a:$0720                  ; $DE1B: AC 20 07
    JSR Func_B00_E056            ; $DE1E: 20 56 E0
    BEQ Loc_B00_DE2E             ; $DE21: F0 0B
    CMP #$03                     ; $DE23: C9 03
    BEQ Loc_B00_DE2E             ; $DE25: F0 07
    LDX $4A                      ; $DE27: A6 4A
    LDY $4B                      ; $DE29: A4 4B
    JMP Func_B00_DFFC            ; $DE2B: 4C FC DF

Loc_B00_DE2E:
    LDA $53                      ; $DE2E: A5 53
    CMP #$02                     ; $DE30: C9 02
    BCS Loc_B00_DE3E             ; $DE32: B0 0A
    LDA $52                      ; $DE34: A5 52
    CMP #$08                     ; $DE36: C9 08
    BEQ Loc_B00_DE3E             ; $DE38: F0 04
    LDA #$04                     ; $DE3A: A9 04
    STA $52                      ; $DE3C: 85 52

Loc_B00_DE3E:
    LDA #$01                     ; $DE3E: A9 01
    STA $50                      ; $DE40: 85 50
    LDA #$0B                     ; $DE42: A9 0B
    STA $51                      ; $DE44: 85 51

Loc_B00_DE46:
    RTS                          ; $DE46: 60

Func_B00_DE47:
    LDA $50                      ; $DE47: A5 50
    BEQ Loc_B00_DE46             ; $DE49: F0 FB
    LDX a:$0723                  ; $DE4B: AE 23 07
    LDY a:$0720                  ; $DE4E: AC 20 07
    JSR Func_B00_E056            ; $DE51: 20 56 E0
    BEQ Loc_B00_DE90             ; $DE54: F0 3A
    CMP #$03                     ; $DE56: C9 03
    BEQ Loc_B00_DE85             ; $DE58: F0 2B
    LDX $4A                      ; $DE5A: A6 4A
    LDY $4B                      ; $DE5C: A4 4B
    JSR Func_B00_DFFC            ; $DE5E: 20 FC DF
    LDX a:$0723                  ; $DE61: AE 23 07
    LDY a:$0720                  ; $DE64: AC 20 07
    JSR Func_B00_E01D            ; $DE67: 20 1D E0
    BNE Loc_B00_DEAC             ; $DE6A: D0 40
    LDA a:$0721                  ; $DE6C: AD 21 07
    CMP #$80                     ; $DE6F: C9 80
    BCC Loc_B00_DE7A             ; $DE71: 90 07
    AND #$FB                     ; $DE73: 29 FB
    ORA #$02                     ; $DE75: 09 02
    JSR Func_B00_DFE8            ; $DE77: 20 E8 DF

Loc_B00_DE7A:
    LDA #$01                     ; $DE7A: A9 01
    STA $50                      ; $DE7C: 85 50
    LDA #$0B                     ; $DE7E: A9 0B
    STA $51                      ; $DE80: 85 51
    JMP Loc_B00_DED5             ; $DE82: 4C D5 DE

Loc_B00_DE85:
    LDX $52                      ; $DE85: A6 52
    LDA a:$DDB9,X                ; $DE87: BD B9 DD
    JSR Func_B00_DFE8            ; $DE8A: 20 E8 DF
    JSR StopPulse2Stream            ; $DE8D: 20 E8 EF

Loc_B00_DE90:
    LDX a:$0723                  ; $DE90: AE 23 07
    LDY a:$0720                  ; $DE93: AC 20 07
    JSR Func_B00_E01D            ; $DE96: 20 1D E0
    BEQ Loc_B00_DED9             ; $DE99: F0 3E
    CMP #$07                     ; $DE9B: C9 07
    BEQ Loc_B00_DEE9             ; $DE9D: F0 4A
    CMP #$03                     ; $DE9F: C9 03
    BEQ Loc_B00_DEA6             ; $DEA1: F0 03
    JSR PlayLandingEffect            ; $DEA3: 20 28 F1

Loc_B00_DEA6:
    LDA $51                      ; $DEA6: A5 51
    CMP #$0B                     ; $DEA8: C9 0B
    BCC Loc_B00_DEBB             ; $DEAA: 90 0F

Loc_B00_DEAC:
    LDX a:$0723                  ; $DEAC: AE 23 07
    LDA a:$0720                  ; $DEAF: AD 20 07
    AND #$F8                     ; $DEB2: 29 F8
    TAY                          ; $DEB4: A8
    JSR Func_B00_DFFC            ; $DEB5: 20 FC DF
    JSR Func_B00_CB05            ; $DEB8: 20 05 CB

Loc_B00_DEBB:
    LDA #$00                     ; $DEBB: A9 00
    STA $50                      ; $DEBD: 85 50
    STA $EC                      ; $DEBF: 85 EC
    STA $A3                      ; $DEC1: 85 A3
    LDA a:$0721                  ; $DEC3: AD 21 07
    CMP #$80                     ; $DEC6: C9 80
    BCC Loc_B00_DEDE             ; $DEC8: 90 14
    JSR ReadGameplayControls            ; $DECA: 20 20 C6
    AND #$80                     ; $DECD: 29 80
    BEQ Loc_B00_DED5             ; $DECF: F0 04
    LDA $24                      ; $DED1: A5 24
    BEQ Loc_B00_DEDA             ; $DED3: F0 05

Loc_B00_DED5:
    LDA #$00                     ; $DED5: A9 00
    STA $53                      ; $DED7: 85 53

Loc_B00_DED9:
    RTS                          ; $DED9: 60

Loc_B00_DEDA:
    JSR PlayJumpEffect            ; $DEDA: 20 0C F1
    RTS                          ; $DEDD: 60

Loc_B00_DEDE:
    LDA #$FF                     ; $DEDE: A9 FF
    STA ScreenShakeY                      ; $DEE0: 85 CD
    LDA #$01                     ; $DEE2: A9 01
    STA ScreenShakePhase                      ; $DEE4: 85 CC
    JMP Loc_B00_DED5             ; $DEE6: 4C D5 DE

Loc_B00_DEE9:
    LDX a:$0723                  ; $DEE9: AE 23 07
    LDA a:$0720                  ; $DEEC: AD 20 07
    AND #$F0                     ; $DEEF: 29 F0
    TAY                          ; $DEF1: A8
    JSR Func_B00_DFFC            ; $DEF2: 20 FC DF
    LDA a:$0723                  ; $DEF5: AD 23 07
    STA WorkPositionX                      ; $DEF8: 85 28
    LDA a:$0720                  ; $DEFA: AD 20 07
    STA WorkPositionY                      ; $DEFD: 85 29
    JSR Func_B00_D23B            ; $DEFF: 20 3B D2
    BNE Loc_B00_DF4C             ; $DF02: D0 48
    LDX $52                      ; $DF04: A6 52
    JSR ReadGameplayControls            ; $DF06: 20 20 C6
    AND #$02                     ; $DF09: 29 02
    BEQ Loc_B00_DF15             ; $DF0B: F0 08
    JSR Func_B00_DF4D            ; $DF0D: 20 4D DF
    LDX #$02                     ; $DF10: A2 02
    JMP Loc_B00_DF21             ; $DF12: 4C 21 DF

Loc_B00_DF15:
    JSR ReadGameplayControls            ; $DF15: 20 20 C6
    AND #$01                     ; $DF18: 29 01
    BEQ Loc_B00_DF21             ; $DF1A: F0 05
    JSR Func_B00_DF4D            ; $DF1C: 20 4D DF
    LDX #$01                     ; $DF1F: A2 01

Loc_B00_DF21:
    STX $52                      ; $DF21: 86 52
    LDX #$03                     ; $DF23: A2 03
    LDA a:$0721                  ; $DF25: AD 21 07
    CMP #$80                     ; $DF28: C9 80
    BCC Loc_B00_DF3D             ; $DF2A: 90 11
    JSR ReadGameplayControls            ; $DF2C: 20 20 C6
    AND #$80                     ; $DF2F: 29 80
    BEQ Loc_B00_DF3D             ; $DF31: F0 0A
    LDA $24                      ; $DF33: A5 24
    BNE Loc_B00_DF3D             ; $DF35: D0 06
    LDA #$01                     ; $DF37: A9 01
    STA $24                      ; $DF39: 85 24
    LDX #$00                     ; $DF3B: A2 00

Loc_B00_DF3D:
    STX $51                      ; $DF3D: 86 51
    LDX a:$0723                  ; $DF3F: AE 23 07
    LDA a:$0720                  ; $DF42: AD 20 07
    CLC                          ; $DF45: 18
    ADC #$04                     ; $DF46: 69 04
    TAY                          ; $DF48: A8
    JSR Func_B00_DFFC            ; $DF49: 20 FC DF

Loc_B00_DF4C:
    RTS                          ; $DF4C: 60

Func_B00_DF4D:
    LDA $53                      ; $DF4D: A5 53
    BNE Loc_B00_DF55             ; $DF4F: D0 04
    LDA #$01                     ; $DF51: A9 01
    STA $53                      ; $DF53: 85 53

Loc_B00_DF55:
    RTS                          ; $DF55: 60

Func_B00_DF56:
    LDA $50                      ; $DF56: A5 50
    BNE Loc_B00_DF95             ; $DF58: D0 3B
    LDX a:$0723                  ; $DF5A: AE 23 07
    LDY a:$0720                  ; $DF5D: AC 20 07
    JSR Func_B00_E056            ; $DF60: 20 56 E0
    BEQ Loc_B00_DF95             ; $DF63: F0 30
    CMP #$03                     ; $DF65: C9 03
    BEQ Loc_B00_DF95             ; $DF67: F0 2C
    LDX $4A                      ; $DF69: A6 4A
    LDY $4B                      ; $DF6B: A4 4B
    JSR Func_B00_DFFC            ; $DF6D: 20 FC DF
    LDX a:$0723                  ; $DF70: AE 23 07
    LDY a:$0720                  ; $DF73: AC 20 07
    JSR Func_B00_E01D            ; $DF76: 20 1D E0
    BNE Loc_B00_DF95             ; $DF79: D0 1A
    LDA a:$0721                  ; $DF7B: AD 21 07
    CMP #$80                     ; $DF7E: C9 80
    BCC Loc_B00_DF89             ; $DF80: 90 07
    AND #$FB                     ; $DF82: 29 FB
    ORA #$02                     ; $DF84: 09 02
    JSR Func_B00_DFE8            ; $DF86: 20 E8 DF

Loc_B00_DF89:
    LDA #$01                     ; $DF89: A9 01
    STA $50                      ; $DF8B: 85 50
    LDA #$0B                     ; $DF8D: A9 0B
    STA $51                      ; $DF8F: 85 51
    LDA #$00                     ; $DF91: A9 00
    STA $53                      ; $DF93: 85 53

Loc_B00_DF95:
    RTS                          ; $DF95: 60

Func_B00_DF96:
    LDA $50                      ; $DF96: A5 50
    BNE Loc_B00_DFD4             ; $DF98: D0 3A
    LDA a:$0721                  ; $DF9A: AD 21 07
    CMP #$80                     ; $DF9D: C9 80
    BCC Loc_B00_DFD4             ; $DF9F: 90 33
    JSR ReadGameplayControls            ; $DFA1: 20 20 C6
    AND #$80                     ; $DFA4: 29 80
    BEQ Loc_B00_DFD4             ; $DFA6: F0 2C
    LDA $24                      ; $DFA8: A5 24
    BNE Loc_B00_DFD4             ; $DFAA: D0 28
    LDA #$01                     ; $DFAC: A9 01
    STA $24                      ; $DFAE: 85 24
    LDX a:$0723                  ; $DFB0: AE 23 07
    LDY a:$0720                  ; $DFB3: AC 20 07
    JSR Func_B00_E01D            ; $DFB6: 20 1D E0
    CMP #$01                     ; $DFB9: C9 01
    BEQ Loc_B00_DFC5             ; $DFBB: F0 08
    CMP #$02                     ; $DFBD: C9 02
    BEQ Loc_B00_DFC5             ; $DFBF: F0 04
    CMP #$07                     ; $DFC1: C9 07
    BNE Loc_B00_DFD4             ; $DFC3: D0 0F

Loc_B00_DFC5:
    LDA #$01                     ; $DFC5: A9 01
    STA $50                      ; $DFC7: 85 50
    LDA #$03                     ; $DFC9: A9 03
    STA $51                      ; $DFCB: 85 51
    LDA #$01                     ; $DFCD: A9 01
    STA $48                      ; $DFCF: 85 48
    JSR PlayJumpEffect            ; $DFD1: 20 0C F1

Loc_B00_DFD4:
    RTS                          ; $DFD4: 60

; Nineteen signed Y deltas, indexed as bytes by shared player/enemy motion
; The earlier structural pointer guess linked unrelated compressed level bytes
VerticalMotionDeltas:
    .incbin "assets/vertical-motion-deltas.bin"

Func_B00_DFE8:
    TAX                          ; $DFE8: AA
    STX a:$0721                  ; $DFE9: 8E 21 07
    INX                          ; $DFEC: E8
    STX a:$0725                  ; $DFED: 8E 25 07
    CLC                          ; $DFF0: 18
    ADC #$10                     ; $DFF1: 69 10
    STA a:$072D                  ; $DFF3: 8D 2D 07
    TAX                          ; $DFF6: AA
    INX                          ; $DFF7: E8
    STX a:$0729                  ; $DFF8: 8E 29 07
    RTS                          ; $DFFB: 60

Func_B00_DFFC:
    STX a:$0723                  ; $DFFC: 8E 23 07
    STX a:$072F                  ; $DFFF: 8E 2F 07
    TXA                          ; $E002: 8A
    CLC                          ; $E003: 18
    ADC #$08                     ; $E004: 69 08
    STA a:$0727                  ; $E006: 8D 27 07
    STA a:$072B                  ; $E009: 8D 2B 07
    STY a:$0720                  ; $E00C: 8C 20 07
    STY a:$0724                  ; $E00F: 8C 24 07
    TYA                          ; $E012: 98
    CLC                          ; $E013: 18
    ADC #$08                     ; $E014: 69 08
    STA a:$0728                  ; $E016: 8D 28 07
    STA a:$072C                  ; $E019: 8D 2C 07
    RTS                          ; $E01C: 60

Func_B00_E01D:
    LDA $53                      ; $E01D: A5 53
    BEQ Func_B00_E042            ; $E01F: F0 21
    LDA a:$0721                  ; $E021: AD 21 07
    CMP #$80                     ; $E024: C9 80
    BCC Func_B00_E042            ; $E026: 90 1A
    LDA $52                      ; $E028: A5 52
    CMP #$03                     ; $E02A: C9 03
    BCS Func_B00_E042            ; $E02C: B0 14
    CMP #$02                     ; $E02E: C9 02
    BNE Loc_B00_E039             ; $E030: D0 07
    TXA                          ; $E032: 8A
    CLC                          ; $E033: 18
    ADC #$0B                     ; $E034: 69 0B
    JMP Loc_B00_E03D             ; $E036: 4C 3D E0

Loc_B00_E039:
    TXA                          ; $E039: 8A
    CLC                          ; $E03A: 18
    ADC #$04                     ; $E03B: 69 04

Loc_B00_E03D:
    STA WorkPositionX                      ; $E03D: 85 28
    JMP Loc_B00_E048             ; $E03F: 4C 48 E0

Func_B00_E042:
    TXA                          ; $E042: 8A
    CLC                          ; $E043: 18
    ADC #$08                     ; $E044: 69 08
    STA WorkPositionX                      ; $E046: 85 28

Loc_B00_E048:
    TYA                          ; $E048: 98
    SEC                          ; $E049: 38
    SBC #$20                     ; $E04A: E9 20
    STA WorkPositionY                      ; $E04C: 85 29
    JSR Func_B00_E0CF            ; $E04E: 20 CF E0
    LDY #$10                     ; $E051: A0 10
    LDA ($00),Y                  ; $E053: B1 00
    RTS                          ; $E055: 60

Func_B00_E056:
    LDA $53                      ; $E056: A5 53
    BEQ Func_B00_E07B            ; $E058: F0 21
    LDA a:$0721                  ; $E05A: AD 21 07
    CMP #$80                     ; $E05D: C9 80
    BCC Func_B00_E07B            ; $E05F: 90 1A
    LDA $52                      ; $E061: A5 52
    CMP #$03                     ; $E063: C9 03
    BCS Func_B00_E07B            ; $E065: B0 14
    CMP #$02                     ; $E067: C9 02
    BNE Loc_B00_E072             ; $E069: D0 07
    TXA                          ; $E06B: 8A
    CLC                          ; $E06C: 18
    ADC #$06                     ; $E06D: 69 06
    JMP Loc_B00_E076             ; $E06F: 4C 76 E0

Loc_B00_E072:
    TXA                          ; $E072: 8A
    CLC                          ; $E073: 18
    ADC #$09                     ; $E074: 69 09

Loc_B00_E076:
    STA WorkPositionX                      ; $E076: 85 28
    JMP Loc_B00_E081             ; $E078: 4C 81 E0

Func_B00_E07B:
    TXA                          ; $E07B: 8A
    CLC                          ; $E07C: 18
    ADC #$08                     ; $E07D: 69 08
    STA WorkPositionX                      ; $E07F: 85 28

Loc_B00_E081:
    TYA                          ; $E081: 98
    SEC                          ; $E082: 38
    SBC #$18                     ; $E083: E9 18
    STA WorkPositionY                      ; $E085: 85 29
    JSR Func_B00_E0CF            ; $E087: 20 CF E0
    LDY #$00                     ; $E08A: A0 00
    LDA ($00),Y                  ; $E08C: B1 00
    RTS                          ; $E08E: 60

Func_B00_E08F:
    LDA $5B                      ; $E08F: A5 5B
    BEQ Func_B00_E07B            ; $E091: F0 E8
    LDA $5A                      ; $E093: A5 5A
    CMP #$03                     ; $E095: C9 03
    BCS Func_B00_E07B            ; $E097: B0 E2
    CMP #$02                     ; $E099: C9 02
    BNE Loc_B00_E0A4             ; $E09B: D0 07
    TXA                          ; $E09D: 8A
    CLC                          ; $E09E: 18
    ADC #$06                     ; $E09F: 69 06
    JMP Loc_B00_E076             ; $E0A1: 4C 76 E0

Loc_B00_E0A4:
    TXA                          ; $E0A4: 8A
    CLC                          ; $E0A5: 18
    ADC #$0A                     ; $E0A6: 69 0A
    JMP Loc_B00_E076             ; $E0A8: 4C 76 E0

Func_B00_E0AB:
    TXA                          ; $E0AB: 8A
    CLC                          ; $E0AC: 18
    ADC #$08                     ; $E0AD: 69 08
    STA WorkPositionX                      ; $E0AF: 85 28
    TYA                          ; $E0B1: 98
    SEC                          ; $E0B2: 38
    SBC #$28                     ; $E0B3: E9 28
    STA WorkPositionY                      ; $E0B5: 85 29
    JSR Func_B00_E0CF            ; $E0B7: 20 CF E0
    LDY #$00                     ; $E0BA: A0 00
    LDA ($00),Y                  ; $E0BC: B1 00
    RTS                          ; $E0BE: 60

Func_B00_E0BF:
    JSR Func_B00_E07B            ; $E0BF: 20 7B E0
    DEC $00                      ; $E0C2: C6 00
    LDA ($00),Y                  ; $E0C4: B1 00
    RTS                          ; $E0C6: 60

Func_B00_E0C7:
    JSR Func_B00_E07B            ; $E0C7: 20 7B E0
    INC $00                      ; $E0CA: E6 00
    LDA ($00),Y                  ; $E0CC: B1 00
    RTS                          ; $E0CE: 60

Func_B00_E0CF:
    JSR WorkPixelsToCellCoordinates            ; $E0CF: 20 DC E8
    JSR GetDesignCellPointer            ; $E0D2: 20 6D E3
    RTS                          ; $E0D5: 60

Func_B00_E0D6:
    LDA $44                      ; $E0D6: A5 44
    AND #$02                     ; $E0D8: 29 02
    BNE Loc_B00_E111             ; $E0DA: D0 35
    LDA $44                      ; $E0DC: A5 44
    AND #$01                     ; $E0DE: 29 01
    BNE Loc_B00_E123             ; $E0E0: D0 41
    LDA $48                      ; $E0E2: A5 48
    BNE Loc_B00_E0F2             ; $E0E4: D0 0C
    LDA $44                      ; $E0E6: A5 44
    AND #$04                     ; $E0E8: 29 04
    BNE Loc_B00_E102             ; $E0EA: D0 16
    LDA $44                      ; $E0EC: A5 44
    AND #$08                     ; $E0EE: 29 08
    BNE Loc_B00_E0F3             ; $E0F0: D0 01

Loc_B00_E0F2:
    RTS                          ; $E0F2: 60

Loc_B00_E0F3:
    DEY                          ; $E0F3: 88
    DEY                          ; $E0F4: 88
    LDA $45                      ; $E0F5: A5 45
    AND #$C7                     ; $E0F7: 29 C7
    ORA #$08                     ; $E0F9: 09 08
    STA $45                      ; $E0FB: 85 45
    LDA #$08                     ; $E0FD: A9 08
    STA $46                      ; $E0FF: 85 46
    RTS                          ; $E101: 60

Loc_B00_E102:
    INY                          ; $E102: C8
    INY                          ; $E103: C8
    LDA $45                      ; $E104: A5 45
    AND #$C7                     ; $E106: 29 C7
    ORA #$00                     ; $E108: 09 00
    STA $45                      ; $E10A: 85 45
    LDA #$04                     ; $E10C: A9 04
    STA $46                      ; $E10E: 85 46
    RTS                          ; $E110: 60

Loc_B00_E111:
    TXA                          ; $E111: 8A
    SEC                          ; $E112: 38
    SBC $47                      ; $E113: E5 47
    TAX                          ; $E115: AA
    LDA $45                      ; $E116: A5 45
    AND #$C7                     ; $E118: 29 C7
    ORA #$28                     ; $E11A: 09 28
    STA $45                      ; $E11C: 85 45
    LDA #$02                     ; $E11E: A9 02
    STA $46                      ; $E120: 85 46
    RTS                          ; $E122: 60

Loc_B00_E123:
    TXA                          ; $E123: 8A
    CLC                          ; $E124: 18
    ADC $47                      ; $E125: 65 47
    TAX                          ; $E127: AA
    LDA $45                      ; $E128: A5 45
    AND #$C7                     ; $E12A: 29 C7
    ORA #$20                     ; $E12C: 09 20
    STA $45                      ; $E12E: 85 45
    LDA #$01                     ; $E130: A9 01
    STA $46                      ; $E132: 85 46
    RTS                          ; $E134: 60

.include "src/design.asm"
.assert * = $E3CD, lderror, "Native design.asm span changed"

.include "src/stage_render.asm"
.assert * = $E945, lderror, "Native stage_render.asm span changed"

.include "src/ppu_coordinates.asm"
.assert * = $E975, lderror, "Native PPU coordinate span changed"

.include "src/stage_codec.asm"
.assert * = $EBD7, lderror, "Native stage codec span changed"

.include "src/ppu_queue.asm"
.assert * = $EC73, lderror, "Native ppu_queue span changed"

.include "src/title.asm"
.assert * = $EF4D, lderror, "Native title.asm span changed"

.include "src/ppu_control.asm"
.assert * = $EFE3, lderror, "Native ppu_control span changed"

.include "src/audio.asm"
.assert * = $F600, lderror, "Native audio span changed"

; Manifest-backed levels; original CPU $F600-$FFAA.
StageRecords:
    .incbin "assets/levels.bin"
    .incbin "assets/reserved-prg-tail.bin", $0000, $004E
IrqReturn:
    RTI                          ; $FFF9: 40
NmiVector:
    .addr NmiInterrupt

ResetVector:
    .addr ResetEntry

IrqVector:
    .addr IrqReturn
