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

; === Variable ===
; Name: SPECIAL_BITS
; Type: Variable
; Category: Rendering
; Summary: Held SPECIAL letters as a low-to-high progress mask.
; Deep dive: scores-turns-and-pause
; Reads: hud_word_paint.
; Writes: Gameplay letter collection.
; Side effects: None
; Invariants: Bit zero selects the leftmost letter.
; === End ===
SPECIAL_BITS equ $003C

; === Variable ===
; Name: EXTRA_BITS
; Type: Variable
; Category: Rendering
; Summary: Held EXTRA letters as a low-to-high progress mask.
; Deep dive: scores-turns-and-pause
; Reads: hud_word_paint.
; Writes: Gameplay letter collection.
; Side effects: None
; Invariants: Bit zero selects the leftmost letter.
; === End ===
EXTRA_BITS equ $003D

PRES_SCREEN equ $00A6
RENDER_FLAGS equ $007F
FB_BACK_ID equ $0090
RF_HUD equ $02
RF_STAGE equ $40
HUD_P1_SPECIAL_BITS equ $02A6
HUD_P1_EXTRA_BITS equ $02A7

; === Workspace ===
; Name: HUD_X
; Type: Workspace
; Category: Rendering
; Summary: Adjacent tile X/Y cursor bytes in direct-page HUD scratch.
; Deep dive: scores-turns-and-pause
; Reads: Word painters and tile helper.
; Writes: Word painters and tile helper.
; Side effects: None
; Invariants: A word store sets X and Y together in big-endian order.
; === End ===
HUD_X equ $0027
HUD_Y equ $0028

; === Variable ===
; Name: HUD_COLOR
; Type: Variable
; Category: Rendering
; Summary: Current four-bit ink pen used by the shared HUD drawing path.
; Deep dive: scores-turns-and-pause
; Reads: HUD renderer and nibble repaint loop.
; Writes: HUD caller and renderer.
; Side effects: None
; Invariants: The pen is kept separate from the packed two-pixel copy.
; === End ===
HUD_COLOR equ $0029

; === Variable ===
; Name: HUD_BYTE
; Type: Variable
; Category: Rendering
; Summary: Scratch byte reused for a column selector or a duplicated pixel pen.
; Deep dive: scores-turns-and-pause
; Reads: Word and entry score painters.
; Writes: Word and entry score painters.
; Side effects: None
; Invariants: Its interpretation is local to the current paint path.
; === End ===
HUD_BYTE equ $002A

; === Variable ===
; Name: HUD_COUNT
; Type: Variable
; Category: Rendering
; Summary: Selected word's tile width or remaining full-row tile count.
; Deep dive: scores-turns-and-pause
; Reads: dwph_paint_word.
; Writes: Word setup and dwph_paint_word.
; Side effects: None
; Invariants: A one-based column is valid only up to the configured width.
; === End ===
HUD_COUNT equ $002B

; === Variable ===
; Name: HUD_BCD_BYTE
; Type: Variable
; Category: Rendering
; Summary: Scratch holding the shifting progress mask for the current word.
; Deep dive: scores-turns-and-pause
; Reads: dwph_paint_word.
; Writes: Word setup and dwph_paint_word.
; Side effects: None
; Invariants: One shift supplies the next letter's state in carry.
; === End ===
HUD_BCD_BYTE equ $002D

; === Variable ===
; Name: HUD_BCD_COUNT
; Type: Variable
; Category: Rendering
; Summary: Saved active pen while drawing alternating active and inactive tiles.
; Deep dive: scores-turns-and-pause
; Reads: dwph_paint_word.
; Writes: dwph_paint_word.
; Side effects: None
; Invariants: Retains the authored active pen across calls to the tile helper.
; === End ===
HUD_BCD_COUNT equ $002E

        org     $0000

; Fixed page-$3D entries at $BF00 and $BF02.

; === Subroutine ===
; Name: hud_word_paint
; Type: Subroutine
; Category: Rendering
; Summary: Paint SPECIAL and EXTRA progress rows or one changed letter column.
; Deep dive: scores-turns-and-pause
; Arguments: A = word group mask, B = 0 for a full row or a one-based column.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Current screen, SPECIAL_BITS, EXTRA_BITS and generated geometry.
; Writes: HUD scratch and selected BACK pixels.
; Side effects: Instructions displays both words with inactive pens.
; Invariants: The two fixed entry addresses must retain offsets 0 and 2.
; Other entry points: None
; === End ===
hud_word_paint
        bra     hwp_begin         ; Continue at hwp_begin.

