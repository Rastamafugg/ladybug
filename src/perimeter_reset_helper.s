; PERF-004 low-RAM gateway for the generated perimeter-reset program.
; The boot-synthesized payload occupies physical page $20 and returns here before PAR5 is
; restored to the game-state page.  This code must remain within $06B2-$07FF.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile copy Inputs: Source and destination identities, bounded count or stream metadata, and any required mapped page
; DOC-002 source-contract mirror profile copy Outputs: Copied, decoded, merged, cached, or addressed data plus caller-visible pointer progress
; DOC-002 source-contract mirror profile copy Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile copy Reads: The declared source stream, table, framebuffer rows, or metadata record
; DOC-002 source-contract mirror profile copy Writes: Only the declared bounded destination record, cache, row range, or scratch fields
; DOC-002 source-contract mirror profile copy Side effects: May temporarily map a required GIME page while moving or decoding data
; DOC-002 source-contract mirror profile copy Invariants: Counts and destination bounds are honored; any temporary GIME mapping is restored before returning unless the routine contract explicitly states otherwise
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned
; DOC-002 source-contract mirror profile root Inputs: Entry-specific machine state and the shared direct-page protocol named by the routine purpose
; DOC-002 source-contract mirror profile root Outputs: Control transfers or status values defined by the routine purpose
; DOC-002 source-contract mirror profile root Clobbers: A, B, D, X, Y, U, and condition codes unless the caller-facing entry contract states otherwise
; DOC-002 source-contract mirror profile root Reads: Always-mapped direct-page protocol state plus the module-owned state required by the selected operation
; DOC-002 source-contract mirror profile root Writes: Module-owned state and mapped hardware registers required to establish or dispatch the operation
; DOC-002 source-contract mirror profile root Side effects: May change mapping, interrupt, rendering, or lifecycle ownership as stated by the routine purpose
; DOC-002 source-contract mirror profile root Invariants: The stack remains balanced and every temporary PAR mapping is restored or deliberately handed off before return
; DOC-002 source-contract mirror contract PERIMETER_RESET_HELPER profile=root: Map and invoke the synthesized perimeter reset payload, then restore PAR5.
; DOC-002 source-contract mirror contract hold_copy_chunk profile=copy: Copy one bounded chunk while constructing or restoring a held presentation surface.
; DOC-002 source-contract mirror contract presentation_attract_phase profile=presentation: Advance the helper-owned attract overlay phase.
; DOC-002 source-contract mirror ends.

        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation_symbols.inc"

        org     $06B2

; The gateway runs from fixed low RAM so changing the $A000 window cannot unmap its executing code.
; === Subroutine ===
; Name: PERIMETER_RESET_HELPER
; Type: Subroutine
; Category: root
; Summary: Run the boot-synthesized perimeter reset while the payload owns PAR5.
; Deep dive: boot-and-bank-mapping
; Arguments: Mapped destination framebuffer
; Returns: CC restored and PAR5 maps page $34
; Clobbers: D, X, Y, U may be changed by payload
; Reads: Generated perimeter program at physical page $20
; Writes: PAR5 and destination perimeter pixels
; Side effects: Changes PAR5 while IRQ and FIRQ are masked, then restores the gameplay page and saved CC.
; Invariants: IRQ and FIRQ are masked throughout the temporary mapping.
; Other entry points: None
; === End ===
PERIMETER_RESET_HELPER
        pshs    cc              ; Save CC on the system stack across the next operation.
        orcc    #$50            ; Mask IRQ and FIRQ while PAR5 points away from gameplay RAM.
        lda     #$20            ; Load physical page $20 with the generated perimeter program into A.
        sta     $FFA5           ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        jsr     $A000           ; Execute the physical-page-$20 reset payload through PAR5.
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     $FFA5           ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        puls    cc,pc           ; Restore the saved interrupt masks and return to the original caller.

PERIMETER_RESET_HELPER_END

; Fixed BUG-010 helper ABI. These jumps remain at fixed addresses so the copied
; presentation module does not need a relocation table.
; === Subroutine ===
; Name: PRESENTATION_HOLD_BEGIN
; Type: Subroutine
; Category: presentation
; Summary: Dispatch to the fixed presentation hold initializer.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground presentation hold request
; Returns: See presentation_hold_begin_impl
; Clobbers: A, CC
; Reads: PRES_HOLD_STATE
; Writes: Hold counters and state on first entry
; Side effects: None
; Invariants: The short branch's address is part of the copied presentation interface.
; Other entry points: None
; === End ===
PRESENTATION_HOLD_BEGIN
        bra     presentation_hold_begin_impl  ; Continue at presentation_hold_begin_impl with the current register state.
