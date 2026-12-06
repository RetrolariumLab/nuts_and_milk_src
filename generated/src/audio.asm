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
    LDA #$00  ; $EFE3: A9 00
    STA Pulse1Active  ; $EFE5: 85 34
    RTS  ; $EFE7: 60

StopPulse2Stream:
    LDA #$00  ; $EFE8: A9 00
    STA Pulse2Active  ; $EFEA: 85 38
    RTS  ; $EFEC: 60

PlayLongFallEffect:
    PHA  ; $EFED: 48
    LDA AttractMode  ; $EFEE: A5 A7
    BNE LongFallEffectDone  ; $EFF0: D0 10
    LDA #<(SfxLongFall)  ; $EFF2: A9 DA
    STA Pulse2DataLo  ; $EFF4: 85 36
    LDA #>(SfxLongFall)  ; $EFF6: A9 F5
    STA Pulse2DataHi  ; $EFF8: 85 37
    LDA #$01  ; $EFFA: A9 01
    STA Pulse2Active  ; $EFFC: 85 38
    LDA #$02  ; $EFFE: A9 02
    STA Pulse2FrameCounter  ; $F000: 85 39

LongFallEffectDone:
    PLA  ; $F002: 68
    RTS  ; $F003: 60

PlayBonusIntroEffect:
    LDA #<(SfxBonusIntro)  ; $F004: A9 B9
    STA Pulse1DataLo  ; $F006: 85 32
    LDA #>(SfxBonusIntro)  ; $F008: A9 F5
    STA Pulse1DataHi  ; $F00A: 85 33
    LDA #<(SfxBonusIntro+1)  ; $F00C: A9 BA
    STA Pulse2DataLo  ; $F00E: 85 36
    LDA #>(SfxBonusIntro+1)  ; $F010: A9 F5
    STA Pulse2DataHi  ; $F012: 85 37

EnablePulseStreams:
    LDA #$01  ; $F014: A9 01
    STA Pulse1Active  ; $F016: 85 34
    STA Pulse2Active  ; $F018: 85 38
    RTS  ; $F01A: 60

PlayStageTriangleTheme:
    LDA CurrentStage  ; $F01B: A5 20
    AND #$01  ; $F01D: 29 01
    BNE SelectOddRoundTheme  ; $F01F: D0 0B
    LDA #<(ScoreStageEven)  ; $F021: A9 44
    STA TriangleDataLo  ; $F023: 85 3A
    LDA #>(ScoreStageEven)  ; $F025: A9 F5
    STA TriangleDataHi  ; $F027: 85 3B
    JMP EnableTriangleStream  ; $F029: 4C 34 F0

SelectOddRoundTheme:
    LDA #<(ScoreStageOdd)  ; $F02C: A9 03
    STA TriangleDataLo  ; $F02E: 85 3A
    LDA #>(ScoreStageOdd)  ; $F030: A9 F5
    STA TriangleDataHi  ; $F032: 85 3B

EnableTriangleStream:
    LDA #$01  ; $F034: A9 01
    STA TriangleActive  ; $F036: 85 3C
    RTS  ; $F038: 60

PlayBonusTriangleTheme:
    LDA #<(ScoreTitle+1)  ; $F039: A9 7B
    STA TriangleDataLo  ; $F03B: 85 3A
    LDA #>(ScoreTitle+1)  ; $F03D: A9 F3
    STA TriangleDataHi  ; $F03F: 85 3B
    LDA #$01  ; $F041: A9 01
    STA TriangleActive  ; $F043: 85 3C
    RTS  ; $F045: 60

