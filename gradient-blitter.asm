        SECTION code,CODE

; Each frame, the blitter stride-copies 76 colors from a cycling offset into
; the copper list's color slots. BLTDMOD=6 skips the WAIT word and register
; address between each color entry, so only the color values are patched.

NCOLS   EQU 76

start:
        move.l  4.w,a6
        jsr     -132(a6)            ; Forbid()

        lea     gfxname(pc),a1
        moveq   #0,d0
        jsr     -552(a6)            ; OpenLibrary("graphics.library", 0)
        beq.s   .takeover
        move.l  d0,a6
        sub.l   a1,a1
        jsr     -222(a6)            ; LoadView(NULL)
        jsr     -270(a6)            ; WaitTOF
        jsr     -270(a6)            ; WaitTOF

.takeover:
        move.w  #$7fff,$dff096     ; disable all DMA
        move.w  #$82c0,$dff096     ; then enable it: DMAEN + COPEN + BLTEN

        move.w  #$0200,$dff100     ; BPLCON0 - no bitplanes, color burst on
        move.w  #$0000,$dff102
        move.w  #$0000,$dff104
        move.w  #$0081,$dff08e     ; DIWSTRT
        move.w  #$00c1,$dff090     ; DIWSTOP
        move.w  #$0038,$dff092     ; DDFSTRT
        move.w  #$00d0,$dff094     ; DDFSTOP

        move.l  #coplist,$dff080   ; COP1LC
        move.w  $dff088,d0         ; COP1JMP - start Copper

        clr.w   anim_offset

.mainloop:
        ; Wait for a non-zero scanline so we don't catch line 0 twice
.novbl: move.w  $dff006,d0
        lsr.w   #8,d0
        beq.s   .novbl
        ; Wait for scanline 0 (start of new frame)
.vbl:   move.w  $dff006,d0
        lsr.w   #8,d0              ; VHPOSR bits 15-8 = scanline; shift down to low byte
        bne.s   .vbl

        ; Wait for blitter to be free
.bwait: btst    #6,$dff002
        bne.s   .bwait

        ; Compute source pointer: color_table + anim_offset*2
        move.w  anim_offset,d0
        add.w   d0,d0               ; word index → byte offset
        lea     color_table,a0
        add.l   d0,a0

        ; source ptr - where the blitter reads from
        move.l  a0,d0
        move.w  d0,$dff052          ; BLTAPTL
        swap    d0
        move.w  d0,$dff050          ; BLTAPTH

        ; dest ptr - where blitter writes to
        lea     coplist+6,a0        ; first color value word in copper list
        move.l  a0,d0
        move.w  d0,$dff056          ; BLTDPTL
        swap    d0
        move.w  d0,$dff054          ; BLTDPTH

        ; Configure the blit: straight A→D copy, no shift, no B or C channels.
        ; The minterm $F0 means D gets written when A=1, cleared when A=0 — i.e. D=A.
        move.w  #$09f0,$dff040      ; BLTCON0: USE_A|USE_D, shift=0, minterm D=A
        move.w  #$0000,$dff042      ; BLTCON1: ascending addresses, no line/fill mode
        ; Edge masks: $ffff on both ends means no bits are clipped at row boundaries.
        ; With a 1-word-wide blit every row is both first and last, so these must be $ffff.
        move.w  #$ffff,$dff044      ; BLTAFWM: first-word mask — all bits pass
        move.w  #$ffff,$dff046      ; BLTALWM: last-word mask — all bits pass
        ; Modulos are added to each channel's pointer after every row.
        ; Source (A) is a flat array so no skipping needed.
        ; Destination (D) must skip 6 bytes after each word written: 2 bytes for the
        ; WAIT second word ($fffe) and 4 bytes for the register address ($0180) and
        ; the next WAIT first word, landing exactly on the next color value slot.
        move.w  #0,$dff064          ; BLTAMOD: source is contiguous, no skip
        move.w  #6,$dff066          ; BLTDMOD: skip to next copper color slot
        move.w  #(NCOLS<<6)|1,$dff058  ; BLTSIZE: 76 rows × 1 word — starts blit

        ; Advance the gradient cycle offset
        move.w  anim_offset,d0
        addq.w  #1,d0
        cmp.w   #NCOLS,d0            ; have we gotten to 76?          
        blt.s   .noclamp             ; no, keep incremented value
        clr.w   d0                   ; yes, start over at zero
