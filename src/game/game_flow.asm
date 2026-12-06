; Game/session initialization and round transitions; $C1AB-$C4C3
; Stack is intentionally reset at session and transition entry points
; Stages start at 1 (10 for attract); stage 50 wraps and enables the hard loop
; Spare lives start at two; negative counters mean the player has finished

InitializeNewSession:
    LDX #$FF
    TXS
    LDA #$10
    STA a:PPUCTRL
    LDA #$01
    STA PpuQueueWriteIndex
    LDA #$00
    STA a:PpuQueuePending
    JSR HideAllSprites
    JSR SilenceAllAudio
    LDA #$01
    STA CurrentStage
    JSR DecodeStageRecord
    LDX #$00

CopyInitialDesignStage:
    LDA a:StageCellBuffer,X
    STA a:DesignStageBuffer,X
    INX
    BNE CopyInitialDesignStage
    LDA #$00
    STA HighScoreLo
    STA HighScoreHi
    LDA #$00
    STA PlayerOneScoreLo
    STA PlayerOneScoreHi
    STA PlayerTwoScoreLo
    STA PlayerTwoScoreHi
    LDA #$03
    STA TitleVisitCycle
    LDA #$80
    STA TitleCursorY
    JMP ReturnToTitleMenu

ReturnToTitleMenu:
    LDX #$FF
    TXS
    LDA #$10
    STA a:PPUCTRL
    LDA #$00
    TAX

ClearLowWorkState:
    STA $00,X
    INX
    CPX #$2F
    BNE ClearLowWorkState
    INX

ClearMiddleWorkState:
    STA $00,X
    INX
    CPX #$B8
    BNE ClearMiddleWorkState
    INX
    INX
    INX
    INX
    INX
    INX

ClearSessionWorkState:
    STA $00,X
    INX
    CPX #$E8
    BNE ClearSessionWorkState
    LDA #$00
    TAX

ClearSessionRuntimePages:
    JSR ClearRuntimePagesAtX
    INX
    BNE ClearSessionRuntimePages
    LDA #$01
    STA PpuQueueWriteIndex
    LDA #$00
    STA a:PpuQueuePending
    JSR HideAllSprites
    LDA TitleVisitCycle
    CLC
    ADC #$01
    AND #$03
    STA TitleVisitCycle
    LDA #$00
    STA PlayerOneHardMode
    STA PlayerTwoHardMode
    JSR ShowTitleMenu
    LDA #$01
    LDX AttractMode
    BEQ SetSessionStartStage
    LDA #$0A

SetSessionStartStage:
    STA PlayerOneStage
    STA PlayerTwoStage
    STA CurrentStage
    LDA #InitialSpareLives
    STA PlayerOneSpareLives
    STA PlayerTwoSpareLives
    STA SpareLivesCounter
    LDA #$01
    STA RoundComplete
    LDA #$00
    STA PlayersFinishedMask
    STA $CE
    STA SkipEndingPresentation
    JMP SelectAvailablePlayer

GetCurrentBonusModeStep:
    LDX CurrentStage
    DEX
    LDA a:StageBonusSteps,X
    RTS

RenderHudValues:
    JSR RenderLivesTimerAndStage
    JSR RenderPlayerAndHighScores
    RTS

PublishHudValues:
    JSR RenderHudValues
    JSR PublishPpuQueue
    RTS

FinishCurrentRound:
    LDX #$FF
    TXS
    JSR PublishPpuQueue
    LDA #$01
    STA NmiFramePending
    STA RoundComplete

WaitRoundTransitionNmi:
    LDA NmiFramePending
    BNE WaitRoundTransitionNmi
    JSR AddRemainingTimerToScore
    LDA #$00
    STA BonusModeStep
    JSR RenderHudValues
    JSR PublishAndWaitNmi
    JSR GetCurrentBonusModeStep
    BNE DelayRoundClearPresentation
    JSR ShowCompletedGoalBanner
    JSR PublishPpuQueue
    LDA #$20
    JSR HideMetasprite
    LDA #$80
    JSR HideMetasprite
    JSR HideSingleRewardSprite
    LDY #$40
    LDA #$20
    JSR SetMetaspriteY
    LDA #$08
    JSR SetMetaspriteTiles
    LDA #$01
    JSR SetMetaspriteAttributes
    LDA #$44
    JSR SetMetaspriteX

DelayRoundClearPresentation:
    LDA #$0C
    JSR BusyDelayUnits

WaitRoundClearAudio:
    LDA Pulse1Active
    BNE WaitRoundClearAudio

AdvanceActivePlayerStage:
    JSR HideAllSprites
    LDA ActivePlayer
    BEQ AdvancePlayerOneStage
    LDX PlayerTwoStage
    CPX #StageCount
    BNE StorePlayerTwoNextStage
    JSR ShowEndingPresentation
    LDX #$00
    LDA #$01
    STA PlayerTwoHardMode

StorePlayerTwoNextStage:
    INX
    STX PlayerTwoStage
    STX CurrentStage
    LDA PlayerTwoSpareLives
    STA SpareLivesCounter
    JMP InitializeNextRound

AdvancePlayerOneStage:
    LDX PlayerOneStage
    CPX #StageCount
    BNE StorePlayerOneNextStage
    JSR ShowEndingPresentation
    LDX #$00
    LDA #$01
    STA PlayerOneHardMode

StorePlayerOneNextStage:
    INX
    STX PlayerOneStage
    STX CurrentStage
    LDA PlayerOneSpareLives
    STA SpareLivesCounter
    JMP InitializeNextRound

RestartAfterLostLife:
    LDA #$00
    STA RoundComplete

