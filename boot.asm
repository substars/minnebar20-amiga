    org     $600            ; Amiga ROM loads bootblock here
    dc.b    "DOS",0         ; Bootblock ID
    dc.l    0               ; Checksum placeholder
    dc.l    880             ; Root block

boot_code:
    ;--- PUT MY CODE HERE ---
    rts

    dcb.b   ($600+1024)-*,0 ; Pad to exactly 1024 bytes