.noclamp:
        move.w  d0,anim_offset

        bra.w   .mainloop

gfxname:
        dc.b    "graphics.library",0
        EVEN

        SECTION data,DATA_C

anim_offset:
        dc.w    0

; Copper list: WAIT + MOVE pairs across scanlines $30–$C6.
; Color words (offset +6 in each 8-byte entry) are patched by the blitter
; each frame. Initial value $0000 = black until first blit fires.
coplist:
        ; WAIT until scanline #30 (48), and MOVE black to the COLOR00 register
        ; blitter will patch in different colors after each copperlist run
        dc.w    $3007,$fffe, $0180,$0000  
        dc.w    $3207,$fffe, $0180,$0000
        dc.w    $3407,$fffe, $0180,$0000
        dc.w    $3607,$fffe, $0180,$0000
        dc.w    $3807,$fffe, $0180,$0000
        dc.w    $3a07,$fffe, $0180,$0000
        dc.w    $3c07,$fffe, $0180,$0000
        dc.w    $3e07,$fffe, $0180,$0000
        dc.w    $4007,$fffe, $0180,$0000
        dc.w    $4207,$fffe, $0180,$0000
        dc.w    $4407,$fffe, $0180,$0000
        dc.w    $4607,$fffe, $0180,$0000
        dc.w    $4807,$fffe, $0180,$0000
        dc.w    $4a07,$fffe, $0180,$0000
        dc.w    $4c07,$fffe, $0180,$0000
        dc.w    $4e07,$fffe, $0180,$0000
        dc.w    $5007,$fffe, $0180,$0000
        dc.w    $5207,$fffe, $0180,$0000
        dc.w    $5407,$fffe, $0180,$0000
        dc.w    $5607,$fffe, $0180,$0000
        dc.w    $5807,$fffe, $0180,$0000
        dc.w    $5a07,$fffe, $0180,$0000
        dc.w    $5c07,$fffe, $0180,$0000
        dc.w    $5e07,$fffe, $0180,$0000
        dc.w    $6007,$fffe, $0180,$0000
        dc.w    $6207,$fffe, $0180,$0000
        dc.w    $6407,$fffe, $0180,$0000
        dc.w    $6607,$fffe, $0180,$0000
        dc.w    $6807,$fffe, $0180,$0000
        dc.w    $6a07,$fffe, $0180,$0000
        dc.w    $6c07,$fffe, $0180,$0000
        dc.w    $6e07,$fffe, $0180,$0000
        dc.w    $7007,$fffe, $0180,$0000
        dc.w    $7207,$fffe, $0180,$0000
        dc.w    $7407,$fffe, $0180,$0000
        dc.w    $7607,$fffe, $0180,$0000
        dc.w    $7807,$fffe, $0180,$0000
        dc.w    $7a07,$fffe, $0180,$0000
        dc.w    $7c07,$fffe, $0180,$0000
        dc.w    $7e07,$fffe, $0180,$0000
        dc.w    $8007,$fffe, $0180,$0000
        dc.w    $8207,$fffe, $0180,$0000
        dc.w    $8407,$fffe, $0180,$0000
        dc.w    $8607,$fffe, $0180,$0000
        dc.w    $8807,$fffe, $0180,$0000
        dc.w    $8a07,$fffe, $0180,$0000
        dc.w    $8c07,$fffe, $0180,$0000
        dc.w    $8e07,$fffe, $0180,$0000
        dc.w    $9007,$fffe, $0180,$0000
        dc.w    $9207,$fffe, $0180,$0000
        dc.w    $9407,$fffe, $0180,$0000
        dc.w    $9607,$fffe, $0180,$0000
        dc.w    $9807,$fffe, $0180,$0000
        dc.w    $9a07,$fffe, $0180,$0000
        dc.w    $9c07,$fffe, $0180,$0000
        dc.w    $9e07,$fffe, $0180,$0000
        dc.w    $a007,$fffe, $0180,$0000
        dc.w    $a207,$fffe, $0180,$0000
        dc.w    $a407,$fffe, $0180,$0000
        dc.w    $a607,$fffe, $0180,$0000
        dc.w    $a807,$fffe, $0180,$0000
        dc.w    $aa07,$fffe, $0180,$0000
        dc.w    $ac07,$fffe, $0180,$0000
        dc.w    $ae07,$fffe, $0180,$0000
        dc.w    $b007,$fffe, $0180,$0000
        dc.w    $b207,$fffe, $0180,$0000
        dc.w    $b407,$fffe, $0180,$0000
        dc.w    $b607,$fffe, $0180,$0000
        dc.w    $b807,$fffe, $0180,$0000
        dc.w    $ba07,$fffe, $0180,$0000
        dc.w    $bc07,$fffe, $0180,$0000
        dc.w    $be07,$fffe, $0180,$0000
        dc.w    $c007,$fffe, $0180,$0000
        dc.w    $c207,$fffe, $0180,$0000
        dc.w    $c407,$fffe, $0180,$0000
        dc.w    $c607,$fffe, $0180,$0000
        dc.w    $ffff,$fffe

