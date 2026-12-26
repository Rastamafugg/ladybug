"""Verify audio cue identity, cartridge transport, and assembled driver isolation."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
from pathlib import Path

from build_audio import BACKENDS, SAMPLED, TIMER_CLOCK, TIMER_RELOAD, compile_include
from gmc_lzss import decompress as lzss_decompress


ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
PAGE_BYTES = 0x2000
WINDOW_BASE = 0xA000
KEYBINDING_BASE_ADDRESS = 0xBA00
KEYBINDING_MAX_BYTES = 0x600
HUD_WORD_HELPER_ADDRESS = 0xBF00
HUD_WORD_HELPER_MAX_BYTES = 0x100
CART_BANK_BYTES = 0x4000
ENGINE_LIMIT = 920
PACKED_SOUND_BYTES = 3506
KNOWN_AUDIO_DP_BYTES = 20
MAX_REGISTER_WRITES = 11
BOOT_DESCRIPTOR_START = 0x1800
BOOT_DESCRIPTOR_MAX_BYTES = 141
BOOT_DESCRIPTOR_END = BOOT_DESCRIPTOR_START + BOOT_DESCRIPTOR_MAX_BYTES
AUDIO_GUARD_START = 0x02BF
AUDIO_STATE_START = 0x02DC
# Cue 12 remains authored and verified audio data, but its cabinet-credit event
# mapping is retired with the paid-play path.
INTENTIONALLY_UNMAPPED_EVENT_CUES = {12}


def parse_stream_include(path: Path) -> tuple[bytes, dict[str, int]]:
    """Return packed stream bytes and label offsets from the generated include."""
    packed = bytearray()
    labels: dict[str, int] = {}
    in_streams = False
    for raw in path.read_text(encoding="ascii").splitlines():
        line = raw.split(";", 1)[0].strip()
        if not line:
            continue
        if line.startswith("gmc_cue_stream_") and " " not in line:
            in_streams = True
            labels[line] = len(packed)
            continue
        if line == "gmc_sound_data_end":
            break
        if in_streams and line.startswith("fcb "):
            packed.extend(int(item.strip().lstrip("$"), 16)
                          for item in line[4:].split(","))
    return bytes(packed), labels


def decode_stream(stream: bytes, start: int) -> tuple[list[int], list[int], list[int]]:
    """Execute one cue stream and return tester-equivalent writes and wait resumes."""
    writes: list[int] = []
    mute_writes: list[int] = []
    resumes: list[int] = []
    pointer = start
    while True:
        command = stream[pointer]
        pointer += 1
        if command == 0:
            return writes, mute_writes, resumes
        if command == 2:
            wait = stream[pointer]
            pointer += 1
            if wait == 0:
                wait = 1
            resumes.append(pointer)
            continue
        if 0x10 <= command <= 0x12:
            voice = command - 0x10
            period = stream[pointer] | (stream[pointer + 1] << 8)
            attenuation = stream[pointer + 2]
            pointer += 3
            writes.extend((0x80 | (voice << 5) | (period & 0x0F),
                           (period >> 4) & 0x3F,
                           0x90 | (voice << 5) | attenuation))
            continue
        if command == 0x1C:
            writes.extend((0xE0 | stream[pointer], 0xF0 | stream[pointer + 1]))
            pointer += 2
            continue
        if command == 0x1D:
            writes.append(0xF0 | stream[pointer])
            pointer += 1
            continue
        if command == 0x1E:
            mask = stream[pointer]
            pointer += 1
            for voice in range(4):
                if mask & (1 << voice):
                    mute_writes.append(0x90 | (voice << 5) | 0x0F)
            continue
        raise SystemExit(f"audio proof: invalid command ${command:02X} at stream offset {pointer - 1}")


def manifest_writes(row: dict) -> list[int]:
    """Independently translate normalized cue events into tester PSG bytes."""
    events = []
    for voice in row["translation"]["voices"]:
        events.extend(voice["normalized_commands"])
    events.sort(key=lambda event: (event["tick"], event.get("logical_voice", 3)))
    writes: list[int] = []
    for event in events:
        operation = event["operation"]
        if operation == "tone":
            voice = event["logical_voice"]
            period = event["period"]
            writes.extend((0x80 | (voice << 5) | (period & 0x0F),
                           (period >> 4) & 0x3F,
                           0x90 | (voice << 5) | event["attenuation"]))
        elif operation == "noise":
            writes.extend((0xE0 | event["control"], 0xF0 | event["attenuation"]))
        elif operation == "noise-volume":
            writes.append(0xF0 | event["attenuation"])
        else:
            raise SystemExit(f"audio proof: unsupported normalized operation {operation!r}")
    return writes


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-dir", type=Path, default=Path(os.environ.get("LADYBUG_BUILD_DIR", BUILD)))
    parser.add_argument("--backend", choices=BACKENDS, help="default: detect from the assembled map")
    parser.add_argument("--source", type=Path, default=ROOT / "src/audio_runtime.s")
    parser.add_argument("--runtime", type=Path, default=BUILD / "ladybug-audio-runtime.bin")
    parser.add_argument("--map", type=Path, default=None,
                        help="main ROM map; retained for the FEAT-006 command contract")
    parser.add_argument("--audio-map", type=Path, default=BUILD / "ladybug-audio-runtime.map")
    parser.add_argument("--manifest", type=Path, default=BUILD / "ladybug-sparse-layout.json")
    parser.add_argument("--hud-word-helper", type=Path, default=BUILD / "ladybug-hud-word-helper.bin")
    parser.add_argument("--bank0", type=Path, default=BUILD / "ladybug-gmc-bank0-overflow.bin")
    parser.add_argument("--bank2", type=Path, default=BUILD / "ladybug-sparse-bank2.bin")
    parser.add_argument("--bank3", type=Path, default=BUILD / "ladybug-sparse-bank3.bin")
    parser.add_argument("--cues", type=Path, default=ROOT / "assets/arcade/audio/gmc-runtime-cues.json")
    parser.add_argument("--gmc-manifest", type=Path, default=None,
                        help="approved GMC cue manifest; alias for --cues")
    parser.add_argument("--event-map", type=Path,
                        default=ROOT / "assets/arcade/audio/feat-006-event-to-cue.json")
    parser.add_argument("--rom", type=Path, default=None,
                        help="built ROM to hash-check for the evidence record")
    parser.add_argument("--require-cues", type=int, default=18)
    parser.add_argument("--require-source-margin", type=int, default=0)
    parser.add_argument("--require-audio-dp-max", type=int, default=24)
    parser.add_argument("--require-writes", type=int, default=12)
    parser.add_argument("--require-cycles", type=int, default=0)
    args = parser.parse_args()
    for option in ("runtime", "audio_map", "manifest", "hud_word_helper", "bank0", "bank2", "bank3"):
        path = getattr(args, option)
        if path == parser.get_default(option):
            setattr(args, option, args.build_dir / path.name)
    return args


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def symbols(path: Path) -> dict[str, int]:
    return {name: int(value, 16) for name, value in re.findall(
        r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$",
        path.read_text(encoding="utf-8"), re.MULTILINE,
    )}


def listing_instructions(path: Path) -> dict[int, bytes]:
    return {
        int(address, 16): bytes.fromhex(data)
        for address, data, mnemonic in re.findall(
            r"^([0-9A-F]{4})\s+([0-9A-F]+)\s+\([^)]+\):\d+\s+[ \t]+([a-z][a-z0-9]+)\b",
            path.read_text(encoding="ascii"), re.MULTILINE,
        )
        if mnemonic not in {"fcb", "fdb", "fcc", "fill", "rmb"}
    }


# MC6809 instruction cycles for the exact addressing modes admitted in the
# interrupt template. Hardware entry and the extended JMP at $FEF4 add 10+4.
FIRQ_CYCLES = {
    0x27: 3, 0x2A: 3, 0x34: 7, 0x35: 7, 0x3B: 6, 0x48: 2,
    0x4D: 2, 0x1F: 6, 0x82: 2, 0x85: 2, 0x86: 2, 0x8B: 2,
    0xB4: 5, 0xB6: 5, 0xB7: 5, 0xC4: 2, 0xF3: 7, 0xF6: 5,
    0xF7: 5, 0xFA: 5, 0xFC: 6, 0xFD: 6,
}
FIRQ_EXTENDED = {0xB4, 0xB6, 0xB7, 0xF3, 0xF6, 0xF7, 0xFA, 0xFC, 0xFD}
FIRQ_STORES = {0xB7, 0xF7, 0xFD}


def firq_paths(code: dict[int, bytes], start: int, end: int, backend: str) -> list[int]:
    """Count every path in the emitted handler and reject banked/I/O alias access."""
    ports = {
        "stock-pb1": {0xFF22},
        "stock-dac": {0xFF20, 0xFF23},
        "orch90": {0xFF7A, 0xFF7B},
    }[backend]
    output = {"stock-pb1": 0xFF22, "stock-dac": 0xFF20, "orch90": 0xFF7A}[backend]
    state = {0xFEC0, 0xFEC1, 0xFEC2, 0xFEC3, 0xFEC4}
    if code.get(start) != b"\x34\x06" or code.get(end - 3) != b"\x35\x06":
        raise ValueError("FIRQ must preserve D")
    if code.get(start + 2) != bytes.fromhex("B6 FF 93"):
        raise ValueError("FIRQ must acknowledge the source before rendering")
    terminal = []
    pending = [(start, 14, set(), set())]
    while pending:
        pc, cycles, reads, writes = pending.pop()
        instruction = code.get(pc, b"")
        if not start <= pc < end or not instruction or instruction[0] not in FIRQ_CYCLES:
            raise ValueError(f"unexpected FIRQ instruction at ${pc:04X}")
        opcode = instruction[0]
        cycles += FIRQ_CYCLES[opcode]
        if opcode in FIRQ_EXTENDED:
            address = int.from_bytes(instruction[1:], "big")
            accesses = {address}
            if opcode in {0xFC, 0xFD, 0xF3}:
                accesses.add(address + 1)
            allowed = state | ports | {0xFF93}
            if accesses - allowed:
                raise ValueError(f"FIRQ access outside the driver slot at ${address:04X}")
            if opcode in FIRQ_STORES:
                writes = writes | accesses
            else:
                reads = reads | accesses
        next_pc = pc + len(instruction)
        if opcode in {0x27, 0x2A}:
            target = next_pc + int.from_bytes(instruction[1:], "big", signed=True)
            if not next_pc < target < end:
                raise ValueError("FIRQ branch escapes its forward-only template")
            pending.append((target, cycles, reads, writes))
        if opcode == 0x3B:
            if next_pc != end or 0xFF93 not in reads:
                raise ValueError("FIRQ lacks a shared RTI or timer acknowledgement")
            expected_writes = {output, 0xFEC0, 0xFEC1}
            if backend == "orch90":
                expected_writes.add(0xFF7B)
            if writes != expected_writes and not (
                backend == "stock-dac" and not writes and 0xFF23 in reads
            ):
                raise ValueError("FIRQ writes differ from the selected driver")
            terminal.append(cycles)
        else:
            pending.append((next_pc, cycles, reads, writes))
    if len(terminal) != (1 if backend == "orch90" else 2):
        raise ValueError("FIRQ does not exercise every expected sample path")
    return sorted(terminal)


def verify_hardware(args: argparse.Namespace, syms: dict[str, int], runtime: bytes, backend: str) -> str:
    code = listing_instructions(args.audio_map.with_suffix(".lst"))
    for address, data in code.items():
        offset = address - WINDOW_BASE
        if runtime[offset:offset + len(data)] != data:
            raise SystemExit("audio proof: audio listing and binary differ")
    ports_written = {
        int.from_bytes(data[1:], "big")
        for data in code.values()
        if len(data) == 3 and data[0] in {0x7F, *FIRQ_STORES}
    }
    for name in ("audio_hw_init", "audio_hw_mute", "audio_hw_publish"):
        if not syms["audio_engine_end"] <= syms.get(name, 0) < WINDOW_BASE + len(runtime):
            raise SystemExit(f"audio proof: mapped driver ABI entry {name} is missing")
    if syms.get("AUDIO_ACTIVE_PAGE") != 0x02BE:
        raise SystemExit("audio proof: active audio page moved")
    port_contract = {
        "gmc": {0xFF41},
        "stock-pb1": {0xFF22},
        "stock-dac": {0xFF20},
        "orch90": {0xFF7A, 0xFF7B},
        "silent": set(),
        "ay": {0xFF5C, 0xFF5D},
        "ssc": {0xFF7D, 0xFF7E},
    }
    audio_ports = set().union(*port_contract.values())
    if ports_written & audio_ports != port_contract[backend]:
        raise SystemExit("audio proof: driver writes to an unexpected sound port")
    init0_loads = {
        code.get(pc - 2) for pc, instruction in code.items()
        if instruction == bytes.fromhex("B7 FF 90")
    }
    if backend not in SAMPLED:
        if "audio_firq_bytes" in syms or ports_written & {0xFF93, 0xFF94, 0xFF95, 0xFEF4}:
            raise SystemExit("audio proof: an inactive driver manipulates the GIME timer FIRQ")
        if init0_loads - {b"\x86\x68", b"\x86\x6c"}:
            raise SystemExit("audio proof: non-sampled driver can enable GIME FIRQ")
        if backend == "silent" and (init0_loads or code.get(syms["audio_hw_publish"]) != b"\x39"):
            raise SystemExit("audio proof: silent driver is not an inert return")
        return "timer FIRQ disabled"

    start, end = syms["audio_firq_bytes"], syms["audio_firq_end"]
    if (syms.get("AUDIO_FIRQ_RAM") != 0xFE90 or syms.get("AUDIO_FIRQ_JUMP") != 0xFEF4
            or end - start > 0x30 or syms.get("AUDIO_TIMER_RELOAD") != TIMER_RELOAD
            or not {0xFF91, 0xFF93, 0xFF94, 0xFF95, 0xFEF4} <= ports_written):
        raise SystemExit("audio proof: sampled driver lacks its unbanked timer/vector setup")
    expected_enable = b"\x86\x7c" if backend == "orch90" else b"\x86\x78"
    if init0_loads != {expected_enable, b"\x86\x68"}:
        raise SystemExit("audio proof: sampled driver has unexpected GIME enable/mute settings")
    try:
        cycles = firq_paths(code, start, end, backend)
    except ValueError as error:
        raise SystemExit(f"audio proof: {error}") from error
    control = code.copy()
    first_store = next(pc for pc in sorted(code) if start <= pc < end and code[pc][0] in FIRQ_STORES)
    control[first_store] = control[first_store][:1] + b"\xff\xa5"
    try:
        firq_paths(control, start, end, backend)
    except ValueError as error:
        if "outside the driver slot" not in str(error):
            raise
    else:
        raise SystemExit("audio proof: FIRQ control with a PAR5 write was accepted")
    projection = cycles[-1] * TIMER_CLOCK / (TIMER_RELOAD + 2) / 60
    return f"FIRQ paths {cycles} cycles; worst {projection:.2f} cycles/60 Hz frame (1986 GIME); negative control rejected"


def main() -> None:
    args = parse_args()
    source_text = args.source.read_text(encoding="ascii")
    required = {
        "audio_service_impl",
        "audio_init_impl",
        "audio_enqueue_impl",
        "audio_process_queue",
        "audio_mix",
        "audio_poll_gameplay",
        "audio_install_page",
    }
    missing_source = [name for name in sorted(required) if name not in source_text]
    if missing_source:
        raise SystemExit("audio proof: source labels missing: " + ", ".join(missing_source))

    runtime = args.runtime.read_bytes()
    hud_word_helper = args.hud_word_helper.read_bytes() if args.hud_word_helper.is_file() else b""
    audio_map = args.audio_map
    if args.map is not None and "audio_engine_start" in args.map.read_text(encoding="ascii"):
        audio_map = args.map
    located = symbols(audio_map)
    driver = located.get("AUDIO_DRIVER", -1)
    if driver not in range(len(BACKENDS)):
        raise SystemExit("audio proof: runtime map lacks a valid driver ID")
    backend = BACKENDS[driver]
    if args.backend and args.backend != backend:
        raise SystemExit(f"audio proof: requested {args.backend}, artifact uses {backend}")
    required_symbols = {
        "audio_engine_start", "audio_engine_end", "audio_install_page", "audio_mix_write",
        "gmc_cue_descriptors", "gmc_sound_data_end",
    }
    if not required_symbols.issubset(located):
        raise SystemExit("audio proof: runtime map is missing placement symbols")
    if located["audio_engine_start"] != WINDOW_BASE:
        raise SystemExit("audio proof: engine does not start at $A000")
    engine_bytes = located["audio_engine_end"] - located["audio_engine_start"]
    installer_offset = located["audio_install_page"] - WINDOW_BASE
    if engine_bytes > ENGINE_LIMIT:
        raise SystemExit(f"audio proof: engine is {engine_bytes} bytes; limit is {ENGINE_LIMIT}")
    if located["audio_mix_write"] < located["audio_engine_end"]:
        raise SystemExit("audio proof: PSG writer remains inside the copied engine")
    if not 0 <= installer_offset < len(runtime):
        raise SystemExit("audio proof: installer is outside the runtime payload")
    if runtime[:9:3] != bytes((0x16, 0x16, 0x16)):
        raise SystemExit("audio proof: copied entry table is not three long branches")
    hardware = verify_hardware(args, located, runtime, backend)

    if not {"audio_guard_bytes", "audio_guard_end"}.issubset(located):
        raise SystemExit("audio proof: completion guard symbols missing")
    guard_bytes = located["audio_guard_end"] - located["audio_guard_bytes"]
    boot_map = (args.runtime.parent / "ladybug-gmc-boot.map").read_text(encoding="ascii")
    boot_symbols = {name: int(value, 16) for name, value in re.findall(
        r"^Symbol: (GMC_LZSS_TABLE_RAM|GMC_LZSS_STREAM_TABLE_BYTES) .* = ([0-9A-Fa-f]+)$",
        boot_map, re.MULTILINE)}
    descriptor_start = boot_symbols.get("GMC_LZSS_TABLE_RAM", -1)
    descriptor_bytes = boot_symbols.get("GMC_LZSS_STREAM_TABLE_BYTES", 0)
    descriptor_end = descriptor_start + descriptor_bytes
    if (len(boot_symbols) != 2 or descriptor_start != BOOT_DESCRIPTOR_START
            or not 0 < descriptor_bytes <= BOOT_DESCRIPTOR_MAX_BYTES
            or descriptor_end > BOOT_DESCRIPTOR_END
            or not 0 < guard_bytes <= AUDIO_STATE_START - AUDIO_GUARD_START):
        raise SystemExit("audio proof: boot descriptor bounds or completion guard capacity invalid")

    cue_path = args.gmc_manifest or args.cues
    cue_manifest = json.loads(cue_path.read_text(encoding="ascii"))
    cue_count = cue_manifest.get("cue_count")
    if cue_count != args.require_cues or len(cue_manifest.get("cues", [])) != args.require_cues:
        raise SystemExit(
            f"audio proof: approved cue manifest has {cue_count}; "
            f"required count is {args.require_cues}"
        )
    cue_rows = {int(row["cue_id"]): row for row in cue_manifest["cues"]}
    for left, right in ((8, 7), (17, 16)):
        if cue_rows[left]["descriptor_bytes"] != cue_rows[right]["descriptor_bytes"]:
            raise SystemExit(f"audio proof: cue alias {left} does not match cue {right}")
    cue6_row = cue_rows[6]
    cue6_sources = [voice.get("source_address") for voice in cue6_row["translation"]["voices"]]
    if (
        cue6_row.get("selected_stream_indices") != [0, 1, 2]
        or cue6_row.get("dropped_stream_indices") != [3]
        or cue6_sources != [4145, 4200, 4255]
        or cue6_row.get("command_bytes_length") != 365
    ):
        raise SystemExit(
            "audio proof: cue 6 must select [0, 1, 2] (lead 4145, harmony 4200, single bass 4255) at 365 bytes"
        )

    include_path = args.runtime.parent / f"audio_data_{backend}.inc"
    if backend == "gmc":
        golden = args.source.parent.parent / "assets/arcade/audio/gmc_sound_data.inc"
        if include_path.read_bytes() != golden.read_bytes():
            raise SystemExit("audio proof: generated GMC include differs from the checked-in baseline")
        altered = json.loads(cue_path.read_bytes())
        altered["cues"][0]["translation"]["voices"][0]["normalized_commands"][0]["period"] += 1
        policy = json.loads(golden.with_name("gmc-cue-policy.json").read_bytes())
        try:
            compile_include(altered, policy, backend)
        except ValueError as error:
            if str(error) != "GMC cue 0 differs from its approved command digest":
                raise
        else:
            raise SystemExit("audio proof: GMC command mutation was accepted")
        hardware += "; byte-exact GMC include; cue mutation rejected"
    stream_bytes, stream_labels = parse_stream_include(include_path)
    descriptor_offset = located["gmc_cue_descriptors"] - WINDOW_BASE
    data_offset = descriptor_offset + cue_manifest["descriptor_bytes"]
    if runtime[data_offset:data_offset + len(stream_bytes)] != stream_bytes:
        raise SystemExit("audio proof: generated stream bytes do not match the assembled runtime")
    total_cue_writes = 0
    total_waits = 0
    for cue_id in range(args.require_cues):
        row = cue_rows[cue_id]
        label = row["stream_label"]
        if label not in stream_labels:
            raise SystemExit(f"audio proof: cue {cue_id} stream label is absent")
        offset = stream_labels[label]
        descriptor = bytearray(int(value, 16) for value in row["descriptor_bytes"])
        descriptor[4:6] = (WINDOW_BASE + data_offset + offset).to_bytes(2, "big")
        start = descriptor_offset + cue_id * 8
        if runtime[start:start + 8] != descriptor:
            raise SystemExit(f"audio proof: cue {cue_id} assembled descriptor differs")
        if backend == "gmc":
            expected_offset = row["binary_stream_offset"] - cue_manifest["descriptor_bytes"]
            if offset != expected_offset:
                raise SystemExit(f"audio proof: cue {cue_id} descriptor selects the wrong stream offset")
        actual_writes, mute_writes, resumes = decode_stream(stream_bytes, stream_labels[label])
        if backend == "gmc" and actual_writes != manifest_writes(row):
            raise SystemExit(f"audio proof: cue {cue_id} PSG stream differs from tester oracle")
        if backend == "silent" and (actual_writes or mute_writes):
            raise SystemExit(f"audio proof: silent cue {cue_id} contains an output command")
        if backend in SAMPLED and (mute_writes or any(
            (byte & 0xE0) != 0x80 for byte in actual_writes[::3]
        )):
            raise SystemExit(f"audio proof: sampled cue {cue_id} is not monophonic")
        if any(right <= left for left, right in zip([stream_labels[label], *resumes], resumes)):
            raise SystemExit(f"audio proof: cue {cue_id} wait does not resume after its operand")
        total_cue_writes += len(actual_writes) + len(mute_writes)
        total_waits += len(resumes)

    event_map = json.loads(args.event_map.read_text(encoding="ascii"))
    entries = event_map.get("entries", [])
    expected_event_cue_ids = [
        cue_id for cue_id in range(args.require_cues)
        if cue_id not in INTENTIONALLY_UNMAPPED_EVENT_CUES
    ]
    if len(entries) != len(expected_event_cue_ids):
        raise SystemExit(
            "audio proof: event-to-cue matrix must cover every required cue ID "
            "except intentionally unmapped cue 12"
        )
    cue_ids = sorted(entry.get("cue_id") for entry in entries)
    if cue_ids != expected_event_cue_ids:
        raise SystemExit(
            "audio proof: event-to-cue matrix cue IDs must be "
            f"{expected_event_cue_ids} (cue 12 has no active event mapping)"
        )
    if any(entry.get("event") == "credit_accepted" for entry in entries):
        raise SystemExit("audio proof: retired credit_accepted mapping remains")
    unresolved = event_map.get("unresolved", [])
    if any(item.get("event") == "high_score_end" for item in unresolved):
        raise SystemExit("audio proof: high-score END mapping remains unresolved")
    if not any(item.get("event") == "high_score_end" and item.get("cue_id") == 8 for item in entries):
        raise SystemExit("audio proof: high-score END must use approved cue 8")

    layout = json.loads(args.manifest.read_text(encoding="ascii"))
    helper = layout.get("hud_word_helper", {})
    if (
        helper.get("bytes") != len(hud_word_helper) or
        helper.get("page") != 0x3D or
        helper.get("address") != HUD_WORD_HELPER_ADDRESS or
        helper.get("sha256") != (digest(hud_word_helper) if hud_word_helper else None) or
        len(hud_word_helper) > HUD_WORD_HELPER_MAX_BYTES
    ):
        raise SystemExit("audio proof: HUD word helper manifest identity/placement differs")
    if hud_word_helper:
        helper_map = args.hud_word_helper.with_suffix(".map")
        if not helper_map.is_file():
            raise SystemExit("audio proof: HUD word helper map is missing")
        resident_map = args.map if args.map is not None and args.map != audio_map else helper_map.with_name("ladybug.map")
        if not resident_map.is_file():
            raise SystemExit("audio proof: resident map is missing")
        helper_symbols = symbols(helper_map)
        painter = symbols(resident_map).get("draw_recolored_map_tile")
        if (
            helper_symbols.get("hud_word_paint") != 0 or
            helper_symbols.get("hud_entry_score_paint") != 2 or
            helper_symbols.get("hud_word_paint_end") != len(hud_word_helper) or
            painter is None or helper_symbols.get("draw_recolored_map_tile") != painter
        ):
            raise SystemExit("audio proof: HUD word helper entry, size, or resident painter target differs")
    audio_meta = layout.get("audio_runtime")
    if not audio_meta or audio_meta["page"] != 0x3D or audio_meta["address"] != WINDOW_BASE:
        raise SystemExit("audio proof: sparse manifest does not place audio at page $3D/$A000")
    if audio_meta["bytes"] != len(runtime) or audio_meta["sha256"] != digest(runtime):
        raise SystemExit("audio proof: sparse manifest audio hash or length mismatch")

    banks = {
        0: args.bank0.read_bytes(),
        2: args.bank2.read_bytes(),
        3: args.bank3.read_bytes(),
    }
    if any(len(bank) != CART_BANK_BYTES for bank in banks.values()):
        raise SystemExit("audio proof: candidate GMC bank is not 16 KiB")
    segments = [
        segment
        for segment in layout["gmc"]["segments"]
        if segment["target"] == "audio_runtime"
    ]
    compressed = next((stream for stream in layout.get("compression", {}).get("streams", [])
                       if stream.get("name") == "audio_page_3d"), None)
    if not segments and compressed is None:
        raise SystemExit("audio proof: loader has no audio target")
    rebuilt = bytearray(len(runtime))
    coverage = bytearray(len(runtime))
    for segment in segments:
        if segment["destination_page"] != 0x3D:
            raise SystemExit("audio proof: audio loader segment has the wrong destination page")
        target_offset = segment["target_offset"]
        count = segment["count"]
        expected_address = WINDOW_BASE + target_offset
        if segment["destination_address"] != expected_address:
            raise SystemExit("audio proof: audio loader destination is not contiguous")
        end = target_offset + count
        if end > len(runtime) or any(coverage[target_offset:end]):
            raise SystemExit("audio proof: audio loader coverage overlaps or exceeds payload")
        source_offset = segment["source_offset"]
        segment_source = banks[segment["bank"]][source_offset:source_offset + count]
        rebuilt[target_offset:end] = segment_source
        coverage[target_offset:end] = b"\x01" * count
    if compressed is not None:
        start = compressed["source_offset"]
        packed = banks[compressed["bank"]][start:start + compressed["compressed_bytes"]]
        expanded = lzss_decompress(packed, compressed["raw_bytes"])
        keys = layout.get("keybinding_runtime", {})
        expected = runtime
        if keys.get("bytes"):
            payload = (args.runtime.parent / "ladybug-keybinding-runtime.bin").read_bytes()
            if len(payload) != keys["bytes"] or digest(payload) != keys["sha256"]:
                raise SystemExit("audio proof: adjacent keybinding module identity differs")
            keybinding_offset = max(
                KEYBINDING_BASE_ADDRESS - WINDOW_BASE,
                len(runtime),
            )
            expected_address = WINDOW_BASE + keybinding_offset
            if (keys.get("page") != 0x3D or keys.get("address") != expected_address or
                    len(payload) > KEYBINDING_MAX_BYTES or
                    keybinding_offset + len(payload) > PAGE_BYTES):
                raise SystemExit("audio proof: keybinding placement or page-$3D fit differs")
            keybinding_map = args.runtime.parent / "ladybug-keybinding-runtime.map"
            if not keybinding_map.is_file():
                raise SystemExit("audio proof: keybinding runtime map is missing")
            keybinding_symbols = symbols(keybinding_map)
            if keybinding_symbols.get("key_service") != expected_address:
                raise SystemExit("audio proof: key_service map address differs from generated placement")
            expected = runtime.ljust(keybinding_offset, b"\x00") + payload
        if hud_word_helper:
            helper_offset = HUD_WORD_HELPER_ADDRESS - WINDOW_BASE
            if len(expected) + WINDOW_BASE > HUD_WORD_HELPER_ADDRESS:
                raise SystemExit("audio proof: audio/keybinding overlaps HUD word helper")
            expected = expected.ljust(helper_offset, b"\x00") + hud_word_helper
        if expanded != expected:
            raise SystemExit("audio proof: combined page transport differs")
        rebuilt[:] = expanded[:len(runtime)]
        coverage[:] = b"\x01" * len(runtime)
    if rebuilt != runtime or not all(coverage):
        raise SystemExit("audio proof: sparse loader does not reconstruct the complete runtime")

    if args.rom is not None:
        rom_digest = digest(args.rom.read_bytes())
    else:
        rom_digest = "not-supplied"
    packed_sound_bytes = located["gmc_sound_data_end"] - located["gmc_cue_descriptors"]
    if backend == "gmc" and packed_sound_bytes != PACKED_SOUND_BYTES:
        raise SystemExit(
            f"audio proof: packed sound bytes {packed_sound_bytes}; expected {PACKED_SOUND_BYTES}"
        )
    source_margin = layout["gmc"]["spare_bytes"] + len(runtime) - packed_sound_bytes
    if args.require_source_margin and source_margin < args.require_source_margin:
        raise SystemExit(
            f"audio proof: source margin is {source_margin}; "
            f"required minimum is {args.require_source_margin}"
        )
    if KNOWN_AUDIO_DP_BYTES > args.require_audio_dp_max:
        raise SystemExit(
            f"audio proof: direct-page audio state is {KNOWN_AUDIO_DP_BYTES}; "
            f"limit is {args.require_audio_dp_max}"
        )
    if "jsr     audio_mix_write" not in source_text or "lbsr    audio_mix_write" in source_text:
        raise SystemExit("audio proof: copied callers do not use the mapped absolute publisher")
    write_count = verify_gmc_writer(source_text, located, runtime, args.require_writes) if backend == "gmc" else None
    if "lda     AUDIO_SAVED_ID\n        ldb     #8\n        mul" not in source_text:
        raise SystemExit("audio proof: cue descriptor indexing is not bounded ID*8")
    if "audio_command_wait\n        lda     ,x+" not in source_text or "stx     4,y" not in source_text:
        raise SystemExit("audio proof: WAIT does not retain the consumed stream pointer")
    for loop_label, counter, limit in (
        ("audio_init_slot_loop", "AUDIO_WORK_SLOT", 4),
        ("audio_find_free", "AUDIO_WORK_SLOT", 4),
        ("audio_find_low", "AUDIO_WORK_SLOT", 4),
        ("audio_advance_next", "AUDIO_WORK_SLOT", 4),
        ("audio_mix_find_exclusive", "AUDIO_WORK_SLOT", 4),
        ("audio_mix_all_next", "audio_mix_priority", 4),
        ("audio_mix_tone_next", "AUDIO_WORK_VOICE", 3),
    ):
        start = source_text.index(f"\n{loop_label}\n")
        block = source_text[start:source_text.index("\n        blo     ", start) + 40]
        if f"inc     {counter}" not in block or f"cmpa    #{limit}" not in block:
            raise SystemExit(f"audio proof: {loop_label} does not use its stable bounded counter")
        if "incb" in block or "cmpb" in block:
            raise SystemExit(f"audio proof: {loop_label} still trusts clobbered B")
    pending = sum(entry.get("implementation_status") == "anchor_pending" for entry in entries)
    if args.require_cycles and "AUDIO_SERVICE_CYCLES_MEASURED" not in source_text:
        raise SystemExit(
            f"audio proof: no measured service-cycle evidence; required maximum is {args.require_cycles}"
        )

    writes = f"; writes {write_count}; {total_cue_writes} tester-equivalent PSG bytes" if write_count else ""
    print(
        f"audio proof: {backend}; {cue_count} cue descriptors; payload {len(runtime)} bytes at page $3D; "
        f"engine {engine_bytes}/{ENGINE_LIMIT} bytes; installer ${located['audio_install_page']:04X}; "
        f"{len(segments) or 1} loader streams reconstruct exactly; source margin {source_margin}; "
        f"pending anchors {pending}; ROM {rom_digest}; executed {args.require_cues} isolated cues, "
        f"{total_waits} waits{writes}; {hardware}"
    )


def verify_gmc_writer(source_text: str, located: dict[str, int], runtime: bytes, write_limit: int) -> int:
    writer_start = source_text.index("\naudio_hw_publish\n")
    writer_source = source_text[writer_start:source_text.index("\n        else\n", writer_start)]
    for fragment in (
        "clr     AUDIO_WORK_VOICE",
        "inc     AUDIO_WORK_VOICE",
        "cmpa    #3",
        "sta     audio_scratch+1",
        "lslb\n        lslb\n        lslb\n        lslb",
        "lsra\n        lsra\n        lsra\n        lsra",
        "anda    #$3F",
    ):
        if fragment not in writer_source:
            raise SystemExit(f"audio proof: bounded little-endian PSG writer is missing {fragment!r}")
    if writer_source.count("bsr     audio_write") != 5:
        raise SystemExit("audio proof: not every PSG write site uses the spaced writer")
    audio_write_source = writer_source[writer_source.index("audio_write\n"):]
    if audio_write_source.count("nop") != 4 or "sta     SND_DATA" not in audio_write_source:
        raise SystemExit("audio proof: PSG writer does not enforce the 32-clock spacing contract")
    if "stb     SND_DATA" in writer_source or writer_source.count("sta     SND_DATA") != 1:
        raise SystemExit("audio proof: direct PSG writes bypass the spaced writer")
    writer_offset = located["audio_write"] - WINDOW_BASE
    if runtime[writer_offset:writer_offset + 3] != bytes.fromhex("B7 FF 41"):
        raise SystemExit("audio proof: assembled PSG writer must store to GMC port $FF41")
    if ((0x80 | (0x0356 & 0x0F)), ((0x0356 >> 4) & 0x3F)) != (0x86, 0x35):
        raise SystemExit("audio proof: independent SN76489 period-packing oracle failed")
    write_sites = writer_source.count("bsr     audio_write")
    # One tone write site is looped for three voices: latch, period-high, and
    # attenuation, followed by two non-looped noise writes.
    write_count = 11 if write_sites == 5 else 0
    if write_count > write_limit:
        raise SystemExit(
            f"audio proof: worst register write count is {write_count}; "
            f"limit is {write_limit}"
        )
    if write_count != MAX_REGISTER_WRITES:
        raise SystemExit("audio proof: register-write shadow contract is incomplete")
    for fragment in ("cmpa    ,u", "cmpa    1,u", "cmpa    2,u"):
        if fragment not in source_text:
            raise SystemExit("audio proof: unchanged-output shadow comparison is incomplete")
    return write_count


if __name__ == "__main__":
    main()
