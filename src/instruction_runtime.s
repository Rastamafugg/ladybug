; DOC-002 source-contract mirror contract recolour_x profile=presentation: Recolour x.
        include "ladybug_shared_mode.inc"
        ifne SHARED_TEXT_ENABLED
; BUG-011 development instruction choreography.  The GMC loader stages this
; image behind the attract bundle in physical page $24; presentation startup
; copies it into boot-only RAM.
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
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror contract apply_persistent_state profile=presentation: Apply persistent state.
; DOC-002 source-contract mirror contract clear_target profile=render: Clear target.
; DOC-002 source-contract mirror contract clear_target_x profile=render: Clear target x.
; DOC-002 source-contract mirror contract draw_coin_reward profile=render: Draw coin reward.
; DOC-002 source-contract mirror contract draw_life_reward profile=render: Draw life reward.
; DOC-002 source-contract mirror contract draw_multiplier_pair profile=render: Draw multiplier pair.
; DOC-002 source-contract mirror contract draw_multipliers profile=render: Draw multipliers.
; DOC-002 source-contract mirror contract draw_hud_event_tiles profile=render: Route one generated instruction event, its selected HUD group/item, and descriptor in X through the common renderer in the complete profile; draw locally in legacy profiles.
; DOC-002 source-contract mirror contract draw_value profile=render: Draw value.
; DOC-002 source-contract mirror contract event_ptr_a profile=copy: Resolve the current development instruction event record into an address.
; DOC-002 source-contract mirror contract instruction_runtime_tick profile=presentation: Advance the development instruction choreography and its persistent state.
; DOC-002 source-contract mirror contract present_death profile=presentation: Apply the development instruction death-presentation event.
; DOC-002 source-contract mirror contract present_player profile=presentation: Apply the development instruction player-presentation event.
; DOC-002 source-contract mirror contract recolour_collectibles profile=render: Recolour collectibles.
; DOC-002 source-contract mirror contract recolour_target profile=render: Recolour target.
; DOC-002 source-contract mirror contract restore_actor profile=render: Restore actor.
; DOC-002 source-contract mirror contract store_owner_state profile=presentation: Store owner state.
; DOC-002 source-contract mirror contract sync_persistent_state profile=presentation: Synchronize persistent state.
; DOC-002 source-contract mirror ends.
        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"

PAR5    equ $FFA5
SPARSE_PLAYER_PAYLOAD_PAGE equ $39
SPARSE_PLAYER_INDEX_ADDR equ $A000
PRESENTATION_MODULE_DRAW equ $0821

; === Variable ===
; Name: PRES_DST
; Type: Variable
; Category: presentation
; Summary: 16-bit drawing destination.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Screen load advances it by one four-byte tile and corrects it at each row wrap.
; === End ===
PRES_DST equ $00AE

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: presentation
; Summary: 16-bit presentation clock.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: timer advances it; screen transitions reset it.
; Side effects: None.
; Invariants: Counts ticks from the active interval entry and wraps modulo 65536.
; === End ===
PRES_TIMER equ $00B0

; === Variable ===
; Name: PRES_OUT
; Type: Variable
; Category: presentation
; Summary: 16-bit phase-owned output cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography uses it as the actor's framebuffer root.
; === End ===
PRES_OUT equ $00B7

; === Variable ===
; Name: PRES_PHASE
; Type: Variable
; Category: presentation
; Summary: Screen-local script phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: $FF requests phase initialization; Instructions increments it after each consumed event.
; === End ===
PRES_PHASE equ $00CA

; === Variable ===
; Name: PRES_ACTOR_FRAME
; Type: Variable
; Category: presentation
; Summary: Current sparse actor frame.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Indexes frame records in the currently selected actor payload.
; === End ===
PRES_ACTOR_FRAME equ $00CE

; === Variable ===
; Name: PRES_HIGHLIGHT
; Type: Variable
; Category: presentation
; Summary: Current colour nibble.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography cycles 1 through 3.
; === End ===
PRES_HIGHLIGHT equ $00CF

; === Variable ===
; Name: PRES_COLOUR_TIMER
; Type: Variable
; Category: presentation
; Summary: Instruction colour dwell counter.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Counts down before the next highlight, then reloads the authored dwell.
; === End ===
PRES_COLOUR_TIMER equ $00D0

; === Variable ===
; Name: PRES_WORK
; Type: Variable
; Category: presentation
; Summary: Phase-owned work byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction rendering uses this as a target, multiplier or death-frame index.
; === End ===
PRES_WORK equ $00D1

; === Variable ===
; Name: PLAYER_FB
; Type: Variable
; Category: presentation
; Summary: 16-bit current player framebuffer root.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Save and restore helpers operate on the active mapped BACK.
; === End ===
PLAYER_FB equ $000B

; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: presentation
; Summary: Player save-under validity flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The actor is restored only when the save record is valid.
; === End ===
PLAYER_BG_VALID equ $006A

; === Variable ===
; Name: PLAYER_OLD_FB
; Type: Variable
; Category: presentation
; Summary: Saved actor framebuffer root.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Restore code reloads it before repainting the previous footprint.
; === End ===
PLAYER_OLD_FB equ $0067

; === Variable ===
; Name: FB_BACK
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Zero means A and nonzero means B.
; === End ===
FB_BACK equ $0090

; Boot scratch is free after handoff.  The development verifier reads this
; compact trace after the uninterrupted choreography reaches its next screen.
; === Variable ===
; Name: IRT_TRACE_MAGIC
; Type: Variable
; Category: presentation
; Summary: Instruction trace signature.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: The development verifier uses $A5 to identify initialized trace data.
; === End ===
IRT_TRACE_MAGIC equ $06AA

; === Variable ===
; Name: IRT_TRACE_COLOURS
; Type: Variable
; Category: presentation
; Summary: Highlight transition count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented when the visible instruction highlight cycles.
; === End ===
IRT_TRACE_COLOURS equ $06AB

; === Variable ===
; Name: IRT_TRACE_CONSUMES
; Type: Variable
; Category: presentation
; Summary: Instruction target consumption count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented once at the consumed-event entry.
; === End ===
IRT_TRACE_CONSUMES equ $06AC

; === Variable ===
; Name: IRT_TRACE_DEATHS
; Type: Variable
; Category: presentation
; Summary: Distinct death-frame transition count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented when the requested frame differs from the last traced frame.
; === End ===
IRT_TRACE_DEATHS equ $06AD

; === Variable ===
; Name: IRT_TRACE_OWNERS
; Type: Variable
; Category: presentation
; Summary: Framebuffer owner coverage mask.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Bit 0 records A and bit 1 records B.
; === End ===
IRT_TRACE_OWNERS equ $06AE

; === Variable ===
; Name: IRT_TRACE_LAST_DEATH
; Type: Variable
; Category: presentation
; Summary: Last traced frame index.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Initialized to $FF so frame zero counts as a transition.
; === End ===
IRT_TRACE_LAST_DEATH equ $06AF

; === Variable ===
; Name: IRT_OWNER_A_PHASE
; Type: Variable
; Category: presentation
; Summary: Start of owner A phase and colour cache.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: The second byte is the highlight, and $FF marks an invalid initial value.
; === End ===
IRT_OWNER_A_PHASE equ $00D2

; === Variable ===
; Name: IRT_OWNER_A_COLOUR
; Type: Variable
; Category: presentation
; Summary: Owner A cached highlight.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: Adjacent to A's cached phase.
; === End ===
IRT_OWNER_A_COLOUR equ $00D3

; === Variable ===
; Name: IRT_OWNER_B_PHASE
; Type: Variable
; Category: presentation
; Summary: Start of owner B phase and colour cache.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: The second byte is the highlight, and $FF marks an invalid initial value.
; === End ===
IRT_OWNER_B_PHASE equ $00D6

; === Variable ===
; Name: IRT_OWNER_B_COLOUR
; Type: Variable
; Category: presentation
; Summary: Owner B cached highlight.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: Adjacent to B's cached phase.
; === End ===
IRT_OWNER_B_COLOUR equ $00D7

        org     $0300

; The development overlay drives a timed lesson with separate persistent pixels and
; transient actor pixels. Compare the clock with the exit tick before touching BACK. Restore
; the old actor before reconciling consumed targets and then draw the current pose last.
;
; === Subroutine ===
; Name: instruction_runtime_tick
; Type: Subroutine
; Category: presentation
; Summary: Advance the development choreography on BACK until the next-screen threshold.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER tracks screen ticks; PRES_PHASE=$FF on entry to the screen.
; Returns: A=0 while active, A=1 at the next-screen threshold.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: Generated event timings, BACK owner, current phase, colour and actor state.
; Writes: Trace, presentation state, owner caches, BACK pixels and underlay.
; Side effects: Requests framebuffer completion through the resident finish helper.
; Invariants: Persistent changes are replayed for each BACK owner before drawing its actor.
; Other entry points: None
; === End ===
instruction_runtime_tick
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #PRESENTATION_INSTRUCTION_NEXT_TICK ; Compare D with next tick, leaving the result in the flags.
        lbhs    irt_complete     ; If unsigned at or above the threshold, return completion to the presentation dispatcher.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
        bcs     irt_active       ; On the prepare helper's carry status, skip actor composition and take the shared active exit.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #$FF             ; Compare A with $FF, leaving the result in the flags.
        beq     irt_init         ; If equal to $FF, seed a fresh lesson and invalidate both owner caches.
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #PRESENTATION_INSTRUCTION_EVENT_COUNT ; Compare A with event count, leaving the result in the flags.
        lbhs    irt_death        ; If unsigned at or above the threshold, choose a frame from the death and angel timeline.

        dec     PRES_COLOUR_TIMER ; Count down instruction colour dwell counter; Z marks zero.
        bne     irt_event        ; While instruction colour dwell counter is nonzero, reconcile BACK and test the current event timing.
        lda     #PRESENTATION_INSTRUCTION_COLOUR_DWELL ; Use colour dwell in A.
        sta     PRES_COLOUR_TIMER ; Save A as the instruction colour dwell counter.
        inc     PRES_HIGHLIGHT   ; Advance current colour nibble by one.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        blo     irt_colour_ready ; If unsigned below the threshold, branch to irt_colour_ready.
        lda     #1               ; Select the first highlight colour after palette wrap.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
irt_colour_ready
        inc     IRT_TRACE_COLOURS ; Advance highlight transition count by one.
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     irt_colour_invalidate ; When hidden framebuffer owner ID is zero, branch to irt_colour_invalidate.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
irt_colour_invalidate
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     1,x              ; Write A to the byte at X+1.
irt_colour_published

; Event words at offsets 0, 2 and 4 are the movement start tick, consumption tick and
; destination cap. Between the first two ticks, advance the sprite root only while the cap
; has not been reached.
irt_event
        lbsr    sync_persistent_state ; Bring the mapped owner's cached phase and colour up to date before drawing.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #PRESENTATION_INSTRUCTION_EVENT_COUNT ; Compare A with event count, leaving the result in the flags.
        lbhs    irt_death        ; If unsigned at or above the threshold, choose a frame from the death and angel timeline.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    ,x               ; Compare elapsed ticks with the event's first motion tick.
        blo     irt_draw_player  ; If unsigned below the threshold, draw the walk pose at the current capped destination.
        cmpd    2,x              ; Compare elapsed ticks with the event's consume threshold.
        lbhs    consume_event    ; If unsigned at or above the threshold, apply this consumed target and its HUD update.
        ldb     PRES_TIMER+1     ; Read the low byte of the 16-bit presentation clock into B.
        bitb    #1               ; Check the clock's low bit to pace movement on alternate ticks.
        beq     irt_draw_player  ; When 1 is zero, draw the walk pose at the current capped destination.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        cmpd    4,x              ; Stop walking when the packed-pixel destination reaches this event's cap.
        bhs     irt_draw_player  ; If unsigned at or above the threshold, draw the walk pose at the current capped destination.
        addd    #1               ; Add 1 to D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
