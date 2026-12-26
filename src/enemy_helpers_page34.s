; BUG-086 isolated fit candidate: helpers staged in physical page $34.
; Runtime callers enter only while PAR5 maps page $34.
; The cache guard, normal selector and preview packer share the gameplay page.
; The frame selector keeps the enemy module below its fixed pre-LUT bound.

; === Variable ===
; Name: ENEMY_ANIM
; Type: Variable
; Category: runtime-state
; Summary: Shared two-bit enemy animation phase.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_frame_number
; Writes: Resident reset, enemy_tick_impl and build_enemy_nest_cache
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_ANIM equ $0054
; === Workspace ===
; Name: ENEMY_WORK
; Type: Workspace
; Category: runtime-state
; Summary: Scratch count or remaining slot index for the current scan.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_frame_number
; Writes: The current enemy lifecycle, renderer or scanner
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
ENEMY_WORK equ $005D
; === Variable ===
; Name: STAGE
; Type: Variable
; Category: runtime-state
; Summary: One-based current part number, with zero possible after counter wrap.
; Deep dive: maze-gates-and-enemy-motion
; Reads: efn_normal
; Writes: Resident game and stage lifecycle
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
STAGE equ $0024
; === Workspace ===
; Name: STAGE_SOURCE
; Type: Workspace
; Category: runtime-state
; Summary: Packed source byte or enemy direction-and-phase suffix, depending on the active decoder.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_frame_number
; Writes: enemy_frame_number
; Side effects: None
; Invariants: RAM alias only; the enclosing owner or caller assigns the value before use.
; === End ===
STAGE_SOURCE equ $0066
; === Variable ===
; Name: ENEMY_TABLE
; Type: Variable
; Category: runtime-state
; Summary: Four eight-byte enemy records; record byte zero combines active bit and packed type.
; Deep dive: maze-gates-and-enemy-motion
; Reads: enemy_frame_number
; Writes: Resident reset, enemy_release_impl, enemy_tick_impl, enemy_skull_test and actor_closure_draw
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_TABLE equ $A470
; === Variable ===
; Name: ENEMY_NORMAL_CURSOR
; Type: Variable
; Category: runtime-state
; Summary: Low two bits cycle the four ordinary spawn choices on later stages.
; Deep dive: maze-gates-and-enemy-motion
; Reads: efn_normal
; Writes: Resident reset and enemy_release_impl
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_NORMAL_CURSOR equ $A89D
; === Variable ===
; Name: ENEMY_PENDING_TYPE
; Type: Variable
; Category: runtime-state
; Summary: Unpacked replacement type when nonnegative; negative selects the ordinary preview.
; Deep dive: maze-gates-and-enemy-motion
; Reads: efn_preview
; Writes: Resident reset, enemy_release_impl and enemy_skull_test
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_PENDING_TYPE equ $A89E
; === Variable ===
; Name: ENEMY_CACHE_TYPE
; Type: Variable
; Category: runtime-state
; Summary: Packed dormant preview type last used to build the nest cache.
; Deep dive: maze-gates-and-enemy-motion
; Reads: efn_cache_guard
; Writes: efn_cache_guard
; Side effects: None
; Invariants: Fixed shared RAM alias; use the owner protocol when reading or updating it.
; === End ===
ENEMY_CACHE_TYPE equ $A89F
ENEMY_MODULE_BUILD_CACHE equ $0824

        org     $A8A0

; The mapped helper owns cache identity and frame selection. Its code and the preview fields must share the page-$34 mapping.
; === Subroutine ===
; Name: efn_cache_guard
; Type: Subroutine
; Category: copy
; Summary: Rebuild the dormant nest cache only when the packed preview identity changes.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: A packed preview type; PAR5 maps page $34
; Returns: Cache ready for the requested preview
; Clobbers: D, X, Y, U, CC on rebuild; CC on cache hit
; Reads: ENEMY_CACHE_TYPE, preview state and nest underlay
; Writes: ENEMY_CACHE_TYPE and cache-build outputs
; Side effects: None
; Invariants: A match preserves the previous cache; the rebuild uses the fixed $0824 entry.
; Other entry points: None
; === End ===
efn_cache_guard
        cmpa    ENEMY_CACHE_TYPE  ; Compare A with packed dormant preview type last used to build the nest cache; keep A intact.
        beq     efn_cache_done  ; Branch if this preview identity already owns the cache (Z set).
        sta     ENEMY_CACHE_TYPE  ; Store A in packed dormant preview type last used to build the nest cache.
        jsr     ENEMY_MODULE_BUILD_CACHE  ; Call enemy module build cache using its shared entry.
