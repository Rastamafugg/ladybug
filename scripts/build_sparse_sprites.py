#!/usr/bin/env python3
"""Build indexed sparse 4bpp actor streams and a candidate GMC loader layout."""

from __future__ import annotations

import argparse
import hashlib
import json
from dataclasses import dataclass
from pathlib import Path

from build_loading import loading_spans
from build_screen import (
    compile_attract_extra_enemy_sprites,
    compile_death_sparse_payload,
    compile_enemy_sprites,
    compile_player_sprites,
    compile_screen,
    compile_sprite_codes,
    VEGETABLE_CODES,
)
from gmc_lzss import compress as lzss_compress, decompress as lzss_decompress


PAGE_BYTES = 0x2000
CART_BANK_BYTES = 0x4000
CART_CPU_BASE = 0xC000
CART_READABLE_BYTES = 0x3E00
BOOT_OVERFLOW_START = 0x0800
BANK2_PAYLOAD_START = 0x0020
WINDOW_BASE = 0xA000
ENEMY_PAGE_BASE = 0x35
ENEMY_PAGE_COUNT = 3
PLAYER_PAGE_BASE = 0x39
PLAYER_PAGE_COUNT = 1
ENEMY_RUNTIME_OFFSET = 0x0800
ENEMY_RUNTIME_RESERVED = 0x1000
SIGNATURE_OFFSET = 0x0010
LEGACY_ENEMY_PEN_MAP = (0x0, 0xC, 0x5, 0x2)
PART_ONE_ENEMY_PEN_MAP = (0x0, 0xE, 0xA, 0x6)
GAMEPLAY_ENEMY_PEN_MAPS = (
    PART_ONE_ENEMY_PEN_MAP,  # Fam 0 (Part 1, SetA attr1)
    (0x0, 0xF, 0xA, 0x6),    # Fam 1 (Part 2, SetA attr2)
    (0x0, 0xA, 0x8, 0x6),    # Fam 2 (Part 3, SetA attr4)
    (0x0, 0xD, 0x2, 0x6),    # Fam 3 (Part 4, SetA attr3)
    (0x0, 0xD, 0x2, 0x6),    # Fam 4 (Part 5, SetA attr5)
    (0x0, 0xD, 0x8, 0x2),    # Fam 5 (Part 6, SetA attr6)
    (0x0, 0xD, 0x2, 0x6),    # Fam 6 (Part 7, SetA attr7)
    (0x0, 0xB, 0xA, 0x5),    # Fam 7 (Part 8, SetB attr0)
)
ATTRACT_EXTRA_ENEMY_PEN_MAP = LEGACY_ENEMY_PEN_MAP
PLAYER_PEN_MAP = (0x0, 0xC, 0xA, 0x2)
VEGETABLE_PEN_MAPS = (
    (0x0, 0xC, 0xA, 0x2),
    (0x0, 0xE, 0xA, 0x6),
    (0x0, 0xD, 0xA, 0x9),
    (0x0, 0xC, 0xA, 0x6),
    (0x0, 0xC, 0xA, 0x2),
    (0x0, 0xC, 0xA, 0x6),
    (0x0, 0xD, 0x2, 0x6),
    (0x0, 0xD, 0x2, 0x6),
    (0x0, 0xA, 0x8, 0x6),
    (0x0, 0xD, 0x2, 0x6),
    (0x0, 0xD, 0x2, 0x6),
    (0x0, 0xD, 0x8, 0x2),
    (0x0, 0x6, 0x8, 0x2),
    (0x0, 0xA, 0x8, 0x6),
    (0x0, 0xC, 0xA, 0x2),
    (0x0, 0xA, 0x8, 0x6),
    (0x0, 0xF, 0xA, 0x6),
    (0x0, 0xA, 0x8, 0x6),
)
EXPECTED_ENEMY_BYTES = 23_005
EXPECTED_PLAYER_BYTES = 2_294
EXPECTED_GATE_BYTES = 832
EXPECTED_PRESENTATION_BYTES = 896
# Indexes remain at the start of their already-loaded sparse pages.  The
# former low-RAM mirrors overlapped the relocated GMC loader as that loader
# grew to carry the generated perimeter reset.
SPARSE_INDEX_ADDRESS = WINDOW_BASE
LOW_RAM_DESTINATION_PAGE = 0xFF
BOOT_OVERFLOW_PROOF_ADDRESS = 0x06B0
BOOT_OVERFLOW_PROOF = bytes((0xB0, 0x0F))
SPARSE_COPY_TABLE_RAM = 0x0200
SPARSE_COPY_TABLE_END = 0x0280  # BOOT_DESC_PTR in src/gmc_bootstrap.s
GATE_PAYLOAD_ADDRESS = WINDOW_BASE + EXPECTED_PLAYER_BYTES
PRESENTATION_PAYLOAD_ADDRESS = GATE_PAYLOAD_ADDRESS + EXPECTED_GATE_BYTES
PERIMETER_RESET_PAGE = 0x20
PERIMETER_RESET_ADDRESS = WINDOW_BASE
PERIMETER_RESET_HELPER_ADDRESS = 0x06B2
PERIMETER_RESET_HELPER_LIMIT = 0x0800
AUDIO_RUNTIME_PAGE = 0x3D
AUDIO_RUNTIME_ADDRESS = WINDOW_BASE
KEYBINDING_BASE_ADDRESS = 0xBA00
KEYBINDING_MAX_BYTES = 0x600
HUD_WORD_HELPER_ADDRESS = 0xBF00
HUD_WORD_HELPER_MAX_BYTES = 0x100
AUXILIARY_RUNTIME_PAGE = 0x24
PHASE_TILE_PATCH_PAGE = 0x23
SPARSE_COPY_LATE_SELECTOR = 0xFE
DOLLAR = chr(36)
INSTRUCTION_RUNTIME_ADDRESS = 0xA422
INSTRUCTION_RUNTIME_BYTES = 0x3AA
HIGHSCORE_RUNTIME_ADDRESS = 0xA880
HIGHSCORE_PHASE_HELPER_ADDRESS = 0xAC40
INTERMISSION_STAGE_ADDRESS = 0xB900
INTERMISSION_STAGE_MAX_BYTES = 0x20
INTERMISSION_RUNTIME_ADDRESS = 0xB920
INTERMISSION_RUNTIME_MAX_BYTES = 0x3AA
OPTIONS_RUNTIME_ADDRESS = 0xBCD0
OPTIONS_RUNTIME_LIMIT = 0xBF80
EVENT_ATLAS_PAGE = 0x25
EVENT_DATA_PAGE = 0x26
PHASE_TILE_PATCH_ADDRESS = 0xBF80


def build_aux_runtime_stage(
        aux_runtime_role: str,
        instruction_runtime: bytes,
        demo_runtime: bytes,
        highscore_runtime: bytes,
        highscore_helper: bytes,
        intermission_stage: bytes = b"",
        intermission_runtime: bytes = b"",
        options_runtime: bytes = b"",
) -> bytes:
    """Assemble the page-$24 auxiliary staging image with non-overlapping offsets."""
    if aux_runtime_role == "development":
        return instruction_runtime
    if aux_runtime_role != "complete":
        return demo_runtime
    highscore_offset = HIGHSCORE_RUNTIME_ADDRESS - INSTRUCTION_RUNTIME_ADDRESS
    helper_offset = HIGHSCORE_PHASE_HELPER_ADDRESS - INSTRUCTION_RUNTIME_ADDRESS
    prefix = instruction_runtime + demo_runtime
    if len(prefix) > highscore_offset:
        raise ValueError("complete demo overlaps the page-$24 high-score runtime")
    prefix = prefix.ljust(highscore_offset, b"\x00") + highscore_runtime
    if len(prefix) > helper_offset:
        raise ValueError("complete high-score runtime overlaps its helper")
    stage = prefix.ljust(helper_offset, b"\x00") + highscore_helper
    if intermission_stage or intermission_runtime:
        if len(intermission_stage) > INTERMISSION_STAGE_MAX_BYTES:
            raise ValueError("intermission stage stub exceeds its 32-byte slot")
        if len(intermission_runtime) > INTERMISSION_RUNTIME_MAX_BYTES:
            raise ValueError("intermission runtime exceeds $0300-$06A9 allocation")
        stage_offset = INTERMISSION_STAGE_ADDRESS - INSTRUCTION_RUNTIME_ADDRESS
        runtime_offset = INTERMISSION_RUNTIME_ADDRESS - INSTRUCTION_RUNTIME_ADDRESS
        if len(stage) > stage_offset:
            raise ValueError("complete high-score helper overlaps intermission stage stub")
        stage = stage.ljust(stage_offset, b"\x00") + intermission_stage
        if len(stage) > runtime_offset:
            raise ValueError("intermission stage stub overlaps intermission runtime")
        stage = stage.ljust(runtime_offset, b"\x00") + intermission_runtime
    if options_runtime:
        options_offset = OPTIONS_RUNTIME_ADDRESS - INSTRUCTION_RUNTIME_ADDRESS
        if len(stage) > options_offset:
            raise ValueError("complete intermission runtime overlaps Options tail")
        if len(options_runtime) > OPTIONS_RUNTIME_LIMIT - OPTIONS_RUNTIME_ADDRESS:
            raise ValueError("complete Options tail exceeds $BCD0-$BF7F")
        stage = stage.ljust(options_offset, b"\x00") + options_runtime
    return stage