irt_draw_player
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.

; The shared exit records which owner was processed by the lesson, calls the resident
; framebuffer finish helper and returns zero so presentation keeps running the script.
irt_active
        lbsr    store_owner_state ; Record the phase and highlight represented by the current BACK pixels.
        lda     #1               ; Start the owner coverage mask with owner A's bit.
        ldb     FB_BACK          ; Read the hidden framebuffer owner ID into B.
        beq     irt_owner_ready  ; When equal or zero, branch to irt_owner_ready.
        lsla                     ; Double A, shifting its high bit into carry.
irt_owner_ready
        ora     IRT_TRACE_OWNERS ; Combine A with framebuffer owner coverage mask.
        sta     IRT_TRACE_OWNERS ; Save A as the framebuffer owner coverage mask.
        jsr     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.

; Use the uninitialized phase sentinel to reset the lesson. The trace lives above the low
; overlay in retired boot scratch, and each owner cache starts invalid so its first render
; replays the authored state.
irt_init
        lda     #$A5             ; Use $A5 in A.
        sta     IRT_TRACE_MAGIC  ; Save A as the instruction trace signature.
        clr     IRT_TRACE_COLOURS ; Clear highlight transition count to zero.
        clr     IRT_TRACE_CONSUMES ; Clear instruction target consumption count to zero.
        clr     IRT_TRACE_DEATHS ; Clear distinct death-frame transition count to zero.
        clr     IRT_TRACE_OWNERS ; Clear framebuffer owner coverage mask to zero.
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     IRT_TRACE_LAST_DEATH ; Save A as the last traced frame index.
        sta     IRT_OWNER_A_PHASE ; Save A as the start of owner A phase and colour cache.
        sta     IRT_OWNER_A_COLOUR ; Save A as the owner A cached highlight.
        sta     IRT_OWNER_B_PHASE ; Save A as the start of owner B phase and colour cache.
        sta     IRT_OWNER_B_COLOUR ; Save A as the owner B cached highlight.
        clr     PRES_PHASE       ; Clear screen-local script phase to zero.
        lda     #1               ; Begin the lesson with highlight colour 1.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        lda     #PRESENTATION_INSTRUCTION_COLOUR_DWELL ; Use colour dwell in A.
        sta     PRES_COLOUR_TIMER ; Save A as the instruction colour dwell counter.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_0 ; Use anchor 0 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
        lbsr    sync_persistent_state ; Bring the mapped owner's cached phase and colour up to date before drawing.
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.
        bra     irt_active       ; Finish this lesson frame and retain the presentation interval.

irt_complete
        lda     #1               ; Signal that the choreography can hand off to the next screen.
        rts                      ; Return to the calling phase.

; A selects one generated twelve-byte event record; X returns mapped to it.
; === Subroutine ===
; Name: event_ptr_a
; Type: Subroutine
; Category: copy
; Summary: Translate an event number into the mapped address of its twelve-byte record.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A=valid zero-based event number.
; Returns: X=record address; PAR5 maps the event page.
; Clobbers: A, B, X, CC.
; Reads: Event number, generated stride and bundle offset constants.
; Writes: PAR5.
; Side effects: Tail-calls the cold pointer resolver.
; Invariants: Callers must consume fields before mapping a different page.
; Other entry points: None
; === End ===
event_ptr_a
        ldb     #PRESENTATION_INSTRUCTION_EVENT_BYTES ; Use event bytes in B.
        mul                      ; Scale A by event bytes; the unsigned product is in D.
        addd    #PRESENTATION_INSTRUCTION_EVENT_OFFSET ; Add event offset to D.
        jmp     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.

; X points to one generated instruction event. The complete profile routes
; these animated screen-local glyphs through the common HUD renderer.
; === Subroutine ===
; Name: draw_hud_event_tiles
; Type: Subroutine
; Category: render
; Summary: Draw the HUD item associated with a consumed choreography event.
; Deep dive: screen-flow-and-intermissions
; Arguments: Complete: PRES_WORK=event number. Legacy: X=mapped event record.
; Returns: HUD glyphs painted as applicable.
; Clobbers: A, B, X, Y, U and CC via tile/HUD renderer.
; Reads: Event number or fields at record offsets 8 through 11.
; Writes: HUD pixels and render scratch.
; Side effects: Complete dispatches to shared HUD; legacy uses static tile IDs.
; Invariants: A zero legacy destination skips the event draw.
; Other entry points: None
; === End ===
draw_hud_event_tiles
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    #5               ; Compare A with 5, leaving the result in the flags.
        blo     dhe_extra        ; If unsigned below the threshold, branch to dhe_extra.
        cmpa    #12              ; Compare A with 12, leaving the result in the flags.
        blo     dhe_special      ; If unsigned below the threshold, branch to dhe_special.
        beq     dhe_multiplier_two ; When equal or zero, branch to dhe_multiplier_two.
        cmpa    #13              ; Compare A with 13, leaving the result in the flags.
        beq     dhe_multiplier_three ; If equal to 13, branch to dhe_multiplier_three.
        ldb     #5               ; Use 5 in B.
        bra     dhe_multiplier   ; Continue at dhe_multiplier.
dhe_multiplier_two
        ldb     #2               ; Use 2 in B.
        bra     dhe_multiplier   ; Continue at dhe_multiplier.
dhe_multiplier_three
        ldb     #3               ; Use 3 in B.
dhe_multiplier
        lda     #PRESENTATION_HUD_DRAW_MULTIPLIER ; Use hud draw multiplier in A.
        jmp     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.
dhe_special
        suba    #4               ; Subtract 4 from A.
        tfr     a,b              ; Pass the value in A onward in B.
        lda     #PRESENTATION_HUD_DRAW_SPECIAL ; Use hud draw special in A.
        jmp     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.
dhe_extra
        inca                     ; Advance A by one.
        tfr     a,b              ; Pass the value in A onward in B.
        lda     #PRESENTATION_HUD_DRAW_EXTRA ; Use hud draw extra in A.
        jmp     PRES_MAIN_SHARED_HUD ; Paint the HUD group in A with item/argument in B.

; Remove the old sprite before clearing the target it overlapped. Update the HUD for that
; event, apply any reward and advance to the next event or the first death frame.
;
; === Subroutine ===
; Name: consume_event
; Type: Subroutine
; Category: presentation
; Summary: Clear an eaten target, update its HUD and advance to the next actor event.
; Deep dive: screen-flow-and-intermissions
; Arguments: Active event reached its end tick; BACK mapped.
; Returns: Continues through irt_active with A=0.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: PRES_PHASE, current event record and player underlay.
; Writes: Phase, movement cursor, consumption trace, target and HUD pixels.
; Side effects: Switches to the death pose when the skull event is consumed.
; Invariants: Clears the target after restoring its overlapping actor underlay.
; Other entry points: None
; === End ===
consume_event
        inc     IRT_TRACE_CONSUMES ; Advance instruction target consumption count by one.
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        sta     PRES_WORK        ; Save A as the phase-owned work byte.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the target's framebuffer root from the event record.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.

        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        lbsr    draw_hud_event_tiles ; Draw the HUD item associated with a consumed choreography event.

consume_reward
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bne     consume_special  ; If different from 4, branch to consume_special.
        lbsr    draw_life_reward ; Paint the four-tile reserve-life reward.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_1 ; Use anchor 1 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        bra     consume_advance  ; Advance the event phase after the HUD update.
consume_special
        cmpa    #11              ; Compare A with 11, leaving the result in the flags.
        bne     consume_heart    ; If different from 11, branch to consume_heart.
        lbsr    draw_coin_reward ; Paint the four-tile SPECIAL coin reward.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_2 ; Use anchor 2 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        bra     consume_advance  ; Advance the event phase after the HUD update.
consume_heart
        cmpa    #12              ; Compare A with 12, leaving the result in the flags.
        blo     consume_advance  ; If unsigned below the threshold, advance the event phase after the HUD update.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        bhs     consume_advance  ; If unsigned at or above the threshold, advance the event phase after the HUD update.
        lbsr    draw_multipliers ; Paint the current multiplier in both instruction HUD locations.
consume_advance
        inc     PRES_PHASE       ; Advance screen-local script phase by one.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        suba    #1               ; Subtract 1 from A.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        beq     consume_skull    ; If equal to 15, start the death animation at frame zero.
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.
consume_skull
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_ACTOR_FRAME ; Save A as the current sparse actor frame.
        clrb                     ; Clear B to zero.
        lbsr    present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.

; Recolour all letter and heart targets. Consumed black cells remain black.
; === Subroutine ===
; Name: recolour_x
; Type: Subroutine
; Category: render
; Summary: Recolour the fixed X root through the shared sparse target renderer.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK=15, the X selector, and PRES_HIGHLIGHT=colour.
; Returns: Selected nibbles recoloured.
; Clobbers: A, B, X, Y, U, CC via colour renderer.
; Reads: Authored X root and its generated sparse records.
; Writes: Selected BACK pixels, PRES_DST and colour scratch.
; Side effects: Falls through to recolour_target with Y=$7F34.
; Invariants: The X selector must match the fixed destination.
; Other entry points: None
; === End ===
recolour_x
        ldy     #$7F34          ; authored X root: column 13, row 19

; Recolour the complete 2x2 authored surface through its generated sparse
; nibble-selector stream. The stream excludes transparent and pink pixels.
; === Subroutine ===
; Name: recolour_target
; Type: Subroutine
; Category: render
; Summary: Resolve the selected sparse colour stream and apply it to one 16-by-16 target.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK=target ID, PRES_HIGHLIGHT=colour and Y=surface root.
; Returns: Selected nibbles recoloured.
; Clobbers: A, B, X, U, CC via mapped stream renderer.
; Reads: Cold pointer table, sparse stream and BACK pixels.
; Writes: Selected BACK pixels and recolour scratch.
; Side effects: Tail-calls colour_surface with mapped stream in U.
; Invariants: Generated stream selects only pixels eligible to change colour.
; Other entry points: None
; === End ===
recolour_target
        sty     PRES_DST         ; Save Y as the 16-bit drawing destination.
        clra                     ; Clear A to zero.
        ldb     PRES_WORK        ; Read the phase-owned work byte into B.
        lslb                     ; Double B, shifting its high bit into carry.
        rola                     ; Rotate A left through carry.
        addd    #PRESENTATION_INSTRUCTION_COLOUR_POINTERS ; Add colour pointers to D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        ldd     ,x               ; Read the word at X into D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        jmp     PRES_MODULE_COLOUR_SURFACE ; Apply U's sparse nibble stream at X.