PlayTitleOrEndingTheme:
    LDA #<(ScoreTitle)  ; $F046: A9 7A
    STA Pulse1DataLo  ; $F048: 85 32
    LDA #>(ScoreTitle)  ; $F04A: A9 F3
    STA Pulse1DataHi  ; $F04C: 85 33
    LDA #<(ScoreTitle+1)  ; $F04E: A9 7B
    STA Pulse2DataLo  ; $F050: 85 36
    LDA #>(ScoreTitle+1)  ; $F052: A9 F3
    STA Pulse2DataHi  ; $F054: 85 37
    LDA #<(ScoreTitle+2)  ; $F056: A9 7C
    STA TriangleDataLo  ; $F058: 85 3A
    LDA #>(ScoreTitle+2)  ; $F05A: A9 F3
    STA TriangleDataHi  ; $F05C: 85 3B

EnableAllScoreStreams:
    JSR EnablePulseStreams  ; $F05E: 20 14 F0
    STA TriangleActive  ; $F061: 85 3C
    RTS  ; $F063: 60

PlayExtraLifeTheme:
    LDA #<(ScoreExtraLife)  ; $F064: A9 DA
    STA Pulse1DataLo  ; $F066: 85 32
    LDA #>(ScoreExtraLife)  ; $F068: A9 F3
    STA Pulse1DataHi  ; $F06A: 85 33
    LDA #<(ScoreExtraLife+1)  ; $F06C: A9 DB
    STA Pulse2DataLo  ; $F06E: 85 36
    LDA #>(ScoreExtraLife+1)  ; $F070: A9 F3
    STA Pulse2DataHi  ; $F072: 85 37
    LDA #<(ScoreExtraLife+2)  ; $F074: A9 DC
    STA TriangleDataLo  ; $F076: 85 3A
    LDA #>(ScoreExtraLife+2)  ; $F078: A9 F3
    STA TriangleDataHi  ; $F07A: 85 3B
    JSR EnableAllScoreStreams  ; $F07C: 20 5E F0
    RTS  ; $F07F: 60

PlayTimerWarningEffect:
    LDA #<(SfxTimerWarning)  ; $F080: A9 B6
    STA Pulse1DataLo  ; $F082: 85 32
    LDA #>(SfxTimerWarning)  ; $F084: A9 F5
    STA Pulse1DataHi  ; $F086: 85 33
    LDA #$01  ; $F088: A9 01
    STA Pulse1Active  ; $F08A: 85 34
    RTS  ; $F08C: 60

PlayPauseEffect:
    LDA #<(SfxPause)  ; $F08D: A9 AA
    STA Pulse1DataLo  ; $F08F: 85 32
    LDA #>(SfxPause)  ; $F091: A9 F5
    STA Pulse1DataHi  ; $F093: 85 33
    LDA #$01  ; $F095: A9 01
    STA Pulse1Active  ; $F097: 85 34
    RTS  ; $F099: 60

PlayCollectRewardEffect:
    PHA  ; $F09A: 48
    LDA AttractMode  ; $F09B: A5 A7
    BNE CollectRewardEffectDone  ; $F09D: D0 10
    LDA #<(SfxCollectReward)  ; $F09F: A9 85
    STA Pulse1DataLo  ; $F0A1: 85 32
    LDA #>(SfxCollectReward)  ; $F0A3: A9 F5
    STA Pulse1DataHi  ; $F0A5: 85 33
    LDA #$01  ; $F0A7: A9 01
    STA Pulse1Active  ; $F0A9: 85 34
    LDA #$04  ; $F0AB: A9 04
    STA Pulse1FrameCounter  ; $F0AD: 85 35

CollectRewardEffectDone:
    PLA  ; $F0AF: 68
    RTS  ; $F0B0: 60

PlayRewardOrActorHitEffect:
    PHA  ; $F0B1: 48
    LDA AttractMode  ; $F0B2: A5 A7
    BNE ActorRewardEffectDone  ; $F0B4: D0 10
    LDA #<(SfxActorReward)  ; $F0B6: A9 8B
    STA Pulse1DataLo  ; $F0B8: 85 32
    LDA #>(SfxActorReward)  ; $F0BA: A9 F5
    STA Pulse1DataHi  ; $F0BC: 85 33
    LDA #$01  ; $F0BE: A9 01
    STA Pulse1Active  ; $F0C0: 85 34
    LDA #$04  ; $F0C2: A9 04
    STA Pulse1FrameCounter  ; $F0C4: 85 35

