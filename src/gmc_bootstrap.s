; DOC-002 source-contract mirror contract dgs_flags profile=boot: Decode the exact bounded LZSS stream using the current source and destination endpoints, then consume the existing completion descriptor.
; DOC-002 source-contract mirror contract boot_loading_decode profile=boot: Expand the Loading span asset into temporary page $21 using the bounded existing LZSS decoder before resident staging.
; DOC-002 source-contract mirror contract decompress_presentation_atlas profile=boot: Decompress the presentation atlas for its runtime destination.
; DOC-002 source-contract mirror contract decompress_gmc_streams profile=boot: Decompress gmc streams.
; DOC-002 source-contract mirror contract decompress_staged_audio profile=boot: Decompress staged audio.
; DOC-002 source-contract mirror contract copy_late_sparse_segments profile=boot: Copy any delayed auxiliary records into page $24 through the cartridge window and restore all-RAM mode.
; DOC-002 source-contract mirror contract copy_sparse_payload profile=boot: Copy one already-selected sparse descriptor payload and return with the table pointer advanced.
; DOC-002 source-contract mirror contract dgs_descriptor profile=boot: Decode one staged compressed-stream descriptor.
; Ladybug GMC bank loader. Bank 0 executes here, then this routine runs from
; low RAM while selecting bank 1 and copying the runtime into physical RAM.
; DOC-002 source-contract mirror begins. Canonical definitions:
; wiki/internal/implementation/routine-catalog.html
; DOC-002 source-contract mirror profile boot Inputs: The declared cartridge bank, staged payload, destination identity, and bootstrap mapping state
; DOC-002 source-contract mirror profile boot Outputs: Installed runtime bytes or a non-returning transfer to the next boot phase
; DOC-002 source-contract mirror profile boot Clobbers: All CPU registers and condition codes
; DOC-002 source-contract mirror profile boot Reads: Cartridge-staged payloads, generated size symbols, and bootstrap tables
; DOC-002 source-contract mirror profile boot Writes: Declared RAM destinations, PAR registers, boot scratch, and decompressed surfaces
; DOC-002 source-contract mirror profile boot Side effects: Changes MMU mappings and copies or synthesizes executable/data payloads
; DOC-002 source-contract mirror profile boot Invariants: Authored, staged, and destination byte identities remain distinct and every transfer obeys its generated size bound
; DOC-002 source-contract mirror contract boot_entry profile=boot: Establish bootstrap mappings, start the complete-profile loading display, and transfer control into the low-RAM loader.
; DOC-002 source-contract mirror contract boot_loading_video profile=boot: Clear framebuffer A while blanked, copy the Bank 0 logo and LOADING spans, install the temporary IRQ, and unblank at VBORD before relocating the loader.
; DOC-002 source-contract mirror contract boot_loading_irq profile=boot: Acknowledge VBORD before framebuffer initialization, then delegate publication and animate dots until B becomes FRONT.
; DOC-002 source-contract mirror contract boot_loading_hydrate profile=boot: Request the first Attract commit on B, then restore the normal vector after rendering Attract on A.
; DOC-002 source-contract mirror contract decompress_attract_surfaces profile=boot: Decompress attract surfaces.
; DOC-002 source-contract mirror contract spr_byte_changed profile=boot: Test whether synthesis changed the current perimeter-reset output byte.
; DOC-002 source-contract mirror contract synthesize_perimeter_reset profile=boot: Synthesize perimeter reset.
; DOC-002 source-contract mirror ends.

        ifndef DISK_BOOT
DISK_BOOT equ 0
        endc
        include "audio_layout.inc"
        include "ladybug_audio_symbols.inc"

GMC_BANK    equ $FF40
GIME_INIT0  equ $FF90
GIME_MMU    equ $FF91
GIME_IRQEN  equ $FF92
GIME_FIRQEN equ $FF93
GIME_VMODE  equ $FF98
GIME_VRES   equ $FF99
GIME_BORDER equ $FF9A
GIME_VOFF1  equ $FF9D
GIME_VOFF0  equ $FF9E
GIME_HOFF   equ $FF9F
PAR_EXEC    equ $FFA0
PAL_BASE    equ $FFB0
JT_IRQ      equ $FEF7
SAM_FAST    equ $FFD9
SAM_CART    equ $FFDE
SAM_ALLRAM  equ $FFDF

; === Variable ===
; Name: BOOT_FLAG
; Type: Variable
; Category: Bootstrap
; Summary: Loader completion handshake for resident startup.
; Deep dive: boot-and-bank-mapping
; Reads: Resident startup.
; Writes: loader_start.
; Side effects: None
; Invariants: $A5 marks handoff after runtime installation.
; === End ===
BOOT_FLAG   equ $02F0

; === Variable ===
; Name: BOOT_PROOF
; Type: Variable
; Category: Bootstrap
; Summary: Bank-selection proof written by the low-RAM loader.
; Deep dive: boot-and-bank-mapping
; Reads: Resident startup.
; Writes: loader_start and loader_fail.
; Side effects: None
; Invariants: Successful bank signature checks set $5A. Failure clears it.
; === End ===
BOOT_PROOF  equ $02F1

; === Variable ===
; Name: BOOT_SEGMENTS
; Type: Variable
; Category: Bootstrap
; Summary: Remaining descriptor count for each sparse copy pass.
; Deep dive: boot-and-bank-mapping
; Reads: Early and late sparse copy loops.
; Writes: loader_start and copy_late_sparse_segments.
; Side effects: None
; Invariants: The same byte is reused independently for each pass.
; === End ===
BOOT_SEGMENTS equ $02F2

; === Variable ===
; Name: BOOT_BOX
; Type: Variable
; Category: Bootstrap
; Summary: Perimeter cell index while emitting the native reset program.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Visits indices zero through 91.
; === End ===
BOOT_BOX    equ $02F3
; @audit {"id":"boot-loading-tile-scratch","kind":"scratch","symbol":"BOOT_CELL_X","aliases":["BOOT_CELL_Y","BOOT_ROW","BOOT_COL","BOOT_TILE_PTR","BOOT_DEST"],"width":8,"mapping":"unbanked-low-ram","phases":["boot"],"owner":"Bootstrap loading-screen tile renderer","initialization":"Loading tile draw assigns the cursor, source and destination before consuming them.","lifetime":"Each tile draw before gmc_bootstrap hands off to resident startup.","clobbers":"The same addresses transfer to the alternating player session after boot."}
; === Workspace ===
; Name: BOOT_CELL_X
; Type: Workspace
; Category: Bootstrap
; Summary: Eight bytes of perimeter tile cursor, counters and addresses at $02F4.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Runtime session fields reclaim the region after boot.
; === End ===
BOOT_CELL_X equ $02F4

; === Variable ===
; Name: BOOT_CELL_Y
; Type: Variable
; Category: Bootstrap
; Summary: Current perimeter tile row in the boot cursor workspace.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Twenty-four tile rows are addressed by indices 0 through 23.
; === End ===
BOOT_CELL_Y equ $02F5

; === Variable ===
; Name: BOOT_ROW
; Type: Variable
; Category: Bootstrap
; Summary: Remaining rasters of the current perimeter tile.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Initialized to eight for each tile.
; === End ===
BOOT_ROW    equ $02F6

; === Variable ===
; Name: BOOT_COL
; Type: Variable
; Category: Bootstrap
; Summary: Remaining packed bytes in the current tile raster.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Initialized to four bytes for each raster.
; === End ===
BOOT_COL    equ $02F7

; === Variable ===
; Name: BOOT_TILE_PTR
; Type: Variable
; Category: Bootstrap
; Summary: Source pointer for the current 32-byte authored tile.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: The pointer refers to the Bank 1 asset window.
; === End ===
BOOT_TILE_PTR equ $02F8

; === Variable ===
; Name: BOOT_DEST
; Type: Variable
; Category: Bootstrap
; Summary: Logical framebuffer address used in the emitted native reset program.
; Deep dive: boot-and-bank-mapping
; Reads: synthesize_perimeter_reset.
; Writes: synthesize_perimeter_reset.
; Side effects: None
; Invariants: Starts at the tile's top-left pixel pair and advances at the 160-byte raster stride.
; === End ===
BOOT_DEST   equ $02FA

; === Variable ===
; Name: BOOT_LZ_FLAGS
; Type: Variable
; Category: Compression
; Summary: Flag byte shifted right once per LZSS token.
; Deep dive: boot-and-bank-mapping
; Reads: Decoder token loops.
; Writes: Decoder flag and token loops.
; Side effects: None
; Invariants: Carry set after the shift selects a literal.
; === End ===
BOOT_LZ_FLAGS equ $02FC

; === Variable ===
; Name: BOOT_LZ_BITS
; Type: Variable
; Category: Compression
; Summary: Remaining tokens described by the current flag byte.
; Deep dive: boot-and-bank-mapping
; Reads: Decoder token loops.
; Writes: Decoder flag and token loops.
; Side effects: None
; Invariants: At most eight tokens use one flag byte.
; === End ===
BOOT_LZ_BITS equ $02FD

; === Variable ===
; Name: BOOT_LZ_OFFSET
; Type: Variable
; Category: Compression
; Summary: Decoded back-reference distance, measured in bytes.
; Deep dive: boot-and-bank-mapping
; Reads: Decoder match loops.
; Writes: Decoder match loops.
; Side effects: None
; Invariants: Subtracted from the current output pointer.
; === End ===
BOOT_LZ_OFFSET equ $02FE

