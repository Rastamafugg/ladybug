; DOC-002 source-contract mirror contract audio_init_entry profile=audio: Reset the mapped backend queues and slots, initialize hardware, and exit through the unbanked return gateway to PAR5 page 34.
; DOC-002 source-contract mirror contract audio_adaptive_api profile=audio: Separate elapsed-note service, semantic admission, audible publication and explicit phase rebase.
; DOC-002 source-contract mirror contract aas_prime profile=audio: Decode only newly admitted zero-wait voices; never age an existing dwell.
; DOC-002 source-contract mirror contract aas_dirty profile=audio: Detect semantic-state or queue changes before admitting audio; no note ages here.
; DOC-002 source-contract mirror contract aas_clock profile=audio: Read an atomic raw VBlank snapshot without changing caller IRQ state.
        ifndef ADAPTIVE_RENDERING
ADAPTIVE_RENDERING equ 0
        endc
; DOC-002 source-contract mirror contract audio_admit profile=audio: Audio admit.
; DOC-002 source-contract mirror contract audio_advance_all profile=audio: Audio advance all.
; DOC-002 source-contract mirror contract audio_advance_slot profile=audio: Audio advance slot.
; DOC-002 source-contract mirror contract audio_drain_busy profile=audio: Audio drain busy.
; DOC-002 source-contract mirror contract audio_enqueue_impl profile=audio: Audio enqueue impl.
; DOC-002 source-contract mirror contract audio_mix profile=audio: Audio mix.
; DOC-002 source-contract mirror contract audio_mix_clear profile=audio: Audio mix clear.
; DOC-002 source-contract mirror contract audio_mix_slot profile=audio: Audio mix slot.
; DOC-002 source-contract mirror contract audio_mix_write profile=audio: Publish the mixed output through the selected driver and refresh the semantic music-busy byte.
; DOC-002 source-contract mirror contract audio_hw_init profile=audio: Initialize the selected driver and establish muted output while its audio page is mapped.
; DOC-002 source-contract mirror contract audio_hw_mute profile=audio: Silence the selected output without changing cue queues or slot lifetimes.
; DOC-002 source-contract mirror contract audio_driver_init profile=audio: Implement the selected backend's hardware initializer behind the shared vector.
; DOC-002 source-contract mirror contract audio_driver_mute profile=audio: Implement the selected backend's hardware mute behind the shared vector.
; DOC-002 source-contract mirror contract audio_install_page profile=audio: Select AUDIO_ACTIVE_PAGE, copy its engine to low RAM, and tail-enter initialization.
; DOC-002 source-contract mirror contract audio_hw_publish profile=audio: Send the current mix to the selected sound device or publish an unbanked sample snapshot.
; DOC-002 source-contract mirror contract audio_publish_status profile=audio: Refresh the unbanked music-busy byte from current slot and queue state after output publication.
; DOC-002 source-contract mirror contract audio_music_busy profile=audio: Audio music busy.
; DOC-002 source-contract mirror contract audio_music_dispatch profile=audio: Audio music dispatch.
; DOC-002 source-contract mirror contract audio_poll_enqueue profile=audio: Audio poll enqueue.
; DOC-002 source-contract mirror contract audio_poll_gameplay profile=audio: Admit live gameplay cues on state edges; Cue 5 runs to natural completion across enemy release.
; DOC-002 source-contract mirror contract audio_poll_name profile=audio: Audio poll name.
; DOC-002 source-contract mirror contract audio_priority_for_id profile=audio: Audio priority for id.
; DOC-002 source-contract mirror contract audio_process_queue profile=audio: Audio process queue.
; DOC-002 source-contract mirror contract audio_select_gmc profile=audio: Audio select gmc.
; DOC-002 source-contract mirror contract audio_slot_base profile=audio: Audio slot base.
; DOC-002 source-contract mirror contract audio_tick profile=audio: Audio tick.
; DOC-002 source-contract mirror contract audio_transition_guard profile=audio: Audio transition guard.
; DOC-002 source-contract mirror contract audio_write profile=audio: Audio write.
; DOC-002 source-contract mirror profile audio Inputs: Cue IDs, slot state and foreground phase; detailed register arguments remain at the source call site
; DOC-002 source-contract mirror profile audio Outputs: Updated audio queue, voice selection, status or PSG output as named by the routine
; DOC-002 source-contract mirror profile audio Clobbers: A, B, D, X, Y, U and condition codes unless source saves a narrower set
; DOC-002 source-contract mirror profile audio Reads: Audio direct-page bytes, active-page cue streams and slots, and polled gameplay/name state
; DOC-002 source-contract mirror profile audio Writes: Audio-owned queue, scratch, slots, mix shadows and sound/interface registers as required by the operation
; DOC-002 source-contract mirror profile audio Side effects: May select sound output and program the chosen driver; foreground callers own the bank-restoring gateway
; DOC-002 source-contract mirror profile audio Invariants: Audio-owned scratch is not game scratch; non-audio caller returns through the guarded bank-restoring gateway
; Foreground audio sequencer with a build-selected driver.
; The assembled image is copied to physical page $3D.  The first bounded
; engine section is copied to low RAM $0300 after presentation handoff.
; Command data remains at its absolute page-$3D address.
        pragma  nodollarlocal,6809
        setdp   $00

        include "audio_layout.inc"
        include "audio_backend.inc"

PAR5        equ $FFA5
GIME_INIT0  equ $FF90
SND_DATA    equ $FF41
PIA1_CRA    equ $FF01
PIA1_CRB    equ $FF03
PIA2_CRB    equ $FF23
AUDIO_RAM   equ $0300
        ifeq AUDIO_DRIVER
AUDIO_SAMPLED equ 0
        else
        iflt AUDIO_DRIVER-4
AUDIO_SAMPLED equ 1
        else
AUDIO_SAMPLED equ 0
        endc
        endc