ActorRewardEffectDone:
    PLA  ; $F0C6: 68
    RTS  ; $F0C7: 60

PlayStunEnemyEffect:
    PHA  ; $F0C8: 48
    LDA AttractMode  ; $F0C9: A5 A7
    BNE StunEnemyEffectDone  ; $F0CB: D0 19
    LDA Pulse2Active  ; $F0CD: A5 38
    BNE StunEnemyEffectDone  ; $F0CF: D0 15
    LDA #<(SfxStunEnemy)  ; $F0D1: A9 94
    STA Pulse2DataLo  ; $F0D3: 85 36
    LDA #>(SfxStunEnemy)  ; $F0D5: A9 F5
    STA Pulse2DataHi  ; $F0D7: 85 37
    LDA #$01  ; $F0D9: A9 01
    STA Pulse2Active  ; $F0DB: 85 38
    LDA #$02  ; $F0DD: A9 02
    STA Pulse2FrameCounter  ; $F0DF: 85 39
    LDA #$AC  ; $F0E1: A9 AC
    STA a:PULSE2_SWEEP  ; $F0E3: 8D 05 40

StunEnemyEffectDone:
    PLA  ; $F0E6: 68
    RTS  ; $F0E7: 60

PlayHitDeathEffect:
    PHA  ; $F0E8: 48
    LDA AttractMode  ; $F0E9: A5 A7
    BNE HitDeathEffectDone  ; $F0EB: D0 1D
    LDA #$00  ; $F0ED: A9 00
    STA TriangleActive  ; $F0EF: 85 3C
    LDA #$01  ; $F0F1: A9 01
    STA TriangleResumeBlocked  ; $F0F3: 85 3F
    LDA #<(SfxHitDeath)  ; $F0F5: A9 99
    STA Pulse2DataLo  ; $F0F7: 85 36
    LDA #>(SfxHitDeath)  ; $F0F9: A9 F5
    STA Pulse2DataHi  ; $F0FB: 85 37
    LDA #$01  ; $F0FD: A9 01
    STA Pulse2Active  ; $F0FF: 85 38
    LDA #$02  ; $F101: A9 02
    STA Pulse2FrameCounter  ; $F103: 85 39
    LDA #$AC  ; $F105: A9 AC
    STA a:PULSE2_SWEEP  ; $F107: 8D 05 40

HitDeathEffectDone:
    PLA  ; $F10A: 68
    RTS  ; $F10B: 60

PlayJumpEffect:
    PHA  ; $F10C: 48
    LDA AttractMode  ; $F10D: A5 A7
    BNE JumpEffectDone  ; $F10F: D0 15
    LDA #<(SfxJump)  ; $F111: A9 91
    STA Pulse2DataLo  ; $F113: 85 36
    LDA #>(SfxJump)  ; $F115: A9 F5
    STA Pulse2DataHi  ; $F117: 85 37
    LDA #$01  ; $F119: A9 01
    STA Pulse2Active  ; $F11B: 85 38
    LDA #$02  ; $F11D: A9 02
    STA Pulse2FrameCounter  ; $F11F: 85 39
    LDA #$AC  ; $F121: A9 AC
    STA a:PULSE2_SWEEP  ; $F123: 8D 05 40

JumpEffectDone:
    PLA  ; $F126: 68
    RTS  ; $F127: 60

