; Maintained ca65 source, bootstrapped from reviewed generic-003 facts
; Do not regenerate over hand edits; qualified modules retain native CPU positions
; Native asset payloads are split through assets/manifest.json, never tracked here

.setcpu "6502"

.include "memory/hardware.inc"
.include "memory/ram.inc"
.include "memory/constants.inc"

.segment "PRG"

.include "system/boot.asm"
.assert * = $C1AB, lderror, "Native boot span changed"

.include "game/game_flow.asm"
.assert * = $C4C4, lderror, "Native game_flow.asm span changed"

.include "game/main_loop.asm"
.assert * = $C60C, lderror, "Native main_loop.asm span changed"

.include "game/controls.asm"
.assert * = $C69C, lderror, "Native controls span changed"

.include "game/score.asm"
.assert * = $C7C8, lderror, "Native score.asm span changed"

.include "game/rewards.asm"
.assert * = $C9A1, lderror, "Native rewards.asm span changed"

.include "game/helicopter.asm"
.assert * = $CAF0, lderror, "Native helicopter.asm span changed"

.include "game/round_goal.asm"
.assert * = $CD34, lderror, "Native round_goal.asm span changed"

.include "rendering/oam_helpers.asm"
.assert * = $CD94, lderror, "Native oam_helpers.asm span changed"

.include "game/bonus_actors.asm"
.assert * = $D03E, lderror, "Native bonus_actors.asm span changed"

.include "game/fruit.asm"
.assert * = $D191, lderror, "Native fruit.asm span changed"

.include "rendering/metasprite.asm"
.assert * = $D1D4, lderror, "Native metasprite.asm span changed"

.include "game/springs_motion.asm"
.assert * = $D2BC, lderror, "Native springs_motion.asm span changed"

.include "game/enemy_ai.asm"
.assert * = $D539, lderror, "Native enemy_ai.asm span changed"

.include "game/enemies.asm"
.assert * = $DA7A, lderror, "Native enemies.asm span changed"

.include "game/player_lives.asm"
.assert * = $DC52, lderror, "Native player_lives.asm span changed"

.include "game/player_motion.asm"
.assert * = $DFE8, lderror, "Native player_motion.asm span changed"

.include "game/player_oam.asm"
.assert * = $E01D, lderror, "Native player_oam.asm span changed"

.include "game/collision.asm"
.assert * = $E135, lderror, "Native collision span changed"

.include "game/design.asm"
.assert * = $E3CD, lderror, "Native design.asm span changed"

.include "rendering/stage_render.asm"
.assert * = $E945, lderror, "Native stage_render.asm span changed"

.include "rendering/ppu_coordinates.asm"
.assert * = $E975, lderror, "Native PPU coordinate span changed"

.include "data/stage_codec.asm"
.assert * = $EBD7, lderror, "Native stage codec span changed"

.include "rendering/ppu_queue.asm"
.assert * = $EC73, lderror, "Native ppu_queue span changed"

.include "game/title.asm"
.assert * = $EF4D, lderror, "Native title.asm span changed"

.include "rendering/ppu_control.asm"
.assert * = $EFE3, lderror, "Native ppu_control span changed"

.include "audio/audio.asm"
.assert * = $F600, lderror, "Native audio span changed"

; Manifest-backed levels; original CPU $F600-$FFAA
StageRecords:
    .incbin "../assets/generated/levels.bin"
; $FFAB-$FFF8 is outside the 50-stage editable owner and has no confirmed reader
; Preserve these record-like bytes without claiming valid extra stages or padding
UnclassifiedPrgTail:
    .incbin "../assets/generated/reserved-prg-tail.bin"

IrqReturn:
    RTI
NmiVector:
    .addr NmiInterrupt

ResetVector:
    .addr ResetEntry

IrqVector:
    .addr IrqReturn