; === Subroutine ===
; Name: PRESENTATION_HOLD_TICK
; Type: Subroutine
; Category: presentation
; Summary: Dispatch one unit of presentation hold work.
; Deep dive: screen-flow-and-intermissions
; Arguments: Foreground hold state active
; Returns: Returns to the presentation dispatcher
; Clobbers: D, X, Y, U, CC
; Reads: Hold transaction fields and framebuffer ownership
; Writes: Hold progress, pixels or publication state as needed
; Side effects: None
; Invariants: The branch preserves the caller's return address.
; Other entry points: None
; === End ===
PRESENTATION_HOLD_TICK
        bra     presentation_hold_tick_impl  ; Continue at presentation_hold_tick_impl with the current register state.
; === Subroutine ===
; Name: PRESENTATION_ATTRACT_OVERLAY
; Type: Subroutine
; Category: presentation
; Summary: Dispatch one attract animation overlay refresh attempt.
; Deep dive: screen-flow-and-intermissions
; Arguments: Attract presentation active
; Returns: See presentation_attract_overlay_impl
; Clobbers: D, X, Y, U, CC
; Reads: Attract phase and framebuffer state
; Writes: BACK overlay when accepted
; Side effects: None
; Invariants: The branch preserves the caller's return address.
; Other entry points: None
; === End ===
PRESENTATION_ATTRACT_OVERLAY
        lbra    presentation_attract_overlay_impl  ; Continue at presentation_attract_overlay_impl with the current register state.