PlayLandingEffect:
    PHA  ; $F128: 48
    LDA AttractMode  ; $F129: A5 A7
    BNE LandingEffectDone  ; $F12B: D0 15
    LDA #<(SfxLanding)  ; $F12D: A9 97
    STA Pulse2DataLo  ; $F12F: 85 36
    LDA #>(SfxLanding)  ; $F131: A9 F5
    STA Pulse2DataHi  ; $F133: 85 37
    LDA #$01  ; $F135: A9 01
    STA Pulse2Active  ; $F137: 85 38
    LDA #$02  ; $F139: A9 02
    STA Pulse2FrameCounter  ; $F13B: 85 39
    LDA #$B3  ; $F13D: A9 B3
    STA a:PULSE2_SWEEP  ; $F13F: 8D 05 40

LandingEffectDone:
    PLA  ; $F142: 68
    RTS  ; $F143: 60

PlayRoundClearTheme:
    JSR InitInterleavedScoreAudio  ; $F144: 20 D4 F2
    LDA #<(ScoreRoundClear)  ; $F147: A9 3D
    STA Pulse1DataLo  ; $F149: 85 32
    LDA #>(ScoreRoundClear)  ; $F14B: A9 F4
    STA Pulse1DataHi  ; $F14D: 85 33
    LDA #<(ScoreRoundClear+1)  ; $F14F: A9 3E
    STA Pulse2DataLo  ; $F151: 85 36
    LDA #>(ScoreRoundClear+1)  ; $F153: A9 F4
    STA Pulse2DataHi  ; $F155: 85 37
    LDA #<(ScoreRoundClear+2)  ; $F157: A9 3F
    STA TriangleDataLo  ; $F159: 85 3A
    LDA #>(ScoreRoundClear+2)  ; $F15B: A9 F4
    STA TriangleDataHi  ; $F15D: 85 3B
    JSR EnableAllScoreStreams  ; $F15F: 20 5E F0
    RTS  ; $F162: 60

PlayRoundStartTheme:
    JSR InitInterleavedScoreAudio  ; $F163: 20 D4 F2
    LDA #<(ScoreRoundStart)  ; $F166: A9 9D
    STA Pulse1DataLo  ; $F168: 85 32
    LDA #>(ScoreRoundStart)  ; $F16A: A9 F4
    STA Pulse1DataHi  ; $F16C: 85 33
    LDA #<(ScoreRoundStart+1)  ; $F16E: A9 9E
    STA Pulse2DataLo  ; $F170: 85 36
    LDA #>(ScoreRoundStart+1)  ; $F172: A9 F4
    STA Pulse2DataHi  ; $F174: 85 37
    LDA #<(ScoreRoundStart+2)  ; $F176: A9 9F
    STA TriangleDataLo  ; $F178: 85 3A
    LDA #>(ScoreRoundStart+2)  ; $F17A: A9 F4
    STA TriangleDataHi  ; $F17C: 85 3B
    JSR EnableAllScoreStreams  ; $F17E: 20 5E F0
    RTS  ; $F181: 60

PlayLifeLostTheme:
    PHA  ; $F182: 48
    LDA AttractMode  ; $F183: A5 A7
    BNE LifeLostThemeDone  ; $F185: D0 1E
    JSR InitInterleavedScoreAudio  ; $F187: 20 D4 F2
    LDA #<(ScoreLifeLost)  ; $F18A: A9 D0
    STA Pulse1DataLo  ; $F18C: 85 32
    LDA #>(ScoreLifeLost)  ; $F18E: A9 F4
    STA Pulse1DataHi  ; $F190: 85 33
    LDA #<(ScoreLifeLost+1)  ; $F192: A9 D1
    STA Pulse2DataLo  ; $F194: 85 36
    LDA #>(ScoreLifeLost+1)  ; $F196: A9 F4
    STA Pulse2DataHi  ; $F198: 85 37
    LDA #<(ScoreLifeLost+2)  ; $F19A: A9 D2
    STA TriangleDataLo  ; $F19C: 85 3A
    LDA #>(ScoreLifeLost+2)  ; $F19E: A9 F4
    STA TriangleDataHi  ; $F1A0: 85 3B
    JSR EnableAllScoreStreams  ; $F1A2: 20 5E F0