; Reconstruct persistent mutations on the currently mapped BACK owner before
; drawing its owner-local actor frame.
; === Subroutine ===
; Name: sync_persistent_state
; Type: Subroutine
; Category: presentation
; Summary: Bring the mapped owner's cached phase and colour up to date before drawing.
; Deep dive: screen-flow-and-intermissions
; Arguments: FB_BACK selects A/B and authoritative phase/colour are ready.
; Returns: Owner cache matches authoritative state.
; Clobbers: A, B, X, Y, U, CC via replay helper.
; Reads: FB_BACK, owner cache, PRES_PHASE and PRES_HIGHLIGHT.
; Writes: Stale BACK pixels and the selected cache record.
; Side effects: Replays mutations only when phase or colour differs.
; Invariants: Cache is keyed per framebuffer owner.
; Other entry points:
;   sps_store - With X already set to the relevant owner cache, write the current phase and colour.
; === End ===
sync_persistent_state
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     sps_selected     ; When hidden framebuffer owner ID is zero, branch to sps_selected.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
sps_selected
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    ,x               ; Compare A with byte at X, leaving the result in the flags.
        bne     sps_apply        ; If different from ,x, replay persistent changes on a stale owner.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    1,x              ; Compare A with byte at X+1, leaving the result in the flags.
        beq     sps_done         ; If equal to 1,x, branch to sps_done.

; Only stale owner state needs replay. Preserve the cache address across the painter because
; resolving cold data and tiles uses X as a scratch pointer.
sps_apply
        pshs    x                ; Save X on the system stack.
        lbsr    apply_persistent_state ; Rebuild consumed targets, HUD rewards and current highlight on BACK.
        puls    x                ; Recover X from the system stack.
        bra     sps_store        ; Stamp the selected owner with the phase and colour just painted.

; === Subroutine ===
; Name: store_owner_state
; Type: Subroutine
; Category: presentation
; Summary: Record the phase and highlight represented by the current BACK pixels.
; Deep dive: screen-flow-and-intermissions
; Arguments: FB_BACK selects the owner just rendered.
; Returns: Owner cache updated.
; Clobbers: A, X, CC.
; Reads: FB_BACK, PRES_PHASE and PRES_HIGHLIGHT.
; Writes: Selected two-byte owner cache.
; Side effects: None.
; Invariants: Both bytes describe the same rendered owner.
; Other entry points: None
; === End ===
store_owner_state
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     sps_store        ; When hidden framebuffer owner ID is zero, stamp the selected owner with the phase and colour just painted.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
sps_store
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        sta     ,x               ; Write A to the byte at X.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        sta     1,x              ; Write A to the byte at X+1.
sps_done
        rts                      ; Return with this owner current or already matching.

; Rebuild a BACK owner from the authoritative script state: consumed records get black
; targets and the corresponding HUD updates, while unconsumed records receive the current
; highlight. Paint the phase-dependent rewards after the target loop.
;
; === Subroutine ===
; Name: apply_persistent_state
; Type: Subroutine
; Category: render
; Summary: Rebuild consumed targets, HUD rewards and current highlight on BACK.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current phase and colour; complete builds pass X=selected owner cache.
; Returns: PRES_HIGHLIGHT restored after drawing.
; Clobbers: A, B, X, Y, U, CC via render helpers.
; Reads: Owner prior phase in complete, current phase, generated event and overlay art.
; Writes: BACK cells, HUD pixels, PRES_WORK and render scratch.
; Side effects: Complete profile can resume replay from a valid cached phase.
; Invariants: Events below current phase are consumed; remaining targets receive the current highlight.
; Other entry points: None
; === End ===
apply_persistent_state
        lda ,x                   ; Read the byte at X into A.
        cmpa #16                 ; Compare A with 16, leaving the result in the flags.
        bls aps_prior_ready      ; If unsigned at or below the threshold, branch to aps_prior_ready.
        clra                     ; Clear A to zero.
aps_prior_ready
        pshs a                   ; Save A on the system stack.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        pshs    a                ; Save A on the system stack.
        lbsr    draw_value       ; Paint the three-tile value legend for the active highlight colour.
        lda 1,s                  ; Read the byte at S+1 into A.
        sta PRES_WORK            ; Save A as the phase-owned work byte.
        cmpa #15                 ; Compare A with 15, leaving the result in the flags.
        bhs aps_events_done      ; If unsigned at or above the threshold, branch to aps_events_done.
aps_event
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    PRES_PHASE       ; Compare A with screen-local script phase, leaving the result in the flags.
        bhs     aps_unconsumed   ; If unsigned at or above the threshold, recolour this target without marking it consumed.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the selected event's target framebuffer root.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        lbsr    draw_hud_event_tiles ; Draw the HUD item associated with a consumed choreography event.
        bra     aps_next         ; Continue at aps_next.
aps_unconsumed
        lda     ,s               ; Read the byte at S into A.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the selected event's target framebuffer root.
        tfr     d,y              ; Pass the value in D onward in Y.
        lbsr    recolour_target  ; Resolve the selected sparse colour stream and apply it to one 16-by-16 target.
aps_next
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        blo     aps_event        ; If unsigned below the threshold, reconcile the next letter or heart on this owner.
aps_events_done
        lbsr    recolour_x       ; Recolour the fixed X root through the shared sparse target renderer.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #5               ; Compare A with 5, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        lbsr    draw_life_reward ; Paint the four-tile reserve-life reward.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #12              ; Compare A with 12, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        lbsr    draw_coin_reward ; Paint the four-tile SPECIAL coin reward.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #13              ; Compare A with 13, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        suba    #1               ; Subtract 1 from A.
        cmpa    #14              ; Compare A with 14, leaving the result in the flags.
        bls     aps_multiplier_ready ; If unsigned at or below the threshold, branch to aps_multiplier_ready.
        lda     #14              ; Use 14 in A.
aps_multiplier_ready
        sta     PRES_WORK        ; Save A as the phase-owned work byte.
        lbsr    draw_multipliers ; Paint the current multiplier in both instruction HUD locations.
aps_done
        puls    a                ; Recover A from the system stack.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        leas 1,s                 ; Discard 1 bytes from the stack frame.
        rts                      ; Return with the original highlight restored.

; === Subroutine ===
; Name: clear_target
; Type: Subroutine
; Category: render
; Summary: Clear the target saved in PRES_DST to black.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_DST=16-by-16 BACK target.
; Returns: Target black; X advances sixteen scanlines and Y reaches zero.
; Clobbers: A, B, X, Y, CC.
; Reads: PRES_DST.
; Writes: 128 pixel bytes in sixteen scanlines.
; Side effects: Falls through to clear_target_x.
; Invariants: Each scanline spans eight packed pixel bytes.
; Other entry points: None
; === End ===
clear_target
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.

; === Subroutine ===
; Name: clear_target_x
; Type: Subroutine
; Category: render
; Summary: Clear a 16-by-16 target at an explicit address.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=target root in mapped BACK.
; Returns: X advances sixteen scanlines and Y reaches zero.
; Clobbers: A, B, X, Y, CC.
; Reads: X.
; Writes: 128 pixel bytes in sixteen scanlines.
; Side effects: None.
; Invariants: Video stride is 160 bytes per scanline.
; Other entry points: None
; === End ===
clear_target_x
        ldy     #16              ; Point Y at 16.
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
ct_row
        std     ,x               ; Write D to the word at X.
        std     2,x              ; Write D to the word at X+2.
        std     4,x              ; Write D to the word at X+4.
        std     6,x              ; Write D to the word at X+6.
        leax    160,x            ; Step down one packed framebuffer scanline.
        leay    -1,y             ; Count down one 16-pixel row and set Z on completion.
        bne     ct_row           ; While -1,y is nonzero, clear another scanline of the target rectangle.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_value
; Type: Subroutine
; Category: render
; Summary: Paint the three-tile value legend for the active highlight colour.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_HIGHLIGHT=1 red, 2 yellow, otherwise blue.
; Returns: Value legend painted.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: PRES_HIGHLIGHT and generated colour-specific tile IDs.
; Writes: Three adjacent BACK tiles.
; Side effects: May select atlas pages through the tile renderer.
; Invariants: Each destination advances by four bytes.
; Other entry points: None
; === End ===
draw_value
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     dv_red           ; If equal to 1, branch to dv_red.
        cmpa    #2               ; Compare A with 2, leaving the result in the flags.
        beq     dv_yellow        ; If equal to 2, branch to dv_yellow.
        ldb     #PRESENTATION_INSTRUCTION_VALUE_BLUE_0 ; Use value blue 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_BLUE_1 ; Use value blue 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_BLUE_2 ; Point X at value blue 2.
        bra     draw_value_tiles ; Continue at draw_value_tiles.
dv_yellow
        ldb     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_0 ; Use value yellow 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_1 ; Use value yellow 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_2 ; Point X at value yellow 2.
        bra     draw_value_tiles ; Continue at draw_value_tiles.
dv_red
        ldb     #PRESENTATION_INSTRUCTION_VALUE_RED_0 ; Use value red 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_RED_1 ; Use value red 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_RED_2 ; Point X at value red 2.
draw_value_tiles
        pshs    a,x              ; Save A, X on the system stack.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST ; Point Y at value dst.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    a,x              ; Recover A, X from the system stack.
        pshs    x                ; Save X on the system stack.
        tfr     a,b              ; Pass the value in A onward in B.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST+4 ; Point Y at value dst+4.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x                ; Recover X from the system stack.
        tfr     x,d              ; Pass the value in X onward in D.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST+8 ; Point Y at value dst+8.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: draw_life_reward
; Type: Subroutine
; Category: render
; Summary: Paint the four-tile reserve-life reward.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK contains the Instructions scene.
; Returns: Reward through shared draw_reward loop.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: life_tiles and authored destination.
; Writes: One 16-by-16 BACK icon.
; Side effects: Selects the life tile list and joins the common renderer.
; Invariants: Tile IDs are in top-left, top-right, bottom-left, bottom-right order.
; Other entry points: None
; === End ===
draw_life_reward
        ldx     #life_tiles      ; Point X at life_tiles.
        ldy     #PRESENTATION_INSTRUCTION_LIFE_DST ; Point Y at life dst.
        bra     draw_reward      ; Continue at draw_reward.

; === Subroutine ===
; Name: draw_coin_reward
; Type: Subroutine
; Category: render
; Summary: Paint the four-tile SPECIAL coin reward.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK contains the Instructions scene.
; Returns: Reward through shared draw_reward loop.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: coin_tiles and authored destination.
; Writes: One 16-by-16 BACK icon.
; Side effects: Selects the coin tile list and falls through to the common renderer.
; Invariants: Tile IDs are in top-left, top-right, bottom-left, bottom-right order.
; Other entry points:
;   draw_reward - X points to four tile IDs and Y to the top-left reward destination.
; === End ===
draw_coin_reward
        ldx     #coin_tiles      ; Point X at coin_tiles.
        ldy     #PRESENTATION_INSTRUCTION_COIN_DST ; Point Y at coin dst.
draw_reward
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    1276,y           ; Advance Y by 1276 to the next position.
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     ,x               ; Read the byte at X into B.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: draw_multipliers
; Type: Subroutine
; Category: render
; Summary: Paint the current multiplier in both instruction HUD locations.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK selects one of events 12 through 14.
; Returns: Two multiplier fields painted.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: PRES_WORK and multiplier_tiles.
; Writes: Four BACK tiles across the two fields.
; Side effects: Falls through to the pair painter for the second field.
; Invariants: Each multiplier entry supplies two horizontal tiles.
; Other entry points: None
; === End ===
draw_multipliers
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        suba    #12              ; Subtract 12 from A.
        lsla                     ; Double A, shifting its high bit into carry.
        leax    multiplier_tiles,pcr ; Address multiplier tiles relative to the current code in X.
        leax    a,x              ; Advance X by A to the next position.
        pshs    x                ; Save X on the system stack.
        ldy     #PRESENTATION_INSTRUCTION_MULTIPLIER_0 ; Point Y at multiplier 0.
        bsr     draw_multiplier_pair ; Paint a left/right multiplier glyph pair at one HUD destination.
        puls    x                ; Recover X from the system stack.
        ldy     #PRESENTATION_INSTRUCTION_MULTIPLIER_1 ; Point Y at multiplier 1.

