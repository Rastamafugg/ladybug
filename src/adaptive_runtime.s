; Adaptive scheduler source, split into shipped mapped and banked modules by the adaptive builder.
; PAR5 must be physical $34 on entry and return of every callback.
; Default callback addresses support isolated component tests. The adaptive
; builder replaces them with the installed always-mapped active vectors.
; Simulation/render callbacks may not commit a framebuffer or mutate counts.
        pragma  6809

; === Variable ===
; Name: FRAMES
; Type: Variable
; Category: adaptive-scheduling
; Summary: Interrupt-owned sixteen-bit raw frame clock at direct-page $0002.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_clock.
; Writes: IRQ clock update.
; Side effects: None; equ emits no bytes.
; Invariants: Two bytes; wrapping clock; read atomically.
; === End ===
FRAMES equ $0002

; === Variable ===
; Name: FB_RENDER_PENDING
; Type: Variable
; Category: adaptive-scheduling
; Summary: Publication-pending byte that blocks new adaptive simulation.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Framebuffer gateway/IRQ.
; Side effects: None; equ emits no bytes.
; Invariants: Nonzero means a completed image still awaits publication.
; === End ===
FB_RENDER_PENDING equ $0091

; === Variable ===
; Name: FB_COMMIT_SEQ
; Type: Variable
; Category: adaptive-scheduling
; Summary: Sixteen-bit sequence number for completed framebuffer publications.
; Deep dive: adaptive-frame-scheduling
; Reads: Barrier admission.
; Writes: Framebuffer IRQ.
; Side effects: None; equ emits no bytes.
; Invariants: Sequence change retires a previously requested barrier.
; === End ===
FB_COMMIT_SEQ equ $0092

; === Variable ===
; Name: PRES_MODE
; Type: Variable
; Category: adaptive-scheduling
; Summary: Current presentation phase used to distinguish live play from demo.
; Deep dive: adaptive-frame-scheduling
; Reads: Tick and batch admission.
; Writes: Presentation owner.
; Side effects: None; equ emits no bytes.
; Invariants: Mode transitions terminate the current batch.
; === End ===
PRES_MODE equ $00A5

; === Workspace ===
; Name: INTENTS
; Type: Workspace
; Category: adaptive-scheduling
; Summary: Sixteen-byte foreground render-intent packet at direct-page $007F.
; Deep dive: adaptive-frame-scheduling
; Reads: Append and drawing callbacks.
; Writes: Simulation and temporary reducer loads.
; Side effects: None; equ emits no bytes.
; Invariants: Reducer restores caller packet; transient actor bits are excluded from journals.
; === End ===
INTENTS equ $007F

; === Variable ===
; Name: PLAYER_CELL
; Type: Variable
; Category: adaptive-scheduling
; Summary: Two-byte player cell coordinate used as the retained dot coverage key.
; Deep dive: adaptive-frame-scheduling
; Reads: Append and dot-key comparison.
; Writes: Gameplay; temporary reducer load.
; Side effects: None; equ emits no bytes.
; Invariants: Big-endian byte pair; outer reducer restores caller coordinates.
; === End ===
PLAYER_CELL equ $0009
; @audit {"id":"adaptive-history-a","kind":"scratch","symbol":"HISTORY_A","reference_modules":["adaptive-banked","adaptive-mapped","adaptive-active"],"width":144,"mapping":"physical-page-34","phases":["foreground"],"owner":"isolated adaptive A damage history","lifetime":"Up to eight persistent 18-byte intent records until owner A composition completes; IRQ never reads this span.","initialization":"adaptive_reset clears the complete interval; adaptive_append writes a complete record before incrementing its count","clobbers":"Only a completed owner consumes its history. The active presentation renderer merges eligible HUD damage into both retained histories before simulation; append writes complete records, and callbacks draw through the reducer without consuming the other owner."}

; === Workspace ===
; Name: HISTORY_A
; Type: Workspace
; Category: adaptive-scheduling
; Summary: Framebuffer A retained damage history: eight eighteen-byte records (144 bytes).
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce for owner zero.
; Writes: adaptive_reset and adaptive_append.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34; count advances only after a complete record; IRQ never reads this span.
; === End ===
HISTORY_A equ $BC04
; @audit {"id":"adaptive-history-b","kind":"scratch","symbol":"HISTORY_B","reference_modules":["adaptive-banked","adaptive-mapped","adaptive-active"],"width":144,"mapping":"physical-page-34","phases":["foreground"],"owner":"isolated adaptive B damage history","lifetime":"Up to eight persistent 18-byte intent records until owner B composition completes; IRQ never reads this span.","initialization":"adaptive_reset clears the complete interval; adaptive_append writes a complete record before incrementing its count","clobbers":"Only a completed owner consumes its history. The active presentation renderer merges eligible HUD damage into both retained histories before simulation; append writes complete records, and callbacks draw through the reducer without consuming the other owner."}

; === Workspace ===
; Name: HISTORY_B
; Type: Workspace
; Category: adaptive-scheduling
; Summary: Framebuffer B retained damage history: eight eighteen-byte records (144 bytes).
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce for owner one.
; Writes: adaptive_reset and adaptive_append.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34; retiring A never consumes B history.
; === End ===
HISTORY_B equ $BC94
; @audit {"id":"adaptive-state","kind":"scratch","symbol":"STATE","reference_modules":["adaptive-banked","adaptive-mapped","adaptive-active"],"width":32,"mapping":"physical-page-34","phases":["foreground"],"owner":"isolated adaptive scheduler and journal reducer","lifetime":"Persistent timestamps/debt/cadence/counts plus initialized foreground iteration scratch; no direct-page or IRQ alias.","initialization":"adaptive_reset clears 320 bytes and initializes raw clock, audio timestamp, publication due and cadence","clobbers":"AD_BATCH is the step budget before reduction and later the newer-record scan index; AD_CLASS/INDEX/PTR/SCAN/TOTAL/RESET are reducer scratch. AD_END high byte is cleared by adaptive_render, set by the stage global binding, and overwritten with a completion clock. adaptive_work rebases timestamps after static reconstruction;  No IRQ uses these fields.","aliases":["AD_LAST","AD_SIM","AD_DEBT","AD_AUDIO","AD_BEGIN","AD_END","AD_DUE","AD_COMMIT","AD_RATE","AD_QUICK","AD_BATCH","AD_BARRIER","AD_COUNT_A","AD_COUNT_B","AD_FAULT","AD_INDEX","AD_PTR","AD_SCAN","AD_MODE","AD_TOTAL","AD_CLASS","AD_RESET","AD_LAST_TIME","AD_SIM_TIME","AD_BEGIN_TIME","AD_END_TIME","AD_DUE_TIME","AD_BARRIER_FLAG","AD_BARRIER_COMMIT","AD_FAULT_BYTE","AD_COUNT_A_ACTIVE","AD_COUNT_B_ACTIVE","AD_AUDIO_TIME","AD_MODE_BYTE"]}

; === Workspace ===
; Name: STATE
; Type: Workspace
; Category: adaptive-scheduling
; Summary: Thirty-two-byte adaptive clock, cadence, journal-count and reducer workspace.
; Deep dive: adaptive-frame-scheduling
; Reads: Adaptive scheduler and foreground bindings.
; Writes: Adaptive scheduler and foreground bindings.
; Side effects: None; equ emits no bytes.
; Invariants: Physical page $34 at $BD24; no IRQ-owned scratch; cleared before first use.
; === End ===
STATE equ $BD24

