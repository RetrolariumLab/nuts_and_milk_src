; Assemble through src/revisions/jp.asm from the repository root
.ifndef NUTS_MILK_JP
    .error "select src/revisions/jp.asm"
.endif

.segment "HEADER"
    .incbin "../assets/generated/header.bin"

.include "prg.asm"

.segment "CHR"
ChrPatternData:
    .incbin "../assets/generated/chr.bin"
