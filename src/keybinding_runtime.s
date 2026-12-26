; DOC-002 source-contract mirror contract key_service profile=keybindings: Dispatch physical input, authored menu painting, capture navigation or default initialization.
; DOC-002 source-contract mirror contract key_init profile=keybindings: Restore five gameplay defaults and initialize physical-input history and wake state.
; DOC-002 source-contract mirror contract key_scan profile=keybindings: Sample eight physical columns, latch fresh wake edges, and produce held actions and menu edges.
; DOC-002 source-contract mirror contract key_down profile=keybindings: Test one column-times-eight-plus-row physical switch while preserving caller indexes.
; DOC-002 source-contract mirror contract key_capture profile=keybindings: Reject conflicting or ambiguous keys and consume accepted or cancelled capture through release.
; DOC-002 source-contract mirror contract key_tick profile=keybindings: Navigate five gameplay actions and BACK with wrap-around, or begin waiting for a replacement switch.
; DOC-002 source-contract mirror contract key_paint profile=keybindings: Repaint all hydrated rows or only the previous and current selected rows for the prepared owner.
; DOC-002 source-contract mirror contract key_waiting profile=keybindings: Report whether the current row owns active capture parentheses.
; DOC-002 source-contract mirror contract key_name profile=keybindings: Resolve a physical switch to its single glyph or descriptive key name.
; DOC-002 source-contract mirror contract key_text profile=keybindings: Paint an authored length-delimited glyph run.
; DOC-002 source-contract mirror contract key_char profile=keybindings: Paint one source glyph through the resident shared mask renderer.
; DOC-002 source-contract mirror profile keybindings Inputs: Physical CoCo switch columns, session bindings, capture state and prepared menu BACK; B selects scan, paint, menu tick or reset.
; DOC-002 source-contract mirror profile keybindings Outputs: Five held gameplay actions, fresh fixed menu edges, retained bindings or selected menu pixels; menu tick returns B=$FF to retain or B=6 to return.
; DOC-002 source-contract mirror profile keybindings Clobbers: A, B, D, X, Y, U and condition codes except source-preserved registers; every stack return is balanced.
; DOC-002 source-contract mirror profile keybindings Reads: PIA keyboard rows, current screen ID from the generated presentation map, retired-boot-area bindings/capture state, immutable font masks and authored key-name/menu records.
; DOC-002 source-contract mirror profile keybindings Writes: Unbanked low RAM $0287-$029A and menu-owned edge/selection/dirty bytes; prepared BACK pixels and module-local owner selection cache.
; DOC-002 source-contract mirror profile keybindings Side effects: Capture suppresses global and local consumers through accepted-key release; painting calls the resident mask renderer without changing PAR5.
; DOC-002 source-contract mirror profile keybindings Invariants: The page-$3D stream places key_service at generated KEY_SERVICE_EXEC=max($BA00,audio runtime end); caller gateway restores its PAR5; bindings reset at startup and never persist to storage.
; @audit {"id":"session-key-state","kind":"scratch","symbol":"KB_BIND","width":20,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"session keybinding input/capture","initialization":"five editable bytes at $0287-$028B; fixed-menu held state uses reserved $028C; $028D holds foreground wake latch, scan-prime, joystick sample and previous joystick direction bits; key_init clears keyboard history before startup input","lifetime":"Boot descriptors retire before initialization. Bindings and previous physical samples retain between scans; page-$24 menu scan consumes the wake latch; joystick sample bit is transient","clobbers":"Key service owns $0287-$029A; page-$24 menu scan also updates $028D and main.s reads its wake-only bit; main.s consumes only the first four movement bits; A fresh live ACTION edge latches a skull drop when inventory is available; $028C tracks fixed arrows, Enter and Back across phases; $DF is updated only during menu screens so name-entry row state remains owned by the name renderer; ","reference_modules":["keybinding-runtime","two-player-runtime"]}
; RSCH-014 C3 prototype extension: menu edges track physical state in all phases.
; Source edit is isolated research, not the approved repair implementation.
; Loaded after the unchanged audio prefix in the existing page-$3D stream.

; The banked keyboard service separates physical scan and capture from menu rendering.
; The resident gateway owns PAR5 and the low-RAM bindings survive between menu visits.

        pragma 6809
        setdp $00
        ifndef INPUT_JOYSTICK
INPUT_JOYSTICK equ 0
        endc
        include "ladybug_runtime_symbols.inc"
        include "ladybug_audio_symbols.inc"
        ifndef PRESENTATION_NAME_ENTRY_DATA
PRESENTATION_NAME_ENTRY_DATA equ 0
        endc
        include "ladybug_presentation.inc"
        include "ladybug_presentation_symbols.inc"
        include "two_player.inc"

