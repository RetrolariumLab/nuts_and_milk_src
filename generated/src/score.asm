; Score units, high-score comparison and unsigned decimal conversion; $C69C-$C7C7
; Scores use binary units of ten displayed points; the HUD appends the zero
; Conversion emits five decimal glyphs plus zero; callers render four/two/one
; Scratch $00-$08 are shared with PPU and stage services, not persistent state

AddOneScoreUnit:
    LDA #$01  ; $C69C: A9 01
    JMP AddScoreUnits  ; $C69E: 4C BA C6

; Native score helper not referenced by the reconstructed static call graph
AddTwoScoreUnitsUnused:
    LDA #$02  ; $C6A1: A9 02
    JMP AddScoreUnits  ; $C6A3: 4C BA C6

AddFiveScoreUnits:
    LDA #$05  ; $C6A6: A9 05
    JMP AddScoreUnits  ; $C6A8: 4C BA C6

AddEightScoreUnits:
    LDA #$08  ; $C6AB: A9 08
    JMP AddScoreUnits  ; $C6AD: 4C BA C6

; Native score helper not referenced by the reconstructed static call graph
AddSixteenScoreUnitsUnused:
    LDA #$10  ; $C6B0: A9 10
    JMP AddScoreUnits  ; $C6B2: 4C BA C6

AddRemainingTimerToScore:
    LDA RoundTimerUnits  ; $C6B5: A5 21
    JMP AddScoreUnits  ; $C6B7: 4C BA C6

AddScoreUnits:
    STA ScoreIncrement  ; $C6BA: 85 A6
    LDA AttractMode  ; $C6BC: A5 A7
    BNE ScoreAttractReturn  ; $C6BE: D0 24
    LDA ActivePlayer  ; $C6C0: A5 E1
    BEQ AddPlayerOneScore  ; $C6C2: F0 10
    LDA PlayerTwoScoreLo  ; $C6C4: A5 BC
    CLC  ; $C6C6: 18
    ADC ScoreIncrement  ; $C6C7: 65 A6
    STA PlayerTwoScoreLo  ; $C6C9: 85 BC
    LDA PlayerTwoScoreHi  ; $C6CB: A5 BD
    ADC #$00  ; $C6CD: 69 00
    STA PlayerTwoScoreHi  ; $C6CF: 85 BD
    JMP ComparePlayerTwoHighScore  ; $C6D1: 4C F9 C6

AddPlayerOneScore:
    LDA PlayerOneScoreLo  ; $C6D4: A5 B8
    CLC  ; $C6D6: 18
    ADC ScoreIncrement  ; $C6D7: 65 A6
    STA PlayerOneScoreLo  ; $C6D9: 85 B8
    LDA PlayerOneScoreHi  ; $C6DB: A5 B9
    ADC #$00  ; $C6DD: 69 00
    STA PlayerOneScoreHi  ; $C6DF: 85 B9
    JMP ComparePlayerOneHighScore  ; $C6E1: 4C E5 C6

ScoreAttractReturn:
    RTS  ; $C6E4: 60

ComparePlayerOneHighScore:
    LDA PlayerOneScoreLo  ; $C6E5: A5 B8
    SEC  ; $C6E7: 38
    SBC HighScoreLo  ; $C6E8: E5 BA
    LDA PlayerOneScoreHi  ; $C6EA: A5 B9
    SBC HighScoreHi  ; $C6EC: E5 BB
    BCC PlayerOneScoreReturn  ; $C6EE: 90 08
    LDA PlayerOneScoreLo  ; $C6F0: A5 B8
    STA HighScoreLo  ; $C6F2: 85 BA
    LDA PlayerOneScoreHi  ; $C6F4: A5 B9
    STA HighScoreHi  ; $C6F6: 85 BB

PlayerOneScoreReturn:
    RTS  ; $C6F8: 60

ComparePlayerTwoHighScore:
    LDA PlayerTwoScoreLo  ; $C6F9: A5 BC
    SEC  ; $C6FB: 38
    SBC HighScoreLo  ; $C6FC: E5 BA
    LDA PlayerTwoScoreHi  ; $C6FE: A5 BD
    SBC HighScoreHi  ; $C700: E5 BB
    BCC PlayerTwoScoreReturn  ; $C702: 90 08
    LDA PlayerTwoScoreLo  ; $C704: A5 BC
    STA HighScoreLo  ; $C706: 85 BA
    LDA PlayerTwoScoreHi  ; $C708: A5 BD
    STA HighScoreHi  ; $C70A: 85 BB

PlayerTwoScoreReturn:
    RTS  ; $C70C: 60

RenderFourDecimalDigits:
    JSR ConvertUnsignedDecimal  ; $C70D: 20 3E C7
    LDA #<(DecimalDigitBuffer+1)  ; $C710: A9 B1
    STA $00  ; $C712: 85 00
    LDA #$00  ; $C714: A9 00
    STA $01  ; $C716: 85 01
    JMP SubmitDecimalString  ; $C718: 4C 34 C7

