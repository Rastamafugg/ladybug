; Disk BASIC loads this program at $2600. It reads a standard DECB FAT via
; DSKCON while the firmware mapping and drive selection are still active.
        include "audio_layout.inc"

DSKCON_VECTOR equ $C004
DCOP          equ $EA
DCDRV         equ $EB
DCTRK         equ $EC
DCSEC         equ $ED
DCBUF         equ $EE
DCSTAT        equ $F0
PAR2          equ $FFA2
PAR3          equ $FFA3
PAR6          equ $FFA6
INIT0         equ $FF90
MPI           equ $FF7F
SAM_CART      equ $FFDE
SAM_ALLRAM    equ $FFDF
BOOT_FLAG     equ $02F0
ROM_STAGE     equ $10
AUDIO_STAGE   equ $08
AUDIO_FIRST   equ $18
INTERNAL_MASK equ $16

        org     $2600
disk_entry
        pshs    cc,dp,d,x,y,u
        clra
        tfr     a,dp
        setdp   $00
        clr     BOOT_FLAG
        lda     DCDRV           ; drive that supplied LOADM
        sta     disk_drive
        lda     PAR2
        sta     disk_par2
        lda     PAR3
        sta     disk_par3
        ldd     #$1102          ; directory track, FAT sector
        std     <DCTRK
        ldx     #disk_fat
        lbsr    disk_read_sector
        lda     #3
        sta     <DCSEC
disk_find_sector
        ldx     #disk_sector
        lbsr    disk_read_sector
        ldx     #disk_sector
disk_find_entry
        lda     ,x
        cmpa    #$FF
        lbeq    loader_fail
        tsta
        beq     disk_next_entry
        pshs    x
        ldy     #disk_payload_name
        ldb     #11
disk_match_name
        lda     ,x+
        cmpa    ,y+
        bne     disk_name_done
        decb
        bne     disk_match_name
disk_name_done
        puls    x
        tstb
        beq     disk_found
disk_next_entry
        leax    32,x
        cmpx    #disk_sector+256
        blo     disk_find_entry
        inc     <DCSEC
        lda     <DCSEC
        cmpa    #12
        blo     disk_find_sector
        lbra    loader_fail

disk_found
        lda     13,x
        sta     disk_granule
        ldd     14,x
        cmpd    #256            ; package always ends on a sector boundary
        lbne    loader_fail
        clr     disk_granule_sector
        lda     #ROM_STAGE
        sta     disk_page
disk_load_rom
        ldb     #32
        bsr     disk_read_page
        inc     disk_page
        lda     disk_page
        cmpa    #ROM_STAGE+8
        blo     disk_load_rom
        lda     #AUDIO_STAGE
        sta     disk_page
        ldy     #disk_audio_sizes
disk_load_audio
        ldb     ,y+
        pshs    y
        bsr     disk_read_page
        puls    y
        leay    4,y
        inc     disk_page
        cmpy    #disk_audio_sizes_end
        blo     disk_load_audio
        ; The last FAT entry must name the exact final sector in the package.
        ldx     #disk_fat
        ldb     disk_granule
        lda     b,x
        suba    #$C0
        cmpa    disk_granule_sector
        lbne    loader_fail

        orcc    #$50
        lbsr    disk_expand_audio
        lbsr    disk_detect_sound
        ldx     #disk_select_template
        ldy     #DISK_SELECT_BANK
disk_copy_selector
        lda     ,x+
        sta     ,y+
        cmpx    #disk_select_end
        blo     disk_copy_selector
        lda     #$5A
        sta     DISK_BUILD_FLAG
        clra
        sta     $FF91
        sta     SAM_ALLRAM
        jsr     DISK_SELECT_BANK
        jmp     $C002           ; stage bank 0 runs the shared RAM bootstrap

; B sectors go to one staging page, addressed through the always-RAM PAR2 aperture.
; Keep BASIC's PARs intact during every call to its controller vector.
disk_read_page
        stb     disk_page_sectors
        ldy     #$4000
disk_page_sector
        pshs    y
        bsr     disk_read_next
        puls    y
        lda     disk_page
        sta     PAR2
        ldx     #disk_sector
disk_copy_sector
        ldd     ,x++
        std     ,y++
        cmpx    #disk_sector+256
        blo     disk_copy_sector
        lda     disk_par2
        sta     PAR2
        dec     disk_page_sectors
        bne     disk_page_sector
        rts

disk_read_next
        ldx     #disk_fat
        ldb     disk_granule
        cmpb    #68
        lbhs    loader_fail
        lda     disk_granule_sector
        cmpa    #9
        blo     disk_sector_address
        ldb     b,x
        cmpb    #68
        lbhs    loader_fail
        stb     disk_granule
        clra
        sta     disk_granule_sector