AUDIO_Q_HEAD       equ $00EC
AUDIO_Q_TAIL       equ $00ED
AUDIO_Q_COUNT      equ $00EE
AUDIO_Q_OVERFLOW   equ $00EF
AUDIO_INSTALLED    equ $00F0
AUDIO_Q_DATA       equ $00F1
AUDIO_SAVED_ID     equ $00F9
AUDIO_SAVED_PARAM  equ $00FA
; @audit {"id":"audio-work","kind":"scratch","symbol":"AUDIO_WORK_SLOT","width":1,"mapping":"unbanked-direct-page","phases":["foreground"],"owner":"audio foreground service","lifetime":"Selected slot index during audio service; not game scratch.","initialization":"audio service selects the working slot","clobbers":"Caller must not retain contents across the named owner operation."}
AUDIO_WORK_SLOT    equ $00FB
AUDIO_WORK_VOICE   equ $00FC
AUDIO_MIX_COUNT    equ $00FD
AUDIO_BEST_SLOT    equ $00FE
AUDIO_BEST_PRI     equ $00FF
; @audit {"id":"audio-mode-pending","kind":"scratch","symbol":"AUDIO_LAST_MODE","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed only after boot_streams_retired; boot descriptors share these addresses in the boot phase.","initialization":"audio_init_impl","clobbers":"Audio owns this storage after initialization; no boot descriptor consumers remain."}
; @audit {"id":"audio-bank-guard","kind":"scratch","symbol":"AUDIO_GUARD_RAM","width":21,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed after boot_streams_retired; shares addresses with boot descriptors only in separate phases.","initialization":"audio_guard_copy","clobbers":"Retained bank-restoring guard; no descriptor consumer after initialization."}
; @audit {"id":"audio-music-published-busy","kind":"scratch","symbol":"AUDIO_MUSIC_PUBLISHED_BUSY","width":1,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Retained post-PSG status after boot retirement; entry state consumes the latest published snapshot.","initialization":"audio_init_impl after queue and slot reset, before AUDIO_INSTALLED","clobbers":"Audio rewrites after each PSG publication; readers consume only the last completed publication."}
AUDIO_MUSIC_PUBLISHED_BUSY equ $02D4
AUDIO_LAST_MODE equ $02DC
; @audit {"id":"audio-service-gateway","kind":"scratch","symbol":"AUDIO_SERVICE_GATEWAY","width":19,"mapping":"unbanked-low-ram","phases":["foreground"],"owner":"audio runtime","lifetime":"Installed only after boot_streams_retired; boot descriptors share these addresses in the boot phase.","initialization":"audio_init_impl","clobbers":"Audio owns this storage after initialization; no boot descriptor consumers remain."}
PRES_MODE equ $00A5
MODE_LEVEL equ 6
MODE_DEMO equ 4

; Slot layout: id, priority, policy, wait, stream pointer, three periods,
; three attenuations, noise control, noise attenuation, padding.
AUDIO_SLOT_BYTES equ 28

        org     $A000

audio_engine_start
        lbra    audio_service_impl
audio_init_entry
        lbra    audio_init_impl
audio_enqueue_entry
        lbra    audio_enqueue_impl

audio_service_impl
        tst     AUDIO_INSTALLED
        beq     audio_service_done
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR5
        jsr     audio_tick
        bra     audio_service_done
audio_tick
        ; AUDIO_LAST_MODE retains the previous life-entry state, not screen mode.
        lda     <$A0
        ldb     AUDIO_LAST_MODE
        sta     AUDIO_LAST_MODE
        cmpb    #2              ; only the marker-departure edge admits music
        beq     audio_mode_ready
        cmpa    #2
        bne     audio_mode_ready
        tst     PRES_MODE
        bne     audio_mode_ready
audio_mode_level_start
        lda     #6
        clrb
        lbsr    audio_enqueue_impl
audio_mode_ready
        tst     PRES_MODE
        bne     audio_presentation_owner
        jsr     audio_poll_gameplay
        bra     audio_poll_done
audio_presentation_owner
        clr     audio_poll_valid
        jsr     audio_poll_name

audio_poll_done
        lbsr    audio_process_queue
        jsr     audio_music_dispatch
        lbsr    audio_advance_all
        jsr     audio_mix_write
        rts
audio_service_done
        lda     #$34
        jmp     AUDIO_SERVICE_RETURN

audio_init_impl
        clr     AUDIO_INSTALLED
        clr     audio_music_count
        clr     audio_name_valid
        clr     audio_stop_pending
        lda     #$FF
        sta     AUDIO_LAST_MODE
        ldx     #audio_service_gateway_bytes
        ldy     #AUDIO_SERVICE_GATEWAY
        ldb     #audio_service_gateway_end-audio_service_gateway_bytes
audio_gateway_copy
        lda     ,x+
        sta     ,y+
        decb
        bne     audio_gateway_copy
        ldx     #audio_guard_bytes
        ldy     #AUDIO_GUARD_RAM
        ldb     #audio_guard_end-audio_guard_bytes
audio_guard_copy
        lda     ,x+
        sta     ,y+
        decb
        bne     audio_guard_copy
        clr     AUDIO_Q_HEAD
        clr     AUDIO_Q_TAIL
        clr     AUDIO_Q_COUNT
        clr     AUDIO_Q_OVERFLOW
        clr     audio_poll_valid
        clr     AUDIO_WORK_SLOT
audio_init_slot_loop
        lbsr    audio_slot_base
        lda     #$FF
        sta     ,x
        clr     1,x
        clr     2,x
        clr     3,x
        lda     #1
        sta     6,x
        clr     7,x
        sta     8,x
        clr     9,x
        sta     10,x
        clr     11,x
        lda     #15
        sta     12,x
        sta     13,x
        sta     14,x
        clr     15,x
        sta     16,x
        inc     AUDIO_WORK_SLOT
        lda     AUDIO_WORK_SLOT
        cmpa    #4
        blo     audio_init_slot_loop
        jsr     audio_hw_init
        jsr     audio_publish_status
        lda     #1
        sta     AUDIO_INSTALLED
        ; Also callable through the banked $A003 entry: leave PAR5 only from
        ; the unbanked gateway installed above, never under this instruction.
        lda     #$34
        jmp     AUDIO_SERVICE_RETURN
        nop                     ; retain the shared engine/installer/vector ABI

audio_enqueue_impl
        jmp     audio_enqueue_route
audio_effect_enqueue
        cmpa    #18
        bhs     audio_enqueue_drop
audio_enqueue_store
        sta     AUDIO_SAVED_ID
        stb     AUDIO_SAVED_PARAM
        ldb     AUDIO_Q_COUNT
        cmpb    #4
        lbhs    audio_effect_full
        ldb     AUDIO_Q_TAIL
        ldx     #AUDIO_Q_DATA
        lda     AUDIO_SAVED_ID
        sta     b,x
        incb
        lda     AUDIO_SAVED_PARAM
        sta     b,x
        lda     AUDIO_Q_TAIL
        adda    #2
        anda    #7
        sta     AUDIO_Q_TAIL
        inc     AUDIO_Q_COUNT
        rts
audio_enqueue_drop
        lda     AUDIO_Q_OVERFLOW
        cmpa    #$FF
        beq     audio_enqueue_done
        inca
        sta     AUDIO_Q_OVERFLOW
audio_enqueue_done
        rts

audio_process_queue
audio_process_next
        tst     AUDIO_Q_COUNT
        beq     audio_process_done
        ldb     AUDIO_Q_HEAD
        ldx     #AUDIO_Q_DATA
        lda     b,x
        sta     AUDIO_SAVED_ID
        incb
        lda     b,x
        sta     AUDIO_SAVED_PARAM
        lda     AUDIO_Q_HEAD
        adda    #2
        anda    #7
        sta     AUDIO_Q_HEAD
        dec     AUDIO_Q_COUNT
        bsr     audio_admit       ; recover source bytes without moving entries
        bra     audio_process_next
audio_process_done
        rts

audio_admit
        lda     AUDIO_SAVED_ID
        ldb     #8
        mul
        ldx     #gmc_cue_descriptors
        leax    d,x
        tfr     x,u
        lda     ,x
        sta     audio_scratch
        lda     2,x
        anda    #$80
        beq     audio_admit_effect
        clr     AUDIO_WORK_SLOT
        bra     audio_admit_start
audio_admit_effect
        lda     #1
        sta     AUDIO_WORK_SLOT
audio_find_free
        lbsr    audio_slot_base
        lda     ,x
        cmpa    #$FF
        beq     audio_admit_start
        inc     AUDIO_WORK_SLOT
        lda     AUDIO_WORK_SLOT
        cmpa    #4
        blo     audio_find_free
        lda     #1
        sta     AUDIO_WORK_SLOT
        lda     #$FF
        sta     AUDIO_BEST_PRI
        lda     #$FF
        sta     AUDIO_BEST_SLOT
audio_find_low
        bsr     audio_slot_base
        lda     ,x
        cmpa    #$FF
        beq     audio_admit_start
        lda     1,x
        cmpa    AUDIO_BEST_PRI
        bhs     audio_find_low_next
        sta     AUDIO_BEST_PRI
        lda     AUDIO_WORK_SLOT
        sta     AUDIO_BEST_SLOT
audio_find_low_next
        inc     AUDIO_WORK_SLOT
        lda     AUDIO_WORK_SLOT
        cmpa    #4
        blo     audio_find_low
        lda     audio_scratch
        lsra
        lsra
        lsra
        lsra
        lsra
        cmpa    AUDIO_BEST_PRI
        bls     audio_admit_drop
        lda     AUDIO_BEST_SLOT
        sta     AUDIO_WORK_SLOT
        bra     audio_admit_start
audio_admit_start
        lda     audio_scratch
        lsra
        lsra
        lsra
        lsra
        lsra
        sta     AUDIO_BEST_PRI
        bsr     audio_slot_base
        tfr     x,y
        sta     1,y
        lda     ,u
        sta     2,y
        lda     AUDIO_SAVED_ID
        sta     ,y
        clr     3,y
        ldd     4,u
        std     4,y
        lda     #1
        sta     6,y
        clr     7,y
        sta     8,y
        clr     9,y
        sta     10,y
        clr     11,y
        lda     #15
        sta     12,y
        sta     13,y
        sta     14,y
        clr     15,y
        sta     16,y
audio_admit_done
        rts
audio_admit_drop
        lda     AUDIO_Q_OVERFLOW
        cmpa    #$FF
        beq     audio_admit_done
        inca
        sta     AUDIO_Q_OVERFLOW
        rts

audio_slot_base
        ldb     AUDIO_WORK_SLOT
        aslb
        ldx     #audio_slot_base_table
        ldx     b,x
        rts

audio_advance_all
        clr     AUDIO_WORK_SLOT
audio_advance_next
        bsr     audio_slot_base
        lda     ,x
        cmpa    #$FF
        beq     audio_advance_skip
audio_advance_wait
        lda     3,x
        beq     audio_advance_stream
        dec     3,x
        bne     audio_advance_skip
audio_advance_stream
        bsr     audio_advance_slot
audio_advance_skip
        inc     AUDIO_WORK_SLOT
        lda     AUDIO_WORK_SLOT
        cmpa    #4
        blo     audio_advance_next
        rts

audio_advance_slot
        tfr     x,y
        ldx     4,y
audio_command
        lda     ,x+
        lbeq    audio_command_end
        cmpa    #2
        beq     audio_command_wait
        cmpa    #$10
        blo     audio_command_other
        cmpa    #$13
        bhs     audio_command_other
        suba    #$10
        sta     AUDIO_WORK_VOICE
        lsla
        leau    6,y
        leau    a,u
        ldd     ,x++
        std     ,u
        leau    12,y
        lda     AUDIO_WORK_VOICE
        leau    a,u
        lda     ,x+
        sta     ,u
        bra     audio_command
audio_command_other
        cmpa    #$1C
        beq     audio_command_noise
        cmpa    #$1D
        beq     audio_command_noise_volume
        cmpa    #$1E
        beq     audio_command_mute
        bra     audio_command_end
audio_command_noise
        lda     ,x+
        sta     15,y
        lda     ,x+
        sta     16,y
        bra     audio_command
audio_command_noise_volume
        lda     ,x+
        sta     16,y
        bra     audio_command
audio_command_mute
        lda     ,x+
        sta     audio_scratch
        bita    #1
        beq     audio_mute_tone1
        lda     #15
        sta     12,y
audio_mute_tone1
        lda     audio_scratch
        bita    #2
        beq     audio_mute_tone2
        lda     #15
        sta     13,y
audio_mute_tone2
        lda     audio_scratch
        bita    #4
        beq     audio_mute_tone3
        lda     #15
        sta     14,y
audio_mute_tone3
        lda     audio_scratch
        bita    #8
        beq     audio_command
        lda     #15
        sta     16,y
        bra     audio_command
audio_command_wait
        lda     ,x+
        bne     audio_wait_valid
        lda     #1
audio_wait_valid
        sta     3,y
        stx     4,y
        rts
audio_command_end
        lda     #$FF
        sta     ,y
        rts

audio_engine_end

audio_service_gateway_bytes
        lda     PRES_MODE
        anda    #$FB
        beq     audio_service_return_done
audio_service_gameplay_bytes
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR5
        jmp     $A000
audio_service_return_bytes
        sta     PAR5
audio_service_return_done
        rts
audio_service_gateway_end

        ifne AUDIO_SERVICE_GAMEPLAY-AUDIO_SERVICE_GATEWAY-(audio_service_gameplay_bytes-audio_service_gateway_bytes)
        error "Audio gameplay gateway address disagrees with its template"
        endc
        ifne AUDIO_SERVICE_RETURN-AUDIO_SERVICE_GATEWAY-(audio_service_return_bytes-audio_service_gateway_bytes)
        error "Audio return gateway address disagrees with its template"
        endc

; The presentation handoff enters through page $3D. The ABI has the same
; installer address and continuation in every backend, including page $3D.
audio_install_page
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR5
        ldx     #$A000
        ldy     #$0300
audio_install_loop
        lda     ,x+
        sta     ,y+
        cmpx    #audio_engine_end
        blo     audio_install_loop
        ; Tail-enter the copied initializer before changing PAR5.  Its RTS
        ; consumes the presentation caller's existing return address after
        ; restoring the normal game-state mapping.
        jmp     $0303

; Common ABI follows the backend-independent low-RAM installer.
audio_hw_init
        jmp     audio_driver_init
audio_hw_mute
        jmp     audio_driver_mute

; Semantic event polling runs from mapped page $3D, outside the copied
; foreground engine. It snapshots authoritative gameplay state and enqueues
; one cue per detected transition before the queue is admitted and mixed.
AUDIO_GAME_DOTS     equ $0025
AUDIO_GAME_STAGE    equ $0026
AUDIO_GAME_BONUS    equ $0033
AUDIO_GAME_SPECIAL  equ $003C
AUDIO_GAME_EXTRA    equ $003D
AUDIO_GAME_BOX      equ $004B
AUDIO_GAME_DEATH    equ $004D
AUDIO_GAME_GATE     equ $0019
AUDIO_GAME_ACTIVE   equ $0058
AUDIO_GAME_RELEASE  equ $0059
AUDIO_GAME_VEG      equ $005A

audio_poll_gameplay
        tst     audio_poll_valid
        bne     audio_poll_scan
        lda     AUDIO_GAME_DOTS
        sta     audio_poll_dots
        lda     AUDIO_GAME_BONUS
        sta     audio_poll_bonus
        lda     AUDIO_GAME_BOX
        sta     audio_poll_box
        lda     AUDIO_GAME_GATE
        sta     audio_poll_gate
        lda     AUDIO_GAME_DEATH
        sta     audio_poll_death
        lda     AUDIO_GAME_VEG
        sta     audio_poll_veg
        lda     AUDIO_GAME_RELEASE
        sta     audio_poll_release
        lda     AUDIO_GAME_SPECIAL
        sta     audio_poll_special
        lda     AUDIO_GAME_EXTRA
        sta     audio_poll_extra
        lda     AUDIO_GAME_STAGE
        sta     audio_poll_stage
        inc     audio_poll_valid
        rts
audio_poll_scan
        lda     AUDIO_GAME_DOTS
        cmpa    audio_poll_dots
        bhs     audio_poll_dots_saved
        lda     #3
        jsr     audio_poll_enqueue
audio_poll_dots_saved
        lda     AUDIO_GAME_DOTS
        sta     audio_poll_dots

        lda     AUDIO_GAME_BONUS
        cmpa    audio_poll_bonus
        bhs     audio_poll_bonus_saved
        lda     #2
        jsr     audio_poll_enqueue
audio_poll_bonus_saved
        lda     AUDIO_GAME_BONUS
        sta     audio_poll_bonus

        lda     AUDIO_GAME_BOX
        cmpa    audio_poll_box
        beq     audio_poll_box_saved
        lda     AUDIO_GAME_DEATH
        bne     audio_poll_box_saved
        lda     #4
        jsr     audio_poll_enqueue
        ; The wrap from box 91 to 0 releases the waiting enemy.
        lda     AUDIO_GAME_BOX
        cmpa    #81
        bne     audio_poll_box_saved
        lda     AUDIO_GAME_ACTIVE
        cmpa    #4
        bhs     audio_poll_box_saved
        lda     #5
        jsr     audio_poll_enqueue
audio_poll_box_saved
        lda     AUDIO_GAME_BOX
        sta     audio_poll_box

        lda     AUDIO_GAME_GATE
        beq     audio_poll_gate_saved
        tst     audio_poll_gate
        bne     audio_poll_gate_saved
        lda     #0
        jsr     audio_poll_enqueue
audio_poll_gate_saved
        lda     AUDIO_GAME_GATE
        sta     audio_poll_gate

        lda     AUDIO_GAME_VEG
        cmpa    #2
        bne     audio_poll_veg_saved
        lda     audio_poll_veg
        cmpa    #1
        bne     audio_poll_veg_saved
        lda     #1
        jsr     audio_poll_enqueue
audio_poll_veg_saved
        lda     AUDIO_GAME_VEG
        sta     audio_poll_veg

        lda     AUDIO_GAME_RELEASE
        sta     audio_poll_release

        lda     AUDIO_GAME_SPECIAL
        bne     audio_poll_special_saved
        tst     audio_poll_special
        beq     audio_poll_special_saved
        lda     #11
        jsr     audio_poll_enqueue
audio_poll_special_saved
        lda     AUDIO_GAME_SPECIAL
        sta     audio_poll_special

        lda     AUDIO_GAME_EXTRA
        bne     audio_poll_extra_saved
        tst     audio_poll_extra
        beq     audio_poll_extra_saved
        lda     #10
        jsr     audio_poll_enqueue
audio_poll_extra_saved
        lda     AUDIO_GAME_EXTRA
        sta     audio_poll_extra

        lda     AUDIO_GAME_STAGE
        bne     audio_poll_stage_pending
        bra     audio_poll_stage_saved
audio_poll_stage_pending
        tst     audio_poll_stage
        bne     audio_poll_stage_saved
        lda     AUDIO_GAME_DOTS
        bne     audio_poll_stage_saved
        lda     AUDIO_GAME_BONUS
        bne     audio_poll_stage_saved
        lda     #9
        jsr     audio_poll_enqueue
audio_poll_stage_saved
        lda     AUDIO_GAME_STAGE
        sta     audio_poll_stage

        lda     AUDIO_GAME_DEATH
        bne     audio_poll_death_pending
        bra     audio_poll_death_saved
audio_poll_death_pending
        tst     audio_poll_death
        bne     audio_poll_death_saved
        lda     #13
        jsr     audio_poll_enqueue
audio_poll_death_saved
        lda     AUDIO_GAME_DEATH
        sta     audio_poll_death
        rts

; Publish an output snapshot and then update the semantic drain status.
audio_mix_write
        ifne AUDIO_DRIVER-4
        jsr     audio_mix
        jsr     audio_hw_publish
        else
        bra     audio_publish_status
        zmb     4               ; retain the common adaptive ABI offsets
        endc
audio_publish_status
        jsr     audio_music_busy
        sta     AUDIO_MUSIC_PUBLISHED_BUSY
        rts

audio_poll_enqueue
        clrb
        jsr     audio_enqueue_impl
        rts

audio_poll_dots
        fcb     0
audio_poll_bonus
        fcb     0
audio_poll_box
        fcb     0
audio_poll_gate
        fcb     0
audio_poll_death
        fcb     0
audio_poll_veg
        fcb     0
audio_poll_release
        fcb     0
audio_poll_special
        fcb     0
audio_poll_extra
        fcb     0
audio_poll_stage
        fcb     0
audio_poll_valid
        fcb     0

audio_mix
        jsr     audio_mix_clear
        lda     #$FF
        sta     AUDIO_BEST_SLOT
        clr     AUDIO_BEST_PRI
        clr     AUDIO_WORK_SLOT
audio_mix_find_exclusive
        lbsr    audio_slot_base
        lda     ,x
        cmpa    #$FF
        beq     audio_mix_exclusive_next
        lda     2,x
        bita    #1
        beq     audio_mix_exclusive_next
        lda     1,x
        cmpa    AUDIO_BEST_PRI
        bls     audio_mix_exclusive_next
        sta     AUDIO_BEST_PRI
        lda     AUDIO_WORK_SLOT
        sta     AUDIO_BEST_SLOT
audio_mix_exclusive_next
        inc     AUDIO_WORK_SLOT
        lda     AUDIO_WORK_SLOT
        cmpa    #4
        blo     audio_mix_find_exclusive
        lda     AUDIO_BEST_SLOT
        cmpa    #$FF
        beq     audio_mix_all_slots
        sta     AUDIO_WORK_SLOT
        lbsr    audio_slot_base
        lbsr    audio_mix_slot
        rts
audio_mix_all_slots
        ; Stable descending priority keys; lower slot wins equal priority.
        ldx     #audio_slot0
        ldu     #audio_mix_order
        lda     #3
        sta     audio_mix_priority
audio_mix_key_next
        clra
        ldb     ,x
        cmpb    #$FF
        beq     audio_mix_key_store
        lda     1,x
        inca
        lsla
        lsla
        adda    audio_mix_priority
        cmpx    #audio_slot0
        bne     audio_mix_key_store
        ldb     MENU_SOUND_MIX
        beq     audio_mix_key_store
        lda     #$FF            ; music first, retaining slot 0's low bits
        decb
        beq     audio_mix_key_store
        lda     #3              ; after every active SFX, before inactive slots
audio_mix_key_store
        sta     ,u+
        leax    AUDIO_SLOT_BYTES,x
        dec     audio_mix_priority
        bpl     audio_mix_key_next
        lda     audio_mix_order+0
        cmpa    audio_mix_order+1
        bhs     audio_mix_sorted_0
        ldb     audio_mix_order+1
        stb     audio_mix_order+0
        sta     audio_mix_order+1
audio_mix_sorted_0
        lda     audio_mix_order+2
        cmpa    audio_mix_order+3
        bhs     audio_mix_sorted_1
        ldb     audio_mix_order+3
        stb     audio_mix_order+2
        sta     audio_mix_order+3
audio_mix_sorted_1
        lda     audio_mix_order+0
        cmpa    audio_mix_order+2
        bhs     audio_mix_sorted_2
        ldb     audio_mix_order+2
        stb     audio_mix_order+0
        sta     audio_mix_order+2
audio_mix_sorted_2
        lda     audio_mix_order+1
        cmpa    audio_mix_order+3
        bhs     audio_mix_sorted_3
        ldb     audio_mix_order+3
        stb     audio_mix_order+1
        sta     audio_mix_order+3
audio_mix_sorted_3
        lda     audio_mix_order+1
        cmpa    audio_mix_order+2
        bhs     audio_mix_sorted_4
        ldb     audio_mix_order+2
        stb     audio_mix_order+1
        sta     audio_mix_order+2
audio_mix_sorted_4
        clr     audio_mix_priority
audio_mix_all_next
        ldx     #audio_mix_order
        ldb     audio_mix_priority
        lda     b,x
        beq     audio_mix_all_done
        anda    #3
        eora    #3
        sta     AUDIO_WORK_SLOT
        lbsr    audio_slot_base
        bsr     audio_mix_slot
        inc     audio_mix_priority
        lda     audio_mix_priority
        cmpa    #4
        blo     audio_mix_all_next
audio_mix_all_done
        rts

audio_mix_clear
        ldx     #audio_mix_periods
        ldd     #$0100
        std     ,x
        std     2,x
        std     4,x
        ldx     #audio_mix_atten
        ldd     #$0F0F
        std     ,x
        sta     2,x
        ldx     #audio_mix_noise
        ldd     #$000F
        std     ,x
        clr     AUDIO_MIX_COUNT
        tst     AUDIO_INSTALLED
        bne     audio_mix_clear_done
        ldx     #audio_mix_shadow
        ldb     #11
        lda     #$55
audio_mix_shadow_init
        sta     ,x+
        decb
        bne     audio_mix_shadow_init
audio_mix_clear_done
        rts

audio_mix_slot
        tfr     x,y
        clr     AUDIO_WORK_VOICE
audio_mix_tone_next
        leau    12,y
        ldb     AUDIO_WORK_VOICE
        lda     b,u
        cmpa    #15
        bhs     audio_mix_tone_skip
        lda     AUDIO_MIX_COUNT
        ifne AUDIO_SAMPLED
        cmpa    #1
        else
        cmpa    #3
        endc
        bhs     audio_mix_tone_skip
        sta     audio_scratch
        lsla
        tfr     a,b
        clra
        tfr     d,u
        leax    6,y
        ldb     AUDIO_WORK_VOICE
        aslb
        ldd     b,x
        std     audio_mix_periods,u
        ldb     AUDIO_WORK_VOICE
        leax    12,y
        lda     b,x
        ldx     #audio_mix_atten
        ldb     audio_scratch
        sta     b,x
        inc     AUDIO_MIX_COUNT
audio_mix_tone_skip
        inc     AUDIO_WORK_VOICE
        lda     AUDIO_WORK_VOICE
        cmpa    #3
        blo     audio_mix_tone_next
        lda     16,y
        cmpa    #15
        bhs     audio_mix_slot_done
        ldx     #audio_mix_noise
        lda     1,x
        cmpa    #15
        blo     audio_mix_slot_done
        lda     15,y
        sta     ,x
        lda     16,y
        sta     1,x
audio_mix_slot_done
        rts


; BUG-037 fitted prototype. Boot descriptors at $1800-$187E have retired;
; This unbanked gate preserves PAR5 for presentation and page-$24 name helpers.
audio_guard_bytes
        ldb     PAR5
        pshs    b
        lda     AUDIO_ACTIVE_PAGE
        sta     PAR5
        jsr     audio_transition_guard
        puls    b
        stb     PAR5
        tsta
        rts
audio_guard_end
        ifne AUDIO_GUARD_RAM+audio_guard_end-audio_guard_bytes-AUDIO_MUSIC_PUBLISHED_BUSY
        error "Audio completion guard does not fit its unbanked slot"
        endc

audio_transition_guard
        lda     PRES_MODE
        cmpa    #8
        lbeq    audio_drain_busy
        tsta
        bne     audio_guard_free
        tst     <$51             ; popup owns its animation ticks before draining
        bne     audio_guard_free
        lda     <$4D
        cmpa    #4
        beq     audio_guard_boundary
        tst     <$26
        beq     audio_guard_free
audio_guard_boundary
        jsr     audio_drain_busy
        tsta
        beq     audio_guard_free
        ifne ADAPTIVE_RENDERING
        clra
        jsr audio_adaptive_api
        ; Drain owns already queued admissions as well as elapsed notes.
        ; Admit only after aging old voices, before publishing new notes.
        lda #1
        jsr audio_adaptive_api
        lda #2
        jsr audio_adaptive_api
        else
        jsr audio_tick
        endc
        lda #1
        rts
audio_guard_free
        clra
        rts
audio_music_busy
        lda     audio_music_count
        bne     audio_busy_yes
        lda     audio_slot0
        cmpa    #$FF
        beq     audio_guard_free
audio_busy_yes
        lda     #1
        rts

; Eight distinct authored music IDs (6..11,13,14), independent of effect FIFO.
; Active duplicates and pending duplicates coalesce. Stable priority insertion.
audio_enqueue_route
        cmpa    #16
        bhs     audio_system_request
        cmpa    #6
        blo     audio_effect_route
        cmpa    #15
        beq     audio_effect_route
        cmpa    #12
        beq     audio_effect_route
        cmpa    audio_slot0
        beq     audio_music_return
        sta     AUDIO_SAVED_ID
        ldx     #audio_music_queue
        ldb     audio_music_count
        beq     audio_music_append
audio_music_duplicate
        cmpa    ,x+
        beq     audio_music_return
        decb
        bne     audio_music_duplicate
audio_music_append
        ldb     audio_music_count
        cmpb    #8
        bhs     audio_music_return
        ldx     #audio_music_queue
        sta     b,x
        inc     audio_music_count
        rts
audio_music_return
        rts
audio_effect_route
        jmp     audio_effect_enqueue
audio_system_request
        cmpa    #18
        bhs     audio_music_return
        lda     #1
        sta     audio_stop_pending
        rts
; A channel-stop request cannot truncate music. Reset/init is
; the explicit abort. Ordinary effects are silenced only after music drains.
audio_system_finish
        tst     audio_stop_pending
        beq     audio_music_return
        clr     audio_stop_pending
        clr     AUDIO_Q_COUNT
        clr     AUDIO_Q_HEAD
        clr     AUDIO_Q_TAIL
        ldx     #audio_slot_base_table+2
        ldb     #3
audio_system_clear_effect
        ldy     ,x++
        lda     ,y
        cmpa    #12
        beq     audio_system_next
        lda     #$FF
        sta     ,y
audio_system_next
        decb
        bne     audio_system_clear_effect
        rts

audio_music_dispatch
        lda     audio_slot0
        cmpa    #$FF
        bne     audio_music_return
        tst     audio_music_count
        beq     audio_system_finish
        clr     audio_music_best_priority
        clr     audio_music_best_index
        clrb
audio_music_find
        ldx     #audio_music_queue
        lda     b,x
        pshs    b
        ldb     #8
        mul
        ldx     #gmc_cue_descriptors
        lda     d,x
        anda    #$E0
        puls    b
        cmpa    audio_music_best_priority
        bls     audio_music_find_next
        sta     audio_music_best_priority
        stb     audio_music_best_index
audio_music_find_next
        incb
        cmpb    audio_music_count
        blo     audio_music_find
        ldx     #audio_music_queue
        ldb     audio_music_best_index
        lda     b,x
        sta     AUDIO_SAVED_ID
        dec     audio_music_count
        abx
audio_music_remove
        cmpb    audio_music_count
        bhs     audio_music_start
        lda     1,x
        sta     ,x+
        incb
        bra     audio_music_remove
audio_music_start
        jmp     audio_admit

audio_effect_priority
        lda     AUDIO_SAVED_ID
audio_priority_for_id
        tsta
        beq     audio_priority_gate
        cmpa    #3
        bne     audio_priority_descriptor
        lda     #1
        rts
audio_priority_gate
        lda     #3
        rts
audio_priority_descriptor
        ldb     #8
        mul
        ldy     #gmc_cue_descriptors
        lda     d,y
        lsra
        lsra
        lsra
        lsra
        lsra
        rts

; Full effect FIFO retains higher-priority requests instead of letting
; queued pellets/ticks hide a later gate, release or collectible.
audio_effect_full
        lda     AUDIO_SAVED_ID
        bsr     audio_priority_for_id
        sta     audio_scratch
        lda     #$FF
        sta     AUDIO_BEST_PRI
        lda     #4
        sta     AUDIO_WORK_SLOT
        ldb     AUDIO_Q_HEAD
        ldx     #AUDIO_Q_DATA
audio_effect_find_low
        stb     AUDIO_WORK_VOICE
        lda     b,x
        bsr     audio_priority_for_id
        cmpa    AUDIO_BEST_PRI
        bhs     audio_effect_find_next
        sta     AUDIO_BEST_PRI
        lda     AUDIO_WORK_VOICE
        sta     AUDIO_BEST_SLOT
audio_effect_find_next
        ldb     AUDIO_WORK_VOICE
        addb    #2
        andb    #7
        dec     AUDIO_WORK_SLOT
        bne     audio_effect_find_low
        lda     audio_scratch
        cmpa    AUDIO_BEST_PRI
        bls     audio_effect_overflow
        ldb     AUDIO_BEST_SLOT
        lda     AUDIO_SAVED_ID
        sta     b,x
        incb
        lda     AUDIO_SAVED_PARAM
        sta     b,x
audio_effect_overflow
        jmp     audio_enqueue_drop

audio_stop_pending fcb 0
audio_music_count fcb 0
audio_music_queue rmb 8
audio_music_best_priority fcb 0
audio_music_best_index fcb 0
audio_mix_priority fcb 0
; @audit {"id":"audio-mix-order","kind":"scratch","symbol":"audio_mix_order","width":4,"mapping":"physical-page-3D","phases":["foreground"],"owner":"foreground audio mixer","lifetime":"Four keys live from key construction through final mixed slot; no alias with decoder scratch or retained PSG shadow.","initialization":"audio_mix_key_next writes all four keys before sorting","clobbers":"Mixer owns bytes until audio_mix_all_done; callees must preserve keys"}
audio_mix_order rmb 4


; Name-entry events use the same banked foreground clock as gameplay.
audio_poll_name
        lda     PRES_MODE
        cmpa    #8
        beq     audio_name_mode
        clr     audio_name_valid
        rts
audio_name_mode
        tst     audio_name_valid
        bne     audio_name_scan
        lda     <$CB
        sta     audio_name_length
        clr     audio_name_end
        clr     audio_name_timer
        inc     audio_name_valid
audio_name_scan
        lda     <$CB
        cmpa    audio_name_length
        beq     audio_name_length_done
        sta     audio_name_length
        blo     audio_name_clear
        lda     #2
        bra     audio_name_emit_length
audio_name_clear
        lda     #9
audio_name_emit_length
        jsr     audio_poll_enqueue
audio_name_length_done
        lda     <$E2
        cmpa    audio_name_end
        beq     audio_name_end_done
        sta     audio_name_end
        cmpa    #1
        bne     audio_name_end_done
        lda     #8
        jsr     audio_poll_enqueue
audio_name_end_done
        lda     <$E1
        bpl     audio_name_timer_reset
        tst     <$91
        bne     audio_name_done
        tst     audio_name_timer
        bne     audio_name_done
        inc     audio_name_timer
        lda     #4
        jmp     audio_poll_enqueue
audio_name_timer_reset
        clr     audio_name_timer
audio_name_done
        rts
; Name exit drains admitted action/tick effects as well as music.
; Flags freeze controls during this drain; timer expiry uses flag2, END flag1.
audio_drain_busy
        jsr     audio_music_busy
        tsta
        bne     audio_drain_busy_done
        lda     AUDIO_Q_COUNT
        bne     audio_drain_busy_yes
        ldx     #audio_slot_base_table+2
        ldb     #3
audio_drain_busy_slot
        ldy     ,x++
        lda     ,y
        cmpa    #$FF
        bne     audio_drain_busy_yes
        decb
        bne     audio_drain_busy_slot
        clra
        rts
audio_drain_busy_yes
        lda     #1
audio_drain_busy_done
        rts
audio_name_valid fcb 0
audio_name_length fcb 0
audio_name_end fcb 0
audio_name_timer fcb 0

audio_slot_base_table
        fdb     audio_slot0,audio_slot1,audio_slot2,audio_slot3

; @audit {"id":"audio-slot-zero","kind":"scratch","symbol":"audio_slot0","width":28,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","initialization":"audio_init_impl and audio_mix_shadow_init","lifetime":"Retained between audio ticks; fields 0..16 hold voice state, bytes 17..27 hold PSG shadows.","clobbers":"Slot reset must preserve the shadow padding contract.","alias_group":"slot-zero-padding","alias_reason":"PSG shadow bytes intentionally occupy only slot-zero padding at offsets 17..27; active cue fields occupy offsets 0..16."}
audio_slot0
        rmb     AUDIO_SLOT_BYTES
audio_slot1
        rmb     AUDIO_SLOT_BYTES
audio_slot2
        rmb     AUDIO_SLOT_BYTES
audio_slot3
        rmb     AUDIO_SLOT_BYTES

audio_mix_periods
        rmb     6
audio_mix_atten
        rmb     3
audio_mix_noise
        rmb     2
; @audit {"id":"audio-scratch","kind":"scratch","symbol":"audio_scratch","width":2,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","lifetime":"Temporary bytes reused by sequential decode/mix/PSG routines; no interleaved caller may retain them.","initialization":"Each consuming routine writes its required bytes before reading","clobbers":"Caller must not retain contents across the named owner operation."}
audio_scratch
        rmb     2

; Eleven output shadows reuse the padding in the first 28-byte slot record:
; three bytes per tone register triplet and two noise registers.
; @audit {"id":"audio-shadow","kind":"scratch","symbol":"audio_mix_shadow","width":11,"mapping":"physical-page-3D","phases":["foreground"],"owner":"audio foreground service","initialization":"audio_init_impl and audio_mix_shadow_init","lifetime":"Retained between audio ticks; fields 0..16 hold voice state, bytes 17..27 hold PSG shadows.","clobbers":"Slot reset must preserve the shadow padding contract.","alias_group":"slot-zero-padding","alias_reason":"PSG shadow bytes intentionally occupy only slot-zero padding at offsets 17..27; active cue fields occupy offsets 0..16."}
audio_mix_shadow equ audio_slot0+17

        ifne ADAPTIVE_RENDERING
        include "adaptive_audio_service.s"
        endc

        ifeq AUDIO_DRIVER
; The GMC and right joystick share the analog selector controls. Gameplay
; sampling leaves the analog master disabled; select the GMC before semantic
; polling so the break-before-make window remains bounded to input acquisition.
audio_select_gmc
        lda     #$34
        sta     PIA1_CRA
        lda     #$3C
        sta     PIA1_CRB
        sta     PIA2_CRB
        rts

; The stream stores each 10-bit period little-endian. Repack it into the
; SN76489 latch nibble and bits-4..9 continuation byte used by the proven
; keyboard cue tester. Keep the physical-channel loop in direct-page state;
; LDD owns B and must never also own the loop counter.
audio_driver_init
audio_driver_mute
        jsr     audio_mix_clear
audio_hw_publish
        lda     #$6C
        sta     GIME_INIT0
        jsr     audio_select_gmc
        ldx     #audio_mix_periods
        ldy     #audio_mix_atten
        ldu     #audio_mix_shadow
        clr     AUDIO_WORK_VOICE
audio_write_tone
        ldd     ,x++
        sta     audio_scratch+1
        lda     AUDIO_WORK_VOICE
        lsla
        lsla
        lsla
        lsla
        lsla
        adda    #$80
        sta     audio_scratch
        lda     audio_scratch+1
        anda    #$0F
        ora     audio_scratch
        ; Always select this tone register before a possible data-only write.
        sta     ,u
        bsr     audio_write
audio_write_tone_latch_done
        lslb
        lslb
        lslb
        lslb
        stb     audio_scratch
        lda     audio_scratch+1
        lsra
        lsra
        lsra
        lsra
        ora     audio_scratch
        anda    #$3F
        cmpa    1,u
        beq     audio_write_tone_data_done
        sta     1,u
        bsr     audio_write
audio_write_tone_data_done
        lda     ,y+
        sta     audio_scratch+1
        lda     AUDIO_WORK_VOICE
        lsla
        lsla
        lsla
        lsla
        lsla
        adda    #$90
        ora     audio_scratch+1
        cmpa    2,u
        beq     audio_write_tone_atten_done
        sta     2,u
        bsr     audio_write
audio_write_tone_atten_done
        leau    3,u
        inc     AUDIO_WORK_VOICE
        lda     AUDIO_WORK_VOICE
        cmpa    #3
        blo     audio_write_tone
        ldx     #audio_mix_noise
        lda     ,x
        ora     #$E0
        cmpa    ,u
        beq     audio_write_noise_control_done
        sta     ,u
        bsr     audio_write
audio_write_noise_control_done
        lda     1,x
        ora     #$F0
        cmpa    1,u
        beq     audio_write_noise_atten_done
        sta     1,u
        bsr     audio_write
audio_write_noise_atten_done
audio_mix_write_done
        lda     #$68
        sta     GIME_INIT0
        rts

; XRoar's GMC SN76489 accepts a write only after 32 reference-clock cycles.
; Four NOPs plus BSR/RTS overhead preserve the tester-proven minimum spacing.
audio_write
        sta     SND_DATA
        nop
        nop
        nop
        nop
        rts
        else
        ifne AUDIO_SAMPLED
        include "audio_hw_sampled.inc"
        else
        ifeq AUDIO_DRIVER-4
audio_driver_init
audio_driver_mute
audio_hw_publish
        rts
        else
        include "audio_hw_ay.inc"
        endc
        endc
        endc
        include "audio_cues.inc"

        end