PAR1    equ $FFA1
PAR2    equ $FFA2
PAR3    equ $FFA3
PAR4    equ $FFA4
PAR5    equ $FFA5
; === Variable ===
; Name: FB_FRONT_ID
; Type: Variable
; Category: runtime-state
; Summary: Vbord-owned identifier for the framebuffer scanned by the display.
; Deep dive: framebuffer-publication
; Reads: presentation_hold_tick_impl
; Writes: presentation_hold_tick_impl
; Side effects: None
; Invariants: The GIME display offset and FRONT ID change together at the IRQ commit point during gameplay.
; === End ===
FB_FRONT_ID equ $008F
; === Variable ===
; Name: FB_BACK_ID
; Type: Variable
; Category: runtime-state
; Summary: Logical BACK owner byte, adjacent to PENDING.
; Deep dive: framebuffer-publication
; Reads: Shared runtime readers via the fixed address
; Writes: presentation_hold_tick_impl
; Side effects: None
; Invariants: Gameplay prepares the writable owner only when it differs from FRONT. Presentation also uses temporary compatibility owner 2.
; === End ===
FB_BACK_ID equ $0090
; === Variable ===
; Name: PENDING
; Type: Variable
; Category: runtime-state
; Summary: Completed framebuffer waiting for Vbord; compatibility handoff can cancel it.
; Deep dive: framebuffer-publication
; Reads: presentation_hold_tick_impl, presentation_attract_overlay_impl
; Writes: presentation_hold_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PENDING equ $0091
; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: runtime-state
; Summary: 16-bit presentation interval timer sampled by the attract phase selector.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_attract_phase
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_TIMER equ $00B0
; === Variable ===
; Name: PRES_ACTOR_PHASE
; Type: Variable
; Category: runtime-state
; Summary: Last attract actor frame phase scheduled for refresh.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_attract_overlay_impl
; Writes: presentation_attract_overlay_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_ACTOR_PHASE equ $00D3
; Presentation-only count: two BACK pages need the new actor phase.
; $CE is the actor frame scratch in the mutually exclusive Instructions mode.
; Attract hydration forces a phase change before the first refresh check.
; === Variable ===
; Name: PRES_ACTOR_REFRESHES
; Type: Variable
; Category: runtime-state
; Summary: Remaining owner refreshes for the selected attract phase.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_attract_overlay_impl
; Writes: presentation_attract_overlay_impl
; Side effects: None
; Invariants: The attract refresh counter aliases instruction-mode actor scratch at $00CE. The two modes use it at separate times.
; === End ===
PRES_ACTOR_REFRESHES equ $00CE
; === Variable ===
; Name: PRES_HOLD_STATE
; Type: Variable
; Category: runtime-state
; Summary: Compatibility hold, publish and hydration state.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_hold_begin_impl, presentation_hold_tick_impl, presentation_attract_overlay_impl
; Writes: presentation_hold_begin_impl, presentation_hold_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_HOLD_STATE equ $00D4
; === Variable ===
; Name: PRES_HOLD_CHUNK
; Type: Variable
; Category: runtime-state
; Summary: 1 KiB chunk index within the current compatibility page.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_hold_tick_impl, hold_copy_chunk
; Writes: presentation_hold_begin_impl, presentation_hold_tick_impl
; Side effects: None
; Invariants: Eight chunks make an 8 KiB page. Each foreground tick can copy one visible 1 KiB chunk.
; === End ===
PRES_HOLD_CHUNK equ $00D5
; === Variable ===
; Name: PRES_HOLD_SAVED_FRONT
; Type: Variable
; Category: runtime-state
; Summary: Saved FRONT ID and, in the next byte, saved BACK ID.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_hold_tick_impl, hold_copy_chunk
; Writes: presentation_hold_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_HOLD_SAVED_FRONT equ $00D6
; === Variable ===
; Name: PRES_HOLD_SAVED_BACK
; Type: Variable
; Category: runtime-state
; Summary: Second byte of the saved owner pair restored after compatibility publication.
; Deep dive: screen-flow-and-intermissions
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_HOLD_SAVED_BACK equ $00D7
; === Variable ===
; Name: PRES_HOLD_GEN
; Type: Variable
; Category: runtime-state
; Summary: Total number of compatibility chunks copied in this hold.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_hold_tick_impl
; Writes: presentation_hold_begin_impl, presentation_hold_tick_impl
; Side effects: None
; Invariants: The compatibility copy stops after 30 chunks, including only the visible prefix of the fourth page.
; === End ===
PRES_HOLD_GEN equ $00D8
; === Variable ===
; Name: PRES_HOLD_OWNER
; Type: Variable
; Category: runtime-state
; Summary: Current compatibility page index during copy; reused during publication.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_hold_tick_impl, hold_copy_chunk
; Writes: presentation_hold_begin_impl, presentation_hold_tick_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
PRES_HOLD_OWNER equ $00D9
PRES_HOLD_COPY equ $80
PRES_HOLD_PUBLISH equ $81
PRES_HOLD_HYDRATE equ 3
PRES_HOLD_FINAL equ $81
; === Workspace ===
; Name: PRES_DST
; Type: Workspace
; Category: runtime-state
; Summary: Presentation destination pointer alias.
; Deep dive: screen-flow-and-intermissions
; Reads: Shared runtime readers via the fixed address
; Writes: Assigned by the owning runtime or through a pointer
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PRES_DST equ $00AE
; === Workspace ===
; Name: PRES_REMAIN
; Type: Workspace
; Category: runtime-state
; Summary: Remaining attract actor records in the current refresh pass.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_attract_overlay_impl
; Writes: presentation_attract_overlay_impl
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PRES_REMAIN equ $00B9
; === Workspace ===
; Name: PRES_ACTOR_KIND
; Type: Workspace
; Category: runtime-state
; Summary: Scratch row counter during attract sprite refresh.
; Deep dive: screen-flow-and-intermissions
; Reads: presentation_attract_overlay_impl
; Writes: presentation_attract_overlay_impl
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
PRES_ACTOR_KIND equ $00D0
PRESENTATION_MODULE_CAPTURE_BACK equ PRES_MAIN_FB_CAPTURE
PRESENTATION_MODULE_MAP_BACK equ PRES_MODULE_MAP_BACK