; === Subroutine ===
; Name: draw_multiplier_pair
; Type: Subroutine
; Category: render
; Summary: Paint a left/right multiplier glyph pair at one HUD destination.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=two tile IDs; Y=left destination.
; Returns: Pair painted.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Two bytes at X.
; Writes: Two neighboring BACK tiles.
; Side effects: Tail-calls tile renderer for the right tile.
; Invariants: X and Y are saved across drawing the first half.
; Other entry points: None
; === End ===
draw_multiplier_pair
        pshs    x,y              ; Save X, Y on the system stack.
        ldb     ,x               ; Read the byte at X into B.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     1,x              ; Read the byte at X+1 into B.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: restore_actor
; Type: Subroutine
; Category: render
; Summary: Restore the previous actor underlay if the resident save record is valid.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK and resident player save state identify the active underlay.
; Returns: Actor pixels restored when valid; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via restore helper.
; Reads: PLAYER_BG_VALID, PLAYER_OLD_FB and saved underlay.
; Writes: PLAYER_FB, BACK and PAR5.
; Side effects: Returns promptly when there is no underlay.
; Invariants: Restoration precedes target recolour or new actor capture.
; Other entry points: None
; === End ===
restore_actor
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        tst     PLAYER_BG_VALID  ; Test the player save-under validity flag for zero or a set sign bit.
        beq     restore_done     ; When player save-under validity flag is zero, branch to restore_done.
        ldd     PLAYER_OLD_FB    ; Read the saved actor framebuffer root into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_RESTORE_PLAYER ; Restore captured player underlay at PLAYER_FB.
restore_done
        rts                      ; Return with the old underlay restored if it was valid.

; === Subroutine ===
; Name: present_player
; Type: Subroutine
; Category: render
; Summary: Save the new underlay and composite the east-facing walk pose.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_OUT=actor root and PRES_TIMER=animation clock.
; Returns: Actor drawn; selected sparse frame page remains mapped.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: PRES_OUT, timer, old save state and sparse frame index.
; Writes: Player save-under, actor frame and BACK pixels.
; Side effects: Restores the previous footprint before taking the new capture.
; Invariants: Four east-facing frames cycle using timer bits 3 and 4.
; Other entry points: None
; === End ===
present_player
        bsr     restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
player_underlay_saved
        lda     PRES_TIMER+1     ; Read the low byte of the 16-bit presentation clock into A.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        anda    #3               ; Mask A with 3.
        adda    #4               ; Add 4 to A.
        sta     PRES_ACTOR_FRAME ; Save A as the current sparse actor frame.
        lda     #SPARSE_PLAYER_PAYLOAD_PAGE ; Use sparse player payload page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        ldb     #3               ; Use 3 in B.
        mul                      ; Scale A by 3; the unsigned product is in D.
        ldx     #SPARSE_PLAYER_INDEX_ADDR ; Point X at sparse player index addr.
        leax    d,x              ; Advance X by D to the next position.
        ldu     1,x              ; Read the word at X+1 into U.
        lda     ,x               ; Read the byte at X into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     PRES_OUT         ; Read the 16-bit phase-owned output cursor into X.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: irt_death
; Type: Subroutine
; Category: presentation
; Summary: Choose impact, timed death animation or final angel pose and finish the frame.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER is the current choreography tick; event sequence complete.
; Returns: Continues through irt_active with A=0.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: Elapsed time and generated animation thresholds.
; Writes: PRES_WORK, final actor destination and BACK through present_death.
; Side effects: Transitions to angel at the absolute threshold.
; Invariants: Impact precedes the timed frame sequence.
; Other entry points: None
; === End ===
irt_death
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #PRESENTATION_INSTRUCTION_ANGEL_TICK ; Compare D with angel tick, leaving the result in the flags.
        bhs     death_angel      ; If unsigned at or above the threshold, branch to death_angel.
        subd    #PRESENTATION_INSTRUCTION_DEATH_TICK+30 ; Subtract death tick+30 from D.
        blo     death_impact     ; If unsigned below the threshold, branch to death_impact.
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
death_divide
        cmpd    #5               ; Compare D with 5, leaving the result in the flags.
        blo     death_index_ready ; If unsigned below the threshold, branch to death_index_ready.
        subd    #5               ; Subtract 5 from D.
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
        bra     death_divide     ; Continue at death_divide.
death_impact
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
death_index_ready
        ldb     PRES_WORK        ; Read the phase-owned work byte into B.
        bsr     present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.
death_angel
        ldd     #PRESENTATION_INSTRUCTION_ANGEL_DST ; Use angel dst in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        ldb     #PRESENTATION_INSTRUCTION_DEATH_COUNT-1 ; Use death count-1 in B.
        bsr     present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.

; Record frame transitions once, restore the previous actor underlay, then clear the skull
; before capturing the next underlay. The final angel has a freshly cleared destination
; before its sparse pixels are drawn.
;
; === Subroutine ===
; Name: present_death
; Type: Subroutine
; Category: render
; Summary: Restore the old actor, clear the skull, and draw the selected death or angel sprite.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=death frame index; PRES_OUT=actor root.
; Returns: Frame drawn and traced; no register status.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: Frame index, cold frame directory and player underlay.
; Writes: Skull/actor pixels, player save-under, frame and development trace.
; Side effects: Counts a transition only when the selected frame changes.
; Invariants: The final angel frame clears its destination before compositing.
; Other entry points: None
; === End ===
present_death
        stb     PRES_ACTOR_FRAME ; Save B as the current sparse actor frame.
        cmpb    IRT_TRACE_LAST_DEATH ; Compare B with last traced frame index, leaving the result in the flags.
        beq     death_traced     ; If equal to last traced frame index, branch to death_traced.
        stb     IRT_TRACE_LAST_DEATH ; Save B as the last traced frame index.
        inc     IRT_TRACE_DEATHS ; Advance distinct death-frame transition count by one.
death_traced
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        ldx     #PRESENTATION_INSTRUCTION_SKULL_DST ; Point X at skull dst.
        lbsr    clear_target_x   ; Clear a 16-by-16 target at an explicit address.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        cmpa    #PRESENTATION_INSTRUCTION_DEATH_COUNT-1 ; Compare A with death count-1, leaving the result in the flags.
        bne     death_surface_ready ; If different from death count-1, branch to death_surface_ready.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.
death_surface_ready
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        ldb     #2               ; Use 2 in B.
        mul                      ; Scale A by 2; the unsigned product is in D.
        addd    #PRESENTATION_INSTRUCTION_DEATH_POINTERS ; Add death pointers to D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        ldd     ,x               ; Read the word at X into D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     PRES_OUT         ; Read the 16-bit phase-owned output cursor into X.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
death_frame_published
death_drawn
        rts                      ; Return after drawing the selected death frame.

; === Table ===
; Name: life_tiles
; Type: Table
; Category: presentation
; Summary: Static tile IDs for the reserve-life reward.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_life_reward via draw_reward.
; Writes: None.
; Side effects: None.
; Invariants: Four bytes in top-left, top-right, bottom-left, bottom-right order.
; === End ===
life_tiles
        fcb     PRESENTATION_INSTRUCTION_LIFE_0,PRESENTATION_INSTRUCTION_LIFE_1
        fcb     PRESENTATION_INSTRUCTION_LIFE_2,PRESENTATION_INSTRUCTION_LIFE_3

; === Table ===
; Name: coin_tiles
; Type: Table
; Category: presentation
; Summary: Static tile IDs for the SPECIAL coin reward.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_coin_reward via draw_reward.
; Writes: None.
; Side effects: None.
; Invariants: Four bytes in top-left, top-right, bottom-left, bottom-right order.
; === End ===
coin_tiles
        fcb     PRESENTATION_INSTRUCTION_COIN_0,PRESENTATION_INSTRUCTION_COIN_1
        fcb     PRESENTATION_INSTRUCTION_COIN_2,PRESENTATION_INSTRUCTION_COIN_3

; === Table ===
; Name: multiplier_tiles
; Type: Table
; Category: presentation
; Summary: Tile pairs for the instruction multipliers.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_multipliers and draw_multiplier_pair.
; Writes: None.
; Side effects: None.
; Invariants: The left/right pairs represent x2, x3 and x5 in consumed-event order.
; === End ===
multiplier_tiles
        fcb     PRESENTATION_INSTRUCTION_X2_0,PRESENTATION_INSTRUCTION_X2_1
        fcb     PRESENTATION_INSTRUCTION_X3_0,PRESENTATION_INSTRUCTION_X3_1
        fcb     PRESENTATION_INSTRUCTION_X5_0,PRESENTATION_INSTRUCTION_X5_1

instruction_runtime_end

        else
; BUG-011 development instruction choreography.  The GMC loader stages this
; image behind the attract bundle in physical page $24; presentation startup
; copies it into boot-only RAM.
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
; DOC-002 source-contract mirror profile render Inputs: Current render intent, selected actor or tile state, and a valid BACK or staging destination
; DOC-002 source-contract mirror profile render Outputs: Updated destination pixels and any owner-local history required by later restoration
; DOC-002 source-contract mirror profile render Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile render Reads: Authoritative gameplay state, immutable art streams, and current owner-local background metadata
; DOC-002 source-contract mirror profile render Writes: BACK or staging pixels, render scratch, and owner-local save-under or damage metadata
; DOC-002 source-contract mirror profile render Side effects: Changes a non-visible composition surface or its metadata
; DOC-002 source-contract mirror profile render Invariants: The routine never selects the visible FRONT surface; temporary PAR5 mappings expire or restore before return
; DOC-002 source-contract mirror contract apply_persistent_state profile=presentation: Apply persistent state.
; DOC-002 source-contract mirror contract clear_target profile=render: Clear target.
; DOC-002 source-contract mirror contract clear_target_x profile=render: Clear target x.
; DOC-002 source-contract mirror contract draw_coin_reward profile=render: Draw coin reward.
; DOC-002 source-contract mirror contract draw_life_reward profile=render: Draw life reward.
; DOC-002 source-contract mirror contract draw_multiplier_pair profile=render: Draw multiplier pair.
; DOC-002 source-contract mirror contract draw_multipliers profile=render: Draw multipliers.
; DOC-002 source-contract mirror contract draw_hud_event_tiles profile=render: Route one generated instruction event, its selected HUD group/item, and descriptor in X through the common renderer in the complete profile; draw locally in legacy profiles.
; DOC-002 source-contract mirror contract draw_value profile=render: Draw value.
; DOC-002 source-contract mirror contract event_ptr_a profile=copy: Resolve the current development instruction event record into an address.
; DOC-002 source-contract mirror contract instruction_runtime_tick profile=presentation: Advance the development instruction choreography and its persistent state.
; DOC-002 source-contract mirror contract present_death profile=presentation: Apply the development instruction death-presentation event.
; DOC-002 source-contract mirror contract present_player profile=presentation: Apply the development instruction player-presentation event.
; DOC-002 source-contract mirror contract recolour_collectibles profile=render: Recolour collectibles.
; DOC-002 source-contract mirror contract recolour_target profile=render: Recolour target.
; DOC-002 source-contract mirror contract restore_actor profile=render: Restore actor.
; DOC-002 source-contract mirror contract store_owner_state profile=presentation: Store owner state.
; DOC-002 source-contract mirror contract sync_persistent_state profile=presentation: Synchronize persistent state.
; DOC-002 source-contract mirror ends.
        pragma  nodollarlocal,6809
        setdp   $00
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"