; === Workspace ===
; Name: KB_BIND
; Type: Workspace
; Category: Keyboard state
; Summary: Five gameplay switch IDs in action order.
; Deep dive: screen-flow-and-intermissions
; Reads: key_scan, capture duplicate checks, and key_paint.
; Writes: key_init and accepted replacement.
; Side effects: None
; Invariants: Bindings are local to the current session.
; === End ===
KB_BIND equ $0287
; Bit 7: scan history primed; bit 6: wake-only joystick sample;
; bits 1-3: previous joystick direction (4 is neutral); bit 0: wake edge.
; === Variable ===
; Name: KB_WAKE
; Type: Variable
; Category: Keyboard state
; Summary: Wake latch and keyboard or joystick edge history bits.
; Deep dive: screen-flow-and-intermissions
; Reads: Keyboard scan and presentation wake checks.
; Writes: key_init, key_scan, and menu_scan.
; Side effects: None
; Invariants: Bit 7 primes keyboard history, bit 6 marks joystick wake sampling, bits 1 to 3 hold its
;   previous direction, and bit 0 is the wake edge.
; === End ===
KB_WAKE equ $028D

; === Workspace ===
; Name: KB_ROWS
; Type: Workspace
; Category: Keyboard state
; Summary: Eight physical keyboard sample bytes in column order.
; Deep dive: screen-flow-and-intermissions
; Reads: key_down, fixed menu decoder, capture, and wake edge detector.
; Writes: key_init and key_scan.
; Side effects: None
; Invariants: Within each byte a set bit is a pressed row.
; === End ===
KB_ROWS equ $028E
KB_ACTION_COUNT equ 5
KB_MENU_LAST equ 5

; === Variable ===
; Name: KB_MENU_PREV
; Type: Variable
; Category: Keyboard state
; Summary: Previous fixed menu held mask.
; Deep dive: screen-flow-and-intermissions
; Reads: Keyboard scan edge derivation.
; Writes: key_init and key_scan.
; Side effects: None
; Invariants: Updated even when the current screen cannot consume menu edges.
; === End ===
KB_MENU_PREV equ $028C
KB_FIXED_ENTER equ 6

; === Variable ===
; Name: KB_DOWN
; Type: Variable
; Category: Keyboard state
; Summary: Current five-bit gameplay held mask.
; Deep dive: screen-flow-and-intermissions
; Reads: Gameplay input integration and edge calculation.
; Writes: key_init and key_scan.
; Side effects: None
; Invariants: Each bit corresponds to the same action index as KB_BIND.
; === End ===
KB_DOWN equ $0296

; === Variable ===
; Name: KB_PREV
; Type: Variable
; Category: Keyboard state
; Summary: Previous five-bit gameplay held mask.
; Deep dive: screen-flow-and-intermissions
; Reads: Gameplay edge calculation.
; Writes: key_init and key_scan.
; Side effects: None
; Invariants: Fresh edges are current held bits AND the complement of this mask.
; === End ===
KB_PREV equ $0297

; === Variable ===
; Name: KB_STATE
; Type: Variable
; Category: Keyboard state
; Summary: Capture state for the selected binding.
; Deep dive: screen-flow-and-intermissions
; Reads: key_scan, key_capture, key_tick, and key_waiting.
; Writes: Initialization and capture transitions.
; Side effects: None
; Invariants: 0 idle, 1 waiting for a clean release, 2 choosing, 3 consuming final release.
; === End ===
KB_STATE equ $0298

; === Variable ===
; Name: KB_CAND
; Type: Variable
; Category: Keyboard state
; Summary: Single candidate switch ID during capture.
; Deep dive: screen-flow-and-intermissions
; Reads: Ambiguity detector and duplicate check.
; Writes: key_capture.
; Side effects: None
; Invariants: $FF records absence of a candidate.
; === End ===
KB_CAND equ $0299

; === Variable ===
; Name: KB_WORK
; Type: Variable
; Category: Keyboard state
; Summary: Phase-local keyboard scratch byte.
; Deep dive: screen-flow-and-intermissions
; Reads: Key scan and key painter.
; Writes: Key scan and key painter.
; Side effects: None
; Invariants: Holds a sampled menu mask during scan or previous selection during painting.
; === End ===
KB_WORK equ $029A
        org KEY_SERVICE_EXEC

; === Subroutine ===
; Name: key_service
; Type: Subroutine
; Category: Presentation
; Summary: Dispatch the keyboard service operation from its fixed banked entry.
; Deep dive: screen-flow-and-intermissions
; Arguments: B=0 scan, 1 paint, 2 tick, any other value initialize.
; Returns: As for the selected routine.
; Clobbers: As for the selected routine.
; Reads: Service ID and the selected operation's inputs.
; Writes: Scan, painter, menu or initialization state.
; Side effects: Tail-dispatches to the selected operation or falls through to key_init.
; Invariants: The resident caller maps page $3D and owns restoring PAR5.
; Other entry points: None
; === End ===
key_service
        tstb ; Set N and Z from B.
        beq key_scan ; Branch to key_scan when B is zero.
        cmpb #1 ; Compare B with 1 to set branch flags.
        lbeq key_paint ; Branch to key_paint if B equals 1.
        cmpb #2 ; Compare B with 2 to set branch flags.
        lbeq key_tick ; Branch to key_tick if B equals 2.

; === Subroutine ===
; Name: key_init
; Type: Subroutine
; Category: Presentation
; Summary: Initialize default bindings and start with empty input and paint history.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: Five authored defaults.
; Writes: Bindings, held and edge history, wake state, capture mode, and three cached paint
;   selections.
; Side effects: None
; Invariants: Reset affects the session only. The first keyboard sample primes wake history.
; Other entry points: None
; === End ===
key_init
        ldx #KB_BIND ; Point X at gameplay binding array.
        leay key_defaults,pcr ; Point Y at key_defaults using a PC-relative address.
        ldb #KB_ACTION_COUNT ; Use KB_ACTION_COUNT in B.
