; Player initialization, death state and player/life transitions; $DA7A-$DC51
; Player state $50-$57 is cleared at round start; updates run every other NMI
; Death state 1 sinks/counts down, 2 pauses then falls using native deltas
; Finished mask uses high nibble for P1 and low nibble for P2; $FF ends the session
; Bonus failure advances the round without decrementing the regular spare-life counter

ResetPlayerState:
    LDX #$50  ; $DA7A: A2 50
    LDY #$08  ; $DA7C: A0 08
    JSR ClearZeroPageRange  ; $DA7E: 20 34 CD
    LDA #$00  ; $DA81: A9 00
    STA PlayerHalfRatePhase  ; $DA83: 85 9A
    STA PlayerLongFallTicks  ; $DA85: 85 EC
    RTS  ; $DA87: 60
GameOverStrings:
    .incbin "assets/game-over-strings.bin"

UpdatePlayer:
    LDA PlayerHalfRatePhase  ; $DAC9: A5 9A
    CLC  ; $DACB: 18
    ADC #$01  ; $DACC: 69 01
    AND #$01  ; $DACE: 29 01
    STA PlayerHalfRatePhase  ; $DAD0: 85 9A
    BEQ RunPlayerHalfRateUpdate  ; $DAD2: F0 01
    RTS  ; $DAD4: 60

RunPlayerHalfRateUpdate:
    LDA #$00  ; $DAD5: A9 00
    STA PlayerHalfRatePhase  ; $DAD7: 85 9A
    LDA RoundComplete  ; $DAD9: A5 E5
    BEQ DispatchPlayerDeathState  ; $DADB: F0 01
    RTS  ; $DADD: 60

DispatchPlayerDeathState:
    LDA PlayerDeathState  ; $DADE: A5 57
    BNE UpdatePlayerDeath  ; $DAE0: D0 03
    JMP UpdatePlayerMotion  ; $DAE2: 4C 52 DC

UpdatePlayerDeath:
    CMP #$02  ; $DAE5: C9 02
    BEQ UpdatePlayerHitFall  ; $DAE7: F0 36
    DEC PlayerDeathCountdown  ; $DAE9: C6 55
    BEQ FinishLostLife  ; $DAEB: F0 65
    LDA PlayerDeathCountdown  ; $DAED: A5 55
    CMP #$19  ; $DAEF: C9 19
    BNE SelectPlayerSinkingPose  ; $DAF1: D0 05
    PHA  ; $DAF3: 48
    JSR PlayLifeLostTheme  ; $DAF4: 20 82 F1
    PLA  ; $DAF7: 68

SelectPlayerSinkingPose:
    LDX #$60  ; $DAF8: A2 60
    CMP #$23  ; $DAFA: C9 23
    BCC DrawPlayerSinkingPose  ; $DAFC: 90 0E
    LDX #$00  ; $DAFE: A2 00
    CMP #$28  ; $DB00: C9 28
    BCC DrawPlayerSinkingPose  ; $DB02: 90 08
    LDX #$02  ; $DB04: A2 02
    CMP #$2D  ; $DB06: C9 2D
    BCC DrawPlayerSinkingPose  ; $DB08: 90 02
    LDX #$06  ; $DB0A: A2 06

DrawPlayerSinkingPose:
    TXA  ; $DB0C: 8A
    JSR SetPlayerOamTiles  ; $DB0D: 20 E8 DF
    LDA #$00  ; $DB10: A9 00
    STA a:$0722  ; $DB12: 8D 22 07
    STA a:$0726  ; $DB15: 8D 26 07
    STA a:$072A  ; $DB18: 8D 2A 07
    STA a:$072E  ; $DB1B: 8D 2E 07
    RTS  ; $DB1E: 60

UpdatePlayerHitFall:
    LDA PlayerDeathCountdown  ; $DB1F: A5 55
    BEQ AdvancePlayerDeathMotion  ; $DB21: F0 05
    DEC PlayerDeathCountdown  ; $DB23: C6 55
    JMP DrawPlayerDeathFall  ; $DB25: 4C 3C DB

AdvancePlayerDeathMotion:
    LDX PlayerVerticalMotionIndex  ; $DB28: A6 51
    CPX #$12  ; $DB2A: E0 12
    BEQ MovePlayerDeathFall  ; $DB2C: F0 02
    INC PlayerVerticalMotionIndex  ; $DB2E: E6 51