disk_sector_address
        inc     disk_granule_sector
        lsrb
        bcc     disk_first_half
        adda    #9
disk_first_half
        inca                    ; Disk BASIC sector numbering is 1 to 18
        cmpb    #17
        blo     disk_physical_track
        incb                    ; track 17 belongs to the directory
disk_physical_track
        stb     <DCTRK
        sta     <DCSEC
        ldx     #disk_sector
disk_read_sector
        stx     <DCBUF
        ldd     #$0200          ; DSKCON read operation
        ldb     disk_drive
        std     <DCOP
        jsr     [DSKCON_VECTOR]
        tst     <DCSTAT
        lbne    loader_fail
        rts

; Expand the seven backends and Sound panel using the cartridge decoder.
; Use always-RAM PAR2 ($4000) and PAR3 ($6000) because TY=0 is still active
; until after disk_detect_sound probes ROM-mapped cartridge slots.
disk_expand_audio
        lda     #AUDIO_STAGE
        sta     disk_page
        ldx     #disk_audio_sizes
disk_audio_stream
        lda     disk_page
        sta     PAR2
        adda    #AUDIO_FIRST-AUDIO_STAGE
        sta     PAR3
        ldd     1,x
        addd    #$4000
        std     BOOT_SRC_END
        ldd     3,x
        addd    #$6000
        std     BOOT_DEST_END
        pshs    x
        ldu     #$4000
        ldy     #$6000
        bsr     dgs_flags
        puls    x
        leax    5,x
        inc     disk_page
        cmpx    #disk_audio_sizes_end
        blo     disk_audio_stream
        lda     disk_par2
        sta     PAR2
        lda     disk_par3
        sta     PAR3
        rts

        include "gmc_lzss_decode.inc"
dgs_stream_done
        cmpu    BOOT_SRC_END
        lbne    loader_fail
        rts

; CTS selects the ROM, SCS selects the I/O. Probe both latch fields only
; after the final read. With no MPI, use the single directly connected slot.
disk_detect_sound
        ; CoCo 3 Disk BASIC runs with ROMs copied to RAM (TY=1). Switch back to
        ; TY=0 with SCS enabled so CTS reads ($C000) and SCS probes hit the slots.
        lda     #$6C
        sta     INIT0
        sta     SAM_CART
        lda     #INTERNAL_MASK
        sta     SOUND_DETECTED_MASK
        ldx     #SOUND_BACKEND_PAGES
        lda     #AUDIO_FIRST
disk_inventory
        sta     ,x+
        inca
        cmpx    #SOUND_BACKEND_SLOTS
        blo     disk_inventory
        lda     #$FF
disk_clear_slots
        sta     ,x+
        cmpx    #SOUND_BACKEND_SLOTS+7
        blo     disk_clear_slots

        lda     MPI
        sta     disk_mpi_original
        lda     #$11
        sta     MPI
        lda     MPI
        anda    #$33
        cmpa    #$11
        bne     disk_single_slot
        lda     #$22
        sta     MPI
        lda     MPI
        anda    #$33
        cmpa    #$22
        bne     disk_single_slot
        clr     disk_slot
disk_scan_mpi
        lda     disk_slot
        bsr     disk_slot_select
        lbsr    disk_probe_slot
        inc     disk_slot
        lda     disk_slot
        cmpa    #4
        blo     disk_scan_mpi
        lda     disk_mpi_original
        sta     MPI
        bra     disk_choose_audio
disk_single_slot
        lda     disk_mpi_original
        sta     MPI
        lda     #$FF
        sta     disk_slot
        lbsr    disk_probe_slot
disk_choose_audio
        clr     MENU_SOUND_WAVE
        clr     MENU_SOUND_OCTAVE
        clr     MENU_SOUND_MIX
        ldx     #disk_audio_priority
disk_next_priority
        ldd     ,x++
        bita    SOUND_DETECTED_MASK
        beq     disk_next_priority
        stb     MENU_SOUND_MODE
        ldx     #SOUND_BACKEND_PAGES
        lda     b,x
        sta     AUDIO_ACTIVE_PAGE
        ldx     #SOUND_BACKEND_SLOTS
        lda     b,x
        bmi     disk_audio_selected
        ; Preserve the boot ROM's CTS slot. Runtime audio needs only SCS.
        ldb     disk_mpi_original
        andb    #$30
        pshs    b
        ora     ,s+
        sta     MPI
disk_audio_selected
        rts