efn_cache_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: efn_normal
; Type: Subroutine
; Category: movement
; Summary: Resolve the ordinary spawn type for the current stage and cursor.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: A is the unpacked normal type
; Clobbers: D, CC
; Reads: STAGE, ENEMY_NORMAL_CURSOR
; Writes: None
; Side effects: None
; Invariants: Stages 1 through 8 map to types 0 through 7; later stages add a cursor in 0 through 3 to a base in 0 through 4.
; Other entry points: None
; === End ===
efn_normal
        lda     STAGE           ; Read STAGE into A.
        deca                    ; Convert the one-based stage to a zero-based type or group index.
        cmpa    #8              ; Compare A with 8; keep A intact.
        blo     efn_normal_done  ; Take efn_normal_done if the unsigned value is below 8.
        anda    #7              ; Keep the bits of A selected by 7.
        cmpa    #5              ; Compare A with 5; keep A intact.
        blo     efn_normal_base  ; Take efn_normal_base if the unsigned value is below 5.
        suba    #5              ; Subtract 5 from A.
; Add the low two bits of the cursor only in the rotating group used after the first eight parts.
efn_normal_base
        ldb     ENEMY_NORMAL_CURSOR  ; Read the rotating spawn cursor.
        andb    #3              ; Reduce the cursor to the four choices in this stage group.
        pshs    b               ; Save B on the system stack across the next operation.
        adda    ,s+             ; Add temporary byte at the top of S to A.
efn_normal_done
        rts                     ; Return to the caller.

; === Subroutine ===
; Name: efn_preview
; Type: Subroutine
; Category: render
; Summary: Pack the pending replacement type or the next ordinary type for drawing.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: PAR5 maps page $34
; Returns: A holds type in the high nibble
; Clobbers: D, CC
; Reads: ENEMY_PENDING_TYPE, and normal selector inputs on fallback
; Writes: None
; Side effects: None
; Invariants: A negative pending byte selects the normal preview without advancing the cursor.
; Other entry points: None
; === End ===
efn_preview
        lda     ENEMY_PENDING_TYPE  ; Read unpacked replacement type when nonnegative into A.
        bpl     efn_preview_pack  ; Branch if the pending type is present (N clear).
        lbsr    efn_normal      ; Call efn_normal to resolve the ordinary spawn type for the current stage and cursor.
efn_preview_pack
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        lsla                    ; Move the packed identity one bit toward the high nibble of A.
        rts                     ; Return to the caller.

; Return the indexed sparse frame number in A. B is N/E/S/W. Parts 1-8 use
; one type each; later parts rotate four adjacent types across active records.
; === Subroutine ===
; Name: enemy_frame_number
; Type: Subroutine
; Category: render
; Summary: Combine enemy type, direction and animation into a sparse frame ordinal.
; Deep dive: maze-gates-and-enemy-motion
; Arguments: B direction; ENEMY_WORK is 4 through 1 for active slots, 0 for preview
; Returns: A is the sparse frame number
; Clobbers: D, U, CC
; Reads: ENEMY_ANIM, ENEMY_WORK, ENEMY_TABLE or preview state
; Writes: STAGE_SOURCE
; Side effects: None
; Invariants: Direction outside 0 through 3 selects north. Animation occupies the low two bits.
; Other entry points: None
; === End ===
enemy_frame_number
        cmpb    #4              ; Compare B with 4; keep B intact.
        blo     efn_direction_ready  ; Take efn_direction_ready if the unsigned value is below 4.
        clrb                    ; Clear B and update the result flags.
; Place direction in bits 3:2 and phase in bits 1:0 before resolving the high type nibble.
efn_direction_ready
        lslb                    ; Scale the direction ordinal toward bit 2; two shifts make room for phase.
        lslb                    ; Scale the direction ordinal toward bit 2; two shifts make room for phase.
        orb     ENEMY_ANIM      ; Insert the two-bit animation phase below the direction bits.
        stb     STAGE_SOURCE    ; Keep the direction and phase suffix while A resolves the frame type.
        lda     #4              ; Load 4 into A.
        suba    ENEMY_WORK      ; Convert the descending work count to a zero-based record ordinal.
        cmpa    #4              ; Compare A with 4; keep A intact.
        bhs     efn_dormant     ; Branch if the selector is outside the four active record slots (unsigned at least).
        lsla                    ; Scale the record ordinal by two; three shifts form an eight-byte record offset.
        lsla                    ; Scale the record ordinal by two; three shifts form an eight-byte record offset.
        lsla                    ; Scale the record ordinal by two; three shifts form an eight-byte record offset.
        ldu     #ENEMY_TABLE    ; Point U to four eight-byte enemy records.
        lda     a,u             ; Read the active/type byte of the selected enemy record.
        anda    #$F0            ; Keep the type nibble and discard the active flag.
        bra     efn_finish      ; Continue at efn_finish with the current register state.
efn_dormant
        lbsr    efn_preview     ; Call efn_preview to pack the pending replacement type or the next ordinary type for drawing.
efn_finish
        ora     STAGE_SOURCE    ; Join the high type nibble with the saved direction and phase suffix.
        rts                     ; Return to the caller.

; End marker bounds the fixed page-$34 frame selector payload.
enemy_page34_end
        end
