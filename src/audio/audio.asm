; Native audio requests and NMI-driven APU streams; $EFE3-$F5FF
; Stream pointers/counters are shared with mainline waits, not a separate sound CPU
; $81 holds the previous note; zero terminates a stream
; Bonus triangle follows ScoreTitle+1 with stride 3 when BonusModeStep is nonzero
; Other gameplay triangle streams use stride 1; full scores use stride 3

ScoreTitle = AudioScoreData+$0000
ScoreExtraLife = AudioScoreData+$0060
ScoreRoundClear = AudioScoreData+$00C3
ScoreRoundStart = AudioScoreData+$0123
ScoreLifeLost = AudioScoreData+$0156
ScoreStageOdd = AudioScoreData+$0189
ScoreStageEven = AudioScoreData+$01CA
SfxCollectReward = AudioScoreData+$020B
SfxActorReward = AudioScoreData+$0211
SfxJump = AudioScoreData+$0217
SfxStunEnemy = AudioScoreData+$021A
SfxLanding = AudioScoreData+$021D
SfxHitDeath = AudioScoreData+$021F
SfxPause = AudioScoreData+$0230
SfxTimerWarning = AudioScoreData+$023C
SfxBonusIntro = AudioScoreData+$023F
SfxLongFall = AudioScoreData+$0260

; Counterpart of the pulse-2 stop below; no static caller has been identified
StopPulse1StreamUnused:
    LDA #$00
    STA Pulse1Active
    RTS

StopPulse2Stream:
    LDA #$00
    STA Pulse2Active
    RTS

PlayLongFallEffect:
    PHA
    LDA AttractMode
    BNE LongFallEffectDone
    LDA #<(SfxLongFall)
    STA Pulse2DataLo
    LDA #>(SfxLongFall)
    STA Pulse2DataHi
    LDA #$01
    STA Pulse2Active
    LDA #$02
    STA Pulse2FrameCounter

LongFallEffectDone:
    PLA
    RTS

PlayBonusIntroEffect:
    LDA #<(SfxBonusIntro)
    STA Pulse1DataLo
    LDA #>(SfxBonusIntro)
    STA Pulse1DataHi
    LDA #<(SfxBonusIntro+1)
    STA Pulse2DataLo
    LDA #>(SfxBonusIntro+1)
    STA Pulse2DataHi

EnablePulseStreams:
    LDA #$01
    STA Pulse1Active
    STA Pulse2Active
    RTS

PlayStageTriangleTheme:
    LDA CurrentStage
    AND #$01
    BNE SelectOddRoundTheme
    LDA #<(ScoreStageEven)
    STA TriangleDataLo
    LDA #>(ScoreStageEven)
    STA TriangleDataHi
    JMP EnableTriangleStream

SelectOddRoundTheme:
    LDA #<(ScoreStageOdd)
    STA TriangleDataLo
    LDA #>(ScoreStageOdd)
    STA TriangleDataHi

EnableTriangleStream:
    LDA #$01
    STA TriangleActive
    RTS

PlayBonusTriangleTheme:
    LDA #<(ScoreTitle+1)
    STA TriangleDataLo
    LDA #>(ScoreTitle+1)
    STA TriangleDataHi
    LDA #$01
    STA TriangleActive
    RTS

PlayTitleOrEndingTheme:
    LDA #<(ScoreTitle)
    STA Pulse1DataLo
    LDA #>(ScoreTitle)
    STA Pulse1DataHi
    LDA #<(ScoreTitle+1)
    STA Pulse2DataLo
    LDA #>(ScoreTitle+1)
    STA Pulse2DataHi
    LDA #<(ScoreTitle+2)
    STA TriangleDataLo
    LDA #>(ScoreTitle+2)
    STA TriangleDataHi

EnableAllScoreStreams:
    JSR EnablePulseStreams
    STA TriangleActive
    RTS

PlayExtraLifeTheme:
    LDA #<(ScoreExtraLife)
    STA Pulse1DataLo
    LDA #>(ScoreExtraLife)
    STA Pulse1DataHi
    LDA #<(ScoreExtraLife+1)
    STA Pulse2DataLo
    LDA #>(ScoreExtraLife+1)
    STA Pulse2DataHi
    LDA #<(ScoreExtraLife+2)
    STA TriangleDataLo
    LDA #>(ScoreExtraLife+2)
    STA TriangleDataHi
    JSR EnableAllScoreStreams
    RTS

PlayTimerWarningEffect:
    LDA #<(SfxTimerWarning)
    STA Pulse1DataLo
    LDA #>(SfxTimerWarning)
    STA Pulse1DataHi
    LDA #$01
    STA Pulse1Active
    RTS