; Compatibility publication is a staged copy. The foreground fills visible chunks, then the existing Vbord commit handles the display change.
; === Subroutine ===
; Name: presentation_hold_begin_impl
; Type: Subroutine
; Category: presentation
; Summary: Start a compatibility framebuffer copy if no hold is active.
; Deep dive: screen-flow-and-intermissions
; Arguments: Presentation foreground owns the hold fields
; Returns: Hold state initialized or existing hold retained
; Clobbers: A, CC
; Reads: PRES_HOLD_STATE
; Writes: PRES_HOLD_STATE, PRES_HOLD_GEN, PRES_HOLD_CHUNK, PRES_HOLD_OWNER
; Side effects: None
; Invariants: An active hold keeps its copy progress.
; Other entry points: None
; === End ===
presentation_hold_begin_impl
        tst     PRES_HOLD_STATE  ; Test compatibility hold, publish and hydration state without modifying it.
        bne     phb_done        ; Take phb_done when compatibility hold, publish and hydration state is nonzero.
        clr     PRES_HOLD_GEN   ; Clear total number of compatibility chunks copied in this hold and update the result flags.
        lda     #PRES_HOLD_COPY  ; Load pres hold copy into A.
        sta     PRES_HOLD_STATE  ; Store A in compatibility hold, publish and hydration state.
        clr     PRES_HOLD_CHUNK  ; Clear 1 KiB chunk index within the current compatibility page and update the result flags.
        clr     PRES_HOLD_OWNER  ; Clear current compatibility page index during copy and update the result flags.
phb_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: presentation_hold_tick_impl
; Type: Subroutine
; Category: presentation
; Summary: Advance a bounded copy or complete the compatibility publication handoff.
; Deep dive: screen-flow-and-intermissions
; Arguments: Hold transaction has been started
; Returns: Hold FSM advances when its current step is ready
; Clobbers: D, X, Y, U, CC
; Reads: PENDING, live and saved owner IDs, hold counters and state
; Writes: Compatibility pixels and hold state; owner IDs or PENDING under IRQ mask
; Side effects: Requests or resolves compatibility presentation publication.
; Invariants: No chunk starts while PENDING is set; copy progress stops at 30 visible chunks.
; Other entry points: pht_copy - Copy-phase entry; inspect PENDING and the hold progress counters.
; === End ===
presentation_hold_tick_impl
        lda     PRES_HOLD_STATE  ; Read compatibility hold, publish and hydration state into A.
        cmpa    #PRES_HOLD_PUBLISH  ; Compare A with pres hold publish; keep A intact.
        beq     pht_publish     ; Take pht_publish when A equals pres hold publish.
; Wait for the current publication to finish before choosing the next bounded compatibility copy.
pht_copy
        tst     PENDING         ; Test completed framebuffer waiting for Vbord without modifying it.
        bne     pht_active      ; Branch if this hold tick has no more work to do (Z clear).
        lda     PRES_HOLD_GEN   ; Read total number of compatibility chunks copied in this hold into A.
        cmpa    #30             ; Compare A with 30; keep A intact.
        bhs     pht_request     ; Take pht_request if the unsigned value is at least 30.
        tsta                    ; Test A without modifying it.
        bne     pht_copy_do     ; Take pht_copy_do when A is nonzero.
        tst     PRES_HOLD_OWNER  ; Test current compatibility page index during copy without modifying it.
        bne     pht_copy_do     ; Take pht_copy_do when current compatibility page index during copy is nonzero.
        ldd     FB_FRONT_ID     ; Read vbord-owned identifier for the framebuffer scanned by the display into D.
        std     PRES_HOLD_SAVED_FRONT  ; Store D in saved FRONT ID and, in the next byte, saved BACK ID.
pht_copy_do
        lbsr    hold_copy_chunk  ; Call hold_copy_chunk to copy one visible 1 KiB chunk into its matching compatibility page.
        inc     PRES_HOLD_GEN   ; Increment total number of compatibility chunks copied in this hold and update the result flags.
        inc     PRES_HOLD_CHUNK  ; Increment 1 KiB chunk index within the current compatibility page and update the result flags.
        lda     PRES_HOLD_CHUNK  ; Read 1 KiB chunk index within the current compatibility page into A.
        cmpa    #8              ; Compare A with 8; keep A intact.
        blo     pht_active      ; Branch if this hold tick has no more work to do (unsigned below).
        clr     PRES_HOLD_CHUNK  ; Clear 1 KiB chunk index within the current compatibility page and update the result flags.
        inc     PRES_HOLD_OWNER  ; Increment current compatibility page index during copy and update the result flags.
        lda     PRES_HOLD_GEN   ; Read total number of compatibility chunks copied in this hold into A.
        cmpa    #30             ; Compare A with 30; keep A intact.
        blo     pht_active      ; Branch if this hold tick has no more work to do (unsigned below).
