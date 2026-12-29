; Page-$24 tail follows the full intermission allocation ($B920+$03AA).

; These definitions establish the page-$24 Options tail vectors and the
; separate page and entry address used by the disk-only Sound painter.

; === Variable ===
; Name: OPTIONS_RUNTIME_ADDRESS
; Type: Variable
; Category: fixed-options-interface
; Summary: Base of the Options tail in the page-$24 PAR5 window.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Options assembly and loader.
; Writes: None
; Side effects: None
; Invariants: The tail starts at $BCD0 after the reserved intermission allocation.
; === End ===
OPTIONS_RUNTIME_ADDRESS equ $BCD0

; === Variable ===
; Name: OPTIONS_RUNTIME_LIMIT
; Type: Variable
; Category: fixed-options-interface
; Summary: Exclusive upper bound of the Options tail.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Capacity and layout checks.
; Writes: None
; Side effects: None
; Invariants: The capacity boundary is $BF80.
; === End ===
OPTIONS_RUNTIME_LIMIT   equ $BF80

; === Variable ===
; Name: OPTIONS_PAINT_EXEC
; Type: Variable
; Category: fixed-options-interface
; Summary: Fixed first jump vector of the Options image.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: High Score helper.
; Writes: None
; Side effects: None
; Invariants: Same address as OPTIONS_RUNTIME_ADDRESS.
; === End ===
OPTIONS_PAINT_EXEC      equ OPTIONS_RUNTIME_ADDRESS

; === Variable ===
; Name: OPTIONS_CYCLE_EXEC
; Type: Variable
; Category: fixed-options-interface
; Summary: Fixed second jump vector of the Options image.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: High Score helper.
; Writes: None
; Side effects: None
; Invariants: Three bytes after OPTIONS_PAINT_EXEC.
; === End ===
OPTIONS_CYCLE_EXEC      equ OPTIONS_RUNTIME_ADDRESS+3

; === Variable ===
; Name: SOUND_FIRST
; Type: Variable
; Category: fixed-options-interface
; Summary: First semantic Sound row ID.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound navigation and painters.
; Writes: None
; Side effects: None
; Invariants: IDs start at 8 regardless of provider visibility.
; === End ===
SOUND_FIRST             equ 8

; === Variable ===
; Name: SOUND_LAST
; Type: Variable
; Category: fixed-options-interface
; Summary: Last semantic Sound row ID, reserved for BACK.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Sound navigation and painters.
; Writes: None
; Side effects: None
; Invariants: IDs 8 through 12 form the complete row set.
; === End ===
SOUND_LAST              equ 12

; === Variable ===
; Name: SOUND_PANEL_PAGE
; Type: Variable
; Category: fixed-options-interface
; Summary: Physical page used by the separate Sound panel painter.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Options Sound panel mapper.
; Writes: None
; Side effects: None
; Invariants: The caller temporarily maps page $1F through PAR4.
; === End ===
SOUND_PANEL_PAGE        equ $1F

; === Variable ===
; Name: SOUND_PANEL_PAINT
; Type: Variable
; Category: fixed-options-interface
; Summary: Sound panel executable entry address through PAR4.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Options tail and Sound panel assembly.
; Writes: None
; Side effects: None
; Invariants: $8000 is the first address of the PAR4 window.
; === End ===
SOUND_PANEL_PAINT       equ $8000
