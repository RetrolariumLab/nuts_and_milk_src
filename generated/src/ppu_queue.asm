; Queued NMI strings and direct PPU packet writes; $EBD7-$EC72

QueuePpuString:
    LDA a:PpuQueuePending  ; $EBD7: AD 00 02
    BNE QueuePpuString  ; $EBDA: D0 FB
    LDY #$00  ; $EBDC: A0 00

MeasureQueuedString:
    LDA ($00),Y  ; $EBDE: B1 00
    BEQ QueuePpuStringHeader  ; $EBE0: F0 03
    INY  ; $EBE2: C8
    BNE MeasureQueuedString  ; $EBE3: D0 F9

QueuePpuStringHeader:
    STY $0F  ; $EBE5: 84 0F
    LDX PpuQueueWriteIndex  ; $EBE7: A6 27
    TYA  ; $EBE9: 98
    ORA #$80  ; $EBEA: 09 80
    JSR AppendPpuQueueByte  ; $EBEC: 20 17 EC
    LDA $03  ; $EBEF: A5 03
    JSR AppendPpuQueueByte  ; $EBF1: 20 17 EC
    LDA $02  ; $EBF4: A5 02
    JSR AppendPpuQueueByte  ; $EBF6: 20 17 EC
    LDY #$00  ; $EBF9: A0 00

QueuePpuStringBytes:
    LDA ($00),Y  ; $EBFB: B1 00
    JSR AppendPpuQueueByte  ; $EBFD: 20 17 EC
    INY  ; $EC00: C8
    CPY $0F  ; $EC01: C4 0F
    BNE QueuePpuStringBytes  ; $EC03: D0 F6
    STX PpuQueueWriteIndex  ; $EC05: 86 27
    RTS  ; $EC07: 60

PublishPpuQueue:
    LDX PpuQueueWriteIndex  ; $EC08: A6 27
    LDA #$00  ; $EC0A: A9 00
    JSR AppendPpuQueueByte  ; $EC0C: 20 17 EC
    STX PpuQueueWriteIndex  ; $EC0F: 86 27
    LDA #$01  ; $EC11: A9 01
    STA a:PpuQueuePending  ; $EC13: 8D 00 02
    RTS  ; $EC16: 60

AppendPpuQueueByte:
    STA a:PpuQueueBuffer,X  ; $EC17: 9D 00 02
    INX  ; $EC1A: E8
    CPX #$40  ; $EC1B: E0 40
    BEQ WrapPpuQueueCursor  ; $EC1D: F0 01
    RTS  ; $EC1F: 60

WrapPpuQueueCursor:
    LDA #$00  ; $EC20: A9 00
    STA a:PpuQueueBuffer+1  ; $EC22: 8D 01 02
    LDX #$02  ; $EC25: A2 02
    RTS  ; $EC27: 60

WritePpuPacketList:
    LDY #$00  ; $EC28: A0 00
    LDA ($00),Y  ; $EC2A: B1 00
    STA $02  ; $EC2C: 85 02
    INY  ; $EC2E: C8
    LDA ($00),Y  ; $EC2F: B1 00
    STA $03  ; $EC31: 85 03
    INY  ; $EC33: C8
    AND $02  ; $EC34: 25 02
    CMP #$FF  ; $EC36: C9 FF
    BEQ PpuPacketListDone  ; $EC38: F0 20
    LDA $03  ; $EC3A: A5 03
    STA a:PPUADDR  ; $EC3C: 8D 06 20
    LDA $02  ; $EC3F: A5 02
    STA a:PPUADDR  ; $EC41: 8D 06 20

WritePpuPacketBytes:
    LDA ($00),Y  ; $EC44: B1 00
    BEQ AdvancePpuPacketList  ; $EC46: F0 06
    JSR WritePpuDataAndReturn  ; $EC48: 20 26 C0
    INY  ; $EC4B: C8
    BNE WritePpuPacketBytes  ; $EC4C: D0 F6

AdvancePpuPacketList:
    TYA  ; $EC4E: 98
    SEC  ; $EC4F: 38
    ADC $00  ; $EC50: 65 00
    STA $00  ; $EC52: 85 00
    BCC WritePpuPacketList  ; $EC54: 90 D2
    INC $01  ; $EC56: E6 01
    BNE WritePpuPacketList  ; $EC58: D0 CE

PpuPacketListDone:
    RTS  ; $EC5A: 60

WritePpuString:
    LDA $03  ; $EC5B: A5 03
    STA a:PPUADDR  ; $EC5D: 8D 06 20
    LDA $02  ; $EC60: A5 02
    STA a:PPUADDR  ; $EC62: 8D 06 20
    LDY #$00  ; $EC65: A0 00

WritePpuStringBytes:
    LDA ($00),Y  ; $EC67: B1 00
    BEQ PpuStringDone  ; $EC69: F0 07
    JSR WritePpuDataAndReturn  ; $EC6B: 20 26 C0
    INY  ; $EC6E: C8
    JMP WritePpuStringBytes  ; $EC6F: 4C 67 EC

PpuStringDone:
    RTS  ; $EC72: 60