; === Variable ===
; Name: AD_LAST
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word holding the last sampled raw frame clock.
; Deep dive: adaptive-frame-scheduling
; Reads: Elapsed-debt calculation.
; Writes: Reset, batch and static-time rebase.
; Side effects: None; equ emits no bytes.
; Invariants: Unsigned sixteen-bit wrapping timestamp.
; === End ===
AD_LAST equ STATE

; === Variable ===
; Name: AD_SIM
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word logical simulation clock advanced once per admitted tick.
; Deep dive: adaptive-frame-scheduling
; Reads: Tick binding parity.
; Writes: adaptive_reset and adaptive_batch.
; Side effects: None; equ emits no bytes.
; Invariants: Independent of IRQ FRAMES; LAST_FRAME takes its low byte.
; === End ===
AD_SIM equ STATE+2

; === Variable ===
; Name: AD_DEBT
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word of elapsed raw frame ticks not yet handled by simulation.
; Deep dive: adaptive-frame-scheduling
; Reads: Batch admission.
; Writes: adaptive_reset and adaptive_batch.
; Side effects: None; equ emits no bytes.
; Invariants: Overflow saturates and faults; remaining debt is discarded at the batch/barrier rebase.
; === End ===
AD_DEBT equ STATE+4

; === Variable ===
; Name: AD_AUDIO
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word timestamp for elapsed audio service.
; Deep dive: adaptive-frame-scheduling
; Reads: Adaptive audio service.
; Writes: Reset and adaptive audio service.
; Side effects: None; equ emits no bytes.
; Invariants: Shares STATE+6 with exported AD_AUDIO_TIME.
; === End ===
AD_AUDIO equ STATE+6

; === Variable ===
; Name: AD_BEGIN
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word raw-clock timestamp at the beginning of measured foreground work.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_complete.
; Writes: adaptive_batch or static-time rebase.
; Side effects: None; equ emits no bytes.
; Invariants: Includes input/audio work in the completion interval.
; === End ===
AD_BEGIN equ STATE+8

; === Variable ===
; Name: AD_END
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word completion clock, with high byte reused as a static-rebuild marker during rendering.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_work and adaptive_complete.
; Writes: Global stage binding, renderer and adaptive_complete.
; Side effects: None; equ emits no bytes.
; Invariants: High-byte marker is consumed before completion overwrites the whole timestamp.
; === End ===
AD_END equ STATE+10

; === Variable ===
; Name: AD_DUE
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word raw-clock deadline for the next admitted composition.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Reset, static-time rebase and adaptive_complete.
; Side effects: None; equ emits no bytes.
; Invariants: Deadline is begin time plus one- or two-frame cadence.
; === End ===
AD_DUE equ STATE+12

; === Variable ===
; Name: AD_COMMIT
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word framebuffer commit sequence captured for a transient barrier.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Batch admission and active work.
; Side effects: None; equ emits no bytes.
; Invariants: Barrier retires only after publication changes FB_COMMIT_SEQ.
; === End ===
AD_COMMIT equ STATE+14

; === Variable ===
; Name: AD_RATE
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte cadence interval in raw frame ticks: one or two.
; Deep dive: adaptive-frame-scheduling
; Reads: Next deadline calculation.
; Writes: Reset and adaptive_complete.
; Side effects: None; equ emits no bytes.
; Invariants: Reset starts at one; a clock-crossing completion selects two.
; === End ===
AD_RATE equ STATE+16

; === Variable ===
; Name: AD_QUICK
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte count of consecutive completions within one raw clock tick.
; Deep dive: adaptive-frame-scheduling
; Reads: Cadence promotion.
; Writes: Reset and adaptive_complete.
; Side effects: None; equ emits no bytes.
; Invariants: Eight quick completions permit one-frame cadence; slow completion clears the streak.
; === End ===
AD_QUICK equ STATE+17

; === Variable ===
; Name: AD_BATCH
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte shared between logical step budget and reducer newer-record index.
; Deep dive: adaptive-frame-scheduling
; Reads: Step loop or newer-record loop.
; Writes: adaptive_batch and adr_newer.
; Side effects: None; equ emits no bytes.
; Invariants: Lifetimes do not overlap; authored batch starts at two.
; === End ===
AD_BATCH equ STATE+18

; === Variable ===
; Name: AD_BARRIER
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte requiring the latest transient image to publish before more simulation.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Tick callback result and phase/static transition handling.
; Side effects: None; equ emits no bytes.
; Invariants: Nonzero blocks catch-up until the recorded commit sequence changes.
; === End ===
AD_BARRIER equ STATE+19

; === Variable ===
; Name: AD_COUNT_A
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte count of complete retained records for framebuffer A.
; Deep dive: adaptive-frame-scheduling
; Reads: Capacity check and owner reduction.
; Writes: Reset, append and completion.
; Side effects: None; equ emits no bytes.
; Invariants: Range zero through eight; cleared only after owner A completed work.
; === End ===
AD_COUNT_A equ STATE+20

; === Variable ===
; Name: AD_COUNT_B
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte count of complete retained records for framebuffer B.
; Deep dive: adaptive-frame-scheduling
; Reads: Capacity check and owner reduction.
; Writes: Reset, append and completion.
; Side effects: None; equ emits no bytes.
; Invariants: Range zero through eight; cleared only after owner B completed work.
; === End ===
AD_COUNT_B equ STATE+21

; === Variable ===
; Name: AD_FAULT
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte latched adaptive refusal flags.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Reset, scheduler or active driver.
; Side effects: None; equ emits no bytes.
; Invariants: Bit 0 marks scheduler failure; bit 1 marks append capacity failure.
; === End ===
AD_FAULT equ STATE+22

; === Variable ===
; Name: AD_INDEX
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte current reducer record index.
; Deep dive: adaptive-frame-scheduling
; Reads: Merge, class traversal and newer-record search.
; Writes: adaptive_reduce.
; Side effects: None; equ emits no bytes.
; Invariants: Bounded by selected AD_TOTAL; no IRQ use.
; === End ===
AD_INDEX equ STATE+23

; === Variable ===
; Name: AD_PTR
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word base pointer for the selected owner history.
; Deep dive: adaptive-frame-scheduling
; Reads: Record addressing.
; Writes: adaptive_reduce.
; Side effects: None; equ emits no bytes.
; Invariants: Points to HISTORY_A or HISTORY_B while page $34 is mapped.
; === End ===
AD_PTR equ STATE+24

; === Variable ===
; Name: AD_SCAN
; Type: Variable
; Category: adaptive-scheduling
; Summary: Word pointer to the current keyed record across a newer-record search.
; Deep dive: adaptive-frame-scheduling
; Reads: adr_newer and selected record reload.
; Writes: adaptive_reduce.
; Side effects: None; equ emits no bytes.
; Invariants: Preserved while U walks later records.
; === End ===
AD_SCAN equ STATE+26

; === Variable ===
; Name: AD_MODE
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte presentation mode sampled when a batch begins.
; Deep dive: adaptive-frame-scheduling
; Reads: Phase-transition comparison.
; Writes: adaptive_batch.
; Side effects: None; equ emits no bytes.
; Invariants: Changing PRES_MODE forces a publication barrier.
; === End ===
AD_MODE equ STATE+28