def keybinding_address_for_audio(audio_bytes: int) -> int:
    """Keep keybinding at $BA00 unless the audio runtime extends farther."""
    return max(KEYBINDING_BASE_ADDRESS, AUDIO_RUNTIME_ADDRESS + audio_bytes)


@dataclass(frozen=True)
class TargetChunk:
    name: str
    data: bytes
    payload_offset: int
    page: int
    address: int


@dataclass(frozen=True)
class SourceInterval:
    bank: int
    start: int
    end: int


@dataclass(frozen=True)
class CopySegment:
    bank: int
    source_offset: int
    destination_page: int
    destination_address: int
    count: int
    target: str
    target_offset: int

    @property
    def source_address(self) -> int:
        return CART_CPU_BASE + self.source_offset


@dataclass(frozen=True)
class PackedStream:
    name: str
    raw: bytes
    compressed: bytes
    bank: int
    source_offset: int
    destination_page: int
    destination_address: int

    @property
    def source_address(self) -> int:
        return CART_CPU_BASE + self.source_offset

    @property
    def source_end(self) -> int:
        return self.source_address + len(self.compressed)

    @property
    def destination_end(self) -> int:
        return self.destination_address + len(self.raw)


@dataclass(frozen=True)
class RomAsset:
    name: str
    raw: bytes
    stored: bytes
    codec: str
    bank: int
    source_offset: int
    details: dict[str, object]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--keybinding-runtime", type=Path)
    parser.add_argument("--hud-word-helper", type=Path)
    parser.add_argument("--event-art-input", type=Path, required=True)
    parser.add_argument("--dinosaur-input", type=Path, required=True)
    parser.add_argument("--loading-spans", type=Path)
    parser.add_argument("--asset-manifest-input", type=Path, required=True)
    parser.add_argument("--sprites", type=Path, required=True)
    parser.add_argument("--enemy-runtime", type=Path, required=True)
    parser.add_argument("--enemy-output", type=Path, required=True)
    parser.add_argument("--player-output", type=Path, required=True)
    parser.add_argument("--gate-input", type=Path, required=True)
    parser.add_argument("--presentation-input", type=Path, required=True)
    parser.add_argument("--perimeter-map", type=Path, required=True)
    parser.add_argument("--perimeter-maze", type=Path, required=True)
    parser.add_argument("--perimeter-chars", type=Path, required=True)
    parser.add_argument("--perimeter-reset-output", type=Path, required=True)
    parser.add_argument("--perimeter-helper", type=Path, required=True)
    parser.add_argument("--presentation-cold", type=Path, required=True)
    parser.add_argument("--actor-records", type=Path, required=True)
    parser.add_argument("--actor-underlays", type=Path, required=True)
    parser.add_argument("--presentation-module", type=Path, required=True)
    parser.add_argument("--instruction-runtime", type=Path, required=True)
    parser.add_argument("--demo-runtime", type=Path, required=True)
    parser.add_argument("--highscore-runtime", type=Path, required=True)
    parser.add_argument("--highscore-helper", type=Path, required=True)
    parser.add_argument("--two-player", type=Path)
    parser.add_argument("--intermission-stage", type=Path)
    parser.add_argument("--intermission-runtime", type=Path)
    parser.add_argument("--options-runtime", type=Path)
    parser.add_argument("--adaptive-helper", type=Path)
    parser.add_argument("--rate-helper", type=Path)
    parser.add_argument("--enemy-helper", type=Path)
    parser.add_argument("--audio-runtime", type=Path, required=True)
    parser.add_argument("--tile-patches", type=Path, required=True)
    parser.add_argument(
        "--aux-runtime-role",
        choices=("highscore-test", "development", "release", "complete"),
        required=True,
    )
    parser.add_argument("--bank2-output", type=Path, required=True)
    parser.add_argument("--bank3-output", type=Path, required=True)
    parser.add_argument("--bank0-output", type=Path, required=True)
    parser.add_argument("--loader-output", type=Path, required=True)
    parser.add_argument("--manifest-output", type=Path, required=True)
    return parser.parse_args()


def validate_pen_map(pen_map: tuple[int, int, int, int]) -> None:
    if len(pen_map) != 4:
        raise ValueError("pen map must contain exactly four palette indexes")
    if pen_map[0] != 0:
        raise ValueError("pen map must preserve source transparency at index zero")
    if any(not 0 <= value <= 0x0F for value in pen_map):
        raise ValueError("pen map indexes must fit four bits")


def expand_native_frame(
        frame: bytes, pen_map: tuple[int, int, int, int]
) -> bytes:
    """Expand a packed 2bpp 16x16 frame to native 4bpp bytes."""
    if len(frame) != 64:
        raise ValueError(f"packed frame is {len(frame)} bytes; expected 64")
    validate_pen_map(pen_map)
    native = bytearray()
    for value in frame:
        pixels = (
            (value >> 6) & 0x03,
            (value >> 4) & 0x03,
            (value >> 2) & 0x03,
            value & 0x03,
        )
        native.extend((
            (pen_map[pixels[0]] << 4) | pen_map[pixels[1]],
            (pen_map[pixels[2]] << 4) | pen_map[pixels[3]],
        ))
    return bytes(native)


def encode_sparse_frame(
        frame: bytes, pen_map: tuple[int, int, int, int]
) -> bytes:
    """Encode one frame as shared framebuffer/stage destination deltas."""
    native = expand_native_frame(frame, pen_map)
    stream = bytearray()
    framebuffer_cursor = 0
    stage_cursor = 0
    for row_index in range(16):
        row = native[row_index * 8:(row_index + 1) * 8]
        column = 0
        while column < 8:
            value = row[column]
            if value == 0:
                column += 1
                continue
            opaque = bool(value & 0xF0) and bool(value & 0x0F)
            start = column
            values = bytearray()
            while column < 8:
                value = row[column]
                value_opaque = bool(value & 0xF0) and bool(value & 0x0F)
                if value == 0 or value_opaque != opaque:
                    break
                values.append(value)
                column += 1
            framebuffer_target = row_index * 160 + start
            stage_target = row_index * 8 + start
            framebuffer_delta = framebuffer_target - framebuffer_cursor
            stage_delta = stage_target - stage_cursor
            if (
                framebuffer_delta < 0 or stage_delta < 0 or
                framebuffer_delta > 0xFFFF or stage_delta > 0xFF
            ):
                raise ValueError("sparse destination delta exceeds its encoding")
            shared_delta = (
                (framebuffer_delta < 0x80 and stage_delta == framebuffer_delta) or
                (
                    152 <= framebuffer_delta <= 167 and
                    stage_delta == framebuffer_delta - 152
                )
            )
            if shared_delta:
                stream.append(framebuffer_delta)
            else:
                stream.extend((
                    0xFF,
                    framebuffer_delta >> 8,
                    framebuffer_delta & 0xFF,
                    stage_delta,
                ))
            stream.append(len(values) | (0 if opaque else 0x80))
            if opaque:
                stream.extend(values)
            else:
                for value in values:
                    mask = 0
                    if not value & 0xF0:
                        mask |= 0xF0
                    if not value & 0x0F:
                        mask |= 0x0F
                    stream.extend((mask, value))
            framebuffer_cursor = framebuffer_target + len(values)
            stage_cursor = stage_target + len(values)
    stream.extend((0xFF, 0, 0))
    return bytes(stream)


