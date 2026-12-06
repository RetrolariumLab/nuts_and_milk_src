; Game/session initialization and round transitions; $C1AB-$C4C3
; Stack is intentionally reset at session and transition entry points
; Stages start at 1 (10 for attract); stage 50 wraps and enables the hard loop
; Spare lives start at two; negative counters mean the player has finished

InitializeNewSession:
    LDX #$FF  ; $C1AB: A2 FF
    TXS  ; $C1AD: 9A
    LDA #$10  ; $C1AE: A9 10
    STA a:PPUCTRL  ; $C1B0: 8D 00 20
    LDA #$01  ; $C1B3: A9 01
    STA PpuQueueWriteIndex  ; $C1B5: 85 27
    LDA #$00  ; $C1B7: A9 00
    STA a:PpuQueuePending  ; $C1B9: 8D 00 02
    JSR HideAllSprites  ; $C1BC: 20 AA EF
    JSR SilenceAllAudio  ; $C1BF: 20 1B F3
    LDA #$01  ; $C1C2: A9 01
    STA CurrentStage  ; $C1C4: 85 20
    JSR DecodeStageRecord  ; $C1C6: 20 84 E9
    LDX #$00  ; $C1C9: A2 00

CopyInitialDesignStage:
    LDA a:StageCellBuffer,X  ; $C1CB: BD 00 06
    STA a:DesignStageBuffer,X  ; $C1CE: 9D 00 05
    INX  ; $C1D1: E8
    BNE CopyInitialDesignStage  ; $C1D2: D0 F7
    LDA #$00  ; $C1D4: A9 00
    STA HighScoreLo  ; $C1D6: 85 BA
    STA HighScoreHi  ; $C1D8: 85 BB
    LDA #$00  ; $C1DA: A9 00
    STA PlayerOneScoreLo  ; $C1DC: 85 B8
    STA PlayerOneScoreHi  ; $C1DE: 85 B9
    STA PlayerTwoScoreLo  ; $C1E0: 85 BC
    STA PlayerTwoScoreHi  ; $C1E2: 85 BD
    LDA #$03  ; $C1E4: A9 03
    STA TitleVisitCycle  ; $C1E6: 85 EB
    LDA #$80  ; $C1E8: A9 80
    STA TitleCursorY  ; $C1EA: 85 2F
    JMP ReturnToTitleMenu  ; $C1EC: 4C EF C1

ReturnToTitleMenu:
    LDX #$FF  ; $C1EF: A2 FF
    TXS  ; $C1F1: 9A
    LDA #$10  ; $C1F2: A9 10
    STA a:PPUCTRL  ; $C1F4: 8D 00 20
    LDA #$00  ; $C1F7: A9 00
    TAX  ; $C1F9: AA

ClearLowWorkState:
    STA $00,X  ; $C1FA: 95 00
    INX  ; $C1FC: E8
    CPX #$2F  ; $C1FD: E0 2F
    BNE ClearLowWorkState  ; $C1FF: D0 F9
    INX  ; $C201: E8

ClearMiddleWorkState:
    STA $00,X  ; $C202: 95 00
    INX  ; $C204: E8
    CPX #$B8  ; $C205: E0 B8
    BNE ClearMiddleWorkState  ; $C207: D0 F9
    INX  ; $C209: E8
    INX  ; $C20A: E8
    INX  ; $C20B: E8
    INX  ; $C20C: E8
    INX  ; $C20D: E8
    INX  ; $C20E: E8

ClearSessionWorkState:
    STA $00,X  ; $C20F: 95 00
    INX  ; $C211: E8
    CPX #$E8  ; $C212: E0 E8
    BNE ClearSessionWorkState  ; $C214: D0 F9
    LDA #$00  ; $C216: A9 00
    TAX  ; $C218: AA