; === Variable ===
; Name: AD_TOTAL
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte selected owner record count captured for reduction.
; Deep dive: adaptive-frame-scheduling
; Reads: Reducer loop bounds.
; Writes: adaptive_reduce.
; Side effects: None; equ emits no bytes.
; Invariants: At most eight; callbacks must not mutate journal counts.
; === End ===
AD_TOTAL equ STATE+29

; === Variable ===
; Name: AD_CLASS
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte keyed class iterator: dot, box, letter, primary gate, secondary gate.
; Deep dive: adaptive-frame-scheduling
; Reads: Presence tests, comparison and callback dispatch.
; Writes: adaptive_reduce.
; Side effects: None; equ emits no bytes.
; Invariants: Values zero through four are processed; five terminates the loop.
; === End ===
AD_CLASS equ STATE+30

; === Variable ===
; Name: AD_RESET
; Type: Variable
; Category: adaptive-scheduling
; Summary: Byte index immediately after the latest whole-box reset record.
; Deep dive: adaptive-frame-scheduling
; Reads: Box-class starting index.
; Writes: adaptive_reduce merge pass.
; Side effects: None; equ emits no bytes.
; Invariants: Older keyed box damage is superseded by a later whole-layer box reset.
; === End ===
AD_RESET equ STATE+31
; ABI: tick returns A=barrier flag; global/key callbacks consume DP INTENTS.
; Global callback A=class (0 entities,1 HUD/lives,2 perimeter reset/multiplier).
; Key callback A=class (0 dot,1 box,2 letter,3 primary gate,4 secondary gate).
; This core does not call AUDIO_CALLBACK. The active driver services elapsed
; audio before batching, semantic admission after each tick, and PSG output
; before completion. Synthetic component callbacks are not integration proof.

; === Variable ===
; Name: TICK_CALLBACK
; Type: Variable
; Category: adaptive-scheduling
; Summary: Default component-test simulation callback address; builder installs AD_TICK_EXEC.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_batch.
; Writes: Build-time address substitution.
; Side effects: None; equ emits no bytes.
; Invariants: A returns a transient barrier; PAR5 must be $34 on return.
; === End ===
TICK_CALLBACK equ $1800

; === Variable ===
; Name: GLOBAL_CALLBACK
; Type: Variable
; Category: adaptive-scheduling
; Summary: Default component-test global drawing callback; builder installs AD_GLOBAL_EXEC.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce.
; Writes: Build-time address substitution.
; Side effects: None; equ emits no bytes.
; Invariants: A selects global class zero through three; callback cannot publish or consume counts.
; === End ===
GLOBAL_CALLBACK equ $1803

; === Variable ===
; Name: KEY_CALLBACK
; Type: Variable
; Category: adaptive-scheduling
; Summary: Default component-test keyed drawing callback; builder installs AD_KEY_EXEC.
; Deep dive: adaptive-frame-scheduling
; Reads: adaptive_reduce.
; Writes: Build-time address substitution.
; Side effects: None; equ emits no bytes.
; Invariants: A selects keyed class zero through four; packet was loaded from selected history.
; === End ===
KEY_CALLBACK equ $1806

; === Variable ===
; Name: AUDIO_CALLBACK
; Type: Variable
; Category: adaptive-scheduling
; Summary: Reserved component-test audio callback address; unused by this core.
; Deep dive: adaptive-frame-scheduling
; Reads: None in core.
; Writes: None in core.
; Side effects: None; equ emits no bytes.
; Invariants: Active driver services elapsed audio, tick admission and output explicitly.
; === End ===
AUDIO_CALLBACK equ $1809
        org $BD44

; === Subroutine ===
; Name: adaptive_start
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Expose the isolated core branch-vector slots without moving scheduler code.
; Deep dive: adaptive-frame-scheduling
; Arguments: Call a three-byte vector slot; PAR5 maps physical $34.
; Returns: Tail transfer to reset, batch, append, reduce or complete.
; Clobbers: The selected target contract applies.
; Reads: Selected target state and fixed branch destinations.
; Writes: Selected target writes.
; Side effects: Transfers control; does not publish a framebuffer.
; Invariants: Slots remain three bytes apart at $BD44; installed mapped vectors are generated separately.
; Other entry points: None
; === End ===
adaptive_start
        lbra adaptive_reset              ; Tail-transfer to journal/state initialization.
        lbra adaptive_batch              ; Tail-transfer to bounded simulation admission.
        lbra adaptive_append             ; Append this tick packet to both owners; C reports refusal.
        lbra adaptive_reduce             ; Tail-transfer to selected-owner history replay.
        lbra adaptive_complete           ; Tail-transfer to measured completion bookkeeping.

; Foreground snapshot respects caller IRQ state, including 16-bit counter wrap.

; === Subroutine ===
; Name: adaptive_clock
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Snapshot the interrupt-owned frame clock without tearing its two bytes.
; Deep dive: adaptive-frame-scheduling
; Arguments: None.
; Returns: D = raw sixteen-bit FRAMES; caller condition codes restored.
; Clobbers: D.
; Reads: FRAMES; saved caller condition codes.
; Writes: One saved condition-code byte on the stack; no persistent state.
; Side effects: Masks IRQ only during the clock read.
; Invariants: Preserves the caller IRQ mask and returns a wrapping unsigned clock.
; Other entry points: None
; === End ===
adaptive_clock
        pshs cc                          ; Save the caller IRQ mask and all other condition codes.
        orcc #$10                        ; Mask IRQ so the sixteen-bit FRAMES snapshot cannot tear.
        ldd FRAMES                       ; Read the full raw timestamp while IRQ cannot update either byte.
        puls cc,pc                       ; Restore caller flags, including IRQ mask, and return with D intact.

; === Subroutine ===
; Name: adaptive_reset
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Clear retained damage and scheduler state, then establish the initial clock and cadence.
; Deep dive: adaptive-frame-scheduling
; Arguments: PAR5 maps physical $34; no pending users of journal contents.
; Returns: AD_LAST, AD_AUDIO and AD_DUE = current clock; AD_RATE = 1.
; Clobbers: A, B, D, X and condition codes.
; Reads: FRAMES; HISTORY_A and adaptive_start address bounds.
; Writes: HISTORY_A through adaptive_start-1; clock fields and AD_RATE.
; Side effects: Discards both owners retained damage and scheduler scratch.
; Invariants: Clear stops before executable adaptive_start; mapped builder retains the $BD44 bound.
; Other entry points: None
; === End ===
adaptive_reset
        ldx #HISTORY_A                   ; Start clearing at the first owner history, before all scheduler state.
; Reset owns the full contiguous journal/state interval; the upper bound is the first core instruction.
ar_clear
        clr ,x+                          ; Clear one byte and advance toward the exclusive $BD44 upper bound.
        cmpx #adaptive_start             ; Stop clearing at $BD44; never overwrite the vector code.
        blo ar_clear                     ; If unsigned lower (C=1), clear the next journal/state byte.
        bsr adaptive_clock               ; Snapshot raw FRAMES atomically; D receives the timestamp.
        std AD_LAST                      ; Establish the baseline for future raw elapsed-time subtraction.
        std AD_AUDIO                     ; Give elapsed audio service the same initial timestamp.
        std AD_DUE                       ; Permit the first due composition from the reset timestamp.
        lda #1                           ; Begin with the one-frame composition cadence.
        sta AD_RATE                      ; Install the initial cadence after the workspace clear.
        rts                              ; Return to the caller; preserve the final condition codes.