RenderTwoDecimalDigits:
    JSR ConvertUnsignedDecimal  ; $C71B: 20 3E C7
    LDA #<(DecimalDigitBuffer+3)  ; $C71E: A9 B3
    STA $00  ; $C720: 85 00
    LDA #$00  ; $C722: A9 00
    STA $01  ; $C724: 85 01
    JMP SubmitDecimalString  ; $C726: 4C 34 C7

RenderOneDecimalDigit:
    JSR ConvertUnsignedDecimal  ; $C729: 20 3E C7
    LDA #<(DecimalDigitBuffer+4)  ; $C72C: A9 B4
    STA $00  ; $C72E: 85 00
    LDA #$00  ; $C730: A9 00
    STA $01  ; $C732: 85 01

SubmitDecimalString:
    LDA DirectPpuDrawing  ; $C734: A5 E6
    BEQ QueueDecimalString  ; $C736: F0 03
    JMP WritePpuString  ; $C738: 4C 5B EC

QueueDecimalString:
    JMP QueuePpuString  ; $C73B: 4C D7 EB

ConvertUnsignedDecimal:
    TXA  ; $C73E: 8A
    PHA  ; $C73F: 48
    TYA  ; $C740: 98
    PHA  ; $C741: 48
    LDA DecimalValueLo  ; $C742: A5 B6
    STA $00  ; $C744: 85 00
    LDA DecimalValueHi  ; $C746: A5 B7
    STA $01  ; $C748: 85 01
    LDA #<DecimalDivisors  ; $C74A: A9 BE
    STA $02  ; $C74C: 85 02
    LDA #>DecimalDivisors  ; $C74E: A9 C7
    STA $03  ; $C750: 85 03
    LDA #<DecimalDigitBuffer  ; $C752: A9 B0
    STA $06  ; $C754: 85 06
    LDA #$00  ; $C756: A9 00
    STA $07  ; $C758: 85 07
    LDX #$05  ; $C75A: A2 05

ConvertNextDecimalPlace:
    LDA #$00  ; $C75C: A9 00
    STA $08  ; $C75E: 85 08
    LDY #$00  ; $C760: A0 00
    LDA ($02),Y  ; $C762: B1 02
    STA $04  ; $C764: 85 04
    INY  ; $C766: C8
    LDA ($02),Y  ; $C767: B1 02
    STA $05  ; $C769: 85 05

SubtractDecimalDivisor:
    LDA $00  ; $C76B: A5 00
    SEC  ; $C76D: 38
    SBC $04  ; $C76E: E5 04
    STA $00  ; $C770: 85 00
    LDA $01  ; $C772: A5 01
    SBC $05  ; $C774: E5 05
    STA $01  ; $C776: 85 01
    BCC RestoreDecimalRemainder  ; $C778: 90 05
    INC $08  ; $C77A: E6 08
    JMP SubtractDecimalDivisor  ; $C77C: 4C 6B C7

RestoreDecimalRemainder:
    LDA $00  ; $C77F: A5 00
    CLC  ; $C781: 18
    ADC $04  ; $C782: 65 04
    STA $00  ; $C784: 85 00
    LDA $01  ; $C786: A5 01
    ADC $05  ; $C788: 65 05
    STA $01  ; $C78A: 85 01
    LDY #$00  ; $C78C: A0 00
    LDA $08  ; $C78E: A5 08
    ORA #$30  ; $C790: 09 30
    STA ($06),Y  ; $C792: 91 06
    LDA $02  ; $C794: A5 02
    CLC  ; $C796: 18
    ADC #$02  ; $C797: 69 02
    STA $02  ; $C799: 85 02
    LDA $03  ; $C79B: A5 03
    ADC #$00  ; $C79D: 69 00
    STA $03  ; $C79F: 85 03
    INC $06  ; $C7A1: E6 06
    BNE AdvanceDecimalPlace  ; $C7A3: D0 02
    INC $07  ; $C7A5: E6 07

AdvanceDecimalPlace:
    DEX  ; $C7A7: CA
    BNE ConvertNextDecimalPlace  ; $C7A8: D0 B2
    LDA #$00  ; $C7AA: A9 00
    STA DecimalStringTerminator  ; $C7AC: 85 B5
    PLA  ; $C7AE: 68
    TAY  ; $C7AF: A8
    PLA  ; $C7B0: 68
    TAX  ; $C7B1: AA
    JSR ComputePpuTileAddress  ; $C7B2: 20 53 E9
    LDA $00  ; $C7B5: A5 00
    STA $02  ; $C7B7: 85 02
    LDA $01  ; $C7B9: A5 01
    STA $03  ; $C7BB: 85 03
    RTS  ; $C7BD: 60
DecimalDivisors:
    .incbin "assets/decimal-divisors.bin"