PlayPauseEffect:
    LDA #<(SfxPause)
    STA Pulse1DataLo
    LDA #>(SfxPause)
    STA Pulse1DataHi
    LDA #$01
    STA Pulse1Active
    RTS

PlayCollectRewardEffect:
    PHA
    LDA AttractMode
    BNE CollectRewardEffectDone
    LDA #<(SfxCollectReward)
    STA Pulse1DataLo
    LDA #>(SfxCollectReward)
    STA Pulse1DataHi
    LDA #$01
    STA Pulse1Active
    LDA #$04
    STA Pulse1FrameCounter

CollectRewardEffectDone:
    PLA
    RTS

PlayRewardOrActorHitEffect:
    PHA
    LDA AttractMode
    BNE ActorRewardEffectDone
    LDA #<(SfxActorReward)
    STA Pulse1DataLo
    LDA #>(SfxActorReward)
    STA Pulse1DataHi
    LDA #$01
    STA Pulse1Active
    LDA #$04
    STA Pulse1FrameCounter

ActorRewardEffectDone:
    PLA
    RTS

PlayStunEnemyEffect:
    PHA
    LDA AttractMode
    BNE StunEnemyEffectDone
    LDA Pulse2Active
    BNE StunEnemyEffectDone
    LDA #<(SfxStunEnemy)
    STA Pulse2DataLo
    LDA #>(SfxStunEnemy)
    STA Pulse2DataHi
    LDA #$01
    STA Pulse2Active
    LDA #$02
    STA Pulse2FrameCounter
    LDA #$AC
    STA a:PULSE2_SWEEP

StunEnemyEffectDone:
    PLA
    RTS

PlayHitDeathEffect:
    PHA
    LDA AttractMode
    BNE HitDeathEffectDone
    LDA #$00
    STA TriangleActive
    LDA #$01
    STA TriangleResumeBlocked
    LDA #<(SfxHitDeath)
    STA Pulse2DataLo
    LDA #>(SfxHitDeath)
    STA Pulse2DataHi
    LDA #$01
    STA Pulse2Active
    LDA #$02
    STA Pulse2FrameCounter
    LDA #$AC
    STA a:PULSE2_SWEEP

HitDeathEffectDone:
    PLA
    RTS

PlayJumpEffect:
    PHA
    LDA AttractMode
    BNE JumpEffectDone
    LDA #<(SfxJump)
    STA Pulse2DataLo
    LDA #>(SfxJump)
    STA Pulse2DataHi
    LDA #$01
    STA Pulse2Active
    LDA #$02
    STA Pulse2FrameCounter
    LDA #$AC
    STA a:PULSE2_SWEEP

JumpEffectDone:
    PLA
    RTS

PlayLandingEffect:
    PHA
    LDA AttractMode
    BNE LandingEffectDone
    LDA #<(SfxLanding)
    STA Pulse2DataLo
    LDA #>(SfxLanding)
    STA Pulse2DataHi
    LDA #$01
    STA Pulse2Active
    LDA #$02
    STA Pulse2FrameCounter
    LDA #$B3
    STA a:PULSE2_SWEEP

LandingEffectDone:
    PLA
    RTS

PlayRoundClearTheme:
    JSR InitInterleavedScoreAudio
    LDA #<(ScoreRoundClear)
    STA Pulse1DataLo
    LDA #>(ScoreRoundClear)
    STA Pulse1DataHi
    LDA #<(ScoreRoundClear+1)
    STA Pulse2DataLo
    LDA #>(ScoreRoundClear+1)
    STA Pulse2DataHi
    LDA #<(ScoreRoundClear+2)
    STA TriangleDataLo
    LDA #>(ScoreRoundClear+2)
    STA TriangleDataHi
    JSR EnableAllScoreStreams
    RTS

PlayRoundStartTheme:
    JSR InitInterleavedScoreAudio
    LDA #<(ScoreRoundStart)
    STA Pulse1DataLo
    LDA #>(ScoreRoundStart)
    STA Pulse1DataHi
    LDA #<(ScoreRoundStart+1)
    STA Pulse2DataLo
    LDA #>(ScoreRoundStart+1)
    STA Pulse2DataHi
    LDA #<(ScoreRoundStart+2)
    STA TriangleDataLo
    LDA #>(ScoreRoundStart+2)
    STA TriangleDataHi
    JSR EnableAllScoreStreams
    RTS

