; Delay loops, gameplay controller selection and attract input; $C60C-$C69B
; Attract input is consumed per call, and player paths can call more than once
; Do not label its durations as video frames; the stream has no explicit terminator
; In live input, B is also mapped to A and aligned-cell logic may clear Up
; TwoPlayerMode selects ActivePlayer; single-player may use either controller

BusyDelayUnits:
    LDY #$00

NextBusyDelayUnit:
    JSR BusyDelaySlice
    SEC
    SBC #$01
    BNE NextBusyDelayUnit
    RTS

BusyDelaySlice:
    LDX #$00

BusyDelayCounterLoop:
    DEX
    BNE BusyDelayCounterLoop
    DEY
    BNE BusyDelayCounterLoop
    RTS

ReadGameplayControls:
    LDA AttractMode
    BEQ ReadLiveGameplayControls
    TYA
    PHA
    LDA AttractInputReadCountdown
    BNE ConsumeAttractControlRead
    LDY AttractInputCursor
    LDA a:AttractInputProgram,Y
    STA AttractInputButtons
    LDA a:AttractInputProgram+1,Y
    STA AttractInputReadCountdown
    INY
    INY
    STY AttractInputCursor

ConsumeAttractControlRead:
    DEC AttractInputReadCountdown
    PLA
    TAY
    LDA AttractInputButtons
    RTS

ReadLiveGameplayControls:
    LDA GoalState
    CMP #$02
    BEQ ReturnNoGameplayButtons
    LDA TwoPlayerMode
    BNE SelectActivePlayerController
    LDA Controller1Buttons
    BNE UseController1Buttons
    JMP UseController2Buttons

SelectActivePlayerController:
    LDA ActivePlayer
    BEQ UseController1Buttons

UseController2Buttons:
    LDA Controller2Buttons
    JMP FilterGameplayButtons

UseController1Buttons:
    LDA Controller1Buttons

FilterGameplayButtons:
    STA InputFilterScratch
    AND #$40
    ASL A
    ORA InputFilterScratch
    PHA
    TXA
    PHA
    TYA
    PHA
    LDA a:$0720
    AND #$0F
    BNE ReturnGameplayButtons
    LDX a:$0723
    LDY a:$0720
    JSR ReadPlayerBodyCell
    BEQ BlockUpAtAlignedCell

ReturnGameplayButtons:
    PLA
    TAY
    PLA
    TAX
    PLA
    RTS

BlockUpAtAlignedCell:
    PLA
    TAY
    PLA
    TAX
    PLA
    AND #$F7
    RTS

ReturnNoGameplayButtons:
    LDA #$00
    RTS

AdvanceInputRandomSeed:
    LDA Controller1Buttons
    ORA Controller2Buttons
    BEQ IncrementInputRandomSeed
    LDA InputRandomSeed
    CLC
    ADC #$03
    STA InputRandomSeed

IncrementInputRandomSeed:
    INC InputRandomSeed
    RTS
