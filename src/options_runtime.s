; DOC-002 source-contract mirror contract menu_sound_visible profile=presentation: Test the supplied Sound row bit against the current provider mask while preserving B and X.
; DOC-002 source-contract mirror contract options_paint profile=presentation: Paint Options rows and values or paint the disk-only Sound sub-menu on the prepared BACK surface.
; DOC-002 source-contract mirror contract options_cycle profile=presentation: Dispatch repeated Sound sub-menu input, update provider settings and return to Options on BACK.
; DOC-002 source-contract mirror contract menu_paint_sound profile=presentation: Paint the disk-only SOUND label at row 18 with the current Options selection colour.
; DOC-002 source-contract mirror contract menu_sound_switch profile=presentation: Reject cartridge, invalid and undetected IDs before copying the bank-switch helper onto the unbanked stack and invoking it.
; DOC-002 source-contract mirror contract menu_sound_gate profile=presentation: Execute only from a temporary stack copy: mute the outgoing backend, update mode/page/SCS, initialize the incoming backend and restore PAR5 to page 24.
; DOC-002 source-contract mirror profile presentation Inputs: Presentation state, interval timer, input edges, current map, and the selected auxiliary profile
; DOC-002 source-contract mirror profile presentation Outputs: Updated presentation state and the dispatcher retain/release status when applicable
; DOC-002 source-contract mirror profile presentation Clobbers: A, B, D, X, Y, U, and condition codes unless a narrower source-local header is present
; DOC-002 source-contract mirror profile presentation Reads: Presentation direct-page state, cold payloads, authored map streams, and input state
; DOC-002 source-contract mirror profile presentation Writes: Presentation state, mapped BACK pixels, and presentation-owned persistent metadata
; DOC-002 source-contract mirror profile presentation Side effects: May retain the foreground interval or produce a complete presentation surface
; DOC-002 source-contract mirror profile presentation Invariants: Gameplay simulation begins only after release; hidden hydration may prepare initial-stage state and hold it unchanged until release; FRONT publication remains IRQ-owned

; This wrapper selects the Options tail arm of shared_text_stage.inc.
; The emitted page-$24 tail starts with fixed paint and cycle jump vectors.

OPTIONS_PHASE_HELPER equ 1
PRESENTATION_NAME_ENTRY_DATA equ 0
        include "ladybug_text_colours.inc"
        include "shared_text_stage.inc"
        end
