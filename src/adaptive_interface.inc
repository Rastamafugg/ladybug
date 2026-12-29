; Isolated adaptive ABI. All low-RAM entries exist only in active play/demo.

; === Variable ===
; Name: AD_WORK_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_work.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_WORK_EXEC equ $038F

; === Variable ===
; Name: AD_TICK_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_tick_binding.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_TICK_EXEC equ $0392

; === Variable ===
; Name: AD_GLOBAL_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_global_binding.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_GLOBAL_EXEC equ $0395

; === Variable ===
; Name: AD_KEY_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_key_binding.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_KEY_EXEC equ $0398

; === Variable ===
; Name: AD_AUDIO_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_audio_binding.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_AUDIO_EXEC equ $039B

; === Variable ===
; Name: AD_RENDER_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_render.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_RENDER_EXEC equ $039E

; === Variable ===
; Name: AD_STAGE_CLEAR_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for check_stage_clear.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_STAGE_CLEAR_EXEC equ $03A1

; === Variable ===
; Name: AD_SPECIAL_SCORE_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for add_special_score.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_SPECIAL_SCORE_EXEC equ $03A4

; === Variable ===
; Name: AD_EXTRA_COMPLETE_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for extra_complete.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_EXTRA_COMPLETE_EXEC equ $03A7

; === Variable ===
; Name: AD_RESET_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_reset.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_RESET_EXEC equ $09FD

; === Variable ===
; Name: AD_CLOCK_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_clock.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_CLOCK_EXEC equ $0A00

; === Variable ===
; Name: AD_APPEND_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_append.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_APPEND_EXEC equ $0A03

; === Variable ===
; Name: AD_COMPLETE_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_complete.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; entry contracts apply; low-RAM vectors exist only in active play/demo.
; === End ===
AD_COMPLETE_EXEC equ $0A06

; === Variable ===
; Name: AD_BATCH_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_batch.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; banked entry requires physical page $34 in PAR5.
; === End ===
AD_BATCH_EXEC equ $BD47

; === Variable ===
; Name: AD_REDUCE_EXEC
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed executable entry address for adaptive_reduce.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: None; assembler address constant.
; Writes: None; declares an address without allocating storage.
; Side effects: None; equ emits no bytes.
; Invariants: Address constant only; banked entry requires physical page $34 in PAR5.
; === End ===
AD_REDUCE_EXEC equ $BD4D

; === Variable ===
; Name: AD_LAST_TIME
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_LAST. Word holding the last sampled raw frame clock.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Elapsed-debt calculation.
; Writes: Reset, batch and static-time rebase.
; Side effects: None; equ emits no bytes.
; Invariants: Unsigned sixteen-bit wrapping timestamp.
; === End ===
AD_LAST_TIME equ $BD24

; === Variable ===
; Name: AD_SIM_TIME
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_SIM. Word logical simulation clock advanced once per admitted tick.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Tick binding parity.
; Writes: adaptive_reset and adaptive_batch.
; Side effects: None; equ emits no bytes.
; Invariants: Independent of IRQ FRAMES; LAST_FRAME takes its low byte.
; === End ===
AD_SIM_TIME equ $BD26

; === Variable ===
; Name: AD_AUDIO_TIME
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_AUDIO. Word timestamp for elapsed audio service.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Adaptive audio service.
; Writes: Reset and adaptive audio service.
; Side effects: None; equ emits no bytes.
; Invariants: Shares STATE+6 with exported AD_AUDIO_TIME.
; === End ===
AD_AUDIO_TIME equ $BD2A

; === Variable ===
; Name: AD_BEGIN_TIME
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_BEGIN. Word raw-clock timestamp at the beginning of measured foreground work.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: adaptive_complete.
; Writes: adaptive_batch or static-time rebase.
; Side effects: None; equ emits no bytes.
; Invariants: Includes input/audio work in the completion interval.
; === End ===
AD_BEGIN_TIME equ $BD2C

; === Variable ===
; Name: AD_BARRIER_FLAG
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_BARRIER. Byte requiring the latest transient image to publish before more simulation.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: adaptive_batch.
; Writes: Tick callback result and phase/static transition handling.
; Side effects: None; equ emits no bytes.
; Invariants: Nonzero blocks catch-up until the recorded commit sequence changes.
; === End ===
AD_BARRIER_FLAG equ $BD37

; === Variable ===
; Name: AD_MODE_BYTE
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_MODE. Byte presentation mode sampled when a batch begins.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: Phase-transition comparison.
; Writes: adaptive_batch.
; Side effects: None; equ emits no bytes.
; Invariants: Changing PRES_MODE forces a publication barrier.
; === End ===
AD_MODE_BYTE equ $BD40

; === Variable ===
; Name: AD_BARRIER_COMMIT
; Type: Variable
; Category: fixed-interfaces
; Summary: Fixed active interface alias of AD_COMMIT. Word framebuffer commit sequence captured for a transient barrier.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: adaptive_batch.
; Writes: Batch admission and active work.
; Side effects: None; equ emits no bytes.
; Invariants: Barrier retires only after publication changes FB_COMMIT_SEQ.
; === End ===
AD_BARRIER_COMMIT equ $BD32
