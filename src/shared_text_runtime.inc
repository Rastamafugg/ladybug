; Shared masks and typed graphic/text dispatch. Data is generated from authored assets.

; Font producer guards the last compact glyph as the blank mask.
; === Subroutine ===
; Name: asset_part_digits
; Type: Subroutine
; Category: asset-rendering
; Summary: Compose the hundreds or blank glyph followed by the stage's two trailing digits.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A = trailing stage value, B = hundreds digit or zero for blank.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: HUD_X, HUD_Y, HUD_COLOR and the compact glyph tables.
; Writes: HUD_X, HUD_BYTE and three glyphs on the selected surface.
; Side effects: Writes the selected composition surface.
; Invariants: A zero hundreds digit is rendered as the terminal blank mask.
; Other entry points: asset_part_write - A selects the hundreds glyph and the original value is saved on S.
; === End ===
asset_part_digits
        pshs    a                       ; Retain the lower two digits across the hundreds-position paint.
        tfr     b,a                     ; Select the hundreds glyph in the register used by the painter.
        tsta                            ; Check whether the hundreds position needs a leading blank.
        bne     asset_part_write        ; A nonzero hundreds digit already selects its glyph.
        lda     #((colour_lut-font)/8)-1 ; Select the terminal blank mask for a zero hundreds digit.
; Draw hundreds first, then let the shared decimal splitter fill the tens and ones positions.
asset_part_write
        bsr     asset_draw_hud_digit    ; Draw one shared-font HUD digit.
        inc     HUD_X                   ; Move the destination from hundreds to tens.
        puls    a                       ; Recover the lower-stage value for decimal conversion.
        bra     asset_draw_two_digits   ; Tail-call the two-position painter using the next two HUD cells.

; DOC-002 source-contract mirror contract life_marker_position profile=render: Map reserve slots 0-11 to authored HUD tile roots; write HUD_X and HUD_Y only.
; A = slot0..11; writes only HUD_X/HUD_Y; no live-state mutation.
; === Subroutine ===
; Name: life_marker_position
; Type: Subroutine
; Category: hud
; Summary: Map reserve slots 0-11 to authored HUD tile roots; write HUD_X and HUD_Y only.
; Deep dive: scores-turns-and-pause
; Arguments: A = reserve slot 0..11.
; Returns: HUD_X and HUD_Y identify the authored marker root.
; Clobbers: A, X and CC.
; Reads: hud_life_marker_positions.
; Writes: HUD_X and HUD_Y.
; Side effects: None
; Invariants: Two bytes per slot in X/Y order. Gameplay state and framebuffer pixels are untouched.
; Other entry points: None
; === End ===
life_marker_position
        lsla                            ; Use two bytes per authored pair of tile coordinates.
        leax    hud_life_marker_positions,pcr ; Locate the reserve marker tile roots in the generated table.
        leax    a,x                     ; Select the requested pair.
        lda     ,x+                     ; Read the tile column and advance to the row.
        sta     HUD_X                   ; Publish the marker's destination column to HUD scratch.
        lda     ,x                      ; Read the paired tile row.
        sta     HUD_Y                   ; Publish the marker's destination row to HUD scratch.
        rts                             ; Return to the caller.
; === Subroutine ===
; Name: asset_draw_two_digits
; Type: Subroutine
; Category: asset-rendering
; Summary: Draw a two-digit HUD value with a leading zero.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A = unsigned value. HUD_X/Y and HUD_COLOR select the first glyph.
; Returns: HUD_X advances to the second glyph.
; Clobbers: A, B, X, Y and CC.
; Reads: HUD_X, HUD_Y, HUD_COLOR and compact glyph tables.
; Writes: HUD_X, HUD_BYTE and two glyphs on the selected surface.
; Side effects: Writes the selected composition surface.
; Invariants: Repeated subtraction yields the low two decimal digits, including a leading zero.
; Other entry points: None
; === End ===
asset_draw_two_digits
        clrb                            ; Start with zero tens.