; Already displayed barrier can retire. No simulation during pending image.

; === Subroutine ===
; Name: adaptive_batch
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Admit up to two logical ticks when publication, debt and journal capacity permit.
; Deep dive: adaptive-frame-scheduling
; Arguments: Current clocks, publication state and intent packet; callbacks installed.
; Returns: Carry set = composition required; clear = no composition admitted.
; Clobbers: A, B, D, X, Y, U and condition codes through callbacks.
; Reads: AD_FAULT, pending/commit counters, FRAMES, AD_LAST/DEBT/DUE, counts and PRES_MODE.
; Writes: Scheduler timestamps, debt, batch/barrier/fault fields, both histories and current intents.
; Side effects: Calls simulation and appends each resulting intent to both owners.
; Invariants: Never runs ahead of pending publication; this source budgets two ticks, not the historical four.
; Other entry points: None
; === End ===
adaptive_batch
        tst AD_FAULT                     ; Test latched adaptive refusal bits without changing it; Z identifies zero.
        lbne ab_none                     ; If Z=0, return without admitting composition.
        tst FB_RENDER_PENDING            ; Test unpublished BACK-image flag without changing it; Z identifies zero.
        lbne ab_none                     ; If Z=0, return without admitting composition.
        tst AD_BARRIER                   ; Test mandatory-publication barrier without changing it; Z identifies zero.
        beq ab_clock                     ; If Z=1, sample raw elapsed time.
        ldd FB_COMMIT_SEQ                ; Read which image the IRQ has actually published.
        cmpd AD_COMMIT                   ; Has the image carrying the barrier become visible yet?
        lbeq ab_none                     ; If Z=1, return without admitting composition.
        clr AD_BARRIER                   ; Reset mandatory-publication barrier to zero; Z=1, C=0.
; Only an unblocked foreground iteration samples elapsed time. Subtraction wraps with the raw IRQ clock; carry from debt addition detects overflow.
ab_clock
        lbsr adaptive_clock              ; Snapshot raw FRAMES atomically; D receives the timestamp.
        std AD_BEGIN                     ; Timestamp the start of admitted foreground work for completion timing.
        pshs d                           ; Keep the raw sample while D is reused for elapsed/debt arithmetic.
        subd AD_LAST                     ; Compute raw elapsed frames modulo 65536.
        addd AD_DEBT                     ; Accumulate elapsed simulation debt; C detects sixteen-bit overflow.
        lbcs ab_saturate                 ; If C=1, latch debt overflow after stack unwind.
        std AD_DEBT                      ; Commit the updated remaining/saturated elapsed-frame debt.
        puls d                           ; Recover the raw sample after committing debt, or before overflow refusal.
        std AD_LAST                      ; Advance the elapsed-time baseline to this raw sample.
        ldd AD_DEBT                      ; Fetch unhandled elapsed ticks; zero means there is nothing to simulate.
        lbeq ab_none                     ; If Z=1, return without admitting composition.
        ldd AD_BEGIN                     ; Use the current raw sample to test the composition deadline.
        subd AD_DUE                      ; Signed result tests whether the next publication deadline has arrived.
        lbmi ab_none                     ; If signed result is negative, return without admitting composition.
        lda AD_COUNT_A                   ; Check owner A has a free complete-record slot before ticking.
        cmpa #8                          ; Eight retained records fill a journal; another tick must be refused.
        bhs ab_fault                     ; If unsigned greater/equal (C=0), latch a scheduler refusal.
        lda AD_COUNT_B                   ; Check owner B as well; each tick must append to both histories.
        cmpa #8                          ; Eight retained records fill a journal; another tick must be refused.
        bhs ab_fault                     ; If unsigned greater/equal (C=0), latch a scheduler refusal.
        lda #2                           ; Set the authored two-step simulation budget for this batch.
        sta AD_BATCH                     ; Bound this iteration to two simulation callbacks.
        lda PRES_MODE                    ; Read the phase now so a callback-induced handoff can stop batching.
        sta AD_MODE                      ; Remember the phase against which later callback results are checked.
; Recheck both histories before each logical step. Clear transient intents so each appended record describes exactly this tick.
ab_step
        lda AD_COUNT_A                   ; Check owner A has a free complete-record slot before ticking.
        cmpa #8                          ; Eight retained records fill a journal; another tick must be refused.
        bhs ab_fault                     ; If unsigned greater/equal (C=0), latch a scheduler refusal.
        lda AD_COUNT_B                   ; Check owner B as well; each tick must append to both histories.
        cmpa #8                          ; Eight retained records fill a journal; another tick must be refused.
        bhs ab_fault                     ; If unsigned greater/equal (C=0), latch a scheduler refusal.
        ; Each tick starts fresh intents. Actor flags are regenerated by logic.
        ldx #INTENTS                     ; Start a new packet instead of carrying prior-tick transient damage.
        ldb #16                          ; Clear all sixteen transient intent bytes before the next tick.
ab_clear
        clr ,x+                          ; Clear the next intent byte and advance within the sixteen-byte packet.
        decb                             ; Count down the remaining intent bytes to clear.
        bne ab_clear                     ; If Z=0, clear the next fresh intent byte.
        ldd AD_SIM                       ; Read logical time independently of the IRQ-owned raw clock.
        addd #1                          ; Advance the independent logical clock by exactly one tick.
        std AD_SIM                       ; Make this tick timestamp visible to the real simulation binding.
        jsr TICK_CALLBACK                ; Advance one logical tick; A returns its publication barrier.
        sta AD_BARRIER                   ; Retain the tick callback request to publish its transient state.
        lbsr adaptive_append             ; Append this tick packet to both owners; C reports refusal.
        bcs ab_fault                     ; If C=1, latch a scheduler refusal.
        ; Tick callback emits logical events once. Timestamped audio servicing
        ; is outside this helper until a safe elapsed-service API is fitted.
        ldd AD_DEBT                      ; Fetch unhandled elapsed ticks; zero means there is nothing to simulate.
        subd #1                          ; Consume one debt tick; Z identifies a fully drained batch.
        std AD_DEBT                      ; Commit the updated remaining/saturated elapsed-frame debt.
        beq ab_ready                     ; If Z=1, request composition of completed logical work.
        tst AD_BARRIER                   ; Test mandatory-publication barrier without changing it; Z identifies zero.
        bne ab_rebase                    ; If Z=0, discard residual debt before composition.
        lda PRES_MODE                    ; Read the phase now so a callback-induced handoff can stop batching.
        cmpa AD_MODE                     ; Compare A with batch-entry presentation mode; set flags for the following branch.
        bne ab_transition                ; If Z=0, force publication across a phase change.
        dec AD_BATCH                     ; Consume one of the two allowed callback slots.
        bne ab_step                      ; If Z=0, admit the next bounded logical step.
; Discard remaining debt at the two-step budget or a transient barrier. Publication must precede further simulation.
ab_rebase
        clr AD_DEBT                      ; Reset unhandled raw-frame debt to zero; Z=1, C=0.
        clr AD_DEBT+1                    ; Reset low byte of unhandled raw-frame debt to zero; Z=1, C=0.
; Capture the publication sequence before asking the driver to compose; the barrier waits for a later committed image.
ab_ready
        ldd FB_COMMIT_SEQ                ; Read which image the IRQ has actually published.
        std AD_COMMIT                    ; Remember the publication sequence this newly composed work must advance.
        orcc #1                          ; Set carry. Request composition of the completed logical work.
        rts                              ; Return the established carry result without altering flags.