; Change the paired BACK and PENDING bytes under the IRQ mask to hand the completed compatibility image to Vbord.
pht_request
        orcc    #$10            ; Mask IRQ during the shared owner/ready update.
        ldd     #$0201          ; Load compatibility owner 2 and pending flag 1 into D.
        std     FB_BACK_ID      ; Store compatibility BACK=2 and PENDING=1 as one paired update.
        inc     PRES_HOLD_STATE  ; Increment compatibility hold, publish and hydration state and update the result flags.
        lda     PRES_HOLD_STATE  ; Read compatibility hold, publish and hydration state into A.
        andcc   #$EF            ; Release the IRQ mask after the update.
pht_active
        rts                     ; Return to the caller.
; Finish the hold handoff, restoring the saved logical owner IDs or canceling the final pending request.
pht_publish
        dec     PRES_HOLD_OWNER  ; Decrement current compatibility page index during copy and update the result flags.
        beq     pht_cancel_final  ; Take pht_cancel_final when the preceding result was zero.
        tst     PENDING         ; Test completed framebuffer waiting for Vbord without modifying it.
        bne     pht_active      ; Branch if this hold tick has no more work to do (Z clear).
        orcc    #$10            ; Mask IRQ during the shared owner/ready update.
        ; The two saved IDs and the live IDs are adjacent byte pairs.
        ldd     PRES_HOLD_SAVED_FRONT  ; Read saved FRONT ID and, in the next byte, saved BACK ID into D.
        std     FB_FRONT_ID     ; Store D in vbord-owned identifier for the framebuffer scanned by the display.
        clr     PRES_HOLD_OWNER  ; Clear current compatibility page index during copy and update the result flags.
        lda     #PRES_HOLD_HYDRATE  ; Load pres hold hydrate into A.
        sta     PRES_HOLD_STATE  ; Store A in compatibility hold, publish and hydration state.
        andcc   #$EF            ; Release the IRQ mask after the update.
        rts                     ; Return to the caller.
pht_cancel_final
        orcc    #$10            ; Mask IRQ during the shared owner/ready update.
        clr     PENDING         ; Clear completed framebuffer waiting for Vbord and update the result flags.
        clr     PRES_HOLD_OWNER  ; Clear current compatibility page index during copy and update the result flags.
        ; Dispatcher branches on Z: retain presentation ownership on return.
        lda     #PRES_HOLD_HYDRATE  ; Load pres hold hydrate into A.
        sta     PRES_HOLD_STATE  ; Store A in compatibility hold, publish and hydration state.
        andcc   #$EF            ; Release the IRQ mask after the update.
        rts                     ; Return to the caller.
; Copy one 1 KiB visible chunk. The source page is selected through PAR1 and the
; corresponding compatibility page through PAR5. The normal BACK mapping is restored
; before returning to the presentation module.
; === Subroutine ===
; Name: hold_copy_chunk
; Type: Subroutine
; Category: copy
; Summary: Copy one visible 1 KiB chunk into its matching compatibility page.
; Deep dive: framebuffer-publication
; Arguments: Saved FRONT selects source; PRES_HOLD_OWNER and PRES_HOLD_CHUNK select page and offset
; Returns: Normal BACK mappings restored
; Clobbers: D, X, Y, U, CC
; Reads: Saved FRONT, hold indices, page tables and source pixels
; Writes: PAR1, PAR5 and 1 KiB of destination pixels
; Side effects: Temporarily rebinds the source and destination page windows.
; Invariants: Each call copies 512 words at the same offset on source and destination.
; Other entry points: None
; === End ===
hold_copy_chunk
        lda     PRES_HOLD_CHUNK  ; Read 1 KiB chunk index within the current compatibility page into A.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        lsla                    ; Shift A one bit left, shifting the outgoing bit into C.
        clrb                    ; Clear B and update the result flags.
        tfr     d,y             ; Save chunk × $0400 in Y while choosing the two physical pages.
        ldb     PRES_HOLD_OWNER  ; Read current compatibility page index during copy into B.
        ldx     #hold_source_pages  ; Point X to four contiguous physical pages for framebuffer owner B.
        lda     b,x             ; Read X+B in the source chunk into A.
        tst     PRES_HOLD_SAVED_FRONT  ; Test saved FRONT ID and, in the next byte, saved BACK ID without modifying it.
        bne     hold_source_page  ; Take hold_source_page when saved FRONT ID and, in the next byte, saved BACK ID is nonzero.
        adda    #4              ; Advance the owner-B source page by four to select owner A.