asset_number_tens
        cmpa    #10                     ; Test whether the residual value still contains a full ten.
        blo     asset_number_digits     ; The remainder is the ones digit.
        suba    #10                     ; Remove one ten from the value being split.
        incb                            ; Count the removed ten in the left digit.
        cmpb    #10                     ; Test the decimal wrap of the left digit.
        blo     asset_number_tens       ; Continue subtracting tens until the remaining value is a single digit.
        clrb                            ; Wrap the left digit after a full hundred.
        bra     asset_number_tens       ; Continue subtracting tens until the remaining value is a single digit.
asset_number_digits
        pshs    a                       ; Retain the ones digit across the tens blit.
        tfr     b,a                     ; Select the tens glyph, including a leading zero.
        jsr     asset_draw_hud_digit    ; Draw one shared-font HUD digit.
        inc     HUD_X                   ; Advance one HUD tile column to the ones position.
        puls    a                       ; Recover the ones glyph after drawing tens.
        bra     asset_draw_hud_digit    ; Continue at asset_draw_hud_digit with the current working state.

; === Subroutine ===
; Name: asset_draw_hud_digit
; Type: Subroutine
; Category: asset-rendering
; Summary: Draw one shared-font HUD digit.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A = compact glyph index. HUD_X/Y and HUD_COLOR select destination and colour.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: HUD_X, HUD_Y, HUD_COLOR, font and colour_lut.
; Writes: HUD_BYTE and selected framebuffer glyph pixels.
; Side effects: Writes the selected composition surface.
; Invariants: An 8-pixel tile steps four packed bytes in X and 1280 bytes in Y.
; Other entry points: None
; === End ===
asset_draw_hud_digit
        pshs a                          ; Save the compact glyph index across the address calculation.
        lda HUD_Y                       ; Take the HUD tile row, measured in eight scanlines.
        ldb #5                          ; Use five 256-byte units per HUD tile row.
        mul                             ; Compute the tile row displacement in 256-byte units.
        tfr b,a                         ; Place the low product byte in the high byte of the framebuffer offset.
        clrb                            ; Finish scaling the row offset by 256 bytes.
        addd #FB_VIRT                   ; Accumulate virtual framebuffer base in the working value.
        tfr d,x                         ; Keep the row base in X for horizontal indexing.
        clra                            ; Zero-extend the packed-byte column displacement.
        ldb HUD_X                       ; Take the tile column within the current scanline.
        lslb                            ; Convert the tile column to a two-byte stride.
        lslb                            ; Complete the four-byte stride for eight packed pixels.
        leax d,x                        ; Combine the scanline base and tile column.
        puls a                          ; Recover the glyph index for the mask painter.
        bra shared_mask                 ; Tail-call the expanding mask painter at the computed destination.
; === Subroutine ===
; Name: asset_draw_text_at_y
; Type: Subroutine
; Category: asset-rendering
; Summary: Draw one shared compact glyph at the framebuffer byte address in Y.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A = glyph index and Y = framebuffer destination.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: HUD_COLOR, font and colour_lut.
; Writes: HUD_BYTE and selected framebuffer glyph pixels.
; Side effects: Writes the selected composition surface.
; Invariants: The destination supplied in Y becomes X before the shared mask routine.
; Other entry points: None
; === End ===
asset_draw_text_at_y
        tfr y,x                         ; Move the presentation destination into the mask painter's X cursor.
        bra shared_mask                 ; Tail-call the mask painter with the glyph index still in A.
