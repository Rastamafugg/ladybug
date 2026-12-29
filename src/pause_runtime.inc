; Pause controller for the private surface C. PAR4=$27 throughout this call.
        include "audio_layout.inc"

; === Workspace ===
; Name: KB_ROWS
; Type: Workspace
; Category: input
; Summary: Eight bytes of active-high keyboard row masks, indexed by scanned column.
; Deep dive: scores-turns-and-pause
; Reads: pause_key_down.
; Writes: pause_scan.
; Side effects: None
; Invariants: One byte per column with bits 0 through 6 used.
; === End ===
KB_ROWS equ $028E

; === Table ===
; Name: KB_BIND
; Type: Table
; Category: input
; Summary: Packed switch numbers for the five current gameplay bindings.
; Deep dive: scores-turns-and-pause
; Reads: pause_prime.
; Writes: Keybinding controller.
; Side effects: None
; Invariants: Each byte uses column times eight plus row.
; === End ===
KB_BIND equ $0287

; === Variable ===
; Name: KB_DOWN
; Type: Variable
; Category: input
; Summary: Bit mask of gameplay controls held in the current physical scan.
; Deep dive: scores-turns-and-pause
; Reads: Normal keyboard scanner.
; Writes: pause_prime and normal keyboard scanner.
; Side effects: None
; Invariants: Shares its encoding with KB_PREV.
; === End ===
KB_DOWN equ $0296

; === Variable ===
; Name: KB_PREV
; Type: Variable
; Category: input
; Summary: Previous held gameplay mask used to detect new input edges.
; Deep dive: scores-turns-and-pause
; Reads: Normal keyboard scanner.
; Writes: pause_prime and normal keyboard scanner.
; Side effects: None
; Invariants: Pause exit primes it from KB_DOWN.
; === End ===
KB_PREV equ $0297

; === Variable ===
; Name: KB_MENU_PREV
; Type: Variable
; Category: input
; Summary: Previous physical menu-key mask.
; Deep dive: scores-turns-and-pause
; Reads: Normal keyboard scanner.
; Writes: pause_prime and normal keyboard scanner.
; Side effects: None
; Invariants: Pause exit seeds it from the final menu scan.
; === End ===
KB_MENU_PREV equ $028C

; === Variable ===
; Name: KB_WORK
; Type: Variable
; Category: input
; Summary: Current physical menu-key mask shared with the normal scan.
; Deep dive: scores-turns-and-pause
; Reads: pause_check, pause_run and pause_prime.
; Writes: pause_scan and normal keyboard scanner.
; Side effects: None
; Invariants: Bits 0/1 are directions, bit 4 Enter and bit 5 BREAK in the pause scan.
; === End ===
KB_WORK equ $029A
PAR_EXEC equ $FFA0

; Every phase consumes the physical BREAK history, including excluded phases.
; Return A=1 only for QUIT; tp_call preserves the caller's mapping and CC.

; === Subroutine ===
; Name: pause_check
; Type: Subroutine
; Category: pause
; Summary: Consume the physical BREAK history and open Pause only on an eligible rising edge.
; Deep dive: scores-turns-and-pause
; Arguments: PAR4 maps page $27. KB_WORK contains the current physical scan.
; Returns: A = 1 for QUIT or 0 to continue.
; Clobbers: A, B, X, Y, U, CC
; Reads: Physical BREAK, prior BREAK, presentation phase, and gameplay transition latches.
; Writes: PAUSE_BREAK and, on entry, pause controller state.
; Side effects: Tail-transfers to pause_run only during established live control.
; Invariants: Every call records BREAK even when opening is excluded.
; Other entry points: None
; === End ===
pause_check
        lda     KB_WORK           ; Load A with the held physical menu key mask.
        anda    #$20              ; Mask A with $20.
        ldb     PAUSE_BREAK       ; Load B with the previous physical BREAK bit.
        sta     PAUSE_BREAK       ; Write A to the previous physical BREAK bit.
        tsta                      ; Test A for zero.
        beq     pause_no_open     ; Branch on zero/equality to return without opening the menu.
        tstb                      ; Test B for zero.
        bne     pause_no_open     ; Branch on nonzero/inequality to return without opening the menu.
        lda     $A4             ; cold presentation has not established a phase
        cmpa    #$A5              ; Compare A with $A5.
        bne     pause_no_open     ; Branch on nonzero/inequality to return without opening the menu.
        lda     PRES_MODE         ; Load A with the presentation mode.
        ora     INITIAL_ENTRY_STATE ; Combine A with the first-entry state.
        ora     DEATH_STATE       ; Combine A with the death animation state.
        ora     STAGE_PENDING     ; Combine A with the pending stage transition.
        ora     PRES_INTERMISSION ; Combine A with the queued intermission.
        ora     TURN_STATE        ; Combine A with the pending turn transition.
        bne     pause_no_open     ; Branch on nonzero/inequality to return without opening the menu.
        lbra    pause_run         ; Continue at pause_run.
pause_no_open
        clra                      ; Zero A.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: pause_run
; Type: Subroutine
; Category: pause
; Summary: Freeze the committed gameplay frame, run the pause menu on C, and restore scanout.
; Deep dive: scores-turns-and-pause
; Arguments: Entered from pause_check after an eligible BREAK edge.
; Returns: A = 1 for QUIT or 0 for RESUME or Escape.
; Clobbers: A, B, X, Y, U, CC
; Reads: Committed FRONT, key scans, audio backend and current mappings.
; Writes: Surface C, pause state, audio state, keyboard history and retired requests on QUIT.
; Side effects: Publishes private scanout changes at VBLANK and restores borrowed PARs.
; Invariants: The dedicated pause interrupt path preserves the gameplay clock, owners and ledgers.
; Other entry points: None
; === End ===
pause_run
        andcc   #$EF              ; Enable IRQ by clearing the I mask bit.