ClearSessionRuntimePages:
    JSR ClearRuntimePagesAtX  ; $C219: 20 B0 C0
    INX  ; $C21C: E8
    BNE ClearSessionRuntimePages  ; $C21D: D0 FA
    LDA #$01  ; $C21F: A9 01
    STA PpuQueueWriteIndex  ; $C221: 85 27
    LDA #$00  ; $C223: A9 00
    STA a:PpuQueuePending  ; $C225: 8D 00 02
    JSR HideAllSprites  ; $C228: 20 AA EF
    LDA TitleVisitCycle  ; $C22B: A5 EB
    CLC  ; $C22D: 18
    ADC #$01  ; $C22E: 69 01
    AND #$03  ; $C230: 29 03
    STA TitleVisitCycle  ; $C232: 85 EB
    LDA #$00  ; $C234: A9 00
    STA PlayerOneHardMode  ; $C236: 85 E8
    STA PlayerTwoHardMode  ; $C238: 85 E9
    JSR ShowTitleMenu  ; $C23A: 20 73 EC
    LDA #$01  ; $C23D: A9 01
    LDX AttractMode  ; $C23F: A6 A7
    BEQ SetSessionStartStage  ; $C241: F0 02
    LDA #$0A  ; $C243: A9 0A

SetSessionStartStage:
    STA PlayerOneStage  ; $C245: 85 C4
    STA PlayerTwoStage  ; $C247: 85 C5
    STA CurrentStage  ; $C249: 85 20
    LDA #$02  ; $C24B: A9 02
    STA PlayerOneSpareLives  ; $C24D: 85 BE
    STA PlayerTwoSpareLives  ; $C24F: 85 BF
    STA SpareLivesCounter  ; $C251: 85 22
    LDA #$01  ; $C253: A9 01
    STA RoundComplete  ; $C255: 85 E5
    LDA #$00  ; $C257: A9 00
    STA PlayersFinishedMask  ; $C259: 85 E2
    STA $CE  ; $C25B: 85 CE
    STA SkipEndingPresentation  ; $C25D: 85 CF
    JMP SelectAvailablePlayer  ; $C25F: 4C 0C C3

GetCurrentBonusModeStep:
    LDX CurrentStage  ; $C262: A6 20
    DEX  ; $C264: CA
    LDA a:StageBonusSteps,X  ; $C265: BD 92 C4
    RTS  ; $C268: 60

RenderHudValues:
    JSR RenderLivesTimerAndStage  ; $C269: 20 44 E5
    JSR RenderPlayerAndHighScores  ; $C26C: 20 79 E5
    RTS  ; $C26F: 60

PublishHudValues:
    JSR RenderHudValues  ; $C270: 20 69 C2
    JSR PublishPpuQueue  ; $C273: 20 08 EC
    RTS  ; $C276: 60

FinishCurrentRound:
    LDX #$FF  ; $C277: A2 FF
    TXS  ; $C279: 9A
    JSR PublishPpuQueue  ; $C27A: 20 08 EC
    LDA #$01  ; $C27D: A9 01
    STA NmiFramePending  ; $C27F: 85 26
    STA RoundComplete  ; $C281: 85 E5

WaitRoundTransitionNmi:
    LDA NmiFramePending  ; $C283: A5 26
    BNE WaitRoundTransitionNmi  ; $C285: D0 FC
    JSR AddRemainingTimerToScore  ; $C287: 20 B5 C6
    LDA #$00  ; $C28A: A9 00
    STA BonusModeStep  ; $C28C: 85 8F
    JSR RenderHudValues  ; $C28E: 20 69 C2
    JSR PublishAndWaitNmi  ; $C291: 20 21 CD
    JSR GetCurrentBonusModeStep  ; $C294: 20 62 C2
    BNE DelayRoundClearPresentation  ; $C297: D0 29
    JSR ShowCompletedGoalBanner  ; $C299: 20 AF CC
    JSR PublishPpuQueue  ; $C29C: 20 08 EC
    LDA #$20  ; $C29F: A9 20
    JSR HideMetasprite  ; $C2A1: 20 3D CD
    LDA #$80  ; $C2A4: A9 80
    JSR HideMetasprite  ; $C2A6: 20 3D CD
    JSR HideSingleRewardSprite  ; $C2A9: 20 79 CE
    LDY #$40  ; $C2AC: A0 40
    LDA #$20  ; $C2AE: A9 20
    JSR SetMetaspriteY  ; $C2B0: 20 91 D1
    LDA #$08  ; $C2B3: A9 08
    JSR SetMetaspriteTiles  ; $C2B5: 20 A1 D1
    LDA #$01  ; $C2B8: A9 01
    JSR SetMetaspriteAttributes  ; $C2BA: 20 B7 D1
    LDA #$44  ; $C2BD: A9 44
    JSR SetMetaspriteX  ; $C2BF: 20 C4 D1