; === Subroutine ===
; Name: asset_draw_recolored_map_tile
; Type: Subroutine
; Category: asset-rendering
; Summary: Resolve the glyph assigned to the current HUD cell, then recolour and paint it.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: HUD_X/Y select the cell and HUD_COLOR supplies the replacement pen.
; Returns: None
; Clobbers: A, B, X, Y and CC.
; Reads: HUD_X, HUD_Y, HUD_COLOR, hud_glyph_cells and font.
; Writes: HUD_BYTE and selected framebuffer glyph pixels.
; Side effects: Writes the selected composition surface.
; Invariants: The generated HUD glyph cell table is eight entries per row.
; Other entry points: None
; === End ===
asset_draw_recolored_map_tile
        lda HUD_Y                       ; Select the HUD glyph table row.
        ldb #8                          ; Use eight generated cells per row.
        mul                             ; Calculate the first glyph index in that row.
        addb HUD_X                      ; Select the requested cell within the row.
        leay hud_glyph_cells,pcr        ; Locate the generated HUD cell glyph indices.
        lda d,y                         ; Read the font mask index authored for the selected cell.
        bra asset_draw_hud_digit        ; Paint the resolved glyph at the requested HUD cell.
; === Subroutine ===
; Name: presentation_dispatch
; Type: Subroutine
; Category: screen-flow
; Summary: Decode a presentation tile ID as a native graphic or shared text glyph.
; Deep dive: screen-flow-and-intermissions
; Arguments: B = authored tile ID, Y = framebuffer destination.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: HUD_COLOR, compact glyph tables or cold native tile data according to B.
; Writes: Selected framebuffer pixels, plus HUD_BYTE when drawing text.
; Side effects: Writes the selected composition surface.
; Invariants: IDs below 174 are native graphic IDs. IDs from 174 upward are compact glyph IDs offset by 174.
; Other entry points: graphic - B is a native presentation tile ID and Y is its destination.
; === End ===
presentation_dispatch
        cmpb #174                       ; Split the native graphic and text ranges at their generated boundary.
        blo graphic                     ; IDs below 174 address native presentation graphics.
        subb #174                       ; Convert the text ID to a zero-based compact font index.
        tfr b,a                         ; Pass the compact glyph index in the mask painter's A register.
        bra asset_draw_text_at_y        ; Keep Y as the destination through text dispatch.
graphic
        tfr b,a                         ; Use the unmodified graphic ID as the packed tile index.
        ldb #32                         ; A native 8-by-8 graphic occupies 32 packed bytes.
        mul                             ; Scale the native tile index to a byte offset.
        jsr SHARED_COLD_PTR             ; Resolve the offset into the banked graphic payload.
        exg x,y                         ; Give X the framebuffer destination and Y the packed graphic source.
        tfr y,u                         ; Retain the graphic source in U at the native blit entry boundary.
        jmp presentation_fast_blit      ; Tail-call to copy a packed 32-byte presentation tile into eight framebuffer scanlines.

; === Subroutine ===
; Name: shared_mask
; Type: Subroutine
; Category: asset-rendering
; Summary: Expand an 8-by-8 compact glyph into packed 4-bit pixels through the selected colour table.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: A = compact glyph index, X = framebuffer destination and HUD_COLOR = pen.
; Returns: X has advanced eight scanlines.
; Clobbers: A, B, X, Y and CC. U is preserved.
; Reads: font, colour_lut and HUD_COLOR.
; Writes: HUD_BYTE and four bytes on each of eight framebuffer rows.
; Side effects: Writes the selected composition surface.
; Invariants: Each glyph occupies eight source bytes. Each pen table occupies sixteen big-endian two-byte entries.
; Other entry points: None
; === End ===
shared_mask
        pshs u                          ; Save U while it holds the palette table cursor.
        ldb #8                          ; Use eight compact source rows per glyph.
        mul                             ; Scale the glyph number to its first row mask.
        leay font,pcr                   ; Locate the generated compact font masks.
        leay d,y                        ; Point Y at the first mask row of the selected glyph.
        lda HUD_COLOR                   ; Select the pen that supplies the foreground colour.
        ldb #32                         ; Allow two bytes for each of sixteen expanded masks per pen.
        mul                             ; Scale the pen to its lookup table offset.
        leau colour_lut,pcr             ; Locate the resident colour expansion table.
        leau d,u                        ; Point U at the sixteen expansions for the chosen pen.
        lda #8                          ; Set the row count for an eight-pixel-high glyph.
        pshs a                          ; Keep the count on the stack while D holds expanded pixels.