; 76 gradient colors duplicated for cyclic blitter read.
; For offset N (0–75), the blitter reads words N through N+75,
; requiring up to word index 150. Table has 152 entries (0–151).
color_table:
        ; Red → Yellow  (R=F, G: $0→$F, B=0)
        dc.w    $0f00,$0f10,$0f20,$0f30,$0f40,$0f50,$0f60,$0f70
        dc.w    $0f80,$0f90,$0fa0,$0fb0,$0fc0,$0fd0,$0fe0,$0ff0
        ; Yellow → Green  (G=F, B=0, R: $E→$0)
        dc.w    $0ef0,$0df0,$0cf0,$0bf0,$0af0,$09f0,$08f0,$07f0
        dc.w    $06f0,$05f0,$04f0,$03f0,$02f0,$01f0,$00f0
        ; Green → Cyan  (R=0, G=F, B: $1→$F)
        dc.w    $00f1,$00f2,$00f3,$00f4,$00f5,$00f6,$00f7
        dc.w    $00f8,$00f9,$00fa,$00fb,$00fc,$00fd,$00fe,$00ff
        ; Cyan → Blue  (R=0, B=F, G: $E→$0)
        dc.w    $00ef,$00df,$00cf,$00bf,$00af,$009f,$008f,$007f
        dc.w    $006f,$005f,$004f,$003f,$002f,$001f,$000f
        ; Blue → Violet  (G=0, B=F, R: $1→$F)
        dc.w    $010f,$020f,$030f,$040f,$050f,$060f,$070f
        dc.w    $080f,$090f,$0a0f,$0b0f,$0c0f,$0d0f,$0e0f,$0f0f
        ; --- duplicate for wraparound ---
        dc.w    $0f00,$0f10,$0f20,$0f30,$0f40,$0f50,$0f60,$0f70
        dc.w    $0f80,$0f90,$0fa0,$0fb0,$0fc0,$0fd0,$0fe0,$0ff0
        dc.w    $0ef0,$0df0,$0cf0,$0bf0,$0af0,$09f0,$08f0,$07f0
        dc.w    $06f0,$05f0,$04f0,$03f0,$02f0,$01f0,$00f0
        dc.w    $00f1,$00f2,$00f3,$00f4,$00f5,$00f6,$00f7
        dc.w    $00f8,$00f9,$00fa,$00fb,$00fc,$00fd,$00fe,$00ff
        dc.w    $00ef,$00df,$00cf,$00bf,$00af,$009f,$008f,$007f
        dc.w    $006f,$005f,$004f,$003f,$002f,$001f,$000f
        dc.w    $010f,$020f,$030f,$040f,$050f,$060f,$070f
        dc.w    $080f,$090f,$0a0f,$0b0f,$0c0f,$0d0f,$0e0f,$0f0f