; Map the corresponding source and destination pages and use the same 1 KiB offset in both windows.
hold_source_page
        sta     PAR1            ; Map the selected source page at $2000-$3FFF.
        ldx     #hold_destination_pages  ; Point X to hold_destination_pages.
        lda     b,x             ; Read X+B into A.
        sta     PAR5            ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        ldx     #$2000          ; Load base of the first framebuffer CPU window into X.
        tfr     y,d             ; Copy Y into D for the next calculation.
        leax    d,x             ; Set X to X plus d for the next address.
        ldu     #$A000          ; Load base of the PAR5 window into U.
        leau    d,u             ; Set U to U plus d for the next address.
        ldy     #512            ; Use Y to count 512 iterations.
hold_copy_word
        ldd     ,x++            ; Read X in the source chunk, advancing X by 2 into D.
        std     ,u++            ; Write a word from D to U in the compatibility chunk, advancing U by 2.
        leay    -1,y            ; Decrement Y and set Z for the counted-loop exit.
        bne     hold_copy_word  ; Repeat while Y still counts work.
        jsr     PRESENTATION_MODULE_MAP_BACK  ; Call presentation module map back using its shared entry.
        rts                     ; Return after completing the bounded transfer.

; === Subroutine ===
; Name: presentation_attract_overlay_impl
; Type: Subroutine
; Category: presentation
; Summary: Refresh one available BACK owner with the current attract actor phase.
; Deep dive: screen-flow-and-intermissions
; Arguments: Presentation timer and actor state live
; Returns: Refresh counted only after all actor rows are written
; Clobbers: D, X, Y, U, CC
; Reads: PRES_TIMER, phase/refresh counters, PENDING and phase-indexed actor payload
; Writes: BACK pixels, actor scratch, refresh count and PAR5; finish/capture handoff
; Side effects: May hand a completed BACK to capture or publication.
; Invariants: A phase change requests two successful refreshes, one for each BACK owner.
; Other entry points: None
; === End ===
presentation_attract_overlay_impl
        lbsr    presentation_attract_phase  ; Call presentation_attract_phase to derive the repeating attract actor phase from the presentation timer.
        cmpa    PRES_ACTOR_PHASE  ; Compare A with last attract actor frame phase scheduled for refresh; keep A intact.
        beq     pao_refresh_check  ; Take pao_refresh_check when A equals PRES_ACTOR_PHASE.
pao_phase_change
        sta     PRES_ACTOR_PHASE  ; Store A in last attract actor frame phase scheduled for refresh.
        lda     #2              ; Load 2 into A.
        sta     PRES_ACTOR_REFRESHES  ; Store A in remaining owner refreshes for the selected attract phase.
; Keep the outstanding refresh count until preparation succeeds and all actor scanlines have been written.
pao_refresh_check
        tst     PRES_ACTOR_REFRESHES  ; Test remaining owner refreshes for the selected attract phase without modifying it.
        beq     pao_done        ; Branch if no safe or outstanding BACK refresh is available (Z set).
        tst     PENDING         ; Test completed framebuffer waiting for Vbord without modifying it.
        bne     pao_done        ; Branch if no safe or outstanding BACK refresh is available (Z clear).
        jsr     PRES_MAIN_FB_PREPARE  ; Call pres main fb prepare using its shared entry.
        bcs     pao_done        ; Branch if no safe or outstanding BACK refresh is available (C set).
        lda     #$3C            ; Select the bank containing attract sprite streams and destination records.
        sta     PAR5            ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        lda     PRES_ACTOR_PHASE  ; Read last attract actor frame phase scheduled for refresh into A.
        cmpa    #3              ; Compare A with 3; keep A intact.
        bne     pao_phase_ready  ; Take pao_phase_ready when A differs from 3.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
pao_phase_ready
        lsla                    ; Double the selected phase index for the word pointer table.
        ldx     #$BFAA          ; Address the phase-to-stream pointer table on page $3C.
        ldu     a,x             ; Fetch the stream address from the phase pointer table.
        ldx     #$BF80          ; Address the nine actor framebuffer origin records on page $3C.
        lda     #9              ; nine animated actor records
        sta     PRES_REMAIN     ; Store A in remaining attract actor records in the current refresh pass.
; Each record supplies a framebuffer origin. Consume 16 rows of eight native source bytes at 160-byte destination stride.
pao_actor
        ldy     ,x++            ; Fetch the next actor framebuffer origin from its two-byte record.
        lda     #16             ; Load 16 into A.
        sta     PRES_ACTOR_KIND  ; Store A in scratch row counter during attract sprite refresh.