; === Variable ===
; Name: BOOT_DESC_PTR
; Type: Variable
; Category: Compression
; Summary: Address of the next descriptor after this stream.
; Deep dive: boot-and-bank-mapping
; Reads: dgs_stream_done.
; Writes: dgs_descriptor and boot_loading_decode.
; Side effects: None
; Invariants: The early one-stream Loading path points directly at the terminator.
; === End ===
BOOT_DESC_PTR equ $0280

; === Variable ===
; Name: BOOT_SRC_END
; Type: Variable
; Category: Compression
; Summary: Exclusive end address of the current packed stream.
; Deep dive: boot-and-bank-mapping
; Reads: Shared decoder and boot staging loops.
; Writes: Descriptor setup and Loading decoder setup.
; Side effects: None
; Invariants: Completion requires U to reach this exact endpoint.
; === End ===
BOOT_SRC_END equ $0282

; === Variable ===
; Name: BOOT_DEST_END
; Type: Variable
; Category: Compression
; Summary: Exclusive end address of the current expanded stream.
; Deep dive: boot-and-bank-mapping
; Reads: Shared decoder.
; Writes: Descriptor setup and Loading decoder setup.
; Side effects: None
; Invariants: Completion requires Y to reach this exact endpoint.
; === End ===
BOOT_DEST_END equ $0284

; === Variable ===
; Name: BOOT_STREAMS
; Type: Variable
; Category: Compression
; Summary: Remaining stream count in the active descriptor pass.
; Deep dive: boot-and-bank-mapping
; Reads: dgs_descriptor.
; Writes: Decode wrappers and dgs_stream_done.
; Side effects: None
; Invariants: The expected terminator follows the final stream.
; === End ===
BOOT_STREAMS equ $0286
; @audit {"id":"boot-stream-descriptors","kind":"scratch","symbol":"GMC_LZSS_TABLE_RAM","width":141,"mapping":"unbanked-low-ram","phases":["boot"],"owner":"GMC bootstrap","lifetime":"Up to ten descriptors retire at boot_streams_retired after staged audio expansion and before runtime handoff.","initialization":"copy_gmc_lzss_table","clobbers":"The first 141 bytes of runtime ACTOR_STAGE at $1800-$188C are reused only after descriptor retirement; no retained runtime pointer."}
; === Workspace ===
; Name: GMC_LZSS_TABLE_RAM
; Type: Workspace
; Category: Compression
; Summary: Relocated decoder descriptor table at $1800, up to 141 bytes.
; Deep dive: boot-and-bank-mapping
; Reads: Decompression and audio staging.
; Writes: Bootstrap table copy and audio descriptor preparation.
; Side effects: Reuses early ACTOR_STAGE RAM before runtime owns it.
; Invariants: All consumers finish at boot_streams_retired.
; === End ===
GMC_LZSS_TABLE_RAM equ $1800
; @audit {"id":"boot-audio-stream","kind":"index","symbol":"GMC_LZSS_AUDIO_OFFSET","producer":"boot-audio-stream","domain":"Offset of unique final audio descriptor","encoding":"Generated stream ordinal times fourteen","bounds":[0,126]}
; === Workspace ===
; Name: LOADER_RAM
; Type: Workspace
; Category: Bootstrap
; Summary: Unshadowed low-RAM copy of the bank-changing loader at $0300.
; Deep dive: boot-and-bank-mapping
; Reads: CPU and relocated table readers.
; Writes: boot_entry.
; Side effects: Enables execution while banks and ROM visibility change.
; Invariants: Synthesis runs before later installs reclaim the relocated loader tail.
; === End ===
LOADER_RAM  equ $0300

; === Workspace ===
; Name: RESIDENT_STAGE_PAGE
; Type: Workspace
; Category: Bootstrap
; Summary: Physical page $21 for the Bank 1 resident image before the all-RAM switch.
; Deep dive: boot-and-bank-mapping
; Reads: Resident install copy.
; Writes: Loading decoder earlier and Bank 1 staging copy later.
; Side effects: None
; Invariants: The Loading span stream has already been painted before this reuse.
; === End ===
RESIDENT_STAGE_PAGE equ $21

; === Workspace ===
; Name: ASSET_STAGE_PAGE
; Type: Workspace
; Category: Bootstrap
; Summary: Physical page $22 for the usable Bank 1 asset bytes before permanent publication.
; Deep dive: boot-and-bank-mapping
; Reads: Asset install copy.
; Writes: Bank 1 staging copy.
; Side effects: None
; Invariants: The $FE00-$FFFF forced-RAM and I/O region is excluded.
; === End ===
ASSET_STAGE_PAGE equ $22

; === Workspace ===
; Name: AUDIO_STAGE_PAGE
; Type: Workspace
; Category: Bootstrap
; Summary: Physical page $28 holds the packed audio stream until its destination is available.
; Deep dive: boot-and-bank-mapping
; Reads: decompress_staged_audio.
; Writes: Bootstrap audio staging.
; Side effects: None
; Invariants: Runtime may reuse the page only after staged audio expansion.
; === End ===
AUDIO_STAGE_PAGE equ $28

; === Workspace ===
; Name: AUXILIARY_STAGE_PAGE
; Type: Workspace
; Category: Bootstrap
; Summary: Physical page $24 for auxiliary data deferred to the late sparse pass.
; Deep dive: boot-and-bank-mapping
; Reads: Runtime auxiliary consumers.
; Writes: copy_late_sparse_segments.
; Side effects: None
; Invariants: The late selector is required before writing this page.
; === End ===
AUXILIARY_STAGE_PAGE equ $24
PRESENTATION_NAME_ENTRY_DATA equ 0

        include "ladybug_presentation.inc"
        ifne COMPLETE_PROFILE
        include "gmc_loading.inc"
        include "ladybug-loading-symbols.inc"
FB_MODULE_IRQ equ $081E
        endc

        org $C000
        fcc "DK"

; === Subroutine ===
; Name: boot_entry
; Type: Subroutine
; Category: Bootstrap
; Summary: Set up bank access and relocate the loader to unshadowed low RAM.
; Deep dive: boot-and-bank-mapping
; Arguments: Control enters via the Bank 0 cartridge header or disk bootstrap.
; Returns: Transfers to LOADER_RAM and does not return.
; Clobbers: A, B, X, Y, U, S, DP, CC
; Reads: Bank 0 loader and optional complete-profile loading asset.
; Writes: GIME, SAM, stack, GMC audio and relocated loader RAM.
; Side effects: Selects fast CPU speed, configures MMU and starts Loading in complete builds.
; Invariants: Relocated code must remain callable while the cartridge window changes banks.
; Other entry points: None
; === End ===
boot_entry
        orcc    #$50              ; Mask both IRQ and FIRQ.
        ifne COMPLETE_PROFILE
        lda     #$1F              ; Load A with $1F.
        sta     GIME_VRES         ; Write A to the GIME video resolution register.
        clr     GIME_BORDER       ; Clear GIME_BORDER.
        endc
        lds     #$1FFE            ; Place the hardware stack at the end of the first unbanked 8 KiB window.
        clr     GIME_MMU          ; Select the execution MMU task.
        lda     #$38              ; Load A with $38.
        sta     PAR_EXEC          ; Map the selected page through PAR_EXEC.
        lda     #$3E              ; Load A with $3E.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ifeq DISK_BOOT
        sta     PAR_EXEC+6        ; Map the selected page through PAR6, the $C000 window.
        lda     #$3F              ; Load A with $3F.
        sta     PAR_EXEC+7        ; Map the selected page through PAR7, the $E000 window.
        endc
        lda     #%01101100      ; MMU + force FExx + SCS for GMC $FF40
        sta     GIME_INIT0        ; Write A to the GIME initialization register.
        sta     SAM_FAST        ; run the boot copy at the normal 1.78 MHz rate
        ifeq DISK_BOOT
        ; Clear any SN76489 state left by a warm or cold reset before the
        ; foreground runtime is installed.  These are attenuation writes,
        ; not frequency changes, so no stale tone can remain audible.
        lda     #$9F              ; Load A with $9F.
        sta     $FF41             ; Latch maximum attenuation for the selected SN76489 channel.
        lda     #$BF              ; Load A with $BF.
        sta     $FF41             ; Latch maximum attenuation for the selected SN76489 channel.
        lda     #$DF              ; Load A with $DF.
        sta     $FF41             ; Latch maximum attenuation for the selected SN76489 channel.
        lda     #$FF              ; Load A with $FF.
        sta     $FF41             ; Latch maximum attenuation for the selected SN76489 channel.
        sta     SAM_CART        ; BASIC autorun may leave TY=1; expose GMC ROM
        endc
        ifne COMPLETE_PROFILE
        lbsr    boot_loading_video ; Prepare framebuffer A and install the temporary Loading display interrupt.
        ifne DISK_BOOT
        orcc    #$50              ; Mask both IRQ and FIRQ.
        endc
        endc
        leax    loader_start,pcr  ; Point X at loader_start,pcr.
        ldy     #LOADER_RAM       ; Load Y with LOADER_RAM.
        ldu     #loader_end-loader_start ; Load U with loader_end-loader_start.

; Copy the position-independent low-RAM loader before bank selection makes its Bank 0 source
; inaccessible.
boot_copy
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        leau    -1,u              ; Move U back by 1.
        cmpu    #0                ; Compare U with 0.
        bne     boot_copy         ; Branch on nonzero/inequality to boot_copy.
        jmp     LOADER_RAM        ; Tail transfer. Unshadowed low-RAM copy of the bank-changing loader at $0300.