DelayRoundClearPresentation:
    LDA #$0C  ; $C2C2: A9 0C
    JSR BusyDelayUnits  ; $C2C4: 20 0C C6

WaitRoundClearAudio:
    LDA Pulse1Active  ; $C2C7: A5 34
    BNE WaitRoundClearAudio  ; $C2C9: D0 FC

AdvanceActivePlayerStage:
    JSR HideAllSprites  ; $C2CB: 20 AA EF
    LDA ActivePlayer  ; $C2CE: A5 E1
    BEQ AdvancePlayerOneStage  ; $C2D0: F0 1B
    LDX PlayerTwoStage  ; $C2D2: A6 C5
    CPX #$32  ; $C2D4: E0 32
    BNE StorePlayerTwoNextStage  ; $C2D6: D0 09
    JSR ShowEndingPresentation  ; $C2D8: 20 C8 C7
    LDX #$00  ; $C2DB: A2 00
    LDA #$01  ; $C2DD: A9 01
    STA PlayerTwoHardMode  ; $C2DF: 85 E9

StorePlayerTwoNextStage:
    INX  ; $C2E1: E8
    STX PlayerTwoStage  ; $C2E2: 86 C5
    STX CurrentStage  ; $C2E4: 86 20
    LDA PlayerTwoSpareLives  ; $C2E6: A5 BF
    STA SpareLivesCounter  ; $C2E8: 85 22
    JMP InitializeNextRound  ; $C2EA: 4C 49 C3

AdvancePlayerOneStage:
    LDX PlayerOneStage  ; $C2ED: A6 C4
    CPX #$32  ; $C2EF: E0 32
    BNE StorePlayerOneNextStage  ; $C2F1: D0 09
    JSR ShowEndingPresentation  ; $C2F3: 20 C8 C7
    LDX #$00  ; $C2F6: A2 00
    LDA #$01  ; $C2F8: A9 01
    STA PlayerOneHardMode  ; $C2FA: 85 E8

StorePlayerOneNextStage:
    INX  ; $C2FC: E8
    STX PlayerOneStage  ; $C2FD: 86 C4
    STX CurrentStage  ; $C2FF: 86 20
    LDA PlayerOneSpareLives  ; $C301: A5 BE
    STA SpareLivesCounter  ; $C303: 85 22
    JMP InitializeNextRound  ; $C305: 4C 49 C3

RestartAfterLostLife:
    LDA #$00  ; $C308: A9 00
    STA RoundComplete  ; $C30A: 85 E5

SelectAvailablePlayer:
    LDX #$FF  ; $C30C: A2 FF
    TXS  ; $C30E: 9A
    JSR HideAllSprites  ; $C30F: 20 AA EF
    LDA TwoPlayerMode  ; $C312: A5 E0
    BEQ SelectSinglePlayer  ; $C314: F0 2B
    LDA ActivePlayer  ; $C316: A5 E1
    BEQ CheckPlayerOneAvailable  ; $C318: F0 11
    LDA PlayerTwoSpareLives  ; $C31A: A5 BF
    BMI SelectPlayerOne  ; $C31C: 30 11

SelectPlayerTwo:
    LDA PlayerTwoSpareLives  ; $C31E: A5 BF
    STA SpareLivesCounter  ; $C320: 85 22
    LDA PlayerTwoStage  ; $C322: A5 C5
    STA CurrentStage  ; $C324: 85 20
    LDA #$01  ; $C326: A9 01
    JMP ShowSelectedPlayer  ; $C328: 4C 39 C3

CheckPlayerOneAvailable:
    LDA PlayerOneSpareLives  ; $C32B: A5 BE
    BMI SelectPlayerTwo  ; $C32D: 30 EF

SelectPlayerOne:
    LDA PlayerOneSpareLives  ; $C32F: A5 BE
    STA SpareLivesCounter  ; $C331: 85 22
    LDA PlayerOneStage  ; $C333: A5 C4
    STA CurrentStage  ; $C335: 85 20
    LDA #$00  ; $C337: A9 00

ShowSelectedPlayer:
    STA ActivePlayer  ; $C339: 85 E1
    JSR ShowPlayerTransition  ; $C33B: 20 38 C4
    JMP InitializeNextRound  ; $C33E: 4C 49 C3