; Allow the resident IRQ to finish any queued A/B publication before capturing FRONT. Once
; the queue is empty, switch IRQ dispatch to the pause-only path.
pause_wait_commit
        tst     FB_RENDER_PENDING ; Test the outstanding framebuffer commit for zero.
        beq     pause_freeze      ; Branch on zero/equality to freeze the freshly committed FRONT.
        sync                      ; Allow the normal IRQ handler to commit the pending frame.
        bra     pause_wait_commit ; Continue at pause_wait_commit.
pause_freeze
        orcc    #$10              ; Mask IRQ while transferring clock and display ownership to the pause route.
        inc     PAUSE_FLAG        ; Increment the pause IRQ dispatch flag.
        clr     PAUSE_DISPLAY     ; Clear the private VBLANK request.
        clr     SKULL_DROP_PENDING ; Clear the deferred drop request.
        clr     pause_selection   ; Clear the selected option.
        lda     PAR_EXEC+1        ; Load A with PAR1, the $2000 window.
        ldb     PAR_EXEC+2        ; Load B with PAR2, the $4000 window.
        pshs    d                 ; Stack D.
        lda     PAR_EXEC+3        ; Load A with PAR3, the $6000 window.
        ldb     PAR_EXEC+5        ; Load B with PAR5, the $A000 window.
        pshs    d                 ; Stack D.
        lbsr    pause_audio_suspend ; Capture oscillator bytes and mute the selected backend.
        lbsr    pause_copy_front  ; Copy the 30,720 visible bytes of committed FRONT to surface C.
        lbsr    pause_paint       ; Compose the 7-by-10 tile dialog, title and choices over surface C.
        lda     #$20              ; Load A with $20.
        sta     pause_previous    ; Write A to the previous pause key mask.
        lda     #$A0              ; Select C at physical page $28 for the first pause publication.
        lbsr    pause_publish     ; Submit a private pause display operation and wait for its IRQ acknowledgment.

; A new scan is compared with the previous physical mask. BREAK resumes, Enter selects, and
; either single-direction edge toggles the two-item menu.
pause_loop
        sync                      ; Wait for an interrupt before taking another menu scan.
        lbsr    pause_scan        ; Scan the physical keyboard matrix and construct the pause key mask.
        lda     pause_previous    ; Load A with the previous pause key mask.
        coma                      ; Invert the previous held mask before intersecting it with this scan.
        anda    KB_WORK           ; Keep only keys that were previously released and are now pressed.
        ldb     KB_WORK           ; Load B with the held physical menu key mask.
        stb     pause_previous    ; Write B to the previous pause key mask.
        bita    #$20              ; Test A against $20.
        bne     pause_resume      ; Branch on nonzero/inequality to resume gameplay.
        bita    #$10              ; Test A against $10.
        bne     pause_activate    ; Branch on nonzero/inequality to activate the selected option.
        bita    #3                ; Test A against 3.
        beq     pause_loop        ; Branch on zero/equality to pause_loop.
        lda     pause_selection   ; Load A with the selected option.
        eora    #1                ; Toggle the selected bits of A using 1.
        sta     pause_selection   ; Write A to the selected option.
        lda     #1                ; Load A with 1.
        lbsr    pause_publish     ; Submit a private pause display operation and wait for its IRQ acknowledgment.
        bra     pause_loop        ; Continue at pause_loop.
pause_activate
        tst     pause_selection   ; Test the selected option for zero.
        beq     pause_resume      ; Branch on zero/equality to resume gameplay.
        lbsr    pause_audio_abort ; Reset the active backend and mute it on Quit.
        clr     PRES_INTERMISSION ; Clear the queued intermission.
        clr     STAGE_PENDING     ; Clear the pending stage transition.
        clr     TURN_STATE        ; Clear the pending turn transition.
        clr     SKULL_DROP_PENDING ; Clear the deferred drop request.
        clr     SKULL_SAFE_SLOT   ; Clear the temporary safe skull slot.
        clr     MENU_EVENT        ; Clear the pending menu edge mask.
        clr     MENU_REPEAT_DIR   ; Clear the armed repeat direction.
        lda     #1                ; Load A with 1.
        bra     pause_close       ; Continue at pause_close.
pause_resume
        clra                      ; Zero A.

; Restore physical scanout to the recorded FRONT before returning control to gameplay. The
; foreground then primes keyboard histories and restores all borrowed mappings.
pause_close
        pshs    a                 ; Stack A.
        lda     #$C0              ; Use the scanout high byte for surface A by default.
        tst     FB_FRONT_ID       ; Test the committed FRONT surface ID for zero.
        beq     pause_original_ready ; Branch on zero/equality to pause_original_ready.
        lda     #$B0              ; Select the scanout high byte of surface B when B owns FRONT.
pause_original_ready
        lbsr    pause_publish     ; Submit a private pause display operation and wait for its IRQ acknowledgment.
        tst     ,s                ; Read the stacked Quit flag without consuming it.
        bne     pause_close_prime ; Branch on nonzero/inequality to pause_close_prime.
        lbsr    pause_audio_resume ; Rearm the sampled backend if selected, then restore output from frozen cue state.
