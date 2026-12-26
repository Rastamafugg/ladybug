FIXTURE_MODE equ 0
worker equ 8192
        org $1000
        include "shared.inc"

; === Subroutine ===
; Name: entry
; Type: Subroutine
; Category: fixture
; Summary: Enter fixture module A.
;   Call the worker through its fixed address.
; Deep dive: fixture-flow
; Arguments: None
; Returns: None
; Clobbers: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; Other entry points:
;   resume - Re-enter after the external worker call.
; === End ===
; Call the external worker, then return through the secondary entry.
entry
        jsr worker         ; Exercise cross-module navigation.
resume
        rts                ; Return without changing result registers.

; === Table ===
; Name: data_record
; Type: Table
; Category: fixture
; Summary: Two-byte fixture record.
; Deep dive: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; === End ===
data_record fcb $AA,$BB     ; Store the fixed pair.
; === Workspace ===
; Name: scratch
; Type: Workspace
; Category: fixture
; Summary: Single-byte scratch allocation.
; Deep dive: None
; Reads: None
; Writes: None
; Side effects: None
; Invariants: Fixture control flow remains local.
; === End ===
scratch rmb 1
