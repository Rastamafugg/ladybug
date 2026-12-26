FIXTURE_CONST equ $01
        ifeq FIXTURE_MODE
; === Subroutine ===
; Name: choose
; Type: Subroutine
; Category: fixture
; Summary: Return through the zero-mode arm.
; Deep dive: None
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; Other entry points: None
; === End ===
choose
        rts ; Zero mode.
        else
; === Subroutine ===
; Name: choose
; Type: Subroutine
; Category: fixture
; Summary: Return through the nonzero-mode arm.
; Deep dive: None
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; Other entry points: None
; === End ===
choose
        rts ; Nonzero mode.
        endc
CHOOSE equ $03 ; Same spelling as the routine, with different case.
