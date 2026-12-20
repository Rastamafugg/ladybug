"""Assemble the additional audio pages and package a complete DECB disk."""

import argparse
import hashlib
import json
import subprocess
from pathlib import Path

from build_adaptive_runtime import symbols
from build_audio import ASSETS, BACKENDS, ROOT, compile_include
from gmc_lzss import compress, decompress

DECB = "/usr/local/bin/decb"
SECTOR_SIZE = 256
GRANULE_SIZE = 9 * SECTOR_SIZE
GRANULE_LIMIT = 68
PAGE_SIZE = 8192
ENTRY_POINTS = (
    "audio_engine_start", "audio_init_entry", "audio_enqueue_entry",
    "audio_hw_init", "audio_hw_mute", "audio_install_page",
    "audio_adaptive_api", "audio_adaptive_stage", "audio_adaptive_stage_end",
)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def granules(files):
    used = sum((len(data) + GRANULE_SIZE - 1) // GRANULE_SIZE for data in files)
    if used > GRANULE_LIMIT:
        raise ValueError(f"DECB image needs {used}/{GRANULE_LIMIT} granules")
    return used


def assemble(source, output, build, *definitions, format="raw"):
    subprocess.run([
        "lwasm", "-9", f"--format={format}", f"--output={output}",
        f"--map={output.with_suffix('.map')}", f"-I{output.parent}",
        f"-I{build}", f"-I{ROOT / 'src'}", f"-I{ASSETS}",
        *definitions, ROOT / "src" / source,
    ], check=True)
    return output.read_bytes()


def build_disk(build):
    work = build / "disk"
    work.mkdir(exist_ok=True)
    original = (build / "ladybug.rom").read_bytes()
    if len(original) != 8 * PAGE_SIZE:
        raise ValueError("disk package requires the complete four-bank image")
    ram_boot = assemble(
        "gmc_bootstrap.s", work / "ladybug-ram-boot.bin", build,
        "-DDISK_BOOT=1", "-DCOMPLETE_PROFILE=1", "-DHIGHSCORE_TEST_PROFILE=0",
    )
    boot_map = symbols(work / "ladybug-ram-boot.map")
    if len(ram_boot) > 0x800 or boot_map["boot_image_end"] != 0xC000 + len(ram_boot):
        raise ValueError("disk bootstrap overlaps bank-0 payloads at $C800")

    payload = bytearray(ram_boot + b"?" * (0x800 - len(ram_boot)) + original[0x800:])
    rows = ["disk_audio_sizes"]
    backend_data = {}
    cue_manifest = json.loads((ASSETS / "gmc-runtime-cues.json").read_bytes())
    cue_policy = json.loads((ASSETS / "gmc-cue-policy.json").read_bytes())
    reference = symbols(build / "ladybug-audio-runtime.map")
    entry_points = {name: reference[name] for name in ENTRY_POINTS}
    if tuple(entry_points[name] for name in ENTRY_POINTS[:3]) != (0xA000, 0xA003, 0xA006):
        raise ValueError("audio service, init and enqueue vectors moved")
    for driver, name in enumerate(BACKENDS):
        (work / "audio_backend.inc").write_text(f"AUDIO_DRIVER equ {driver}\n")
        (work / "audio_cues.inc").write_bytes(compile_include(cue_manifest, cue_policy, name))
        out = work / f"audio-{name}.bin"
        raw = assemble("audio_runtime.s", out, build, "-DADAPTIVE_RENDERING=1")
        mapped = symbols(out.with_suffix(".map"))
        if {key: mapped[key] for key in ENTRY_POINTS} != entry_points:
            raise ValueError(f"{name}: audio ABI mismatch")
        if name == "gmc" and raw != (build / "ladybug-audio-runtime.bin").read_bytes():
            raise ValueError("disk GMC audio differs from the cartridge build")
        packed = compress(raw)
        sectors = (len(packed) + SECTOR_SIZE - 1) // SECTOR_SIZE
        if len(raw) > PAGE_SIZE or sectors * SECTOR_SIZE > PAGE_SIZE:
            raise ValueError(f"{name}: audio exceeds its expanded or packed page")
        if decompress(packed, len(raw)) != raw:
            raise ValueError(f"{name}: LZSS round-trip mismatch")
        backend_data[name] = {
            "page": 0x18 + driver, "offset": len(payload), "compressed_bytes": len(packed),
            "bytes": len(raw), "sha256": digest(raw),
        }
        rows.extend((f"        fcb {sectors}", f"        fdb {len(packed)},{len(raw)}"))
        payload.extend(packed.ljust(sectors * SECTOR_SIZE, b"\0"))
    panel_path = build / "ladybug-sound-panel.bin"
    panel = panel_path.read_bytes()
    panel_symbols = symbols(panel_path.with_suffix(".map"))
    if (panel_symbols["sound_panel_paint"] != 0x8000
            or panel_symbols["sound_panel_end"] != 0x8000 + len(panel)
            or not 0 < len(panel) <= PAGE_SIZE):
        raise ValueError("Sound panel exceeds disk page $1F or its entry moved")
    packed = compress(panel)
    sectors = (len(packed) + SECTOR_SIZE - 1) // SECTOR_SIZE
    if sectors * SECTOR_SIZE > PAGE_SIZE or decompress(packed, len(panel)) != panel:
        raise ValueError("Sound panel cannot use the disk stream loader")
    panel_item = {"page": 0x1F, "offset": len(payload), "compressed_bytes": len(packed),
                  "bytes": len(panel), "sha256": digest(panel)}
    rows.append(f"        fcb {sectors}")
    rows.append(f"        fdb {len(packed)},{len(panel)}")
    payload.extend(packed.ljust(sectors * SECTOR_SIZE, b"\0"))
    rows.append("disk_audio_sizes_end")
    (work / "ladybug-disk-audio.inc").write_text("\n".join(rows) + "\n")
    loader_path = work / "LADYBUG.BIN"
    loader = assemble("disk_loader.s", loader_path, build, format="decb")
    payload_path = work / "LBPAYLD.BIN"
    payload_path.write_bytes(payload)

    files = {loader_path.name: loader, payload_path.name: payload}
    used = granules(files.values())
    image = build / "ladybug.dsk"
    temporary = image.with_suffix(".tmp.dsk")
    temporary.unlink(missing_ok=True)
    try:
        subprocess.run([DECB, "dskini", "-3", temporary], check=True)
        for name in files:
            subprocess.run([DECB, "copy", "-2", "-b", "-r", work / name, f"{temporary},{name}"],
                           check=True)
        subprocess.run([DECB, "dir", f"{temporary},"], check=True)
        temporary.replace(image)
    finally:
        temporary.unlink(missing_ok=True)
    (work / "manifest.json").write_text(json.dumps({
        "granules": used,
        "disk_sha256": digest(image.read_bytes()),
        "files": {name: {"bytes": len(data), "sha256": digest(data)} for name, data in files.items()},
        "cartridge_sha256": digest(original),
        "audio_entry_points": entry_points,
        "audio": backend_data,
        "sound_panel": panel_item,
    }, indent=2) + "\n")
    print(f"build: disk {used}/{GRANULE_LIMIT} granules, SHA-256 {digest(image.read_bytes())}")
    print("build: 7 audio backends agree on", ", ".join(
        f"{name}=${address:04X}" for name, address in entry_points.items()
    ))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-dir", type=Path, required=True)
    build_disk(parser.parse_args().build_dir.resolve())