PlayLifeLostTheme:
    PHA
    LDA AttractMode
    BNE LifeLostThemeDone
    JSR InitInterleavedScoreAudio
    LDA #<(ScoreLifeLost)
    STA Pulse1DataLo
    LDA #>(ScoreLifeLost)
    STA Pulse1DataHi
    LDA #<(ScoreLifeLost+1)
    STA Pulse2DataLo
    LDA #>(ScoreLifeLost+1)
    STA Pulse2DataHi
    LDA #<(ScoreLifeLost+2)
    STA TriangleDataLo
    LDA #>(ScoreLifeLost+2)
    STA TriangleDataHi
    JSR EnableAllScoreStreams

LifeLostThemeDone:
    PLA
    RTS

UpdatePulse1Stream:
    LDA Pulse1Active
    BNE Pulse1ChooseCadence
    RTS

Pulse1ChooseCadence:
    LDX #$05
    LDA InterleavedScoreMode
    BEQ TickPulse1Step
    LDX #$09

TickPulse1Step:
    INC Pulse1FrameCounter
    CPX Pulse1FrameCounter
    BEQ ReadPulse1Note
    RTS

ReadPulse1Note:
    LDA #$00
    STA Pulse1FrameCounter
    LDY #$00
    LDA (Pulse1DataLo),Y
    BNE ApplyPulse1Note
    LDA #$00
    STA Pulse1Active
    RTS

ApplyPulse1Note:
    JSR DecodePackedNotePeriod
    BEQ AdvancePulse1Note
    LDA AudioWorkLo
    STA a:PULSE1_TIMER_LO
    LDA AudioWorkHi
    ORA #$20
    STA a:PULSE1_TIMER_HI

AdvancePulse1Note:
    LDA InterleavedScoreMode
    BEQ Pulse1AdvancePointer
    INC Pulse1DataLo
    BNE Pulse1SkipSecondLane
    INC Pulse1DataHi

Pulse1SkipSecondLane:
    INC Pulse1DataLo
    BNE Pulse1AdvancePointer
    INC Pulse1DataHi

Pulse1AdvancePointer:
    INC Pulse1DataLo
    BNE Pulse1UpdateDone
    INC Pulse1DataHi

Pulse1UpdateDone:
    RTS

UpdatePulse2Stream:
    LDA Pulse2Active
    BNE Pulse2ChooseCadence
    RTS

Pulse2ChooseCadence:
    LDX #$03
    LDA InterleavedScoreMode
    BEQ TickPulse2Step
    LDX #$09

TickPulse2Step:
    INC Pulse2FrameCounter
    CPX Pulse2FrameCounter
    BEQ ReadPulse2Note
    RTS

ReadPulse2Note:
    LDA #$00
    STA Pulse2FrameCounter
    LDY #$00
    LDA (Pulse2DataLo),Y
    BNE ApplyPulse2Note
    LDA #$00
    STA Pulse2Active
    RTS

ApplyPulse2Note:
    JSR DecodePackedNotePeriod
    BEQ AdvancePulse2Note
    LDA AudioWorkLo
    STA a:PULSE2_TIMER_LO
    LDA AudioWorkHi
    ORA #$20
    STA a:PULSE2_TIMER_HI

AdvancePulse2Note:
    LDA InterleavedScoreMode
    BEQ Pulse2AdvancePointer
    INC Pulse2DataLo
    BNE Pulse2SkipSecondLane
    INC Pulse2DataHi

Pulse2SkipSecondLane:
    INC Pulse2DataLo
    BNE Pulse2AdvancePointer
    INC Pulse2DataHi

Pulse2AdvancePointer:
    INC Pulse2DataLo
    BNE Pulse2UpdateDone
    INC Pulse2DataHi

Pulse2UpdateDone:
    RTS

UpdateTriangleStream:
    LDA TriangleActive
    BNE TickTriangleStep
    RTS

TickTriangleStep:
    LDX #$09
    INC TriangleFrameCounter
    CPX TriangleFrameCounter
    BEQ TriangleStepReady
    RTS

TriangleStepReady:
    LDA #$00
    STA TriangleFrameCounter

ReadTriangleNote:
    LDY #$00
    LDA (TriangleDataLo),Y
    BNE ApplyTriangleNote
    LDA BonusModeStep
    BNE RestartBonusTriangle
    JSR PlayStageTriangleTheme
    JMP CheckTriangleRestartMode

RestartBonusTriangle:
    JSR PlayBonusTriangleTheme

CheckTriangleRestartMode:
    LDA TriangleResumeBlocked
    BNE StopTriangleAtEnd
    LDA InterleavedScoreMode
    BEQ ReadTriangleNote