ab_transition
        lda #1                           ; A presentation-mode transition also requires publication before more ticks.
        sta AD_BARRIER                   ; Retain the tick callback request to publish its transient state.
        bra ab_rebase                    ; Continue to discard residual debt before composition; test flags are unchanged.
; Overflow has a saved raw clock on the stack. Unwind it before latching refusal so the caller stack remains balanced.
ab_saturate
        puls d                           ; Recover the raw sample after committing debt, or before overflow refusal.
        std AD_LAST                      ; Advance the elapsed-time baseline to this raw sample.
        ldd #$FFFF                       ; Saturate debt for diagnosis before latching a scheduler fault.
        std AD_DEBT                      ; Commit the updated remaining/saturated elapsed-frame debt.
ab_fault
        lda AD_FAULT                     ; Take latched adaptive refusal bits into A.
        ora #1                           ; Latch scheduler refusal bit 0 without clearing earlier fault bits.
        sta AD_FAULT                     ; Record A as latched adaptive refusal bits.
ab_none
        andcc #$FE                       ; Clear carry. No composition is admitted on this path.
        rts                              ; Return carry clear: no composition admitted.

; Check both histories before writing either; a failure changes neither count.

; === Subroutine ===
; Name: adaptive_append
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Append one complete filtered intent record to each framebuffer history.
; Deep dive: adaptive-frame-scheduling
; Arguments: INTENTS = sixteen-byte packet; PLAYER_CELL = two-byte dot key.
; Returns: Carry clear = both appended; set = capacity refusal with fault bit 1 latched.
; Clobbers: A, B, D, X, U and condition codes.
; Reads: Both counts, INTENTS, PLAYER_CELL and AD_FAULT on refusal.
; Writes: Both journal records/counts, or AD_FAULT on refusal.
; Side effects: No drawing; both capacities are checked before the first record write.
; Invariants: Counts are at most eight; refusal leaves both counts unchanged.
; Other entry points: None
; === End ===
adaptive_append
        lda AD_COUNT_A                   ; Fetch owner A record count for capacity checking or slot addressing.
        cmpa #8                          ; Reject a full journal before writing either owner history.
        bhs aa_fault                     ; If unsigned greater/equal (C=0), refuse both appends without changing counts.
        lda AD_COUNT_B                   ; Fetch owner B record count before its corresponding append.
        cmpa #8                          ; Reject a full journal before writing either owner history.
        bhs aa_fault                     ; If unsigned greater/equal (C=0), refuse both appends without changing counts.
        ldu #HISTORY_A                   ; Choose owner A journal as the first copy destination.
        lda AD_COUNT_A                   ; Fetch owner A record count for capacity checking or slot addressing.
        lbsr aa_record                   ; Copy/filter one record; count is published by the caller.
        inc AD_COUNT_A                   ; Publish owner A new count only after its record is complete.
        ldu #HISTORY_B                   ; Choose owner B journal independently of owner A count.
        lda AD_COUNT_B                   ; Fetch owner B record count before its corresponding append.
        lbsr aa_record                   ; Copy/filter one record; count is published by the caller.
        inc AD_COUNT_B                   ; Publish owner B new count only after its record is complete.
        andcc #$FE                       ; Clear carry. Report successful append to both histories.
        rts                              ; Return to the caller; preserve the final condition codes.
aa_fault
        lda AD_FAULT                     ; Take latched adaptive refusal bits into A.
        ora #2                           ; Latch append-capacity fault bit 1 without clearing other faults.
        sta AD_FAULT                     ; Record A as latched adaptive refusal bits.
        orcc #1                          ; Set carry. Report append refusal without clearing other flags.
        rts                              ; Return carry set: both appends were refused.

; === Subroutine ===
; Name: aa_record
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Copy an eighteen-byte record while excluding transient actor and popup damage.
; Deep dive: adaptive-frame-scheduling
; Arguments: U = history base; A = zero-based free record index below eight.
; Returns: U = address of copied cell key; filtered record stored.
; Clobbers: A, B, D, X, U and condition codes.
; Reads: INTENTS[0..15]; PLAYER_CELL; copied record mask bytes.
; Writes: Selected record only.
; Side effects: Multiplies index by eighteen, copies sixteen intent bytes and appends the cell key.
; Invariants: Caller performs capacity checks and publishes the count only after this copy.
; Other entry points: None
; === End ===
; Records are sixteen intent bytes followed by the two-byte player-cell key. Counts are updated by the caller only after filtering.
aa_record
        ldb #18                          ; Use the exact record stride: sixteen intent bytes plus a cell key.
        mul                              ; Form unsigned A times B in D for a fixed-stride record/table offset.
        leau d,u                         ; Address the selected free eighteen-byte history record.
        ldx #INTENTS                     ; Read the current tick packet in byte order.
        ldb #16                          ; Copy exactly the sixteen-byte intent payload before adding its key.
aa_copy
        lda ,x+                          ; Fetch the next packet byte and advance the source cursor.
        sta ,u+                          ; Store that byte and advance toward the appended cell-key slot.
        decb                             ; Count down copied payload bytes; the key is handled separately.
        bne aa_copy                      ; If Z=0, copy the next intent byte.
        ldd PLAYER_CELL                  ; Capture both player cell coordinates as the dot coverage key.
        std ,u                           ; Append the two-byte dot key after the sixteen-byte intent payload.
        ; Exclude actor/popup/death and transient enemy scratch from history.
        lda -16,u                        ; Revisit primary flags at record byte 0 after the copy advanced U.
        anda #$7E                        ; Retain persistent primary damage; remove transient actor flags.
        sta -16,u                        ; Replace copied primary flags with persistent-only coverage.
        lda -15,u                        ; Revisit secondary flags at record byte 1.
        anda #$1E                        ; Retain persistent secondary damage; exclude popup/death bits.
        sta -15,u                        ; Replace copied secondary flags with persistent-only coverage.
        lda -8,u                         ; Revisit enemy damage flags at record byte 8.
        anda #$18                        ; Keep only persistent enemy/background coverage classes.
        sta -8,u                         ; Remove transient enemy capture details from the retained packet.
        rts                              ; Return to the caller; preserve the final condition codes.

; A=target owner 0/1. Save complete transient intents as big-endian pairs.
; Restore reverse pair order; stack size and saved owner offset stay identical.
; Production wrapper restores all buffer-old actors before entering here.

