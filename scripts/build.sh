#!/usr/bin/env bash
# Ladybug build / run / clean, plus emulator-monitor tester ROM target.
# See wiki/internal/tooling/build-workflow.html for the full runbook.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_MAIN="$ROOT/src/main.s"
SRC_TESTER="$ROOT/src/tester/tester.s"
BUILD_DIR="${LADYBUG_BUILD_DIR:-$ROOT/build}"
SCREEN_INC="$BUILD_DIR/ladybug_screen.inc"
RESIDENT_INC="$BUILD_DIR/ladybug_resident.inc"
SPARSE_ENEMY="$BUILD_DIR/ladybug-enemy-sparse.bin"
SPARSE_PLAYER="$BUILD_DIR/ladybug-player-sparse.bin"
GATE_TRANSITIONS="$BUILD_DIR/ladybug-gate-transitions.bin"
PRESENTATION_SPARSE="$BUILD_DIR/ladybug-presentation-sparse.bin"
PRESENTATION_COLD="$BUILD_DIR/ladybug-presentation-cold.bin"
PRESENTATION_ACTOR_RECORDS="$BUILD_DIR/ladybug-attract-actor-records.bin"
PRESENTATION_ACTOR_UNDERLAYS="$BUILD_DIR/ladybug-attract-actor-underlays.bin"
PRESENTATION_TILE_PATCHES="$BUILD_DIR/ladybug-presentation-tile-patches.bin"
PRESENTATION_TIMER_RECORDS="$BUILD_DIR/ladybug_presentation_timer_records.inc"
PRESENTATION_INC="$BUILD_DIR/ladybug_presentation.inc"
HUD_LAYOUT_INC="$BUILD_DIR/ladybug_hud_layout.inc"
PRESENTATION_RESIDENT_INC="$BUILD_DIR/ladybug_presentation_resident.inc"
PRESENTATION_MANIFEST="$BUILD_DIR/ladybug-presentation.json"
PRESENTATION_MODULE="$BUILD_DIR/ladybug-presentation-runtime.bin"
PRESENTATION_MODULE_SRC="$ROOT/src/presentation_runtime.s"
PRESENTATION_MODULE_LST="$BUILD_DIR/ladybug-presentation-runtime.lst"
PRESENTATION_MODULE_MAP="$BUILD_DIR/ladybug-presentation-runtime.map"
PRESENTATION_SYMBOLS="$BUILD_DIR/ladybug_presentation_symbols.inc"
AUDIO_RUNTIME="$BUILD_DIR/ladybug-audio-runtime.bin"
AUDIO_RUNTIME_SRC="$ROOT/src/audio_runtime.s"
AUDIO_RUNTIME_LST="$BUILD_DIR/ladybug-audio-runtime.lst"
AUDIO_RUNTIME_MAP="$BUILD_DIR/ladybug-audio-runtime.map"
AUDIO_SYMBOLS="$BUILD_DIR/ladybug_audio_symbols.inc"
HUD_WORD_HELPER="$BUILD_DIR/ladybug-hud-word-helper.bin"
HUD_WORD_HELPER_LST="$BUILD_DIR/ladybug-hud-word-helper.lst"
HUD_WORD_HELPER_MAP="$BUILD_DIR/ladybug-hud-word-helper.map"
HUD_WORD_HELPER_SRC="$ROOT/src/hud_word_runtime.s"
AUDIO_CUE_MANIFEST_SOURCE="$ROOT/assets/arcade/audio/gmc-runtime-cues.json"
AUDIO_CUE_MANIFEST="$BUILD_DIR/audio/gmc-runtime/gmc-runtime-cues.json"
INSTRUCTION_RUNTIME="$BUILD_DIR/ladybug-instruction-runtime.bin"
INSTRUCTION_RUNTIME_SRC="$ROOT/src/instruction_runtime.s"
DEMO_RUNTIME_SRC="$ROOT/src/demo_runtime.s"
DEMO_RUNTIME="$BUILD_DIR/ladybug-demo-runtime.bin"
DEMO_WALK="$ROOT/assets/arcade/demo_walk.json"
INSTRUCTION_RUNTIME_LST="$BUILD_DIR/ladybug-instruction-runtime.lst"
INSTRUCTION_RUNTIME_MAP="$BUILD_DIR/ladybug-instruction-runtime.map"
DEMO_RUNTIME_LST="$BUILD_DIR/ladybug-demo-runtime.lst"
DEMO_RUNTIME_MAP="$BUILD_DIR/ladybug-demo-runtime.map"
HIGHSCORE_RUNTIME="$BUILD_DIR/ladybug-highscore-runtime.bin"
HIGHSCORE_RUNTIME_LST="$BUILD_DIR/ladybug-highscore-runtime.lst"
HIGHSCORE_RUNTIME_MAP="$BUILD_DIR/ladybug-highscore-runtime.map"
HIGHSCORE_HELPER="$BUILD_DIR/ladybug-highscore-helper.bin"
HIGHSCORE_HELPER_LST="$BUILD_DIR/ladybug-highscore-helper.lst"
HIGHSCORE_HELPER_MAP="$BUILD_DIR/ladybug-highscore-helper.map"
OPTIONS_RUNTIME="$BUILD_DIR/ladybug-options-runtime.bin"
OPTIONS_RUNTIME_MAP="$BUILD_DIR/ladybug-options-runtime.map"
INTERMISSION_RUNTIME_SRC="$ROOT/src/intermission_runtime.s"
INTERMISSION_RUNTIME="$BUILD_DIR/ladybug-intermission-runtime.bin"
INTERMISSION_RUNTIME_LST="$BUILD_DIR/ladybug-intermission-runtime.lst"
INTERMISSION_RUNTIME_MAP="$BUILD_DIR/ladybug-intermission-runtime.map"
INTERMISSION_STAGE_SRC="$ROOT/src/intermission_stage.s"
INTERMISSION_STAGE="$BUILD_DIR/ladybug-intermission-stage.bin"
INTERMISSION_STAGE_LST="$BUILD_DIR/ladybug-intermission-stage.lst"
INTERMISSION_STAGE_MAP="$BUILD_DIR/ladybug-intermission-stage.map"
INTERMISSION_STAGE_INC="$BUILD_DIR/ladybug_intermission_stage.inc"
FEAT011_FIXTURE_INC="$BUILD_DIR/ladybug_feat011_fixture.inc"
SPARSE_BANK2="$BUILD_DIR/ladybug-sparse-bank2.bin"
SPARSE_BANK3="$BUILD_DIR/ladybug-sparse-bank3.bin"
SPARSE_BANK0="$BUILD_DIR/ladybug-gmc-bank0-overflow.bin"
SPARSE_LOADER="$BUILD_DIR/ladybug-sparse-loader.inc"
SPARSE_MANIFEST="$BUILD_DIR/ladybug-sparse-layout.json"
EVENT_ART_RAW="$BUILD_DIR/ladybug-event-art.raw"
EVENT_PAGE25_RAW="$BUILD_DIR/ladybug-event-page25.raw"
EVENT_PAGE26_RAW="$BUILD_DIR/ladybug-event-page26.raw"
EVENT_ASSETS_INC="$BUILD_DIR/ladybug_event_assets.inc"
DINOSAUR_ART_RAW="$BUILD_DIR/ladybug-dinosaur-art.raw"
EVENT_ASSETS_MANIFEST="$BUILD_DIR/ladybug-event-assets.json"
PERIMETER_RESET="$BUILD_DIR/ladybug-perimeter-reset.bin"
PERIMETER_HELPER="$BUILD_DIR/ladybug-perimeter-reset-helper.bin"
PERIMETER_HELPER_LST="$BUILD_DIR/ladybug-perimeter-reset-helper.lst"
PERIMETER_HELPER_MAP="$BUILD_DIR/ladybug-perimeter-reset-helper.map"
RATE_HELPER_SRC="$ROOT/src/prototype_rate_page34.s"
RATE_HELPER="$BUILD_DIR/ladybug-rate-helper.bin"
RATE_HELPER_LST="$BUILD_DIR/ladybug-rate-helper.lst"
RATE_HELPER_MAP="$BUILD_DIR/ladybug-rate-helper.map"
MAZE_INC="$BUILD_DIR/ladybug_maze.inc"
ROM="$BUILD_DIR/ladybug.rom"
RUNTIME_ROM="$BUILD_DIR/ladybug-runtime.rom"
BOOT_ROM="$BUILD_DIR/ladybug-gmc-boot.rom"
BOOT_SRC="$ROOT/src/gmc_bootstrap.s"
PERIMETER_BOOT_INC="$BUILD_DIR/ladybug-perimeter-boot.inc"
BOOT_LST="$BUILD_DIR/ladybug-gmc-boot.lst"
BOOT_MAP="$BUILD_DIR/ladybug-gmc-boot.map"
ENEMY_SRC="$ROOT/src/enemy_runtime.s"
ENEMY_ROM="$BUILD_DIR/ladybug-enemy-runtime.rom"
ENEMY_LST="$BUILD_DIR/ladybug-enemy-runtime.lst"
ENEMY_MAP="$BUILD_DIR/ladybug-enemy-runtime.map"
ENEMY_HELPER_SRC="$ROOT/src/enemy_helpers_page34.s"
ENEMY_HELPER="$BUILD_DIR/ladybug-enemy-helper-page34.bin"
ENEMY_HELPER_LST="$BUILD_DIR/ladybug-enemy-helper-page34.lst"
ENEMY_HELPER_MAP="$BUILD_DIR/ladybug-enemy-helper-page34.map"
PERIMETER_HELPER_SRC="$ROOT/src/perimeter_reset_helper.s"
RUNTIME_SYMBOLS="$BUILD_DIR/ladybug_runtime_symbols.inc"
LST="$BUILD_DIR/ladybug.lst"
MAP="$BUILD_DIR/ladybug.map"
TESTER_ROM="$BUILD_DIR/tester.rom"
TESTER_LST="$BUILD_DIR/tester.lst"
TESTER_MAP="$BUILD_DIR/tester.map"
CART_BYTES=16384
GMC_BYTES=65536
RESIDENT_LIMIT=0xE000
ASSET_LIMIT=0xFE00
BOOT_OVERFLOW_START=0xC800
PRESENTATION_MODULE_START=0x1900
PRESENTATION_MODULE_LIMIT=0x1E00
PRESENTATION_HELPER_START=0x06B2
PRESENTATION_HELPER_LIMIT=0x0800
INSTRUCTION_RUNTIME_START=0x0300
INSTRUCTION_RUNTIME_LIMIT=0x06AA
AUDIO_ENGINE_LIMIT=920
AUDIO_RUNTIME_LIMIT=0x2000
LADYBUG_TARGET="${LADYBUG_TARGET:-gmc}"
case "$LADYBUG_TARGET" in
    gmc|disk) ;;
    *) echo "build: invalid LADYBUG_TARGET: $LADYBUG_TARGET" >&2; exit 2 ;;
esac
LADYBUG_AUDIO="${LADYBUG_AUDIO:-gmc}"
case "$LADYBUG_AUDIO" in
    gmc) AUDIO_DRIVER=0 ;;
    stock-pb1) AUDIO_DRIVER=1 ;;
    stock-dac) AUDIO_DRIVER=2 ;;
    orch90) AUDIO_DRIVER=3 ;;
    silent) AUDIO_DRIVER=4 ;;
    ay) AUDIO_DRIVER=5 ;;
    ssc) AUDIO_DRIVER=6 ;;
    *) echo "build: invalid LADYBUG_AUDIO: $LADYBUG_AUDIO" >&2; exit 2 ;;