pause_close_prime
        lbsr    pause_prime       ; Synchronize normal input histories before the foreground unfreezes.
        orcc    #$10              ; Mask IRQ while updating interrupt-owned state.
        clr     PAUSE_FLAG        ; Clear the pause IRQ dispatch flag.
        puls    a                 ; Restore A.
        sta     pause_result      ; Write A to the saved Quit result.
        puls    d                 ; Restore D.
        stb     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        sta     PAR_EXEC+3        ; Map the selected page through PAR3, the $6000 window.
        puls    d                 ; Restore D.
        stb     PAR_EXEC+2        ; Map the selected page through PAR2, the $4000 window.
        sta     PAR_EXEC+1        ; Map the selected page through PAR1, the $2000 window.
        ; Selection is one for QUIT, zero for RESUME/Escape.
        lda     pause_result      ; Load A with the saved Quit result.
        rts                       ; Return to the caller.

; A is a scanout high byte or 1 (selection repaint). IRQ clears the request.

; === Subroutine ===
; Name: pause_publish
; Type: Subroutine
; Category: pause
; Summary: Submit a private pause display operation and wait for its IRQ acknowledgment.
; Deep dive: scores-turns-and-pause
; Arguments: A = scanout high byte, or 1 for an options repaint.
; Returns: PAUSE_DISPLAY = 0 after service.
; Clobbers: CC
; Reads: PAUSE_DISPLAY.
; Writes: PAUSE_DISPLAY and IRQ mask.
; Side effects: Enables IRQ and waits with SYNC.
; Invariants: Only one display request is outstanding.
; Other entry points: None
; === End ===
pause_publish
        sta     PAUSE_DISPLAY     ; Write A to the private VBLANK request.
        andcc   #$EF              ; Enable IRQ by clearing the I mask bit.
pause_publish_wait
        sync                      ; Wait for an interrupt before checking the request again.
        tst     PAUSE_DISPLAY     ; Test the private VBLANK request for zero.
        bne     pause_publish_wait ; Branch on nonzero/inequality to wait for the IRQ to clear the request.
        rts                       ; Return to the caller.

; Dedicated VBLANK path: no framebuffer publication or gameplay clock call.

; === Subroutine ===
; Name: pause_irq
; Type: Subroutine
; Category: pause
; Summary: Service a pause-only VBLANK request without running the normal frame clock.
; Deep dive: scores-turns-and-pause
; Arguments: Called by the resident paused IRQ path with page $27 mapped.
; Returns: Returns to the resident IRQ wrapper.
; Clobbers: A, B, X, Y, U, CC
; Reads: GIME IRQ status, PAUSE_DISPLAY and selection.
; Writes: Scanout registers or the surface C options, then PAUSE_DISPLAY.
; Side effects: Reading $FF92 acknowledges the latched IRQ source.
; Invariants: The resident wrapper executes RTI. The foreground tp_call restores PAR4 after Pause closes.
; Other entry points: None
; === End ===
pause_irq
        lda     $FF92             ; Read and acknowledge the GIME interrupt latch.
        bita    #8                ; Test the VBORD source bit.
        beq     pause_irq_done    ; Branch on zero/equality to return to the resident IRQ wrapper.
        lda     PAUSE_DISPLAY     ; Load A with the private VBLANK request.
        beq     pause_irq_done    ; Branch on zero/equality to return to the resident IRQ wrapper.
        cmpa    #1                ; Compare A with 1.
        beq     pause_irq_repaint ; Branch on zero/equality to repaint only the two option rows.
pause_irq_scanout
        sta     $FF9D             ; Set the high byte of the display base.
        clr     $FF9E             ; Clear the low byte because the surfaces start on aligned pages.
        bra     pause_irq_ack     ; Continue at pause_irq_ack.
pause_irq_repaint
        lbsr    pause_paint_options ; Paint Resume and Quit with selection-dependent pens.
pause_irq_ack
        clr     PAUSE_DISPLAY     ; Clear the private VBLANK request.
pause_irq_done
        rts                       ; Return to the caller.

; Copy exactly 30,720 visible bytes. Neither A/B owner nor ledger is written.

; === Subroutine ===
; Name: pause_copy_front
; Type: Subroutine
; Category: pause
; Summary: Copy the 30,720 visible bytes of committed FRONT to surface C.
; Deep dive: scores-turns-and-pause
; Arguments: FB_FRONT_ID selects the committed source.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: FRONT pixels.
; Writes: Surface C pixels and PAR1/PAR5.
; Side effects: Leaves the temporary mappings for pause_run to restore.
; Invariants: Three full 8 KiB pages and $1800 bytes of the last page cover the picture.
; Other entry points: None
; === End ===
pause_copy_front
        lda     #$30              ; Choose the first physical page of surface A.
        tst     FB_FRONT_ID       ; Test the committed FRONT surface ID for zero.
        beq     pause_copy_source ; Branch on zero/equality to pause_copy_source.
        lda     #$2C              ; Choose the first physical page of surface B.
pause_copy_source
        sta     PAR_EXEC+1        ; Map the selected page through PAR1, the $2000 window.
        lda     #$28              ; Select the first of the four consecutive pages of C.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.

; PAR1 reads the committed A/B pages through $2000, while PAR5 writes C through $A000. The
; fourth source page contributes only $1800 bytes.
pause_copy_page
        ldx     #$2000            ; Load X with $2000.
        ldy     #$A000            ; Load Y with $A000.
        ldu     #$4000            ; Set the exclusive end of a full 8 KiB source page.
        lda     PAR_EXEC+5        ; Load A with PAR5, the $A000 window.
        cmpa    #$2B              ; Compare A with $2B.
        bne     pause_copy_word   ; Branch on nonzero/inequality to pause_copy_word.
        ldu     #$3800            ; Shorten the final page copy to the visible 6 KiB.
