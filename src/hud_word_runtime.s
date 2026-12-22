; DOC-002 source-contract mirror contract hesp_destination profile=render: Select the active player's framebuffer field destination.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror contract hud_word_paint profile=render: Paint the selected SPECIAL/EXTRA row fully or repaint one changed letter column.
; DOC-002 source-contract mirror contract dwph_paint_word profile=render: Recolor one generated word row from its owner bits, using the requested column when nonzero.
; DOC-002 source-contract mirror contract hud_entry_score_paint profile=render: Recolor the selected BACK player label and score using the ink pen in B.
; DOC-002 source-contract mirror contract repaint_entry_score_rows profile=render: Set the ink pen in eight rows of a BACK HUD field while preserving its glyph pixels.
; DOC-002 source-contract mirror ends.

        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_hud_layout.inc"
        include "ladybug_runtime_symbols.inc"
        include "ladybug_text_colours.inc"
        include "two_player.inc"

SPECIAL_BITS equ $003C
EXTRA_BITS equ $003D

PRES_SCREEN equ $00A6
RENDER_FLAGS equ $007F
FB_BACK_ID equ $0090
RF_HUD equ $02
RF_STAGE equ $40
HUD_P1_SPECIAL_BITS equ $02A6
HUD_P1_EXTRA_BITS equ $02A7
HUD_X equ $0027
HUD_Y equ $0028
HUD_COLOR equ $0029
HUD_BYTE equ $002A
HUD_COUNT equ $002B
HUD_BCD_BYTE equ $002D
HUD_BCD_COUNT equ $002E

        org     $0000

; Fixed page-$3D entries at $BF00 and $BF02.
hud_word_paint
        bra     hwp_begin
hud_entry_score_paint
        lbra    hesp_begin

hwp_begin
        pshs    a,b
        lda     ,s              ; PSHS A,B leaves A (the group mask) at 0,S
        bita    #PRESENTATION_HUD_DRAW_SPECIAL
        beq     hwp_extra
        lda     PRES_SCREEN
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS
        beq     hwp_special_inactive
        lda     SPECIAL_BITS
        bra     hwp_special_ready
hwp_special_inactive
        clra
hwp_special_ready
        sta     HUD_BCD_BYTE
        ldd     #(PRESENTATION_HUD_SPECIAL_PROGRESS_X*256+PRESENTATION_HUD_SPECIAL_PROGRESS_Y)
        std     HUD_X
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_WIDTH
        sta     HUD_COUNT
        lda     #TEXT_SPECIAL
        sta     HUD_COLOR
        bsr     dwph_paint_word
hwp_extra
        lda     ,s
        bita    #PRESENTATION_HUD_DRAW_EXTRA
        beq     hwp_done
        lda     PRES_SCREEN
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS
        beq     hwp_extra_inactive
        lda     EXTRA_BITS
        bra     hwp_extra_ready
hwp_extra_inactive
        clra
hwp_extra_ready
        sta     HUD_BCD_BYTE
        ldd     #(PRESENTATION_HUD_EXTRA_PROGRESS_X*256+PRESENTATION_HUD_EXTRA_PROGRESS_Y)
        std     HUD_X
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_WIDTH
        sta     HUD_COUNT
        lda     #TEXT_EXTRA
        sta     HUD_COLOR
        bsr     dwph_paint_word
hwp_done
        leas    2,s
        rts

dwph_paint_word
        lda     3,s             ; B follows A at 1,S; BSR return address adds two bytes
        sta     HUD_BYTE
        lda     HUD_COLOR       ; retain active color across tile drawing
        sta     HUD_BCD_COUNT
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE
        sta     HUD_COLOR
        lda     HUD_BYTE
        beq     dwph_full_row
        cmpa    HUD_COUNT
        bhi     dwph_paint_done
        deca
        adda    HUD_X
        sta     HUD_X
        lda     HUD_BYTE
        deca
        beq     dwph_selected_bit
dwph_shift_to_column
        lsr     HUD_BCD_BYTE
        deca
        bne     dwph_shift_to_column
dwph_selected_bit
        lsr     HUD_BCD_BYTE
        bcc     dwph_selected_paint
        lda     HUD_BCD_COUNT
        sta     HUD_COLOR
dwph_selected_paint
        jsr     draw_recolored_map_tile
        rts
dwph_full_row
dwph_full_loop
        lsr     HUD_BCD_BYTE
        bcc     dwph_full_inactive
        lda     HUD_BCD_COUNT
        sta     HUD_COLOR
        bra     dwph_full_paint
dwph_full_inactive
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE
        sta     HUD_COLOR
dwph_full_paint
        jsr     draw_recolored_map_tile
        inc     HUD_X
        dec     HUD_COUNT
        bne     dwph_full_loop
dwph_paint_done
        rts

; B is the selected pen. A stage/score repaint can invalidate the last pen
; even within the same flash phase.
hesp_begin
        ldx     #HUD_ENTRY_SCORE_PENS
        lda     FB_BACK_ID
        leax    a,x
        cmpb    ,x
        bne     hesp_repaint
        lda     RENDER_FLAGS
        bita    #RF_STAGE|RF_HUD
        beq     hesp_done
hesp_repaint
        stb     ,x
        stb     HUD_COLOR
        lda     #$11
        mul
        stb     HUD_BYTE
        ldx     #PRESENTATION_HUD_P1_LABEL_DST
        bsr     hesp_destination
        ldb     #PRESENTATION_HUD_P1_LABEL_WIDTH*4
        bsr     repaint_entry_score_rows
        ldx     #PRESENTATION_HUD_P1_SCORE_DST
        bsr     hesp_destination
        ldb     #PRESENTATION_HUD_P1_SCORE_WIDTH*4
        bra     repaint_entry_score_rows
hesp_done
        rts
hesp_destination
        tst     ACTIVE_PLAYER
        beq     hesp_done
        leax    PRESENTATION_HUD_P2_LABEL_DST-PRESENTATION_HUD_P1_LABEL_DST,x
        rts

; X is the field start, B its row width in bytes. Zero nibbles are blank.
repaint_entry_score_rows
        ldy     #8
resr_row
        pshs    b,x
resr_byte
        lda     ,x
        beq     resr_next
        bita    #$F0
        beq     resr_low
        bita    #$0F
        beq     resr_high
        lda     HUD_BYTE
        bra     resr_store
resr_high
        lda     HUD_BYTE
        anda    #$F0
        bra     resr_store
resr_low
        lda     HUD_COLOR
resr_store
        sta     ,x
resr_next
        leax    1,x
        decb
        bne     resr_byte
        puls    b,x
        leax    160,x
        leay    -1,y
        bne     resr_row
        rts

hud_word_paint_end