StopTriangleAtEnd:
    LDA #$00
    STA TriangleActive
    RTS

ApplyTriangleNote:
    JSR DecodePackedNotePeriod
    BEQ AdvanceTriangleNote
    LDA AudioWorkLo
    STA a:TRIANGLE_TIMER_LO
    LDA AudioWorkHi
    ORA #$10
    STA a:TRIANGLE_TIMER_HI
    LDA PlayerDeathState
    BNE AdvanceTriangleNote
    LDA #$01
    STA a:NOISE_LENGTH

AdvanceTriangleNote:
    LDA BonusModeStep
    BNE TriangleSkipSecondLane
    LDA InterleavedScoreMode
    BEQ TriangleAdvancePointer

TriangleSkipSecondLane:
    INC TriangleDataLo
    BNE TriangleSkipThirdLane
    INC TriangleDataHi

TriangleSkipThirdLane:
    INC TriangleDataLo
    BNE TriangleAdvancePointer
    INC TriangleDataHi

TriangleAdvancePointer:
    INC TriangleDataLo
    BNE TriangleUpdateDone
    INC TriangleDataHi

TriangleUpdateDone:
    RTS

UpdateDrowningNoise:
    LDA AttractMode
    BNE DrowningNoiseDone
    LDX PlayerDeathState
    DEX
    BNE DrowningNoiseDone
    LDA PlayerDeathCountdown
    LDX #$02
    CMP #$31
    BEQ WriteDrowningNoise
    DEX
    CMP #$2E
    BEQ WriteDrowningNoise
    DEX
    CMP #$2B
    BEQ WriteDrowningNoise
    RTS

WriteDrowningNoise:
    LDA #$0A
    STA a:NOISE_CTRL
    LDA a:NoiseSplashPeriods,X
    STA a:NOISE_PERIOD
    LDA #$40
    STA a:NOISE_LENGTH

DrowningNoiseDone:
    RTS
NoiseSplashPeriods:
    .incbin "../../assets/generated/noise-splash-periods.bin"

InitInterleavedScoreAudio:
    JSR ResetApuStreams
    LDA #$01
    STA InterleavedScoreMode
    RTS

InitGameplayAudio:
    JSR ResetApuStreams
    LDA #$00
    STA InterleavedScoreMode
    RTS

ResetApuStreams:
    LDA #$0F
    STA a:APUSTATUS
    LDA #$00
    STA Pulse1FrameCounter
    STA Pulse1Active
    STA Pulse2FrameCounter
    STA Pulse2Active
    STA TriangleFrameCounter
    STA TriangleActive
    LDA #$CA
    STA a:PULSE1_CTRL
    LDA #$00
    STA a:PULSE1_SWEEP
    LDA #$C4
    STA a:PULSE2_CTRL
    LDA #$00
    STA a:PULSE2_SWEEP
    LDA #$20
    STA a:TRIANGLE_LINEAR
    LDA #$00
    STA a:NOISE_CTRL
    LDA #$00
    STA a:NOISE_PERIOD
    RTS

SilenceAllAudio:
    LDA #$00
    STA a:APUSTATUS
    LDA #$00
    STA Pulse1Active
    STA Pulse2Active
    STA TriangleActive
    RTS

DecodePackedNotePeriod:
    LDX #$00
    STX AudioWorkLo
    STX AudioWorkHi
    CMP #$81
    BEQ ReturnNotePeriod
    PHA
    AND #$0F
    ASL A
    CLC
    ADC #<AudioBasePeriods
    STA AudioWorkLo
    LDA #>AudioBasePeriods
    ADC #$00
    STA AudioWorkHi
    LDY #$00
    LDA (AudioWorkLo),Y
    TAX
    INY
    LDA (AudioWorkLo),Y
    STA AudioWorkHi
    STX AudioWorkLo
    PLA
    LSR A
    LSR A
    LSR A
    LSR A
    TAX
    BEQ ReturnNotePeriod

ShiftNotePeriodOctave:
    LSR AudioWorkHi
    ROR AudioWorkLo
    DEX
    BNE ShiftNotePeriodOctave

ReturnNotePeriod:
    LDA AudioWorkLo
    ORA AudioWorkHi
    RTS
AudioBasePeriods:
    .incbin "../../assets/generated/audio-base-periods.bin"

; Manifest-backed music; original CPU $F37A-$F5E2
AudioScoreData:
    .incbin "../../assets/generated/music.bin", $0000, $0269
; Unused all-$FF alignment region before the fixed stage owner
    .res $1D, $FF