esac
LADYBUG_PROFILE="${LADYBUG_PROFILE:-complete}"
case "$LADYBUG_PROFILE" in
    highscore-test) BUG011_DEVELOPMENT_PROFILE=0; COMPLETE_PROFILE=0; HIGHSCORE_TEST_PROFILE=1 ;;
    development) BUG011_DEVELOPMENT_PROFILE=1; COMPLETE_PROFILE=0; HIGHSCORE_TEST_PROFILE=0 ;;
    release) BUG011_DEVELOPMENT_PROFILE=0; COMPLETE_PROFILE=0; HIGHSCORE_TEST_PROFILE=0 ;;
    complete) BUG011_DEVELOPMENT_PROFILE=1; COMPLETE_PROFILE=1; HIGHSCORE_TEST_PROFILE=0 ;;
    *) echo "build: LADYBUG_PROFILE must be highscore-test, development, release, or complete" >&2; exit 2 ;;
esac
LADYBUG_FEAT011_FIXTURE="${LADYBUG_FEAT011_FIXTURE:-none}"
case "$LADYBUG_FEAT011_FIXTURE" in
    none) FEAT011_FIXTURE_CODE=0 ;;
    special-e) FEAT011_FIXTURE_CODE=1 ;;
    extra-e) FEAT011_FIXTURE_CODE=2 ;;
    *)
        echo "FEAT011_FIXTURE_REJECT reason=unknown value=$LADYBUG_FEAT011_FIXTURE" >&2
        exit 2
        ;;
esac
if [[ "$FEAT011_FIXTURE_CODE" != 0 && "$LADYBUG_PROFILE" != complete ]]; then
    if [[ "$LADYBUG_PROFILE" == release ]]; then
        echo "FEAT011_FIXTURE_REJECT reason=release value=$LADYBUG_FEAT011_FIXTURE" >&2
    else
        echo "FEAT011_FIXTURE_REJECT reason=profile value=$LADYBUG_FEAT011_FIXTURE" >&2
    fi
    exit 2
fi
# Adaptive rendering defaults on for complete; specialized profiles retain
# their supported nonadaptive path. An explicit 0/1 overrides either default.
ADAPTIVE_RENDERING="${LADYBUG_ADAPTIVE:-$COMPLETE_PROFILE}"
if [[ "$LADYBUG_TARGET" == disk && ( "$COMPLETE_PROFILE" != 1 || "$ADAPTIVE_RENDERING" != 1 || "$LADYBUG_AUDIO" != gmc ) ]]; then
    echo "build: disk requires the complete adaptive profile with the shared GMC source image" >&2
    exit 2
fi
LADYBUG_CPU="${LADYBUG_CPU:-6809}"
LADYBUG_INPUT="${LADYBUG_INPUT:-keyboard}"
case "$LADYBUG_INPUT" in
    keyboard) INPUT_JOYSTICK=0 ;;
    joystick) INPUT_JOYSTICK=1 ;;
    *) echo "build: LADYBUG_INPUT must be keyboard or joystick" >&2; exit 2 ;;
esac
case "$LADYBUG_CPU" in
    6809|6309) ;;
    *) echo "build: LADYBUG_CPU must be 6809 or 6309" >&2; exit 2 ;;
esac

guard_layout() {
    local map="$1"
    local rom="$2"
    python3 - "$map" "$rom" "$RESIDENT_LIMIT" "$ASSET_LIMIT" <<'PY'
import re
import sys

map_path, rom_path = sys.argv[1], sys.argv[2]
resident_limit, asset_limit = int(sys.argv[3], 0), int(sys.argv[4], 0)
symbols = {}
pattern = re.compile(r"^Symbol: (resident_end|asset_start|asset_end) .* = ([0-9A-Fa-f]+)$")
with open(map_path, encoding="utf-8") as handle:
    for line in handle:
        match = pattern.match(line.rstrip())
        if match:
            symbols[match.group(1)] = int(match.group(2), 16)

missing = {"resident_end", "asset_start", "asset_end"} - symbols.keys()
if missing:
    sys.exit(f"build: layout map is missing {', '.join(sorted(missing))}")
if symbols["resident_end"] > resident_limit:
    sys.exit(
        f"build: resident region ends at ${symbols['resident_end']:04X}; "
        f"limit is ${resident_limit:04X}"
    )
if symbols["asset_start"] != resident_limit:
    sys.exit(
        f"build: asset region starts at ${symbols['asset_start']:04X}; "
        f"expected ${resident_limit:04X}"
    )
if symbols["asset_end"] > asset_limit:
    sys.exit(
        f"build: asset region ends at ${symbols['asset_end']:04X}; "
        f"limit is ${asset_limit:04X}"
    )

raw_size = len(open(rom_path, "rb").read())
expected_size = symbols["asset_end"] - 0xC000
if raw_size != expected_size:
    sys.exit(
        f"build: raw ROM is {raw_size} bytes; layout requires {expected_size}"
    )

resident_used = symbols["resident_end"] - 0xC000
asset_used = symbols["asset_end"] - symbols["asset_start"]
print(
    f"build: resident {resident_used}/{resident_limit - 0xC000} bytes; "
    f"assets {asset_used}/{asset_limit - resident_limit} bytes"
)
PY
}

guard_enemy_init_target() {
    local resident_map="$1"
    local resident="$2"
    local helper_map="$3"
    local helper="$4"
    python3 - "$resident_map" "$resident" "$helper_map" "$helper" <<'PY'
import re
import sys

resident_map_path, resident_path, helper_map_path, helper_path = sys.argv[1:]

def read_symbols(path, wanted, label):
    symbols = {}
    pattern = re.compile(
        rf"^Symbol: ({'|'.join(map(re.escape, wanted))}) .* = ([0-9A-Fa-f]+)$"
    )
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            match = pattern.match(line.rstrip())
            if match:
                symbols[match.group(1)] = int(match.group(2), 16)
    missing = set(wanted) - symbols.keys()
    if missing:
        raise SystemExit(
            f"build: {label} map is missing {', '.join(sorted(missing))}"
        )
    return symbols

resident_symbols = read_symbols(resident_map_path, ("init_enemy",), "resident")
helper_symbols = read_symbols(
    helper_map_path,
    ("rate_reset", "rate_enemy_init_shim", "rate_module_end"),
    "rate helper",
)
resident = open(resident_path, "rb").read()
helper = open(helper_path, "rb").read()

entry = resident_symbols["init_enemy"]
if not 0xC000 <= entry or entry + 3 > 0xE000:
    raise SystemExit(
        f"build: resident init_enemy bytes at ${entry:04X} are outside $C000-$DFFF"
    )
offset = entry - 0xC000
if offset + 3 > len(resident):
    raise SystemExit(
        f"build: resident init_enemy JMP at ${entry:04X} exceeds the resident image"
    )

helper_start = helper_symbols["rate_reset"]
helper_end = helper_symbols["rate_module_end"]
target = helper_symbols["rate_enemy_init_shim"]
if not 0xA000 <= helper_start < target < helper_end <= 0xC000:
    raise SystemExit(
        "build: rate helper symbols are outside their page-$34 image bounds"
    )
if helper_end - helper_start != len(helper):
    raise SystemExit(
        f"build: rate helper map span is {helper_end - helper_start} bytes; "
        f"binary is {len(helper)} bytes"
    )

opcode = resident[offset]
if opcode != 0x7E:
    raise SystemExit(
        f"build: resident init_enemy at ${entry:04X} has opcode ${opcode:02X}; "
        "expected JMP opcode $7E"
    )
emitted_target = int.from_bytes(resident[offset + 1:offset + 3], "big")
if emitted_target != target:
    raise SystemExit(
        f"build: resident init_enemy JMP at ${entry:04X} targets "
        f"${emitted_target:04X}; expected rate_enemy_init_shim ${target:04X}"
    )
print(
    f"build: init_enemy JMP ${entry:04X}->${target:04X} matches "
    "rate_enemy_init_shim"
)
PY
}

pad_cart() {
    local rom="$1"
    python3 - "$rom" "$CART_BYTES" <<'PY'
import sys
path, target = sys.argv[1], int(sys.argv[2])
data = open(path, 'rb').read()
pad = target - len(data)
if pad < 0:
    sys.exit(f"build: ROM is {len(data)} bytes - exceeds {target} byte cart window")
open(path, 'wb').write(data + b'\xff' * pad)
print(f"build: padded {len(data)} -> {target} bytes ({path})")
PY
}

guard_boot_overflow() {
    local map="$1"
    python3 - "$map" "$BOOT_OVERFLOW_START" <<'PY'
import re
import sys
path, limit = sys.argv[1], int(sys.argv[2], 0)
text = open(path, encoding="utf-8").read()
match = re.search(r"^Symbol: boot_image_end .* = ([0-9A-Fa-f]+)$", text, re.MULTILINE)
if not match:
    raise SystemExit("build: boot map is missing boot_image_end")
end = int(match.group(1), 16)
if end > limit:
    raise SystemExit(
        f"build: boot image ends at ${end:04X}; bank-0 overflow starts at ${limit:04X}"
    )
print(f"build: boot image ends at ${end:04X}; overflow starts at ${limit:04X}")
PY
}

guard_generated_loader_intervals() {
    local map="$1"
    local manifest="$2"
    local loader="$3"
    python3 - "$map" "$manifest" "$loader" <<'PY'
import json
import re
import sys

map_path, manifest_path, loader_path = sys.argv[1:]
map_text = open(map_path, encoding="utf-8").read()
loader_text = open(loader_path, encoding="ascii").read()
with open(manifest_path, encoding="ascii") as stream:
    manifest = json.load(stream)

def symbol(name):
    match = re.search(
        rf"^Symbol: {name} .* = ([0-9A-Fa-f]+)$", map_text, re.MULTILINE
    )
    if not match:
        raise SystemExit(f"build: boot map is missing {name}")
    return int(match.group(1), 16)

loader_start = symbol("loader_start")
table_start = symbol("sparse_copy_table_start")
lzss_table_start = symbol("gmc_lzss_stream_table")
table_end = symbol("sparse_copy_table_end")
loader_end = symbol("loader_end")
synthesis_start = symbol("synthesize_perimeter_reset")
table_ram_match = re.search(
    r"^SPARSE_COPY_TABLE_RAM equ \$([0-9A-Fa-f]+)$",
    loader_text,
    re.MULTILINE,
)
if not table_ram_match:
    raise SystemExit("build: generated loader table RAM address is missing")
table_ram = int(table_ram_match.group(1), 16)
lzss_ram = symbol("GMC_LZSS_TABLE_RAM")

relocated_table_start = 0x0300 + table_start - loader_start
relocated_table_end = 0x0300 + table_end - loader_start
relocated_loader_end = 0x0300 + loader_end - loader_start
if relocated_table_end != relocated_loader_end:
    raise SystemExit("build: sparse table is not the final relocated loader data")

reserved = [
    ("active relocated loader code", 0x0300,
     0x0300 + synthesis_start - loader_start),
    ("active sparse copy table", table_ram,
     table_ram + lzss_table_start - table_start),
    ("active LZSS table", lzss_ram, lzss_ram + table_end - lzss_table_start),
    ("perimeter helper allocation", 0x06B2, 0x0800),
    ("stack window", 0x1E00, 0x2000),
]

def overlaps(left, right):
    return left[1] > right[0] and right[1] > left[0]

low_ram = []
for segment in manifest["gmc"]["segments"]:
    if segment["destination_page"] != 0xFF:
        continue
    start = segment["destination_address"]
    end = start + segment["count"]
    interval = (start, end)
    low_ram.append((segment["target"], start, end))
    for name, reserved_start, reserved_end in reserved:
        if (
            name == "perimeter helper allocation" and
            segment["target"] == "perimeter_reset_helper"
        ):
            continue
        if overlaps(interval, (reserved_start, reserved_end)):
            raise SystemExit(
                f"build: generated {segment['target']} destination "
                f"${start:04X}-${end - 1:04X} overlaps {name} "
                f"${reserved_start:04X}-${reserved_end - 1:04X}"
            )

for index, left in enumerate(low_ram):
    for right in low_ram[index + 1:]:
        if overlaps((left[1], left[2]), (right[1], right[2])):
            raise SystemExit(
                "build: generated low-RAM destinations overlap: "
                f"{left[0]} and {right[0]}"
            )

print(
    "loader interval proof: generated low-RAM destinations are disjoint "
    f"from active loader code, sparse table ${table_ram:04X}-"
    f"${table_ram + lzss_table_start - table_start - 1:04X}, "
    f"LZSS table ${lzss_ram:04X}-${lzss_ram + table_end - lzss_table_start - 1:04X}, "
    "helper allocation, and stack"
)
PY
}

