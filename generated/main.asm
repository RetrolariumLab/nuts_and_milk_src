.segment "HEADER"
    .incbin "assets/header.bin"

.include "src/prg.asm"

.segment "CHR"
    .incbin "assets/chr.bin"