LifeLostThemeDone:
    PLA  ; $F1A5: 68
    RTS  ; $F1A6: 60

UpdatePulse1Stream:
    LDA Pulse1Active  ; $F1A7: A5 34
    BNE Pulse1ChooseCadence  ; $F1A9: D0 01
    RTS  ; $F1AB: 60

Pulse1ChooseCadence:
    LDX #$05  ; $F1AC: A2 05
    LDA InterleavedScoreMode  ; $F1AE: A5 3E
    BEQ TickPulse1Step  ; $F1B0: F0 02
    LDX #$09  ; $F1B2: A2 09

TickPulse1Step:
    INC Pulse1FrameCounter  ; $F1B4: E6 35
    CPX Pulse1FrameCounter  ; $F1B6: E4 35
    BEQ ReadPulse1Note  ; $F1B8: F0 01
    RTS  ; $F1BA: 60

ReadPulse1Note:
    LDA #$00  ; $F1BB: A9 00
    STA Pulse1FrameCounter  ; $F1BD: 85 35
    LDY #$00  ; $F1BF: A0 00
    LDA (Pulse1DataLo),Y  ; $F1C1: B1 32
    BNE ApplyPulse1Note  ; $F1C3: D0 05
    LDA #$00  ; $F1C5: A9 00
    STA Pulse1Active  ; $F1C7: 85 34
    RTS  ; $F1C9: 60

ApplyPulse1Note:
    JSR DecodePackedNotePeriod  ; $F1CA: 20 29 F3
    BEQ AdvancePulse1Note  ; $F1CD: F0 0C
    LDA AudioWorkLo  ; $F1CF: A5 30
    STA a:PULSE1_TIMER_LO  ; $F1D1: 8D 02 40
    LDA AudioWorkHi  ; $F1D4: A5 31
    ORA #$20  ; $F1D6: 09 20
    STA a:PULSE1_TIMER_HI  ; $F1D8: 8D 03 40

AdvancePulse1Note:
    LDA InterleavedScoreMode  ; $F1DB: A5 3E
    BEQ Pulse1AdvancePointer  ; $F1DD: F0 0C
    INC Pulse1DataLo  ; $F1DF: E6 32
    BNE Pulse1SkipSecondLane  ; $F1E1: D0 02
    INC Pulse1DataHi  ; $F1E3: E6 33

Pulse1SkipSecondLane:
    INC Pulse1DataLo  ; $F1E5: E6 32
    BNE Pulse1AdvancePointer  ; $F1E7: D0 02
    INC Pulse1DataHi  ; $F1E9: E6 33

Pulse1AdvancePointer:
    INC Pulse1DataLo  ; $F1EB: E6 32
    BNE Pulse1UpdateDone  ; $F1ED: D0 02
    INC Pulse1DataHi  ; $F1EF: E6 33

Pulse1UpdateDone:
    RTS  ; $F1F1: 60

UpdatePulse2Stream:
    LDA Pulse2Active  ; $F1F2: A5 38
    BNE Pulse2ChooseCadence  ; $F1F4: D0 01
    RTS  ; $F1F6: 60

Pulse2ChooseCadence:
    LDX #$03  ; $F1F7: A2 03
    LDA InterleavedScoreMode  ; $F1F9: A5 3E
    BEQ TickPulse2Step  ; $F1FB: F0 02
    LDX #$09  ; $F1FD: A2 09

TickPulse2Step:
    INC Pulse2FrameCounter  ; $F1FF: E6 39
    CPX Pulse2FrameCounter  ; $F201: E4 39
    BEQ ReadPulse2Note  ; $F203: F0 01
    RTS  ; $F205: 60

