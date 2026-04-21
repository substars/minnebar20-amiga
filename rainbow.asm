        SECTION code,CODE

start:
        ; Release display from OS before taking over hardware
        move.l  4.w,a6
        lea     gfxname(pc),a1
        moveq   #0,d0
        jsr     -552(a6)            ; OpenLibrary("graphics.library", 0)
        tst.l   d0
        beq.s   .takeover           ; bare metal — skip straight to hardware
        move.l  d0,a6
        sub.l   a1,a1
        jsr     -222(a6)            ; LoadView(NULL)
        jsr     -270(a6)            ; WaitTOF
        jsr     -270(a6)            ; WaitTOF

.takeover:
        ; Take over the hardware - disable OS
        move.w  #$7fff,$dff09a     ; disable all interrupts (INTENA)
        move.w  #$7fff,$dff096     ; disable all DMA (DMACON)

        ; Enable Copper DMA only
        move.w  #$8280,$dff096     ; DMACON - set DMAEN + COPEN

        ; Set up display
        move.w  #$0200,$dff100     ; BPLCON0 - no bitplanes, color burst enabled
        move.w  #$0000,$dff102     ; BPLCON1
        move.w  #$0000,$dff104     ; BPLCON2
        move.w  #$0081,$dff08e     ; DIWSTRT - display window start
        move.w  #$00c1,$dff090     ; DIWSTOP - display window stop
        move.w  #$0038,$dff092     ; DDFSTRT - data fetch start
        move.w  #$00d0,$dff094     ; DDFSTOP - data fetch stop

        ; Point Copper at our list
        move.l  #coplist,$dff080   ; COP1LC - Copper list pointer
        move.w  $dff088,d0         ; COP1JMP - start the Copper

        ; Hang forever - Copper does all the work
.loop:
        bra.s   .loop

gfxname:
        dc.b    "graphics.library",0
        EVEN

        SECTION data,DATA_C

coplist:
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