pause_copy_word
        pshs    u                 ; Stack U.
pause_copy_loop
        ldd     ,x++              ; Read two unchanged bytes from mapped FRONT.
        std     ,y++              ; Write the pair into private C.
        cmpx    ,s                ; Compare the next source address with the current page's exclusive end.
        blo     pause_copy_loop   ; Branch if unsigned below to pause_copy_loop.
        leas    2,s               ; Discard 2 stack bytes.
        inc     PAR_EXEC+1        ; Increment PAR1, the $2000 window.
        inc     PAR_EXEC+5        ; Increment PAR5, the $A000 window.
        lda     PAR_EXEC+5        ; Load A with PAR5, the $A000 window.
        cmpa    #$2C              ; Compare A with $2C.
        blo     pause_copy_page   ; Branch if unsigned below to pause_copy_page.
        rts                       ; Return to the caller.

; Map only the two C pages intersecting the menu; restore all shared scratch.

; === Subroutine ===
; Name: pause_paint
; Type: Subroutine
; Category: pause
; Summary: Compose the 7-by-10 tile dialog, title and choices over surface C.
; Deep dive: scores-turns-and-pause
; Arguments: The frozen FRONT copy is installed on C.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Border cells, masks, menu strings and selection.
; Writes: Surface C menu pixels.
; Side effects: Temporarily maps pages $29 and $2A via PAR2 and PAR3.
; Invariants: Both mappings and the shared HUD scratch used by the text path are restored.
; Other entry points: None
; === End ===
pause_paint
        ldd     PAR_EXEC+2        ; Load D with PAR2, the $4000 window.
        pshs    d                 ; Stack D.
        ldd     #$292A            ; Load D with $292A.
        std     PAR_EXEC+2        ; Map the two consecutive C pages that intersect the dialog.
        ldu     #pause_border_cells ; Load U with pause_border_cells.
        ldx     #$4D3C            ; Load X with $4D3C.
        lda     #7                ; Load A with 7.
        pshs    a                 ; Stack A.

; Traverse the authored menu cells row-major. An ordinary cell selects eight 1-bit masks and
; four packed two-pixel bytes are generated from each mask.
pause_paint_tile_row
        lda     #10               ; Load A with 10.
        pshs    a                 ; Stack A.
pause_paint_tile
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        pshs    x,u               ; Stack X,U.
        cmpa    #$FF              ; Compare A with $FF.
        beq     pause_paint_blank ; Branch on zero/equality to pause_paint_blank.
        ldb     #8                ; Load B with 8.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        ldy     #pause_border_masks ; Load Y with pause_border_masks.
        leay    d,y               ; Point Y at d,y.
        bra     pause_paint_mask  ; Continue at pause_paint_mask.
pause_paint_blank
        ldy     #pause_blank      ; Load Y with pause_blank.
pause_paint_mask
        lda     #8                ; Load A with 8.
        pshs    a                 ; Stack A.
pause_paint_raster
        lda     ,y+               ; Load A with the field at Y and advance the pointer.
        ldb     #4                ; Load B with 4.
        pshs    b                 ; Stack B.
pause_paint_pair
        clrb                      ; Start a packed output byte with two background nibbles.
        lsla                      ; Shift A left through carry.
        bcc     pause_paint_low   ; Branch if carry is clear to pause_paint_low.
        orb     #$50              ; Set the high pixel to border pen 5.
pause_paint_low
        lsla                      ; Shift A left through carry.
        bcc     pause_paint_store ; Branch if carry is clear to pause_paint_store.
        orb     #5                ; Set the low pixel to border pen 5.
pause_paint_store
        stb     ,x+               ; Write B to the field at X and advance the pointer.
        dec     ,s                ; Decrement the field addressed by S.
        bne     pause_paint_pair  ; Branch on nonzero/inequality to pause_paint_pair.
        leas    1,s               ; Discard 1 stack bytes.
        leax    156,x             ; Skip the 156 bytes after this four-byte raster segment.
        dec     ,s                ; Decrement the field addressed by S.
        bne     pause_paint_raster ; Branch on nonzero/inequality to pause_paint_raster.
        leas    1,s               ; Discard 1 stack bytes.
        puls    x,u               ; Restore X,U.
        leax    4,x               ; Point X at the field at X + 4.
        dec     ,s                ; Decrement the field addressed by S.
        bne     pause_paint_tile  ; Branch on nonzero/inequality to pause_paint_tile.
        leas    1,s               ; Discard 1 stack bytes.
        leax    1240,x            ; Move down eight rasters and back across the ten drawn tiles.
        dec     ,s                ; Decrement the field addressed by S.
        bne     pause_paint_tile_row ; Branch on nonzero/inequality to pause_paint_tile_row.
        leas    1,s               ; Discard 1 stack bytes.
        puls    d                 ; Restore D.
        std     PAR_EXEC+2        ; Map the selected page through PAR2, the $4000 window.
        lda     #1                ; Load A with 1.
        ldx     #$5244           ; row 10 col 17
        ldu     #pause_text_paused ; Load U with pause_text_paused.
        lbsr    pause_text        ; Render one terminated string using the shared mask renderer on C.
        lbra    pause_paint_options ; Continue at pause_paint_options.