def pack_indexed_frames(
        frames: list[bytes], pen_maps: list[tuple[int, int, int, int]],
        page_base: int, page_count: int
) -> tuple[bytes, list[dict[str, int]], int]:
    """Pack an index followed by streams, padding before page crossings."""
    if len(frames) != len(pen_maps):
        raise ValueError("each indexed frame must have one explicit pen map")
    index_bytes = len(frames) * 3
    payload = bytearray(b"\x00" * index_bytes)
    index: list[dict[str, int]] = []
    padding = 0
    for frame_number, (packed_frame, pen_map) in enumerate(zip(frames, pen_maps)):
        stream = encode_sparse_frame(packed_frame, pen_map)
        page_offset = len(payload) % PAGE_BYTES
        if page_offset + len(stream) > PAGE_BYTES:
            pad = PAGE_BYTES - page_offset
            payload.extend(b"\xFF" * pad)
            padding += pad
        offset = len(payload)
        page = page_base + offset // PAGE_BYTES
        address = WINDOW_BASE + offset % PAGE_BYTES
        if page >= page_base + page_count:
            raise ValueError(
                f"frame {frame_number} exceeds physical pages "
                f"${page_base:02X}-${page_base + page_count - 1:02X}"
            )
        entry = bytes((page, address >> 8, address & 0xFF))
        payload[frame_number * 3:frame_number * 3 + 3] = entry
        index.append({
            "frame": frame_number,
            "page": page,
            "address": address,
            "length": len(stream),
            "payload_offset": offset,
        })
        payload.extend(stream)
    return bytes(payload), index, padding


def target_chunks(
    name: str, payload: bytes, page_base: int, address: int = WINDOW_BASE
) -> list[TargetChunk]:
    chunks = []
    payload_offset = 0
    current_page = page_base
    current_address = address
    while payload_offset < len(payload):
        count = min(
            len(payload) - payload_offset,
            WINDOW_BASE + PAGE_BYTES - current_address,
        )
        part = payload[payload_offset:payload_offset + count]
        chunks.append(TargetChunk(
            name=name,
            data=part,
            payload_offset=payload_offset,
            page=current_page,
            address=current_address,
        ))
        payload_offset += count
        current_page += 1
        current_address = WINDOW_BASE
    return chunks


def perimeter_coordinates(box: int) -> tuple[int, int]:
    """Match main.s perimeter_box_coordinates for the complete 92-box ring."""
    if not 0 <= box < 92:
        raise ValueError("perimeter box is outside 0..91")
    if box < 12:
        return box + 12, 0
    if box < 35:
        return 23, box - 11
    if box < 58:
        return 22 - (box - 35), 23
    if box < 80:
        return 0, 22 - (box - 58)
    return box - 80, 0


def compile_perimeter_reset_payload(
        screen_map: list[int], tiles: list[bytes]
) -> bytes:
    """Generate the independent oracle for the boot-synthesized reset program."""
    patch: dict[int, int] = {}
    for box in range(92):
        cell_x, cell_y = perimeter_coordinates(box)
        tile = tiles[screen_map[cell_y * 40 + cell_x + 8]]
        for row in range(8):
            offset = (cell_y * 8 + row) * 160 + (cell_x + 8) * 4
            for column, value in enumerate(tile[row * 4:(row + 1) * 4]):
                # The authored Green ring maps pen 6 to pen 5. Only bytes
                # containing pen 6 change when the reset publishes White.
                if value >> 4 == 6 or value & 0x0F == 6:
                    patch[0x2000 + offset + column] = value
    if not patch:
        raise ValueError("perimeter reset patch is empty")
    payload = bytearray()
    stores = list(patch.items())
    cursor = 0
    while cursor < len(stores):
        address, value = stores[cursor]
        if cursor + 1 < len(stores) and stores[cursor + 1][0] == address + 1:
            next_value = stores[cursor + 1][1]
            payload.extend((
                0xCC, value, next_value, 0xFD, address >> 8, address & 0xFF,
            ))
            cursor += 2
            continue
        payload.extend((0x86, value, 0xB7, address >> 8, address & 0xFF))
        cursor += 1
    payload.append(0x39)       # RTS to the low-RAM PAR5-restoring gateway.
    if len(payload) > PAGE_BYTES:
        raise ValueError(
            f"perimeter reset payload is {len(payload)} bytes; exceeds one page"
        )
    return bytes(payload)