guard_presentation_module() {
    local module="$1"
    python3 - "$module" "$PRESENTATION_MODULE_START" "$PRESENTATION_MODULE_LIMIT" <<'PY'
import sys
path, start, limit = sys.argv[1], int(sys.argv[2], 0), int(sys.argv[3], 0)
size = len(open(path, 'rb').read())
if start + size > limit:
    raise SystemExit(
        f"build: presentation module ends at ${start + size:04X}; "
        f"limit is ${limit:04X}"
    )
print(f"build: presentation module {size}/{limit - start} bytes")
PY
}

guard_presentation_helper() {
    local helper="$1"
    python3 - "$helper" "$PRESENTATION_HELPER_START" "$PRESENTATION_HELPER_LIMIT" <<'PY'
import sys
path, start, limit = sys.argv[1], int(sys.argv[2], 0), int(sys.argv[3], 0)
size = len(open(path, 'rb').read())
if start + size > limit:
    raise SystemExit(
        f"build: presentation helper ends at ${start + size:04X}; "
        f"limit is ${limit:04X}"
    )
print(f"build: presentation helper {size}/{limit - start} bytes")
PY
}

guard_instruction_runtime() {
    local helper="$1"
    local label="${2:-instruction runtime}"
    python3 - "$helper" "$INSTRUCTION_RUNTIME_START" "$INSTRUCTION_RUNTIME_LIMIT" "$label" <<'PY'
import sys
path, start, limit, label = sys.argv[1], int(sys.argv[2], 0), int(sys.argv[3], 0), sys.argv[4]
size = len(open(path, 'rb').read())
if start + size > limit:
    raise SystemExit(
        f"build: {label} ends at ${start + size:04X}; "
        f"limit is ${limit:04X}"
    )
print(f"build: {label} {size}/{limit - start} bytes")
PY
}

guard_audio_runtime() {
    local runtime="$1"
    local map="$2"
    python3 - "$runtime" "$map" "$AUDIO_ENGINE_LIMIT" "$AUDIO_RUNTIME_LIMIT" <<'PY'
import re
import sys

runtime_path, map_path, engine_limit, runtime_limit = sys.argv[1:]
engine_limit = int(engine_limit, 0)
runtime_limit = int(runtime_limit, 0)
symbols = {}
pattern = re.compile(r"^Symbol: (audio_engine_start|audio_engine_end) .* = ([0-9A-Fa-f]+)$")
for line in open(map_path, encoding="utf-8"):
    match = pattern.match(line.rstrip())
    if match:
        symbols[match.group(1)] = int(match.group(2), 16)
if set(symbols) != {"audio_engine_start", "audio_engine_end"}:
    raise SystemExit("build: audio map is missing bounded engine symbols")
engine_bytes = symbols["audio_engine_end"] - symbols["audio_engine_start"]
runtime_bytes = len(open(runtime_path, "rb").read())
if engine_bytes > engine_limit:
    raise SystemExit(
        f"build: audio engine is {engine_bytes} bytes; limit is {engine_limit}"
    )
if runtime_bytes > runtime_limit:
    raise SystemExit(
        f"build: audio runtime is {runtime_bytes} bytes; limit is {runtime_limit}"
    )
print(
    f"build: audio engine {engine_bytes}/{engine_limit} bytes; "
    f"page-$3D payload {runtime_bytes}/{runtime_limit} bytes"
)
PY
}

lwasm() {
    local source=""
    local output=""
    local arg
    local label="${__ladybug_lwasm_label[0]:-assembly}"
    for arg in "$@"; do
        case "$arg" in
            --output=*) output="${arg#--output=}" ;;
            *.s) source="$arg" ;;
        esac
    done
    source="${source#"$ROOT"/}"
    output="${output#"$ROOT"/}"
    printf 'build: assemble [%s] %s -> %s\n' "$label" "${source:-unknown-source}" "${output:-default-output}"
    command lwasm -DADAPTIVE_RENDERING="$ADAPTIVE_RENDERING" "$@"
    if [[ "${SOURCE_REFERENCE_RECORDING:-0}" == 1 ]]; then
        python3 "$ROOT/scripts/source_reference/provenance.py" assemble "$ROOT" "$BUILD_DIR" -DADAPTIVE_RENDERING="$ADAPTIVE_RENDERING" "$@"
    fi
}