ki_copy
        lda ,y+ ; Read the next glyph or descriptor byte and advance Y.
        sta ,x+ ; Store A in X with postincrement by 1.
        decb ; Decrement B and update N and Z.
        bne ki_copy ; Branch to ki_copy when B is nonzero.
        clr KB_DOWN ; Clear current gameplay held mask and set Z.
        clr KB_PREV ; Clear previous gameplay held mask and set Z.
        clr KB_MENU_PREV ; Clear previous fixed menu held mask and set Z.
        clr KB_STATE ; Clear capture state and set Z.
        lda #8 ; Use 8 in A.
        sta KB_WAKE ; Store A in wake state and latch.
        ldx #KB_ROWS ; Point X at eight sampled column masks.
        ldb #8 ; Use 8 in B.
; Initialize all physical-column history before the first scan.
ki_wake_rows
        clr ,x+ ; Clear X with postincrement by 1 and set Z.
        decb ; Decrement B and update N and Z.
        bne ki_wake_rows ; Branch to ki_wake_rows when B is nonzero.
        lda #$FF ; Use $FF in A.
        sta key_painted_select ; Store A in key painted select.
        sta key_painted_select+1 ; Store A in key_painted_select+1.
        sta key_painted_select+2 ; Store A in key_painted_select+2.
        rts ; Return to the address on the system stack.

; === Table ===
; Name: key_defaults
; Type: Table
; Category: Authored display and input data
; Summary: Default physical switch IDs for the five gameplay actions.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: key_init.
; Writes: None
; Side effects: None
; Invariants: Order matches KB_BIND. ACTION uses SPACE, physical ID 59.
; === End ===
key_defaults
        fcb 27,35,43,51,59

; === Subroutine ===
; Name: key_scan
; Type: Subroutine
; Category: Presentation
; Summary: Read all eight physical keyboard columns and derive wake, gameplay, and fixed menu input.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: PIA keyboard rows, bindings, old row and edge history, capture state, and current screen.
; Writes: Physical rows, wake latches, held actions, menu edges and capture state.
; Side effects: Drives the PIA column port and restores it to $FF. May request a skull drop on a fresh
;   gameplay action.
; Invariants: Capture consumes input until release. Menu aliases are updated only on screens that own
;   them.
; Other entry points: None
; === End ===
key_scan
        ; $D0 belongs to the instruction colour clock off menu screens.
        ; ks_local publishes every menu edge, including zero; capture clears locally.
        ldx #KB_ROWS ; Point X at eight sampled column masks.
        lda #$FE ; Use $FE in A.
; Drive one active-low PIA select line, snapshot the pressed rows, and compare with the previous sample before replacing it.
ks_column
        sta $FF02 ; Drive the PIA keyboard column-select lines with A.
        pshs a ; Save A on the system stack.
        lda $FF00 ; Read PIA keyboard row port into A.
        coma ; Invert A to turn active-low inputs into pressed bits or to isolate newly pressed switches.
        anda #$7F ; Mask A with $7F.
        pshs a ; Save A on the system stack.
        lda ,x ; Load A from X.
        coma ; Invert A to turn active-low inputs into pressed bits or to isolate newly pressed switches.
        anda ,s ; Mask A with memory at S.
        beq ks_wake_next ; Branch to ks_wake_next when A is zero.
        lda KB_WAKE ; Read wake state and latch into A.
        bita #$80 ; Test A against $80 while preserving the accumulator.
        beq ks_wake_next ; Branch to ks_wake_next if A and $80 have no set bit in common.
        ora #1 ; Combine A with 1.
        sta KB_WAKE ; Store A in wake state and latch.
; Store the sampled column after preserving any fresh wake edge.
ks_wake_next
        puls a ; Restore A from the system stack.
        sta ,x+ ; Store A in X with postincrement by 1.
        puls a ; Restore A from the system stack.
        lsla ; Shift A left and put the outgoing bit in carry.
        ora #1 ; Combine A with 1.
        cmpx #KB_ROWS+8 ; Compare X with KB_ROWS+8 to set branch flags.
        blo ks_column ; Branch to ks_column if X is below KB_ROWS+8.
        lda KB_WAKE ; Read wake state and latch into A.
        ora #$80 ; Combine A with $80.
        sta KB_WAKE ; Store A in wake state and latch.
        lda #$FF ; Drive all keyboard column select lines inactive.
        sta $FF02 ; Drive the PIA keyboard column-select lines with A.
        ifne INPUT_JOYSTICK
        lda #$34 ; Use $34 in A.
        sta $FF01 ; Store A in PIA control register.
        endc
        clr KB_WORK ; Clear keyboard service scratch and set Z.
        lda KB_ROWS+3 ; Read KB_ROWS+3 into A.
        bita #8 ; Test A against 8 while preserving the accumulator.
        beq ks_menu_down ; Branch to ks_menu_down if A and 8 have no set bit in common.
        inc KB_WORK ; Increment keyboard service scratch and update N and Z.