def pack_candidate_banks(
        enemy_payload: bytes, player_payload: bytes, gate_payload: bytes,
        presentation_payload: bytes,
        enemy_runtime: bytes, presentation_cold: bytes = b"",
        presentation_module: bytes = b"", perimeter_payload: bytes = b"",
        perimeter_helper: bytes = b"", instruction_runtime: bytes = b"",
        demo_runtime: bytes = b"", aux_runtime_role: str = "release",
        actor_records: bytes = b"",
        actor_underlays: bytes = b"", audio_runtime: bytes = b"",
        tile_patches: bytes = b"",
        highscore_runtime: bytes = b"",
        highscore_helper: bytes = b"",
        include_streams: bool = False,
        compress_enemy_pages: bool = True,
        adaptive_helper: bytes = b"",
        rate_helper: bytes = b"",
        enemy_helper: bytes = b"",
        vegetable_payload: bytes = b"",
        death_payload: bytes = b"",
        keybinding_runtime: bytes = b"",
        hud_word_helper: bytes = b"",
        two_player: bytes = b"",
        intermission_stage: bytes = b"",
        intermission_runtime: bytes = b"",
        options_runtime: bytes = b"",
        event_page25: bytes = b"",
        event_page26: bytes = b"",
        rom_asset_inputs: list[tuple[str, bytes, str, dict[str, object]]] | None = None,
) -> tuple:
    """Place target bytes in CPU-readable GMC intervals and build copy records."""
    if len(enemy_runtime) > ENEMY_RUNTIME_RESERVED:
        raise ValueError(
            f"enemy runtime is {len(enemy_runtime)} bytes; "
            f"reserved size is {ENEMY_RUNTIME_RESERVED}"
        )

    banks = {
        0: bytearray(b"\xFF" * CART_BANK_BYTES),
        2: bytearray(b"\xA2" * CART_BANK_BYTES),
        3: bytearray(b"\xA3" * CART_BANK_BYTES),
    }
    banks[2][SIGNATURE_OFFSET:SIGNATURE_OFFSET + 2] = bytes((0xB2, 0x02))
    banks[3][SIGNATURE_OFFSET:SIGNATURE_OFFSET + 2] = bytes((0xB3, 0x03))
    runtime_end = ENEMY_RUNTIME_OFFSET + len(enemy_runtime)
    banks[3][ENEMY_RUNTIME_OFFSET:runtime_end] = enemy_runtime
    helper_source_offset = BOOT_OVERFLOW_START + len(BOOT_OVERFLOW_PROOF)
    helper_source_end = helper_source_offset + len(perimeter_helper)
    if helper_source_end > CART_READABLE_BYTES:
        raise ValueError("perimeter reset payload exceeds bank-0 overflow source")
    helper_end = PERIMETER_RESET_HELPER_ADDRESS + len(perimeter_helper)
    if helper_end > PERIMETER_RESET_HELPER_LIMIT:
        raise ValueError("perimeter helper exceeds $06B2-$07FF allocation")
    if len(instruction_runtime) > INSTRUCTION_RUNTIME_BYTES:
        raise ValueError("instruction runtime exceeds freed $0300-$064C loader RAM")
    if len(demo_runtime) > INSTRUCTION_RUNTIME_BYTES:
        raise ValueError("demo runtime exceeds freed $0300-$064C loader RAM")
    if len(highscore_runtime) > 0x398:
        raise ValueError("high-score runtime exceeds phase-owned $0300-$0697 RAM")
    aux_runtime_stage = build_aux_runtime_stage(
        aux_runtime_role,
        instruction_runtime,
        demo_runtime,
        highscore_runtime,
        highscore_helper,
        intermission_stage,
        intermission_runtime,
        options_runtime,
    )

    sources = [
        SourceInterval(2, BANK2_PAYLOAD_START, CART_READABLE_BYTES),
        SourceInterval(
            3,
            ENEMY_RUNTIME_OFFSET + ENEMY_RUNTIME_RESERVED,
            CART_READABLE_BYTES,
        ),
        SourceInterval(3, 0x0000, SIGNATURE_OFFSET),
        SourceInterval(3, SIGNATURE_OFFSET + 2, ENEMY_RUNTIME_OFFSET),
        SourceInterval(0, helper_source_end,
                       CART_READABLE_BYTES),
    ]
    if INSTRUCTION_RUNTIME_ADDRESS + len(aux_runtime_stage) > 0xC000:
        raise ValueError("page-$24 presentation auxiliary exceeds $C000")
    actor_bundle_address = WINDOW_BASE + max(0, len(presentation_cold) - PAGE_BYTES)
    if actor_bundle_address + len(actor_underlays) + len(actor_records) > 0xC000:
        raise ValueError("compressed title exceeds remaining page-$3B cold allocation")
    packed_auxiliary = aux_runtime_role == "complete"
    targets = (
        target_chunks("enemy", enemy_payload, ENEMY_PAGE_BASE) +
        target_chunks("attract_actor_bundle", actor_underlays + actor_records,
                      0x3B, actor_bundle_address) +
        target_chunks("phase_tile_patches", tile_patches, 0x23,
                      PHASE_TILE_PATCH_ADDRESS) +
        target_chunks("presentation_module", presentation_module, 0xFF,
                      0x1900)
    )

    if not packed_auxiliary:
        targets += target_chunks("presentation_auxiliary", aux_runtime_stage,
                                 AUXILIARY_RUNTIME_PAGE, INSTRUCTION_RUNTIME_ADDRESS)

    if len(adaptive_helper) > 698:
        raise ValueError("adaptive helper exceeds $BD44-$BFFD")
    targets += target_chunks("adaptive_helper", adaptive_helper, 0x34, 0xBD44)
    if len(rate_helper) > 0xC0:
        raise ValueError("rate helper exceeds page-$34 $A3B0-$A46F")
    targets += target_chunks("rate_helper", rate_helper, 0x34, 0xA3B0)
    if enemy_helper:
        if len(enemy_helper) != 87 or 0xA8A0 + len(enemy_helper) > 0xA8FD:
            raise ValueError("page-$34 enemy helper must be 87 bytes within $A8A0-$A8FC")
        targets += target_chunks("enemy_helper_page34", enemy_helper, 0x34, 0xA8A0)

    page39_raw = (
        player_payload + gate_payload + presentation_payload +
        vegetable_payload + death_payload
    )
    if len(page39_raw) > PAGE_BYTES:
        raise ValueError("page39 sprite payload exceeds existing page")
    stream_targets = [
        ("page39", page39_raw, PLAYER_PAGE_BASE, WINDOW_BASE),
        ("presentation_page_3a", presentation_cold[:PAGE_BYTES], 0x3A,
         WINDOW_BASE),
    ]
    if len(presentation_cold) > PAGE_BYTES:
        stream_targets.append((
            "presentation_page_3b", presentation_cold[PAGE_BYTES:], 0x3B,
            WINDOW_BASE,
        ))
    if compress_enemy_pages:
        # Boot transport compression preserves all expanded sparse commands/indexes.
        targets = [target for target in targets if target.name != "enemy"]
        for offset in range(0, len(enemy_payload), PAGE_BYTES):
            page = ENEMY_PAGE_BASE + offset // PAGE_BYTES
            stream_targets.append((f"enemy_page_{page:02x}",
                                   enemy_payload[offset:offset + PAGE_BYTES],
                                   page, WINDOW_BASE))
    audio_transport = audio_runtime
    keybinding_address = KEYBINDING_BASE_ADDRESS
    keybinding_end = AUDIO_RUNTIME_ADDRESS + len(audio_runtime)
    if keybinding_runtime:
        keybinding_address = keybinding_address_for_audio(len(audio_runtime))
        keybinding_offset = keybinding_address - AUDIO_RUNTIME_ADDRESS
        if len(keybinding_runtime) > KEYBINDING_MAX_BYTES:
            raise ValueError("keybinding runtime exceeds its 1,536-byte cap")
        if keybinding_offset + len(keybinding_runtime) > PAGE_BYTES:
            raise ValueError("keybinding runtime does not fit after audio in page $3D")
        keybinding_end = keybinding_address + len(keybinding_runtime)
        audio_transport = audio_runtime.ljust(keybinding_offset, b"\x00") + keybinding_runtime
    if hud_word_helper:
        helper_offset = HUD_WORD_HELPER_ADDRESS - AUDIO_RUNTIME_ADDRESS
        if len(hud_word_helper) > HUD_WORD_HELPER_MAX_BYTES:
            raise ValueError("HUD word helper exceeds its 256-byte page-$3D slot")
        if keybinding_end > HUD_WORD_HELPER_ADDRESS:
            raise ValueError("page-$3D keybinding runtime overlaps HUD word helper")
        if helper_offset + len(hud_word_helper) > PAGE_BYTES:
            raise ValueError("HUD word helper exceeds page $3D")
        audio_transport = audio_transport.ljust(helper_offset, b"\x00") + hud_word_helper
    if event_page25:
        stream_targets.append((
            "event_page_25", event_page25, EVENT_ATLAS_PAGE, WINDOW_BASE,
        ))
    if event_page26:
        stream_targets.append((
            "event_page_26", event_page26, EVENT_DATA_PAGE, WINDOW_BASE,
        ))
    if packed_auxiliary and aux_runtime_stage:
        stream_targets.append((
            "presentation_auxiliary", aux_runtime_stage, AUXILIARY_RUNTIME_PAGE,
            INSTRUCTION_RUNTIME_ADDRESS,
        ))
    stream_targets.append((
        "audio_page_3d", audio_transport, AUDIO_RUNTIME_PAGE,
        AUDIO_RUNTIME_ADDRESS,
    ))

    banks[0][BOOT_OVERFLOW_START:
             BOOT_OVERFLOW_START + len(BOOT_OVERFLOW_PROOF)] = BOOT_OVERFLOW_PROOF
    banks[0][helper_source_offset:helper_source_end] = perimeter_helper
    segments: list[CopySegment] = [CopySegment(
        bank=0,
        source_offset=BOOT_OVERFLOW_START,
        destination_page=LOW_RAM_DESTINATION_PAGE,
        destination_address=BOOT_OVERFLOW_PROOF_ADDRESS,
        count=len(BOOT_OVERFLOW_PROOF),
        target="boot_overflow_proof",
        target_offset=0,
    ), CopySegment(
        bank=0,
        source_offset=helper_source_offset,
        destination_page=LOW_RAM_DESTINATION_PAGE,
        destination_address=PERIMETER_RESET_HELPER_ADDRESS,
        count=len(perimeter_helper),
        target="perimeter_reset_helper",
        target_offset=0,
    )]
    source_index = 0
    source_cursor = sources[0].start
    packed_streams: list[PackedStream] = []
    raw_starts = [interval.start for interval in sources]
    for name, raw, destination_page, destination_address in stream_targets:
        if not raw:
            continue
        if destination_address + len(raw) > WINDOW_BASE + PAGE_BYTES:
            raise ValueError(f"{name} crosses its 8 KiB destination page")
        compressed = lzss_compress(raw)
        if lzss_decompress(compressed, len(raw)) != raw:
            raise ValueError(f"{name} host round trip differs")
        while source_index < len(sources):
            source = sources[source_index]
            if source.end - source_cursor >= len(compressed):
                break
            source_index += 1
            if source_index < len(sources):
                source_cursor = sources[source_index].start
        if source_index >= len(sources):
            raise ValueError("compressed streams exceed CPU-readable GMC capacity")
        source = sources[source_index]
        banks[source.bank][source_cursor:source_cursor + len(compressed)] = compressed
        packed_streams.append(PackedStream(
            name=name,
            raw=raw,
            compressed=compressed,
            bank=source.bank,
            source_offset=source_cursor,
            destination_page=destination_page,
            destination_address=destination_address,
        ))
        source_cursor += len(compressed)
        raw_starts[source_index] = source_cursor

    # Compressed streams cannot cross intervals. Raw records can use the
    # remaining suffix of every interval, including the ones streams skipped.
    source_index = 0
    source_cursor = raw_starts[0]
    for target in targets:
        target_cursor = 0
        while target_cursor < len(target.data):
            if source_index >= len(sources):
                raise ValueError("sparse payloads exceed CPU-readable GMC capacity")
            source = sources[source_index]
            available = source.end - source_cursor
            if available == 0:
                source_index += 1
                if source_index < len(sources):
                    source_cursor = raw_starts[source_index]
                continue
            count = min(available, len(target.data) - target_cursor)
            banks[source.bank][source_cursor:source_cursor + count] = (
                target.data[target_cursor:target_cursor + count]
            )
            segments.append(CopySegment(
                bank=source.bank,
                source_offset=source_cursor,
                destination_page=target.page,
                destination_address=target.address + target_cursor,
                count=count,
                target=target.name,
                target_offset=target.payload_offset + target_cursor,
            ))
            source_cursor += count
            target_cursor += count

    rom_assets: list[RomAsset] = []
    if rom_asset_inputs:
        bank0_occupied_end = max(
            [BOOT_OVERFLOW_START + len(BOOT_OVERFLOW_PROOF)] +
            [segment.source_offset + segment.count
             for segment in segments if segment.bank == 0] +
            [stream.source_offset + len(stream.compressed)
             for stream in packed_streams if stream.bank == 0]
        )
        asset_cursor = max(bank0_occupied_end, helper_source_end)
        for name, raw, codec, details in rom_asset_inputs:
            stored = raw
            if codec == "gmc-lzss-12-4-lsb":
                stored = lzss_compress(raw)
                if lzss_decompress(stored, len(raw)) != raw:
                    raise ValueError(f"{name} ROM asset host round trip differs")
            if asset_cursor + len(stored) > CART_READABLE_BYTES:
                raise ValueError(
                    f"{name} ROM asset exceeds bank-0 readable overflow interval"
                )
            banks[0][asset_cursor:asset_cursor + len(stored)] = stored
            rom_assets.append(RomAsset(
                name=name, raw=raw, stored=stored, codec=codec, bank=0,
                source_offset=asset_cursor, details=details,
            ))
            asset_cursor += len(stored)

    if two_player:
        if len(two_player) > 0x1800:
            raise ValueError("two-player helper exceeds its $8000-$97FF allocation")
        # Fill free source intervals after the existing compressed streams
        # and boot assets have been placed. Sparse records can cross gaps in
        # ROM without requiring an extra indivisible compressed interval.
        occupied = {bank: [] for bank in banks}
        for segment in segments:
            occupied[segment.bank].append(
                (segment.source_offset, segment.source_offset + segment.count))
        for stream in packed_streams:
            occupied[stream.bank].append(
                (stream.source_offset, stream.source_offset + len(stream.compressed)))
        for asset in rom_assets:
            occupied[asset.bank].append((asset.source_offset,
                                         asset.source_offset + len(asset.stored)))
        copied = 0
        for interval in sources:
            start = interval.start
            for used_start, used_end in sorted(occupied[interval.bank] + [(interval.end, interval.end)]):
                if used_end <= start:
                    continue
                if start >= interval.end:
                    break
                count = min(max(0, min(used_start, interval.end) - start),
                            len(two_player) - copied)
                if count:
                    banks[interval.bank][start:start + count] = two_player[copied:copied + count]
                    segments.append(CopySegment(
                        interval.bank, start, 0x27, WINDOW_BASE + copied,
                        count, "two_player_page_27", copied,
                    ))
                    copied += count
                if copied == len(two_player):
                    break
                start = max(start, used_end)
            if copied == len(two_player):
                break
        if copied != len(two_player):
            raise ValueError("two-player controller exceeds remaining CPU-readable GMC capacity")

    for segment in segments:
        if segment.source_offset + segment.count > CART_READABLE_BYTES:
            raise ValueError("loader segment enters forced-RAM/I/O cart offsets")
        if segment.destination_page == LOW_RAM_DESTINATION_PAGE:
            if segment.target == "presentation_module":
                if not (
                    0x1900 <= segment.destination_address and
                    segment.destination_address + segment.count <= 0x1E40
                ):
                    raise ValueError("presentation module exceeds low-RAM reservation")
            elif not (
                BOOT_OVERFLOW_PROOF_ADDRESS <= segment.destination_address and
                segment.destination_address + segment.count <= 0x0800
            ):
                raise ValueError("low-RAM loader segment exceeds overflow destination")
        elif not (
            WINDOW_BASE <= segment.destination_address and
            segment.destination_address + segment.count <= WINDOW_BASE + PAGE_BYTES
        ):
            raise ValueError("loader segment crosses its PAR5 destination page")
        if segment.bank == 0 and segment.source_offset < BOOT_OVERFLOW_START:
            raise ValueError("bank-0 loader segment overlaps bootstrap reservation")
        if (
            segment.bank == 3 and
            segment.source_offset < ENEMY_RUNTIME_OFFSET + ENEMY_RUNTIME_RESERVED and
            segment.source_offset + segment.count > ENEMY_RUNTIME_OFFSET
        ):
            raise ValueError("loader segment overlaps the bank-3 runtime reservation")
        if (
            segment.source_offset <= SIGNATURE_OFFSET + 1 and
            segment.source_offset + segment.count > SIGNATURE_OFFSET
        ):
            raise ValueError("loader segment overlaps a bank signature")

    # The boot table is consumed in two passes: ordinary destinations first,
    # then the audio-dependent auxiliary records. Keep manifest order identical.
    segments = [segment for segment in segments
                if segment.target != "presentation_auxiliary"] + [
        segment for segment in segments
        if segment.target == "presentation_auxiliary"
    ]
    result = (
        bytes(banks[0]), bytes(banks[2]), bytes(banks[3]), segments,
    )
    return result + (packed_streams, rom_assets) if include_streams else result