ReadPulse2Note:
    LDA #$00  ; $F206: A9 00
    STA Pulse2FrameCounter  ; $F208: 85 39
    LDY #$00  ; $F20A: A0 00
    LDA (Pulse2DataLo),Y  ; $F20C: B1 36
    BNE ApplyPulse2Note  ; $F20E: D0 05
    LDA #$00  ; $F210: A9 00
    STA Pulse2Active  ; $F212: 85 38
    RTS  ; $F214: 60

ApplyPulse2Note:
    JSR DecodePackedNotePeriod  ; $F215: 20 29 F3
    BEQ AdvancePulse2Note  ; $F218: F0 0C
    LDA AudioWorkLo  ; $F21A: A5 30
    STA a:PULSE2_TIMER_LO  ; $F21C: 8D 06 40
    LDA AudioWorkHi  ; $F21F: A5 31
    ORA #$20  ; $F221: 09 20
    STA a:PULSE2_TIMER_HI  ; $F223: 8D 07 40

AdvancePulse2Note:
    LDA InterleavedScoreMode  ; $F226: A5 3E
    BEQ Pulse2AdvancePointer  ; $F228: F0 0C
    INC Pulse2DataLo  ; $F22A: E6 36
    BNE Pulse2SkipSecondLane  ; $F22C: D0 02
    INC Pulse2DataHi  ; $F22E: E6 37

Pulse2SkipSecondLane:
    INC Pulse2DataLo  ; $F230: E6 36
    BNE Pulse2AdvancePointer  ; $F232: D0 02
    INC Pulse2DataHi  ; $F234: E6 37

Pulse2AdvancePointer:
    INC Pulse2DataLo  ; $F236: E6 36
    BNE Pulse2UpdateDone  ; $F238: D0 02
    INC Pulse2DataHi  ; $F23A: E6 37

Pulse2UpdateDone:
    RTS  ; $F23C: 60

UpdateTriangleStream:
    LDA TriangleActive  ; $F23D: A5 3C
    BNE TickTriangleStep  ; $F23F: D0 01
    RTS  ; $F241: 60

TickTriangleStep:
    LDX #$09  ; $F242: A2 09
    INC TriangleFrameCounter  ; $F244: E6 3D
    CPX TriangleFrameCounter  ; $F246: E4 3D
    BEQ TriangleStepReady  ; $F248: F0 01
    RTS  ; $F24A: 60

TriangleStepReady:
    LDA #$00  ; $F24B: A9 00
    STA TriangleFrameCounter  ; $F24D: 85 3D

ReadTriangleNote:
    LDY #$00  ; $F24F: A0 00
    LDA (TriangleDataLo),Y  ; $F251: B1 3A
    BNE ApplyTriangleNote  ; $F253: D0 1A
    LDA BonusModeStep  ; $F255: A5 8F
    BNE RestartBonusTriangle  ; $F257: D0 06
    JSR PlayStageTriangleTheme  ; $F259: 20 1B F0
    JMP CheckTriangleRestartMode  ; $F25C: 4C 62 F2

RestartBonusTriangle:
    JSR PlayBonusTriangleTheme  ; $F25F: 20 39 F0

CheckTriangleRestartMode:
    LDA TriangleResumeBlocked  ; $F262: A5 3F
    BNE StopTriangleAtEnd  ; $F264: D0 04
    LDA InterleavedScoreMode  ; $F266: A5 3E
    BEQ ReadTriangleNote  ; $F268: F0 E5

StopTriangleAtEnd:
    LDA #$00  ; $F26A: A9 00
    STA TriangleActive  ; $F26C: 85 3C
    RTS  ; $F26E: 60

ApplyTriangleNote:
    JSR DecodePackedNotePeriod  ; $F26F: 20 29 F3
    BEQ AdvanceTriangleNote  ; $F272: F0 15
    LDA AudioWorkLo  ; $F274: A5 30
    STA a:TRIANGLE_TIMER_LO  ; $F276: 8D 0A 40
    LDA AudioWorkHi  ; $F279: A5 31
    ORA #$10  ; $F27B: 09 10
    STA a:TRIANGLE_TIMER_HI  ; $F27D: 8D 0B 40
    LDA PlayerDeathState  ; $F280: A5 57
    BNE AdvanceTriangleNote  ; $F282: D0 05
    LDA #$01  ; $F284: A9 01
    STA a:NOISE_LENGTH  ; $F286: 8D 0F 40

