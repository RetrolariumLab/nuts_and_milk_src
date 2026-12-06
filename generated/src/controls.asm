; Delay loops, gameplay controller selection and attract input; $C60C-$C69B
; Attract input is consumed per call, and player paths can call more than once
; Do not label its durations as video frames; the stream has no explicit terminator
; In live input, B is also mapped to A and aligned-cell logic may clear Up
; TwoPlayerMode selects ActivePlayer; single-player may use either controller

BusyDelayUnits:
    LDY #$00  ; $C60C: A0 00

NextBusyDelayUnit:
    JSR BusyDelaySlice  ; $C60E: 20 17 C6
    SEC  ; $C611: 38
    SBC #$01  ; $C612: E9 01
    BNE NextBusyDelayUnit  ; $C614: D0 F8
    RTS  ; $C616: 60

BusyDelaySlice:
    LDX #$00  ; $C617: A2 00

BusyDelayCounterLoop:
    DEX  ; $C619: CA
    BNE BusyDelayCounterLoop  ; $C61A: D0 FD
    DEY  ; $C61C: 88
    BNE BusyDelayCounterLoop  ; $C61D: D0 FA
    RTS  ; $C61F: 60

ReadGameplayControls:
    LDA AttractMode  ; $C620: A5 A7
    BEQ ReadLiveGameplayControls  ; $C622: F0 1D
    TYA  ; $C624: 98
    PHA  ; $C625: 48
    LDA AttractInputReadCountdown  ; $C626: A5 A2
    BNE ConsumeAttractControlRead  ; $C628: D0 10
    LDY AttractInputCursor  ; $C62A: A4 A0
    LDA a:AttractInputProgram,Y  ; $C62C: B9 70 C0
    STA AttractInputButtons  ; $C62F: 85 A1
    LDA a:AttractInputProgram+1,Y  ; $C631: B9 71 C0
    STA AttractInputReadCountdown  ; $C634: 85 A2
    INY  ; $C636: C8
    INY  ; $C637: C8
    STY AttractInputCursor  ; $C638: 84 A0

ConsumeAttractControlRead:
    DEC AttractInputReadCountdown  ; $C63A: C6 A2
    PLA  ; $C63C: 68
    TAY  ; $C63D: A8
    LDA AttractInputButtons  ; $C63E: A5 A1
    RTS  ; $C640: 60

ReadLiveGameplayControls:
    LDA GoalState  ; $C641: A5 A8
    CMP #$02  ; $C643: C9 02
    BEQ ReturnNoGameplayButtons  ; $C645: F0 42
    LDA TwoPlayerMode  ; $C647: A5 E0
    BNE SelectActivePlayerController  ; $C649: D0 07
    LDA Controller1Buttons  ; $C64B: A5 1A
    BNE UseController1Buttons  ; $C64D: D0 0C
    JMP UseController2Buttons  ; $C64F: 4C 56 C6

SelectActivePlayerController:
    LDA ActivePlayer  ; $C652: A5 E1
    BEQ UseController1Buttons  ; $C654: F0 05

UseController2Buttons:
    LDA Controller2Buttons  ; $C656: A5 1B
    JMP FilterGameplayButtons  ; $C658: 4C 5D C6

UseController1Buttons:
    LDA Controller1Buttons  ; $C65B: A5 1A

FilterGameplayButtons:
    STA InputFilterScratch  ; $C65D: 85 EA
    AND #$40  ; $C65F: 29 40
    ASL A  ; $C661: 0A
    ORA InputFilterScratch  ; $C662: 05 EA
    PHA  ; $C664: 48
    TXA  ; $C665: 8A
    PHA  ; $C666: 48
    TYA  ; $C667: 98
    PHA  ; $C668: 48
    LDA a:$0720  ; $C669: AD 20 07
    AND #$0F  ; $C66C: 29 0F
    BNE ReturnGameplayButtons  ; $C66E: D0 0B
    LDX a:$0723  ; $C670: AE 23 07
    LDY a:$0720  ; $C673: AC 20 07
    JSR ReadPlayerBodyCell  ; $C676: 20 56 E0
    BEQ BlockUpAtAlignedCell  ; $C679: F0 06

ReturnGameplayButtons:
    PLA  ; $C67B: 68
    TAY  ; $C67C: A8
    PLA  ; $C67D: 68
    TAX  ; $C67E: AA
    PLA  ; $C67F: 68
    RTS  ; $C680: 60

BlockUpAtAlignedCell:
    PLA  ; $C681: 68
    TAY  ; $C682: A8
    PLA  ; $C683: 68
    TAX  ; $C684: AA
    PLA  ; $C685: 68
    AND #$F7  ; $C686: 29 F7
    RTS  ; $C688: 60

ReturnNoGameplayButtons:
    LDA #$00  ; $C689: A9 00
    RTS  ; $C68B: 60

AdvanceInputRandomSeed:
    LDA Controller1Buttons  ; $C68C: A5 1A
    ORA Controller2Buttons  ; $C68E: 05 1B
    BEQ IncrementInputRandomSeed  ; $C690: F0 07
    LDA InputRandomSeed  ; $C692: A5 23
    CLC  ; $C694: 18
    ADC #$03  ; $C695: 69 03
    STA InputRandomSeed  ; $C697: 85 23

IncrementInputRandomSeed:
    INC InputRandomSeed  ; $C699: E6 23
    RTS  ; $C69B: 60