SelectAvailablePlayer:
    LDX #$FF
    TXS
    JSR HideAllSprites
    LDA TwoPlayerMode
    BEQ SelectSinglePlayer
    LDA ActivePlayer
    BEQ CheckPlayerOneAvailable
    LDA PlayerTwoSpareLives
    BMI SelectPlayerOne

SelectPlayerTwo:
    LDA PlayerTwoSpareLives
    STA SpareLivesCounter
    LDA PlayerTwoStage
    STA CurrentStage
    LDA #$01
    JMP ShowSelectedPlayer

CheckPlayerOneAvailable:
    LDA PlayerOneSpareLives
    BMI SelectPlayerTwo

SelectPlayerOne:
    LDA PlayerOneSpareLives
    STA SpareLivesCounter
    LDA PlayerOneStage
    STA CurrentStage
    LDA #$00

ShowSelectedPlayer:
    STA ActivePlayer
    JSR ShowPlayerTransition
    JMP InitializeNextRound

SelectSinglePlayer:
    LDA PlayerOneSpareLives
    STA SpareLivesCounter
    LDA PlayerOneStage
    STA CurrentStage

InitializeNextRound:
    LDX #$05
    LDA CurrentStage
    CMP #$07
    BCS SetRoundTimer
    TAX
    DEX

SetRoundTimer:
    LDA a:StageTimerUnits,X
    STA RoundTimerUnits
    LDA #$00
    STA RoundTimerPhase
    STA ScreenShakePhase
    JSR ShowBonusRoundIntro
    JSR ClearNametableTiles
    LDA #$01
    JSR BusyDelayUnits
    JSR GetCurrentBonusModeStep
    STA BonusModeStep
    JSR LoadCurrentStageCells
    JSR DrawStageAndHud
    LDA $0F
    BEQ InitializeRoundActors
    JSR ClearNametableTiles
    JSR HideAllSprites
    JSR BeginPpuDrawing
    LDA #<RoundErrorPackets
    STA $00
    LDA #>RoundErrorPackets
    STA $01
    JSR WritePpuPacketList
    JSR EndPpuDrawing
    LDA #$14
    JSR BusyDelayUnits
    JMP ReturnToTitleMenu

InitializeRoundActors:
    JSR ResetPlayerState
    JSR ResetEnemyStates
    JSR ResetSpringStates
    JSR ResetFruitState
    JSR ResetBonusHazards
    JSR ResetRoundGoal
    JSR ClearLandingContactSprite
    JSR ResetHelicopter
    JSR RemoveActiveTerrainMarkers
    LDA AttractMode
    BNE DelayBeforeRoundReveal
    LDA RoundComplete
    BEQ CheckPreviousBonusRound
    LDA BonusModeStep
    BNE RevealRoundPlayer
    BEQ PlayRoundStartFanfare

CheckPreviousBonusRound:
    LDA $CE
    BEQ DelayBeforeRoundReveal

PlayRoundStartFanfare:
    JSR PlayRoundStartTheme
    LDA #$08
    JSR BusyDelayUnits

DelayBeforeRoundReveal:
    LDA #$02
    JSR BusyDelayUnits

RevealRoundPlayer:
    LDA #$86
    JSR SetPlayerOamTiles
    LDA #$02
    JSR BusyDelayUnits
    LDA BonusModeStep
    STA $CE
    LDA #$01
    STA PlayerJumpButtonLatch
    LDA #$00
    STA RoundComplete
    STA TriangleResumeBlocked
    LDA AttractMode
    BNE EnterRoundMainLoop
    JSR InitGameplayAudio
    LDA BonusModeStep
    BNE StartBonusRoundMusic
    JSR PlayStageTriangleTheme
    JMP RunGameplayFrame

StartBonusRoundMusic:
    JSR PlayBonusTriangleTheme

EnterRoundMainLoop:
    JMP RunGameplayFrame
RoundErrorPackets:
    .incbin "../../assets/generated/round-error-packets.bin"

ShowBonusRoundIntro:
    JSR GetCurrentBonusModeStep
    BEQ BonusRoundIntroReturn
    JSR ClearNametableTiles
    JSR HideAllSprites
    JSR BeginPpuDrawing
    LDA #<(RoundTransitionPackets+26)
    STA $00
    LDA #>(RoundTransitionPackets+26)
    STA $01
    JSR WritePpuPacketList
    JSR EndPpuDrawing
    JSR InitInterleavedScoreAudio
    JSR PlayBonusIntroEffect
    LDA #$07
    JSR BusyDelayUnits

BonusRoundIntroReturn:
    RTS

ShowPlayerTransition:
    JSR ClearNametableTiles
    JSR HideAllSprites
    JSR BeginPpuDrawing
    LDA #<RoundTransitionPackets
    STA $00
    LDA #>RoundTransitionPackets
    STA $01
    LDA ActivePlayer
    BEQ WritePlayerTransition
    LDA #<(RoundTransitionPackets+13)
    STA $00
    LDA #>(RoundTransitionPackets+13)
    STA $01

WritePlayerTransition:
    JSR WritePpuPacketList
    JSR EndPpuDrawing
    LDA #$08
    JSR BusyDelayUnits
    RTS
RoundTransitionPackets:
    .incbin "../../assets/generated/round-transition-packets.bin"

; Manifest-backed stage-timers; original CPU $C48C-$C491
StageTimerUnits:
    .incbin "../../assets/generated/stage-timers.bin", $0000, $0006

; Manifest-backed stage-bonus-steps; original CPU $C492-$C4C3
StageBonusSteps:
    .incbin "../../assets/generated/stage-bonus-steps.bin", $0000, $0032