disk_slot_select
        pshs    a
        lsla
        lsla
        lsla
        lsla
        ora     ,s+
        sta     MPI
        rts

disk_probe_slot
        ; DECB ROM identifies its parameter block through the second vector.
        ; Keep the FDC and its aliased registers out of the sound probes.
        ldd     $C006
        cmpd    #DCOP
        beq     disk_probe_done
        lbsr    disk_probe_gmc
        lbsr    disk_probe_ay
        lbsr    disk_probe_ssc
        ; Tandy 26-3143, v01.01.00 has this ROM banner at $C007.
        ldx     #$C007
        ldy     #disk_orch_signature
disk_orch_compare
        lda     ,y+
        cmpa    ,x+
        bne     disk_probe_done
        cmpy    #disk_orch_signature_end
        blo     disk_orch_compare
        ldd     #$0803
        bra     disk_record_card
disk_probe_done
        rts

; A = backend mask, B = backend ID. Keep the first matching slot.
disk_record_card
        bita    SOUND_DETECTED_MASK
        bne     disk_probe_done
        ora     SOUND_DETECTED_MASK
        sta     SOUND_DETECTED_MASK
        ldx     #SOUND_BACKEND_SLOTS
        lda     disk_slot
        sta     b,x
        rts

disk_probe_gmc
        clr     $FF40
        ldx     #$C000
        ldy     #disk_rom_prefix
disk_gmc_save
        ldd     ,x++
        std     ,y++
        cmpx    #$C010
        blo     disk_gmc_save
        lda     #1
        sta     $FF40
        ldx     #$C000
        ldy     #disk_rom_prefix
disk_gmc_compare
        ldd     ,x++
        cmpd    ,y++
        bne     disk_gmc_found
        cmpx    #$C010
        blo     disk_gmc_compare
        clr     $FF40
        rts
disk_gmc_found
        clr     $FF40
        ldd     #$0100
        bra     disk_record_card

disk_probe_ay
        lda     #7
        sta     $FF5C
        lda     $FF5D
        ora     #$3F            ; mute mixer while preserving I/O configuration
        sta     $FF5D
        clr     $FF5C
        lda     $FF5D
        pshs    a
        lda     #$55
        sta     $FF5D
        clr     $FF5C
        lda     $FF5D
        cmpa    #$55
        bne     disk_ay_restore
        lda     #$AA
        sta     $FF5D
        clr     $FF5C
        lda     $FF5D
        cmpa    #$AA
        bne     disk_ay_restore
        puls    a
        sta     $FF5D
        ldd     #$2005
        lbra    disk_record_card
disk_ay_restore
        puls    a
        sta     $FF5D
        rts

disk_probe_ssc
        lda     #1
        sta     $FF7D
        clr     $FF7D
        ldb     #0              ; bounded ready poll, skip floating $FF bus
disk_ssc_ready
        lda     $FF7E
        bpl     disk_ssc_wait
        cmpa    #$FF
        bne     disk_ssc_found
disk_ssc_wait
        decb
        bne     disk_ssc_ready
        rts
disk_ssc_found
        ldd     #$4006
        lbra    disk_record_card

loader_fail
        ; Return to BASIC with the original CPU window mappings.
        lda     disk_par2
        sta     PAR2
        lda     disk_par3
        sta     PAR3
        puls    cc,dp,d,x,y,u,pc

disk_select_template
        pshs    d
        lsla
        adda    #ROM_STAGE
        tfr     a,b
        incb
        std     PAR6
        puls    d,pc
disk_select_end
        ifgt disk_select_end-disk_select_template-(MENU_SOUND_MIX-DISK_SELECT_BANK)
        error "Disk bank selector overlaps the sound inventory"
        endc

disk_orch_signature
        fcc     "ORCHESTRA-90/CC"
disk_orch_signature_end
disk_audio_priority
        fcb     $01,0,$20,5,$40,6,$08,3,$04,2,$02,1,$10,4
disk_payload_name
        fcc     "LBPAYLD BIN"
        include "ladybug-disk-audio.inc"

disk_drive      fcb 0
disk_par2       fcb 0
disk_par3       fcb 0
disk_granule    fcb 0
disk_granule_sector fcb 0
disk_page       fcb 0
disk_page_sectors fcb 0
disk_slot       fcb 0
disk_mpi_original fcb 0
BOOT_SRC_END    fdb 0
BOOT_DEST_END   fdb 0
BOOT_LZ_FLAGS   fcb 0
BOOT_LZ_BITS    fcb 0
BOOT_LZ_OFFSET  fdb 0
disk_rom_prefix zmb 16
disk_fat        zmb 256
disk_sector     zmb 256
        end     disk_entry