# @audit-producer {"id": "sparse-index", "symbols": ["SPARSE_ENEMY_INDEX_ADDR", "SPARSE_PLAYER_INDEX_ADDR"], "function": "write_loader_include"}
# @audit-producer {"id":"boot-audio-stream","symbols":["GMC_LZSS_AUDIO_OFFSET"],"function":"write_loader_include"}
def write_loader_include(
        path: Path, segments: list[CopySegment], streams: list[PackedStream]
) -> None:
    audio_indexes = [i for i, stream in enumerate(streams)
                     if stream.name == "audio_page_3d"]
    if audio_indexes != [len(streams) - 1]:
        raise ValueError("audio must be the unique final compressed stream")
    if len(segments) * 8 > SPARSE_COPY_TABLE_END - SPARSE_COPY_TABLE_RAM:
        raise ValueError("copy descriptors overlap boot scratch at $0280")
    if len(streams) * 14 + 1 > 141:
        raise ValueError("boot descriptors exceed phase-owned $1800-$188C")
    lines = [
        "; Generated by scripts/build_sparse_sprites.py; do not edit.",
        f"SPARSE_ENEMY_PAYLOAD_PAGE equ ${ENEMY_PAGE_BASE:02X}",
        f"SPARSE_PLAYER_PAYLOAD_PAGE equ ${PLAYER_PAGE_BASE:02X}",
        f"GATE_TRANSITION_PAYLOAD_ADDR equ ${GATE_PAYLOAD_ADDRESS:04X}",
        f"PRESENTATION_PAYLOAD_ADDR equ ${PRESENTATION_PAYLOAD_ADDRESS:04X}",
        f"SPARSE_ENEMY_INDEX_ADDR equ ${SPARSE_INDEX_ADDRESS:04X}",
        f"SPARSE_PLAYER_INDEX_ADDR equ ${SPARSE_INDEX_ADDRESS:04X}",
        "SPARSE_ENEMY_INDEX_BYTES equ 390",
        "SPARSE_PLAYER_INDEX_BYTES equ 48",
        "SPARSE_COPY_SEGMENT_BYTES equ 8",
        f"SPARSE_COPY_TABLE_RAM equ ${SPARSE_COPY_TABLE_RAM:04X}",
        f"SPARSE_COPY_TABLE_BYTES equ {len(segments) * 8}",
        f"SPARSE_COPY_SEGMENT_COUNT equ {len(segments)}",
        f"SPARSE_COPY_EARLY_SEGMENT_COUNT equ {sum(s.target != 'presentation_auxiliary' for s in segments)}",
        f"SPARSE_COPY_LATE_SEGMENT_COUNT equ {sum(s.target == 'presentation_auxiliary' for s in segments)}",
        f"SPARSE_COPY_LATE_SELECTOR equ {DOLLAR}{SPARSE_COPY_LATE_SELECTOR:02X}",
        "GMC_LZSS_DESCRIPTOR_BYTES equ 14",
        f"GMC_LZSS_STREAM_COUNT equ {len(streams)}",
        f"GMC_LZSS_AUDIO_INDEX equ {audio_indexes[0]}",
        f"GMC_LZSS_AUDIO_OFFSET equ {audio_indexes[0] * 14}",
        "",
        "; bank, destination selector (FF low RAM, FE late page-$24), source, destination, count",
        "sparse_copy_table",
    ]
    for segment in segments:
        descriptor_page = (
            SPARSE_COPY_LATE_SELECTOR
            if segment.target == "presentation_auxiliary"
            else segment.destination_page
        )
        lines.extend((
            f"        ; {segment.target}+{DOLLAR}{segment.target_offset:04X}",
            f"        fcb     {DOLLAR}{segment.bank:02X},{DOLLAR}{descriptor_page:02X}",
            f"        fdb     ${segment.source_address:04X},"
            f"${segment.destination_address:04X},${segment.count:04X}",
        ))
    lines.extend(("", "; bank, destination page, source start/end, destination start/end, compressed/raw lengths", "gmc_lzss_stream_table"))
    for stream in streams:
        lines.extend((
            f"        ; {stream.name}",
            f"        fcb     ${stream.bank:02X},${stream.destination_page:02X}",
            f"        fdb     ${stream.source_address:04X},${stream.source_end:04X},"
            f"${stream.destination_address:04X},${stream.destination_end:04X},"
            f"${len(stream.compressed):04X},${len(stream.raw):04X}",
        ))
    lines.extend(("gmc_lzss_stream_end", "        fcb     $FF"))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="ascii")


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