AdvanceTriangleNote:
    LDA BonusModeStep  ; $F289: A5 8F
    BNE TriangleSkipSecondLane  ; $F28B: D0 04
    LDA InterleavedScoreMode  ; $F28D: A5 3E
    BEQ TriangleAdvancePointer  ; $F28F: F0 0C

TriangleSkipSecondLane:
    INC TriangleDataLo  ; $F291: E6 3A
    BNE TriangleSkipThirdLane  ; $F293: D0 02
    INC TriangleDataHi  ; $F295: E6 3B

TriangleSkipThirdLane:
    INC TriangleDataLo  ; $F297: E6 3A
    BNE TriangleAdvancePointer  ; $F299: D0 02
    INC TriangleDataHi  ; $F29B: E6 3B

TriangleAdvancePointer:
    INC TriangleDataLo  ; $F29D: E6 3A
    BNE TriangleUpdateDone  ; $F29F: D0 02
    INC TriangleDataHi  ; $F2A1: E6 3B

TriangleUpdateDone:
    RTS  ; $F2A3: 60

UpdateDrowningNoise:
    LDA AttractMode  ; $F2A4: A5 A7
    BNE DrowningNoiseDone  ; $F2A6: D0 28
    LDX PlayerDeathState  ; $F2A8: A6 57
    DEX  ; $F2AA: CA
    BNE DrowningNoiseDone  ; $F2AB: D0 23
    LDA PlayerDeathCountdown  ; $F2AD: A5 55
    LDX #$02  ; $F2AF: A2 02
    CMP #$31  ; $F2B1: C9 31
    BEQ WriteDrowningNoise  ; $F2B3: F0 0B
    DEX  ; $F2B5: CA
    CMP #$2E  ; $F2B6: C9 2E
    BEQ WriteDrowningNoise  ; $F2B8: F0 06
    DEX  ; $F2BA: CA
    CMP #$2B  ; $F2BB: C9 2B
    BEQ WriteDrowningNoise  ; $F2BD: F0 01
    RTS  ; $F2BF: 60

WriteDrowningNoise:
    LDA #$0A  ; $F2C0: A9 0A
    STA a:NOISE_CTRL  ; $F2C2: 8D 0C 40
    LDA a:NoiseSplashPeriods,X  ; $F2C5: BD D1 F2
    STA a:NOISE_PERIOD  ; $F2C8: 8D 0E 40
    LDA #$40  ; $F2CB: A9 40
    STA a:NOISE_LENGTH  ; $F2CD: 8D 0F 40

DrowningNoiseDone:
    RTS  ; $F2D0: 60
NoiseSplashPeriods:
    .incbin "assets/noise-splash-periods.bin"

InitInterleavedScoreAudio:
    JSR ResetApuStreams  ; $F2D4: 20 E4 F2
    LDA #$01  ; $F2D7: A9 01
    STA InterleavedScoreMode  ; $F2D9: 85 3E
    RTS  ; $F2DB: 60

InitGameplayAudio:
    JSR ResetApuStreams  ; $F2DC: 20 E4 F2
    LDA #$00  ; $F2DF: A9 00
    STA InterleavedScoreMode  ; $F2E1: 85 3E
    RTS  ; $F2E3: 60