; === Subroutine ===
; Name: loader_start
; Type: Subroutine
; Category: Bootstrap
; Summary: Prove source bank selection and install all runtime images from low RAM.
; Deep dive: boot-and-bank-mapping
; Arguments: Entered by JMP after copying loader_start through loader_end.
; Returns: Transfers to the resident runtime or loops in loader_fail.
; Clobbers: A, B, X, Y, U, DP, CC
; Reads: Bank signatures, generated stream and sparse tables, and Bank 1 image.
; Writes: Runtime RAM, boot scratch, MMU and boot flags.
; Side effects: Stages shadowed pages before enabling all-RAM mode.
; Invariants: The relocated table tail is captured before the enemy runtime overwrites it.
; Other entry points: None
; === End ===
loader_start
        lda     #$02              ; Load A with $02.
        tfr     a,dp              ; Copy A into DP.
        setdp   $02
        ; Prove that banks 2 and 3 expose different signatures at $C010.
        lda     #2                ; Load A with 2.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        ldd     $C010             ; Read the exposed bank's two-byte proof signature.
        cmpd    #$B202            ; Compare D with $B202.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
        lda     #3                ; Load A with 3.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        ldd     $C010             ; Read the exposed bank's two-byte proof signature.
        cmpd    #$B303            ; Compare D with $B303.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
        lda     #$5A              ; Load A with $5A.
        sta     BOOT_PROOF        ; Write A to the bank selection proof byte.

        ; Preserve the generated LZSS table before the enemy runtime copy
        ; reclaims its final relocated source bytes at $0800-$0801.
        lda     #0                ; Load A with 0.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        leax    gmc_lzss_stream_table,pcr ; Point X at gmc_lzss_stream_table,pcr.
        ldy     #GMC_LZSS_TABLE_RAM ; Load Y with GMC_LZSS_TABLE_RAM.
        ldu     #GMC_LZSS_STREAM_TABLE_BYTES ; Load U with GMC_LZSS_STREAM_TABLE_BYTES.
copy_gmc_lzss_table
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        leau    -1,u              ; Move U back by 1.
        cmpu    #0                ; Compare U with 0.
        bne     copy_gmc_lzss_table ; Branch on nonzero/inequality to copy_gmc_lzss_table.

        ; Save the sparse copy plan before the enemy module overwrites the
        ; final relocated source bytes at $0800-$0806.
        leax    sparse_copy_table,pcr ; Point X at sparse_copy_table,pcr.
        ldy     #SPARSE_COPY_TABLE_RAM ; Load Y with SPARSE_COPY_TABLE_RAM.
        ldu     #SPARSE_COPY_TABLE_BYTES ; Load U with SPARSE_COPY_TABLE_BYTES.
copy_sparse_table
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        leau    -1,u              ; Move U back by 1.
        cmpu    #0                ; Compare U with 0.
        bne     copy_sparse_table ; Branch on nonzero/inequality to copy_sparse_table.

        ; Bank 3 offset $0800 contains an absolute low-RAM enemy module.
        ; Copying it once avoids frame-time GMC switching and preserves the
        ; resident MMU mapping used by the framebuffer.
        lda     #3                ; Load A with 3.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        ldx     #$C800            ; Load X with $C800.
        ldy     #$0800            ; Load Y with $0800.

; The eight unrolled word pairs move 16 bytes per iteration. This transfer installs the
; permanent low-RAM enemy module before later stream expansion.
copy_enemy_runtime
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        ldd     ,x++              ; Read the next word from Bank 3's enemy image.
        std     ,y++              ; Install that word in the absolute low-RAM module.
        cmpx    #$D800            ; Compare X with $D800.
        blo     copy_enemy_runtime ; Branch if unsigned below to copy_enemy_runtime.

        ; Synthesize the exact native Green-to-White perimeter program before
        ; the permanent $06B2 helper reclaims the tail of this relocated
        ; loader.  Bank 1 exposes the authored screen map and tile atlas.
        lda     #1                ; Load A with 1.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        lbsr    synthesize_perimeter_reset ; Compile framebuffer writes for the authored White perimeter pixels into a RAM routine.

        ; Physical pages $3C-$3F remain ROM-shadowed until SAM_ALLRAM.
        ; Preserve the generated audio stream's packed bytes in ordinary page $28 so
        ; audio can be expanded into page $3D after the all-RAM handoff.
 ; @audit-use {"id":"boot-audio-stream","symbol":"GMC_LZSS_AUDIO_OFFSET"}
        ldx     #GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET ; Load X with GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET.
        lda     ,x                ; Load A with the field addressed by X.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        lda     #AUDIO_STAGE_PAGE ; Load A with AUDIO_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     2,x               ; Load U with the field at X + 2.
        ldd     4,x               ; Load D with the field at X + 4.
        std     BOOT_SRC_END      ; Write D to the exclusive input endpoint.
        ldy     #$A000            ; Load Y with $A000.
copy_staged_audio_stream
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        cmpu    BOOT_SRC_END      ; Compare U with the exclusive input endpoint.
        blo     copy_staged_audio_stream ; Branch if unsigned below to copy_staged_audio_stream.

        ; The indexed plan was saved before the enemy module reclaimed its
        ; relocated source tail; use it now to copy the sparse streams.
        ldx     #SPARSE_COPY_TABLE_RAM ; Load X with SPARSE_COPY_TABLE_RAM.
        lda     #SPARSE_COPY_EARLY_SEGMENT_COUNT ; Load A with SPARSE_COPY_EARLY_SEGMENT_COUNT.
        sta     BOOT_SEGMENTS     ; Write A to the remaining sparse record count.

; Early records select a source and either a direct low-RAM destination or a physical page
; through PAR5. The payload helper consumes the three remaining words.
copy_sparse_segment
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        cmpa    #$FF            ; $FF targets always-mapped low RAM directly
        beq     copy_sparse_destination_ready ; Branch on zero/equality to copy_sparse_destination_ready.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
copy_sparse_destination_ready
        lbsr    copy_sparse_payload ; Copy the remaining six-byte payload descriptor selected by the caller.
        dec     BOOT_SEGMENTS     ; Decrement the remaining sparse record count.
        bne     copy_sparse_segment ; Branch on nonzero/inequality to copy_sparse_segment.
        bra     copy_sparse_early_done ; Continue at copy_sparse_early_done.

; === Subroutine ===
; Name: copy_sparse_payload
; Type: Subroutine
; Category: Bootstrap
; Summary: Copy the remaining six-byte payload descriptor selected by the caller.
; Deep dive: boot-and-bank-mapping
; Arguments: X points at source, destination and nonzero length words. Both windows are mapped.
; Returns: X points at the next descriptor, U and Y reach the payload endpoints.
; Clobbers: A, B, X, Y, U, CC
; Reads: Descriptor words and selected source bytes.
; Writes: Descriptor's destination span.
; Side effects: None
; Invariants: Odd-byte handling precedes the unrolled word copies.
; Other entry points: None
; === End ===
copy_sparse_payload
        ldu     ,x++              ; Read the selected payload's start address.
        ldy     ,x++              ; Read its mapped destination.
        ldd     ,x++              ; Read its size and leave X at the next descriptor.
        pshs    x                 ; Keep the descriptor cursor while X counts remaining payload bytes.
        tfr     d,x               ; Copy D into X.
        andb    #1                ; Mask B with 1.
        beq     copy_sparse_word  ; Branch on zero/equality to copy_sparse_word.
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        leax    -1,x              ; Move X back by 1.
        cmpx    #0                ; Compare X with 0.
        beq     copy_sparse_done  ; Branch on zero/equality to restore the advanced descriptor pointer and return.
copy_sparse_word
        ; Eight-pair unroll keeps loop overhead outside the hot copy path.
        ; The tail handles counts below sixteen bytes and preserves odd sizes.
        cmpx    #16               ; Compare X with 16.
        blo     copy_sparse_tail  ; Branch if unsigned below to copy the remaining short span.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        leax    -16,x             ; Move X back by 16.
        beq     copy_sparse_done  ; Branch on zero/equality to restore the advanced descriptor pointer and return.
        bra     copy_sparse_word  ; Continue at copy_sparse_word.
copy_sparse_tail
        tfr     x,d               ; Copy X into D.
        andb    #1                ; Mask B with 1.
        beq     copy_sparse_tail_word ; Branch on zero/equality to copy_sparse_tail_word.
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        leax    -1,x              ; Move X back by 1.
        cmpx    #0                ; Compare X with 0.
        beq     copy_sparse_done  ; Branch on zero/equality to restore the advanced descriptor pointer and return.
copy_sparse_tail_word
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        leax    -2,x              ; Move X back by 2.
        cmpx    #0                ; Compare X with 0.
        bne     copy_sparse_tail_word ; Branch on nonzero/inequality to copy_sparse_tail_word.
copy_sparse_done
        puls    x                 ; Restore X.
        rts                       ; Return to the caller.
copy_sparse_early_done

        ; Expand all page-bounded FEAT-006 streams while cartridge ROM is
        ; still selected. Each descriptor names one source bank interval and
        ; one physical destination page; no runtime decompression remains.
        lbsr    decompress_gmc_streams ; Expand the early GMC streams while retaining staged audio for later.

        ; Bank 1 contains the current 16 KiB runtime image. Stage its resident
        ; 8 KiB in ordinary RAM while the cartridge remains selected. Physical
        ; pages $3E/$3F are populated only after the all-RAM handoff below.
        lda     #RESIDENT_STAGE_PAGE ; Load A with RESIDENT_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        lda     #1                ; Load A with 1.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        ldx     #$C000            ; Load X with $C000.
        ldy     #$A000            ; Load Y with $A000.