; === Subroutine ===
; Name: adaptive_reduce
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Replay whole-layer damage and only the latest surviving keyed coverage for one owner.
; Deep dive: adaptive-frame-scheduling
; Arguments: A = framebuffer owner 0 or 1; buffer-old actors already restored.
; Returns: Caller A, INTENTS and PLAYER_CELL restored; selected history remains retained.
; Clobbers: B, X, Y, U and condition codes through drawing callbacks; A restored.
; Reads: Selected journal/count; saved current intents and player cell; reducer scratch.
; Writes: AD_PTR/TOTAL/RESET/INDEX/CLASS/SCAN/BATCH; temporary INTENTS and PLAYER_CELL.
; Side effects: Calls global and keyed drawing bindings; selected BACK pixels may change.
; Invariants: Stage rebuild dominates all older damage; counts are consumed only by adaptive_complete.
; Other entry points: None
; === End ===
adaptive_reduce
        pshs a                           ; Keep the target owner above the complete caller packet snapshot.
        ldd INTENTS+0                    ; Save caller intent bytes 0 and 1 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+2                    ; Save caller intent bytes 2 and 3 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+4                    ; Save caller intent bytes 4 and 5 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+6                    ; Save caller intent bytes 6 and 7 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+8                    ; Save caller intent bytes 8 and 9 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+10                   ; Save caller intent bytes 10 and 11 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+12                   ; Save caller intent bytes 12 and 13 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd INTENTS+14                   ; Save caller intent bytes 14 and 15 before using live fields for replay.
        pshs d                           ; Save D on the descending stack for later restoration.
        ldd PLAYER_CELL                  ; Save the caller current cell key after saving all sixteen intent bytes.
        pshs d                           ; Save D on the descending stack for later restoration.
        lda 18,s                         ; Recover the saved owner selector above eighteen bytes of packet/cell data.
        beq adr_a                        ; If Z=1, select owner A history.
        ldu #HISTORY_B                   ; Nonzero owner selects framebuffer B retained pixels/history.
        ldb AD_COUNT_B                   ; Capture B history length without consuming its retained records.
        bra adr_owner                    ; Continue to snapshot the chosen owner bounds; test flags are unchanged.
adr_a
        ldu #HISTORY_A                   ; Owner zero selects framebuffer A retained pixels/history.
        ldb AD_COUNT_A                   ; Capture A history length without consuming its retained records.
; Snapshot this owner base and count. The global merge accumulates broad damage while keyed damage stays in the retained records.
adr_owner
        stu AD_PTR                       ; Keep this owner base stable while U later walks individual records.
        stb AD_TOTAL                     ; Use one fixed count bound throughout all replay passes.
        clr AD_RESET                     ; Initially no whole-box reset hides earlier box keys.
        clr AD_INDEX                     ; Begin the whole-layer merge at the oldest retained record.
        ldx #INTENTS                     ; Build global damage in a temporary zeroed live packet.
        ldb #4                           ; Four iterations of four CLR instructions clear the sixteen-byte packet.
adr_zero
        clr ,x+                          ; Clear the next temporary packet byte before merging whole-layer bits.
        clr ,x+                          ; Clear the next temporary packet byte before merging whole-layer bits.
        clr ,x+                          ; Clear the next temporary packet byte before merging whole-layer bits.
        clr ,x+                          ; Clear the next temporary packet byte before merging whole-layer bits.
        decb                             ; Count down four groups, each clearing four temporary intent bytes.
        bne adr_zero                     ; If Z=0, clear another four temporary intent bytes.
        ; Merge only whole-layer classes; latest keyed coverage stays separate.
        ldx AD_PTR                       ; Return to the selected journal beginning for whole-layer merging.
adr_merge
        lda AD_INDEX                     ; Read the current record position within this owner retained history.
        cmpa AD_TOTAL                    ; Stop this pass when the selected owner retained count is reached.
        bhs adr_globals                  ; If unsigned greater/equal (C=0), dispatch accumulated whole-layer damage.
        lda ,x                           ; Read this retained record primary damage flags.
        anda #$4E                        ; Merge only whole-layer primary classes; keyed dot/box stay separate.
        ora INTENTS                      ; Accumulate this record broad primary damage with earlier records.
        sta INTENTS                      ; Store the merged whole-layer primary flags for global callbacks.
        lda 1,x                          ; Read this retained record secondary damage flags.
        anda #$1A                        ; Merge whole-layer secondary damage, leaving keyed letters separate.
        ora INTENTS+1                    ; Accumulate broad secondary damage without merging keyed letters.
        sta INTENTS+1                    ; Store the merged whole-layer secondary flags.
        lda 8,x                          ; Read persistent enemy/background flags from record byte 8.
        anda #$18                        ; Merge only persistent enemy background classes.
        ora INTENTS+8                    ; Accumulate persistent enemy/background damage classes.
        sta INTENTS+8                    ; Store the merged persistent enemy/background flags.
        lda 1,x                          ; Read this retained record secondary damage flags.
        bita #8                          ; Test whole-box reset coverage; keyed boxes before it are obsolete.
        beq adr_merge_next               ; If Z=1, advance without changing the box-reset boundary.
        lda AD_INDEX                     ; Read the current record position within this owner retained history.
        inca                             ; Move past this reset record; earlier keyed box damage is obsolete.
        sta AD_RESET                     ; Remember the first record after the latest whole-box reset.
adr_merge_next
        leax 18,x                        ; Advance the whole-layer scan by one complete history record.
        inc AD_INDEX                     ; Advance this merge/keyed-pass record index.
        bra adr_merge                    ; Continue to merge the next retained packet; test flags are unchanged.
; A stage rebuild replaces all earlier persistent coverage; otherwise replay global classes before the keyed passes.
adr_globals
        ; Stage dominates all preceding persistent coverage.
        lda INTENTS                      ; Check merged primary damage for stage reconstruction dominance.
        bita #$40                        ; A stage rebuild dominates every preceding retained damage item.
        bne adr_stage                    ; If Z=0, rebuild the entire stage instead of replaying older damage.
        clra                             ; Select global class zero: persistent entities.
        jsr GLOBAL_CALLBACK              ; Render the selected global damage class in A.
        lda #1                           ; Select the global HUD/lives damage class.
        jsr GLOBAL_CALLBACK              ; Render the selected global damage class in A.
        lda #2                           ; Select perimeter-reset/multiplier global damage.
        jsr GLOBAL_CALLBACK              ; Render the selected global damage class in A.
        clr AD_CLASS                     ; Begin keyed passes with class zero: dot removal.
; The box pass starts after the last whole-box reset. Other keyed classes scan from the oldest retained record.
adr_class
        lda AD_CLASS                     ; Use the current keyed class for pass selection or callback dispatch.
        cmpa #1                          ; Only keyed box class skips records before the last whole-box reset.
        bne adr_class_zero               ; If Z=0, start this class at the oldest record.
        lda AD_RESET                     ; Start box replay after the latest reset that replaced older box coverage.
        bra adr_class_index              ; Continue to install this class starting index; test flags are unchanged.
adr_class_zero
        clra                             ; Start this keyed class at the oldest retained record.
adr_class_index
        sta AD_INDEX                     ; Install the oldest eligible record index for this class.
; Compute one record address, reject absent classes and suppress keys with a newer matching record before drawing.
adr_item
        lda AD_INDEX                     ; Read the current record position within this owner retained history.
        cmpa AD_TOTAL                    ; Stop this pass when the selected owner retained count is reached.
        bhs adr_class_next               ; If unsigned greater/equal (C=0), advance to the next keyed class.
        ldb #18                          ; Scale current record index by the eighteen-byte history stride.
        mul                              ; Form unsigned A times B in D for a fixed-stride record/table offset.
        ldu AD_PTR                       ; Reconstruct the selected record pointer from the stable journal base.
        leau d,u                         ; Apply index times eighteen to address this candidate record.
        lbsr adr_present                 ; Test selected class presence without changing U; C is the result.
        bcc adr_item_next                ; If C=0, skip this absent or superseded key.
        stu AD_SCAN                      ; Save this candidate while the newer-record search advances U.
        lbsr adr_newer                   ; Search newer records; C set suppresses the current key.
        bcs adr_item_next                ; If C=1, skip this absent or superseded key.
        ldu AD_SCAN                      ; Recover the surviving candidate after the newer-key scan.
        lbsr adr_load                    ; Expose this surviving record as the callback intent packet.
        lda AD_CLASS                     ; Use the current keyed class for pass selection or callback dispatch.
        jsr KEY_CALLBACK                 ; Render this final keyed item using the loaded history packet.
