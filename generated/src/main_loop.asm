; Frame dispatch, pause, skip and credit input paths; $C4C4-$C60B
; $0400 doubles as pause OAM backup; never treat it as permanent DESIGN data

RunGameplayFrame:
    LDX #$FF  ; $C4C4: A2 FF
    TXS  ; $C4C6: 9A
    LDA #$01  ; $C4C7: A9 01
    STA NmiFramePending  ; $C4C9: 85 26
    LDA AttractMode  ; $C4CB: A5 A7
    BNE ClearAttractInputLatches  ; $C4CD: D0 26
    LDA Controller1Buttons  ; $C4CF: A5 1A
    AND #$10  ; $C4D1: 29 10
    BNE DispatchGameplayActors  ; $C4D3: D0 26
    LDA ActivePlayer  ; $C4D5: A5 E1
    BNE CheckPlayerTwoRelease  ; $C4D7: D0 0F
    LDA Controller1Buttons  ; $C4D9: A5 1A
    ORA Controller2Buttons  ; $C4DB: 05 1B
    AND #$C0  ; $C4DD: 29 C0
    BNE DispatchGameplayActors  ; $C4DF: D0 1A
    LDA #$00  ; $C4E1: A9 00
    STA PlayerJumpButtonLatch  ; $C4E3: 85 24
    JMP DispatchGameplayActors  ; $C4E5: 4C FB C4

CheckPlayerTwoRelease:
    LDA Controller2Buttons  ; $C4E8: A5 1B
    AND #$C0  ; $C4EA: 29 C0
    BNE DispatchGameplayActors  ; $C4EC: D0 0D
    LDA #$00  ; $C4EE: A9 00
    STA PlayerJumpButtonLatch  ; $C4F0: 85 24
    JMP DispatchGameplayActors  ; $C4F2: 4C FB C4

ClearAttractInputLatches:
    LDA #$00  ; $C4F5: A9 00
    STA PlayerJumpButtonLatch  ; $C4F7: 85 24
    STA InputLatch25  ; $C4F9: 85 25

DispatchGameplayActors:
    JSR UpdatePlayer  ; $C4FB: 20 C9 DA
    JSR UpdateAllEnemies  ; $C4FE: 20 5F D5
    JSR UpdateSpringStates  ; $C501: 20 F3 D1
    JSR UpdateAllFruit  ; $C504: 20 82 D0
    JSR UpdateBonusHazards  ; $C507: 20 EC CE
    JSR UpdateHelicopter  ; $C50A: 20 AE C9
    JSR UpdateNormalRoundGoal  ; $C50D: 20 B9 CB
    JSR UpdateBonusGoal  ; $C510: 20 94 CD
    JSR UpdateRoundTimer  ; $C513: 20 6A CB
    JSR UpdateTransientSpritePair  ; $C516: 20 08 D0
    JSR UpdateLandingContactSprite  ; $C519: 20 5E CB
    JSR PublishHudValues  ; $C51C: 20 70 C2

WaitGameplayNmi:
    LDA NmiFramePending  ; $C51F: A5 26
    BNE WaitGameplayNmi  ; $C521: D0 FC
    LDX RoundComplete  ; $C523: A6 E5
    DEX  ; $C525: CA
    CPX StageEnemyCount  ; $C526: E4 2B
    BNE ProcessFrameControls  ; $C528: D0 03
    JMP FinishCurrentRound  ; $C52A: 4C 77 C2

ProcessFrameControls:
    JSR AdvanceInputRandomSeed  ; $C52D: 20 8C C6
    JSR HandlePauseAndRoundSkip  ; $C530: 20 49 C5
    LDA AttractMode  ; $C533: A5 A7
    BEQ NextGameplayFrame  ; $C535: F0 0F
    LDA Controller1Buttons  ; $C537: A5 1A
    AND #$10  ; $C539: 29 10
    BNE ExitAttractToTitle  ; $C53B: D0 06
    LDA Controller1Buttons  ; $C53D: A5 1A
    AND #$20  ; $C53F: 29 20
    BEQ NextGameplayFrame  ; $C541: F0 03

ExitAttractToTitle:
    JMP ReturnToTitleMenu  ; $C543: 4C EF C1

NextGameplayFrame:
    JMP RunGameplayFrame  ; $C546: 4C C4 C4

HandlePauseAndRoundSkip:
    LDA AttractMode  ; $C549: A5 A7
    BNE PauseControlReturn  ; $C54B: D0 12
    LDA Pulse1Active  ; $C54D: A5 34
    ORA Pulse2Active  ; $C54F: 05 38
    BNE PauseControlReturn  ; $C551: D0 0C
    LDA Controller1Buttons  ; $C553: A5 1A
    AND #$10  ; $C555: 29 10
    BNE BeginPause  ; $C557: D0 20
    LDA Controller1Buttons  ; $C559: A5 1A
    AND #$20  ; $C55B: 29 20
    BNE WaitRoundSkipRelease  ; $C55D: D0 01

PauseControlReturn:
    RTS  ; $C55F: 60

WaitRoundSkipRelease:
    JSR SilenceAllAudio  ; $C560: 20 1B F3

