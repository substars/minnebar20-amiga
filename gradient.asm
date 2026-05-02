        SECTION code,CODE

start:
        move.l  4.w,a6
        jsr     -132(a6)            ; Forbid() — disable task switching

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
        move.w  #$8280,$dff096     ; DMAEN + COPEN

        move.w  #$0200,$dff100     ; BPLCON0 - no bitplanes, color burst on
        move.w  #$0000,$dff102     ; BPLCON1
        move.w  #$0000,$dff104     ; BPLCON2
        move.w  #$0081,$dff08e     ; DIWSTRT
        move.w  #$00c1,$dff090     ; DIWSTOP
        move.w  #$0038,$dff092     ; DDFSTRT
        move.w  #$00d0,$dff094     ; DDFSTOP

        move.l  #coplist,$dff080   ; COP1LC
        move.w  $dff088,d0         ; COP1JMP - start Copper

.loop:
        bra.s   .loop

gfxname:
        dc.b    "graphics.library",0
        EVEN

        SECTION data,DATA_C

coplist:
        ; Smooth rainbow gradient across ~150 scanlines (lines $30-$C6)
        ; Each step: 2 scanlines, one COLOR00 change
        ; Transitions: red→yellow→green→cyan→blue→violet

        ; Red to Yellow: R=F, G: $0→$F, B=0
        dc.w    $3007,$fffe  ;  line $30
        dc.w    $0180,$0F00
        dc.w    $3207,$fffe
        dc.w    $0180,$0F10
        dc.w    $3407,$fffe
        dc.w    $0180,$0F20
        dc.w    $3607,$fffe
        dc.w    $0180,$0F30
        dc.w    $3807,$fffe
        dc.w    $0180,$0F40
        dc.w    $3A07,$fffe
        dc.w    $0180,$0F50
        dc.w    $3C07,$fffe
        dc.w    $0180,$0F60
        dc.w    $3E07,$fffe
        dc.w    $0180,$0F70
        dc.w    $4007,$fffe
        dc.w    $0180,$0F80
        dc.w    $4207,$fffe
        dc.w    $0180,$0F90
        dc.w    $4407,$fffe
        dc.w    $0180,$0FA0
        dc.w    $4607,$fffe
        dc.w    $0180,$0FB0
        dc.w    $4807,$fffe
        dc.w    $0180,$0FC0
        dc.w    $4A07,$fffe
        dc.w    $0180,$0FD0
        dc.w    $4C07,$fffe
        dc.w    $0180,$0FE0
        dc.w    $4E07,$fffe
        dc.w    $0180,$0FF0

        ; Yellow to Green: R: $E→$0, G=F, B=0
        dc.w    $5007,$fffe  ; line $50
        dc.w    $0180,$0EF0
        dc.w    $5207,$fffe
        dc.w    $0180,$0DF0
        dc.w    $5407,$fffe
        dc.w    $0180,$0CF0
        dc.w    $5607,$fffe
        dc.w    $0180,$0BF0
        dc.w    $5807,$fffe
        dc.w    $0180,$0AF0
        dc.w    $5A07,$fffe
        dc.w    $0180,$09F0
        dc.w    $5C07,$fffe
        dc.w    $0180,$08F0
        dc.w    $5E07,$fffe
        dc.w    $0180,$07F0
        dc.w    $6007,$fffe
        dc.w    $0180,$06F0
        dc.w    $6207,$fffe
        dc.w    $0180,$05F0
        dc.w    $6407,$fffe
        dc.w    $0180,$04F0
        dc.w    $6607,$fffe
        dc.w    $0180,$03F0
        dc.w    $6807,$fffe
        dc.w    $0180,$02F0
        dc.w    $6A07,$fffe
        dc.w    $0180,$01F0
        dc.w    $6C07,$fffe
        dc.w    $0180,$00F0

        ; Green to Cyan: R=0, G=F, B: $1→$F
        dc.w    $6E07,$fffe  ; line $6E
        dc.w    $0180,$00F1
        dc.w    $7007,$fffe
        dc.w    $0180,$00F2
        dc.w    $7207,$fffe
        dc.w    $0180,$00F3
        dc.w    $7407,$fffe
        dc.w    $0180,$00F4
        dc.w    $7607,$fffe
        dc.w    $0180,$00F5
        dc.w    $7807,$fffe
        dc.w    $0180,$00F6
        dc.w    $7A07,$fffe
        dc.w    $0180,$00F7
        dc.w    $7C07,$fffe
        dc.w    $0180,$00F8
        dc.w    $7E07,$fffe
        dc.w    $0180,$00F9
        dc.w    $8007,$fffe
        dc.w    $0180,$00FA
        dc.w    $8207,$fffe
        dc.w    $0180,$00FB
        dc.w    $8407,$fffe
        dc.w    $0180,$00FC
        dc.w    $8607,$fffe
        dc.w    $0180,$00FD
        dc.w    $8807,$fffe
        dc.w    $0180,$00FE
        dc.w    $8A07,$fffe
        dc.w    $0180,$00FF

        ; Cyan to Blue: R=0, G: $E→$0, B=F
        dc.w    $8C07,$fffe  ; line $8C
        dc.w    $0180,$00EF
        dc.w    $8E07,$fffe
        dc.w    $0180,$00DF
        dc.w    $9007,$fffe
        dc.w    $0180,$00CF
        dc.w    $9207,$fffe
        dc.w    $0180,$00BF
        dc.w    $9407,$fffe
        dc.w    $0180,$00AF
        dc.w    $9607,$fffe
        dc.w    $0180,$009F
        dc.w    $9807,$fffe
        dc.w    $0180,$008F
        dc.w    $9A07,$fffe
        dc.w    $0180,$007F
        dc.w    $9C07,$fffe
        dc.w    $0180,$006F
        dc.w    $9E07,$fffe
        dc.w    $0180,$005F
        dc.w    $A007,$fffe
        dc.w    $0180,$004F
        dc.w    $A207,$fffe
        dc.w    $0180,$003F
        dc.w    $A407,$fffe
        dc.w    $0180,$002F
        dc.w    $A607,$fffe
        dc.w    $0180,$001F
        dc.w    $A807,$fffe
        dc.w    $0180,$000F

        ; Blue to Violet: R: $1→$F, G=0, B=F
        dc.w    $AA07,$fffe  ; line $AA
        dc.w    $0180,$010F
        dc.w    $AC07,$fffe
        dc.w    $0180,$020F
        dc.w    $AE07,$fffe
        dc.w    $0180,$030F
        dc.w    $B007,$fffe
        dc.w    $0180,$040F
        dc.w    $B207,$fffe
        dc.w    $0180,$050F
        dc.w    $B407,$fffe
        dc.w    $0180,$060F
        dc.w    $B607,$fffe
        dc.w    $0180,$070F
        dc.w    $B807,$fffe
        dc.w    $0180,$080F
        dc.w    $BA07,$fffe
        dc.w    $0180,$090F
        dc.w    $BC07,$fffe
        dc.w    $0180,$0A0F
        dc.w    $BE07,$fffe
        dc.w    $0180,$0B0F
        dc.w    $C007,$fffe
        dc.w    $0180,$0C0F
        dc.w    $C207,$fffe
        dc.w    $0180,$0D0F
        dc.w    $C407,$fffe
        dc.w    $0180,$0E0F
        dc.w    $C607,$fffe
        dc.w    $0180,$0F0F

        dc.w    $ffff,$fffe        ; end of copper list