adr_item_next
        inc AD_INDEX                     ; Advance this merge/keyed-pass record index.
        bra adr_item                     ; Continue to inspect the next record for this class; test flags are unchanged.
adr_class_next
        inc AD_CLASS                     ; Advance dot -> box -> letter -> primary gate -> secondary gate.
        lda AD_CLASS                     ; Use the current keyed class for pass selection or callback dispatch.
        cmpa #5                          ; Stop after the five keyed classes, numbered zero through four.
        blo adr_class                    ; If unsigned lower (C=1), select the next keyed pass.
        bra adr_restore                  ; Continue to restore the complete caller intent packet; test flags are unchanged.
adr_stage
        lda #3                           ; Select the full-stage reconstruction callback.
        jsr GLOBAL_CALLBACK              ; Render the selected global damage class in A.
; Restore the saved cell and intent pairs in exact reverse order; the caller sees its original transient packet.
adr_restore
        puls d                           ; Restore D from the stack in reverse save order.
        std PLAYER_CELL                  ; Restore the caller live cell key before its original intent packet.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+14                   ; Restore caller intent bytes 14 and 15 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+12                   ; Restore caller intent bytes 12 and 13 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+10                   ; Restore caller intent bytes 10 and 11 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+8                    ; Restore caller intent bytes 8 and 9 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+6                    ; Restore caller intent bytes 6 and 7 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+4                    ; Restore caller intent bytes 4 and 5 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+2                    ; Restore caller intent bytes 2 and 3 in reverse pair order.
        puls d                           ; Restore D from the stack in reverse save order.
        std INTENTS+0                    ; Restore caller intent bytes 0 and 1 in reverse pair order.
        puls a                           ; Recover the original target owner after restoring the full packet.
        rts                              ; Return to the caller; preserve the final condition codes.

; Check whether U carries the requested keyed class. Carry is presence.

; === Subroutine ===
; Name: adr_present
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Test whether an eighteen-byte record carries the requested keyed damage class.
; Deep dive: adaptive-frame-scheduling
; Arguments: U = record start; AD_CLASS = 0 dot, 1 box, 2 letter, 3 primary gate, 4 secondary gate.
; Returns: Carry set = class present; carry clear = absent; U preserved.
; Clobbers: A and condition codes.
; Reads: AD_CLASS; intent flag bytes 0/1 or gate IDs 9/11 in record U.
; Writes: None.
; Side effects: None.
; Invariants: Presence tests preserve the record address for newer-key comparison.
; Other entry points: None
; === End ===
adr_present
        lda AD_CLASS                     ; Select which record flag or gate lane determines presence.
        beq ap_dot                       ; If Z=1, test retained dot coverage.
        cmpa #1                          ; Class one uses the primary box-damage bit.
        beq ap_box                       ; If Z=1, test retained box coverage.
        cmpa #2                          ; Class two uses the secondary letter-damage bit.
        beq ap_letter                    ; If Z=1, test retained letter coverage.
        cmpa #3                          ; Class three reads the primary gate ID; class four reads secondary.
        beq ap_gate                      ; If Z=1, test the primary gate lane.
        tst 11,u                         ; Secondary gate ID at record byte 11: zero means absent.
        bra ap_test                      ; Continue to share the zero/nonzero presence result; test flags are unchanged.
ap_gate
        tst 9,u                          ; Primary gate ID at record byte 9: zero means absent.
ap_test
        beq ap_no                        ; If Z=1, return carry clear for absent coverage.
        orcc #1                          ; Set carry. Report selected keyed coverage present.
        rts                              ; Return the established carry result without altering flags.
ap_dot
        lda ,u                           ; Read primary flags for the dot or box presence test.
        anda #$20                        ; Dot coverage is primary flag bit 5.
        bra ap_test                      ; Continue to share the zero/nonzero presence result; test flags are unchanged.
ap_box
        lda ,u                           ; Read primary flags for the dot or box presence test.
        anda #$10                        ; Box coverage is primary flag bit 4.
        bra ap_test                      ; Continue to share the zero/nonzero presence result; test flags are unchanged.
ap_letter
        lda 1,u                          ; Read secondary flags for letter coverage presence.
        anda #4                          ; Letter coverage is secondary flag bit 2.
        bra ap_test                      ; Continue to share the zero/nonzero presence result; test flags are unchanged.
ap_no
        andcc #$FE                       ; Clear carry. Report selected keyed coverage absent.
        rts                              ; Return carry clear: selected coverage class is absent.

; A later matching coverage key supersedes current. Gate keys compare both
; fields, allowing a gate to move between primary and secondary slots.

; === Subroutine ===
; Name: adr_newer
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Search later records for coverage that supersedes the current keyed item.
; Deep dive: adaptive-frame-scheduling
; Arguments: AD_SCAN = current record; AD_INDEX = its index; AD_CLASS selects key.
; Returns: Carry set = newer matching key exists; clear = current item survives.
; Clobbers: A, B, D, X, U and condition codes.
; Reads: Selected history, AD_INDEX/TOTAL/CLASS/SCAN.
; Writes: AD_BATCH as newer-record scan index.
; Side effects: No drawing; scans records strictly after AD_INDEX.
; Invariants: Gate keys compare both lanes; box reset handling is established by adaptive_reduce.
; Other entry points: None
; === End ===
adr_newer
        lda AD_INDEX                     ; Start searching strictly after this candidate record.
        inca                             ; Exclude the current record from its own replacement search.
        sta AD_BATCH   ; reducer owns finished batch scratch
        ldu AD_SCAN                      ; Anchor the scan at the candidate before stepping to later records.
an_next
        lda AD_BATCH                     ; Read the next later-record index from completed-batch scratch.
        cmpa AD_TOTAL                    ; Exhausting the history means no later key supersedes this one.
        bhs an_no                        ; If unsigned greater/equal (C=0), keep this key because no newer match exists.
        leau 18,u                        ; Advance to the next complete retained record.
        lda AD_CLASS                     ; Take keyed damage class into A.
        cmpa #3                          ; Classes three and four both compare gate IDs across two lanes.
        bhs an_gate                      ; If unsigned greater/equal (C=0), compare a gate ID across both later lanes.
        ; adr_present changes A/CC only; U remains the newer record.
        lbsr adr_present                 ; Test selected class presence without changing U; C is the result.
        bcc an_skip                      ; If C=0, continue searching later records.
        ldx AD_SCAN                      ; Compare later coverage against the original candidate key.
        lda AD_CLASS                     ; Take keyed damage class into A.
        beq an_dot                       ; If Z=1, compare two-byte player-cell keys.
        cmpa #1                          ; Box keys use one byte; letter keys use the two-byte payload at offset four.
        beq an_box                       ; If Z=1, compare box IDs.
        ldd 4,u                          ; Load the newer two-byte letter key from record bytes 4 and 5.
        cmpd 4,x                         ; Check whether the newer letter key replaces the current letter.
        bra an_compare                   ; Continue to test the key comparison result; test flags are unchanged.