copy_resident
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        ldd     ,x++              ; Read the next Bank 1 resident word.
        std     ,y++              ; Stage it in physical page $21.
        cmpx    #$E000            ; Compare X with $E000.
        blo     copy_resident     ; Branch if unsigned below to copy_resident.

        ; Stage the usable asset window. $FE00-$FFFF remains the forced-RAM/I/O
        ; area and is not cartridge payload.
        lda     #ASSET_STAGE_PAGE ; Load A with ASSET_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldx     #$E000            ; Load X with $E000.
        ldy     #$A000            ; Load Y with $A000.
copy_assets
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        ldd     ,x++              ; Read the next usable Bank 1 asset word.
        std     ,y++              ; Stage it in physical page $22.
        cmpx    #$FE00            ; Compare X with $FE00.
        blo     copy_assets       ; Branch if unsigned below to copy_assets.

        ; Disconnect cartridge ROM, then publish the staged bank-1 bytes to
        ; their runtime pages. The loader executes from always-mapped low RAM.
        lda     #$34              ; Load A with $34.
        sta     SAM_FAST          ; Write A to the SAM fast CPU speed latch.
        sta     SAM_ALLRAM        ; Write A to the SAM all-RAM latch.
        ifne DISK_BOOT
        ldd     #$3E3F            ; Load D with $3E3F.
        std     PAR_EXEC+6        ; Map the selected page through PAR6, the $C000 window.
        endc

        lda     #RESIDENT_STAGE_PAGE ; Load A with RESIDENT_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldx     #$A000            ; Load X with $A000.
        ldy     #$C000            ; Load Y with $C000.

; The SAM mode write has exposed RAM at $C000 and $E000. Keep the staged sources in the PAR5
; window as each permanent image is installed.
copy_staged_resident
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        ldd     ,x++              ; Read a word from the staged resident image.
        std     ,y++              ; Install the word into unshadowed resident RAM.
        cmpx    #$C000            ; Compare X with $C000.
        blo     copy_staged_resident ; Branch if unsigned below to copy_staged_resident.

        lda     #ASSET_STAGE_PAGE ; Load A with ASSET_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldx     #$A000            ; Load X with $A000.
        ldy     #$E000            ; Load Y with $E000.
copy_staged_assets
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        ldd     ,x++              ; Read a word from the staged assets.
        std     ,y++              ; Install it in the permanent $E000 asset window.
        cmpx    #$BE00            ; Compare X with $BE00.
        blo     copy_staged_assets ; Branch if unsigned below to copy_staged_assets.

        lbsr    decompress_staged_audio ; Decode the saved audio stream into its runtime page after all-RAM selection.

; Staged audio consumes the final descriptor. Its return ends the bootstrap ownership of the
; RAM area used later for actor staging.
boot_streams_retired
        ; No descriptor consumer remains; audio_init_impl may reuse overlap.
        lbsr    copy_late_sparse_segments ; Install the auxiliary sparse records deferred until boot scratch retires.

        ; Page $23 retains compressed title/attract data and phase tile patches.
        ; After all-RAM publication, expand it into presentation page $3C.
        lbsr    decompress_attract_surfaces ; Expand the packed Attract surfaces and copy their trailing metadata.
        ifne    HIGHSCORE_TEST_PROFILE
        lbsr    decompress_presentation_atlas ; Expand the high-score test tile atlas from page $3A into $3B.
        endc

        ifeq DISK_BOOT
        clr     DISK_BUILD_FLAG   ; Clear DISK_BUILD_FLAG.
        clr     MENU_SOUND_WAVE   ; Clear MENU_SOUND_WAVE.
        clr     MENU_SOUND_OCTAVE ; Clear MENU_SOUND_OCTAVE.
        clr     MENU_SOUND_MIX    ; Clear MENU_SOUND_MIX.
        lda     #AUDIO_RUNTIME_PAGE ; Load A with AUDIO_RUNTIME_PAGE.
        sta     AUDIO_ACTIVE_PAGE ; Write A to AUDIO_ACTIVE_PAGE.
        endc
        lda     #$A5              ; Load A with $A5.
        sta     BOOT_FLAG         ; Write A to BOOT_FLAG.
        ifne COMPLETE_PROFILE
        ldd     #$3334            ; Load D with $3334.
        std     PAR_EXEC+4        ; Map the selected page through PAR4, the $8000 window.
        lda     #%01101000      ; runtime audio will enable SCS when it writes
        sta     GIME_INIT0        ; Write A to the GIME initialization register.
        clra                      ; Zero A.
        tfr     a,dp              ; Copy A into DP.
boot_runtime_handoff
        ifne DISK_BOOT
        jmp     $C002             ; Transfer control to $C002.
        else
        jmp     GMC_RUNTIME_ENTRY ; Transfer control to GMC_RUNTIME_ENTRY.
        endc
        else
        lda     #$34              ; Load A with $34.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ; Skip the two-byte DK cartridge header when entering the
        ; relocated runtime.
        jmp     $C002             ; Transfer control to $C002.
        endc

; === Subroutine ===
; Name: copy_late_sparse_segments
; Type: Subroutine
; Category: Bootstrap
; Summary: Install the auxiliary sparse records deferred until boot scratch retires.
; Deep dive: boot-and-bank-mapping
; Arguments: Early streams and staged audio have completed.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Late sparse table entries and selected bank payloads.
; Writes: Physical page $24, segment count and mappings.
; Side effects: Restores all-RAM mode before return.
; Invariants: Every late record must use SPARSE_COPY_LATE_SELECTOR.
; Other entry points: None
; === End ===
copy_late_sparse_segments
        ; Execute only from low RAM while briefly restoring GMC ROM
        ; visibility for any auxiliary records delivered by sparse copy.
        lda     #$34              ; Load A with $34.
        sta     SAM_FAST          ; Write A to the SAM fast CPU speed latch.
        ifeq DISK_BOOT
        sta     SAM_CART          ; Write A to the SAM cartridge visibility latch.
        endc
        lda     #SPARSE_COPY_LATE_SEGMENT_COUNT ; Load A with SPARSE_COPY_LATE_SEGMENT_COUNT.
        sta     BOOT_SEGMENTS     ; Write A to the remaining sparse record count.
        tst     BOOT_SEGMENTS     ; Test the remaining sparse record count for zero.
        beq     copy_late_sparse_restore ; Branch on zero/equality to copy_late_sparse_restore.
        ldx     #SPARSE_COPY_TABLE_RAM+SPARSE_COPY_EARLY_SEGMENT_COUNT*SPARSE_COPY_SEGMENT_BYTES ; Load X with SPARSE_COPY_TABLE_RAM+SPARSE_COPY_EARLY_SEGMENT_COUNT*SPARSE_COPY_SEGMENT_BYTES.
copy_late_sparse_segment
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        cmpa    #SPARSE_COPY_LATE_SELECTOR ; Compare A with SPARSE_COPY_LATE_SELECTOR.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
        lda     #AUXILIARY_STAGE_PAGE ; Load A with AUXILIARY_STAGE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        lbsr    copy_sparse_payload ; Copy the remaining six-byte payload descriptor selected by the caller.
        dec     BOOT_SEGMENTS     ; Decrement the remaining sparse record count.
        bne     copy_late_sparse_segment ; Branch on nonzero/inequality to copy_late_sparse_segment.
copy_late_sparse_restore
        ifne DISK_BOOT
        ldd     #$3E3F            ; Load D with $3E3F.
        std     PAR_EXEC+6        ; Map the selected page through PAR6, the $C000 window.
        endc
        lda     #$34              ; Load A with $34.
        sta     SAM_FAST          ; Write A to the SAM fast CPU speed latch.
        sta     SAM_ALLRAM        ; Write A to the SAM all-RAM latch.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: decompress_gmc_streams
; Type: Subroutine
; Category: Compression
; Summary: Expand the early GMC streams while retaining staged audio for later.
; Deep dive: boot-and-bank-mapping
; Arguments: The relocated descriptor table and cartridge windows are available.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Generated descriptors and packed source bytes.
; Writes: Early stream destinations and decoder scratch.
; Side effects: Temporarily replaces the audio descriptor bank byte with an end marker and restores it.
; Invariants: The audio descriptor is final in the generated list.
; Other entry points: None
; === End ===
decompress_gmc_streams
        ldx     #GMC_LZSS_TABLE_RAM ; Load X with GMC_LZSS_TABLE_RAM.
 ; @audit-use {"id":"boot-audio-stream","symbol":"GMC_LZSS_AUDIO_OFFSET"}
        lda     GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET ; Load A with GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET.
        pshs    a                 ; Stack A.
        lda     #$FF              ; Load A with $FF.
 ; @audit-use {"id":"boot-audio-stream","symbol":"GMC_LZSS_AUDIO_OFFSET"}
        sta     GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET ; Write A to GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET.
        lda     #GMC_LZSS_STREAM_COUNT-1 ; Load A with GMC_LZSS_STREAM_COUNT-1.
        sta     BOOT_STREAMS      ; Write A to the remaining descriptor count.
        lbsr    dgs_descriptor    ; Pick and map a stream and prepare its decoder endpoints.
        puls    a                 ; Restore A.
 ; @audit-use {"id":"boot-audio-stream","symbol":"GMC_LZSS_AUDIO_OFFSET"}
        sta     GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET ; Write A to GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: decompress_staged_audio
