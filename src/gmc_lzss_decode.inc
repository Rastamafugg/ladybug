; Shared exact-length LZSS token loop. U = source, Y = destination.
; Caller supplies BOOT_SRC_END, BOOT_DEST_END and the completion/failure labels.
dgs_flags
        cmpy    BOOT_DEST_END
        beq     dgs_stream_done
        cmpu    BOOT_SRC_END
        lbhs    loader_fail
        lda     ,u+
        sta     BOOT_LZ_FLAGS
        lda     #8
        sta     BOOT_LZ_BITS
dgs_token
        lsr     BOOT_LZ_FLAGS
        bcc     dgs_match
        cmpu    BOOT_SRC_END
        lbhs    loader_fail
        lda     ,u+
        sta     ,y+
        bra     dgs_next
dgs_match
        cmpu    BOOT_SRC_END
        lbhs    loader_fail
        ldd     ,u++
        pshs    b
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        cmpd    #0
        lbeq    loader_fail
        std     BOOT_LZ_OFFSET
        tfr     y,d
        subd    BOOT_LZ_OFFSET
        tfr     d,x
        puls    b
        andb    #$0F
        addb    #3
dgs_match_byte
        lda     ,x+
        sta     ,y+
        cmpy    BOOT_DEST_END
        bne     dgs_match_more
        cmpb    #1
        lbne    loader_fail
dgs_match_more
        decb
        bne     dgs_match_byte
dgs_next
        cmpy    BOOT_DEST_END
        lbhi    loader_fail
        beq     dgs_stream_done
        dec     BOOT_LZ_BITS
        bne     dgs_token
        bra     dgs_flags
