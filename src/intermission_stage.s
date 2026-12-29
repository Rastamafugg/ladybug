
        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_intermission_stage.inc"

        org     INTERMISSION_STAGE_ENTRY

; The stage stub runs from the staged bank while the low overlay copy is in progress. The
; last jump targets the second three-byte entry in the copied image, preserving the caller's
; return address.
;
; === Subroutine ===
; Name: intermission_stage_entry
; Type: Subroutine
; Category: copy
; Summary: Copy the staged intermission image into its low-RAM execution slot and tail-enter its dispatcher.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: PAR5=$24, with the staged image and generated positive byte count valid.
; Returns: Jumps to $0303; the dispatcher returns to the original caller.
; Clobbers: A, X, Y, U and CC during copy; dispatcher can clobber B.
; Reads: INTERMISSION_RUNTIME_BYTES starting at INTERMISSION_RUNTIME_STAGE_ADDR.
; Writes: The copied image starting at $0300.
; Side effects: Displaces the previous low-RAM phase owner.
; Invariants: The source page stays mapped during the copy; the low dispatcher restores it.
; Other entry points: None
; === End ===
intermission_stage_entry
        ldx     #INTERMISSION_RUNTIME_STAGE_ADDR ; Point X at intermission runtime stage addr.
        ldu     #$0300           ; Use $0300 in U.
        ldy     #INTERMISSION_RUNTIME_BYTES ; Point Y at intermission runtime bytes.
ise_copy
        lda     ,x+              ; Fetch a staged image byte and advance the source.
        sta     ,u+              ; Write the byte to the low-RAM overlay and advance its destination.
        leay    -1,y             ; Decrement the generated copy count, setting Z on the last byte.
        bne     ise_copy         ; While -1,y is nonzero, copy another staged byte.
        jmp     $0303            ; Tail-jump to the copied stage dispatcher at the second overlay entry.
intermission_stage_end