PAR5    equ $FFA5
SPARSE_PLAYER_PAYLOAD_PAGE equ $39
SPARSE_PLAYER_INDEX_ADDR equ $A000
PRESENTATION_MODULE_DRAW equ $0821

; === Variable ===
; Name: PRES_DST
; Type: Variable
; Category: presentation
; Summary: 16-bit drawing destination.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Screen load advances it by one four-byte tile and corrects it at each row wrap.
; === End ===
PRES_DST equ $00AE

; === Variable ===
; Name: PRES_TIMER
; Type: Variable
; Category: presentation
; Summary: 16-bit presentation clock.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: timer advances it; screen transitions reset it.
; Side effects: None.
; Invariants: Counts ticks from the active interval entry and wraps modulo 65536.
; === End ===
PRES_TIMER equ $00B0

; === Variable ===
; Name: PRES_OUT
; Type: Variable
; Category: presentation
; Summary: 16-bit phase-owned output cursor.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography uses it as the actor's framebuffer root.
; === End ===
PRES_OUT equ $00B7

; === Variable ===
; Name: PRES_PHASE
; Type: Variable
; Category: presentation
; Summary: Screen-local script phase.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: $FF requests phase initialization; Instructions increments it after each consumed event.
; === End ===
PRES_PHASE equ $00CA

; === Variable ===
; Name: PRES_ACTOR_FRAME
; Type: Variable
; Category: presentation
; Summary: Current sparse actor frame.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Indexes frame records in the currently selected actor payload.
; === End ===
PRES_ACTOR_FRAME equ $00CE

; === Variable ===
; Name: PRES_HIGHLIGHT
; Type: Variable
; Category: presentation
; Summary: Current colour nibble.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction choreography cycles 1 through 3.
; === End ===
PRES_HIGHLIGHT equ $00CF

; === Variable ===
; Name: PRES_COLOUR_TIMER
; Type: Variable
; Category: presentation
; Summary: Instruction colour dwell counter.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Counts down before the next highlight, then reloads the authored dwell.
; === End ===
PRES_COLOUR_TIMER equ $00D0

; === Variable ===
; Name: PRES_WORK
; Type: Variable
; Category: presentation
; Summary: Phase-owned work byte.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Instruction rendering uses this as a target, multiplier or death-frame index.
; === End ===
PRES_WORK equ $00D1

; === Variable ===
; Name: PLAYER_FB
; Type: Variable
; Category: presentation
; Summary: 16-bit current player framebuffer root.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Save and restore helpers operate on the active mapped BACK.
; === End ===
PLAYER_FB equ $000B

; === Variable ===
; Name: PLAYER_BG_VALID
; Type: Variable
; Category: presentation
; Summary: Player save-under validity flag.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: The actor is restored only when the save record is valid.
; === End ===
PLAYER_BG_VALID equ $006A

; === Variable ===
; Name: PLAYER_OLD_FB
; Type: Variable
; Category: presentation
; Summary: Saved actor framebuffer root.
; Deep dive: screen-flow-and-intermissions
; Reads: The active phase or its resident helper.
; Writes: The active phase or its resident helper.
; Side effects: None.
; Invariants: Restore code reloads it before repainting the previous footprint.
; === End ===
PLAYER_OLD_FB equ $0067

; === Variable ===
; Name: FB_BACK
; Type: Variable
; Category: framebuffer
; Summary: Hidden framebuffer owner ID.
; Deep dive: framebuffer-publication
; Reads: The active phase or its resident helper.
; Writes: Resident publication path and the two-owner presentation hydration path.
; Side effects: None.
; Invariants: Zero means A and nonzero means B.
; === End ===
FB_BACK equ $0090

; Boot scratch is free after handoff.  The development verifier reads this
; compact trace after the uninterrupted choreography reaches its next screen.
; === Variable ===
; Name: IRT_TRACE_MAGIC
; Type: Variable
; Category: presentation
; Summary: Instruction trace signature.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: The development verifier uses $A5 to identify initialized trace data.
; === End ===
IRT_TRACE_MAGIC equ $06AA

; === Variable ===
; Name: IRT_TRACE_COLOURS
; Type: Variable
; Category: presentation
; Summary: Highlight transition count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented when the visible instruction highlight cycles.
; === End ===
IRT_TRACE_COLOURS equ $06AB

; === Variable ===
; Name: IRT_TRACE_CONSUMES
; Type: Variable
; Category: presentation
; Summary: Instruction target consumption count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented once at the consumed-event entry.
; === End ===
IRT_TRACE_CONSUMES equ $06AC

; === Variable ===
; Name: IRT_TRACE_DEATHS
; Type: Variable
; Category: presentation
; Summary: Distinct death-frame transition count.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Incremented when the requested frame differs from the last traced frame.
; === End ===
IRT_TRACE_DEATHS equ $06AD

; === Variable ===
; Name: IRT_TRACE_OWNERS
; Type: Variable
; Category: presentation
; Summary: Framebuffer owner coverage mask.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Bit 0 records A and bit 1 records B.
; === End ===
IRT_TRACE_OWNERS equ $06AE

; === Variable ===
; Name: IRT_TRACE_LAST_DEATH
; Type: Variable
; Category: presentation
; Summary: Last traced frame index.
; Deep dive: screen-flow-and-intermissions
; Reads: Development Instructions tick; read after its uninterrupted run for verification.
; Writes: Development Instructions tick; read after its uninterrupted run for verification.
; Side effects: None.
; Invariants: Initialized to $FF so frame zero counts as a transition.
; === End ===
IRT_TRACE_LAST_DEATH equ $06AF

; === Variable ===
; Name: IRT_OWNER_A_PHASE
; Type: Variable
; Category: presentation
; Summary: Start of owner A phase and colour cache.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: The second byte is the highlight, and $FF marks an invalid initial value.
; === End ===
IRT_OWNER_A_PHASE equ $00D2

; === Variable ===
; Name: IRT_OWNER_A_COLOUR
; Type: Variable
; Category: presentation
; Summary: Owner A cached highlight.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: Adjacent to A's cached phase.
; === End ===
IRT_OWNER_A_COLOUR equ $00D3

; === Variable ===
; Name: IRT_OWNER_B_PHASE
; Type: Variable
; Category: presentation
; Summary: Start of owner B phase and colour cache.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: The second byte is the highlight, and $FF marks an invalid initial value.
; === End ===
IRT_OWNER_B_PHASE equ $00D6

; === Variable ===
; Name: IRT_OWNER_B_COLOUR
; Type: Variable
; Category: presentation
; Summary: Owner B cached highlight.
; Deep dive: screen-flow-and-intermissions
; Reads: Instruction BACK reconciliation and owner-state bookkeeping.
; Writes: Instruction BACK reconciliation and owner-state bookkeeping.
; Side effects: None.
; Invariants: Adjacent to B's cached phase.
; === End ===
IRT_OWNER_B_COLOUR equ $00D7

        org     $0300

; The development overlay drives a timed lesson with separate persistent pixels and
; transient actor pixels. Compare the clock with the exit tick before touching BACK. Restore
; the old actor before reconciling consumed targets and then draw the current pose last.
;
; === Subroutine ===
; Name: instruction_runtime_tick
; Type: Subroutine
; Category: presentation
; Summary: Advance the development choreography on BACK until the next-screen threshold.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER tracks screen ticks; PRES_PHASE=$FF on entry to the screen.
; Returns: A=0 while active, A=1 at the next-screen threshold.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: Generated event timings, BACK owner, current phase, colour and actor state.
; Writes: Trace, presentation state, owner caches, BACK pixels and underlay.
; Side effects: Requests framebuffer completion through the resident finish helper.
; Invariants: Persistent changes are replayed for each BACK owner before drawing its actor.
; Other entry points: None
; === End ===
instruction_runtime_tick
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #PRESENTATION_INSTRUCTION_NEXT_TICK ; Compare D with next tick, leaving the result in the flags.
        lbhs    irt_complete     ; If unsigned at or above the threshold, return completion to the presentation dispatcher.
        jsr     PRES_MAIN_FB_PREPARE ; Acquire and map BACK for this render pass.
        bcs     irt_active       ; On the prepare helper's carry status, skip actor composition and take the shared active exit.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #$FF             ; Compare A with $FF, leaving the result in the flags.
        beq     irt_init         ; If equal to $FF, seed a fresh lesson and invalidate both owner caches.
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #PRESENTATION_INSTRUCTION_EVENT_COUNT ; Compare A with event count, leaving the result in the flags.
        lbhs    irt_death        ; If unsigned at or above the threshold, choose a frame from the death and angel timeline.

        dec     PRES_COLOUR_TIMER ; Count down instruction colour dwell counter; Z marks zero.
        bne     irt_event        ; While instruction colour dwell counter is nonzero, reconcile BACK and test the current event timing.
        lda     #PRESENTATION_INSTRUCTION_COLOUR_DWELL ; Use colour dwell in A.
        sta     PRES_COLOUR_TIMER ; Save A as the instruction colour dwell counter.
        inc     PRES_HIGHLIGHT   ; Advance current colour nibble by one.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        blo     irt_colour_ready ; If unsigned below the threshold, branch to irt_colour_ready.
        lda     #1               ; Select the first highlight colour after palette wrap.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
irt_colour_ready
        inc     IRT_TRACE_COLOURS ; Advance highlight transition count by one.
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     irt_colour_invalidate ; When hidden framebuffer owner ID is zero, branch to irt_colour_invalidate.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
irt_colour_invalidate
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     1,x              ; Write A to the byte at X+1.
irt_colour_published

; Event words at offsets 0, 2 and 4 are the movement start tick, consumption tick and
; destination cap. Between the first two ticks, advance the sprite root only while the cap
; has not been reached.
irt_event
        lbsr    sync_persistent_state ; Bring the mapped owner's cached phase and colour up to date before drawing.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #PRESENTATION_INSTRUCTION_EVENT_COUNT ; Compare A with event count, leaving the result in the flags.
        lbhs    irt_death        ; If unsigned at or above the threshold, choose a frame from the death and angel timeline.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    ,x               ; Compare elapsed ticks with the event's first motion tick.
        blo     irt_draw_player  ; If unsigned below the threshold, draw the walk pose at the current capped destination.
        cmpd    2,x              ; Compare elapsed ticks with the event's consume threshold.
        bhs     consume_event    ; If unsigned at or above the threshold, apply this consumed target and its HUD update.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        cmpd    4,x              ; Stop walking when the packed-pixel destination reaches this event's cap.
        bhs     irt_draw_player  ; If unsigned at or above the threshold, draw the walk pose at the current capped destination.
        addd    #1               ; Add 1 to D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
irt_draw_player
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.

; The shared exit records which owner was processed by the lesson, calls the resident
; framebuffer finish helper and returns zero so presentation keeps running the script.
irt_active
        lbsr    store_owner_state ; Record the phase and highlight represented by the current BACK pixels.
        lda     #1               ; Start the owner coverage mask with owner A's bit.
        ldb     FB_BACK          ; Read the hidden framebuffer owner ID into B.
        beq     irt_owner_ready  ; When equal or zero, branch to irt_owner_ready.
        lsla                     ; Double A, shifting its high bit into carry.
irt_owner_ready
        ora     IRT_TRACE_OWNERS ; Combine A with framebuffer owner coverage mask.
        sta     IRT_TRACE_OWNERS ; Save A as the framebuffer owner coverage mask.
        jsr     PRES_MAIN_FB_FINISH ; Finish BACK work through the resident publication protocol.
        clra                     ; Clear A to zero.
        rts                      ; Return to the calling phase.