; === Subroutine ===
; Name: pause_paint_options
; Type: Subroutine
; Category: pause
; Summary: Paint Resume and Quit with selection-dependent pens.
; Deep dive: scores-turns-and-pause
; Arguments: pause_selection = 0 for Resume or 1 for Quit.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Selection and the two glyph strings.
; Writes: Surface C option pixels.
; Side effects: Tail-calls pause_text for the second option.
; Invariants: Both options are painted on opening and on each selection change.
; Other entry points: None
; === End ===
pause_paint_options
        lda     #10               ; Load A with 10.
        tst     pause_selection   ; Test the selected option for zero.
        beq     pause_resume_pen  ; Branch on zero/equality to pause_resume_pen.
        lda     #7                ; Load A with 7.
pause_resume_pen
        ldx     #$5C44           ; row 12 col 17
        ldu     #pause_text_resume ; Load U with pause_text_resume.
        lbsr    pause_text        ; Render one terminated string using the shared mask renderer on C.
        lda     #7                ; Load A with 7.
        tst     pause_selection   ; Test the selected option for zero.
        beq     pause_quit_pen    ; Branch on zero/equality to pause_quit_pen.
        lda     #10               ; Load A with 10.
pause_quit_pen
        ldx     #$6644           ; row 14 col 17
        ldu     #pause_text_quit  ; Load U with pause_text_quit.
        lbra    pause_text        ; Continue at pause_text.

; Shared resident glyph renderer, with HUD scratch and C mappings restored.

; === Subroutine ===
; Name: pause_text
; Type: Subroutine
; Category: pause
; Summary: Render one terminated string using the shared mask renderer on C.
; Deep dive: scores-turns-and-pause
; Arguments: A = pen, X = destination, U = glyph stream.
; Returns: X and U advanced over the field and stream.
; Clobbers: A, B, X, Y, U, CC
; Reads: Glyph stream, HUD scratch and PAR2/PAR3.
; Writes: Surface C text pixels.
; Side effects: Borrows and restores HUD_COLOR, HUD_BYTE, PAR2 and PAR3.
; Invariants: A negative glyph byte terminates the string.
; Other entry points: None
; === End ===
pause_text
        ldb     HUD_COLOR         ; Load B with the current HUD ink pen.
        pshs    b                 ; Stack B.
        ldb     HUD_BYTE          ; Load B with the HUD byte scratch.
        pshs    b                 ; Stack B.
        sta     HUD_COLOR         ; Write A to the current HUD ink pen.
        ldd     PAR_EXEC+2        ; Load D with PAR2, the $4000 window.
        pshs    d                 ; Stack D.
        ldd     #$292A            ; Load D with $292A.
        std     PAR_EXEC+2        ; Expose both C pages to the resident glyph renderer.

; Each glyph is eight pixels wide. The shared mask helper draws it at X and the 4-byte
; horizontal step advances to the next cell.
pause_text_next
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        bmi     pause_text_done   ; Branch if negative to restore mappings and shared HUD scratch.
        pshs    x,u               ; Stack X,U.
        jsr     PRES_MAIN_SHARED_MASK ; Call PRES_MAIN_SHARED_MASK.
        puls    x,u               ; Restore X,U.
        leax    4,x               ; Point X at the field at X + 4.
        bra     pause_text_next   ; Continue at pause_text_next.
pause_text_done
        puls    d                 ; Restore D.
        std     PAR_EXEC+2        ; Map the selected page through PAR2, the $4000 window.
        puls    b                 ; Restore B.
        stb     HUD_BYTE          ; Write B to the HUD byte scratch.
        puls    b                 ; Restore B.
        stb     HUD_COLOR         ; Write B to the current HUD ink pen.
        rts                       ; Return to the caller.

; Physical scan only. Do not admit ACTION edges through key_scan.

; === Subroutine ===
; Name: pause_scan
; Type: Subroutine
; Category: input
; Summary: Scan the physical keyboard matrix and construct the pause key mask.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: KB_WORK contains currently held pause menu keys.
; Clobbers: A, B, X, U, CC
; Reads: Eight PIA keyboard columns and pause key tables.
; Writes: KB_ROWS, KB_WORK and keyboard column output.
; Side effects: Returns the column output to $FF.
; Invariants: No gameplay ACTION edge is dispatched from this path.
; Other entry points: None
; === End ===
pause_scan
        ldx     #KB_ROWS          ; Load X with KB_ROWS.
        lda     #$FE              ; Load A with $FE.

; One active-low column is selected at a time. Invert the PIA row data into an active-high
; bitmap and ignore the unused eighth row bit.
pause_scan_column
        sta     $FF02             ; Drive the next active-low keyboard column through the PIA.
        pshs    a                 ; Stack A.
        lda     $FF00             ; Read the seven active-low row inputs.
        coma                      ; Invert all bits in A.
        anda    #$7F              ; Mask A with $7F.
        sta     ,x+               ; Write A to the field at X and advance the pointer.
        puls    a                 ; Restore A.
        lsla                      ; Shift A left through carry.
        ora     #1                ; Combine A with 1.
        cmpx    #KB_ROWS+8        ; Compare X with KB_ROWS+8.
        blo     pause_scan_column ; Branch if unsigned below to pause_scan_column.
        lda     #$FF              ; Load A with $FF.
        sta     $FF02             ; Drive the next active-low keyboard column through the PIA.
        clr     KB_WORK           ; Clear the held physical menu key mask.
        ldx     #pause_switches   ; Load X with pause_switches.
        ldu     #pause_key_bits   ; Load U with pause_key_bits.
        ldb     #4                ; Load B with 4.