MovePlayerDeathFall:
    LDA a:$0720  ; $DB30: AD 20 07
    JSR ApplyVerticalMotionDelta  ; $DB33: 20 AB D2
    LDX a:$0723  ; $DB36: AE 23 07
    JSR SetPlayerOamPosition  ; $DB39: 20 FC DF

DrawPlayerDeathFall:
    LDA #$6C  ; $DB3C: A9 6C
    JSR SetPlayerOamTiles  ; $DB3E: 20 E8 DF
    LDA a:$0720  ; $DB41: AD 20 07
    CMP #$D8  ; $DB44: C9 D8
    BCC PlayerDeathUpdateReturn  ; $DB46: 90 09
    LDA PlayerVerticalMotionIndex  ; $DB48: A5 51
    CMP #$0B  ; $DB4A: C9 0B
    BCC PlayerDeathUpdateReturn  ; $DB4C: 90 03
    JMP BeginPlayerSinking  ; $DB4E: 4C 2C DD

PlayerDeathUpdateReturn:
    RTS  ; $DB51: 60

FinishLostLife:
    LDA AttractMode  ; $DB52: A5 A7
    BEQ CheckBonusFailure  ; $DB54: F0 03
    JMP ReturnToTitleMenu  ; $DB56: 4C EF C1

CheckBonusFailure:
    LDA BonusModeStep  ; $DB59: A5 8F
    BEQ DecrementRegularLife  ; $DB5B: F0 19
    JSR HideAllSprites  ; $DB5D: 20 AA EF
    LDA #<(GameOverStrings+52)  ; $DB60: A9 BC
    STA $00  ; $DB62: 85 00
    LDA #>(GameOverStrings+52)  ; $DB64: A9 DA
    STA $01  ; $DB66: 85 01
    LDA #$2A  ; $DB68: A9 2A
    STA $02  ; $DB6A: 85 02
    LDA #$21  ; $DB6C: A9 21
    STA $03  ; $DB6E: 85 03
    JSR QueuePpuString  ; $DB70: 20 D7 EB
    JMP DelayAndRestartAfterDeath  ; $DB73: 4C 26 DC

DecrementRegularLife:
    LDA TwoPlayerMode  ; $DB76: A5 E0
    BNE AlternatePlayerAfterDeath  ; $DB78: D0 47
    DEC PlayerOneSpareLives  ; $DB7A: C6 BE
    BPL EnterLostLifeDelay  ; $DB7C: 10 40
    LDA #$FF  ; $DB7E: A9 FF
    STA PlayersFinishedMask  ; $DB80: 85 E2

ShowGameOverStrings:
    JSR HideAllSprites  ; $DB82: 20 AA EF
    LDA #<(GameOverStrings+39)  ; $DB85: A9 AF
    STA $00  ; $DB87: 85 00
    LDA #>(GameOverStrings+39)  ; $DB89: A9 DA
    STA $01  ; $DB8B: 85 01
    LDA #$CA  ; $DB8D: A9 CA
    STA $02  ; $DB8F: 85 02
    LDA #$21  ; $DB91: A9 21
    STA $03  ; $DB93: 85 03
    JSR QueuePpuString  ; $DB95: 20 D7 EB
    LDA #<GameOverStrings  ; $DB98: A9 88
    STA $00  ; $DB9A: 85 00
    LDA #>GameOverStrings  ; $DB9C: A9 DA
    STA $01  ; $DB9E: 85 01
    LDA #$EA  ; $DBA0: A9 EA
    STA $02  ; $DBA2: 85 02
    LDA #$21  ; $DBA4: A9 21
    STA $03  ; $DBA6: 85 03
    JSR QueuePpuString  ; $DBA8: 20 D7 EB
    LDA #<(GameOverStrings+39)  ; $DBAB: A9 AF
    STA $00  ; $DBAD: 85 00
    LDA #>(GameOverStrings+39)  ; $DBAF: A9 DA
    STA $01  ; $DBB1: 85 01
    LDA #$0A  ; $DBB3: A9 0A
    STA $02  ; $DBB5: 85 02
    LDA #$22  ; $DBB7: A9 22
    STA $03  ; $DBB9: 85 03
    JSR QueuePpuString  ; $DBBB: 20 D7 EB

EnterLostLifeDelay:
    JMP DelayAndRestartAfterDeath  ; $DBBE: 4C 26 DC

