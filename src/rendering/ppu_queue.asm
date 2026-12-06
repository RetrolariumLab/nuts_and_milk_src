; Queued NMI strings and direct PPU packet writes; $EBD7-$EC72

QueuePpuString:
    LDA a:PpuQueuePending
    BNE QueuePpuString
    LDY #$00

MeasureQueuedString:
    LDA ($00),Y
    BEQ QueuePpuStringHeader
    INY
    BNE MeasureQueuedString

QueuePpuStringHeader:
    STY $0F
    LDX PpuQueueWriteIndex
    TYA
    ORA #$80
    JSR AppendPpuQueueByte
    LDA $03
    JSR AppendPpuQueueByte
    LDA $02
    JSR AppendPpuQueueByte
    LDY #$00

QueuePpuStringBytes:
    LDA ($00),Y
    JSR AppendPpuQueueByte
    INY
    CPY $0F
    BNE QueuePpuStringBytes
    STX PpuQueueWriteIndex
    RTS

PublishPpuQueue:
    LDX PpuQueueWriteIndex
    LDA #$00
    JSR AppendPpuQueueByte
    STX PpuQueueWriteIndex
    LDA #$01
    STA a:PpuQueuePending
    RTS

AppendPpuQueueByte:
    STA a:PpuQueueBuffer,X
    INX
    CPX #$40
    BEQ WrapPpuQueueCursor
    RTS

WrapPpuQueueCursor:
    LDA #$00
    STA a:PpuQueueBuffer+1
    LDX #$02
    RTS

WritePpuPacketList:
    LDY #$00
    LDA ($00),Y
    STA $02
    INY
    LDA ($00),Y
    STA $03
    INY
    AND $02
    CMP #$FF
    BEQ PpuPacketListDone
    LDA $03
    STA a:PPUADDR
    LDA $02
    STA a:PPUADDR

WritePpuPacketBytes:
    LDA ($00),Y
    BEQ AdvancePpuPacketList
    JSR WritePpuDataAndReturn
    INY
    BNE WritePpuPacketBytes

AdvancePpuPacketList:
    TYA
    SEC
    ADC $00
    STA $00
    BCC WritePpuPacketList
    INC $01
    BNE WritePpuPacketList

PpuPacketListDone:
    RTS

WritePpuString:
    LDA $03
    STA a:PPUADDR
    LDA $02
    STA a:PPUADDR
    LDY #$00

WritePpuStringBytes:
    LDA ($00),Y
    BEQ PpuStringDone
    JSR WritePpuDataAndReturn
    INY
    JMP WritePpuStringBytes

PpuStringDone:
    RTS
