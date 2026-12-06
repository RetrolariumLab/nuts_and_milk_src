; Frame dispatch, pause, skip and credit input paths; $C4C4-$C60B
; $0400 doubles as pause OAM backup; never treat it as permanent DESIGN data

RunGameplayFrame:
    LDX #$FF
    TXS
    LDA #$01
    STA NmiFramePending
    LDA AttractMode
    BNE ClearAttractInputLatches
    LDA Controller1Buttons
    AND #$10
    BNE DispatchGameplayActors
    LDA ActivePlayer
    BNE CheckPlayerTwoRelease
    LDA Controller1Buttons
    ORA Controller2Buttons
    AND #$C0
    BNE DispatchGameplayActors
    LDA #$00
    STA PlayerJumpButtonLatch
    JMP DispatchGameplayActors

CheckPlayerTwoRelease:
    LDA Controller2Buttons
    AND #$C0
    BNE DispatchGameplayActors
    LDA #$00
    STA PlayerJumpButtonLatch
    JMP DispatchGameplayActors

ClearAttractInputLatches:
    LDA #$00
    STA PlayerJumpButtonLatch
    STA InputLatch25

DispatchGameplayActors:
    JSR UpdatePlayer
    JSR UpdateAllEnemies
    JSR UpdateSpringStates
    JSR UpdateAllFruit
    JSR UpdateBonusHazards
    JSR UpdateHelicopter
    JSR UpdateNormalRoundGoal
    JSR UpdateBonusGoal
    JSR UpdateRoundTimer
    JSR UpdateTransientSpritePair
    JSR UpdateLandingContactSprite
    JSR PublishHudValues

WaitGameplayNmi:
    LDA NmiFramePending
    BNE WaitGameplayNmi
    LDX RoundComplete
    DEX
    CPX StageEnemyCount
    BNE ProcessFrameControls
    JMP FinishCurrentRound

ProcessFrameControls:
    JSR AdvanceInputRandomSeed
    JSR HandlePauseAndRoundSkip
    LDA AttractMode
    BEQ NextGameplayFrame
    LDA Controller1Buttons
    AND #$10
    BNE ExitAttractToTitle
    LDA Controller1Buttons
    AND #$20
    BEQ NextGameplayFrame

ExitAttractToTitle:
    JMP ReturnToTitleMenu

NextGameplayFrame:
    JMP RunGameplayFrame

HandlePauseAndRoundSkip:
    LDA AttractMode
    BNE PauseControlReturn
    LDA Pulse1Active
    ORA Pulse2Active
    BNE PauseControlReturn
    LDA Controller1Buttons
    AND #$10
    BNE BeginPause
    LDA Controller1Buttons
    AND #$20
    BNE WaitRoundSkipRelease

PauseControlReturn:
    RTS

WaitRoundSkipRelease:
    JSR SilenceAllAudio

PollRoundSkipChord:
    LDA Controller1Buttons
    AND #$10
    BNE EnterPlayerGameOver
    LDA Controller1Buttons
    AND #$20
    BNE PollRoundSkipChord
    LDA #$01
    STA SkipEndingPresentation
    JMP AdvanceActivePlayerStage

EnterPlayerGameOver:
    JMP FinishLostLife

BeginPause:
    LDA PlayerJumpButtonLatch
    BNE PauseControlReturn
    JSR InitInterleavedScoreAudio
    LDA #$07
    STA a:APUSTATUS
    JSR PlayPauseEffect
    LDX #$00

BackupPauseOam:
    LDA a:OamBuffer,X
    STA a:PauseOamBackup,X
    INX
    BNE BackupPauseOam
    LDX #$00

HidePauseOam:
    LDA #$F8
    STA a:OamBuffer,X
    INX
    BNE HidePauseOam

WaitPauseStartRelease:
    LDA Controller1Buttons
    AND #$10
    BNE WaitPauseStartRelease

WaitPauseStartPress:
    LDA Controller1Buttons
    AND #$10
    BEQ WaitPauseStartPress
    LDX #$00

RestorePauseOam:
    LDA a:PauseOamBackup,X
    STA a:OamBuffer,X
    INX
    BNE RestorePauseOam

WaitResumeStartRelease:
    LDA Controller1Buttons
    AND #$10
    BNE WaitResumeStartRelease
    LDA Controller1Buttons
    CMP #$E2
    BNE ResumeGameplayAudio
    LDA Controller2Buttons
    CMP #$41
    BEQ ShowHiddenProgramCredit

ResumeGameplayAudio:
    JSR PlayPauseEffect
    LDA #$05
    JSR BusyDelayUnits
    JSR InitGameplayAudio
    LDA RoundComplete
    BNE PauseReturn
    LDA PlayerDeathState
    BNE PauseReturn
    LDA #$01
    STA TriangleActive

PauseReturn:
    RTS

ShowHiddenProgramCredit:
    JSR SilenceAllAudio
    JSR HideAllSprites
    JSR ClearNametableTiles
    JSR BeginPpuDrawing
    LDA #$21
    STA a:PPUADDR
    LDX #$E0
    STX a:PPUADDR
    LDX #$00

WriteHiddenProgramCredit:
    LDA a:ProgramCredit,X
    JSR WritePpuDataAndReturn
    INX
    CPX #$20
    BNE WriteHiddenProgramCredit
    JSR EndPpuDrawing
    LDA #$14
    JSR BusyDelayUnits
    JMP AdvanceActivePlayerStage