ks_menu_down
        lda KB_ROWS+4 ; Read KB_ROWS+4 into A.
        bita #8 ; Test A against 8 while preserving the accumulator.
        beq ks_menu_left ; Branch to ks_menu_left if A and 8 have no set bit in common.
        lda KB_WORK ; Read keyboard service scratch into A.
        ora #2 ; Combine A with 2.
        sta KB_WORK ; Store A in keyboard service scratch.
ks_menu_left
        lda KB_ROWS+5 ; Read KB_ROWS+5 into A.
        bita #8 ; Test A against 8 while preserving the accumulator.
        beq ks_menu_right ; Branch to ks_menu_right if A and 8 have no set bit in common.
        lda KB_WORK ; Read keyboard service scratch into A.
        ora #4 ; Combine A with 4.
        sta KB_WORK ; Store A in keyboard service scratch.
ks_menu_right
        lda KB_ROWS+6 ; Read KB_ROWS+6 into A.
        bita #8 ; Test A against 8 while preserving the accumulator.
        beq ks_menu_enter ; Branch to ks_menu_enter if A and 8 have no set bit in common.
        lda KB_WORK ; Read keyboard service scratch into A.
        ora #8 ; Combine A with 8.
        sta KB_WORK ; Store A in keyboard service scratch.
ks_menu_enter
        lda #KB_FIXED_ENTER ; Use KB_FIXED_ENTER in A.
        lbsr key_down ; Test a single physical switch in the sampled rows.
        beq ks_menu_back ; Branch to ks_menu_back on zero.
        lda KB_WORK ; Read keyboard service scratch into A.
        ora #16 ; Combine A with 16.
        sta KB_WORK ; Store A in keyboard service scratch.
ks_menu_back
        lda #22 ; Use 22 in A.
        lbsr key_down ; Test a single physical switch in the sampled rows.
        beq ks_menu_sampled ; Branch to ks_menu_sampled on zero.
        lda KB_WORK ; Read keyboard service scratch into A.
        ora #32 ; Combine A with 32.
        sta KB_WORK ; Store A in keyboard service scratch.
ks_menu_sampled
        clr KB_DOWN ; Clear current gameplay held mask and set Z.
        ldx #KB_BIND ; Point X at gameplay binding array.
        leay key_bits,pcr ; Point Y at key_bits using a PC-relative address.
        clrb ; Clear B and set Z.
ks_action
        lda b,x ; Load A from X indexed by B.
        lbsr key_down ; Test a single physical switch in the sampled rows.
        beq ks_next ; Branch to ks_next on zero.
        lda KB_DOWN ; Read current gameplay held mask into A.
        ora b,y ; Combine A with memory at Y indexed by B.
        sta KB_DOWN ; Store A in current gameplay held mask.
ks_next
        incb ; Increment B and update N and Z.
        cmpb #KB_ACTION_COUNT ; Compare B with KB_ACTION_COUNT to set branch flags.
        blo ks_action ; Branch to ks_action if B is below KB_ACTION_COUNT.
; Derive fresh action edges from held history. Active capture supersedes global action and local menu consumers.
ks_edges
        lda KB_PREV ; Read previous gameplay held mask into A.
        coma ; Invert A to turn active-low inputs into pressed bits or to isolate newly pressed switches.
        anda KB_DOWN ; Mask A with memory at current gameplay held mask.
        pshs a ; Save A on the system stack.
        lda KB_DOWN ; Read current gameplay held mask into A.
        sta KB_PREV ; Store A in previous gameplay held mask.
        clr $A9 ; Clear $A9 and set Z.
        tst KB_STATE ; Set N and Z from capture state.
        beq ks_global ; Branch to ks_global when capture state is zero.
        puls a ; Restore A from the system stack.
        clr $D0 ; Clear local menu event byte and set Z.
        lda KB_WORK ; Read keyboard service scratch into A.
        sta KB_MENU_PREV ; Store A in previous fixed menu held mask.
        lbra key_capture ; Continue at key_capture.
; Route a fresh ACTION edge to skull drop only when the live gameplay guards and inventory allow it.
ks_global
        puls a ; Restore A from the system stack.
        bita #$10 ; Test A against $10 while preserving the accumulator.
        beq ks_menu ; Branch to ks_menu if A and $10 have no set bit in common.
        lda $A5                  ; live presentation mode only
        ora $A0                  ; automatic entry
        ora $4D                  ; death
        ora $26                  ; stage handoff
        bne ks_menu ; Branch to ks_menu when A is nonzero.
        lda SKULLS_LEFT ; Read SKULLS_LEFT into A.
        beq ks_menu ; Branch to ks_menu on zero.
        sta SKULL_DROP_PENDING ; Store A in SKULL_DROP_PENDING.
; Select the screens that can consume local input. Other screens keep tracking held state to suppress inherited presses.
ks_menu
        lda $A6
        cmpa #PRESENTATION_MAP_ATTRACT
        beq ks_local
        cmpa #PRESENTATION_MAP_HIGH_SCORE
        beq ks_local
        cmpa #PRESENTATION_MAP_OPTIONS
        blo ks_done
; Publish fixed navigation edges only on menu screens. Also retain held state for opposing-arrow and repeat checks.
ks_local
        lda KB_MENU_PREV ; Read previous fixed menu held mask into A.
        coma ; Invert A to turn active-low inputs into pressed bits or to isolate newly pressed switches.
        anda KB_WORK ; Mask A with memory at keyboard service scratch.
        sta $D0 ; Store A in local menu event byte.
        lda KB_WORK ; Read keyboard service scratch into A.
        sta KB_MENU_PREV ; Store A in previous fixed menu held mask.
        sta $DF                   ; local menu held state; screen 5 owns $DF otherwise
        rts ; Return to the address on the system stack.