pause_scan_menu
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        lbsr    pause_key_down    ; Decode one packed switch number and test the corresponding row bit.
        beq     pause_scan_next   ; Branch on zero/equality to advance to the next physical key.
        lda     KB_WORK           ; Load A with the held physical menu key mask.
        ora     ,u                ; Combine A with the field addressed by U.
        sta     KB_WORK           ; Write A to the held physical menu key mask.
pause_scan_next
        leau    1,u               ; Point U at the field at U + 1.
        decb                      ; Decrement B.
        bne     pause_scan_menu   ; Branch on nonzero/inequality to pause_scan_menu.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: pause_key_down
; Type: Subroutine
; Category: input
; Summary: Decode one packed switch number and test the corresponding row bit.
; Deep dive: scores-turns-and-pause
; Arguments: A = column times 8 plus row.
; Returns: A = masked row bit, Z set if released.
; Clobbers: A, CC
; Reads: KB_ROWS and pause_bits.
; Writes: None
; Side effects: None
; Invariants: B and X are preserved for the caller's scan loop.
; Other entry points: None
; === End ===
pause_key_down
        pshs    b,x               ; Stack B,X.
        tfr     a,b               ; Copy A into B.
        anda    #7                ; Extract the row number from the low three bits.
        ldx     #pause_bits       ; Load X with pause_bits.
        lda     a,x               ; Load A with a,x.
        pshs    a                 ; Stack A.
        lsrb                      ; Shift B right through carry.
        lsrb                      ; Shift B right through carry.
        lsrb                      ; Shift B right through carry.
        ldx     #KB_ROWS          ; Load X with KB_ROWS.
        lda     b,x               ; Load A with b,x.
        anda    ,s+               ; Test the selected row mask and discard the saved mask.
        puls    b,x,pc            ; Restore B,X,PC and return.

; === Subroutine ===
; Name: pause_prime
; Type: Subroutine
; Category: input
; Summary: Synchronize normal input histories before the foreground unfreezes.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, U, CC
; Reads: Live matrix state and current gameplay bindings.
; Writes: Keyboard scan and held histories, BREAK history and PIA column output.
; Side effects: Held keys do not become new edges on resume.
; Invariants: Runs after original FRONT scanout is restored.
; Other entry points: None
; === End ===
pause_prime
        lbsr    pause_scan        ; Scan the physical keyboard matrix and construct the pause key mask.
        lda     KB_WORK           ; Load A with the held physical menu key mask.
        sta     KB_MENU_PREV      ; Write A to the previous menu key mask.
        anda    #$20              ; Mask A with $20.
        sta     PAUSE_BREAK       ; Write A to the previous physical BREAK bit.
        clr     KB_DOWN           ; Clear the current gameplay held mask.
        ldx     #KB_BIND          ; Load X with KB_BIND.
        ldu     #pause_bits       ; Load U with pause_bits.
        ldb     #5                ; Load B with 5.

; Rebuild held state from the configured switches so the first gameplay scan after Pause sees
; the same down bits as its history.
pause_prime_binding
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        lbsr    pause_key_down    ; Decode one packed switch number and test the corresponding row bit.
        beq     pause_prime_next  ; Branch on zero/equality to pause_prime_next.
        lda     KB_DOWN           ; Load A with the current gameplay held mask.
        ora     ,u                ; Combine A with the field addressed by U.
        sta     KB_DOWN           ; Write A to the current gameplay held mask.
pause_prime_next
        leau    1,u               ; Point U at the field at U + 1.
        decb                      ; Decrement B.
        bne     pause_prime_binding ; Branch on nonzero/inequality to pause_prime_binding.
        lda     KB_DOWN           ; Load A with the current gameplay held mask.
        sta     KB_PREV           ; Write A to the previous gameplay held mask.
        rts                       ; Return to the caller.

; Save oscillator bytes before mute and restore under FIRQ exclusion.
; Non-sampled backends safely preserve the same six reserved RAM bytes.

; === Subroutine ===
; Name: pause_audio_suspend
; Type: Subroutine
; Category: audio
; Summary: Capture oscillator bytes and mute the selected backend.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U
; Reads: AUDIO_ACTIVE_PAGE and six oscillator bytes at $FEC0.
; Writes: pause_oscillator, PAR5 and backend output.
; Side effects: Temporarily masks IRQ and FIRQ and restores CC on return.
; Invariants: The pause owner restores the original PAR5.
; Other entry points: None
; === End ===
pause_audio_suspend
        pshs    cc                ; Stack CC.
        orcc    #$50              ; Mask both IRQ and FIRQ.
        lda     AUDIO_ACTIVE_PAGE ; Load A with AUDIO_ACTIVE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldx     #$FEC0            ; Load X with $FEC0.
        ldy     #pause_oscillator ; Load Y with pause_oscillator.
        lbsr    pause_audio_copy  ; Copy the six-byte sampled oscillator state between RAM owners.
        jsr     AUDIO_MUTE_BANKED ; Call AUDIO_MUTE_BANKED.
        puls    cc,pc             ; Restore CC,PC and return.