; === Subroutine ===
; Name: hud_entry_score_paint
; Type: Subroutine
; Category: Rendering
; Summary: Flash the active player's score and rank label using the requested ink.
; Deep dive: scores-turns-and-pause
; Arguments: B = ink pen nibble, BACK mapped by the caller.
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: BACK identity, cached pens, render flags, active player and glyph pixels.
; Writes: Per-BACK pen cache, HUD scratch and both active fields.
; Side effects: An underlying HUD or stage repaint forces recoloring even with the same pen.
; Invariants: Blank pixel nibbles stay zero.
; Other entry points: None
; === End ===
hud_entry_score_paint
        lbra    hesp_begin        ; Continue at hesp_begin.

; The group mask and column selector stay on the stack while the two word rows borrow the
; same HUD scratch.
hwp_begin
        pshs    a,b               ; Stack A,B.
        lda     ,s              ; PSHS A,B leaves A (the group mask) at 0,S
        bita    #PRESENTATION_HUD_DRAW_SPECIAL ; Test A against PRESENTATION_HUD_DRAW_SPECIAL.
        beq     hwp_extra         ; Branch on zero/equality to hwp_extra.
        lda     PRES_SCREEN       ; Load A with the current screen ID.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with PRESENTATION_MAP_INSTRUCTIONS.
        beq     hwp_special_inactive ; Branch on zero/equality to hwp_special_inactive.
        lda     SPECIAL_BITS      ; Load A with the SPECIAL progress mask.
        bra     hwp_special_ready ; Continue at hwp_special_ready.
hwp_special_inactive
        clra                      ; Zero A.
hwp_special_ready
        sta     HUD_BCD_BYTE      ; Write A to the shifting word progress mask.
        ldd     #(PRESENTATION_HUD_SPECIAL_PROGRESS_X*256+PRESENTATION_HUD_SPECIAL_PROGRESS_Y) ; Load D with (PRESENTATION_HUD_SPECIAL_PROGRESS_X*256+PRESENTATION_HUD_SPECIAL_PROGRESS_Y).
        std     HUD_X             ; Write D to the HUD tile cursor X position.
        lda     #PRESENTATION_HUD_SPECIAL_PROGRESS_WIDTH ; Load A with PRESENTATION_HUD_SPECIAL_PROGRESS_WIDTH.
        sta     HUD_COUNT         ; Write A to the remaining HUD tile count.
        lda     #TEXT_SPECIAL     ; Load A with TEXT_SPECIAL.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
        bsr     dwph_paint_word   ; Apply one word's progress mask to the requested tiles.
hwp_extra
        lda     ,s                ; Load A with the field addressed by S.
        bita    #PRESENTATION_HUD_DRAW_EXTRA ; Test A against PRESENTATION_HUD_DRAW_EXTRA.
        beq     hwp_done          ; Branch on zero/equality to discard the saved selectors and return.
        lda     PRES_SCREEN       ; Load A with the current screen ID.
        cmpa    #PRESENTATION_MAP_INSTRUCTIONS ; Compare A with PRESENTATION_MAP_INSTRUCTIONS.
        beq     hwp_extra_inactive ; Branch on zero/equality to hwp_extra_inactive.
        lda     EXTRA_BITS        ; Load A with the EXTRA progress mask.
        bra     hwp_extra_ready   ; Continue at hwp_extra_ready.
hwp_extra_inactive
        clra                      ; Zero A.
hwp_extra_ready
        sta     HUD_BCD_BYTE      ; Write A to the shifting word progress mask.
        ldd     #(PRESENTATION_HUD_EXTRA_PROGRESS_X*256+PRESENTATION_HUD_EXTRA_PROGRESS_Y) ; Load D with (PRESENTATION_HUD_EXTRA_PROGRESS_X*256+PRESENTATION_HUD_EXTRA_PROGRESS_Y).
        std     HUD_X             ; Write D to the HUD tile cursor X position.
        lda     #PRESENTATION_HUD_EXTRA_PROGRESS_WIDTH ; Load A with PRESENTATION_HUD_EXTRA_PROGRESS_WIDTH.
        sta     HUD_COUNT         ; Write A to the remaining HUD tile count.
        lda     #TEXT_EXTRA       ; Load A with TEXT_EXTRA.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
        bsr     dwph_paint_word   ; Apply one word's progress mask to the requested tiles.
hwp_done
        leas    2,s               ; Discard 2 stack bytes.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: dwph_paint_word