; Type: Subroutine
; Category: Compression
; Summary: Decode the saved audio stream into its runtime page after all-RAM selection.
; Deep dive: boot-and-bank-mapping
; Arguments: Physical AUDIO_STAGE_PAGE holds the packed stream.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Staged audio and its descriptor.
; Writes: Audio runtime, descriptor source endpoints and decoder scratch.
; Side effects: Maps the packed bytes through PAR4 and tail-enters dgs_descriptor.
; Invariants: This is the last consumer of the boot descriptor workspace.
; Other entry points: None
; === End ===
decompress_staged_audio
        lda     #AUDIO_STAGE_PAGE ; Load A with AUDIO_STAGE_PAGE.
        sta     PAR_EXEC+4        ; Map the selected page through PAR4, the $8000 window.
 ; @audit-use {"id":"boot-audio-stream","symbol":"GMC_LZSS_AUDIO_OFFSET"}
        ldx     #GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET ; Load X with GMC_LZSS_TABLE_RAM+GMC_LZSS_AUDIO_OFFSET.
        ldd     #$8000            ; Load D with $8000.
        std     2,x               ; Write D to the field at X + 2.
        addd    10,x              ; Add to D: the field at X + 10.
        std     4,x               ; Write D to the field at X + 4.
        lda     #1                ; Load A with 1.
        sta     BOOT_STREAMS      ; Write A to the remaining descriptor count.

; === Subroutine ===
; Name: dgs_descriptor
; Type: Subroutine
; Category: Compression
; Summary: Pick and map a stream and prepare its decoder endpoints.
; Deep dive: boot-and-bank-mapping
; Arguments: X = current descriptor, BOOT_STREAMS = number remaining, DP = $02.
; Returns: Returns at the verified terminator or transfers to loader_fail.
; Clobbers: A, B, X, Y, U, CC
; Reads: Descriptor bank, page and endpoint words.
; Writes: PAR5, decoder endpoints, next descriptor pointer and expanded bytes.
; Side effects: Selects a source bank before entering the shared token loop.
; Invariants: The stream count and final $FF table marker must agree.
; Other entry points: None
; === End ===
dgs_descriptor
        tst     BOOT_STREAMS      ; Test the remaining descriptor count for zero.
        lbeq    dgs_terminator    ; Branch on zero/equality to validate the descriptor terminator.
        lda     ,x                ; Read the descriptor's source bank byte.
        cmpa    #$FF              ; Compare A with $FF.
        lbeq    loader_fail       ; Branch on zero/equality to halt the boot with proof cleared.
        ifne DISK_BOOT
        jsr     DISK_SELECT_BANK  ; Call DISK_SELECT_BANK.
        else
        sta     GMC_BANK          ; Write A to the GMC source bank register.
        endc
        lda     1,x               ; Read its physical destination page.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     2,x               ; Load the packed stream's first byte address.
        ldd     4,x               ; Read the packed stream's exclusive upper address.
        std     BOOT_SRC_END      ; Write D to the exclusive input endpoint.
        ldy     6,x               ; Load the output's first byte address.
        ldd     8,x               ; Read the output's exclusive upper address.
        std     BOOT_DEST_END     ; Write D to the exclusive output endpoint.
        leax    GMC_LZSS_DESCRIPTOR_BYTES,x ; Point X at GMC_LZSS_DESCRIPTOR_BYTES,x.
        stx     BOOT_DESC_PTR     ; Write X to the next descriptor pointer.
        include "gmc_lzss_decode.inc"

; The decoder has reached the exact destination end. Check source exhaustion separately
; before taking the next descriptor or accepting its terminator.
dgs_stream_done
        cmpu    BOOT_SRC_END      ; Reject trailing or over-consumed compressed input.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
        ldx     BOOT_DESC_PTR     ; Load X with the next descriptor pointer.
        dec     BOOT_STREAMS      ; Decrement the remaining descriptor count.
        lbra    dgs_descriptor    ; Continue at dgs_descriptor.
dgs_terminator
        lda     ,x                ; Load A with the field addressed by X.
        cmpa    #$FF              ; Compare A with $FF.
        lbne    loader_fail       ; Branch on nonzero/inequality to halt the boot with proof cleared.
        rts                       ; Return to the caller.

; === Subroutine ===
; Name: decompress_attract_surfaces
; Type: Subroutine
; Category: Compression
; Summary: Expand the packed Attract surfaces and copy their trailing metadata.
; Deep dive: boot-and-bank-mapping
; Arguments: The generated Attract bundle page is installed.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Generated LZSS bundle and metadata.
; Writes: Page $3C, PAR4/PAR5 and decoder scratch.
; Side effects: None
; Invariants: The trusted stream ends exactly at logical $9F80 before 48 raw metadata bytes.
; Other entry points: None
; === End ===
decompress_attract_surfaces
        lda     #$3C              ; Load A with $3C.
        sta     PAR_EXEC+4        ; Map the selected page through PAR4, the $8000 window.
        lda     #PRESENTATION_ATTRACT_BUNDLE_PAGE ; Load A with PRESENTATION_ATTRACT_BUNDLE_PAGE.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     #PRESENTATION_ATTRACT_BUNDLE_ADDRESS ; Load U with PRESENTATION_ATTRACT_BUNDLE_ADDRESS.
        ldy     #$8000            ; Load Y with $8000.
das_flags
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     BOOT_LZ_FLAGS     ; Write A to the packed token flags.
        lda     #8                ; Load A with 8.
        sta     BOOT_LZ_BITS      ; Write A to the remaining flags in this group.
das_token
        lsr     BOOT_LZ_FLAGS     ; Shift the packed token flags right through carry.
        bcc     das_match         ; Branch if carry is clear to das_match.
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        bra     das_next          ; Continue at das_next.

; For this generated boot stream, a big-endian token carries the match distance in the upper
; 12 bits and length minus three in the lower four. Copies may overlap as output becomes new
; history.
das_match
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        pshs    b                 ; Stack B.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        std     BOOT_LZ_OFFSET    ; Write D to the match distance.
        tfr     y,d               ; Copy Y into D.
        subd    BOOT_LZ_OFFSET    ; Subtract from D: the match distance.
        tfr     d,x               ; Copy D into X.
        puls    b                 ; Restore B.
        andb    #$0F              ; Mask B with $0F.
        addb    #3                ; Add to B: 3.
das_match_byte
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        decb                      ; Decrement B.
        bne     das_match_byte    ; Branch on nonzero/inequality to das_match_byte.
das_next
        cmpy    #$9F80          ; twenty-one surfaces per phase, three phases
        beq     das_done          ; Branch on zero/equality to das_done.
        dec     BOOT_LZ_BITS      ; Decrement the remaining flags in this group.
        bne     das_token         ; Branch on nonzero/inequality to das_token.
        bra     das_flags         ; Continue at das_flags.
das_done
        ldb     #48            ; twenty-one destinations and three phase pointers
das_metadata_byte
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        decb                      ; Decrement B.
        bne     das_metadata_byte ; Branch on nonzero/inequality to das_metadata_byte.
        rts                       ; Return to the caller.

        ifne    HIGHSCORE_TEST_PROFILE

; === Subroutine ===
; Name: decompress_presentation_atlas
; Type: Subroutine
; Category: Compression
; Summary: Expand the high-score test tile atlas from page $3A into $3B.
; Deep dive: boot-and-bank-mapping
; Arguments: The generated high-score test atlas is installed.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Compressed atlas and generated expanded size.
; Writes: Page $3B, PAR4/PAR5 and decoder scratch.
; Side effects: None
; Invariants: The trusted stream produces the exact generated atlas size.
; Other entry points: None
; === End ===
decompress_presentation_atlas
        ; Read the compressed atlas from page $3A through PAR4, and expand
        ; it into page $3B through PAR5. Runtime tile reads use the latter
        ; page at the atlas offset $2000.
        lda     #PRESENTATION_COLD_PAGE ; Load A with PRESENTATION_COLD_PAGE.
        sta     PAR_EXEC+4        ; Map the selected page through PAR4, the $8000 window.
        lda     #PRESENTATION_COLD_PAGE+1 ; Load A with PRESENTATION_COLD_PAGE+1.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     #$8000+PRESENTATION_TILE_ATLAS_SOURCE_OFFSET ; Load U with $8000+PRESENTATION_TILE_ATLAS_SOURCE_OFFSET.
        ldy     #$A000            ; Load Y with $A000.
dpa_flags
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     BOOT_LZ_FLAGS     ; Write A to the packed token flags.
        lda     #8                ; Load A with 8.
        sta     BOOT_LZ_BITS      ; Write A to the remaining flags in this group.
dpa_token
        lsr     BOOT_LZ_FLAGS     ; Shift the packed token flags right through carry.
        bcc     dpa_match         ; Branch if carry is clear to dpa_match.
        lda     ,u+               ; Load A with the field at U and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        bra     dpa_next          ; Continue at dpa_next.

; This high-score test variant uses the same packed distance and length split, with the
; generated expanded atlas size as its completion limit.
dpa_match
        ldd     ,u++              ; Load D with the field at U and advance the pointer.
        pshs    b                 ; Stack B.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        lsra                      ; Shift the high byte right, sending its low bit into carry.
        rorb                      ; Rotate carry into B to complete one 16-bit right shift.
        std     BOOT_LZ_OFFSET    ; Write D to the match distance.
        tfr     y,d               ; Copy Y into D.
        subd    BOOT_LZ_OFFSET    ; Subtract from D: the match distance.
        tfr     d,x               ; Copy D into X.
        puls    b                 ; Restore B.
        andb    #$0F              ; Mask B with $0F.
        addb    #3                ; Add to B: 3.