an_dot
        ldd 16,u                         ; Load the newer dot cell key appended after the intent packet.
        cmpd 16,x                        ; Check whether the newer dot key covers the same cell.
        bra an_compare                   ; Continue to test the key comparison result; test flags are unchanged.
an_box
        lda 2,u                          ; Read the newer keyed box ID.
        cmpa 2,x                         ; Check whether the later box key supersedes this box.
        bra an_compare                   ; Continue to test the key comparison result; test flags are unchanged.
; A gate can change lanes between records. Compare this gate ID against both later lanes, independent of slot.
an_gate
        ldx AD_SCAN                      ; Compare later coverage against the original candidate key.
        lda AD_CLASS                     ; Take keyed damage class into A.
        cmpa #3                          ; Classes three and four both compare gate IDs across two lanes.
        bne an_second                    ; If Z=0, take the current secondary gate key.
        lda 9,x                          ; Take the current primary gate ID as the coverage key.
        bra an_gate_key                  ; Continue to compare the current gate key with both later lanes; test flags are unchanged.
an_second
        lda 11,x                         ; Take the current secondary gate ID as the coverage key.
an_gate_key
        cmpa 9,u                         ; Check whether the newer primary lane covers this gate.
        beq an_yes                       ; If Z=1, suppress this superseded key.
        cmpa 11,u                        ; Check the newer secondary lane as well; gates may change slots.
an_compare
        beq an_yes                       ; If Z=1, suppress this superseded key.
an_skip
        inc AD_BATCH                     ; Move the newer-record scan index forward without touching AD_INDEX.
        bra an_next                      ; Continue to inspect the next newer record; test flags are unchanged.
an_no
        andcc #$FE                       ; Clear carry. Report this key survives all later records.
        rts                              ; Return carry clear: no newer key suppresses this item.
an_yes
        orcc #1                          ; Set carry. Report a later record supersedes this key.
        rts                              ; Return the established carry result without altering flags.

; === Subroutine ===
; Name: adr_load
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Load one retained packet and its cell key into the callback-facing live fields.
; Deep dive: adaptive-frame-scheduling
; Arguments: U = selected eighteen-byte record.
; Returns: INTENTS and PLAYER_CELL contain that record; U unchanged.
; Clobbers: A, B, D and condition codes.
; Reads: Eighteen record bytes at U.
; Writes: INTENTS[0..15]; PLAYER_CELL.
; Side effects: Makes the selected historical damage visible to the drawing binding.
; Invariants: Outer reducer saves and restores the complete original packet and cell key.
; Other entry points: None
; === End ===
adr_load
        ldd 0,u                          ; Read retained bytes 0 and 1 without advancing U.
        std INTENTS+0                    ; Expose retained packet bytes 0 and 1 to the drawing binding.
        ldd 2,u                          ; Read retained bytes 2 and 3 without advancing U.
        std INTENTS+2                    ; Expose retained packet bytes 2 and 3 to the drawing binding.
        ldd 4,u                          ; Read retained bytes 4 and 5 without advancing U.
        std INTENTS+4                    ; Expose retained packet bytes 4 and 5 to the drawing binding.
        ldd 6,u                          ; Read retained bytes 6 and 7 without advancing U.
        std INTENTS+6                    ; Expose retained packet bytes 6 and 7 to the drawing binding.
        ldd 8,u                          ; Read retained bytes 8 and 9 without advancing U.
        std INTENTS+8                    ; Expose retained packet bytes 8 and 9 to the drawing binding.
        ldd 10,u                         ; Read retained bytes 10 and 11 without advancing U.
        std INTENTS+10                   ; Expose retained packet bytes 10 and 11 to the drawing binding.
        ldd 12,u                         ; Read retained bytes 12 and 13 without advancing U.
        std INTENTS+12                   ; Expose retained packet bytes 12 and 13 to the drawing binding.
        ldd 14,u                         ; Read retained bytes 14 and 15 without advancing U.
        std INTENTS+14                   ; Expose retained packet bytes 14 and 15 to the drawing binding.
        ldd 16,u                         ; Read retained bytes 16 and 17 without advancing U.
        std PLAYER_CELL                  ; Expose this record appended cell key for dot/pickup repair.
        rts                              ; Return to the caller; preserve the final condition codes.

; Call after completed work, before the ordinary publish gateway. Every helper
; callback must include any input/audio work in this measured interval.

; === Subroutine ===
; Name: adaptive_complete
; Type: Subroutine
; Category: adaptive-scheduling
; Summary: Measure completed work, choose publication cadence and consume only its owner history.
; Deep dive: adaptive-frame-scheduling
; Arguments: A = completed owner 0 or 1; AD_BEGIN marks the work interval.
; Returns: AD_END and AD_DUE updated; selected owner count cleared; A restored.
; Clobbers: B, X and condition codes; A restored.
; Reads: FRAMES; AD_BEGIN, AD_QUICK and AD_RATE.
; Writes: AD_END, AD_RATE, AD_QUICK, AD_DUE and selected count.
; Side effects: Selects rate two after a clock crossing; eight quick completions permit rate one.
; Invariants: Only completed work retires a history; ordinary framebuffer gateway publishes later.
; Other entry points: None
; === End ===
adaptive_complete
        pshs a                           ; Keep the completed owner while D is reused for clock arithmetic.
        lbsr adaptive_clock              ; Snapshot raw FRAMES atomically; D receives the timestamp.
        std AD_END                       ; Replace the temporary rebuild marker with the actual completion timestamp.
        subd AD_BEGIN                    ; Measure whole-work raw-frame crossings, including caller audio work.
        beq ac_quick                     ; If Z=1, extend the within-tick completion streak.
        lda #2                           ; A clock-crossing work interval selects the slower two-frame cadence.
        sta AD_RATE                      ; Install the selected one- or two-frame cadence.
        clr AD_QUICK                     ; Restart the quick streak after a slow interval or cadence promotion.
        bra ac_due                       ; Continue to schedule the next composition deadline; test flags are unchanged.
; A completion within the same raw clock tick extends the quick streak; eight such completions allow faster cadence.
ac_quick
        inc AD_QUICK                     ; Count another completion that crossed no raw clock tick.
        lda AD_QUICK                     ; Check whether the fast-work streak is long enough to reduce cadence.
        cmpa #8                          ; Require eight within-tick completions before returning to rate one.
        blo ac_due                       ; If unsigned lower (C=1), schedule the next composition deadline.
        lda #1                           ; Eight quick completions permit the one-frame cadence.
        sta AD_RATE                      ; Install the selected one- or two-frame cadence.
        clr AD_QUICK                     ; Restart the quick streak after a slow interval or cadence promotion.
; Compute the next deadline from the measured start, then retire only the completed framebuffer owner history.
ac_due
        clra                             ; Zero-extend the one-byte cadence into a sixteen-bit deadline increment.
        ldb AD_RATE                      ; Use the selected raw-frame interval as the deadline increment.
        addd AD_BEGIN                    ; Schedule the next deadline relative to this work start.
        std AD_DUE                       ; Publish the next admission deadline for adaptive_batch.
        puls a                           ; Recover which completed framebuffer history may be retired.
        ldx #AD_COUNT_A                  ; Address the adjacent owner count bytes using owner zero or one.
        clr a,x                          ; Consume only the finished owner count: A=0 selects A, A=1 selects B.
        rts                              ; Return to the caller; preserve the final condition codes.
; End marker for generator partitioning; no storage or executable byte is emitted here.
adaptive_end
