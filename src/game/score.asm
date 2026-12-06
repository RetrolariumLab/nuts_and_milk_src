; Score units, high-score comparison and unsigned decimal conversion; $C69C-$C7C7
; Scores use binary units of ten displayed points; the HUD appends the zero
; Conversion emits five decimal glyphs plus zero; callers render four/two/one
; Scratch $00-$08 are shared with PPU and stage services, not persistent state

AddOneScoreUnit:
    LDA #$01
    JMP AddScoreUnits

; Native score helper not referenced by the reconstructed static call graph
AddTwoScoreUnitsUnused:
    LDA #$02
    JMP AddScoreUnits

AddFiveScoreUnits:
    LDA #$05
    JMP AddScoreUnits

AddEightScoreUnits:
    LDA #$08
    JMP AddScoreUnits

; Native score helper not referenced by the reconstructed static call graph
AddSixteenScoreUnitsUnused:
    LDA #$10
    JMP AddScoreUnits

AddRemainingTimerToScore:
    LDA RoundTimerUnits
    JMP AddScoreUnits

AddScoreUnits:
    STA ScoreIncrement
    LDA AttractMode
    BNE ScoreAttractReturn
    LDA ActivePlayer
    BEQ AddPlayerOneScore
    LDA PlayerTwoScoreLo
    CLC
    ADC ScoreIncrement
    STA PlayerTwoScoreLo
    LDA PlayerTwoScoreHi
    ADC #$00
    STA PlayerTwoScoreHi
    JMP ComparePlayerTwoHighScore

AddPlayerOneScore:
    LDA PlayerOneScoreLo
    CLC
    ADC ScoreIncrement
    STA PlayerOneScoreLo
    LDA PlayerOneScoreHi
    ADC #$00
    STA PlayerOneScoreHi
    JMP ComparePlayerOneHighScore

ScoreAttractReturn:
    RTS

ComparePlayerOneHighScore:
    LDA PlayerOneScoreLo
    SEC
    SBC HighScoreLo
    LDA PlayerOneScoreHi
    SBC HighScoreHi
    BCC PlayerOneScoreReturn
    LDA PlayerOneScoreLo
    STA HighScoreLo
    LDA PlayerOneScoreHi
    STA HighScoreHi

PlayerOneScoreReturn:
    RTS

ComparePlayerTwoHighScore:
    LDA PlayerTwoScoreLo
    SEC
    SBC HighScoreLo
    LDA PlayerTwoScoreHi
    SBC HighScoreHi
    BCC PlayerTwoScoreReturn
    LDA PlayerTwoScoreLo
    STA HighScoreLo
    LDA PlayerTwoScoreHi
    STA HighScoreHi

PlayerTwoScoreReturn:
    RTS

RenderFourDecimalDigits:
    JSR ConvertUnsignedDecimal
    LDA #<(DecimalDigitBuffer+1)
    STA $00
    LDA #$00
    STA $01
    JMP SubmitDecimalString

RenderTwoDecimalDigits:
    JSR ConvertUnsignedDecimal
    LDA #<(DecimalDigitBuffer+3)
    STA $00
    LDA #$00
    STA $01
    JMP SubmitDecimalString

RenderOneDecimalDigit:
    JSR ConvertUnsignedDecimal
    LDA #<(DecimalDigitBuffer+4)
    STA $00
    LDA #$00
    STA $01

SubmitDecimalString:
    LDA DirectPpuDrawing
    BEQ QueueDecimalString
    JMP WritePpuString

QueueDecimalString:
    JMP QueuePpuString

ConvertUnsignedDecimal:
    TXA
    PHA
    TYA
    PHA
    LDA DecimalValueLo
    STA $00
    LDA DecimalValueHi
    STA $01
    LDA #<DecimalDivisors
    STA $02
    LDA #>DecimalDivisors
    STA $03
    LDA #<DecimalDigitBuffer
    STA $06
    LDA #$00
    STA $07
    LDX #$05

ConvertNextDecimalPlace:
    LDA #$00
    STA $08
    LDY #$00
    LDA ($02),Y
    STA $04
    INY
    LDA ($02),Y
    STA $05

SubtractDecimalDivisor:
    LDA $00
    SEC
    SBC $04
    STA $00
    LDA $01
    SBC $05
    STA $01
    BCC RestoreDecimalRemainder
    INC $08
    JMP SubtractDecimalDivisor

RestoreDecimalRemainder:
    LDA $00
    CLC
    ADC $04
    STA $00
    LDA $01
    ADC $05
    STA $01
    LDY #$00
    LDA $08
    ORA #$30
    STA ($06),Y
    LDA $02
    CLC
    ADC #$02
    STA $02
    LDA $03
    ADC #$00
    STA $03
    INC $06
    BNE AdvanceDecimalPlace
    INC $07

AdvanceDecimalPlace:
    DEX
    BNE ConvertNextDecimalPlace
    LDA #$00
    STA DecimalStringTerminator
    PLA
    TAY
    PLA
    TAX
    JSR ComputePpuTileAddress
    LDA $00
    STA $02
    LDA $01
    STA $03
    RTS
DecimalDivisors:
    .incbin "../../assets/generated/decimal-divisors.bin"