ks_done
        lda KB_WORK ; Read keyboard service scratch into A.
        sta KB_MENU_PREV          ; track inherited holds without clobbering name-entry row
        rts ; Return to the address on the system stack.

; === Table ===
; Name: key_bits
; Type: Table
; Category: Authored display and input data
; Summary: Single-bit masks ordered from low to high bit.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: key_down and key_scan.
; Writes: None
; Side effects: None
; Invariants: The same masks identify physical row bits and gameplay action bits.
; === End ===
key_bits
        fcb 1,2,4,8,16,32,64,128
; Physical switch identity is column*8 + row. Z means released.
; === Subroutine ===
; Name: key_down
; Type: Subroutine
; Category: Presentation
; Summary: Test a single physical switch in the sampled rows.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=column times eight plus row.
; Returns: A=masked row bit. Z set for released. B and X preserved.
; Clobbers: A and CC
; Reads: Keyboard sample bytes and row masks.
; Writes: None
; Side effects: None
; Invariants: Bits 3 through 5 select an eight-byte column entry and bits 0 through 2 select its row bit.
; Other entry points: None
; === End ===
key_down
        pshs b,x ; Save B, X on the system stack.
        tfr a,b ; Copy A into B without changing flags.
        anda #7 ; Mask A with 7.
        leax key_bits,pcr ; Point X at key_bits using a PC-relative address.
        lda a,x ; Load A from X indexed by A.
        pshs a ; Save A on the system stack.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        lsrb ; Shift B right and put the outgoing bit in carry.
        ldx #KB_ROWS ; Point X at eight sampled column masks.
        lda b,x ; Load A from X indexed by B.
        anda ,s+ ; Mask A with memory at S with postincrement by 1.
        puls b,x,pc ; Restore B, X and return through the stacked PC.

; === Subroutine ===
; Name: key_capture
; Type: Subroutine
; Category: Presentation
; Summary: Wait for release, accept a unique replacement, or cancel and consume the final release.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, CC
; Reads: Capture state, sampled rows, current selection, and existing bindings.
; Writes: Candidate, capture mode, selected binding if accepted, and paint request.
; Side effects: Suppresses local and global consumers while the scan dispatches here.
; Invariants: Rejects chords and switches already bound to a different gameplay action.
; Other entry points: None
; === End ===
key_capture
        ldb KB_STATE ; Read capture state into B.
        cmpb #3 ; Compare B with 3 to set branch flags.
        beq kc_release ; Branch to kc_release if B equals 3.
        lda #22 ; Use 22 in A.
        lbsr key_down ; Test a single physical switch in the sampled rows.
        lbne kc_cancel ; Branch to kc_cancel on nonzero.
; Combine all columns to detect whether every physical key is released. Release arms candidate collection or closes a consumed capture.
kc_release
        ldx #KB_ROWS ; Point X at eight sampled column masks.
        clra ; Clear A and set Z.
kc_held
        ora ,x+ ; Combine A with memory at X with postincrement by 1.
        cmpx #KB_ROWS+8 ; Compare X with KB_ROWS+8 to set branch flags.
        blo kc_held ; Branch to kc_held if X is below KB_ROWS+8.
        ldb KB_STATE ; Read capture state into B.
        cmpb #2 ; Compare B with 2 to set branch flags.
        beq kc_candidate ; Branch to kc_candidate if B equals 2.
        tsta ; Set N and Z from A.
        bne kc_done ; Branch to kc_done when A is nonzero.
        clra ; Clear A and set Z.
        cmpb #1 ; Compare B with 1 to set branch flags.
        bne kc_state ; Branch to kc_state if B differs from 1.
        lda #2 ; Use 2 in A.
kc_state
        sta KB_STATE ; Store A in capture state.
        tsta ; Set N and Z from A.
        bne kc_done ; Branch to kc_done when A is nonzero.
        clr $DF ; Clear local held menu mask and set Z.
kc_done
        rts ; Return to the address on the system stack.
kc_candidate
        lda #$FF ; Use $FF in A.
        sta KB_CAND ; Store A in candidate physical switch ID.
        clrb ; Clear B and set Z.
; Scan all physical IDs. The first press becomes the candidate and a second press rejects the sample.
kc_find
        tfr b,a ; Copy B into A without changing flags.
        lbsr key_down ; Test a single physical switch in the sampled rows.
        beq kc_find_next ; Branch to kc_find_next on zero.
        lda KB_CAND ; Read candidate physical switch ID into A.
        cmpa #$FF ; Compare A with $FF to set branch flags.
        bne kc_reject ; Branch to kc_reject if A differs from $FF.
        stb KB_CAND ; Store B in candidate physical switch ID.
kc_find_next
        incb ; Increment B and update N and Z.
        cmpb #64 ; Compare B with 64 to set branch flags.
        blo kc_find ; Branch to kc_find if B is below 64.
        lda KB_CAND ; Read candidate physical switch ID into A.
        cmpa #$FF ; Compare A with $FF to set branch flags.
        beq kc_done ; Branch to kc_done if A equals $FF.