; === Subroutine ===
; Name: pause_audio_resume
; Type: Subroutine
; Category: audio
; Summary: Rearm the sampled backend if selected, then restore output from frozen cue state.
; Deep dive: scores-turns-and-pause
; Arguments: Saved oscillator bytes are available.
; Returns: None
; Clobbers: A, B, X, Y, U
; Reads: Disk/backend selection, audio page and saved oscillator bytes.
; Writes: PAR5, backend output and sampled oscillator state where applicable.
; Side effects: Calls the installed mixing entry with interrupts masked.
; Invariants: Restores entry CC and leaves PAR5 restoration to pause_run.
; Other entry points: None
; === End ===
pause_audio_resume
        pshs    cc                ; Stack CC.
        orcc    #$50              ; Mask both IRQ and FIRQ.
        lda     AUDIO_ACTIVE_PAGE ; Load A with AUDIO_ACTIVE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ; Backend IDs are stored in the installed bank, not a cartridge flag.
        tst     DISK_BUILD_FLAG   ; Test DISK_BUILD_FLAG for zero.
        beq     pause_audio_mix   ; Branch on zero/equality to pause_audio_mix.
        lda     MENU_SOUND_MODE   ; Load A with MENU_SOUND_MODE.
        cmpa    #1                ; Compare A with 1.
        beq     pause_audio_sampled ; Branch on zero/equality to pause_audio_sampled.
        cmpa    #2                ; Compare A with 2.
        beq     pause_audio_sampled ; Branch on zero/equality to pause_audio_sampled.
        cmpa    #3                ; Compare A with 3.
        bne     pause_audio_mix   ; Branch on nonzero/inequality to pause_audio_mix.

; Rearm the sampled hardware before copying back its saved oscillator. Reassert interrupt
; exclusion after the backend call.
pause_audio_sampled
        jsr     $A2B7             ; Call $A2B7.
        orcc    #$50              ; Mask both IRQ and FIRQ.
        ldx     #pause_oscillator ; Load X with pause_oscillator.
        ldy     #$FEC0            ; Load Y with $FEC0.
        lbsr    pause_audio_copy  ; Copy the six-byte sampled oscillator state between RAM owners.
pause_audio_mix
        jsr     $A3C8             ; Call $A3C8.
        puls    cc,pc             ; Restore CC,PC and return.

; === Subroutine ===
; Name: pause_audio_abort
; Type: Subroutine
; Category: audio
; Summary: Reset the active backend and mute it on Quit.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, U
; Reads: AUDIO_ACTIVE_PAGE and backend configuration.
; Writes: PAR5, audio engine state and hardware output.
; Side effects: Remaps the audio page again after initialization restores gameplay mapping.
; Invariants: Preferences survive this reset and CC is restored.
; Other entry points: None
; === End ===
pause_audio_abort
        pshs    cc                ; Stack CC.
        orcc    #$50              ; Mask both IRQ and FIRQ.
        lda     AUDIO_ACTIVE_PAGE ; Load A with AUDIO_ACTIVE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        jsr     AUDIO_INIT_BANKED ; Call AUDIO_INIT_BANKED.
        ; The semantic initializer deliberately returns PAR5 to gameplay $34.
        orcc    #$50              ; Mask both IRQ and FIRQ.
        lda     AUDIO_ACTIVE_PAGE ; Load A with AUDIO_ACTIVE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        jsr     AUDIO_MUTE_BANKED ; Call AUDIO_MUTE_BANKED.
        puls    cc,pc             ; Restore CC,PC and return.

; === Subroutine ===
; Name: pause_audio_copy
; Type: Subroutine
; Category: audio
; Summary: Copy the six-byte sampled oscillator state between RAM owners.
; Deep dive: scores-turns-and-pause
; Arguments: X = source, Y = destination, caller masks FIRQ.
; Returns: X and Y advanced six bytes, B = 0.
; Clobbers: A, B, X, Y, CC
; Reads: Six source bytes.
; Writes: Six destination bytes.
; Side effects: None
; Invariants: No interrupt can observe a partial oscillator copy.
; Other entry points: None
; === End ===
pause_audio_copy
        ldb     #6                ; Load B with 6.
pause_audio_copy_byte
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        decb                      ; Decrement B.
        bne     pause_audio_copy_byte ; Branch on nonzero/inequality to pause_audio_copy_byte.
        rts                       ; Return to the caller.

; === Variable ===
; Name: pause_selection
; Type: Variable
; Category: pause
; Summary: Selected option for the current pause transaction.
; Deep dive: scores-turns-and-pause
; Reads: pause_run and pause_paint_options.
; Writes: pause_run.
; Side effects: None
; Invariants: 0 selects Resume and 1 selects Quit.
; === End ===
pause_selection fcb 0

; === Variable ===
; Name: pause_previous
; Type: Variable
; Category: input
; Summary: Previous physical pause key mask for rising-edge detection.
; Deep dive: scores-turns-and-pause
; Reads: pause_run.
; Writes: pause_run.
; Side effects: None
; Invariants: Initialized with BREAK held so the opening key cannot close the dialog immediately.
; === End ===
pause_previous fcb 0

; === Variable ===
; Name: pause_result
; Type: Variable
; Category: pause
; Summary: Return value kept while the saved mapping words are popped.
; Deep dive: scores-turns-and-pause
; Reads: pause_run.
; Writes: pause_run.
; Side effects: None
; Invariants: 1 means Quit and 0 means continue.
; === End ===
pause_result fcb 0

; === Workspace ===
; Name: pause_oscillator
; Type: Workspace
; Category: audio
; Summary: Six-byte saved sampled oscillator state.
; Deep dive: scores-turns-and-pause
; Reads: pause_audio_resume.
; Writes: pause_audio_suspend.
; Side effects: None
; Invariants: The copy is protected by FIRQ exclusion.
; === End ===
pause_oscillator rmb 6