; Use the uninitialized phase sentinel to reset the lesson. The trace lives above the low
; overlay in retired boot scratch, and each owner cache starts invalid so its first render
; replays the authored state.
irt_init
        lda     #$A5             ; Use $A5 in A.
        sta     IRT_TRACE_MAGIC  ; Save A as the instruction trace signature.
        clr     IRT_TRACE_COLOURS ; Clear highlight transition count to zero.
        clr     IRT_TRACE_CONSUMES ; Clear instruction target consumption count to zero.
        clr     IRT_TRACE_DEATHS ; Clear distinct death-frame transition count to zero.
        clr     IRT_TRACE_OWNERS ; Clear framebuffer owner coverage mask to zero.
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     IRT_TRACE_LAST_DEATH ; Save A as the last traced frame index.
        sta     IRT_OWNER_A_PHASE ; Save A as the start of owner A phase and colour cache.
        sta     IRT_OWNER_A_COLOUR ; Save A as the owner A cached highlight.
        sta     IRT_OWNER_B_PHASE ; Save A as the start of owner B phase and colour cache.
        sta     IRT_OWNER_B_COLOUR ; Save A as the owner B cached highlight.
        clr     PRES_PHASE       ; Clear screen-local script phase to zero.
        lda     #1               ; Begin the lesson with highlight colour 1.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        lda     #PRESENTATION_INSTRUCTION_COLOUR_DWELL ; Use colour dwell in A.
        sta     PRES_COLOUR_TIMER ; Save A as the instruction colour dwell counter.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_0 ; Use anchor 0 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        clr     PLAYER_BG_VALID  ; Clear player save-under validity flag to zero.
        lbsr    recolour_collectibles ; Walk the fifteen letter and heart records, then recolour the authored X.
        lbsr    draw_value       ; Paint the three-tile value legend for the active highlight colour.
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.
        bra     irt_active       ; Finish this lesson frame and retain the presentation interval.

irt_complete
        lda     #1               ; Signal that the choreography can hand off to the next screen.
        rts                      ; Return to the calling phase.

; A selects one generated twelve-byte event record; X returns mapped to it.
; === Subroutine ===
; Name: event_ptr_a
; Type: Subroutine
; Category: copy
; Summary: Translate an event number into the mapped address of its twelve-byte record.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A=valid zero-based event number.
; Returns: X=record address; PAR5 maps the event page.
; Clobbers: A, B, X, CC.
; Reads: Event number, generated stride and bundle offset constants.
; Writes: PAR5.
; Side effects: Tail-calls the cold pointer resolver.
; Invariants: Callers must consume fields before mapping a different page.
; Other entry points: None
; === End ===
event_ptr_a
        ldb     #PRESENTATION_INSTRUCTION_EVENT_BYTES ; Use event bytes in B.
        mul                      ; Scale A by event bytes; the unsigned product is in D.
        addd    #PRESENTATION_INSTRUCTION_EVENT_OFFSET ; Add event offset to D.
        jmp     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.

; Legacy instruction profile retains its local tile-id draw adapter.
; === Subroutine ===
; Name: draw_hud_event_tiles
; Type: Subroutine
; Category: render
; Summary: Draw the HUD item associated with a consumed choreography event.
; Deep dive: screen-flow-and-intermissions
; Arguments: Complete: PRES_WORK=event number. Legacy: X=mapped event record.
; Returns: HUD glyphs painted as applicable.
; Clobbers: A, B, X, Y, U and CC via tile/HUD renderer.
; Reads: Event number or fields at record offsets 8 through 11.
; Writes: HUD pixels and render scratch.
; Side effects: Complete dispatches to shared HUD; legacy uses static tile IDs.
; Invariants: A zero legacy destination skips the event draw.
; Other entry points: None
; === End ===
draw_hud_event_tiles
        ldy     8,x              ; Use the optional legacy HUD destination word.
        beq     dhet_legacy_done ; When equal or zero, branch to dhet_legacy_done.
        ldb     10,x             ; Read the first tile ID; zero marks a single-tile event.
        beq     dhet_legacy_primary ; When equal or zero, branch to dhet_legacy_primary.
        lda     11,x             ; Keep the second tile ID for the adjacent HUD cell.
        pshs    a,y              ; Save A, Y on the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    b,y              ; Recover B, Y from the system stack.
        bra     dhet_legacy_draw ; Continue at dhet_legacy_draw.
dhet_legacy_primary
        ldb     11,x             ; Read the byte at X+11 into B.
dhet_legacy_draw
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
dhet_legacy_done
        rts                      ; Return after the optional legacy HUD tile draw.

; Remove the old sprite before clearing the target it overlapped. Update the HUD for that
; event, apply any reward and advance to the next event or the first death frame.
;
; === Subroutine ===
; Name: consume_event
; Type: Subroutine
; Category: presentation
; Summary: Clear an eaten target, update its HUD and advance to the next actor event.
; Deep dive: screen-flow-and-intermissions
; Arguments: Active event reached its end tick; BACK mapped.
; Returns: Continues through irt_active with A=0.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: PRES_PHASE, current event record and player underlay.
; Writes: Phase, movement cursor, consumption trace, target and HUD pixels.
; Side effects: Switches to the death pose when the skull event is consumed.
; Invariants: Clears the target after restoring its overlapping actor underlay.
; Other entry points: None
; === End ===
consume_event
        inc     IRT_TRACE_CONSUMES ; Advance instruction target consumption count by one.
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the target's framebuffer root from the event record.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.

        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        lbsr    draw_hud_event_tiles ; Draw the HUD item associated with a consumed choreography event.

consume_reward
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #4               ; Compare A with 4, leaving the result in the flags.
        bne     consume_special  ; If different from 4, branch to consume_special.
        lbsr    draw_life_reward ; Paint the four-tile reserve-life reward.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_1 ; Use anchor 1 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        bra     consume_advance  ; Advance the event phase after the HUD update.
consume_special
        cmpa    #11              ; Compare A with 11, leaving the result in the flags.
        bne     consume_heart    ; If different from 11, branch to consume_heart.
        lbsr    draw_coin_reward ; Paint the four-tile SPECIAL coin reward.
        ldd     #PRESENTATION_INSTRUCTION_ANCHOR_2 ; Use anchor 2 in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        bra     consume_advance  ; Advance the event phase after the HUD update.
consume_heart
        cmpa    #12              ; Compare A with 12, leaving the result in the flags.
        blo     consume_advance  ; If unsigned below the threshold, advance the event phase after the HUD update.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        bhs     consume_advance  ; If unsigned at or above the threshold, advance the event phase after the HUD update.
        sta     PRES_WORK        ; Save A as the phase-owned work byte.
        lbsr    draw_multipliers ; Paint the current multiplier in both instruction HUD locations.
consume_advance
        inc     PRES_PHASE       ; Advance screen-local script phase by one.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        suba    #1               ; Subtract 1 from A.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        beq     consume_skull    ; If equal to 15, start the death animation at frame zero.
        lbsr    present_player   ; Save the new underlay and composite the east-facing walk pose.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.
consume_skull
        lda     #$FF             ; Set A to $FF for the next store or state test.
        sta     PRES_ACTOR_FRAME ; Save A as the current sparse actor frame.
        clrb                     ; Clear B to zero.
        lbsr    present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.

; Recolour all letter and heart targets. Consumed black cells remain black.
; === Subroutine ===
; Name: recolour_collectibles
; Type: Subroutine
; Category: render
; Summary: Walk the fifteen letter and heart records, then recolour the authored X.
; Deep dive: screen-flow-and-intermissions
; Arguments: Development legacy profile with BACK mapped and highlight selected.
; Returns: Target colours updated; PRES_WORK left at the X selector index.
; Clobbers: A, B, X, Y, U, CC via recolour helper.
; Reads: Generated event destinations and colour streams.
; Writes: Selected target pixels, PRES_WORK and PRES_DST.
; Side effects: Maps cold asset data.
; Invariants: Sparse selectors leave black consumed pixels and excluded art intact.
; Other entry points: None
; === End ===
recolour_collectibles
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
rc_next
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the word at X+6 into D.
        tfr     d,y              ; Pass the value in D onward in Y.
        lbsr    recolour_target  ; Resolve the selected sparse colour stream and apply it to one 16-by-16 target.
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        blo     rc_next          ; If unsigned below the threshold, branch to rc_next.

; === Subroutine ===
; Name: recolour_x
; Type: Subroutine
; Category: render
; Summary: Recolour the fixed X root through the shared sparse target renderer.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK=15, the X selector, and PRES_HIGHLIGHT=colour.
; Returns: Selected nibbles recoloured.
; Clobbers: A, B, X, Y, U, CC via colour renderer.
; Reads: Authored X root and its generated sparse records.
; Writes: Selected BACK pixels, PRES_DST and colour scratch.
; Side effects: Falls through to recolour_target with Y=$7F34.
; Invariants: The X selector must match the fixed destination.
; Other entry points: None
; === End ===
recolour_x
        ldy     #$7F34          ; authored X root: column 13, row 19

; Recolour the complete 2x2 authored surface through its generated sparse
; nibble-selector stream. The stream excludes transparent and pink pixels.
; === Subroutine ===
; Name: recolour_target
; Type: Subroutine
; Category: render
; Summary: Resolve the selected sparse colour stream and apply it to one 16-by-16 target.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK=target ID, PRES_HIGHLIGHT=colour and Y=surface root.
; Returns: Selected nibbles recoloured.
; Clobbers: A, B, X, U, CC via mapped stream renderer.
; Reads: Cold pointer table, sparse stream and BACK pixels.
; Writes: Selected BACK pixels and recolour scratch.
; Side effects: Tail-calls colour_surface with mapped stream in U.
; Invariants: Generated stream selects only pixels eligible to change colour.
; Other entry points: None
; === End ===
recolour_target
        sty     PRES_DST         ; Save Y as the 16-bit drawing destination.
        clra                     ; Clear A to zero.
        ldb     PRES_WORK        ; Read the phase-owned work byte into B.
        lslb                     ; Double B, shifting its high bit into carry.
        rola                     ; Rotate A left through carry.
        addd    #PRESENTATION_INSTRUCTION_COLOUR_POINTERS ; Add colour pointers to D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        ldd     ,x               ; Read the word at X into D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.
        jmp     PRES_MODULE_COLOUR_SURFACE ; Apply U's sparse nibble stream at X.

; Reconstruct persistent mutations on the currently mapped BACK owner before
; drawing its owner-local actor frame.
; === Subroutine ===
; Name: sync_persistent_state
; Type: Subroutine
; Category: presentation
; Summary: Bring the mapped owner's cached phase and colour up to date before drawing.
; Deep dive: screen-flow-and-intermissions
; Arguments: FB_BACK selects A/B and authoritative phase/colour are ready.
; Returns: Owner cache matches authoritative state.
; Clobbers: A, B, X, Y, U, CC via replay helper.
; Reads: FB_BACK, owner cache, PRES_PHASE and PRES_HIGHLIGHT.
; Writes: Stale BACK pixels and the selected cache record.
; Side effects: Replays mutations only when phase or colour differs.
; Invariants: Cache is keyed per framebuffer owner.
; Other entry points:
;   sps_store - With X already set to the relevant owner cache, write the current phase and colour.
; === End ===
sync_persistent_state
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     sps_selected     ; When hidden framebuffer owner ID is zero, branch to sps_selected.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
sps_selected
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    ,x               ; Compare A with byte at X, leaving the result in the flags.
        bne     sps_apply        ; If different from ,x, replay persistent changes on a stale owner.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    1,x              ; Compare A with byte at X+1, leaving the result in the flags.
        beq     sps_done         ; If equal to 1,x, branch to sps_done.