SelectSinglePlayer:
    LDA PlayerOneSpareLives  ; $C341: A5 BE
    STA SpareLivesCounter  ; $C343: 85 22
    LDA PlayerOneStage  ; $C345: A5 C4
    STA CurrentStage  ; $C347: 85 20

InitializeNextRound:
    LDX #$05  ; $C349: A2 05
    LDA CurrentStage  ; $C34B: A5 20
    CMP #$07  ; $C34D: C9 07
    BCS SetRoundTimer  ; $C34F: B0 02
    TAX  ; $C351: AA
    DEX  ; $C352: CA

SetRoundTimer:
    LDA a:StageTimerUnits,X  ; $C353: BD 8C C4
    STA RoundTimerUnits  ; $C356: 85 21
    LDA #$00  ; $C358: A9 00
    STA RoundTimerPhase  ; $C35A: 85 E3
    STA ScreenShakePhase  ; $C35C: 85 CC
    JSR ShowBonusRoundIntro  ; $C35E: 20 10 C4
    JSR ClearNametableTiles  ; $C361: 20 4D EF
    LDA #$01  ; $C364: A9 01
    JSR BusyDelayUnits  ; $C366: 20 0C C6
    JSR GetCurrentBonusModeStep  ; $C369: 20 62 C2
    STA BonusModeStep  ; $C36C: 85 8F
    JSR LoadCurrentStageCells  ; $C36E: 20 75 E9
    JSR DrawStageAndHud  ; $C371: 20 CD E3
    LDA $0F  ; $C374: A5 0F
    BEQ InitializeRoundActors  ; $C376: F0 1F
    JSR ClearNametableTiles  ; $C378: 20 4D EF
    JSR HideAllSprites  ; $C37B: 20 AA EF
    JSR BeginPpuDrawing  ; $C37E: 20 6C EF
    LDA #<RoundErrorPackets  ; $C381: A9 00
    STA $00  ; $C383: 85 00
    LDA #>RoundErrorPackets  ; $C385: A9 C4
    STA $01  ; $C387: 85 01
    JSR WritePpuPacketList  ; $C389: 20 28 EC
    JSR EndPpuDrawing  ; $C38C: 20 76 EF
    LDA #$14  ; $C38F: A9 14
    JSR BusyDelayUnits  ; $C391: 20 0C C6
    JMP ReturnToTitleMenu  ; $C394: 4C EF C1

InitializeRoundActors:
    JSR ResetPlayerState  ; $C397: 20 7A DA
    JSR ResetEnemyStates  ; $C39A: 20 39 D5
    JSR ResetSpringStates  ; $C39D: 20 D4 D1
    JSR ResetFruitState  ; $C3A0: 20 5C D0
    JSR ResetBonusHazards  ; $C3A3: 20 BF CE
    JSR ResetRoundGoal  ; $C3A6: 20 A7 CB
    JSR ClearLandingContactSprite  ; $C3A9: 20 F0 CA
    JSR ResetHelicopter  ; $C3AC: 20 A1 C9
    JSR RemoveActiveTerrainMarkers  ; $C3AF: 20 3E D0
    LDA AttractMode  ; $C3B2: A5 A7
    BNE DelayBeforeRoundReveal  ; $C3B4: D0 16
    LDA RoundComplete  ; $C3B6: A5 E5
    BEQ CheckPreviousBonusRound  ; $C3B8: F0 06
    LDA BonusModeStep  ; $C3BA: A5 8F
    BNE RevealRoundPlayer  ; $C3BC: D0 13
    BEQ PlayRoundStartFanfare  ; $C3BE: F0 04

CheckPreviousBonusRound:
    LDA $CE  ; $C3C0: A5 CE
    BEQ DelayBeforeRoundReveal  ; $C3C2: F0 08

PlayRoundStartFanfare:
    JSR PlayRoundStartTheme  ; $C3C4: 20 63 F1
    LDA #$08  ; $C3C7: A9 08
    JSR BusyDelayUnits  ; $C3C9: 20 0C C6

DelayBeforeRoundReveal:
    LDA #$02  ; $C3CC: A9 02
    JSR BusyDelayUnits  ; $C3CE: 20 0C C6