ResetApuStreams:
    LDA #$0F  ; $F2E4: A9 0F
    STA a:APUSTATUS  ; $F2E6: 8D 15 40
    LDA #$00  ; $F2E9: A9 00
    STA Pulse1FrameCounter  ; $F2EB: 85 35
    STA Pulse1Active  ; $F2ED: 85 34
    STA Pulse2FrameCounter  ; $F2EF: 85 39
    STA Pulse2Active  ; $F2F1: 85 38
    STA TriangleFrameCounter  ; $F2F3: 85 3D
    STA TriangleActive  ; $F2F5: 85 3C
    LDA #$CA  ; $F2F7: A9 CA
    STA a:PULSE1_CTRL  ; $F2F9: 8D 00 40
    LDA #$00  ; $F2FC: A9 00
    STA a:PULSE1_SWEEP  ; $F2FE: 8D 01 40
    LDA #$C4  ; $F301: A9 C4
    STA a:PULSE2_CTRL  ; $F303: 8D 04 40
    LDA #$00  ; $F306: A9 00
    STA a:PULSE2_SWEEP  ; $F308: 8D 05 40
    LDA #$20  ; $F30B: A9 20
    STA a:TRIANGLE_LINEAR  ; $F30D: 8D 08 40
    LDA #$00  ; $F310: A9 00
    STA a:NOISE_CTRL  ; $F312: 8D 0C 40
    LDA #$00  ; $F315: A9 00
    STA a:NOISE_PERIOD  ; $F317: 8D 0E 40
    RTS  ; $F31A: 60

SilenceAllAudio:
    LDA #$00  ; $F31B: A9 00
    STA a:APUSTATUS  ; $F31D: 8D 15 40
    LDA #$00  ; $F320: A9 00
    STA Pulse1Active  ; $F322: 85 34
    STA Pulse2Active  ; $F324: 85 38
    STA TriangleActive  ; $F326: 85 3C
    RTS  ; $F328: 60

DecodePackedNotePeriod:
    LDX #$00  ; $F329: A2 00
    STX AudioWorkLo  ; $F32B: 86 30
    STX AudioWorkHi  ; $F32D: 86 31
    CMP #$81  ; $F32F: C9 81
    BEQ ReturnNotePeriod  ; $F331: F0 2A
    PHA  ; $F333: 48
    AND #$0F  ; $F334: 29 0F
    ASL A  ; $F336: 0A
    CLC  ; $F337: 18
    ADC #<AudioBasePeriods  ; $F338: 69 62
    STA AudioWorkLo  ; $F33A: 85 30
    LDA #>AudioBasePeriods  ; $F33C: A9 F3
    ADC #$00  ; $F33E: 69 00
    STA AudioWorkHi  ; $F340: 85 31
    LDY #$00  ; $F342: A0 00
    LDA (AudioWorkLo),Y  ; $F344: B1 30
    TAX  ; $F346: AA
    INY  ; $F347: C8
    LDA (AudioWorkLo),Y  ; $F348: B1 30
    STA AudioWorkHi  ; $F34A: 85 31
    STX AudioWorkLo  ; $F34C: 86 30
    PLA  ; $F34E: 68
    LSR A  ; $F34F: 4A
    LSR A  ; $F350: 4A
    LSR A  ; $F351: 4A
    LSR A  ; $F352: 4A
    TAX  ; $F353: AA
    BEQ ReturnNotePeriod  ; $F354: F0 07

ShiftNotePeriodOctave:
    LSR AudioWorkHi  ; $F356: 46 31
    ROR AudioWorkLo  ; $F358: 66 30
    DEX  ; $F35A: CA
    BNE ShiftNotePeriodOctave  ; $F35B: D0 F9

ReturnNotePeriod:
    LDA AudioWorkLo  ; $F35D: A5 30
    ORA AudioWorkHi  ; $F35F: 05 31
    RTS  ; $F361: 60
AudioBasePeriods:
    .incbin "assets/audio-base-periods.bin"

; Manifest-backed music; original CPU $F37A-$F5E2
AudioScoreData:
    .incbin "assets/music.bin", $0000, $0269
; Unused all-$FF alignment region before the fixed stage owner
    .res $1D, $FF
