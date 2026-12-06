.PHONY: all clean
all: build/rebuilt.nes

build/main.o: main.asm src/prg.asm src/boot.asm src/controls.asm src/stage_codec.asm src/audio.asm src/ppu_queue.asm src/ppu_control.asm src/score.asm src/rewards.asm src/game_flow.asm src/main_loop.asm src/title.asm src/design.asm src/stage_render.asm src/ppu_coordinates.asm src/helicopter.asm src/round_goal.asm src/oam_helpers.asm src/bonus_actors.asm src/fruit.asm src/metasprite.asm src/springs_motion.asm src/enemy_ai.asm src/enemies.asm src/player_lives.asm src/player_motion.asm src/player_oam.asm src/collision.asm src/hardware.inc src/ram.inc assets/program-credit.bin assets/noise-splash-periods.bin assets/audio-base-periods.bin assets/attract-input-program.bin assets/vertical-motion-deltas.bin assets/header.bin assets/chr.bin assets/levels.bin assets/palette-base.bin assets/palette-stages.bin assets/title-screen.bin assets/music.bin assets/actor-configurations.bin assets/actor-motion.bin assets/stage-timers.bin assets/stage-bonus-steps.bin assets/terrain-metatiles.bin assets/decimal-divisors.bin assets/ending-packets.bin assets/extra-life-tiles.bin assets/extra-life-palettes.bin assets/extra-life-layout.bin assets/round-error-packets.bin assets/round-transition-packets.bin assets/design-cursor-oam.bin assets/stage-screen-packets.bin assets/design-empty-descriptor.bin assets/marker-descriptors.bin assets/goal-banner-rows.bin assets/blank-banner-row.bin assets/bonus-goal-bob-deltas.bin assets/bonus-reward-oam.bin assets/bonus-hazard-config.bin assets/enemy-direction-opposites.bin assets/game-over-strings.bin assets/player-pose-maps.bin linker.cfg assets/reserved-prg-tail.bin
	mkdir -p build
	ca65 -g -o $@ main.asm

build/rebuilt.nes: build/main.o linker.cfg
	ld65 -C linker.cfg -m build/rebuilt.map -o $@ build/main.o

clean:
	rm -rf build