dpa_match_byte
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        decb                      ; Decrement B.
        bne     dpa_match_byte    ; Branch on nonzero/inequality to dpa_match_byte.
dpa_next
        cmpy    #$A000+PRESENTATION_TILE_ATLAS_EXPANDED_BYTES ; Compare Y with $A000+PRESENTATION_TILE_ATLAS_EXPANDED_BYTES.
        beq     dpa_done          ; Branch on zero/equality to dpa_done.
        dec     BOOT_LZ_BITS      ; Decrement the remaining flags in this group.
        bne     dpa_token         ; Branch on nonzero/inequality to dpa_token.
        bra     dpa_flags         ; Continue at dpa_flags.
dpa_done
        rts                       ; Return to the caller.
        endc

; === Subroutine ===
; Name: loader_fail
; Type: Subroutine
; Category: Bootstrap
; Summary: Latch a failed boot proof and halt in place.
; Deep dive: boot-and-bank-mapping
; Arguments: None
; Returns: Does not return.
; Clobbers: CC
; Reads: None
; Writes: BOOT_PROOF.
; Side effects: Prevents transfer to a partially installed runtime.
; Invariants: Uses the same absolute scratch address at either loader location.
; Other entry points: None
; === End ===
loader_fail
        clr     BOOT_PROOF        ; Clear the bank selection proof byte.
        bra     loader_fail       ; Continue at loader_fail.

; === Subroutine ===
; Name: synthesize_perimeter_reset
; Type: Subroutine
; Category: Bootstrap
; Summary: Compile framebuffer writes for the authored White perimeter pixels into a RAM routine.
; Deep dive: boot-and-bank-mapping
; Arguments: Bank 1 exposes the perimeter screen map and tile atlas.
; Returns: None
; Clobbers: A, B, X, Y, U, CC
; Reads: Authored map, atlas and current tile cursor.
; Writes: Page $20 native reset program, PAR5 and boot tile scratch.
; Side effects: Appends an RTS and checks the final address against $C000.
; Invariants: Visits 92 unique perimeter cells and emits destination addresses for the gameplay framebuffer window.
; Other entry points: None
; === End ===
synthesize_perimeter_reset
        lda     #$20              ; Load A with $20.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     #$A000            ; Load U with $A000.
        clr     BOOT_BOX          ; Clear the perimeter cell index.

; Walk clockwise from the middle of the top edge. Corner ownership and the split top run keep
; all 92 boundary cells unique.
spr_box
        lda     BOOT_BOX          ; Load A with the perimeter cell index.
        cmpa    #12               ; Compare A with 12.
        blo     spr_top           ; Branch if unsigned below to spr_top.
        cmpa    #35               ; Compare A with 35.
        blo     spr_right         ; Branch if unsigned below to spr_right.
        cmpa    #58               ; Compare A with 58.
        blo     spr_bottom        ; Branch if unsigned below to spr_bottom.
        cmpa    #80               ; Compare A with 80.
        blo     spr_left          ; Branch if unsigned below to spr_left.
        suba    #80               ; Subtract from A: 80.
        sta     BOOT_CELL_X       ; Write A to the perimeter cell X coordinate.
        clr     BOOT_CELL_Y       ; Clear the perimeter cell Y coordinate.
        bra     spr_cell          ; Continue at spr_cell.
spr_top
        adda    #12               ; Add to A: 12.
        sta     BOOT_CELL_X       ; Write A to the perimeter cell X coordinate.
        clr     BOOT_CELL_Y       ; Clear the perimeter cell Y coordinate.
        bra     spr_cell          ; Continue at spr_cell.
spr_right
        lda     #23               ; Load A with 23.
        sta     BOOT_CELL_X       ; Write A to the perimeter cell X coordinate.
        lda     BOOT_BOX          ; Load A with the perimeter cell index.
        suba    #11               ; Subtract from A: 11.
        sta     BOOT_CELL_Y       ; Write A to the perimeter cell Y coordinate.
        bra     spr_cell          ; Continue at spr_cell.
spr_bottom
        lda     #57               ; Load A with 57.
        suba    BOOT_BOX          ; Subtract from A: the perimeter cell index.
        sta     BOOT_CELL_X       ; Write A to the perimeter cell X coordinate.
        lda     #23               ; Load A with 23.
        sta     BOOT_CELL_Y       ; Write A to the perimeter cell Y coordinate.
        bra     spr_cell          ; Continue at spr_cell.
spr_left
        clr     BOOT_CELL_X       ; Clear the perimeter cell X coordinate.
        lda     #80               ; Load A with 80.
        suba    BOOT_BOX          ; Subtract from A: the perimeter cell index.
        sta     BOOT_CELL_Y       ; Write A to the perimeter cell Y coordinate.
spr_cell
        ; D = screen-map index y*40+x+8; PAR7 retains the authored assets.
        lda     BOOT_CELL_Y       ; Load A with the perimeter cell Y coordinate.
        ldb     #40               ; Load B with 40.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        addb    BOOT_CELL_X       ; Add to B: the perimeter cell X coordinate.
        adca    #0                ; Add carry and the operand to A: 0.
        addb    #8                ; Add to B: 8.
        adca    #0                ; Add carry and the operand to A: 0.
        ldx     #PERIMETER_SCREEN_MAP ; Load X with PERIMETER_SCREEN_MAP.
        leax    d,x               ; Point X at d,x.
        ldb     ,x                ; Fetch the tile identifier from the authored screen map.
        clra                      ; Zero A.
        lslb                      ; Shift B left through carry.
        rola                      ; Shift A left through carry.
        lslb                      ; Shift B left through carry.
        rola                      ; Shift A left through carry.
        lslb                      ; Shift B left through carry.
        rola                      ; Shift A left through carry.
        lslb                      ; Shift B left through carry.
        rola                      ; Shift A left through carry.
        lslb                      ; Shift B left through carry.
        rola                      ; Shift A left through carry.
        ldx     #PERIMETER_SCREEN_TILES ; Load X with PERIMETER_SCREEN_TILES.
        leay    d,x               ; Point Y at d,x.
        sty     BOOT_TILE_PTR     ; Write Y to the current tile source pointer.

        ; BOOT_DEST = $2000 + ((y*8)*160) + ((x+8)*4).
        ; y*5 shifted into D's high byte is y*5*256 = y*8*160.
        lda     BOOT_CELL_Y       ; Load A with the perimeter cell Y coordinate.
        ldb     #5                ; Load B with 5.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        tfr     b,a               ; Copy B into A.
        clrb                      ; Zero B.
        addd    #$2000            ; Add to D: $2000.
        std     BOOT_DEST         ; Write D to the framebuffer output address.
        lda     BOOT_CELL_X       ; Load A with the perimeter cell X coordinate.
        adda    #8                ; Add to A: 8.
        ldb     #4                ; Load B with 4.
        mul                       ; Multiply A by B to form the 16-bit offset in D.
        addd    BOOT_DEST         ; Add to D: the framebuffer output address.
        std     BOOT_DEST         ; Write D to the framebuffer output address.
        ldy     BOOT_TILE_PTR     ; Load Y with the current tile source pointer.
        lda     #8                ; Load A with 8.
        sta     BOOT_ROW          ; Write A to the remaining tile rasters.
spr_row
        lda     #4                ; Load A with 4.
        sta     BOOT_COL          ; Write A to the remaining packed bytes in the current raster.
spr_byte
        lda     ,y+               ; Load A with the field at Y and advance the pointer.
        bsr     spr_byte_changed  ; Classify a packed tile byte for native perimeter restoration.
        bne     spr_advance_one   ; Skip emission when neither authored pixel uses White pen 6.
        pshs    b               ; retain first changed byte while peeking
        lda     BOOT_COL          ; Load A with the remaining packed bytes in the current raster.
        cmpa    #1                ; Compare A with 1.
        beq     spr_single        ; Branch on zero/equality to spr_single.
        lda     ,y                ; Load A with the field addressed by Y.
        bsr     spr_byte_changed  ; Classify a packed tile byte for native perimeter restoration.
        bne     spr_single        ; Branch on nonzero/inequality to spr_single.
        ; Two adjacent changed bytes use LDD #value16 / STD address.
        lda     #$CC              ; Load A with $CC.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        puls    a                 ; Restore A.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        stb     ,u+               ; Write B to the field at U and advance the pointer.
        lda     #$FD              ; Load A with $FD.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        ldd     BOOT_DEST         ; Load D with the framebuffer output address.
        std     ,u++              ; Write D to the field at U and advance the pointer.
        leay    1,y               ; Point Y at the field at Y + 1.
        addd    #2                ; Add to D: 2.
        std     BOOT_DEST         ; Write D to the framebuffer output address.
        dec     BOOT_COL          ; Decrement the remaining packed bytes in the current raster.
        dec     BOOT_COL          ; Decrement the remaining packed bytes in the current raster.
        bne     spr_byte          ; Branch on nonzero/inequality to spr_byte.
        bra     spr_next_row      ; Continue at spr_next_row.

; Emit LDA immediate and STA extended for one changed byte. The emitted operand is the
; authored pixel pair, followed by the runtime framebuffer destination.
spr_single
        lda     #$86              ; Use the 6809 opcode for LDA immediate.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        puls    a                 ; Restore A.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        lda     #$B7              ; Use the 6809 opcode for STA extended.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        ldd     BOOT_DEST         ; Load D with the framebuffer output address.
        std     ,u++              ; Write D to the field at U and advance the pointer.