; Only stale owner state needs replay. Preserve the cache address across the painter because
; resolving cold data and tiles uses X as a scratch pointer.
sps_apply
        pshs    x                ; Save X on the system stack.
        lbsr    apply_persistent_state ; Rebuild consumed targets, HUD rewards and current highlight on BACK.
        puls    x                ; Recover X from the system stack.
        bra     sps_store        ; Stamp the selected owner with the phase and colour just painted.

; === Subroutine ===
; Name: store_owner_state
; Type: Subroutine
; Category: presentation
; Summary: Record the phase and highlight represented by the current BACK pixels.
; Deep dive: screen-flow-and-intermissions
; Arguments: FB_BACK selects the owner just rendered.
; Returns: Owner cache updated.
; Clobbers: A, X, CC.
; Reads: FB_BACK, PRES_PHASE and PRES_HIGHLIGHT.
; Writes: Selected two-byte owner cache.
; Side effects: None.
; Invariants: Both bytes describe the same rendered owner.
; Other entry points: None
; === End ===
store_owner_state
        ldx     #IRT_OWNER_A_PHASE ; Point X at instruction owner a phase.
        tst     FB_BACK          ; Test the hidden framebuffer owner ID for zero or a set sign bit.
        beq     sps_store        ; When hidden framebuffer owner ID is zero, stamp the selected owner with the phase and colour just painted.
        ldx     #IRT_OWNER_B_PHASE ; Point X at instruction owner b phase.
sps_store
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        sta     ,x               ; Write A to the byte at X.
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        sta     1,x              ; Write A to the byte at X+1.
sps_done
        rts                      ; Return with this owner current or already matching.

; Rebuild a BACK owner from the authoritative script state: consumed records get black
; targets and the corresponding HUD updates, while unconsumed records receive the current
; highlight. Paint the phase-dependent rewards after the target loop.
;
; === Subroutine ===
; Name: apply_persistent_state
; Type: Subroutine
; Category: render
; Summary: Rebuild consumed targets, HUD rewards and current highlight on BACK.
; Deep dive: screen-flow-and-intermissions
; Arguments: Current phase and colour; complete builds pass X=selected owner cache.
; Returns: PRES_HIGHLIGHT restored after drawing.
; Clobbers: A, B, X, Y, U, CC via render helpers.
; Reads: Owner prior phase in complete, current phase, generated event and overlay art.
; Writes: BACK cells, HUD pixels, PRES_WORK and render scratch.
; Side effects: Complete profile can resume replay from a valid cached phase.
; Invariants: Events below current phase are consumed; remaining targets receive the current highlight.
; Other entry points: None
; === End ===
apply_persistent_state
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        pshs    a                ; Save A on the system stack.
        lbsr    draw_value       ; Paint the three-tile value legend for the active highlight colour.
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
aps_event
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    PRES_PHASE       ; Compare A with screen-local script phase, leaving the result in the flags.
        bhs     aps_unconsumed   ; If unsigned at or above the threshold, recolour this target without marking it consumed.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the selected event's target framebuffer root.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        lbsr    draw_hud_event_tiles ; Draw the HUD item associated with a consumed choreography event.
        bra     aps_next         ; Continue at aps_next.
aps_unconsumed
        lda     ,s               ; Read the byte at S into A.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        lbsr    event_ptr_a      ; Translate an event number into the mapped address of its twelve-byte record.
        ldd     6,x              ; Read the selected event's target framebuffer root.
        tfr     d,y              ; Pass the value in D onward in Y.
        lbsr    recolour_target  ; Resolve the selected sparse colour stream and apply it to one 16-by-16 target.
aps_next
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        cmpa    #15              ; Compare A with 15, leaving the result in the flags.
        blo     aps_event        ; If unsigned below the threshold, reconcile the next letter or heart on this owner.
        lbsr    recolour_x       ; Recolour the fixed X root through the shared sparse target renderer.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #5               ; Compare A with 5, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        lbsr    draw_life_reward ; Paint the four-tile reserve-life reward.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #12              ; Compare A with 12, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        lbsr    draw_coin_reward ; Paint the four-tile SPECIAL coin reward.
        lda     PRES_PHASE       ; Read the screen-local script phase into A.
        cmpa    #13              ; Compare A with 13, leaving the result in the flags.
        blo     aps_done         ; If unsigned below the threshold, restore the saved highlight and return.
        suba    #1               ; Subtract 1 from A.
        cmpa    #14              ; Compare A with 14, leaving the result in the flags.
        bls     aps_multiplier_ready ; If unsigned at or below the threshold, branch to aps_multiplier_ready.
        lda     #14              ; Use 14 in A.
aps_multiplier_ready
        sta     PRES_WORK        ; Save A as the phase-owned work byte.
        lbsr    draw_multipliers ; Paint the current multiplier in both instruction HUD locations.
aps_done
        puls    a                ; Recover A from the system stack.
        sta     PRES_HIGHLIGHT   ; Save A as the current colour nibble.
        rts                      ; Return with the original highlight restored.

; === Subroutine ===
; Name: clear_target
; Type: Subroutine
; Category: render
; Summary: Clear the target saved in PRES_DST to black.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_DST=16-by-16 BACK target.
; Returns: Target black; X advances sixteen scanlines and Y reaches zero.
; Clobbers: A, B, X, Y, CC.
; Reads: PRES_DST.
; Writes: 128 pixel bytes in sixteen scanlines.
; Side effects: Falls through to clear_target_x.
; Invariants: Each scanline spans eight packed pixel bytes.
; Other entry points: None
; === End ===
clear_target
        ldx     PRES_DST         ; Read the 16-bit drawing destination into X.

; === Subroutine ===
; Name: clear_target_x
; Type: Subroutine
; Category: render
; Summary: Clear a 16-by-16 target at an explicit address.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=target root in mapped BACK.
; Returns: X advances sixteen scanlines and Y reaches zero.
; Clobbers: A, B, X, Y, CC.
; Reads: X.
; Writes: 128 pixel bytes in sixteen scanlines.
; Side effects: None.
; Invariants: Video stride is 160 bytes per scanline.
; Other entry points: None
; === End ===
clear_target_x
        ldy     #16              ; Point Y at 16.
        clra                     ; Clear A to zero.
        clrb                     ; Clear B to zero.
ct_row
        std     ,x               ; Write D to the word at X.
        std     2,x              ; Write D to the word at X+2.
        std     4,x              ; Write D to the word at X+4.
        std     6,x              ; Write D to the word at X+6.
        leax    160,x            ; Step down one packed framebuffer scanline.
        leay    -1,y             ; Count down one 16-pixel row and set Z on completion.
        bne     ct_row           ; While -1,y is nonzero, clear another scanline of the target rectangle.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: draw_value
; Type: Subroutine
; Category: render
; Summary: Paint the three-tile value legend for the active highlight colour.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_HIGHLIGHT=1 red, 2 yellow, otherwise blue.
; Returns: Value legend painted.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: PRES_HIGHLIGHT and generated colour-specific tile IDs.
; Writes: Three adjacent BACK tiles.
; Side effects: May select atlas pages through the tile renderer.
; Invariants: Each destination advances by four bytes.
; Other entry points: None
; === End ===
draw_value
        lda     PRES_HIGHLIGHT   ; Read the current colour nibble into A.
        cmpa    #1               ; Compare A with 1, leaving the result in the flags.
        beq     dv_red           ; If equal to 1, branch to dv_red.
        cmpa    #2               ; Compare A with 2, leaving the result in the flags.
        beq     dv_yellow        ; If equal to 2, branch to dv_yellow.
        ldb     #PRESENTATION_INSTRUCTION_VALUE_BLUE_0 ; Use value blue 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_BLUE_1 ; Use value blue 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_BLUE_2 ; Point X at value blue 2.
        bra     draw_value_tiles ; Continue at draw_value_tiles.
dv_yellow
        ldb     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_0 ; Use value yellow 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_1 ; Use value yellow 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_YELLOW_2 ; Point X at value yellow 2.
        bra     draw_value_tiles ; Continue at draw_value_tiles.
dv_red
        ldb     #PRESENTATION_INSTRUCTION_VALUE_RED_0 ; Use value red 0 in B.
        lda     #PRESENTATION_INSTRUCTION_VALUE_RED_1 ; Use value red 1 in A.
        ldx     #PRESENTATION_INSTRUCTION_VALUE_RED_2 ; Point X at value red 2.
draw_value_tiles
        pshs    a,x              ; Save A, X on the system stack.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST ; Point Y at value dst.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    a,x              ; Recover A, X from the system stack.
        pshs    x                ; Save X on the system stack.
        tfr     a,b              ; Pass the value in A onward in B.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST+4 ; Point Y at value dst+4.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x                ; Recover X from the system stack.
        tfr     x,d              ; Pass the value in X onward in D.
        ldy     #PRESENTATION_INSTRUCTION_VALUE_DST+8 ; Point Y at value dst+8.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: draw_life_reward
; Type: Subroutine
; Category: render
; Summary: Paint the four-tile reserve-life reward.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK contains the Instructions scene.
; Returns: Reward through shared draw_reward loop.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: life_tiles and authored destination.
; Writes: One 16-by-16 BACK icon.
; Side effects: Selects the life tile list and joins the common renderer.
; Invariants: Tile IDs are in top-left, top-right, bottom-left, bottom-right order.
; Other entry points: None
; === End ===
draw_life_reward
        ldx     #life_tiles      ; Point X at life_tiles.
        ldy     #PRESENTATION_INSTRUCTION_LIFE_DST ; Point Y at life dst.
        bra     draw_reward      ; Continue at draw_reward.

; === Subroutine ===
; Name: draw_coin_reward
; Type: Subroutine
; Category: render
; Summary: Paint the four-tile SPECIAL coin reward.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK contains the Instructions scene.
; Returns: Reward through shared draw_reward loop.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: coin_tiles and authored destination.
; Writes: One 16-by-16 BACK icon.
; Side effects: Selects the coin tile list and falls through to the common renderer.
; Invariants: Tile IDs are in top-left, top-right, bottom-left, bottom-right order.
; Other entry points:
;   draw_reward - X points to four tile IDs and Y to the top-left reward destination.
; === End ===
draw_coin_reward
        ldx     #coin_tiles      ; Point X at coin_tiles.
        ldy     #PRESENTATION_INSTRUCTION_COIN_DST ; Point Y at coin dst.
draw_reward
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    1276,y           ; Advance Y by 1276 to the next position.
        ldb     ,x+              ; Read the byte at X into B and advance X by 1.
        pshs    x,y              ; Save X, Y on the system stack.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     ,x               ; Read the byte at X into B.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: draw_multipliers
; Type: Subroutine
; Category: render
; Summary: Paint the current multiplier in both instruction HUD locations.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_WORK selects one of events 12 through 14.
; Returns: Two multiplier fields painted.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: PRES_WORK and multiplier_tiles.
; Writes: Four BACK tiles across the two fields.
; Side effects: Falls through to the pair painter for the second field.
; Invariants: Each multiplier entry supplies two horizontal tiles.
; Other entry points: None
; === End ===
draw_multipliers
        lda     PRES_WORK        ; Read the phase-owned work byte into A.
        suba    #12              ; Subtract 12 from A.
        lsla                     ; Double A, shifting its high bit into carry.
        leax    multiplier_tiles,pcr ; Address multiplier tiles relative to the current code in X.
        leax    a,x              ; Advance X by A to the next position.
        pshs    x                ; Save X on the system stack.
        ldy     #PRESENTATION_INSTRUCTION_MULTIPLIER_0 ; Point Y at multiplier 0.
        bsr     draw_multiplier_pair ; Paint a left/right multiplier glyph pair at one HUD destination.
        puls    x                ; Recover X from the system stack.
        ldy     #PRESENTATION_INSTRUCTION_MULTIPLIER_1 ; Point Y at multiplier 1.