; Each compact row is one mask byte. Expand the high and low halves to two words, then skip the rest of the scanline.
shared_mask_row
        lda ,y+                         ; Read one source mask containing eight pixel bits.
        sta HUD_BYTE                    ; Keep the full mask for the low four-pixel group.
        anda #$F0                       ; Isolate the first four bits of the source mask.
        lsra                            ; Begin moving the high nibble down to its word index.
        lsra                            ; Continue moving the first four-pixel group toward the lookup index.
        lsra                            ; Finish converting the high nibble to an even byte offset.
        ldd a,u                         ; Read the first packed two-byte colour expansion.
        std ,x++                        ; Write the first four pixels and advance the destination.
        lda HUD_BYTE                    ; Recover the full source mask for the remaining pixels.
        anda #15                        ; Isolate the last four bits of the source mask.
        lsla                            ; Double the low nibble to index two-byte expansion words.
        ldd a,u                         ; Read the second packed two-byte colour expansion.
        std ,x++                        ; Write the last four pixels of the scanline.
        ldb #156                        ; The remaining 156 bytes belong to other cells on this row.
        abx                             ; Move X to the following framebuffer row at the same column.
        dec ,s                          ; Count one completed mask row.
        bne shared_mask_row             ; Repeat until all eight glyph rows are painted.
        leas 1,s                        ; Release the row counter from the stack.
        puls u,pc                       ; Restore the caller's U and return after the last scanline.
; === Subroutine ===
; Name: gameplay_dispatch
; Type: Subroutine
; Category: asset-rendering
; Summary: Resolve a gameplay ID to a native tile or a glyph-and-pen descriptor.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: B = authored tile ID, X = framebuffer destination.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: screen_tiles or gameplay_descriptors, plus font and colour_lut for text.
; Writes: Selected framebuffer pixels, HUD_COLOR and HUD_BYTE on the text path.
; Side effects: Writes the selected composition surface.
; Invariants: The first SCREEN_TILE_COUNT IDs address native 32-byte tiles. Each remaining descriptor is a glyph-and-pen pair.
; Other entry points: gameplay_text - B is at or above SCREEN_TILE_COUNT and X is the destination.
; === End ===
gameplay_dispatch
        cmpb #SCREEN_TILE_COUNT         ; Test whether B names a native gameplay tile.
        bhs gameplay_text               ; IDs beyond the native tile atlas select glyph-and-pen descriptors.
        tfr b,a                         ; Put the native tile ID in A for stride multiplication.
        ldb #32                         ; Use a 32-byte stride for opaque gameplay graphics.
        mul                             ; Compute the tile's byte offset into the gameplay atlas.
        leay screen_tiles,pcr           ; Locate the resident screen tile atlas.
        leay d,y                        ; Select the packed source tile for the opaque blitter.
        jmp blit_tile                   ; Tail-call to copy an opaque 8-by-8 packed tile into the current framebuffer.
gameplay_text
        subb #SCREEN_TILE_COUNT         ; Convert the gameplay text ID to a zero-based descriptor index.
        clra                            ; Zero-extend the descriptor ID before doubling it.
        lslb                            ; Double the descriptor index's low byte for two-byte records.
        rola                            ; Carry any doubled-index overflow into the high byte.
        leay gameplay_descriptors,pcr   ; Locate the gameplay glyph-and-pen table.
        leay d,y                        ; Point Y at the selected descriptor pair.
        lda 1,y                         ; Read the second byte as this cell's authored pen.
        sta HUD_COLOR                   ; Set the pen used by the shared mask painter.
        lda ,y                          ; Read the first byte as the compact glyph index.
        jmp shared_mask                 ; Tail-call to expand an 8-by-8 compact glyph into packed 4-bit pixels through the selected colour table.