spr_advance_one
        ldd     BOOT_DEST         ; Load D with the framebuffer output address.
        addd    #1                ; Add to D: 1.
        std     BOOT_DEST         ; Write D to the framebuffer output address.
        dec     BOOT_COL          ; Decrement the remaining packed bytes in the current raster.
        bne     spr_byte          ; Branch on nonzero/inequality to spr_byte.
spr_next_row
        ldd     BOOT_DEST         ; Load D with the framebuffer output address.
        addd    #156              ; Add to D: 156.
        std     BOOT_DEST         ; Write D to the framebuffer output address.
        dec     BOOT_ROW          ; Decrement the remaining tile rasters.
        bne     spr_row           ; Branch on nonzero/inequality to spr_row.
        inc     BOOT_BOX          ; Increment the perimeter cell index.
        lda     BOOT_BOX          ; Load A with the perimeter cell index.
        cmpa    #92               ; Compare A with 92.
        lblo    spr_box           ; Branch if unsigned below to spr_box.
        lda     #$39              ; Load A with $39.
        sta     ,u+               ; Write A to the field at U and advance the pointer.
        cmpu    #$C000            ; Compare U with $C000.
        lbhi    loader_fail       ; Branch if unsigned above to halt the boot with proof cleared.
        rts                       ; Return to the caller.

; A = packed tile byte. Return Z=1 when either nibble uses authored White 6;
; B retains the original byte for native-program emission.

; === Subroutine ===
; Name: spr_byte_changed
; Type: Subroutine
; Category: Bootstrap
; Summary: Classify a packed tile byte for native perimeter restoration.
; Deep dive: boot-and-bank-mapping
; Arguments: A = two authored pixel nibbles.
; Returns: Z = 1 when either nibble is White pen 6. B retains the original packed byte.
; Clobbers: A, B, CC
; Reads: None
; Writes: None
; Side effects: None
; Invariants: The caller retains both pixel nibbles when it emits a write.
; Other entry points: None
; === End ===
spr_byte_changed
        tfr     a,b               ; Copy A into B.
        anda    #$F0              ; Mask A with $F0.
        cmpa    #$60              ; Compare A with $60.
        beq     spr_byte_changed_done ; Branch on zero/equality to spr_byte_changed_done.
        tfr     b,a               ; Copy B into A.
        anda    #$0F              ; Mask A with $0F.
        cmpa    #$06              ; Compare A with $06.
spr_byte_changed_done
        rts                       ; Return to the caller.

        ifne    HIGHSCORE_TEST_PROFILE

; === Table ===
; Name: sparse_copy_table_start
; Type: Table
; Category: Bootstrap
; Summary: High-score test boundary identifying the generated sparse transfer plan.
; Deep dive: boot-and-bank-mapping
; Reads: Bootstrap sparse-table copier via sparse_copy_table.
; Writes: Build-generated include.
; Side effects: None
; Invariants: The matching end boundary encloses the generated plan.
; === End ===
sparse_copy_table_start
        endc
        include "ladybug-sparse-loader.inc"
GMC_LZSS_STREAM_TABLE_BYTES equ gmc_lzss_stream_end-gmc_lzss_stream_table+1
        ifne    HIGHSCORE_TEST_PROFILE
sparse_copy_table_end
        endc
        include "ladybug-perimeter-boot.inc"
loader_end

        ifne COMPLETE_PROFILE
        setdp   $00

; === Subroutine ===
; Name: boot_loading_video
; Type: Subroutine
; Category: Loading
; Summary: Prepare framebuffer A and install the temporary Loading display interrupt.
; Deep dive: boot-and-bank-mapping
; Arguments: Complete profile, video blanked by boot_entry.
; Returns: Returns after the first VBORD and enables IRQ.
; Clobbers: A, B, X, Y, U, DP, CC
; Reads: Generated logo spans, palette and dot rasters.
; Writes: Framebuffer A, GIME setup, temporary IRQ code and loading state.
; Side effects: Disables legacy PIA interrupts and unblanks at VBORD.
; Invariants: All Loading pixels are in place before the first unblank.
; Other entry points: None
; === End ===
boot_loading_video
        ; Disable and acknowledge legacy PIA interrupts before enabling VBORD.
        clr     $FF01             ; Clear $FF01.
        clr     $FF03             ; Clear $FF03.
        clr     $FF21             ; Clear $FF21.
        clr     $FF23             ; Clear $FF23.
        lda     $FF00             ; Load A with $FF00.
        lda     $FF02             ; Load A with $FF02.
        lda     $FF20             ; Load A with $FF20.
        lda     $FF22             ; Load A with $FF22.
        clr     GIME_FIRQEN       ; Clear the GIME FIRQ mask register.

        lda     #$80              ; Load A with $80.
        sta     GIME_VMODE        ; Write A to GIME_VMODE.
        ldd     #$C000            ; Load D with $C000.
boot_loading_scanout
        std     GIME_VOFF1        ; Write D to the display base high byte.
        clr     GIME_HOFF         ; Clear the GIME horizontal offset register.
        ldd     #$3031            ; Load D with $3031.
        std     PAR_EXEC+1        ; Map the selected page through PAR1, the $2000 window.
        ldd     #$3233            ; Load D with $3233.
        std     PAR_EXEC+3        ; Map the selected page through PAR3, the $6000 window.
        ldx     #boot_loading_palette ; Load X with boot_loading_palette.
        ldy     #PAL_BASE         ; Load Y with PAL_BASE.
boot_loading_palette_copy
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        cmpy    #PAL_BASE+16      ; Compare Y with PAL_BASE+16.
        blo     boot_loading_palette_copy ; Branch if unsigned below to boot_loading_palette_copy.

        ldx     #$2000            ; Load X with $2000.
        ldd     #0                ; Load D with 0.
boot_loading_clear
        std     ,x++              ; Fill the next pixel pair of bytes with zero.
        cmpx    #$9800            ; Compare X with $9800.
        blo     boot_loading_clear ; Branch if unsigned below to boot_loading_clear.
        lbsr    boot_loading_decode ; Expand the Loading span stream into temporary page $21 before resident staging.
        ldx     #$A000            ; Load X with $A000.

; A Loading span is a nonzero word count, a destination address and that many pixel words. A
; zero count ends the stream.
boot_loading_span
        lda     ,x+             ; word count, then destination and pixel words
        beq     boot_loading_install_irq ; Branch on zero/equality to install the temporary IRQ after the last span.
        ldy     ,x++              ; Load Y with the field at X and advance the pointer.
        pshs    a                 ; Stack A.
boot_loading_span_word
        ldd     ,x++              ; Load D with the field at X and advance the pointer.
        std     ,y++              ; Write D to the field at Y and advance the pointer.
        dec     ,s                ; Decrement the field addressed by S.
        bne     boot_loading_span_word ; Branch on nonzero/inequality to boot_loading_span_word.
        leas    1,s               ; Discard 1 stack bytes.
        bra     boot_loading_span ; Continue at boot_loading_span.

boot_loading_install_irq
        ldd     boot_loading_dot ; one byte for each dot raster row
        std     BOOT_LOADING_DOT  ; Write D to the two dot raster bytes.
        ldx     #boot_loading_irq ; Load X with boot_loading_irq.
        ldy     #BOOT_LOADING_IRQ ; Load Y with BOOT_LOADING_IRQ.
boot_loading_irq_copy
        lda     ,x+               ; Load A with the field at X and advance the pointer.
        sta     ,y+               ; Write A to the field at Y and advance the pointer.
        cmpx    #boot_loading_irq_end ; Compare X with boot_loading_irq_end.
        blo     boot_loading_irq_copy ; Branch if unsigned below to boot_loading_irq_copy.
        ldd     #$000F          ; runtime IRQ readiness and initial 15-frame count
        std     BOOT_LOADING_READY ; Write D to the runtime IRQ readiness flag.
        clr     BOOT_LOADING_OFFSET ; Clear the next dot offset.
        ldd     #$7EFE          ; JMP $FE00
        std     JT_IRQ            ; Write D to JT_IRQ.
        clr     JT_IRQ+2          ; Clear JT_IRQ+2.
        clra                      ; Zero A.
        tfr     a,dp              ; Copy A into DP.
        clrb                      ; Zero B.
        std     <$B0            ; PRES_TIMER starts at actor phase zero
        lda     #3              ; PRES_HOLD_HYDRATE
        sta     <$D4              ; Write A to $D4.
        lda     #$FF              ; Load A with $FF.
        sta     <$A6            ; ensure first Attract load initializes its menu
        sta     <BOOT_LOADING_OWNER ; Write A to BOOT_LOADING_OWNER.

        lda     #8                ; Load A with 8.
        sta     GIME_IRQEN        ; Write A to the GIME IRQ mask/status register.
        lda     GIME_IRQEN        ; Load A with the GIME IRQ mask/status register.
boot_loading_wait_vbord
        lda     GIME_IRQEN        ; Load A with the GIME IRQ mask/status register.
        bita    #8                ; Test A against 8.
        beq     boot_loading_wait_vbord ; Branch on zero/equality to boot_loading_wait_vbord.
        lda     #$1E              ; Load A with $1E.
boot_loading_unblank
        sta     GIME_VRES         ; Apply the active video resolution at vertical border.
        andcc   #$EF              ; Enable IRQ by clearing the I mask bit.
        rts                       ; Return to the caller.

; Copied verbatim to $FE00. Internal branches are position independent.