cmd_build() {
    local -a __ladybug_lwasm_label=(module)
    [[ -f "$SRC_MAIN" ]] || { echo "build: $SRC_MAIN not found" >&2; exit 1; }
    mkdir -p "$BUILD_DIR"
    printf '; Generated by scripts/build.sh; do not edit.\nFEAT011_FIXTURE equ %s\n' "$FEAT011_FIXTURE_CODE" > "$FEAT011_FIXTURE_INC"
    SOURCE_REFERENCE_RECORDING=1
    python3 "$ROOT/scripts/source_reference/provenance.py" begin "$ROOT" "$BUILD_DIR" "$LADYBUG_PROFILE"
    local adaptive_args=()
    local keybinding_args=()
    local intermission_args=()
    if [[ "$ADAPTIVE_RENDERING" == 1 ]]; then
        [[ "$LADYBUG_PROFILE" == complete ]] || { echo "adaptive fit requires complete profile" >&2; exit 1; }
        : > "$BUILD_DIR/ladybug-adaptive-active.bin"
        python3 "$ROOT/scripts/build_adaptive_runtime.py" --phase core --root "$ROOT" --build-dir "$BUILD_DIR"
        adaptive_args=(--adaptive-helper "$BUILD_DIR/ladybug-adaptive-banked.bin")
    fi

    printf 'SHARED_TEXT_ENABLED equ %s\nPRES_STAGE_SLICE equ $B083\nMENU_SCAN equ $B086\nMENU_TICK equ $B089\n' "$COMPLETE_PROFILE" > "$BUILD_DIR/ladybug_shared_mode.inc"
    printf 'SHARED_COLD_PTR equ $1B96\nPRES_MODULE_DRAW_SCORE equ $0000\nPRES_MODULE_DRAW_SCORE_SHORT equ $0000\n' > "$BUILD_DIR/ladybug_shared_link.inc"
    local shared_text_args=()
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then shared_text_args=(--shared-text); fi

    echo "build: profile $LADYBUG_PROFILE; input $LADYBUG_INPUT"

    mkdir -p "$(dirname "$AUDIO_CUE_MANIFEST")"
    cp "$AUDIO_CUE_MANIFEST_SOURCE" "$AUDIO_CUE_MANIFEST"

    python3 "$ROOT/scripts/derive_maze.py" \
        --capture "$ROOT/assets/arcade/maze_capture.json" \
        --raw "$ROOT/assets/arcade/maze_capture.bin" \
        --output "$ROOT/assets/arcade/maze.json" \
        --include "$MAZE_INC"

    python3 "$ROOT/scripts/build_screen.py" \
        --map "$ROOT/tiled/coco-screen.tmx" \
        --maze "$ROOT/assets/arcade/maze.json" \
        --chars "$ROOT/assets/arcade/chars.json" \
        --sprites "$ROOT/assets/arcade/sprites.json" \
        --output "$SCREEN_INC" \
        --resident-output "$RESIDENT_INC" \
        --gate-output "$GATE_TRANSITIONS" \
        --presentation-output "$PRESENTATION_SPARSE"

    python3 "$ROOT/scripts/build_presentation.py" \
        "${shared_text_args[@]}" \
        --tiled-dir "$ROOT/tiled" \
        --chars "$ROOT/assets/arcade/chars.json" \
        --gameplay-map "$ROOT/tiled/coco-screen.tmx" \
        --gameplay-maze "$ROOT/assets/arcade/maze.json" \
        --gameplay-chars "$ROOT/assets/arcade/chars.json" \
        --gameplay-sprites "$ROOT/assets/arcade/sprites.json" \
        --demo-route "$ROOT/assets/arcade/demo_route.json" \
        --demo-walk "$DEMO_WALK" \
        --output "$PRESENTATION_COLD" \
        --include-output "$PRESENTATION_INC" \
        --hud-layout-output "$HUD_LAYOUT_INC" \
        --manifest-output "$PRESENTATION_MANIFEST" \
        --actor-record-output "$PRESENTATION_ACTOR_RECORDS" \
        --actor-underlay-output "$PRESENTATION_ACTOR_UNDERLAYS" \
        --tile-patch-output "$PRESENTATION_TILE_PATCHES" \
        --timer-record-output "$PRESENTATION_TIMER_RECORDS" \
        --development-profile "$BUG011_DEVELOPMENT_PROFILE" \
        --complete-profile "$COMPLETE_PROFILE" \
        --highscore-test-profile "$HIGHSCORE_TEST_PROFILE"

    python3 "$ROOT/scripts/build_event_asset_bundle.py" \
        --special-map "$ROOT/tiled/coco-special-screen.tmx" \
        --extra-map "$ROOT/tiled/coco-extra-screen.tmx" \
        --tileset "$ROOT/tiled/arcade-event-tiles.tsx" \
        --tilesheet "$ROOT/tiled/arcade-event-tiles.png" \
        --sprites "$ROOT/assets/arcade/sprites.json" \
        --event-output "$EVENT_ART_RAW" \
        --event-page25-output "$EVENT_PAGE25_RAW" \
        --event-page26-output "$EVENT_PAGE26_RAW" \
        --include-output "$EVENT_ASSETS_INC" \
        --dinosaur-output "$DINOSAUR_ART_RAW" \
        --manifest-output "$EVENT_ASSETS_MANIFEST"

    python3 - "$PRESENTATION_MANIFEST" "$PRESENTATION_RESIDENT_INC" "$BUG011_DEVELOPMENT_PROFILE" <<'PY'
import json
import sys

manifest_path, output_path, development = sys.argv[1:]
manifest = json.loads(open(manifest_path, encoding="ascii").read())
offsets = manifest["map_stream_offsets"]
node_tiles = manifest["high_score_name_entry"]["node_tile_ids"]
if len(offsets) != 9:
    raise SystemExit("build: expected nine presentation map offsets")
screen_modes = (2, 3, 6, 5, 7, 8, 5, 5, 5) if int(development) else (2, 6, 6, 5, 7, 8, 5, 5, 5)
lines = [
    "; Generated resident-owned presentation constants.",
    "presentation_map_stream_offsets",
    "        fdb     " + ",".join(f"${value:04X}" for value in offsets),
    "presentation_screen_modes",
    "        fcb     " + ",".join(str(value) for value in screen_modes),
    "presentation_scan_drives",
    "        fcb     $FD,$DF,$BF",
    "presentation_scan_bits",
    "        fcb     $01,$02,$04",
    "        ifne    HIGHSCORE_TEST_PROFILE",
    "presentation_name_node_tiles",
    "        fcb     " + ",".join(f"${value:02X}" for value in node_tiles),
    "        endc",
    "",
]
open(output_path, "w", encoding="ascii").write("\n".join(lines))
PY

    python3 "$ROOT/scripts/build_audio.py" --backend "$LADYBUG_AUDIO" \
        --output "$BUILD_DIR/audio_data_${LADYBUG_AUDIO}.inc"
    printf 'AUDIO_DRIVER equ %s\n' "$AUDIO_DRIVER" > "$BUILD_DIR/audio_backend.inc"
    printf '        include "audio_data_%s.inc"\n' "$LADYBUG_AUDIO" > "$BUILD_DIR/audio_cues.inc"

    lwasm -9 --format=raw \
          --output="$AUDIO_RUNTIME" \
          --list="$AUDIO_RUNTIME_LST" \
          --symbols \
          --map="$AUDIO_RUNTIME_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          -I "$ROOT/assets/arcade/audio" \
          "$AUDIO_RUNTIME_SRC"
    guard_audio_runtime "$AUDIO_RUNTIME" "$AUDIO_RUNTIME_MAP"

    python3 - "$AUDIO_RUNTIME_MAP" "$AUDIO_SYMBOLS" "$AUDIO_RUNTIME" <<'PY'
import re
import sys

map_path, output_path, runtime_path = sys.argv[1:]
symbols = {}
for line in open(map_path, encoding="utf-8"):
    match = re.match(
        r"^Symbol: (audio_engine_start|audio_engine_end|audio_install_page) .* = ([0-9A-Fa-f]+)$",
        line.rstrip(),
    )
    if match:
        symbols[match.group(1)] = int(match.group(2), 16)
if set(symbols) != {"audio_engine_start", "audio_engine_end", "audio_install_page"}:
    raise SystemExit("build: audio symbols missing required placement symbols")
engine_bytes = symbols["audio_engine_end"] - symbols["audio_engine_start"]
runtime_bytes = len(open(runtime_path, "rb").read())
key_service_exec = max(0xBA00, 0xA000 + runtime_bytes)
with open(output_path, "w", encoding="ascii") as handle:
    handle.write("; Generated audio runtime placement constants.\n")
    handle.write(f"AUDIO_ENGINE_BYTES equ {engine_bytes}\n")
    handle.write(f"AUDIO_RUNTIME_BYTES equ {runtime_bytes}\n")
    handle.write("AUDIO_RUNTIME_PAGE equ $3D\n")
    handle.write("AUDIO_RUNTIME_ADDRESS equ $A000\n")
    handle.write(f"AUDIO_INSTALL_EXEC equ ${symbols['audio_install_page']:04X}\n")
    handle.write(f"KEY_SERVICE_EXEC equ ${key_service_exec:04X}\n")
    handle.write("HUD_WORD_EXEC equ $BF00\n")
    handle.write("HUD_ENTRY_SCORE_EXEC equ $BF02\n")
PY

    if [[ "$ADAPTIVE_RENDERING" == 1 ]]; then
        python3 "$ROOT/scripts/build_adaptive_runtime.py" --phase audio --root "$ROOT" --build-dir "$BUILD_DIR"
    fi

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 "$ROOT/scripts/verify_shared_text.py" --build-dir "$BUILD_DIR"
    else
    python3 "$ROOT/scripts/verify_presentation.py" \
        --tiled-dir "$ROOT/tiled" \
        --chars "$ROOT/assets/arcade/chars.json" \
        --gameplay-map "$ROOT/tiled/coco-screen.tmx" \
        --gameplay-maze "$ROOT/assets/arcade/maze.json" \
        --gameplay-chars "$ROOT/assets/arcade/chars.json" \
        --gameplay-sprites "$ROOT/assets/arcade/sprites.json" \
        --demo-route "$ROOT/assets/arcade/demo_route.json" \
        --demo-walk "$DEMO_WALK" \
        --payload "$PRESENTATION_COLD" \
        --manifest "$PRESENTATION_MANIFEST" \
        --tile-patches "$PRESENTATION_TILE_PATCHES" \
        --development-profile "$BUG011_DEVELOPMENT_PROFILE" \
        --complete-profile "$COMPLETE_PROFILE" \
        --highscore-test-profile "$HIGHSCORE_TEST_PROFILE"
    fi

    python3 "$ROOT/scripts/verify_bug016_presentation_layers.py" \
        --tiled-dir "$ROOT/tiled" \
        --manifest "$PRESENTATION_MANIFEST"

    __ladybug_lwasm_label[0]="initial resident image"
    lwasm -9 --format=raw \
          -DBUG011_DEVELOPMENT_PROFILE="$BUG011_DEVELOPMENT_PROFILE" \
          -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
          -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
          -DHIGHSCORE_PHASE_HELPER=0 \
          -DPRESENTATION_NAME_ENTRY_DATA=0 \
          -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
          --output="$RUNTIME_ROM" \
          --list="$LST" \
          --symbols \
          --map="$MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$SRC_MAIN"
    __ladybug_lwasm_label[0]="module"

    guard_layout "$MAP" "$RUNTIME_ROM"
    pad_cart "$RUNTIME_ROM"

    python3 - "$MAP" "$RUNTIME_SYMBOLS" "$COMPLETE_PROFILE" <<'PY'
import re
import sys
source, output, complete = sys.argv[1:]
complete = int(complete)
wanted = {
    'ai_chase_candidate',
    'resident_enemy_player_contact',
    'blit_packed_sprite', 'draw_vegetable_fb', 'restore_angel_col9', 'restore_player',
    'draw_death_frame', 'draw_entities', 'draw_maze_state_cell',
    'draw_perimeter_box', 'draw_player',
    'draw_recolored_map_tile', 'draw_score_popup', 'draw_screen',
    'erase_entity_footprints', 'perimeter_box_coordinates', 'save_player',
    'draw_gate', 'draw_gate_diagonal', 'draw_gate_entities',
    'draw_gate_transition', 'draw_all_gates', 'framebuffer_project_gate_only',
    'mark_gate_enemy_overlap', 'repair_settled_entity_gates',
    'gate_redraw_neighbors',
    'gate_render_hidden', 'maze_gate_owner',
    'maze_gates', 'maze_nav',
    'restore_entity_footprint', 'sprite_attr0_pairs', 'sprite_blue_pairs', 'object_masks',
    'reload_enemy_box_timer', 'reset_enemy_state',
    'sync_entity_cache_colour', 'render_entity_colour',
    'restore_gate_diagonal_dots', 'vegetable_sprites',
}
if not complete:
    wanted.update({'draw_hud', 'draw_lives', 'draw_multiplier_hud', 'draw_word_progress_hud'})
else:
    wanted.update({'draw_entry_score_flash', 'HUD_ENTRY_SCORE_PENS', 'skull_render_back'})
symbols = {}
for line in open(source, encoding='utf-8'):
    match = re.match(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in wanted:
        symbols[match.group(1)] = match.group(2)
missing = wanted - symbols.keys()
if missing:
    raise SystemExit('build: enemy module symbols missing: ' + ', '.join(sorted(missing)))
with open(output, 'w', encoding='ascii') as handle:
    for name in sorted(symbols):
        handle.write(f'{name} equ ${symbols[name]}\n')
PY

    python3 - "$MAP" "$PRESENTATION_SYMBOLS" "$HIGHSCORE_TEST_PROFILE" "$COMPLETE_PROFILE" <<'PY'
import re
import sys
source, output, highscore_test, complete = sys.argv[1:]
wanted = {
    'init_game_state': 'PRES_MAIN_INIT',
    'init_maze_state': 'PRES_MAIN_MAZE',
    'init_gate_state': 'PRES_MAIN_GATES',
    'init_entities': 'PRES_MAIN_ENTITIES',
    'init_player': 'PRES_MAIN_PLAYER',
    'init_enemy': 'PRES_MAIN_ENEMY',
    'can_move': 'PRES_MAIN_CAN_MOVE',
    'read_joystick': 'PRES_MAIN_READ_JOY',
    'player_tick': 'PRES_MAIN_PLAYER_TICK',
    'enemy_tick': 'PRES_MAIN_ENEMY_TICK',
    'death_tick': 'PRES_MAIN_DEATH',
    'render_frame': 'PRES_MAIN_RENDER',
    'next_stage': 'PRES_MAIN_NEXT_STAGE',
    'save_player': 'PRES_MAIN_SAVE_PLAYER',
    'restore_player': 'PRES_MAIN_RESTORE_PLAYER',
    'blit_tile': 'PRES_MAIN_BLIT_TILE',
}
if int(highscore_test):
    wanted.update({
        'presentation_map_stream_offsets': 'PRES_MAIN_MAP_STREAM_OFFSETS',
        'presentation_screen_modes': 'PRES_MAIN_SCREEN_MODES',
        'presentation_scan_drives': 'PRES_MAIN_SCAN_DRIVES',
        'presentation_scan_bits': 'PRES_MAIN_SCAN_BITS',
        'presentation_name_node_tiles': 'PRES_MAIN_NAME_NODE_TILES',
    })
if int(complete):
    wanted.update({
        'name_late_turn': 'PRES_MAIN_NAME_LATE_TURN',
        'tp_call': 'PRES_MAIN_TP_CALL',
        'tp_new_session': 'TP_MAIN_NEW_SESSION',
        'tp_name_next': 'TP_MAIN_NAME_NEXT',
        'tp_after_over': 'TP_MAIN_AFTER_OVER',
        'tp_gameplay_reentry': 'TP_MAIN_GAMEPLAY_REENTRY',
        'presentation_dispatch': 'PRES_MAIN_STATIC_TEXT',
        'dynamic_dispatch': 'PRES_MAIN_DYNAMIC_TEXT',
        'shared_mask': 'PRES_MAIN_SHARED_MASK',
        'draw_shared_hud': 'PRES_MAIN_SHARED_HUD',
        'hud_snapshot_capture_player': 'PRES_MAIN_HUD_CAPTURE_PLAYER',
        'check_special_bonus_life': 'PRES_MAIN_CHECK_SPECIAL_BONUS_LIFE',
        'HUD_P1_STAGE': 'HUD_P1_STAGE',
        'HUD_PLAYER_VALID': 'HUD_PLAYER_VALID',
        'PRESENTATION_HUD_DRAW_PRIMARY': 'PRESENTATION_HUD_DRAW_PRIMARY',
        'PRESENTATION_HUD_DRAW_LIVES': 'PRESENTATION_HUD_DRAW_LIVES',
        'PRESENTATION_HUD_DRAW_MULTIPLIER': 'PRESENTATION_HUD_DRAW_MULTIPLIER',
        'PRESENTATION_HUD_DRAW_SPECIAL': 'PRESENTATION_HUD_DRAW_SPECIAL',
        'PRESENTATION_HUD_DRAW_EXTRA': 'PRESENTATION_HUD_DRAW_EXTRA',
        'PRESENTATION_HUD_DRAW_ALL': 'PRESENTATION_HUD_DRAW_ALL',
        'hud_snapshot_refresh_top': 'PRES_MAIN_HUD_TOP_REFRESH',
        'install_phase_tiles_for_screen': 'PRES_MAIN_INSTALL_PHASE_TILES',
        'read_stage_letter_variants': 'PRES_MAIN_READ_STAGE_LETTERS',
        'presentation_key_service': 'PRES_MAIN_KEY_SERVICE',
        'presentation_page24_resume': 'PRES_MAIN_PAGE24_RESUME',
        'presentation_map_stream_offsets': 'PRES_MAIN_MAP_STREAM_OFFSETS',
        'presentation_screen_modes': 'PRES_MAIN_SCREEN_MODES',
        'presentation_scan_drives': 'PRES_MAIN_SCAN_DRIVES',
        'presentation_scan_bits': 'PRES_MAIN_SCAN_BITS',
    })
symbols = {}
for line in open(source, encoding='utf-8'):
    match = re.match(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in wanted:
        symbols[wanted[match.group(1)]] = match.group(2)
missing = set(wanted.values()) - symbols.keys()
if missing:
    raise SystemExit('build: presentation symbols missing: ' + ', '.join(sorted(missing)))
with open(output, 'w', encoding='ascii') as handle:
    for name in sorted(symbols):
        if name.startswith('PRESENTATION_HUD_DRAW_'):
            handle.write(f'        ifndef {name}\n')
            handle.write(f'{name} equ ${symbols[name]}\n')
            handle.write('        endc\n')
        else:
            handle.write(f'{name} equ ${symbols[name]}\n')
PY

    lwasm -9 --format=raw \
          -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
          --output="$ENEMY_ROM" \
          --list="$ENEMY_LST" \
          --symbols \
          --map="$ENEMY_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$ENEMY_SRC"

    lwasm -9 --format=raw \
          --output="$ENEMY_HELPER" \
          --list="$ENEMY_HELPER_LST" \
          --symbols \
          --map="$ENEMY_HELPER_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$ENEMY_HELPER_SRC"

    python3 - "$ENEMY_HELPER" "$ENEMY_HELPER_MAP" <<'PY'
import re
import sys
binary, map_path = sys.argv[1:]
data = open(binary, "rb").read()
symbols = {}
for line in open(map_path, encoding="utf-8"):
    match = re.match(
        r"^Symbol: (enemy_page34_end|enemy_frame_number|efn_cache_guard|efn_normal|efn_preview) .* = ([0-9A-Fa-f]+)$",
        line.rstrip(),
    )
    if match:
        symbols[match.group(1)] = int(match.group(2), 16)
expected = {
    "efn_cache_guard": 0xA8A0,
    "efn_normal": 0xA8AC,
    "efn_preview": 0xA8C5,
    "enemy_frame_number": 0xA8D2,
    "enemy_page34_end": 0xA8F7,
}
if len(data) != 87 or symbols != expected:
    raise SystemExit(
        f"build: page-$34 enemy helper must be 87 bytes at {expected}, "
        f"got {len(data)} bytes and {symbols}"
    )
if 0xA8A0 + len(data) > 0xA8FD:
    raise SystemExit("build: page-$34 enemy helper overlaps reserved logo state")
print("build: page-$34 enemy helper 87/93 bytes at $A8A0-$A8F6; six bytes remain")
PY

    python3 "$ROOT/scripts/source_reference/provenance.py" prepare "$ROOT" "$BUILD_DIR" "$RATE_HELPER_SRC"
    lwasm -9 --format=raw \
          --output="$RATE_HELPER" \
          --list="$RATE_HELPER_LST" \
          --symbols \
          --map="$RATE_HELPER_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$RATE_HELPER_SRC"

    python3 - "$ENEMY_MAP" "$PRESENTATION_SYMBOLS" <<'PY'
import re
import sys
source, output = sys.argv[1:]
wanted = {
    'framebuffer_prepare_back': 'PRES_MAIN_FB_PREPARE',
    'framebuffer_finish_back': 'PRES_MAIN_FB_FINISH',
    'framebuffer_capture_back': 'PRES_MAIN_FB_CAPTURE',
}
symbols = {}
for line in open(source, encoding='utf-8'):
    match = re.match(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in wanted:
        symbols[wanted[match.group(1)]] = match.group(2)
missing = set(wanted.values()) - symbols.keys()
if missing:
    raise SystemExit('build: enemy framebuffer symbols missing: ' + ', '.join(sorted(missing)))
with open(output, 'a', encoding='ascii') as handle:
    for name in sorted(symbols):
        handle.write(f'{name} equ ${symbols[name]}\n')
PY

    PRESENTATION_INSTRUCTION_RUNTIME_BYTES="$((INSTRUCTION_RUNTIME_LIMIT - INSTRUCTION_RUNTIME_START))"
    AUX_RUNTIME_STAGE_BASE="$((0xA422))" # fixed auxiliary slot, independent of logo compression
    INSTRUCTION_RUNTIME_STAGE_ADDRESS="$AUX_RUNTIME_STAGE_BASE"
    HIGHSCORE_RUNTIME_STAGE_ADDRESS="$((0xA880))"
    HIGHSCORE_PHASE_HELPER_ADDRESS="$((0xAC40))"
    HIGHSCORE_PHASE_HELPER_RESUME="$((0xAD00))"
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        DEMO_RUNTIME_STAGE_ADDRESS="$((AUX_RUNTIME_STAGE_BASE + PRESENTATION_INSTRUCTION_RUNTIME_BYTES))"
    else
        DEMO_RUNTIME_STAGE_ADDRESS="$AUX_RUNTIME_STAGE_BASE"
    fi

    __ladybug_lwasm_label[0]="provisional presentation runtime"
    lwasm -9 --format=raw \
          -DBUG011_DEVELOPMENT_PROFILE="$BUG011_DEVELOPMENT_PROFILE" \
          -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
          -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
          -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
          -DPRESENTATION_INSTRUCTION_RUNTIME_ADDRESS="$INSTRUCTION_RUNTIME_STAGE_ADDRESS" \
          -DPRESENTATION_INSTRUCTION_RUNTIME_BYTES="$PRESENTATION_INSTRUCTION_RUNTIME_BYTES" \
          -DPRESENTATION_DEMO_RUNTIME_ADDRESS="$DEMO_RUNTIME_STAGE_ADDRESS" \
          -DPRESENTATION_DEMO_RUNTIME_BYTES=0 \
          -DPRESENTATION_HIGHSCORE_RUNTIME_ADDRESS="$HIGHSCORE_RUNTIME_STAGE_ADDRESS" \
          -DPRESENTATION_HIGHSCORE_RUNTIME_BYTES=0 \
          -DPRESENTATION_TILE_PATCH_STAGE_ADDRESS=0 \
          -DPRESENTATION_NAME_ENTRY_DATA=0 \
          --output="$PRESENTATION_MODULE" \
          --list="$PRESENTATION_MODULE_LST" \
          --symbols \
          --map="$PRESENTATION_MODULE_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$PRESENTATION_MODULE_SRC"
    __ladybug_lwasm_label[0]="module"
    guard_presentation_module "$PRESENTATION_MODULE"

    python3 - "$PRESENTATION_MODULE_MAP" "$PRESENTATION_SYMBOLS" <<'PY'
import re
import sys
source, output = sys.argv[1:]
symbols = {}
wanted = {
    'draw_actor_overlay': 'PRES_MODULE_DRAW_ACTOR',
    'map_back': 'PRES_MODULE_MAP_BACK',
    'draw_tile_id': 'PRES_MODULE_DRAW_TILE',
    'draw_score_value': 'PRES_MODULE_DRAW_SCORE',
    'draw_score_value_short': 'PRES_MODULE_DRAW_SCORE_SHORT',
    'cold_ptr': 'PRES_MODULE_COLD_PTR',
    'draw_raw_tile': 'PRES_MODULE_DRAW_RAW_TILE',
    'colour_tile': 'PRES_MODULE_COLOUR_TILE',
    'colour_surface': 'PRES_MODULE_COLOUR_SURFACE',
    'start_screen': 'PRES_MODULE_START_SCREEN',
}
for line in open(source, encoding='utf-8'):
    match = re.match(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in wanted:
        symbols[wanted[match.group(1)]] = match.group(2)
required = {
    'PRES_MODULE_DRAW_ACTOR', 'PRES_MODULE_MAP_BACK',
    'PRES_MODULE_DRAW_TILE', 'PRES_MODULE_COLD_PTR', 'PRES_MODULE_DRAW_RAW_TILE',
    'PRES_MODULE_DRAW_SCORE',
    'PRES_MODULE_DRAW_SCORE_SHORT',
    'PRES_MODULE_COLOUR_TILE', 'PRES_MODULE_COLOUR_SURFACE',
    'PRES_MODULE_START_SCREEN',
}
if set(symbols) != required:
    raise SystemExit('build: presentation module symbols missing: ' + ', '.join(sorted(required - set(symbols))))
with open(output, 'a', encoding='ascii') as handle:
    for name, value in symbols.items():
        if name == 'PRES_MODULE_DRAW_TILE':
            original = open(output, encoding='ascii').read()
            match = re.search(r'^PRES_MAIN_DYNAMIC_TEXT equ \$([0-9A-Fa-f]+)$', original, re.M)
            if match: value = match.group(1)
        handle.write(f'{name} equ ${value}\n')
from pathlib import Path
Path(output).with_name('ladybug_shared_link.inc').write_text(
    f"SHARED_COLD_PTR equ ${symbols['PRES_MODULE_COLD_PTR']}\n"
    f"PRES_MODULE_DRAW_SCORE equ ${symbols['PRES_MODULE_DRAW_SCORE']}\n"
    f"PRES_MODULE_DRAW_SCORE_SHORT equ ${symbols['PRES_MODULE_DRAW_SCORE_SHORT']}\n")
PY

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        # Resolve the module's cold-pointer entry without pinning a historical PC.
        # All imported resident entries retain the same layout in this link pass.
        __ladybug_lwasm_label[0]="resident symbol refresh"
        lwasm -9 --format=raw \
            -DBUG011_DEVELOPMENT_PROFILE="$BUG011_DEVELOPMENT_PROFILE" \
            -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
            -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
            -DHIGHSCORE_PHASE_HELPER=0 -DPRESENTATION_NAME_ENTRY_DATA=0 \
            -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
            --output="$RUNTIME_ROM" --list="$LST" --symbols --map="$MAP" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$SRC_MAIN"
        guard_layout "$MAP" "$RUNTIME_ROM"
        pad_cart "$RUNTIME_ROM"
        __ladybug_lwasm_label[0]="module"
    fi

    __ladybug_lwasm_label[0]="module"
    lwasm -9 --format=raw \
          -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
          -DHIGHSCORE_PHASE_HELPER=0 \
          -DCOMPLETE_PHASE_AUX=0 \
          -DHIGHSCORE_PHASE_HELPER_ADDRESS="$HIGHSCORE_PHASE_HELPER_ADDRESS" \
          -DHIGHSCORE_PHASE_HELPER_RESUME="$HIGHSCORE_PHASE_HELPER_RESUME" \
          -DPRESENTATION_NAME_ENTRY_DATA=0 \
          --output="$DEMO_RUNTIME" \
          --list="$DEMO_RUNTIME_LST" \
          --symbols \
          --map="$DEMO_RUNTIME_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$DEMO_RUNTIME_SRC"
    guard_instruction_runtime "$DEMO_RUNTIME" "demo runtime"
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        lwasm -9 --format=raw \
              -DHIGHSCORE_TEST_PROFILE=1 \
              -DHIGHSCORE_PHASE_HELPER=0 \
              -DCOMPLETE_PHASE_AUX=1 \
              -DHIGHSCORE_PHASE_HELPER_ADDRESS="$HIGHSCORE_PHASE_HELPER_ADDRESS" \
              -DHIGHSCORE_PHASE_HELPER_RESUME="$HIGHSCORE_PHASE_HELPER_RESUME" \
              -DPRESENTATION_NAME_ENTRY_DATA=0 \
              --output="$HIGHSCORE_RUNTIME" \
              --list="$HIGHSCORE_RUNTIME_LST" \
              --symbols --map="$HIGHSCORE_RUNTIME_MAP" \
              -I "$BUILD_DIR" -I "$ROOT/src" "$DEMO_RUNTIME_SRC"
        guard_instruction_runtime "$HIGHSCORE_RUNTIME" "high-score runtime"
        python3 - "$HIGHSCORE_RUNTIME_MAP" "$PRESENTATION_SYMBOLS" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
exports = {
    'ranking_slice': 'PRES_RANKING_SLICE',
    'highscore_prepare_back': 'PRES_HIGHSCORE_FB_PREPARE',
    'highscore_finish_back': 'PRES_HIGHSCORE_FB_FINISH',
}
with open(sys.argv[2], 'a') as handle:
    for source, exported in exports.items():
        match = re.search(rf'^Symbol: {source} .* = ([0-9A-Fa-f]+)$', text, re.M)
        if match is None: raise SystemExit(f'{source} export missing')
        handle.write(f'{exported} equ ${match[1]}\n')
PY
        python3 - "$HIGHSCORE_RUNTIME" <<'PY'
import sys
size = len(open(sys.argv[1], "rb").read())
if size > 0x398:
    raise SystemExit(f"build: high-score runtime is {size} bytes; $0300-$0697 limit is 920")
PY
        lwasm -9 --format=raw \
              -DHIGHSCORE_TEST_PROFILE=1 \
              -DHIGHSCORE_PHASE_HELPER=1 \
              -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
              -DCOMPLETE_PHASE_AUX=1 \
              -DHIGHSCORE_PHASE_HELPER_ADDRESS="$HIGHSCORE_PHASE_HELPER_ADDRESS" \
              -DHIGHSCORE_PHASE_HELPER_RESUME="$HIGHSCORE_PHASE_HELPER_RESUME" \
              -DPRESENTATION_NAME_ENTRY_DATA=0 \
              --output="$HIGHSCORE_HELPER" \
              --list="$HIGHSCORE_HELPER_LST" \
              --symbols --map="$HIGHSCORE_HELPER_MAP" \
              -I "$BUILD_DIR" -I "$ROOT/src" "$DEMO_RUNTIME_SRC"
        python3 - "$HIGHSCORE_HELPER" "$HIGHSCORE_HELPER_MAP" "$HIGHSCORE_PHASE_HELPER_ADDRESS" "$HIGHSCORE_PHASE_HELPER_RESUME" <<'PY'
import re
import sys

helper_path, map_path = sys.argv[1:3]
start = int(sys.argv[3])
resume = int(sys.argv[4])
helper = open(helper_path, "rb").read()
map_text = open(map_path, encoding="ascii").read()

def symbol(name):
    match = re.search(rf"^Symbol: {re.escape(name)} .* = ([0-9A-Fa-f]+)$", map_text, re.MULTILINE)
    if match is None:
        raise SystemExit(f"build: high-score helper map is missing {name}")
    return int(match.group(1), 16)

gap = symbol("highscore_phase_helper_gap")
after_gap = symbol("highscore_after_tile")
end = symbol("highscore_phase_helper_end")
expected_size = end - start
if len(helper) != expected_size:
    raise SystemExit(
        f"build: high-score helper raw layout is {len(helper)} bytes; "
        f"map span ${start:04X}-${end - 1:04X} requires {expected_size}"
    )
if after_gap != resume:
    raise SystemExit(
        f"build: high-score helper continuation is ${after_gap:04X}; "
        f"expected ${resume:04X}"
    )
gap_bytes = helper[gap - start:resume - start]
if len(gap_bytes) != resume - gap or any(gap_bytes):
    raise SystemExit(
        f"build: high-score helper reserved gap ${gap:04X}-${resume - 1:04X} "
        "is absent or nonzero"
    )
PY
    else
        : > "$HIGHSCORE_RUNTIME"
        : > "$HIGHSCORE_HELPER"
    fi
    local options_args=()
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 - "$HIGHSCORE_HELPER_MAP" "$BUILD_DIR/ladybug_options_imports.inc" <<'PY'
import re
import sys
names = {"stage_panel_text", "menu_paint_rows", "menu_option_rows", "menu_options_fields",
         "menu_difficulty_values", "menu_bonus_off_value", "menu_idle", "menu_redraw",
         "menu_change", "stage_panel_char"}
symbols = dict((name, int(value, 16)) for name, value in re.findall(
    r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$", open(sys.argv[1]).read(), re.M))
if not names <= symbols.keys():
    raise SystemExit("build: Options imports missing from High Score helper")
with open(sys.argv[2], "w") as output:
    output.write("; Generated page-$24 Options imports from the current helper map.\n")
    for name in sorted(names):
        output.write(f"{name} equ ${symbols[name]:04X}\n")
PY
        lwasm -9 --format=raw --symbols \
            --output="$OPTIONS_RUNTIME" --map="$OPTIONS_RUNTIME_MAP" \
            --list="$BUILD_DIR/ladybug-options-runtime.lst" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$ROOT/src/options_runtime.s"
        python3 - "$OPTIONS_RUNTIME" "$OPTIONS_RUNTIME_MAP" "$HIGHSCORE_HELPER" <<'PY'
import re
import sys
from pathlib import Path
symbols = dict((name, int(value, 16)) for name, value in re.findall(
    r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$", Path(sys.argv[2]).read_text(), re.M))
size = Path(sys.argv[1]).stat().st_size
if (symbols["options_phase_start"] != 0xBCD0 or
        symbols["options_paint"] != 0xBCD0 or symbols["options_cycle"] != 0xBCD3 or
        symbols["options_phase_end"] != 0xBCD0 + size or not 0 < size <= 0x2B0):
    raise SystemExit("build: Options tail exceeds $BCD0-$BF7F or fixed entry ABI moved")
if Path(sys.argv[3]).stat().st_size > 3264:
    raise SystemExit("build: High Score helper exceeds 3264 bytes")
print(f"build: Options tail {size}/688 bytes; High Score helper {Path(sys.argv[3]).stat().st_size}/3264 bytes")
PY
        lwasm -9 --format=raw --symbols \
            --output="$BUILD_DIR/ladybug-sound-panel.bin" \
            --map="$BUILD_DIR/ladybug-sound-panel.map" \
            --list="$BUILD_DIR/ladybug-sound-panel.lst" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$ROOT/src/sound_panel.s"
        options_args=(--options-runtime "$OPTIONS_RUNTIME")
    fi
    PRESENTATION_TILE_PATCH_STAGE_ADDRESS=\$BF80

    __ladybug_lwasm_label[0]="final presentation runtime"
    lwasm -9 --format=raw \
          -DBUG011_DEVELOPMENT_PROFILE="$BUG011_DEVELOPMENT_PROFILE" \
          -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
          -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
          -DPRESENTATION_INSTRUCTION_RUNTIME_ADDRESS="$INSTRUCTION_RUNTIME_STAGE_ADDRESS" \
          -DPRESENTATION_INSTRUCTION_RUNTIME_BYTES="$PRESENTATION_INSTRUCTION_RUNTIME_BYTES" \
          -DPRESENTATION_DEMO_RUNTIME_ADDRESS="$DEMO_RUNTIME_STAGE_ADDRESS" \
          -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
          -DPRESENTATION_DEMO_RUNTIME_BYTES="$(wc -c < "$DEMO_RUNTIME")" \
          -DPRESENTATION_HIGHSCORE_RUNTIME_ADDRESS="$HIGHSCORE_RUNTIME_STAGE_ADDRESS" \
          -DPRESENTATION_HIGHSCORE_RUNTIME_BYTES="$(wc -c < "$HIGHSCORE_RUNTIME")" \
          -DPRESENTATION_TILE_PATCH_STAGE_ADDRESS="$PRESENTATION_TILE_PATCH_STAGE_ADDRESS" \
          -DPRESENTATION_NAME_ENTRY_DATA=0 \
          --output="$PRESENTATION_MODULE" \
          --list="$PRESENTATION_MODULE_LST" \
          --symbols \
          --map="$PRESENTATION_MODULE_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$PRESENTATION_MODULE_SRC"
    __ladybug_lwasm_label[0]="module"
    guard_presentation_module "$PRESENTATION_MODULE"

    rm -f "$INSTRUCTION_RUNTIME.new"
    lwasm -9 --format=raw \
          -DHIGHSCORE_TEST_PROFILE=0 \
          -DPRESENTATION_NAME_ENTRY_DATA=0 \
          --output="$INSTRUCTION_RUNTIME.new" \
          --list="$INSTRUCTION_RUNTIME_LST" \
          --symbols \
          --map="$INSTRUCTION_RUNTIME_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$INSTRUCTION_RUNTIME_SRC"
    guard_instruction_runtime "$INSTRUCTION_RUNTIME.new"
    mv -f "$INSTRUCTION_RUNTIME.new" "$INSTRUCTION_RUNTIME"
    python3 - "$INSTRUCTION_RUNTIME" "$PRESENTATION_INSTRUCTION_RUNTIME_BYTES" <<'PY'
import sys
path, size = sys.argv[1], int(sys.argv[2])
data = open(path, "rb").read()
open(path, "wb").write(data.ljust(size, b"\x00"))
PY

    lwasm -9 --format=raw \
          --output="$PERIMETER_HELPER" \
          --list="$PERIMETER_HELPER_LST" \
          --symbols \
          --map="$PERIMETER_HELPER_MAP" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$PERIMETER_HELPER_SRC"
    guard_presentation_helper "$PERIMETER_HELPER"

    if [[ "$ADAPTIVE_RENDERING" == 1 ]]; then
        python3 "$ROOT/scripts/build_adaptive_runtime.py" --phase link --root "$ROOT" --build-dir "$BUILD_DIR" --input-joystick "$INPUT_JOYSTICK"
        guard_audio_runtime "$AUDIO_RUNTIME" "$AUDIO_RUNTIME_MAP"
        guard_layout "$MAP" "$RUNTIME_ROM"
        pad_cart "$RUNTIME_ROM"
    fi

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 - "$MAP" "$RUNTIME_SYMBOLS" <<'PY'
import re
import sys

map_path, aliases_path = sys.argv[1:]
names = ('sprite_attr0_pairs', 'sprite_blue_pairs')
final = {}
for line in open(map_path, encoding='ascii'):
    match = re.match(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in names:
        final[match.group(1)] = int(match.group(2), 16)
aliases = {}
for line in open(aliases_path, encoding='ascii'):
    match = re.match(r'^([A-Za-z_][A-Za-z0-9_]*) equ \$([0-9A-Fa-f]+)$', line.rstrip())
    if match and match.group(1) in names:
        aliases[match.group(1)] = int(match.group(2), 16)
missing = (set(names) - final.keys()) | (set(names) - aliases.keys())
if missing:
    raise SystemExit('build: final High Score palette symbols missing: ' + ', '.join(sorted(missing)))
mismatches = [name for name in names if final[name] != aliases[name]]
if mismatches:
    detail = ', '.join(f'{name} alias=${aliases[name]:04X} final=${final[name]:04X}'
                       for name in mismatches)
    raise SystemExit('build: stale High Score helper palette address: ' + detail)
print('build: High Score helper palette aliases match the final resident map')
PY
    fi

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        lwasm -9 --format=raw \
              --output="$HUD_WORD_HELPER" \
              --list="$HUD_WORD_HELPER_LST" \
              --symbols \
              --map="$HUD_WORD_HELPER_MAP" \
              -I "$BUILD_DIR" -I "$ROOT/src" \
              "$HUD_WORD_HELPER_SRC"
        python3 - "$HUD_WORD_HELPER" <<'PY'
import sys
size = len(open(sys.argv[1], "rb").read())
if not 0 < size <= 0x100:
    raise SystemExit(f"build: HUD word helper is {size}/256 bytes at $BF00")
PY
    else
        : > "$HUD_WORD_HELPER"
    fi

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        lwasm -9 --format=raw --symbols \
            --output="$BUILD_DIR/ladybug-keybinding-runtime.bin" \
            --list="$BUILD_DIR/ladybug-keybinding-runtime.lst" \
            --map="$BUILD_DIR/ladybug-keybinding-runtime.map" \
            -DINPUT_JOYSTICK="$INPUT_JOYSTICK" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$ROOT/src/keybinding_runtime.s"
        keybinding_args=(--keybinding-runtime "$BUILD_DIR/ladybug-keybinding-runtime.bin")

        lwasm -9 --format=raw --symbols \
            -DHIGHSCORE_TEST_PROFILE=0 \
            -DPRESENTATION_NAME_ENTRY_DATA=0 \
            --output="$INTERMISSION_RUNTIME" \
            --list="$INTERMISSION_RUNTIME_LST" \
            --map="$INTERMISSION_RUNTIME_MAP" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$INTERMISSION_RUNTIME_SRC"
        guard_instruction_runtime "$INTERMISSION_RUNTIME" "intermission runtime"
        local intermission_bytes
        intermission_bytes="$(wc -c < "$INTERMISSION_RUNTIME")"
        {
            printf '; Generated by scripts/build.sh; do not edit.\n'
            printf 'INTERMISSION_STAGE_ENTRY equ $B900\n'
            printf 'INTERMISSION_RUNTIME_STAGE_ADDR equ $B920\n'
            printf 'INTERMISSION_RUNTIME_BYTES equ %s\n' "$intermission_bytes"
        } > "$INTERMISSION_STAGE_INC"
        lwasm -9 --format=raw --symbols \
            --output="$INTERMISSION_STAGE" \
            --list="$INTERMISSION_STAGE_LST" \
            --map="$INTERMISSION_STAGE_MAP" \
            -I "$BUILD_DIR" -I "$ROOT/src" "$INTERMISSION_STAGE_SRC"
        python3 - "$INTERMISSION_STAGE" <<'PY'
import sys
size = len(open(sys.argv[1], "rb").read())
if not 0 < size <= 0x20:
    raise SystemExit(f"build: intermission stage stub is {size}/32 bytes at $B900")
print(f"build: intermission stage stub {size}/32 bytes")
PY
        intermission_args=(
            --intermission-stage "$INTERMISSION_STAGE"
            --intermission-runtime "$INTERMISSION_RUNTIME"
        )
    fi
    local two_player_args=()
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 "$ROOT/scripts/build_pause.py" "$ROOT/tiled/coco-screen.tmx" "$ROOT/assets/arcade/chars.json" "$BUILD_DIR/ladybug_pause.inc"
        python3 - "$MAP" "$BUILD_DIR/ladybug_two_player_symbols.inc" <<'PY'
import re
import sys
wanted = set("""PRES_MODE HUD_P2_SCORE SCORE_BCD STAGE hud_snapshot_capture_player
reload_box_timer ENEMY_NORMAL_CURSOR ENEMY_PENDING_TYPE ENEMY_CACHE_TYPE ENEMY_ANIM
ENEMY_TIMER VEG_STATE ENEMY_DEATH_LATCH PLAYER_TICK_PENDING ENEMY_OLD_VALID
ENEMY_CAPTURE_DIRTY ENEMY_OLD_FB BOX_INDEX ENEMY_ACTIVE FREEZE_TIMER
ENEMY_NEST_DIRTY ENEMY_BG_RING ENEMY_TABLE AI_BFS_HEAD AI_FLOW_FIELD AI_FLOW_NODES
HUD_P1_SCORE HUD_ENTRY_SCORE_PHASE HUD_ENTRY_SCORE_PENS FB_INIT_STATE
RENDER_FLAGS RENDER_GATE_ID RENDER_GATE2_ID ENEMY_RENDER_FLAGS SPECIAL_BITS
MENU_BONUS_LIFE NEXT_BONUS_BCD LIVES MAZE_DOT_COUNT DOTS_LEFT STAGE_PENDING
PRES_INTERMISSION DEATH_TIMER DEATH_STATE INITIAL_ENTRY_STATE PLAYER_VISIBLE_ROWS
PLAYER_ANIM PLAYER_ANIM_TIMER PICKUP_TIMER PICKUP_MULTIPLIER TURN_SNAP
MULTIPLIER BOX_PHASE reset_bonus_colour FRAMES RNG_STATE ENTITY_CACHE_COLOR HUD_COLOR RF_STAGE
GATE_ID GATE_ENTITY_RECORD_SIZE GATE_ENTITY_LISTS maze_gates GATE_START_X GATE_END_X
GATE_START_Y GATE_END_Y gate_redraw_neighbors OBJ_SOURCE GATE_COPY_COUNT ENTITY_TABLE
ENTITY_COUNT ENTITY_WORK ENTITY_GATE_CACHE FB_VIRT MAZE_GATE_COUNT
PLAYER_CELL_X PLAYER_CELL_Y TEST_X FB_BACK_ID test_cell_offset maze_gate_owner maze_nav ENTITY_SKULL OBJECT_SKULL
FB_META_A FB_META_B FB_FRONT_ID FB_RENDER_PENDING HUD_BYTE MENU_REPEAT_DIR MENU_HELD MENU_EVENT
KB_STATE PRES_SCREEN PRESENTATION_MAP_OPTIONS PRESENTATION_MAP_KEYBIND_OPTIONS""".split())
entries = dict(re.findall(r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$",
                          open(sys.argv[1]).read(), re.M))
with open(sys.argv[2], "w") as output:
    for name in sorted(wanted):
        output.write(f"{name} equ ${entries[name]}\n")
PY
        lwasm -9 --format=raw -I "$BUILD_DIR" -I "$ROOT/src" \
            --list="$BUILD_DIR/ladybug-two-player.lst" --symbols \
            --map="$BUILD_DIR/ladybug-two-player.map" \
            --output="$BUILD_DIR/ladybug-two-player.bin" "$ROOT/src/two_player_runtime.s"
        two_player_args=(--two-player "$BUILD_DIR/ladybug-two-player.bin")
    fi
    local loading_args=()
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 "$ROOT/scripts/build_loading.py" \
            "$ROOT/tiled/coco-loading-screen.tmx" "$ROOT/assets/arcade/chars.json" \
            "$BUILD_DIR/ladybug-loading-spans.bin" "$BUILD_DIR/ladybug-loading-bootstrap.bin"
        loading_args=(--loading-spans "$BUILD_DIR/ladybug-loading-spans.bin")
    fi
    python3 "$ROOT/scripts/build_sparse_sprites.py" "${two_player_args[@]}" "${adaptive_args[@]}" "${keybinding_args[@]}" "${intermission_args[@]}" "${loading_args[@]}" "${options_args[@]}" \
        --event-art-input "$EVENT_ART_RAW" \
        --dinosaur-input "$DINOSAUR_ART_RAW" \
        --asset-manifest-input "$EVENT_ASSETS_MANIFEST" \
        --enemy-helper "$ENEMY_HELPER" \
        --sprites "$ROOT/assets/arcade/sprites.json" \
        --enemy-runtime "$ENEMY_ROM" \
        --rate-helper "$RATE_HELPER" \
        --enemy-output "$SPARSE_ENEMY" \
        --player-output "$SPARSE_PLAYER" \
        --gate-input "$GATE_TRANSITIONS" \
        --presentation-input "$PRESENTATION_SPARSE" \
        --perimeter-map "$ROOT/tiled/coco-screen.tmx" \
        --perimeter-maze "$ROOT/assets/arcade/maze.json" \
        --perimeter-chars "$ROOT/assets/arcade/chars.json" \
        --perimeter-reset-output "$PERIMETER_RESET" \
        --perimeter-helper "$PERIMETER_HELPER" \
        --presentation-cold "$PRESENTATION_COLD" \
        --actor-records "$PRESENTATION_ACTOR_RECORDS" \
        --actor-underlays "$PRESENTATION_ACTOR_UNDERLAYS" \
        --presentation-module "$PRESENTATION_MODULE" \
        --instruction-runtime "$INSTRUCTION_RUNTIME" \
        --demo-runtime "$DEMO_RUNTIME" \
        --highscore-runtime "$HIGHSCORE_RUNTIME" \
        --highscore-helper "$HIGHSCORE_HELPER" \
        --audio-runtime "$AUDIO_RUNTIME" \
        --hud-word-helper "$HUD_WORD_HELPER" \
        --tile-patches "$PRESENTATION_TILE_PATCHES" \
        --aux-runtime-role "$LADYBUG_PROFILE" \
        --bank0-output "$SPARSE_BANK0" \
        --bank2-output "$SPARSE_BANK2" \
        --bank3-output "$SPARSE_BANK3" \
        --loader-output "$SPARSE_LOADER" \
        --manifest-output "$SPARSE_MANIFEST"

    python3 "$ROOT/scripts/verify_sparse_sprites.py" "${two_player_args[@]}" "${adaptive_args[@]}" "${intermission_args[@]}" "${loading_args[@]}" "${options_args[@]}" \
        --event-art-input "$EVENT_ART_RAW" \
        --dinosaur-input "$DINOSAUR_ART_RAW" \
        --asset-manifest-input "$EVENT_ASSETS_MANIFEST" \
        --enemy-helper "$ENEMY_HELPER" \
        --sprites "$ROOT/assets/arcade/sprites.json" \
        --enemy-runtime "$ENEMY_ROM" \
        --rate-helper "$RATE_HELPER" \
        --enemy-payload "$SPARSE_ENEMY" \
        --player-payload "$SPARSE_PLAYER" \
        --gate-payload "$GATE_TRANSITIONS" \
        --presentation-payload "$PRESENTATION_SPARSE" \
        --perimeter-reset-payload "$PERIMETER_RESET" \
        --perimeter-helper "$PERIMETER_HELPER" \
        --presentation-cold "$PRESENTATION_COLD" \
        --actor-records "$PRESENTATION_ACTOR_RECORDS" \
        --actor-underlays "$PRESENTATION_ACTOR_UNDERLAYS" \
        --presentation-module "$PRESENTATION_MODULE" \
        --instruction-runtime "$INSTRUCTION_RUNTIME" \
        --demo-runtime "$DEMO_RUNTIME" \
        --highscore-runtime "$HIGHSCORE_RUNTIME" \
        --highscore-helper "$HIGHSCORE_HELPER" \
        --audio-runtime "$AUDIO_RUNTIME" \
        --hud-word-helper "$HUD_WORD_HELPER" \
        --tile-patches "$PRESENTATION_TILE_PATCHES" \
        --aux-runtime-role "$LADYBUG_PROFILE" \
        --bank0 "$SPARSE_BANK0" \
        --bank2 "$SPARSE_BANK2" \
        --bank3 "$SPARSE_BANK3" \
        --loader "$SPARSE_LOADER" \
        --manifest "$SPARSE_MANIFEST"

    python3 "$ROOT/scripts/verify_gmc_overflow.py"

    python3 "$ROOT/scripts/verify_presentation_sparse.py"

    python3 - "$MAP" "$PERIMETER_BOOT_INC" <<'PY'
import re
import sys

source, output = sys.argv[1:]
symbols = {}
for line in open(source, encoding="utf-8"):
    match = re.match(r"^Symbol: (screen_map|screen_tiles) .* = ([0-9A-Fa-f]+)$", line.rstrip())
    if match:
        symbols[match.group(1)] = int(match.group(2), 16)
if set(symbols) != {"screen_map", "screen_tiles"}:
    raise SystemExit("build: runtime map is missing authored screen assets")
if not (0xE000 <= symbols["screen_map"] < symbols["screen_tiles"] < 0xFE00):
    raise SystemExit("build: authored screen assets are outside the PAR7 source window")
with open(output, "w", encoding="ascii") as handle:
    handle.write("; Generated from the current authored screen asset map.\n")
    handle.write(f"PERIMETER_SCREEN_MAP equ ${symbols['screen_map']:04X}\n")
    handle.write(f"PERIMETER_SCREEN_TILES equ ${symbols['screen_tiles']:04X}\n")
PY

    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 - "$MAP" "$PRESENTATION_MODULE_MAP" "$SPARSE_MANIFEST" "$BUILD_DIR/ladybug-loading-symbols.inc" <<'PY'
import json
import re
import sys
from pathlib import Path

resident, presentation, manifest_path, output = map(Path, sys.argv[1:])
symbols = {
    resident: {"startup_gmc_entry": "GMC_RUNTIME_ENTRY", "irq_handler": "GMC_RUNTIME_IRQ"},
    presentation: {
        "start_screen_no_instruction_install": "GMC_ATTRACT_RESTART",
        "load_done_publish": "GMC_ATTRACT_PUBLISH",
    },
}
assets = json.loads(manifest_path.read_text(encoding="ascii"))["gmc"]["rom_assets"]
loading = [asset for asset in assets if asset["name"] == "loading_spans"]
if len(loading) != 1 or loading[0]["bank"] != 0 or loading[0]["codec"] != "gmc-lzss-12-4-lsb":
    raise SystemExit("build: expected one LZSS Bank 0 loading span asset")
lines = [f"GMC_LOADING_SPANS equ ${loading[0]['source_address']:04X}\n",
         f"GMC_LOADING_SOURCE_END equ ${loading[0]['source_address'] + loading[0]['stored_bytes']:04X}\n",
         f"GMC_LOADING_DEST_END equ ${0xA000 + loading[0]['raw_bytes']:04X}\n"]
for path, aliases in symbols.items():
    listing = path.read_text(encoding="ascii")
    for name, alias in aliases.items():
        match = re.search(rf"^Symbol: {name} .* = ([0-9A-Fa-f]+)$", listing, re.M)
        if match is None:
            raise SystemExit(f"build: missing loading handoff symbol {name} in {path}")
        lines.append(f"{alias} equ ${match[1]}\n")
output.write_text("".join(lines), encoding="ascii")
PY
    fi

    local boot_rom_tmp="${BOOT_ROM}.tmp"
    local boot_lst_tmp="${BOOT_LST}.tmp"
    local boot_map_tmp="${BOOT_MAP}.tmp"
    lwasm -9 --format=raw \
          -DCOMPLETE_PROFILE="$COMPLETE_PROFILE" \
          -DHIGHSCORE_TEST_PROFILE="$HIGHSCORE_TEST_PROFILE" \
          --output="$boot_rom_tmp" \
          --list="$boot_lst_tmp" \
          --symbols \
          --map="$boot_map_tmp" \
          -I "$BUILD_DIR" -I "$ROOT/src" \
          "$BOOT_SRC"
    python3 - "$boot_rom_tmp" "$BOOT_ROM" "$boot_lst_tmp" "$BOOT_LST" "$boot_map_tmp" "$BOOT_MAP" <<'PY'
import os
import sys
for source, destination in zip(sys.argv[1::2], sys.argv[2::2]):
    os.replace(source, destination)
PY
    guard_boot_overflow "$BOOT_MAP"
    if [[ "$HIGHSCORE_TEST_PROFILE" == 1 ]]; then
        guard_generated_loader_intervals "$BOOT_MAP" "$SPARSE_MANIFEST" "$SPARSE_LOADER"
    fi
    python3 "$ROOT/scripts/verify_perimeter_allocation.py" \
        --manifest "$SPARSE_MANIFEST" \
        --bootstrap "$BOOT_SRC" \
        --helper "$PERIMETER_HELPER"
    pad_cart "$BOOT_ROM"

    guard_enemy_init_target "$MAP" "$RUNTIME_ROM" "$RATE_HELPER_MAP" "$RATE_HELPER"

    python3 - "$BOOT_ROM" "$SPARSE_BANK0" "$RUNTIME_ROM" "$ENEMY_ROM" "$SPARSE_BANK2" "$SPARSE_BANK3" "$SPARSE_MANIFEST" "$ROM" "$GMC_BYTES" <<'PY'
import hashlib
import json
import os
import sys
boot_path, bank0_path, runtime_path, enemy_path, bank2_path, bank3_path, manifest_path, output_path, target = sys.argv[1:9] + [int(sys.argv[9])]
with open(boot_path, 'rb') as stream:
    boot = bytearray(stream.read())
with open(bank0_path, 'rb') as stream:
    bank0 = stream.read()
with open(runtime_path, 'rb') as stream:
    runtime = stream.read()
with open(enemy_path, 'rb') as stream:
    enemy = stream.read()
with open(bank2_path, 'rb') as stream:
    bank2 = stream.read()
with open(bank3_path, 'rb') as stream:
    bank3 = stream.read()
with open(manifest_path, encoding='ascii') as stream:
    manifest = json.load(stream)
if any(len(bank) != 0x4000 for bank in (boot, bank0, runtime, bank2, bank3)):
    raise SystemExit('build: GMC bank input is not exactly 16 KiB')
if len(enemy) > 0x1000:
    raise SystemExit(f'build: bank-3 enemy module is {len(enemy)} bytes; limit is 4096')
if bank3[0x800:0x800 + len(enemy)] != enemy:
    raise SystemExit('build: sparse bank-3 runtime payload differs from assembled module')
for segment in manifest['gmc']['segments']:
    if segment['bank'] != 0:
        continue
    start = segment['source_offset']
    end = start + segment['count']
    if start < 0x0800 or end > 0x3E00:
        raise SystemExit('build: bank-0 overflow segment is outside $0800-$3DFF')
    if any(value != 0xFF for value in boot[start:end]):
        raise SystemExit('build: bank-0 overflow segment overlaps assembled boot bytes')
    boot[start:end] = bank0[start:end]
for stream in manifest['compression']['streams']:
    if stream['bank'] != 0:
        continue
    start = stream['source_offset']
    end = start + stream['compressed_bytes']
    if start < 0x0800 or end > 0x3E00:
        raise SystemExit('build: bank-0 compressed stream is outside $0800-$3DFF')
    if any(value != 0xFF for value in boot[start:end]):
        raise SystemExit('build: bank-0 compressed stream overlaps assembled boot bytes')
    boot[start:end] = bank0[start:end]
for asset in manifest['gmc']['rom_assets']:
    if asset['bank'] != 0:
        continue
    start = asset['source_offset']
    end = start + asset['stored_bytes']
    if start < 0x0800 or end > 0x3E00:
        raise SystemExit('build: ROM asset is outside $0800-$3DFF bank-0 overflow')
    if any(value != 0xFF for value in boot[start:end]):
        raise SystemExit('build: ROM asset overlaps assembled boot bytes')
    boot[start:end] = bank0[start:end]
boot_final_path = boot_path + '.final.tmp'
with open(boot_final_path, 'wb') as stream:
    stream.write(boot)
os.replace(boot_final_path, boot_path)
image = bytes(boot) + runtime + bank2 + bank3
if len(image) != target:
    raise SystemExit(f'build: GMC image is {len(image)} bytes, expected {target}')
with open(output_path, 'wb') as stream:
    stream.write(image)
digest = lambda data: hashlib.sha256(data).hexdigest()
manifest['gmc']['final_bank0_sha256'] = digest(bytes(boot))
manifest['gmc']['bank1_sha256'] = digest(runtime)
manifest['gmc']['final_image_sha256'] = digest(image)
manifest_temp_path = manifest_path + '.tmp'
with open(manifest_temp_path, 'w', encoding='ascii') as stream:
    stream.write(json.dumps(manifest, indent=2) + '\n')
os.replace(manifest_temp_path, manifest_path)
print(f'build: GMC banks 4 x 16384 -> {len(image)} bytes ({output_path})')
PY
    if [[ "$COMPLETE_PROFILE" == 0 ]]; then
        python3 "$ROOT/scripts/verify_feat003_profile_isolation.py" \
            --profile "$LADYBUG_PROFILE" \
            --rom "$ROM" \
            --presentation-manifest "$PRESENTATION_MANIFEST" \
            --sparse-manifest "$SPARSE_MANIFEST" \
            --module "$PRESENTATION_MODULE"
    fi
    local source_reference_config="$ROOT/scripts/source_reference.json"
    if [[ "$ADAPTIVE_RENDERING" == 1 ]]; then
        python3 "$ROOT/scripts/build_adaptive_runtime.py" --phase registry --root "$ROOT" --build-dir "$BUILD_DIR"
        source_reference_config="$BUILD_DIR/source-reference-adaptive.json"
    fi
    if [[ "$LADYBUG_TARGET" == disk ]]; then
        python3 "$ROOT/scripts/build_disk.py" --build-dir "$BUILD_DIR"
    fi
    python3 "$ROOT/scripts/source_reference/provenance.py" finish "$ROOT" "$BUILD_DIR"
    SOURCE_REFERENCE_RECORDING=0
    if [[ "$COMPLETE_PROFILE" == 1 && "$FEAT011_FIXTURE_CODE" == 0 && "$ADAPTIVE_RENDERING" == 1 && "$LADYBUG_INPUT" == keyboard && "$LADYBUG_AUDIO" == gmc ]]; then
        python3 "$ROOT/scripts/build_source_reference.py" --config "$source_reference_config" --source-root "$ROOT" --artifact-root "$BUILD_DIR" --output "$BUILD_DIR/source-reference"
        python3 "$ROOT/scripts/verify_source_documentation.py" --config "$source_reference_config" --source-root "$ROOT" --artifact-root "$BUILD_DIR" --generated-root "$BUILD_DIR/source-reference" --wiki-root "$ROOT/wiki" --all
    fi
}

cmd_run() {
    cmd_build
    echo "run: profile $LADYBUG_PROFILE; input $LADYBUG_INPUT; XRoar CPU ${LADYBUG_CPU:-6809}"
    local joy_right=""
    if [[ "$LADYBUG_INPUT" == joystick ]]; then joy_right=kjoy0; fi
    exec xroar \
        -machine coco3 \
        -machine-cpu "$LADYBUG_CPU" \
        -ram 512 \
        -ram-init random \
        -cart-type gmc \
        -cart-rom "$ROM" \
        -cart-autorun \
        -tv-input rgb \
        -joy-right "$joy_right" \
        -joy-left "" \
        ${XROAR_EXTRA:-}
}

cmd_verify_gmc() {
    cmd_build
    python3 "$ROOT/scripts/verify_audio_runtime.py" --build-dir "$BUILD_DIR" --backend "$LADYBUG_AUDIO"
    if [[ "$COMPLETE_PROFILE" == 1 ]]; then
        python3 "$ROOT/scripts/verify_feat007_text.py" --phase checkpoint
        python3 "$ROOT/scripts/verify_feat007_text.py" --phase static
        python3 "$ROOT/scripts/verify_feat007_text.py" --phase runtime --refresh
        return
    fi
    python3 "$ROOT/scripts/verify_presentation_flow.py"
    if [[ "$HIGHSCORE_TEST_PROFILE" == 1 ]]; then
        local xroar_bin="${XROAR_BIN:-$ROOT/docs/reference/xroar/src/xroar}"
        if [[ ! -x "$xroar_bin" && -x /usr/local/bin/xroar ]]; then
            xroar_bin=/usr/local/bin/xroar
        fi
        python3 "$ROOT/scripts/verify_gmc_boot.py" \
            --rom "$ROM" --map "$MAP" --manifest "$SPARSE_MANIFEST" \
            --startup-only
        python3 "$ROOT/scripts/verify_feat003_highscore_test.py" \
            --xroar "$xroar_bin" --rom "$ROM" \
            --output "$BUILD_DIR/feat003-highscore-test.json" \
            --initial-png "$BUILD_DIR/feat003-highscore-test-initial.png" \
            --updated-png "$BUILD_DIR/feat003-highscore-test-updated.png"
    else
        python3 "$ROOT/scripts/verify_gmc_boot.py" \
            --rom "$ROM" --map "$MAP" --manifest "$SPARSE_MANIFEST"
        python3 "$ROOT/scripts/verify_enemy_runtime.py"
    fi
}

cmd_tester() {
    [[ -f "$SRC_TESTER" ]] || { echo "tester: $SRC_TESTER not found" >&2; exit 1; }
    mkdir -p "$BUILD_DIR"

    lwasm -9 --format=raw \
          --output="$TESTER_ROM" \
          --list="$TESTER_LST" \
          --symbols \
          --map="$TESTER_MAP" \
          -I "$ROOT/src/tester" \
          "$SRC_TESTER"

    pad_cart "$TESTER_ROM"
}

cmd_tester_run() {
    cmd_tester
    echo "tester-run: XRoar CPU $LADYBUG_CPU"
    exec xroar \
        -machine coco3 \
        -machine-cpu "$LADYBUG_CPU" \
        -ram 512 \
        -cart ladybug \
        -cart-type rom \
        -cart-rom "$TESTER_ROM" \
        -cart-autorun \
        -tv-input rgb \
        ${XROAR_EXTRA:-}
}

cmd_clean() {
    rm -rf "$BUILD_DIR"
    echo "clean: removed $BUILD_DIR"
}

case "${1:-build}" in
    build)       cmd_build ;;
    verify-gmc)  cmd_verify_gmc ;;
    run)         cmd_run ;;
    tester)      cmd_tester ;;
    tester-run)  cmd_tester_run ;;
    clean)       cmd_clean ;;
    *)           echo "usage: $0 {build|verify-gmc|run|tester|tester-run|clean}" >&2; exit 2 ;;
esac