FAMILY_MAP_SOURCES = (
    "arcade PROM 10-2 SetA attr1 (Part 1)",
    "arcade PROM 10-2 SetA attr2 (Part 2)",
    "arcade PROM 10-2 SetA attr4 (Part 3)",
    "arcade PROM 10-2 SetA attr3 (Part 4)",
    "arcade PROM 10-2 SetA attr5 (Part 5)",
    "arcade PROM 10-2 SetA attr6 (Part 6)",
    "arcade PROM 10-2 SetA attr7 (Part 7)",
    "arcade PROM 10-2 SetB attr0 (Part 8)",
)


def family_manifest(frames: list[bytes]) -> list[dict[str, object]]:
    families = []
    for family, pen_map in enumerate(GAMEPLAY_ENEMY_PEN_MAPS, start=1):
        first = (family - 1) * 16
        streams = b"".join(
            encode_sparse_frame(frame, pen_map)
            for frame in frames[first:first + 16]
        )
        families.append({
            "family": family,
            "frame_first": first,
            "frame_last": first + 15,
            "pen_map": list(pen_map),
            "map_source": FAMILY_MAP_SOURCES[family - 1],
            "stream_sha256": digest(streams),
        })
    extra_streams = b"".join(
        encode_sparse_frame(frame, ATTRACT_EXTRA_ENEMY_PEN_MAP)
        for frame in frames[128:130]
    )
    families.append({
        "family": "attract-extra",
        "frame_first": 128,
        "frame_last": 129,
        "pen_map": list(ATTRACT_EXTRA_ENEMY_PEN_MAP),
        "map_source": "retained BUG-010 appended horizontal-flip contract",
        "stream_sha256": digest(extra_streams),
    })
    return families


