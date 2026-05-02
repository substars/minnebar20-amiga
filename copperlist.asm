;*** Example for a simple Copperlist ***

;CustomChip-Register

INTENA  = $9A		;Interrupt-Enable-Register (write)
DMACON  = $96		;DMA-control register (write)
COLOR00 = $180		;Colour palette register 0

;Copper Register

COP1LC  = $80		;Address of 1. Copper List
COP2LC  = $84		;Address of 2. Copper List
COPJMP1 = $88		;Jump to Copper list 1
COPJMP2 = $8A		;Jump to Copper list 2

;CIA-A Port register A (Mouse key)

CIAAPRA = $BFE001

;Exec Library Base Offsets

OpenLibrary = -30-522	;LibName, Version/a1,d0
Forbid      = -30-102
Permit      = -30-108
AllocMem    = -30-168	;Byte Size, Requirements/d0,d1
FreeMem     = -30-180	;Memory Block, Byte Size/a1,d0
LoadView    = -222	;graphics.library: release display
WaitTOF     = -270	;graphics.library: wait for vertical blank

;graphics base

StartList = 38

;other labels

Execbase = 4
Chip = 2		;Request Chip-RAM

FMODE	= $1FC

;*** Initialise Program ***

;Request memory for Copperlist

Start:
	move.l Execbase,a6
	moveq  #CLsize,d0	;Set Parameter for AllocMem
	moveq  #Chip,d1		;Ask for Chip-RAM
	jsr    AllocMem(a6)	;Request Memory
	move.l d0,CLadr		;Address of the RAM-area memory
	beq.w  Ende		;Error -> end

;copy Copplerlist to CLadr
	lea    CLstart,a0
	move.l CLadr,a1
	moveq  #CLsize-1,d0	;set loop value
CLcopy:
	move.b (a0)+,(a1)+	;copy Copperlist byte for byte
	dbf    d0,CLcopy

;*** Main program ***

	jsr    Forbid(a6)	;Task switching off

; Release display from OS — without this, the VBlank interrupt
; restores the OS copper list every frame, overriding COP1LC
	lea    GRname,a1
	moveq  #0,d0
	jsr    OpenLibrary(a6)
	move.l d0,a4		;save gfxbase in a4 (also used at exit)
	move.l d0,a6
	sub.l  a1,a1		;NULL view
	jsr    LoadView(a6)
	jsr    WaitTOF(a6)	;wait 2 frames for display to settle
	jsr    WaitTOF(a6)
	move.l Execbase,a6	;restore ExecBase

	lea    $dff000,a5	;Basic address of the register to a5
	move.w #$03a0,DMACON(a5);DMA offn
	move.l CLadr,COP1LC(a5) ;Address of the copperlist to COP1LC
	clr.w  COPJMP1(a5)	;Load copperlist in program counter
  move.w #$0000,FMODE(a5)
;Switch Copper DMA
	move.w #$8280,DMACON(a5)

;wait for left mouse press
Wait:
	btst   #6,CIAAPRA	;Bit test
	bne.s  Wait

;*** End Program ***

;Restore old Copper List
	move.l #GRname,a1	;Set parameter for OpenLibrary
	clr.l  d0
	jsr    OpenLibrary(a6)	;Graphics Library Open
	move.l d0,a4		;Address of GraphicsBase to a4
	move.l StartList(a4),COP1LC(a5) ;load address of startlist
	clr.w  COPJMP1(a5)
	move.w #$83e0,DMACON(a5);all DMA on
	jsr    Permit(a6)

;Free memory of Copperlist
	move.l CLadr,a1
	moveq  #CLsize,d0
	jsr    FreeMem(a6)

Ende:
	clr.l  d0
	rts

;Variables

CLadr:	dc.l   0

;Constants

GRname:	dc.b "graphics.library",0
	EVEN

;Copperlist

CLstart:
        ; Each pair: WAIT or MOVE
        ; WAIT: $vvhh,$fffe  (wait for scanline vv)
        ; MOVE: $01xx,$rgb   (write $rgb to register $dff0xx)

        dc.w    $0107,$fffe        ; wait for line $01
        dc.w    $0180,$0f00        ; COLOR00 = red

        dc.w    $2007,$fffe        ; wait for line $20
        dc.w    $0180,$0f60        ; COLOR00 = orange

        dc.w    $4007,$fffe        ; wait for line $40
        dc.w    $0180,$0ff0        ; COLOR00 = yellow

        dc.w    $6007,$fffe        ; wait for line $60
        dc.w    $0180,$00f0        ; COLOR00 = green

        dc.w    $8007,$fffe        ; wait for line $80
        dc.w    $0180,$00ff        ; COLOR00 = cyan

        dc.w    $a007,$fffe        ; wait for line $a0
        dc.w    $0180,$00f         ; COLOR00 = blue

        dc.w    $c007,$fffe        ; wait for line $c0
        dc.w    $0180,$f0f         ; COLOR00 = purple

        dc.w    $ffff,$fffe        ; end of copper list

CLend:

CLsize = CLend-CLstart

end
;End of program