; === Subroutine ===
; Name: presentation_fast_blit
; Type: Subroutine
; Category: screen-flow
; Summary: Copy a packed 32-byte presentation tile into eight framebuffer scanlines.
; Deep dive: screen-flow-and-intermissions
; Arguments: Y = packed tile data, X = framebuffer destination.
; Returns: X has advanced eight scanlines and Y has advanced 32 bytes.
; Clobbers: A, B, X, Y and CC.
; Reads: Thirty-two consecutive packed bytes at Y.
; Writes: Four bytes on each of eight framebuffer rows at X.
; Side effects: Writes the selected composition surface.
; Invariants: Framebuffer scanline stride is 160 bytes. Data is opaque.
; Other entry points: None
; === End ===
presentation_fast_blit
        ldd ,y++                        ; Read the first four packed pixels of the first row.
        std ,x++                        ; Write the first four packed pixels of the first row.
        ldd ,y++                        ; Read the last four packed pixels of the first row.
        std ,x++                        ; Write the last four packed pixels of the first row.
        leax 156,x                      ; Advance from the first row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the second row.
        std ,x++                        ; Write the first four packed pixels of the second row.
        ldd ,y++                        ; Read the last four packed pixels of the second row.
        std ,x++                        ; Write the last four packed pixels of the second row.
        leax 156,x                      ; Advance from the second row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the third row.
        std ,x++                        ; Write the first four packed pixels of the third row.
        ldd ,y++                        ; Read the last four packed pixels of the third row.
        std ,x++                        ; Write the last four packed pixels of the third row.
        leax 156,x                      ; Advance from the third row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the fourth row.
        std ,x++                        ; Write the first four packed pixels of the fourth row.
        ldd ,y++                        ; Read the last four packed pixels of the fourth row.
        std ,x++                        ; Write the last four packed pixels of the fourth row.
        leax 156,x                      ; Advance from the fourth row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the fifth row.
        std ,x++                        ; Write the first four packed pixels of the fifth row.
        ldd ,y++                        ; Read the last four packed pixels of the fifth row.
        std ,x++                        ; Write the last four packed pixels of the fifth row.
        leax 156,x                      ; Advance from the fifth row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the sixth row.
        std ,x++                        ; Write the first four packed pixels of the sixth row.
        ldd ,y++                        ; Read the last four packed pixels of the sixth row.
        std ,x++                        ; Write the last four packed pixels of the sixth row.
        leax 156,x                      ; Advance from the sixth row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the seventh row.
        std ,x++                        ; Write the first four packed pixels of the seventh row.
        ldd ,y++                        ; Read the last four packed pixels of the seventh row.
        std ,x++                        ; Write the last four packed pixels of the seventh row.
        leax 156,x                      ; Advance from the seventh row to the next scanline.
        ldd ,y++                        ; Read the first four packed pixels of the eighth row.
        std ,x++                        ; Write the first four packed pixels of the eighth row.
        ldd ,y++                        ; Read the last four packed pixels of the eighth row.
        std ,x++                        ; Write the last four packed pixels of the eighth row.
        leax 156,x                      ; Advance from the eighth row to the next scanline.
        rts                             ; Return to the caller.

; === Subroutine ===
; Name: dynamic_dispatch
; Type: Subroutine
; Category: asset-rendering
; Summary: Resolve one generated tile descriptor to its native graphic or shared glyph painter.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: B = typed descriptor index, Y = framebuffer destination.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: dynamic_descriptors, context colour bytes and selected graphic or font asset.
; Writes: Selected framebuffer pixels, plus HUD_COLOR and HUD_BYTE when drawing text.
; Side effects: Writes the selected composition surface.
; Invariants: A zero second descriptor byte means native graphic. Text can override its pen according to the active screen.
; Other entry points: dynamic_index - A is zero and B is the descriptor index, with destination in Y.
;   dynamic_graphic - X points to a native graphic descriptor and Y to its destination.
; === End ===
dynamic_dispatch
        clra                            ; Zero-extend the incoming dynamic descriptor ID.