; Compare the candidate against all other gameplay bindings before replacing the selected row.
kc_unique
        ldx #KB_BIND ; Point X at gameplay binding array.
        clrb ; Clear B and set Z.
kc_duplicate
        cmpb $E0 ; Compare B with memory at menu selection to set branch flags.
        beq kc_unique_next ; Branch to kc_unique_next if B equals memory at menu selection.
        lda b,x ; Load A from X indexed by B.
        cmpa KB_CAND ; Compare A with memory at candidate physical switch ID to set branch flags.
        beq kc_reject ; Branch to kc_reject if A equals memory at candidate physical switch ID.
kc_unique_next
        incb ; Increment B and update N and Z.
        cmpb #KB_ACTION_COUNT ; Compare B with KB_ACTION_COUNT to set branch flags.
        blo kc_duplicate ; Branch to kc_duplicate if B is below KB_ACTION_COUNT.
        ldb $E0 ; Read menu selection into B.
        cmpb #KB_ACTION_COUNT ; Compare B with KB_ACTION_COUNT to set branch flags.
        bhs kc_reject ; Branch to kc_reject if B is at least KB_ACTION_COUNT.
        lda KB_CAND ; Read candidate physical switch ID into A.
        sta b,x ; Store A in X indexed by B.
        bra kc_cancel ; Continue at kc_cancel.
kc_reject
        lda #1 ; Wait for a clean release before accepting a candidate.
        sta KB_STATE ; Store A in capture state.
        rts ; Return to the address on the system stack.
kc_cancel
        lda #3 ; Consume key input until all keys are released.
        sta KB_STATE ; Store A in capture state.
        sta $E1 ; Store A in menu dirty-owner mask.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: key_tick
; Type: Subroutine
; Category: Presentation
; Summary: Move the keybinding cursor, request capture, or return to Options.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: B=$FF retains this menu. B=6 requests Options.
; Clobbers: A, B, CC
; Reads: Capture mode, event bits, held arrows, and selected row.
; Writes: Selected row, capture mode, and dirty bits.
; Side effects: None
; Invariants: Vertical selection wraps across five editable actions and BACK.
; Other entry points: None
; === End ===
key_tick
        ldb #$FF ; Use $FF in B.
        tst KB_STATE ; Set N and Z from capture state.
        bne kt_done ; Branch to kt_done when capture state is nonzero.
        lda $D0 ; Read local menu event byte into A.
        bita #32 ; Test A against 32 while preserving the accumulator.
        bne kt_back ; Branch to kt_back if A and 32 have a set bit in common.
        bita #16 ; Test A against 16 while preserving the accumulator.
        beq kt_arrow ; Branch to kt_arrow if A and 16 have no set bit in common.
        lda $E0 ; Read menu selection into A.
        cmpa #KB_MENU_LAST ; Compare A with KB_MENU_LAST to set branch flags.
        beq kt_back ; Branch to kt_back if A equals KB_MENU_LAST.
        lda #1 ; Wait for a clean release before accepting a candidate.
        sta KB_STATE ; Store A in capture state.
        bra kt_redraw ; Continue at kt_redraw.
kt_arrow
        pshs a ; Save A on the system stack.
        lda $DF ; Read local held menu mask into A.
        anda #3 ; Mask A with 3.
        cmpa #3 ; Compare A with 3 to set branch flags.
        puls a ; Restore A from the system stack.
        beq kt_done ; Branch to kt_done on zero.
        bita #1 ; Test A against 1 while preserving the accumulator.
        beq kt_down ; Branch to kt_down if A and 1 have no set bit in common.
        lda $E0 ; Read menu selection into A.
        deca ; Decrement A and update N and Z.
        bpl kt_store ; Branch to kt_store on nonnegative.
        lda #KB_MENU_LAST ; Use KB_MENU_LAST in A.
        bra kt_store ; Continue at kt_store.
kt_down
        bita #2 ; Test A against 2 while preserving the accumulator.
        beq kt_done ; Branch to kt_done if A and 2 have no set bit in common.
        lda $E0 ; Read menu selection into A.
        inca ; Increment A and update N and Z.
        cmpa #KB_MENU_LAST+1 ; Compare A with KB_MENU_LAST+1 to set branch flags.
        blo kt_store ; Branch to kt_store if A is below KB_MENU_LAST+1.
        clra ; Clear A and set Z.
kt_store
        sta $E0 ; Store A in menu selection.
kt_redraw
        lda #3 ; Use 3 in A.
        sta $E1 ; Store A in menu dirty-owner mask.
kt_done
        rts ; Return to the address on the system stack.
kt_back
        ldb #6 ; Use 6 in B.
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: key_paint
; Type: Subroutine
; Category: Presentation
; Summary: Redraw keybinding labels and right-aligned names for the prepared framebuffer owner.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: None
; Clobbers: A, B, X, Y, CC
; Reads: BACK identity, screen mode, selection history, bindings, and authored label and key-name
;   records.
; Writes: BACK glyphs, text scratch, and owner selection cache.
; Side effects: Calls the resident shared mask renderer.
; Invariants: A full draw refreshes every row. An incremental draw refreshes previous and current
;   selection.
; Other entry points: None
; === End ===
key_paint
        ldb $90 ; Read BACK owner ID into B.
        leax key_painted_select,pcr ; Point X at key_painted_select using a PC-relative address.
        lda b,x ; Load A from X indexed by B.
        ldb $A5 ; Read presentation mode into B.
        cmpb #5 ; Compare B with 5 to set branch flags.
        beq kp_cached ; Branch to kp_cached if B equals 5.
        lda #$FF ; Use $FF in A.
