; Shared exact-length LZSS token loop. U = source, Y = destination.
; Caller supplies BOOT_SRC_END, BOOT_DEST_END and the completion/failure labels.

; A flag byte describes up to eight tokens. Test destination completion before fetching flags
; so a stream can end exactly at a token-group boundary.

; === Subroutine ===
; Name: dgs_flags
; Type: Subroutine
; Category: Compression
; Summary: Decode one exact-length LZSS stream using flags consumed least significant bit first.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: U = source, Y = destination, DP = $02. BOOT_SRC_END and BOOT_DEST_END are exclusive.
; Returns: Branches to dgs_stream_done or loader_fail.
; Clobbers: A, B, X, Y, U, CC
; Reads: Packed flags, literals, back-reference bytes and prior output.
; Writes: Expanded output and LZSS scratch.
; Side effects: The enclosing completion path checks exact source exhaustion and advances its descriptor.
; Invariants: Distance is a nonzero 12-bit value and the low four bits encode length minus three.
; Other entry points: None
; === End ===
dgs_flags
        cmpy    BOOT_DEST_END     ; Check completion before reading another flag byte.
        beq     dgs_stream_done   ; Branch on zero/equality to validate stream completion.
        cmpu    BOOT_SRC_END      ; Check whether the flag byte is still inside the packed span.
        lbhs    loader_fail       ; Branch if unsigned at or above to halt the boot with proof cleared.
        lda     ,u+               ; Read the new group of eight flags.
        sta     BOOT_LZ_FLAGS     ; Write A to the packed token flags.
        lda     #8                ; Load A with 8.
        sta     BOOT_LZ_BITS      ; Write A to the remaining flags in this group.
dgs_token
        lsr     BOOT_LZ_FLAGS     ; Shift the least significant token flag into carry.
        bcc     dgs_match         ; Branch if carry is clear to decode a history reference.
        cmpu    BOOT_SRC_END      ; Compare U with the exclusive input endpoint.
        lbhs    loader_fail       ; Branch if unsigned at or above to halt the boot with proof cleared.
        lda     ,u+               ; Read the one-byte literal.
        sta     ,y+               ; Write the literal and advance the output cursor.
        bra     dgs_next          ; Continue at dgs_next.

; Split the 16-bit token into the 12-bit distance and a four-bit length field. Keep the
; original low byte on the stack until the distance has been used to form X.
dgs_match
        cmpu    BOOT_SRC_END      ; Compare U with the exclusive input endpoint.
        lbhs    loader_fail       ; Branch if unsigned at or above to halt the boot with proof cleared.
        ldd     ,u++              ; Read the big-endian distance and length token.
        pshs    b                 ; Keep the packed length nibble while shifting D.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        cmpd    #0                ; Compare D with 0.
        lbeq    loader_fail       ; Branch on zero/equality to halt the boot with proof cleared.
        std     BOOT_LZ_OFFSET    ; Write D to the match distance.
        tfr     y,d               ; Copy Y into D.
        subd    BOOT_LZ_OFFSET    ; Subtract the history distance from the current destination.
        tfr     d,x               ; Use X as the match read cursor.
        puls    b                 ; Restore B.
        andb    #$0F              ; Keep only the length-minus-three field from the original low byte.
        addb    #3                ; Decode the match length in bytes.

; Read from the already-expanded window. Advancing both pointers allows a short match to
; repeat a pattern into newly decoded bytes.
dgs_match_byte
        lda     ,x+               ; Read the next history byte, including overlapping output when needed.
        sta     ,y+               ; Append the matched byte and advance Y.
        cmpy    BOOT_DEST_END     ; Compare Y with the exclusive output endpoint.
        bne     dgs_match_more    ; Branch on nonzero/inequality to advance the match count.
        cmpb    #1                ; At the destination end only the final match byte may remain.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
dgs_match_more
        decb                      ; Consume one byte of the decoded match length.
        bne     dgs_match_byte    ; Branch on nonzero/inequality to dgs_match_byte.
dgs_next
        cmpy    BOOT_DEST_END     ; Compare Y with the exclusive output endpoint.
        lbhi    loader_fail       ; Reject output past the declared destination endpoint.
        beq     dgs_stream_done   ; Branch on zero/equality to validate stream completion.
        dec     BOOT_LZ_BITS      ; Decrement the remaining flags in this group.
        bne     dgs_token         ; Interpret another bit while the current flag group has tokens left.
        bra     dgs_flags         ; Reload a flag byte after using all eight bits.