; Fall-through or indirect entry in current assembled source; inspect adjacent instructions.
dynamic_index
        lslb                            ; Multiply the ID by two for a glyph/graphic and pen pair.
        rola                            ; Keep the high bit of the doubled index in A.
        leax dynamic_descriptors,pcr    ; Locate the dynamic descriptor table.
        leax d,x                        ; Point X at the descriptor for the requested cell.
        ldb 1,x                         ; Test its pen byte, which also distinguishes text from graphics.
        beq dynamic_graphic             ; A zero descriptor pen selects native graphic data.
        ifne TEXT_CONTEXT_COLOURS
        lda $A6                         ; Read the active presentation screen for contextual recolouring.
        cmpa #3                         ; Check the first screen that uses the shared field pen.
        beq field_colour_ready          ; Select the current field pen immediately for screen 3.
        cmpa #5                         ; Check the other field-colour context.
        bne colour_skip_3               ; Leave authored colour intact on screens outside the field contexts.
field_colour_ready
        ldb $E8                         ; Override the descriptor pen with the current field colour.
colour_skip_3
        endc
        ifne TEXT_GAME_OVER_SCORE-6
        lda $A6                         ; Read the active screen for the Game Over score override.
        cmpa #4                         ; Check whether this is the Game Over screen.
        bne colour_skip_4               ; Keep the current text pen in all other contexts.
        ldb #TEXT_GAME_OVER_SCORE       ; Select the configured Game Over score pen.
colour_skip_4
        endc
        ifne TEXT_NAME-6
        lda $A6                         ; Read the active screen for the name-entry override.
        cmpa #5                         ; Check whether name entry owns the text context.
        bne colour_skip_5               ; Keep the current pen outside name entry.
        ldb #TEXT_NAME                  ; Select the configured name-entry pen.
colour_skip_5
        endc
        stb $29                         ; Publish the final text pen to shared HUD scratch.
        lda ,x                          ; Read the compact glyph index from the descriptor.
        tfr y,x                         ; Put the framebuffer destination in the mask painter's X cursor.
        jmp shared_mask                 ; Tail-call to expand an 8-by-8 compact glyph into packed 4-bit pixels through the selected colour table.
; The cold pointer gateway supplies packed tile art. Text stays on the resident font and colour tables.
dynamic_graphic
        lda ,x                          ; Use the descriptor's first byte as the packed graphic index.
        ldb #32                         ; Use 32 bytes per packed graphic.
        mul                             ; Build the cold payload offset from the graphic index.
        jsr SHARED_COLD_PTR             ; Resolve the graphic source through the cold pointer gateway.
        exg x,y                         ; Give X the framebuffer destination and Y the graphic source.
        tfr y,u                         ; Retain the source in U at the native blit entry boundary.
        jmp presentation_fast_blit      ; Tail-call to copy a packed 32-byte presentation tile into eight framebuffer scanlines.

; Draw the shared player score except during demo mode, where the authored
; zero remains visible. Then draw the committed TOP name and score.
; === Subroutine ===
; Name: asset_draw_top_hud
; Type: Subroutine
; Category: asset-rendering
; Summary: Draw the shared player score on every screen except demo, where its authored zero remains visible, then draw the committed TOP name and score.
; Deep dive: generated-data-and-fixed-interfaces
; Arguments: BACK mapped for the current screen.
; Returns: None
; Clobbers: A, B, X, Y, U and CC.
; Reads: PRES_MODE, committed HUD_TOP_SCORE and HUD_TOP_NAME, and dynamic glyph descriptors.
; Writes: Shared HUD scratch and selected score/name pixels on BACK.
; Side effects: Writes the selected composition surface.
; Invariants: During Demo the authored player score stays visible. Seven TOP name glyph positions are always overwritten.
; Other entry points: None
; === End ===
asset_draw_top_hud
        lda PRES_MODE                   ; Read the presentation mode before touching the shared score field.
        cmpa #MODE_DEMO                 ; Check for the Demo-owned authored player score.
        beq asset_top_score_done        ; Demo retains the authored player score.
        jsr tp_hud_scores               ; Draw player score fields through the banked painter while preserving PAR4.
