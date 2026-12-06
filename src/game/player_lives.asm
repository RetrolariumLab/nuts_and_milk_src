; Player initialization, death state and player/life transitions; $DA7A-$DC51
; Player state $50-$57 is cleared at round start; updates run every other NMI
; Death state 1 sinks/counts down, 2 pauses then falls using native deltas
; Finished mask uses high nibble for P1 and low nibble for P2; $FF ends the session
; Bonus failure advances the round without decrementing the regular spare-life counter

ResetPlayerState:
    LDX #$50
    LDY #$08
    JSR ClearZeroPageRange
    LDA #$00
    STA PlayerHalfRatePhase
    STA PlayerLongFallTicks
    RTS
GameOverStrings:
    .incbin "../../assets/generated/game-over-strings.bin"

UpdatePlayer:
    LDA PlayerHalfRatePhase
    CLC
    ADC #$01
    AND #$01
    STA PlayerHalfRatePhase
    BEQ RunPlayerHalfRateUpdate
    RTS

RunPlayerHalfRateUpdate:
    LDA #$00
    STA PlayerHalfRatePhase
    LDA RoundComplete
    BEQ DispatchPlayerDeathState
    RTS

DispatchPlayerDeathState:
    LDA PlayerDeathState
    BNE UpdatePlayerDeath
    JMP UpdatePlayerMotion

UpdatePlayerDeath:
    CMP #$02
    BEQ UpdatePlayerHitFall
    DEC PlayerDeathCountdown
    BEQ FinishLostLife
    LDA PlayerDeathCountdown
    CMP #$19
    BNE SelectPlayerSinkingPose
    PHA
    JSR PlayLifeLostTheme
    PLA

SelectPlayerSinkingPose:
    LDX #$60
    CMP #$23
    BCC DrawPlayerSinkingPose
    LDX #$00
    CMP #$28
    BCC DrawPlayerSinkingPose
    LDX #$02
    CMP #$2D
    BCC DrawPlayerSinkingPose
    LDX #$06

DrawPlayerSinkingPose:
    TXA
    JSR SetPlayerOamTiles
    LDA #$00
    STA a:$0722
    STA a:$0726
    STA a:$072A
    STA a:$072E
    RTS

UpdatePlayerHitFall:
    LDA PlayerDeathCountdown
    BEQ AdvancePlayerDeathMotion
    DEC PlayerDeathCountdown
    JMP DrawPlayerDeathFall

AdvancePlayerDeathMotion:
    LDX PlayerVerticalMotionIndex
    CPX #$12
    BEQ MovePlayerDeathFall
    INC PlayerVerticalMotionIndex

MovePlayerDeathFall:
    LDA a:$0720
    JSR ApplyVerticalMotionDelta
    LDX a:$0723
    JSR SetPlayerOamPosition

DrawPlayerDeathFall:
    LDA #$6C
    JSR SetPlayerOamTiles
    LDA a:$0720
    CMP #$D8
    BCC PlayerDeathUpdateReturn
    LDA PlayerVerticalMotionIndex
    CMP #$0B
    BCC PlayerDeathUpdateReturn
    JMP BeginPlayerSinking

PlayerDeathUpdateReturn:
    RTS

FinishLostLife:
    LDA AttractMode
    BEQ CheckBonusFailure
    JMP ReturnToTitleMenu

CheckBonusFailure:
    LDA BonusModeStep
    BEQ DecrementRegularLife
    JSR HideAllSprites
    LDA #<(GameOverStrings+52)
    STA $00
    LDA #>(GameOverStrings+52)
    STA $01
    LDA #$2A
    STA $02
    LDA #$21
    STA $03
    JSR QueuePpuString
    JMP DelayAndRestartAfterDeath

DecrementRegularLife:
    LDA TwoPlayerMode
    BNE AlternatePlayerAfterDeath
    DEC PlayerOneSpareLives
    BPL EnterLostLifeDelay
    LDA #$FF
    STA PlayersFinishedMask

ShowGameOverStrings:
    JSR HideAllSprites
    LDA #<(GameOverStrings+39)
    STA $00
    LDA #>(GameOverStrings+39)
    STA $01
    LDA #$CA
    STA $02
    LDA #$21
    STA $03
    JSR QueuePpuString
    LDA #<GameOverStrings
    STA $00
    LDA #>GameOverStrings
    STA $01
    LDA #$EA
    STA $02
    LDA #$21
    STA $03
    JSR QueuePpuString
    LDA #<(GameOverStrings+39)
    STA $00
    LDA #>(GameOverStrings+39)
    STA $01
    LDA #$0A
    STA $02
    LDA #$22
    STA $03
    JSR QueuePpuString

EnterLostLifeDelay:
    JMP DelayAndRestartAfterDeath

AlternatePlayerAfterDeath:
    LDA ActivePlayer
    BNE FinishPlayerTwoLife
    LDA #$01
    STA ActivePlayer
    DEC PlayerOneSpareLives
    BPL EnterLostLifeDelay
    LDA PlayersFinishedMask
    ORA #$F0
    STA PlayersFinishedMask
    JSR QueueGameOverBlankRow
    LDA #<(GameOverStrings+13)
    STA $00
    LDA #>(GameOverStrings+13)
    STA $01
    JSR QueueFinishedPlayerName
    JMP ShowGameOverStrings

FinishPlayerTwoLife:
    LDA #$00
    STA ActivePlayer
    DEC PlayerTwoSpareLives
    BPL EnterLostLifeDelay
    LDA PlayersFinishedMask
    ORA #$0F
    STA PlayersFinishedMask
    JSR QueueGameOverBlankRow
    LDA #<(GameOverStrings+26)
    STA $00
    LDA #>(GameOverStrings+26)
    STA $01
    JSR QueueFinishedPlayerName
    JMP ShowGameOverStrings

QueueGameOverBlankRow:
    LDA #<(GameOverStrings+39)
    STA $00
    LDA #>(GameOverStrings+39)
    STA $01
    LDA #$8A
    STA $02
    LDA #$21
    STA $03
    JSR QueuePpuString
    RTS

QueueFinishedPlayerName:
    LDA #$AA
    STA $02
    LDA #$21
    STA $03
    JSR QueuePpuString
    JSR PublishAndWaitNmi
    RTS

DelayAndRestartAfterDeath:
    JSR PublishAndWaitNmi
    LDA #$00
    STA BonusModeStep
    JSR PublishHudValues
    LDA #$07
    JSR BusyDelayUnits
    LDA PlayersFinishedMask
    BEQ ChooseRestartOrNextBonusRound
    LDA #$14
    JSR BusyDelayUnits
    LDA PlayersFinishedMask
    CMP #$FF
    BNE ChooseRestartOrNextBonusRound
    JMP ReturnToTitleMenu

ChooseRestartOrNextBonusRound:
    JSR GetCurrentBonusModeStep
    BEQ RestartRegularRound
    JMP DelayRoundClearPresentation

RestartRegularRound:
    JMP RestartAfterLostLife