AlternatePlayerAfterDeath:
    LDA ActivePlayer  ; $DBC1: A5 E1
    BNE FinishPlayerTwoLife  ; $DBC3: D0 1F
    LDA #$01  ; $DBC5: A9 01
    STA ActivePlayer  ; $DBC7: 85 E1
    DEC PlayerOneSpareLives  ; $DBC9: C6 BE
    BPL EnterLostLifeDelay  ; $DBCB: 10 F1
    LDA PlayersFinishedMask  ; $DBCD: A5 E2
    ORA #$F0  ; $DBCF: 09 F0
    STA PlayersFinishedMask  ; $DBD1: 85 E2
    JSR QueueGameOverBlankRow  ; $DBD3: 20 03 DC
    LDA #<(GameOverStrings+13)  ; $DBD6: A9 95
    STA $00  ; $DBD8: 85 00
    LDA #>(GameOverStrings+13)  ; $DBDA: A9 DA
    STA $01  ; $DBDC: 85 01
    JSR QueueFinishedPlayerName  ; $DBDE: 20 17 DC
    JMP ShowGameOverStrings  ; $DBE1: 4C 82 DB

FinishPlayerTwoLife:
    LDA #$00  ; $DBE4: A9 00
    STA ActivePlayer  ; $DBE6: 85 E1
    DEC PlayerTwoSpareLives  ; $DBE8: C6 BF
    BPL EnterLostLifeDelay  ; $DBEA: 10 D2
    LDA PlayersFinishedMask  ; $DBEC: A5 E2
    ORA #$0F  ; $DBEE: 09 0F
    STA PlayersFinishedMask  ; $DBF0: 85 E2
    JSR QueueGameOverBlankRow  ; $DBF2: 20 03 DC
    LDA #<(GameOverStrings+26)  ; $DBF5: A9 A2
    STA $00  ; $DBF7: 85 00
    LDA #>(GameOverStrings+26)  ; $DBF9: A9 DA
    STA $01  ; $DBFB: 85 01
    JSR QueueFinishedPlayerName  ; $DBFD: 20 17 DC
    JMP ShowGameOverStrings  ; $DC00: 4C 82 DB

QueueGameOverBlankRow:
    LDA #<(GameOverStrings+39)  ; $DC03: A9 AF
    STA $00  ; $DC05: 85 00
    LDA #>(GameOverStrings+39)  ; $DC07: A9 DA
    STA $01  ; $DC09: 85 01
    LDA #$8A  ; $DC0B: A9 8A
    STA $02  ; $DC0D: 85 02
    LDA #$21  ; $DC0F: A9 21
    STA $03  ; $DC11: 85 03
    JSR QueuePpuString  ; $DC13: 20 D7 EB
    RTS  ; $DC16: 60

QueueFinishedPlayerName:
    LDA #$AA  ; $DC17: A9 AA
    STA $02  ; $DC19: 85 02
    LDA #$21  ; $DC1B: A9 21
    STA $03  ; $DC1D: 85 03
    JSR QueuePpuString  ; $DC1F: 20 D7 EB
    JSR PublishAndWaitNmi  ; $DC22: 20 21 CD
    RTS  ; $DC25: 60

DelayAndRestartAfterDeath:
    JSR PublishAndWaitNmi  ; $DC26: 20 21 CD
    LDA #$00  ; $DC29: A9 00
    STA BonusModeStep  ; $DC2B: 85 8F
    JSR PublishHudValues  ; $DC2D: 20 70 C2
    LDA #$07  ; $DC30: A9 07
    JSR BusyDelayUnits  ; $DC32: 20 0C C6
    LDA PlayersFinishedMask  ; $DC35: A5 E2
    BEQ ChooseRestartOrNextBonusRound  ; $DC37: F0 0E
    LDA #$14  ; $DC39: A9 14
    JSR BusyDelayUnits  ; $DC3B: 20 0C C6
    LDA PlayersFinishedMask  ; $DC3E: A5 E2
    CMP #$FF  ; $DC40: C9 FF
    BNE ChooseRestartOrNextBonusRound  ; $DC42: D0 03
    JMP ReturnToTitleMenu  ; $DC44: 4C EF C1

ChooseRestartOrNextBonusRound:
    JSR GetCurrentBonusModeStep  ; $DC47: 20 62 C2
    BEQ RestartRegularRound  ; $DC4A: F0 03
    JMP DelayRoundClearPresentation  ; $DC4C: 4C C2 C2

RestartRegularRound:
    JMP RestartAfterLostLife  ; $DC4F: 4C 08 C3