; === Subroutine ===
; Name: boot_loading_irq
; Type: Subroutine
; Category: Loading
; Summary: Acknowledge VBORD during boot and animate the dots until Attract first commits B.
; Deep dive: boot-and-bank-mapping
; Arguments: IRQ entered via JT_IRQ with the image copied to $FE00.
; Returns: RTI restores the interrupted register frame.
; Clobbers: None on return.
; Reads: Loading counters, readiness and FRONT identity.
; Writes: Loading dots, counters and borrowed PAR2/PAR3.
; Side effects: Delegates normal publication to FB_MODULE_IRQ only after readiness.
; Invariants: Dot painting stops once B is FRONT and borrowed PAR registers are restored.
; Other entry points: None
; === End ===
boot_loading_irq
        tst     BOOT_LOADING_READY ; Test the runtime IRQ readiness flag for zero.
        beq     boot_loading_ack  ; Branch on zero/equality to acknowledge VBORD without calling resident code.
        jsr     FB_MODULE_IRQ   ; acknowledges VBORD and commits PENDING
        tst     <$8F            ; FRONT becomes B at the first Attract commit
        bne     boot_loading_irq_done ; Branch on nonzero/inequality to return from this temporary IRQ.
        bra     boot_loading_tick ; Continue at boot_loading_tick.
boot_loading_ack
        lda     GIME_IRQEN        ; Load A with the GIME IRQ mask/status register.
boot_loading_tick
        dec     BOOT_LOADING_TICKS ; Decrement the dot update countdown.
        bne     boot_loading_irq_done ; Branch on nonzero/inequality to return from this temporary IRQ.
        lda     #15               ; Load A with 15.
        sta     BOOT_LOADING_TICKS ; Write A to the dot update countdown.

; Map the two framebuffer A pages covering the dots only during the update. The positive
; horizontal step is four bytes per dot.
boot_loading_irq_save_pars
        ldd     PAR_EXEC+2        ; Load D with PAR2, the $4000 window.
        pshs    d                 ; Stack D.
        ldd     #$3132            ; Load D with $3132.
        std     PAR_EXEC+2        ; Map the selected page through PAR2, the $4000 window.
        ldx     #$5F61            ; Load X with $5F61.
        ldb     BOOT_LOADING_OFFSET ; Load B with the next dot offset.
        cmpb    #28               ; Compare B with 28.
        beq     boot_loading_dots_clear ; Branch on zero/equality to erase the seven accumulated dots.
        abx                       ; Add unsigned B to the base pointer in X.
        addb    #4                ; Add to B: 4.
        stb     BOOT_LOADING_OFFSET ; Write B to the next dot offset.
        ldd     BOOT_LOADING_DOT  ; Load D with the two dot raster bytes.
boot_loading_dot_store
        sta     ,x                ; Write A to the field addressed by X.
boot_loading_dot_store_bottom
        stb     160,x             ; Write B to the field at X + 160.
        bra     boot_loading_dots_done ; Continue at boot_loading_dots_done.
boot_loading_dots_clear
        clr     BOOT_LOADING_OFFSET ; Clear the next dot offset.
        clra                      ; Zero A.
boot_loading_dot_clear
        sta     ,x                ; Write A to the field addressed by X.
boot_loading_dot_clear_bottom
        sta     160,x             ; Write A to the field at X + 160.
        leax    4,x               ; Point X at the field at X + 4.
        cmpx    #$5F7D            ; Compare X with $5F7D.
        blo     boot_loading_dot_clear ; Branch if unsigned below to boot_loading_dot_clear.
boot_loading_dots_done
        puls    d                 ; Restore D.
boot_loading_irq_restore_pars
        std     PAR_EXEC+2        ; Map the selected page through PAR2, the $4000 window.
boot_loading_irq_done
        rti                       ; Return through the CPU's stacked interrupt frame.

        zmb BOOT_LOADING_HYDRATE-BOOT_LOADING_IRQ-(*-boot_loading_irq)

; Before the first commit, schedule B as FRONT and return to the runtime. The later call
; installs the normal IRQ vector and releases the cold Attract hold.

; === Subroutine ===
; Name: boot_loading_hydrate
; Type: Subroutine
; Category: Loading
; Summary: Request the first Attract commit on B, then retire the Loading IRQ after the A pass.
; Deep dive: boot-and-bank-mapping
; Arguments: Resident startup invokes the installed $FE60 entry.
; Returns: Returns after requesting B or tail-transfers to normal Attract publication.
; Clobbers: A, B, X, Y, U, CC
; Reads: FRONT identity and presentation state.
; Writes: BACK and pending state, IRQ vector and hydration flags.
; Side effects: Switches JT_IRQ to the normal runtime handler when Loading retires.
; Invariants: The authored Loading A stays visible through the first B commit.
; Other entry points: None
; === End ===
boot_loading_hydrate
        tst     <$8F            ; A is still FRONT until the first commit
        bne     boot_loading_hydrate_done ; Branch on nonzero/inequality to boot_loading_hydrate_done.
        clr     <$90            ; prepare the next pass with A mapped
        clra                    ; PRESENTATION_MAP_ATTRACT
        jsr     GMC_ATTRACT_RESTART ; Call GMC_ATTRACT_RESTART.
        orcc    #$10              ; Mask IRQ while updating interrupt-owned state.
        lda     #1                ; Load A with 1.
        sta     <$90            ; publish B before rendering the A pass
        sta     <$91              ; Write A to $91.
        andcc   #$EF              ; Enable IRQ by clearing the I mask bit.
        rts                       ; Return to the caller.
boot_loading_hydrate_done
        orcc    #$10              ; Mask IRQ while updating interrupt-owned state.
        ldd     #GMC_RUNTIME_IRQ  ; Load D with GMC_RUNTIME_IRQ.
        std     JT_IRQ+1          ; Write D to JT_IRQ+1.
        clr     <BOOT_LOADING_OWNER ; Clear BOOT_LOADING_OWNER.
        clr     <$D4              ; Clear $D4.
        clr     <$98              ; Clear $98.
        jmp     GMC_ATTRACT_PUBLISH ; Transfer control to GMC_ATTRACT_PUBLISH.
boot_loading_irq_end
        ifgt (boot_loading_irq_end-boot_loading_irq)-(BOOT_LOADING_READY-BOOT_LOADING_IRQ)
        error "loading IRQ or hydration code overlaps loading state"
        endc

; Early reuse of the existing ROM decoder before the loader is relocated.
; A one-stream completion points at the existing $FF terminator and returns.

; === Subroutine ===
; Name: boot_loading_decode
; Type: Subroutine
; Category: Compression
; Summary: Expand the Loading span stream into temporary page $21 before resident staging.
; Deep dive: boot-and-bank-mapping
; Arguments: Bank 0 active with generated Loading source and size symbols.
; Returns: A = 0 and DP = $00 after one verified stream.
; Clobbers: A, B, X, Y, U, CC
; Reads: Packed logo span stream and generated end marker.
; Writes: Page $21, PAR5 and decoder scratch.
; Side effects: Calls the same decoder in ROM before loader relocation.
; Invariants: The one-stream completion points directly to the existing $FF table terminator.
; Other entry points: None
; === End ===
boot_loading_decode
        lda     #2                ; Load A with 2.
        tfr     a,dp              ; Copy A into DP.
        setdp   $02
        lda     #$21              ; Load A with $21.
        sta     PAR_EXEC+5        ; Map the selected page through PAR5, the $A000 window.
        ldu     #GMC_LOADING_SPANS ; Load U with GMC_LOADING_SPANS.
        ldd     #GMC_LOADING_SOURCE_END ; Load D with GMC_LOADING_SOURCE_END.
        std     BOOT_SRC_END      ; Write D to the exclusive input endpoint.
        ldy     #$A000            ; Load Y with $A000.
        ldd     #GMC_LOADING_DEST_END ; Load D with GMC_LOADING_DEST_END.
        std     BOOT_DEST_END     ; Write D to the exclusive output endpoint.
        ldx     #gmc_lzss_stream_end ; Load X with gmc_lzss_stream_end.
        stx     BOOT_DESC_PTR     ; Write X to the next descriptor pointer.
        lda     #1                ; Load A with 1.
        sta     BOOT_STREAMS      ; Write A to the remaining descriptor count.
        jsr     dgs_flags         ; Decode one exact-length LZSS stream using flags consumed least significant bit first.
        clra                      ; Zero A.
        tfr     a,dp              ; Copy A into DP.
        setdp   $00
        rts                       ; Return to the caller.

; === Table ===
; Name: boot_loading_dot
; Type: Table
; Category: Loading
; Summary: Generated Loading data containing two dot raster bytes followed by a 16-entry palette.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_video.
; Writes: None
; Side effects: None
; Invariants: The build-time size assertion requires exactly 18 bytes.
; === End ===
boot_loading_dot
        includebin "ladybug-loading-bootstrap.bin"

; === Table ===
; Name: boot_loading_palette
; Type: Table
; Category: Loading
; Summary: Palette view beginning two bytes into the generated Loading data.
; Deep dive: boot-and-bank-mapping
; Reads: boot_loading_video.
; Writes: None
; Side effects: None
; Invariants: Contains one register byte for each of 16 pens.
; === End ===
boot_loading_palette equ boot_loading_dot+2
boot_loading_data_end
        ifne boot_loading_data_end-boot_loading_dot-18
        error "loading bootstrap data must contain two dot bytes and 16 palette bytes"
        endc
        endc
boot_image_end

        ifgt GMC_LZSS_STREAM_TABLE_BYTES-141
        error "boot descriptor table exceeds $1800-$188C"
        endc
        ifne GMC_LZSS_AUDIO_INDEX-(GMC_LZSS_STREAM_COUNT-1)
        error "audio descriptor must terminate the stream list"
        endc

        end