pao_row
        ldd     ,u++            ; Read U in the actor art, advancing U by 2 into D.
        std     ,y++            ; Write a word from D to Y in the BACK actor footprint, advancing Y by 2.
        ldd     ,u++            ; Read U in the actor art, advancing U by 2 into D.
        std     ,y++            ; Write a word from D to Y in the BACK actor footprint, advancing Y by 2.
        ldd     ,u++            ; Read U in the actor art, advancing U by 2 into D.
        std     ,y++            ; Write a word from D to Y in the BACK actor footprint, advancing Y by 2.
        ldd     ,u++            ; Read U in the actor art, advancing U by 2 into D.
        std     ,y++            ; Write a word from D to Y in the BACK actor footprint, advancing Y by 2.
        leay    152,y           ; Skip the remainder of the 160-byte BACK scanline after writing eight bytes.
        dec     PRES_ACTOR_KIND  ; Count down the 16 scanlines in this actor.
        bne     pao_row         ; Repeat at pao_row while the decremented count is nonzero.
        dec     PRES_REMAIN     ; Count down the nine actors in this overlay.
        bne     pao_actor       ; Repeat at pao_actor while the decremented count is nonzero.
pao_after_pass
        ; Count only a completed pixel refresh. A failed prepare leaves the
        ; phase work pending for the next safe BACK.
        dec     PRES_ACTOR_REFRESHES  ; Decrement remaining owner refreshes for the selected attract phase and update the result flags.
        lda     #$34            ; Load physical page $34 for gameplay RAM into A.
        sta     PAR5            ; Write GIME PAR5 to remap the $A000-$BFFF CPU window.
        lda     PRES_HOLD_STATE  ; Read compatibility hold, publish and hydration state into A.
        cmpa    #PRES_HOLD_HYDRATE  ; Compare A with pres hold hydrate; keep A intact.
        beq     pao_capture     ; Branch if hydration owns this completed image (Z set).
        jmp     PRES_MAIN_FB_FINISH  ; Tail-transfer to PRES_MAIN_FB_FINISH with the current caller return address.
pao_done
        rts                     ; Return to the caller.
pao_capture
        jmp     PRESENTATION_MODULE_CAPTURE_BACK  ; Tail-transfer to PRESENTATION_MODULE_CAPTURE_BACK with the current caller return address.

; === Subroutine ===
; Name: presentation_attract_phase
; Type: Subroutine
; Category: presentation
; Summary: Derive the repeating attract actor phase from the presentation timer.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER is a 16-bit timer
; Returns: A is zero before tick 6, otherwise ((timer-6) >> 3) & 3
; Clobbers: D, CC
; Reads: PRES_TIMER
; Writes: None
; Side effects: None
; Invariants: The phase wraps every 32 ticks after the initial delay.
; Other entry points: None
; === End ===
presentation_attract_phase
        ldd     PRES_TIMER      ; Read PRES_TIMER into D.
        subd    #6              ; Delay phase progression for the first six ticks.
        blo     presentation_phase_zero  ; Take presentation_phase_zero when the prior result is unsigned below.
        tfr     b,a             ; Copy B into A for the next calculation.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        lsra                    ; Shift A one bit right, shifting the outgoing bit into C.
        anda    #3              ; Keep the bits of A selected by 3.
        rts                     ; Return to the caller.
presentation_phase_zero
        clra                    ; Clear A and update the result flags.
        rts                     ; Return to the caller.


; === Table ===
; Name: hold_source_pages
; Type: Table
; Category: lookup
; Summary: Four contiguous physical pages for framebuffer owner B; add four for owner A.
; Deep dive: framebuffer-publication
; Reads: hold_copy_chunk
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
hold_source_pages
        fcb     $2C,$2D,$2E,$2F  ; Emit the next entries in index order.
; === Table ===
; Name: hold_destination_pages
; Type: Table
; Category: lookup
; Summary: Four physical compatibility pages filled by the presentation hold copy.
; Deep dive: framebuffer-publication
; Reads: hold_copy_chunk
; Writes: None
; Side effects: None
; Invariants: Read-only data in the indexed order used by the consumer.
; === End ===
hold_destination_pages
        fcb     $28,$29,$2A,$2B  ; Emit the next entries in index order.

PERIMETER_PRESENTATION_HELPER_END