; === Subroutine ===
; Name: draw_multiplier_pair
; Type: Subroutine
; Category: render
; Summary: Paint a left/right multiplier glyph pair at one HUD destination.
; Deep dive: screen-flow-and-intermissions
; Arguments: X=two tile IDs; Y=left destination.
; Returns: Pair painted.
; Clobbers: A, B, X, Y, U, CC via tile renderer.
; Reads: Two bytes at X.
; Writes: Two neighboring BACK tiles.
; Side effects: Tail-calls tile renderer for the right tile.
; Invariants: X and Y are saved across drawing the first half.
; Other entry points: None
; === End ===
draw_multiplier_pair
        pshs    x,y              ; Save X, Y on the system stack.
        ldb     ,x               ; Read the byte at X into B.
        jsr     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.
        puls    x,y              ; Recover X, Y from the system stack.
        leay    4,y              ; Advance Y by 4 to the next position.
        ldb     1,x              ; Read the byte at X+1 into B.
        jmp     PRES_MODULE_DRAW_TILE ; Paint tile ID B at destination Y.

; === Subroutine ===
; Name: restore_actor
; Type: Subroutine
; Category: render
; Summary: Restore the previous actor underlay if the resident save record is valid.
; Deep dive: screen-flow-and-intermissions
; Arguments: Mapped BACK and resident player save state identify the active underlay.
; Returns: Actor pixels restored when valid; PAR5=$34.
; Clobbers: A, B, X, Y, U, CC via restore helper.
; Reads: PLAYER_BG_VALID, PLAYER_OLD_FB and saved underlay.
; Writes: PLAYER_FB, BACK and PAR5.
; Side effects: Returns promptly when there is no underlay.
; Invariants: Restoration precedes target recolour or new actor capture.
; Other entry points: None
; === End ===
restore_actor
        lda     #$34             ; Select the gameplay state page value in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        tst     PLAYER_BG_VALID  ; Test the player save-under validity flag for zero or a set sign bit.
        beq     restore_done     ; When player save-under validity flag is zero, branch to restore_done.
        ldd     PLAYER_OLD_FB    ; Read the saved actor framebuffer root into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_RESTORE_PLAYER ; Restore captured player underlay at PLAYER_FB.
restore_done
        rts                      ; Return with the old underlay restored if it was valid.

; === Subroutine ===
; Name: present_player
; Type: Subroutine
; Category: render
; Summary: Save the new underlay and composite the east-facing walk pose.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_OUT=actor root and PRES_TIMER=animation clock.
; Returns: Actor drawn; selected sparse frame page remains mapped.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: PRES_OUT, timer, old save state and sparse frame index.
; Writes: Player save-under, actor frame and BACK pixels.
; Side effects: Restores the previous footprint before taking the new capture.
; Invariants: Four east-facing frames cycle using timer bits 3 and 4.
; Other entry points: None
; === End ===
present_player
        bsr     restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
player_underlay_saved
        lda     PRES_TIMER+1     ; Read the low byte of the 16-bit presentation clock into A.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        lsra                     ; Shift A right, placing its low bit in carry.
        anda    #3               ; Mask A with 3.
        adda    #4               ; Add 4 to A.
        sta     PRES_ACTOR_FRAME ; Save A as the current sparse actor frame.
        lda     #SPARSE_PLAYER_PAYLOAD_PAGE ; Use sparse player payload page in A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        ldb     #3               ; Use 3 in B.
        mul                      ; Scale A by 3; the unsigned product is in D.
        ldx     #SPARSE_PLAYER_INDEX_ADDR ; Point X at sparse player index addr.
        leax    d,x              ; Advance X by D to the next position.
        ldu     1,x              ; Read the word at X+1 into U.
        lda     ,x               ; Read the byte at X into A.
        sta     PAR5             ; Map the physical page in A into the GIME $A000-$BFFF window.
        ldx     PRES_OUT         ; Read the 16-bit phase-owned output cursor into X.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
        rts                      ; Return to the calling phase.

; === Subroutine ===
; Name: irt_death
; Type: Subroutine
; Category: presentation
; Summary: Choose impact, timed death animation or final angel pose and finish the frame.
; Deep dive: screen-flow-and-intermissions
; Arguments: PRES_TIMER is the current choreography tick; event sequence complete.
; Returns: Continues through irt_active with A=0.
; Clobbers: A, B, X, Y, U, CC via renderer.
; Reads: Elapsed time and generated animation thresholds.
; Writes: PRES_WORK, final actor destination and BACK through present_death.
; Side effects: Transitions to angel at the absolute threshold.
; Invariants: Impact precedes the timed frame sequence.
; Other entry points: None
; === End ===
irt_death
        ldd     PRES_TIMER       ; Read the 16-bit presentation clock into D.
        cmpd    #PRESENTATION_INSTRUCTION_ANGEL_TICK ; Compare D with angel tick, leaving the result in the flags.
        bhs     death_angel      ; If unsigned at or above the threshold, branch to death_angel.
        subd    #PRESENTATION_INSTRUCTION_DEATH_TICK+30 ; Subtract death tick+30 from D.
        blo     death_impact     ; If unsigned below the threshold, branch to death_impact.
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
death_divide
        cmpd    #5               ; Compare D with 5, leaving the result in the flags.
        blo     death_index_ready ; If unsigned below the threshold, branch to death_index_ready.
        subd    #5               ; Subtract 5 from D.
        inc     PRES_WORK        ; Advance phase-owned work byte by one.
        bra     death_divide     ; Continue at death_divide.
death_impact
        clr     PRES_WORK        ; Clear phase-owned work byte to zero.
death_index_ready
        ldb     PRES_WORK        ; Read the phase-owned work byte into B.
        bsr     present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.
death_angel
        ldd     #PRESENTATION_INSTRUCTION_ANGEL_DST ; Use angel dst in D.
        std     PRES_OUT         ; Save D as the 16-bit phase-owned output cursor.
        ldb     #PRESENTATION_INSTRUCTION_DEATH_COUNT-1 ; Use death count-1 in B.
        bsr     present_death    ; Restore the old actor, clear the skull, and draw the selected death or angel sprite.
        lbra    irt_active       ; Finish this lesson frame and retain the presentation interval.

; Record frame transitions once, restore the previous actor underlay, then clear the skull
; before capturing the next underlay. The final angel has a freshly cleared destination
; before its sparse pixels are drawn.
;
; === Subroutine ===
; Name: present_death
; Type: Subroutine
; Category: render
; Summary: Restore the old actor, clear the skull, and draw the selected death or angel sprite.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=death frame index; PRES_OUT=actor root.
; Returns: Frame drawn and traced; no register status.
; Clobbers: A, B, X, Y, U, CC via rendering helpers.
; Reads: Frame index, cold frame directory and player underlay.
; Writes: Skull/actor pixels, player save-under, frame and development trace.
; Side effects: Counts a transition only when the selected frame changes.
; Invariants: The final angel frame clears its destination before compositing.
; Other entry points: None
; === End ===
present_death
        stb     PRES_ACTOR_FRAME ; Save B as the current sparse actor frame.
        cmpb    IRT_TRACE_LAST_DEATH ; Compare B with last traced frame index, leaving the result in the flags.
        beq     death_traced     ; If equal to last traced frame index, branch to death_traced.
        stb     IRT_TRACE_LAST_DEATH ; Save B as the last traced frame index.
        inc     IRT_TRACE_DEATHS ; Advance distinct death-frame transition count by one.
death_traced
        lbsr    restore_actor    ; Restore the previous actor underlay if the resident save record is valid.
        ldx     #PRESENTATION_INSTRUCTION_SKULL_DST ; Point X at skull dst.
        lbsr    clear_target_x   ; Clear a 16-by-16 target at an explicit address.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PLAYER_FB        ; Save D as the 16-bit current player framebuffer root.
        jsr     PRES_MAIN_SAVE_PLAYER ; Capture the current BACK bytes under PLAYER_FB.
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        cmpa    #PRESENTATION_INSTRUCTION_DEATH_COUNT-1 ; Compare A with death count-1, leaving the result in the flags.
        bne     death_surface_ready ; If different from death count-1, branch to death_surface_ready.
        ldd     PRES_OUT         ; Read the 16-bit phase-owned output cursor into D.
        std     PRES_DST         ; Save D as the 16-bit drawing destination.
        lbsr    clear_target     ; Clear the target saved in PRES_DST to black.
death_surface_ready
        lda     PRES_ACTOR_FRAME ; Read the current sparse actor frame into A.
        ldb     #2               ; Use 2 in B.
        mul                      ; Scale A by 2; the unsigned product is in D.
        addd    #PRESENTATION_INSTRUCTION_DEATH_POINTERS ; Add death pointers to D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        ldd     ,x               ; Read the word at X into D.
        jsr     PRES_MODULE_COLD_PTR ; Map the bundle offset in D and return its window pointer in X.
        tfr     x,u              ; Pass the value in X onward in U.
        ldx     PRES_OUT         ; Read the 16-bit phase-owned output cursor into X.
        jsr     PRESENTATION_MODULE_DRAW ; Composite sparse stream U at destination X.
death_frame_published
death_drawn
        rts                      ; Return after drawing the selected death frame.

; === Table ===
; Name: life_tiles
; Type: Table
; Category: presentation
; Summary: Static tile IDs for the reserve-life reward.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_life_reward via draw_reward.
; Writes: None.
; Side effects: None.
; Invariants: Four bytes in top-left, top-right, bottom-left, bottom-right order.
; === End ===
life_tiles
        fcb     PRESENTATION_INSTRUCTION_LIFE_0,PRESENTATION_INSTRUCTION_LIFE_1
        fcb     PRESENTATION_INSTRUCTION_LIFE_2,PRESENTATION_INSTRUCTION_LIFE_3

; === Table ===
; Name: coin_tiles
; Type: Table
; Category: presentation
; Summary: Static tile IDs for the SPECIAL coin reward.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_coin_reward via draw_reward.
; Writes: None.
; Side effects: None.
; Invariants: Four bytes in top-left, top-right, bottom-left, bottom-right order.
; === End ===
coin_tiles
        fcb     PRESENTATION_INSTRUCTION_COIN_0,PRESENTATION_INSTRUCTION_COIN_1
        fcb     PRESENTATION_INSTRUCTION_COIN_2,PRESENTATION_INSTRUCTION_COIN_3

; === Table ===
; Name: multiplier_tiles
; Type: Table
; Category: presentation
; Summary: Tile pairs for the instruction multipliers.
; Deep dive: screen-flow-and-intermissions
; Reads: draw_multipliers and draw_multiplier_pair.
; Writes: None.
; Side effects: None.
; Invariants: The left/right pairs represent x2, x3 and x5 in consumed-event order.
; === End ===
multiplier_tiles
        fcb     PRESENTATION_INSTRUCTION_X2_0,PRESENTATION_INSTRUCTION_X2_1
        fcb     PRESENTATION_INSTRUCTION_X3_0,PRESENTATION_INSTRUCTION_X3_1
        fcb     PRESENTATION_INSTRUCTION_X5_0,PRESENTATION_INSTRUCTION_X5_1

instruction_runtime_end

        endc

        end