; Type: Subroutine
; Category: Rendering
; Summary: Apply one word's progress mask to the requested tiles.
; Deep dive: scores-turns-and-pause
; Arguments: Caller saved selector B at 3,S. HUD_X/Y, HUD_COUNT, HUD_COLOR and HUD_BCD_BYTE describe the row.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Row geometry, active pen, progress bits and stacked column.
; Writes: HUD scratch and BACK tiles.
; Side effects: None
; Invariants: A column beyond the row width leaves its pixels alone.
; Other entry points: None
; === End ===
dwph_paint_word
        lda     3,s             ; B follows A at 1,S; BSR return address adds two bytes
        sta     HUD_BYTE          ; Write A to the HUD byte scratch.
        lda     HUD_COLOR       ; retain active color across tile drawing
        sta     HUD_BCD_COUNT     ; Write A to the saved active word pen.
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE ; Load A with TEXT_INSTRUCTION_MULTIPLIER_INACTIVE.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
        lda     HUD_BYTE          ; Load A with the HUD byte scratch.
        beq     dwph_full_row     ; Branch on zero/equality to paint every column of the row.
        cmpa    HUD_COUNT         ; Compare A with the remaining HUD tile count.
        bhi     dwph_paint_done   ; Branch if unsigned above to return without painting an out-of-range column.
        deca                      ; Decrement A.
        adda    HUD_X             ; Add to A: the HUD tile cursor X position.
        sta     HUD_X             ; Write A to the HUD tile cursor X position.
        lda     HUD_BYTE          ; Load A with the HUD byte scratch.
        deca                      ; Decrement A.
        beq     dwph_selected_bit ; Branch on zero/equality to dwph_selected_bit.
dwph_shift_to_column
        lsr     HUD_BCD_BYTE      ; Discard the next bit for a column before the selected one.
        deca                      ; Decrement A.
        bne     dwph_shift_to_column ; Branch on nonzero/inequality to dwph_shift_to_column.

; Progress is packed left to right from bit zero. After shifting past earlier columns, the
; next shift puts the selected bit in carry.
dwph_selected_bit
        lsr     HUD_BCD_BYTE      ; Move the selected letter's progress bit into carry.
        bcc     dwph_selected_paint ; Branch if carry is clear to dwph_selected_paint.
        lda     HUD_BCD_COUNT     ; Load A with the saved active word pen.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
dwph_selected_paint
        jsr     draw_recolored_map_tile ; Call draw_recolored_map_tile.
        rts                       ; Return to the caller.
dwph_full_row

; Shift one owner bit into carry per tile and redraw with either the active pen or the shared
; inactive pen.
dwph_full_loop
        lsr     HUD_BCD_BYTE      ; Move the next letter's progress bit into carry.
        bcc     dwph_full_inactive ; Branch if carry is clear to dwph_full_inactive.
        lda     HUD_BCD_COUNT     ; Load A with the saved active word pen.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
        bra     dwph_full_paint   ; Continue at dwph_full_paint.
dwph_full_inactive
        lda     #TEXT_INSTRUCTION_MULTIPLIER_INACTIVE ; Load A with TEXT_INSTRUCTION_MULTIPLIER_INACTIVE.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
dwph_full_paint
        jsr     draw_recolored_map_tile ; Call draw_recolored_map_tile.
        inc     HUD_X             ; Increment the HUD tile cursor X position.
        dec     HUD_COUNT         ; Decrement the remaining HUD tile count.
        bne     dwph_full_loop    ; Branch on nonzero/inequality to dwph_full_loop.
dwph_paint_done
        rts                       ; Return to the caller.

; B is the selected pen. A stage/score repaint can invalidate the last pen
; even within the same flash phase.
hesp_begin
        ldx     #HUD_ENTRY_SCORE_PENS ; Load X with HUD_ENTRY_SCORE_PENS.
        lda     FB_BACK_ID        ; Load A with the BACK surface ID.
        leax    a,x               ; Point X at a,x.
        cmpb    ,x                ; Compare B with the field addressed by X.
        bne     hesp_repaint      ; Branch on nonzero/inequality to refresh both score fields.
        lda     RENDER_FLAGS      ; Load A with the queued render flags.
        bita    #RF_STAGE|RF_HUD  ; Test A against RF_STAGE|RF_HUD.
        beq     hesp_done         ; Branch on zero/equality to keep the current pixels.

