; NMI-owned state and shared input/PPU handshakes
; Controller bytes are the serial read order: A=$80 through Right=$01
; NmiFramePending is set by mainline and cleared by the following NMI
; PpuQueueComplete is set on the queue terminator and cleared by its producer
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
PpuQueueComplete = $27
ScreenShakePhase = $CC
ScreenShakeY = $CD