; === Table ===
; Name: pause_switches
; Type: Table
; Category: input
; Summary: Matrix switch numbers for the two directions, Enter and BREAK.
; Deep dive: scores-turns-and-pause
; Reads: pause_scan.
; Writes: None
; Side effects: None
; Invariants: Indices correspond to pause_key_bits.
; === End ===
pause_switches fcb 27,35,6,22

; === Table ===
; Name: pause_key_bits
; Type: Table
; Category: input
; Summary: Physical pause mask bits in switch-table order.
; Deep dive: scores-turns-and-pause
; Reads: pause_scan.
; Writes: None
; Side effects: None
; Invariants: One byte per pause_switches entry.
; === End ===
pause_key_bits fcb 1,2,16,32

; === Table ===
; Name: pause_bits
; Type: Table
; Category: input
; Summary: One-hot masks for keyboard rows and bound controls.
; Deep dive: scores-turns-and-pause
; Reads: pause_key_down and pause_prime.
; Writes: None
; Side effects: None
; Invariants: Entry n is 1 shifted left by n.
; === End ===
pause_bits fcb 1,2,4,8,16,32,64,128

; === Table ===
; Name: pause_blank
; Type: Table
; Category: rendering
; Summary: Eight zero raster masks for a blank dialog tile.
; Deep dive: scores-turns-and-pause
; Reads: pause_paint.
; Writes: None
; Side effects: None
; Invariants: One byte per tile raster.
; === End ===
pause_blank zmb 8
        include "ladybug_pause.inc"

; === Subroutine ===
; Name: pause_menu_repeat
; Type: Subroutine
; Category: input
; Summary: Inject accelerating repeat edges for a single held direction on supported menus.
; Deep dive: scores-turns-and-pause
; Arguments: None
; Returns: None
; Clobbers: A, X, U, CC
; Reads: Capture state, screen, held directions and repeat counters.
; Writes: MENU_EVENT and repeat direction, timer and index.
; Side effects: Arms a new delay without injecting an immediate edge.
; Invariants: Release, direction chords and active capture disarm repeat.
; Other entry points: None
; === End ===
pause_menu_repeat
        tst     KB_STATE          ; Test the key capture state for zero.
        bne     pause_menu_repeat_reset ; Branch on nonzero/inequality to disarm repeat.
        lda     PRES_SCREEN       ; Load A with the current screen ID.
        beq     pause_menu_repeat_screen ; Attract map ID is zero.
        cmpa    #PRESENTATION_MAP_OPTIONS ; Compare A with PRESENTATION_MAP_OPTIONS.
        beq     pause_menu_repeat_screen ; Branch on zero/equality to pause_menu_repeat_screen.
        cmpa    #PRESENTATION_MAP_KEYBIND_OPTIONS ; Compare A with PRESENTATION_MAP_KEYBIND_OPTIONS.
        bne     pause_menu_repeat_reset ; Branch on nonzero/inequality to disarm repeat.

; Only a single held low-nibble direction can own the timer. A matching direction counts
; down, while a changed direction starts with the longer initial delay.
pause_menu_repeat_screen
        lda     MENU_HELD         ; Load A with the held normal menu keys.
        anda    #$0F              ; Mask A with $0F.
        beq     pause_menu_repeat_reset ; Branch on zero/equality to disarm repeat.
        ; A single set bit satisfies A & (A - 1) == 0.
        pshs    a                 ; Stack A.
        deca                      ; Decrement A.
        bita    ,s                ; Test the original direction against itself minus one for multiple set bits.
        puls    a                 ; Restore A.
        bne     pause_menu_repeat_reset ; Branch on nonzero/inequality to disarm repeat.
        ldx     #MENU_REPEAT_DIR  ; Load X with MENU_REPEAT_DIR.
        cmpa    ,x                ; Compare A with the field addressed by X.
        bne     pause_menu_repeat_arm ; Branch on nonzero/inequality to arm the new direction.
        dec     1,x               ; Decrement the field at X + 1.
        bne     pause_menu_repeat_done ; Branch on nonzero/inequality to pause_menu_repeat_done.
        ora     MENU_EVENT        ; Combine A with the pending menu edge mask.
        sta     MENU_EVENT        ; Write A to the pending menu edge mask.
        ldu     #pause_menu_repeat_delays ; Load U with pause_menu_repeat_delays.
        lda     2,x               ; Load A with the field at X + 2.
        lda     a,u               ; Load A with a,u.
        sta     1,x               ; Write A to the field at X + 1.
        cmpa    #3                ; Compare A with 3.
        beq     pause_menu_repeat_done ; Branch on zero/equality to pause_menu_repeat_done.
        inc     2,x               ; Increment the field at X + 2.
pause_menu_repeat_done
        rts                       ; Return to the caller.
pause_menu_repeat_arm
        sta     ,x                ; Write A to the field addressed by X.
        lda     #26               ; Start the first repeat interval at 26 input scans.
        sta     1,x               ; Write A to the field at X + 1.
        clr     2,x               ; Clear the field at X + 2.
        rts                       ; Return to the caller.
pause_menu_repeat_reset
        clr     MENU_REPEAT_DIR   ; Clear the armed repeat direction.
        rts                       ; Return to the caller.

; === Table ===
; Name: pause_menu_repeat_delays
; Type: Table
; Category: input
; Summary: Delays in input scans between synthesized direction edges.
; Deep dive: scores-turns-and-pause
; Reads: pause_menu_repeat.
; Writes: None
; Side effects: None
; Invariants: The timer reload index stops advancing when the selected delay reaches three scans.
; === End ===
pause_menu_repeat_delays
        fcb     18,13,9,6,4,3