asset_top_score_done
        ldx #HUD_TOP_SCORE              ; Use the committed TOP packed-decimal score as source.
        ldy #FB_VIRT+(PRESENTATION_HUD_TOP_SCORE_Y*1280)+(PRESENTATION_HUD_TOP_SCORE_X*4) ; Address the authored TOP score field in mapped BACK.
        ldb #TEXT_HIGH_SCORE            ; Select the configured TOP score pen.
        jsr >PRES_MODULE_DRAW_SCORE     ; Paint the committed decimal score through the presentation module.
        ldx #FB_VIRT+(PRESENTATION_HUD_TOP_NAME_Y*1280)+(PRESENTATION_HUD_TOP_NAME_X*4) ; Address the authored TOP name field in mapped BACK.
        ldu #HUD_TOP_NAME               ; Walk the seven committed TOP name descriptor IDs.
        ldb #7                          ; Set the count of glyph cells to overwrite.
; Each TOP descriptor selects a font glyph. Empty or graphic entries produce a black blank so previous names are fully overwritten.
asset_top_name
        lda ,u+                         ; Read the next descriptor ID and advance the name cursor.
        pshs b,x,u                      ; Save the loop count and cursors across the glyph paint.
        tsta                            ; A zero ID is an empty name slot.
        beq asset_top_blank             ; Use a black blank for an empty or native-graphic descriptor.
        ldb #2                          ; Use two bytes per dynamic descriptor.
        mul                             ; Scale the name glyph's descriptor ID to its byte offset.
        leay dynamic_descriptors,pcr    ; Locate the dynamic descriptors for resolving the name ID.
        leay d,y                        ; Point Y at this glyph's descriptor.
        tst 1,y                         ; A zero pen would route to native graphics rather than a name glyph.
        beq asset_top_blank             ; Use a black blank for an empty or native-graphic descriptor.
        lda ,y                          ; Extract the compact glyph index from the text descriptor.
        bra asset_top_glyph             ; The descriptor supplied a valid compact font index.
asset_top_blank
        clr HUD_COLOR                   ; Choose black for the blank overwrite.
        clra                            ; Use the zero glyph index with the black pen.
asset_top_glyph
        jsr shared_mask                 ; Paint this glyph or overwrite the empty cell in black.
        lda #TEXT_HIGH_SCORE            ; Select the TOP pen for the next valid glyph.
        sta HUD_COLOR                   ; Reestablish the pen after the blank or glyph paint.
        puls b,x,u                      ; Recover the name cursor, destination and remaining slot count.
        leax 4,x                        ; Move forward one eight-pixel glyph cell in packed memory.
        decb                            ; Count one completed name slot.
        bne asset_top_name              ; Continue until all seven TOP name slots are overwritten.
; Fall-through or indirect entry in current assembled source; inspect adjacent instructions.
asset_top_done
        rts                             ; Return to the caller.
; === Table ===
; Name: asset_top_default_name
; Type: Table
; Category: asset-rendering
; Summary: Seven descriptor IDs for the default TOP name seeded at cold startup.
; Deep dive: generated-data-and-fixed-interfaces
; Reads: entry
; Writes: None
; Side effects: None
; Invariants: Seven descriptor IDs for the default TOP name seeded at cold startup.
; === End ===
asset_top_default_name
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_0
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_1
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_2
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_3
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_4
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_5
        fcb PRESENTATION_HIGHSCORE_DEFAULT_NAME_6