RevealRoundPlayer:
    LDA #$86  ; $C3D1: A9 86
    JSR SetPlayerOamTiles  ; $C3D3: 20 E8 DF
    LDA #$02  ; $C3D6: A9 02
    JSR BusyDelayUnits  ; $C3D8: 20 0C C6
    LDA BonusModeStep  ; $C3DB: A5 8F
    STA $CE  ; $C3DD: 85 CE
    LDA #$01  ; $C3DF: A9 01
    STA PlayerJumpButtonLatch  ; $C3E1: 85 24
    LDA #$00  ; $C3E3: A9 00
    STA RoundComplete  ; $C3E5: 85 E5
    STA TriangleResumeBlocked  ; $C3E7: 85 3F
    LDA AttractMode  ; $C3E9: A5 A7
    BNE EnterRoundMainLoop  ; $C3EB: D0 10
    JSR InitGameplayAudio  ; $C3ED: 20 DC F2
    LDA BonusModeStep  ; $C3F0: A5 8F
    BNE StartBonusRoundMusic  ; $C3F2: D0 06
    JSR PlayStageTriangleTheme  ; $C3F4: 20 1B F0
    JMP RunGameplayFrame  ; $C3F7: 4C C4 C4

StartBonusRoundMusic:
    JSR PlayBonusTriangleTheme  ; $C3FA: 20 39 F0

EnterRoundMainLoop:
    JMP RunGameplayFrame  ; $C3FD: 4C C4 C4
RoundErrorPackets:
    .incbin "assets/round-error-packets.bin"

ShowBonusRoundIntro:
    JSR GetCurrentBonusModeStep  ; $C410: 20 62 C2
    BEQ BonusRoundIntroReturn  ; $C413: F0 22
    JSR ClearNametableTiles  ; $C415: 20 4D EF
    JSR HideAllSprites  ; $C418: 20 AA EF
    JSR BeginPpuDrawing  ; $C41B: 20 6C EF
    LDA #<(RoundTransitionPackets+26)  ; $C41E: A9 7B
    STA $00  ; $C420: 85 00
    LDA #>(RoundTransitionPackets+26)  ; $C422: A9 C4
    STA $01  ; $C424: 85 01
    JSR WritePpuPacketList  ; $C426: 20 28 EC
    JSR EndPpuDrawing  ; $C429: 20 76 EF
    JSR InitInterleavedScoreAudio  ; $C42C: 20 D4 F2
    JSR PlayBonusIntroEffect  ; $C42F: 20 04 F0
    LDA #$07  ; $C432: A9 07
    JSR BusyDelayUnits  ; $C434: 20 0C C6

BonusRoundIntroReturn:
    RTS  ; $C437: 60

ShowPlayerTransition:
    JSR ClearNametableTiles  ; $C438: 20 4D EF
    JSR HideAllSprites  ; $C43B: 20 AA EF
    JSR BeginPpuDrawing  ; $C43E: 20 6C EF
    LDA #<RoundTransitionPackets  ; $C441: A9 61
    STA $00  ; $C443: 85 00
    LDA #>RoundTransitionPackets  ; $C445: A9 C4
    STA $01  ; $C447: 85 01
    LDA ActivePlayer  ; $C449: A5 E1
    BEQ WritePlayerTransition  ; $C44B: F0 08
    LDA #<(RoundTransitionPackets+13)  ; $C44D: A9 6E
    STA $00  ; $C44F: 85 00
    LDA #>(RoundTransitionPackets+13)  ; $C451: A9 C4
    STA $01  ; $C453: 85 01

WritePlayerTransition:
    JSR WritePpuPacketList  ; $C455: 20 28 EC
    JSR EndPpuDrawing  ; $C458: 20 76 EF
    LDA #$08  ; $C45B: A9 08
    JSR BusyDelayUnits  ; $C45D: 20 0C C6
    RTS  ; $C460: 60
RoundTransitionPackets:
    .incbin "assets/round-transition-packets.bin"

; Manifest-backed stage-timers; original CPU $C48C-$C491
StageTimerUnits:
    .incbin "assets/stage-timers.bin", $0000, $0006

; Manifest-backed stage-bonus-steps; original CPU $C492-$C4C3
StageBonusSteps:
    .incbin "assets/stage-bonus-steps.bin", $0000, $0032
