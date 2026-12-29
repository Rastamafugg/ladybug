
; This wrapper selects the Options tail arm of shared_text_stage.inc.
; The emitted page-$24 tail starts with fixed paint and cycle jump vectors.

OPTIONS_PHASE_HELPER equ 1
PRESENTATION_NAME_ENTRY_DATA equ 0
        include "ladybug_text_colours.inc"
        include "shared_text_stage.inc"
        end
