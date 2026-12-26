FIXTURE_MODE equ 1
        org $2000
; === Subroutine ===
; Name: worker
; Type: Subroutine
; Category: fixture
; Summary: Execute the copied fixture worker.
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
worker  rts
        include "shared.inc"
; === Variable ===
; Name: worker_flag
; Type: Variable
; Category: fixture
; Summary: Represent a fixture state value.
; Deep dive: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; === End ===
worker_flag equ $02
