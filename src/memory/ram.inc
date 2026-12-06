; NMI-owned state and shared input/PPU handshakes
; Controller bytes are the serial read order: A=$80 through Right=$01
; NmiFramePending is set by mainline and cleared by the following NMI
; PpuQueueWriteIndex is the next buffer offset, reset to 1 after the NMI terminator
; $CC/$CD implement the vertical scroll shake
NmiPacketPtrLo = $14
NmiPacketPtrHi = $15
Controller1Buttons = $1A
Controller2Buttons = $1B
NmiSavedA = $1C
NmiSavedX = $1D
NmiSavedY = $1E
NmiPacketLength = $1F
NmiFramePending = $26
PpuQueueWriteIndex = $27
ScreenShakePhase = $CC
ScreenShakeY = $CD

; $0200 is a published-queue flag; commands begin at buffer offset 1
PpuQueueBuffer = $0200
PpuQueuePending = PpuQueueBuffer

; Shared stage/mode state: stage is one-based; bonus value also selects Y step
CurrentStage = $20
BonusModeStep = $8F
AttractMode = $A7

; Native audio state; $30/$31 first hold a lookup pointer, then the timer word
; InterleavedScoreMode selects three-byte score lanes and nine-frame pulse ticks
; Gameplay pulse cadence is five/three NMI frames; triangle cadence is nine
AudioWorkLo = $30
AudioWorkHi = $31
Pulse1DataLo = $32
Pulse1DataHi = $33
Pulse1Active = $34
Pulse1FrameCounter = $35
Pulse2DataLo = $36
Pulse2DataHi = $37
Pulse2Active = $38
Pulse2FrameCounter = $39
TriangleDataLo = $3A
TriangleDataHi = $3B
TriangleActive = $3C
TriangleFrameCounter = $3D
InterleavedScoreMode = $3E
TriangleResumeBlocked = $3F

; Native working buffers; StageTerrain is the reversed 176-cell map at $0650
; The first 80 bytes of StageCellBuffer are outside that 16x11 terrain window
DesignRecordBuffer = $0400
DesignStageBuffer = $0500
StageCellBuffer = $0600
StageTerrain = StageCellBuffer+$50

; Attract script cursor/countdown are control-read units, not NMI frame units
AttractInputCursor = $A0
AttractInputButtons = $A1
AttractInputReadCountdown = $A2
InputRandomSeed = $23
InputFilterScratch = $EA
TwoPlayerMode = $E0
ActivePlayer = $E1

; Scores are binary units of ten; spare lives start at two and become $FF on game over
RoundTimerUnits = $21
SpareLivesCounter = $22
ScoreIncrement = $A6
DecimalDigitBuffer = $B0
DecimalStringTerminator = $B5
DecimalValueLo = $B6
DecimalValueHi = $B7
PlayerOneScoreLo = $B8
PlayerOneScoreHi = $B9
HighScoreLo = $BA
HighScoreHi = $BB
PlayerTwoScoreLo = $BC
PlayerTwoScoreHi = $BD
PlayerOneSpareLives = $BE
PlayerTwoSpareLives = $BF
SkipEndingPresentation = $CF
DirectPpuDrawing = $E6

; TitleVisitCycle wraps modulo four; hard mode also becomes active after clearing stage 50
PlayerOneStage = $C4
PlayerTwoStage = $C5
RoundComplete = $E5
PlayerOneHardMode = $E8
PlayerTwoHardMode = $E9
TitleVisitCycle = $EB
TitleCursorY = $2F

; Pause temporarily stores the OAM page over the DESIGN encoder scratch page
PauseOamBackup = DesignRecordBuffer
OamBuffer = $0700

; WorkPosition is pixel scratch in collision queries, cell coordinates after conversion and in DESIGN
WorkPositionX = $28
WorkPositionY = $29
DesignBrushCode = $2A
StageEnemyCount = $2B
StageFruitCount = $2C
StageSpringCount = $2D
StagePlayerCount = $2E
DesignMode = $8E
DesignActionLatch = $9E
DesignClearLatch = $9F

; $9D is reused as the landing-contact sprite countdown outside native DESIGN
DesignReplacedCell = $9D

; Helicopter state 0=waiting, 1=flying, 2=hit; its final byte is phase-dependent
HelicopterState = $AC
HelicopterDirection = $AD
HelicopterMotionIndex = $AE
HelicopterTimerOrFrame = $AF
RoundTimerPhase = $E3
CollectedFruitCount = $E4
GoalState = $A8
BonusGoalPhase = $A9
GoalIndicatorPhase = $AA
LandingContactActive = $9C

; Player/dependent actors use the half-rate phase; enemies normally use a separate modulo-three phase
PlayerHalfRatePhase = $9A
EnemyThirdRatePhase = $9B
PlayerAirborne = $50
PlayerVerticalMotionIndex = $51
PlayerDirection = $52
PlayerHorizontalSpeed = $53
PlayerDeathCountdown = $55
PlayerDeathState = $57
PlayersFinishedMask = $E2
PlayerLongFallTicks = $EC
EnemyWorkOam = $D0
EnemyWorkTile = $D1
EnemyWorkX = $D3

; Arrays/work copies; $58-$5F and $D0-$DF are shared temporary storage
EnemyStateWork = $58
EnemyStates = $60
BonusHazardStates = $78
SpringStates = $88
FruitStates = $90

; PlayerJumpButtonLatch is released by gameplay input handling; $25 is another preserved input byte with unqualified button semantics
PlayerJumpButtonLatch = $24
InputLatch25 = $25

; Reused role aliases; these addresses are not independent persistent variables
TitleIdleCounterHi = $A3
TitleIdleCounterMid = $A4
TitleIdleCounterLo = $A5
PlayerPoseTimer = TitleIdleCounterHi
LandingContactCountdown = DesignReplacedCell
RowMarkerCounts = FruitStates
EnemySpawnYX = $C6
EnemyRouteSavedX = $C0
EnemyRouteSavedY = $C1
EnemyPreviousX = $C2
EnemyPreviousY = $C3

; Enemy state offsets apply only while a slot is copied into $58-$5F
; Three persistent eight-byte slots are copied in/out by UpdateAllEnemies
; State countdown is used by disabled/sinking and hit/fall phases;
; vertical motion indexes the same native delta table as player motion
EnemyAirborne = EnemyStateWork
EnemyVerticalMotionIndex = EnemyStateWork+1
EnemyDirection = EnemyStateWork+2
EnemyHorizontalSpeed = EnemyStateWork+3
EnemyForcedDescent = EnemyStateWork+4
EnemyStateCountdown = EnemyStateWork+5
EnemySearchDirection = EnemyStateWork+6
EnemyLifeState = EnemyStateWork+7

; Shared scratch aliases are valid only during the named enemy routines
EnemyRouteButtons = $0F
EnemyStatePtrLo = $06
EnemyStatePtrHi = $07
EnemyOamPtrLo = $08
EnemyOamPtrHi = $09
EnemySpawnOffset = $0D
EnemySlotsRemaining = $49
EnemyPairCollisionLatch = $E7

; Player's first OAM entry: Y, tile, attributes, X (absolute addressing)
PlayerOamY = OamBuffer+$20
PlayerOamX = OamBuffer+$23