kp_cached
        sta KB_WORK ; Store A in keyboard service scratch.
        clr $D1 ; Clear painted row index and set Z.
        leay key_label_records,pcr ; Point Y at key_label_records using a PC-relative address.
; Choose the glyph colour from the selection. On incremental renders, skip records outside the old and current selected rows.
kp_label
        ldx ,y++ ; Read the next destination word into X and advance past it.
        ldb ,y+ ; Load B from Y with postincrement by 1.
        lda #7 ; Use 7 in A.
        pshs a ; Save A on the system stack.
        lda $D1 ; Read painted row index into A.
        cmpa $E0 ; Compare A with memory at menu selection to set branch flags.
        bne kp_unselected ; Branch to kp_unselected if A differs from memory at menu selection.
        lda #10 ; Use 10 in A.
        sta ,s ; Store A in S.
kp_unselected
        puls a ; Restore A from the system stack.
        sta $29 ; Store A in glyph colour.
        lda KB_WORK ; Read keyboard service scratch into A.
        cmpa #$FF ; Compare A with $FF to set branch flags.
        beq kp_draw ; Branch to kp_draw if A equals $FF.
        lda $D1 ; Read painted row index into A.
        cmpa $E0 ; Compare A with memory at menu selection to set branch flags.
        beq kp_draw ; Branch to kp_draw if A equals memory at menu selection.
        cmpa KB_WORK ; Compare A with memory at keyboard service scratch to set branch flags.
        beq kp_draw ; Branch to kp_draw if A equals memory at keyboard service scratch.
        leay b,y ; Advance Y to Y indexed by B.
        bra kp_next ; Continue at kp_next.
kp_draw
        lbsr key_text ; Draw a positive-length authored key label or value.
        lda $D1 ; Read painted row index into A.
        cmpa #KB_MENU_LAST ; Compare A with KB_MENU_LAST to set branch flags.
        beq kp_next ; Branch to kp_next if A equals KB_MENU_LAST.
        pshs y ; Save Y on the system stack.
        lsla ; Shift A left and put the outgoing bit in carry.
        leay key_value_destinations,pcr ; Point Y at key_value_destinations using a PC-relative address.
        ldx a,y ; Load X from Y indexed by A.
        lda #36 ; Use 36 in A.
        ldb #14 ; Use 14 in B.
; Erase the entire fourteen-cell value span before right-aligning the new key name and optional parentheses.
kp_clear
        lbsr key_char ; Translate an authored key glyph into the resident mask renderer's glyph code.
        decb ; Decrement B and update N and Z.
        bne kp_clear ; Branch to kp_clear when B is nonzero.
        leax -4,x ; Advance X to X plus -4.
        ldb $D1 ; Read painted row index into B.
        ldy #KB_BIND ; Point Y at gameplay binding array.
        lda b,y ; Load A from Y indexed by B.
        lbsr key_name ; Resolve a switch ID to a length-delimited glyph run.
        tfr b,a ; Copy B into A without changing flags.
        lsla ; Shift A left and put the outgoing bit in carry.
        lsla ; Shift A left and put the outgoing bit in carry.
        nega ; Negate A to obtain the signed leftward offset.
        leax a,x ; Advance X to X indexed by A.
        lbsr key_waiting ; Test whether this row should paint capture parentheses.
        bne kp_name ; Branch to kp_name on nonzero.
        leax -4,x ; Advance X to X plus -4.
        lda #43 ; Use 43 in A.
        lbsr key_char ; Translate an authored key glyph into the resident mask renderer's glyph code.
kp_name
        lbsr key_text ; Draw a positive-length authored key label or value.
        lbsr key_waiting ; Test whether this row should paint capture parentheses.
        bne kp_value_done ; Branch to kp_value_done on nonzero.
        lda #44 ; Use 44 in A.
        lbsr key_char ; Translate an authored key glyph into the resident mask renderer's glyph code.
kp_value_done
        puls y ; Restore Y from the system stack.
kp_next
        inc $D1 ; Increment painted row index and update N and Z.
        lda $D1 ; Read painted row index into A.
        cmpa #KB_MENU_LAST+1 ; Compare A with KB_MENU_LAST+1 to set branch flags.
        lblo kp_label ; Branch to kp_label if A is below KB_MENU_LAST+1.
        ldb $90 ; Read BACK owner ID into B.
        leax key_painted_select,pcr ; Point X at key_painted_select using a PC-relative address.
        lda $E0 ; Read menu selection into A.
        sta b,x ; Store A in X indexed by B.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: key_waiting