; Cache the requested pen by BACK owner. Multiplying a nibble by $11 duplicates it into both
; halves of a packed pixel byte.
hesp_repaint
        stb     ,x                ; Write B to the field addressed by X.
        stb     HUD_COLOR         ; Write B to the current HUD ink pen.
        lda     #$11              ; Load A with $11.
        mul                       ; Multiply the selected nibble by $11 to form a two-pixel packed pen.
        stb     HUD_BYTE          ; Write B to the HUD byte scratch.
        ldx     #PRESENTATION_HUD_P1_LABEL_DST ; Load X with PRESENTATION_HUD_P1_LABEL_DST.
        bsr     hesp_destination  ; Translate a player-one HUD field address to its active-player counterpart.
        ldb     #PRESENTATION_HUD_P1_LABEL_WIDTH*4 ; Load B with PRESENTATION_HUD_P1_LABEL_WIDTH*4.
        bsr     repaint_entry_score_rows ; Change the pen in eight raster rows while preserving the glyph mask.
        ldx     #PRESENTATION_HUD_P1_SCORE_DST ; Load X with PRESENTATION_HUD_P1_SCORE_DST.
        bsr     hesp_destination  ; Translate a player-one HUD field address to its active-player counterpart.
        ldb     #PRESENTATION_HUD_P1_SCORE_WIDTH*4 ; Load B with PRESENTATION_HUD_P1_SCORE_WIDTH*4.
        bra     repaint_entry_score_rows ; Continue at repaint_entry_score_rows.
hesp_done
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: hesp_destination
; Type: Subroutine
; Category: Rendering
; Summary: Translate a player-one HUD field address to its active-player counterpart.
; Deep dive: scores-turns-and-pause
; Arguments: X = P1 field address.
; Returns: X = active player field address.
; Clobbers: X, CC
; Reads: ACTIVE_PLAYER and generated label spacing.
; Writes: None
; Side effects: None
; Invariants: The layout uses the same P1-to-P2 delta for labels and scores.
; Other entry points: None
; === End ===
hesp_destination
        tst     ACTIVE_PLAYER     ; Test the active player index for zero.
        beq     hesp_done         ; Branch on zero/equality to keep the current pixels.
        leax    PRESENTATION_HUD_P2_LABEL_DST-PRESENTATION_HUD_P1_LABEL_DST,x ; Point X at PRESENTATION_HUD_P2_LABEL_DST-PRESENTATION_HUD_P1_LABEL_DST,x.
        rts                       ; Return to the caller.

; X is the field start, B its row width in bytes. Zero nibbles are blank.

; === Subroutine ===
; Name: repaint_entry_score_rows
; Type: Subroutine
; Category: Rendering
; Summary: Change the pen in eight raster rows while preserving the glyph mask.
; Deep dive: scores-turns-and-pause
; Arguments: X = field origin, B = positive bytes per row, HUD_COLOR = pen, HUD_BYTE = duplicated pen.
; Returns: X advanced eight raster rows, Y = 0, B preserved.
; Clobbers: A, X, Y, CC
; Reads: Existing packed pixel bicolor mask and new pen.
; Writes: Selected BACK field pixels.
; Side effects: None
; Invariants: A zero nibble remains transparent or blank and stride is 160 bytes.
; Other entry points: None
; === End ===
repaint_entry_score_rows
        ldy     #8                ; Load Y with 8.
resr_row
        pshs    b,x               ; Stack B,X.

; Each byte spans two glyph pixels. Recolor only the nonzero nibbles and preserve the shape
; even when only one half of the byte is occupied.
resr_byte
        lda     ,x                ; Read the existing two-pixel glyph mask.
        beq     resr_next         ; Branch on zero/equality to advance without recoloring this byte.
        bita    #$F0              ; Check whether the high pixel is ink.
        beq     resr_low          ; Branch on zero/equality to recolor only the low nibble.
        bita    #$0F              ; Check whether the low pixel is ink.
        beq     resr_high         ; Branch on zero/equality to recolor only the high nibble.
        lda     HUD_BYTE          ; Load A with the HUD byte scratch.
        bra     resr_store        ; Continue at resr_store.
resr_high
        lda     HUD_BYTE          ; Load A with the HUD byte scratch.
        anda    #$F0              ; Mask A with $F0.
        bra     resr_store        ; Continue at resr_store.
resr_low
        lda     HUD_COLOR         ; Load A with the current HUD ink pen.
resr_store
        sta     ,x                ; Write A to the field addressed by X.
resr_next
        leax    1,x               ; Point X at the field at X + 1.
        decb                      ; Decrement B.
        bne     resr_byte         ; Branch on nonzero/inequality to resr_byte.
        puls    b,x               ; Restore B,X.
        leax    160,x             ; Advance from this row's saved start to the next raster.
        leay    -1,y              ; Count down the eight rasters and set Z on the final one.
        bne     resr_row          ; Branch on nonzero/inequality to resr_row.
        rts                       ; Return to the caller.

hud_word_paint_end
