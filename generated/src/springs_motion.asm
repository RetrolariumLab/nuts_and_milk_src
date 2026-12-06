; Spring countdowns and shared byte-magnitude/vertical-motion helpers; $D1D4-$D2BB
; Two spring records at $88/$8A contain active and countdown bytes
; Their OAM metasprites begin at $E0/$F0; trigger countdown is three updates
; Vertical motion indexes the nineteen signed deltas and clamps early upward wrap

ResetSpringStates:
    LDX #$00  ; $D1D4: A2 00
    TXA  ; $D1D6: 8A
    LDY #$04  ; $D1D7: A0 04

ClearSpringStateByte:
    STA $88,X  ; $D1D9: 95 88
    INX  ; $D1DB: E8
    DEY  ; $D1DC: 88
    BNE ClearSpringStateByte  ; $D1DD: D0 FA
    RTS  ; $D1DF: 60

HideBonusSpringTiles:
    LDA BonusModeStep  ; $D1E0: A5 8F
    BEQ BonusSpringTilesReturn  ; $D1E2: F0 0E
    LDA #$60  ; $D1E4: A9 60
    LDY #$E0  ; $D1E6: A0 E0
    JSR SetMetaspriteTiles  ; $D1E8: 20 A1 D1
    LDA #$60  ; $D1EB: A9 60
    LDY #$F0  ; $D1ED: A0 F0
    JSR SetMetaspriteTiles  ; $D1EF: 20 A1 D1

BonusSpringTilesReturn:
    RTS  ; $D1F2: 60

UpdateSpringStates:
    LDA PlayerHalfRatePhase  ; $D1F3: A5 9A
    BEQ SelectFirstSpringState  ; $D1F5: F0 01
    RTS  ; $D1F7: 60

SelectFirstSpringState:
    LDA #$88  ; $D1F8: A9 88
    STA $02  ; $D1FA: 85 02
    LDA #$00  ; $D1FC: A9 00
    STA $03  ; $D1FE: 85 03
    LDA #$E0  ; $D200: A9 E0
    STA $45  ; $D202: 85 45
    LDA #$02  ; $D204: A9 02
    STA $46  ; $D206: 85 46

UpdateNextSpringState:
    JSR UpdateOneSpringCountdown  ; $D208: 20 1E D2
    LDA $02  ; $D20B: A5 02
    CLC  ; $D20D: 18
    ADC #$02  ; $D20E: 69 02
    STA $02  ; $D210: 85 02
    LDA $45  ; $D212: A5 45
    CLC  ; $D214: 18
    ADC #$10  ; $D215: 69 10
    STA $45  ; $D217: 85 45
    DEC $46  ; $D219: C6 46
    BNE UpdateNextSpringState  ; $D21B: D0 EB
    RTS  ; $D21D: 60

UpdateOneSpringCountdown:
    LDY #$00  ; $D21E: A0 00
    LDA ($02),Y  ; $D220: B1 02
    BEQ SpringCountdownReturn  ; $D222: F0 16
    INY  ; $D224: C8
    LDA ($02),Y  ; $D225: B1 02
    SEC  ; $D227: 38
    SBC #$01  ; $D228: E9 01
    STA ($02),Y  ; $D22A: 91 02
    BNE SpringCountdownReturn  ; $D22C: D0 0C
    DEY  ; $D22E: 88
    LDA #$00  ; $D22F: A9 00
    STA ($02),Y  ; $D231: 91 02
    LDA #$C0  ; $D233: A9 C0
    LDY $45  ; $D235: A4 45
    JSR SetMetaspriteTiles  ; $D237: 20 A1 D1

SpringCountdownReturn:
    RTS  ; $D23A: 60

TryTriggerSpring:
    LDA #$88  ; $D23B: A9 88
    STA $02  ; $D23D: 85 02
    LDA #$00  ; $D23F: A9 00
    STA $03  ; $D241: 85 03
    LDA #$E0  ; $D243: A9 E0
    STA $45  ; $D245: 85 45
    LDA #$02  ; $D247: A9 02
    STA $46  ; $D249: 85 46
    LDA #$01  ; $D24B: A9 01
    STA $44  ; $D24D: 85 44

CheckNextSpringTrigger:
    JSR CheckOneSpringTrigger  ; $D24F: 20 67 D2
    LDA $02  ; $D252: A5 02
    CLC  ; $D254: 18
    ADC #$02  ; $D255: 69 02
    STA $02  ; $D257: 85 02
    LDA $45  ; $D259: A5 45
    CLC  ; $D25B: 18
    ADC #$10  ; $D25C: 69 10
    STA $45  ; $D25E: 85 45
    DEC $46  ; $D260: C6 46
    BNE CheckNextSpringTrigger  ; $D262: D0 EB
    LDA $44  ; $D264: A5 44
    RTS  ; $D266: 60

CheckOneSpringTrigger:
    LDY #$00  ; $D267: A0 00
    LDA ($02),Y  ; $D269: B1 02
    BNE SpringTriggerReturn  ; $D26B: D0 33
    LDY $45  ; $D26D: A4 45
    LDA WorkPositionX  ; $D26F: A5 28
    CLC  ; $D271: 18
    ADC #$08  ; $D272: 69 08
    AND #$F0  ; $D274: 29 F0
    CMP a:$0703,Y  ; $D276: D9 03 07
    BNE SpringTriggerReturn  ; $D279: D0 25
    LDA WorkPositionY  ; $D27B: A5 29
    CLC  ; $D27D: 18
    ADC #$10  ; $D27E: 69 10
    AND #$F0  ; $D280: 29 F0
    CMP a:OamBuffer,Y  ; $D282: D9 00 07
    BNE SpringTriggerReturn  ; $D285: D0 19
    LDY #$00  ; $D287: A0 00
    LDA #$01  ; $D289: A9 01
    STA ($02),Y  ; $D28B: 91 02
    INY  ; $D28D: C8
    LDA #$03  ; $D28E: A9 03
    STA ($02),Y  ; $D290: 91 02
    LDA #$C2  ; $D292: A9 C2
    LDY $45  ; $D294: A4 45
    JSR SetMetaspriteTiles  ; $D296: 20 A1 D1
    LDA #$00  ; $D299: A9 00
    STA $44  ; $D29B: 85 44
    JSR PlayStunEnemyEffect  ; $D29D: 20 C8 F0

SpringTriggerReturn:
    RTS  ; $D2A0: 60

AbsoluteByteMagnitude:
    CMP #$80  ; $D2A1: C9 80
    BCC AbsoluteByteMagnitudeDone  ; $D2A3: 90 05
    EOR #$FF  ; $D2A5: 49 FF
    CLC  ; $D2A7: 18
    ADC #$01  ; $D2A8: 69 01

AbsoluteByteMagnitudeDone:
    RTS  ; $D2AA: 60

ApplyVerticalMotionDelta:
    CLC  ; $D2AB: 18
    ADC a:VerticalMotionDeltas,X  ; $D2AC: 7D D5 DF
    TAY  ; $D2AF: A8
    CPX #$0B  ; $D2B0: E0 0B
    BCS VerticalMotionDeltaDone  ; $D2B2: B0 07
    CMP #$C8  ; $D2B4: C9 C8
    BCC VerticalMotionDeltaDone  ; $D2B6: 90 03
    LDA #$00  ; $D2B8: A9 00
    TAY  ; $D2BA: A8

VerticalMotionDeltaDone:
    RTS  ; $D2BB: 60