; Type: Subroutine
; Category: Presentation
; Summary: Test whether this row should paint capture parentheses.
; Deep dive: screen-flow-and-intermissions
; Arguments: None
; Returns: Z set for the active selected capture row, clear otherwise.
; Clobbers: A and CC
; Reads: Current row, selected row, and capture mode.
; Writes: None
; Side effects: None
; Invariants: The release-consumption state does not display parentheses.
; Other entry points: None
; === End ===
key_waiting
        lda $D1 ; Read painted row index into A.
        cmpa $E0 ; Compare A with memory at menu selection to set branch flags.
        bne kw_done ; Branch to kw_done if A differs from memory at menu selection.
        lda KB_STATE ; Read capture state into A.
        beq kw_no ; Branch to kw_no on zero.
        cmpa #3 ; Compare A with 3 to set branch flags.
        bne kw_yes ; Branch to kw_yes if A differs from 3.
kw_no
        lda #1 ; Use 1 in A.
        rts ; Return with the result set on the preceding line.
kw_yes
        clra ; Clear A and set Z.
kw_done
        rts ; Return with the result set on the preceding line.

; === Subroutine ===
; Name: key_name
; Type: Subroutine
; Category: Presentation
; Summary: Resolve a switch ID to a length-delimited glyph run.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=physical switch ID.
; Returns: Y=glyph run and B=length.
; Clobbers: A, B, Y, CC
; Reads: Switch-to-glyph code map and named-key records.
; Writes: key_single when returning a one-glyph name.
; Side effects: None
; Invariants: Codes below 36 are literal glyphs. Higher codes index named records.
; Other entry points: None
; === End ===
key_name
        leay key_name_codes,pcr ; Point Y at key_name_codes using a PC-relative address.
        lda a,y ; Load A from Y indexed by A.
        cmpa #36 ; Compare A with 36 to set branch flags.
        bhs kn_named ; Branch to kn_named if A is at least 36.
        sta key_single ; Store A in key single.
        leay key_single,pcr ; Point Y at key_single using a PC-relative address.
        ldb #1 ; Use 1 in B.
        rts ; Return to the address on the system stack.
; Codes 36 and higher index the word table of named-key strings. The first byte at the resolved address gives the glyph count.
kn_named
        suba #36 ; Subtract 36 from A.
        lsla ; Shift A left and put the outgoing bit in carry.
        leay key_names,pcr ; Point Y at key_names using a PC-relative address.
        ldy a,y ; Load Y from Y indexed by A.
        ldb ,y+ ; Load B from Y with postincrement by 1.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: key_text
; Type: Subroutine
; Category: Presentation
; Summary: Draw a positive-length authored key label or value.
; Deep dive: screen-flow-and-intermissions
; Arguments: Y=glyph bytes, B=count, X=destination, $29=colour.
; Returns: B=0. X and Y advance over the output and input respectively.
; Clobbers: A, B, X, Y, CC
; Reads: Length-delimited glyph run and shared glyph masks.
; Writes: Prepared BACK pixels.
; Side effects: Calls key_char for each glyph.
; Invariants: Every glyph advances the destination by four bytes.
; Other entry points: None
; === End ===
key_text
        lda ,y+ ; Read the next glyph or descriptor byte and advance Y.
        lbsr key_char ; Translate an authored key glyph into the resident mask renderer's glyph code.
        decb ; Decrement B and update N and Z.
        bne key_text ; Branch to key_text when B is nonzero.
        rts ; Return to the address on the system stack.

; === Subroutine ===
; Name: key_char
; Type: Subroutine
; Category: Presentation
; Summary: Translate an authored key glyph into the resident mask renderer's glyph code.
; Deep dive: screen-flow-and-intermissions
; Arguments: A=source glyph, X=destination, $29=colour.
; Returns: X advances by four bytes. A, B, Y and U are preserved.
; Clobbers: X and CC
; Reads: Source glyph map and resident mask data.
; Writes: Prepared BACK pixels for one glyph.
; Side effects: Calls the resident shared mask renderer through its fixed entry.
; Invariants: PAR5 remains mapped to the keybinding module.
; Other entry points: None
; === End ===
key_char
        pshs a,b,x,y,u ; Save A, B, X, Y, U on the system stack.
        leay stage_source_glyphs,pcr ; Point Y at stage_source_glyphs using a PC-relative address.
        lda a,y ; Load A from Y indexed by A.
        jsr PRES_MAIN_SHARED_MASK ; Paint the translated glyph mask through the resident renderer.
        puls a,b,x,y,u ; Restore A, B, X, Y, U from the system stack.
        leax 4,x ; Advance one four-byte-wide text cell.
        rts ; Return to the address on the system stack.
        include "ladybug_stage_glyphs.inc"
        include "ladybug_keybinding_records.inc"

; === Workspace ===
; Name: key_painted_select
; Type: Workspace
; Category: Keyboard state
; Summary: Three owner-local last-painted selection bytes.
; Deep dive: screen-flow-and-intermissions
; Reads: key_paint.
; Writes: key_init and key_paint.
; Side effects: None
; Invariants: $FF forces a full redraw. Each owner updates only its own cache entry.
; === End ===
key_painted_select
        fcb $FF,$FF,$FF

; === Workspace ===
; Name: key_single
; Type: Workspace
; Category: Keyboard state
; Summary: One-glyph return buffer for direct switch names.
; Deep dive: screen-flow-and-intermissions
; Reads: key_text via key_name.
; Writes: key_name.
; Side effects: None
; Invariants: Valid until the next one-glyph name lookup.
; === End ===
key_single
        fcb 0
key_runtime_end