PollRoundSkipChord:
    LDA Controller1Buttons  ; $C563: A5 1A
    AND #$10  ; $C565: 29 10
    BNE EnterPlayerGameOver  ; $C567: D0 0D
    LDA Controller1Buttons  ; $C569: A5 1A
    AND #$20  ; $C56B: 29 20
    BNE PollRoundSkipChord  ; $C56D: D0 F4
    LDA #$01  ; $C56F: A9 01
    STA SkipEndingPresentation  ; $C571: 85 CF
    JMP AdvanceActivePlayerStage  ; $C573: 4C CB C2

EnterPlayerGameOver:
    JMP FinishLostLife  ; $C576: 4C 52 DB

BeginPause:
    LDA PlayerJumpButtonLatch  ; $C579: A5 24
    BNE PauseControlReturn  ; $C57B: D0 E2
    JSR InitInterleavedScoreAudio  ; $C57D: 20 D4 F2
    LDA #$07  ; $C580: A9 07
    STA a:APUSTATUS  ; $C582: 8D 15 40
    JSR PlayPauseEffect  ; $C585: 20 8D F0
    LDX #$00  ; $C588: A2 00

BackupPauseOam:
    LDA a:OamBuffer,X  ; $C58A: BD 00 07
    STA a:PauseOamBackup,X  ; $C58D: 9D 00 04
    INX  ; $C590: E8
    BNE BackupPauseOam  ; $C591: D0 F7
    LDX #$00  ; $C593: A2 00

HidePauseOam:
    LDA #$F8  ; $C595: A9 F8
    STA a:OamBuffer,X  ; $C597: 9D 00 07
    INX  ; $C59A: E8
    BNE HidePauseOam  ; $C59B: D0 F8

WaitPauseStartRelease:
    LDA Controller1Buttons  ; $C59D: A5 1A
    AND #$10  ; $C59F: 29 10
    BNE WaitPauseStartRelease  ; $C5A1: D0 FA

WaitPauseStartPress:
    LDA Controller1Buttons  ; $C5A3: A5 1A
    AND #$10  ; $C5A5: 29 10
    BEQ WaitPauseStartPress  ; $C5A7: F0 FA
    LDX #$00  ; $C5A9: A2 00

RestorePauseOam:
    LDA a:PauseOamBackup,X  ; $C5AB: BD 00 04
    STA a:OamBuffer,X  ; $C5AE: 9D 00 07
    INX  ; $C5B1: E8
    BNE RestorePauseOam  ; $C5B2: D0 F7

WaitResumeStartRelease:
    LDA Controller1Buttons  ; $C5B4: A5 1A
    AND #$10  ; $C5B6: 29 10
    BNE WaitResumeStartRelease  ; $C5B8: D0 FA
    LDA Controller1Buttons  ; $C5BA: A5 1A
    CMP #$E2  ; $C5BC: C9 E2
    BNE ResumeGameplayAudio  ; $C5BE: D0 06
    LDA Controller2Buttons  ; $C5C0: A5 1B
    CMP #$41  ; $C5C2: C9 41
    BEQ ShowHiddenProgramCredit  ; $C5C4: F0 18

ResumeGameplayAudio:
    JSR PlayPauseEffect  ; $C5C6: 20 8D F0
    LDA #$05  ; $C5C9: A9 05
    JSR BusyDelayUnits  ; $C5CB: 20 0C C6
    JSR InitGameplayAudio  ; $C5CE: 20 DC F2
    LDA RoundComplete  ; $C5D1: A5 E5
    BNE PauseReturn  ; $C5D3: D0 08
    LDA PlayerDeathState  ; $C5D5: A5 57
    BNE PauseReturn  ; $C5D7: D0 04
    LDA #$01  ; $C5D9: A9 01
    STA TriangleActive  ; $C5DB: 85 3C

PauseReturn:
    RTS  ; $C5DD: 60

ShowHiddenProgramCredit:
    JSR SilenceAllAudio  ; $C5DE: 20 1B F3
    JSR HideAllSprites  ; $C5E1: 20 AA EF
    JSR ClearNametableTiles  ; $C5E4: 20 4D EF
    JSR BeginPpuDrawing  ; $C5E7: 20 6C EF
    LDA #$21  ; $C5EA: A9 21
    STA a:PPUADDR  ; $C5EC: 8D 06 20
    LDX #$E0  ; $C5EF: A2 E0
    STX a:PPUADDR  ; $C5F1: 8E 06 20
    LDX #$00  ; $C5F4: A2 00

WriteHiddenProgramCredit:
    LDA a:ProgramCredit,X  ; $C5F6: BD 03 C0
    JSR WritePpuDataAndReturn  ; $C5F9: 20 26 C0
    INX  ; $C5FC: E8
    CPX #$20  ; $C5FD: E0 20
    BNE WriteHiddenProgramCredit  ; $C5FF: D0 F5
    JSR EndPpuDrawing  ; $C601: 20 76 EF
    LDA #$14  ; $C604: A9 14
    JSR BusyDelayUnits  ; $C606: 20 0C C6
    JMP AdvanceActivePlayerStage  ; $C609: 4C CB C2