# @audit-producer {"id":"vegetable-sparse","symbols":["VEGETABLE_SPARSE_INDEX"],"function":"main"}
# @audit-producer {"id":"death-sparse","symbols":["DEATH_SPARSE_INDEX"],"function":"main"}
def main() -> None:
    args = parse_args()
    event_asset = args.event_art_input.read_bytes()
    dinosaur_asset = args.dinosaur_input.read_bytes()
    asset_manifest = json.loads(args.asset_manifest_input.read_text(encoding="ascii"))
    asset_details = asset_manifest.get("assets", {})
    expected_asset_names = ("special_extra_event_art", "dinosaur")
    validated_assets: dict[str, tuple[bytes, dict[str, object]]] = {}
    for name, raw in zip(expected_asset_names, (event_asset, dinosaur_asset)):
        details = asset_details.get(name)
        if (not isinstance(details, dict) or details.get("raw_bytes") != len(raw) or
                details.get("raw_sha256") != digest(raw)):
            raise SystemExit(f"sparse: {name} compiler manifest does not match payload")
        validated_assets[name] = (raw, details)
    event_details = validated_assets["special_extra_event_art"][1]
    event_page25_len = int(event_details["page25_bytes"])
    event_page25 = event_asset[:event_page25_len]
    event_page26 = event_asset[event_page25_len:]
    if (len(event_page26) != int(event_details["page26_bytes"]) or
            digest(event_page25) != event_details["page25_sha256"] or
            digest(event_page26) != event_details["page26_sha256"]):
        raise SystemExit("sparse: EVD1 page-$25/$26 partition differs from compiler manifest")
    asset_inputs = [
        ("dinosaur", dinosaur_asset, "gmc-lzss-12-4-lsb", validated_assets["dinosaur"][1])
    ]
    if args.loading_spans is not None:
        spans = args.loading_spans.read_bytes()
        span_count = sum(1 for _ in loading_spans(spans))
        asset_inputs.append(("loading_spans", spans, "gmc-lzss-12-4-lsb", {"span_count": span_count}))
    enemy_frames = compile_enemy_sprites(args.sprites)
    enemy_frames.extend(compile_attract_extra_enemy_sprites(args.sprites))
    player_frames = compile_player_sprites(args.sprites)
    enemy_pen_maps = [
        pen_map
        for pen_map in GAMEPLAY_ENEMY_PEN_MAPS
        for _ in range(16)
    ] + [ATTRACT_EXTRA_ENEMY_PEN_MAP] * 2
    enemy_payload, enemy_index, enemy_padding = pack_indexed_frames(
        enemy_frames, enemy_pen_maps, ENEMY_PAGE_BASE, ENEMY_PAGE_COUNT
    )
    player_payload, player_index, player_padding = pack_indexed_frames(
        player_frames, [PLAYER_PEN_MAP] * len(player_frames),
        PLAYER_PAGE_BASE, PLAYER_PAGE_COUNT
    )
    gate_payload = args.gate_input.read_bytes()
    presentation_payload = args.presentation_input.read_bytes()
    vegetable_payload = b""
    vegetable_index = []
    if args.adaptive_helper:
        index_address = WINDOW_BASE + len(player_payload) + len(gate_payload) + len(presentation_payload)
        if index_address != 0xAFB6:
            raise SystemExit("vegetable sparse index moved; review runtime selector")
        frames = compile_sprite_codes(args.sprites, VEGETABLE_CODES)
        streams = [
            encode_sparse_frame(frame, pen_map)
            for frame, pen_map in zip(frames, VEGETABLE_PEN_MAPS)
        ]
        address = index_address + 3 * len(frames)
        index = bytearray()
        for ordinal, stream in enumerate(streams):
            index.extend((PLAYER_PAGE_BASE, address >> 8, address & 255))
            vegetable_index.append({"frame": ordinal, "page": PLAYER_PAGE_BASE, "address": address, "bytes": len(stream)})
            address += len(stream)
        vegetable_payload = bytes(index) + b"".join(streams)
    death_index_address = (
        WINDOW_BASE + len(player_payload) + len(gate_payload) +
        len(presentation_payload) + len(vegetable_payload)
    )
    expected_death_address = 0xB676 if args.adaptive_helper else 0xAFB6
    if death_index_address != expected_death_address:
        raise SystemExit(
            f"death sparse index moved to ${death_index_address:04X}; "
            f"expected ${expected_death_address:04X}"
        )
    death_payload, death_index = compile_death_sparse_payload(
        args.sprites, death_index_address
    )
    screen_map, tiles, *_ = compile_screen(
        args.perimeter_map, args.perimeter_maze, args.perimeter_chars,
        args.sprites,
    )
    perimeter_payload = compile_perimeter_reset_payload(screen_map, tiles)
    perimeter_helper = args.perimeter_helper.read_bytes()
    if len(enemy_payload) != EXPECTED_ENEMY_BYTES:
        raise SystemExit(
            f"sparse: enemy payload is {len(enemy_payload)} bytes; "
            f"review expected {EXPECTED_ENEMY_BYTES}"
        )
    if len(player_payload) != EXPECTED_PLAYER_BYTES:
        raise SystemExit(
            f"sparse: player payload is {len(player_payload)} bytes; "
            f"review expected {EXPECTED_PLAYER_BYTES}"
        )
    if len(gate_payload) != EXPECTED_GATE_BYTES:
        raise SystemExit(
            f"sparse: gate payload is {len(gate_payload)} bytes; "
            f"review expected {EXPECTED_GATE_BYTES}"
        )
    if len(presentation_payload) != EXPECTED_PRESENTATION_BYTES:
        raise SystemExit(
            f"sparse: presentation payload is {len(presentation_payload)} bytes; "
            f"review expected {EXPECTED_PRESENTATION_BYTES}"
        )

    enemy_runtime = args.enemy_runtime.read_bytes()
    presentation_cold = args.presentation_cold.read_bytes()
    actor_records = args.actor_records.read_bytes()
    actor_underlays = args.actor_underlays.read_bytes()
    presentation_module = args.presentation_module.read_bytes()
    instruction_runtime = args.instruction_runtime.read_bytes()
    demo_runtime = args.demo_runtime.read_bytes()
    highscore_runtime = args.highscore_runtime.read_bytes()
    highscore_helper = args.highscore_helper.read_bytes()
    intermission_stage = (
        args.intermission_stage.read_bytes() if args.intermission_stage else b""
    )
    intermission_runtime = (
        args.intermission_runtime.read_bytes() if args.intermission_runtime else b""
    )
    audio_runtime = args.audio_runtime.read_bytes()
    options_runtime = args.options_runtime.read_bytes() if args.options_runtime else b""
    keybinding_runtime = (
        args.keybinding_runtime.read_bytes() if args.keybinding_runtime else b""
    )
    hud_word_helper = (
        args.hud_word_helper.read_bytes() if args.hud_word_helper else b""
    )
    keybinding_address = (
        keybinding_address_for_audio(len(audio_runtime))
        if keybinding_runtime else KEYBINDING_BASE_ADDRESS
    )
    tile_patches = args.tile_patches.read_bytes()
    if len(tile_patches) not in (0, 128):
        raise SystemExit("sparse: phase tile patches must be empty or exactly 128 bytes")
    aux_runtime_stage = build_aux_runtime_stage(
        args.aux_runtime_role,
        instruction_runtime,
        demo_runtime,
        highscore_runtime,
        highscore_helper,
        intermission_stage,
        intermission_runtime,
        options_runtime,
    )
    bank0, bank2, bank3, segments, packed_streams, rom_assets = pack_candidate_banks(
        enemy_payload, player_payload, gate_payload, presentation_payload,
        enemy_runtime, presentation_cold, presentation_module,
        perimeter_payload, perimeter_helper, instruction_runtime, demo_runtime,
        args.aux_runtime_role,
        actor_records, actor_underlays, audio_runtime, tile_patches,
        highscore_runtime, highscore_helper,
        include_streams=True,
        adaptive_helper=args.adaptive_helper.read_bytes() if args.adaptive_helper else b"",
        rate_helper=args.rate_helper.read_bytes() if args.rate_helper else b"",
        enemy_helper=args.enemy_helper.read_bytes() if args.enemy_helper else b"",
        vegetable_payload=vegetable_payload,
        death_payload=death_payload,
        keybinding_runtime=keybinding_runtime,
        hud_word_helper=hud_word_helper,
        two_player=args.two_player.read_bytes() if args.two_player else b"",
        intermission_stage=intermission_stage,
        intermission_runtime=intermission_runtime,
        options_runtime=options_runtime,
        event_page25=event_page25,
        event_page26=event_page26,
        rom_asset_inputs=asset_inputs,
    )
    outputs = (
        (args.enemy_output, enemy_payload),
        (args.player_output, player_payload),
        (args.perimeter_reset_output, perimeter_payload),
        (args.bank0_output, bank0),
        (args.bank2_output, bank2),
        (args.bank3_output, bank3),
    )
    for path, data in outputs:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    if vegetable_payload:
        (args.manifest_output.parent / "ladybug-vegetable-sparse.bin").write_bytes(vegetable_payload)
    (args.manifest_output.parent / "ladybug-death-sparse.bin").write_bytes(death_payload)
    write_loader_include(args.loader_output, segments, packed_streams)

    proof_bytes = len(BOOT_OVERFLOW_PROOF)
    used_payload_source_bytes = sum(
        segment.count for segment in segments
        if segment.target != "boot_overflow_proof"
    ) + sum(len(stream.compressed) for stream in packed_streams) + sum(
        len(asset.stored) for asset in rom_assets
    )
    bank0_used_bytes = sum(
        segment.count for segment in segments if segment.bank == 0
    ) + sum(
        len(stream.compressed) for stream in packed_streams if stream.bank == 0
    ) + sum(
        len(asset.stored) for asset in rom_assets if asset.bank == 0
    )
    usable_expansion_bytes = (
        (CART_READABLE_BYTES - BANK2_PAYLOAD_START) +
        (CART_READABLE_BYTES - ENEMY_RUNTIME_OFFSET - ENEMY_RUNTIME_RESERVED) +
        SIGNATURE_OFFSET + (ENEMY_RUNTIME_OFFSET - SIGNATURE_OFFSET - 2) +
        (CART_READABLE_BYTES - BOOT_OVERFLOW_START)
    )
    manifest = {
        "format": {
            "end": [0xFF, 0, 0],
            "shared_delta": "fb delta; values 128..167 map to stage delta minus 152",
            "extended_delta": [0xFF, "fb_delta_hi", "fb_delta_lo", "stage_delta"],
            "opaque": ["destination_delta", "length", "pixels"],
            "partial": ["destination_delta", "0x80|length", "mask_pixel_pairs"],
            "index_entry": ["physical_page", "window_address_hi", "window_address_lo"],
            "enemy_index_source": SPARSE_INDEX_ADDRESS,
            "player_index_source": SPARSE_INDEX_ADDRESS,
            "window_base": WINDOW_BASE,
            "page_bytes": PAGE_BYTES,
        },
        "compression": {
            "codec": "gmc-lzss-12-4-lsb",
            "descriptor_bytes": 14,
            "decoder_bytes": None,
            "streams": [
                {
                    "name": stream.name,
                    "bank": stream.bank,
                    "source_offset": stream.source_offset,
                    "source_address": stream.source_address,
                    "source_end": stream.source_end,
                    "destination_page": stream.destination_page,
                    "destination_address": stream.destination_address,
                    "destination_end": stream.destination_end,
                    "compressed_bytes": len(stream.compressed),
                    "raw_bytes": len(stream.raw),
                    "compressed_sha256": digest(stream.compressed),
                    "raw_sha256": digest(stream.raw),
                    "expanded_sha256": digest(
                        lzss_decompress(stream.compressed, len(stream.raw))
                    ),
                    "round_trip_exact": True,
                }
                for stream in packed_streams
            ],
        },
        "enemy": {
            "frames": len(enemy_frames),
            "bytes": len(enemy_payload),
            "index_bytes": len(enemy_frames) * 3,
            "padding_bytes": enemy_padding,
            "page_base": ENEMY_PAGE_BASE,
            "page_count": ENEMY_PAGE_COUNT,
            "sha256": digest(enemy_payload),
            "index": enemy_index,
            "palette_families": family_manifest(enemy_frames),
        },
        "player": {
            "frames": len(player_frames),
            "bytes": len(player_payload),
            "index_bytes": len(player_frames) * 3,
            "padding_bytes": player_padding,
            "page_base": PLAYER_PAGE_BASE,
            "page_count": PLAYER_PAGE_COUNT,
            "sha256": digest(player_payload),
            "index": player_index,
        },
        "gate": {
            "streams": 6,
            "bytes": len(gate_payload),
            "page": PLAYER_PAGE_BASE,
            "address": GATE_PAYLOAD_ADDRESS,
            "sha256": digest(gate_payload),
        },
        "presentation": {
            "bytes": len(presentation_payload),
            "page": PLAYER_PAGE_BASE,
            "address": PRESENTATION_PAYLOAD_ADDRESS,
            "sha256": digest(presentation_payload),
        },
        "perimeter_reset": {
            "bytes": len(perimeter_payload),
            "page": PERIMETER_RESET_PAGE,
            "address": PERIMETER_RESET_ADDRESS,
            "boot_synthesized": True,
            "source_bytes": 0,
            "sha256": digest(perimeter_payload),
            "helper_address": PERIMETER_RESET_HELPER_ADDRESS,
            "helper_bytes": len(perimeter_helper),
            "helper_sha256": digest(perimeter_helper),
            "semantic": "boot-synthesized native $2000-relative stores matching complete Green-to-White 92-box reset",
        },
        "presentation_cold": {
            "bytes": len(presentation_cold),
            "page": 0x3A,
            "page_count": 4,
            "address": WINDOW_BASE,
            "sha256": digest(presentation_cold),
        },
        "rate_helper": {
            "bytes": len(args.rate_helper.read_bytes()) if args.rate_helper else 0,
            "page": 0x34,
            "address": 0xA3B0,
            "sha256": digest(args.rate_helper.read_bytes()) if args.rate_helper else None,
        },
        "presentation_module": {
            "bytes": len(presentation_module),
            "page": LOW_RAM_DESTINATION_PAGE,
            "address": 0x1900,
            "sha256": digest(presentation_module),
        },
        "audio_runtime": {
            "bytes": len(audio_runtime),
            "page": AUDIO_RUNTIME_PAGE,
            "address": AUDIO_RUNTIME_ADDRESS,
            "sha256": digest(audio_runtime),
        },
        "keybinding_runtime": {
            "bytes": args.keybinding_runtime.stat().st_size if args.keybinding_runtime else 0,
            "page": 0x3D,
            "address": keybinding_address,
            "sha256": digest(args.keybinding_runtime.read_bytes()) if args.keybinding_runtime else None,
        },
        "hud_word_helper": {
            "bytes": len(hud_word_helper),
            "page": AUDIO_RUNTIME_PAGE,
            "address": HUD_WORD_HELPER_ADDRESS,
            "sha256": digest(hud_word_helper) if hud_word_helper else None,
        },
        "aux_runtime": {
            "role": args.aux_runtime_role,
            "copy_phase": "early_lzss" if args.aux_runtime_role == "complete" else "after_staged_audio",
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": INSTRUCTION_RUNTIME_ADDRESS,
            "stage_end": INSTRUCTION_RUNTIME_ADDRESS + len(aux_runtime_stage),
            "destination_address": 0x0300,
            "destination_end": 0x06AA,
            "staged_bytes": len(aux_runtime_stage),
            "staged_sha256": digest(aux_runtime_stage),
        },
        "phase_tile_patches": {
            "bytes": len(tile_patches),
            "stage_page": PHASE_TILE_PATCH_PAGE,
            "stage_address": PHASE_TILE_PATCH_ADDRESS,
            "instruction_bytes": len(tile_patches) // 2,
            "highscore_bytes": len(tile_patches) // 2,
            "sha256": digest(tile_patches),
        },
        "highscore_helper": {
            "bytes": len(highscore_helper),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": HIGHSCORE_PHASE_HELPER_ADDRESS,
            "sha256": digest(highscore_helper),
        },
        "options_runtime": {
            "bytes": len(options_runtime), "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": OPTIONS_RUNTIME_ADDRESS,
            "sha256": digest(options_runtime),
        },
        "highscore_runtime": {
            "bytes": len(highscore_runtime),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": HIGHSCORE_RUNTIME_ADDRESS,
            "destination_address": 0x0300,
            "destination_end": 0x0698,
            "sha256": digest(highscore_runtime),
        },
        "gmc": {
            "readable_bytes_per_bank": CART_READABLE_BYTES,
            "boot_overflow_start": BOOT_OVERFLOW_START,
            "boot_overflow_end": CART_READABLE_BYTES,
            "boot_overflow_proof_address": BOOT_OVERFLOW_PROOF_ADDRESS,
            "boot_overflow_proof_bytes": proof_bytes,
            "sparse_copy_table_ram": SPARSE_COPY_TABLE_RAM,
            "sparse_copy_table_bytes": len(segments) * 8,
            "sparse_copy_early_segment_count": sum(s.target != "presentation_auxiliary" for s in segments),
            "sparse_copy_late_segment_count": sum(s.target == "presentation_auxiliary" for s in segments),
            "sparse_copy_late_selector": SPARSE_COPY_LATE_SELECTOR,
            "boot_overflow_used_bytes": bank0_used_bytes,
            "boot_overflow_spare_bytes": (
                CART_READABLE_BYTES - BOOT_OVERFLOW_START - bank0_used_bytes
            ),
            "enemy_runtime_reserved": ENEMY_RUNTIME_RESERVED,
            "payload_bytes": used_payload_source_bytes,
            "source_bytes_including_proof": used_payload_source_bytes + proof_bytes,
            "usable_source_bytes": usable_expansion_bytes,
            "spare_bytes": (
                usable_expansion_bytes - used_payload_source_bytes - proof_bytes
            ),
            "bank0_sha256": digest(bank0),
            "bank2_sha256": digest(bank2),
            "bank3_sha256": digest(bank3),
            "segments": [
                {
                    "bank": segment.bank,
                    "source_offset": segment.source_offset,
                    "source_address": segment.source_address,
                    "destination_page": segment.destination_page,
                    "destination_address": segment.destination_address,
                    "count": segment.count,
                    "target": segment.target,
                    "target_offset": segment.target_offset,
                }
                for segment in segments
            ],
            "compressed_stream_source_bytes": sum(
                len(stream.compressed) for stream in packed_streams
            ),
            "rom_asset_source_bytes": sum(
                len(asset.stored) for asset in rom_assets
            ),
            "rom_assets": [
                {
                    "name": asset.name,
                    "codec": asset.codec,
                    "bank": asset.bank,
                    "source_offset": asset.source_offset,
                    "source_address": CART_CPU_BASE + asset.source_offset,
                    "source_end": CART_CPU_BASE + asset.source_offset + len(asset.stored),
                    "stored_bytes": len(asset.stored),
                    "raw_bytes": len(asset.raw),
                    "stored_sha256": digest(asset.stored),
                    "raw_sha256": digest(asset.raw),
                    "expanded_sha256": digest(asset.raw),
                    "round_trip_exact": True,
                    "details": asset.details,
                }
                for asset in rom_assets
            ],
        },
    }
    if args.aux_runtime_role in ("development", "complete"):
        manifest["instruction_runtime"] = {
            "role": "instructions",
            "bytes": len(instruction_runtime),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": INSTRUCTION_RUNTIME_ADDRESS,
            "destination_address": 0x0300,
            "destination_end": 0x06AA,
            "sha256": digest(instruction_runtime),
        }
    if args.aux_runtime_role in ("highscore-test", "release", "complete"):
        demo_stage_address = INSTRUCTION_RUNTIME_ADDRESS + (
            len(instruction_runtime) if args.aux_runtime_role == "complete" else 0
        )
        manifest["demo_runtime"] = {
            "role": "demo-route",
            "bytes": len(demo_runtime),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": demo_stage_address,
            "destination_address": 0x0300,
            "destination_end": 0x06AA,
            "sha256": digest(demo_runtime),
        }
    if intermission_stage or intermission_runtime:
        manifest["intermission_stage"] = {
            "bytes": len(intermission_stage),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": INTERMISSION_STAGE_ADDRESS,
            "sha256": digest(intermission_stage),
        }
        manifest["intermission_runtime"] = {
            "bytes": len(intermission_runtime),
            "stage_page": AUXILIARY_RUNTIME_PAGE,
            "stage_address": INTERMISSION_RUNTIME_ADDRESS,
            "destination_address": 0x0300,
            "destination_end": 0x06AA,
            "sha256": digest(intermission_runtime),
        }
    manifest["event_assets"] = {
        "format": event_details["format"],
        "atlas_page": EVENT_ATLAS_PAGE,
        "data_page": EVENT_DATA_PAGE,
        "page25_bytes": len(event_page25),
        "page25_sha256": digest(event_page25),
        "page26_bytes": len(event_page26),
        "page26_sha256": digest(event_page26),
        "details": event_details,
    }
    if vegetable_payload:
        manifest["vegetable"] = {"frames": len(vegetable_index), "bytes": len(vegetable_payload), "index_bytes": 3 * len(vegetable_index), "page": PLAYER_PAGE_BASE, "address": 0xAFB6, "pen_maps": [list(pm) for pm in VEGETABLE_PEN_MAPS], "index": vegetable_index, "sha256": digest(vegetable_payload)}
    manifest["death"] = {
        "frames": len(death_index),
        "bytes": len(death_payload),
        "index_bytes": 2 * len(death_index),
        "page": PLAYER_PAGE_BASE,
        "address": death_index_address,
        "index": death_index,
        "sha256": digest(death_payload),
    }
    args.manifest_output.parent.mkdir(parents=True, exist_ok=True)
    args.manifest_output.write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="ascii"
    )
    print(
        f"sparse: enemy {len(enemy_payload)}/{ENEMY_PAGE_COUNT * PAGE_BYTES}, "
        f"player {len(player_payload)}/{PLAYER_PAGE_COUNT * PAGE_BYTES}, "
        f"gate {len(gate_payload)} bytes, "
        f"presentation {len(presentation_payload)} bytes, "
        f"perimeter reset {len(perimeter_payload)} bytes, "
        f"{len(segments)} loader segments, {len(packed_streams)} LZSS streams, "
        f"{manifest['gmc']['spare_bytes']} CPU-readable GMC bytes spare"
    )


if __name__ == "__main__":
    main()
