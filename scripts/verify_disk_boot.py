"""Check DECB packaging and one 30-second natural XRoar disk boot."""

import argparse
import json
import re
import socket
import subprocess
import tempfile
import time
from pathlib import Path

from build_adaptive_runtime import symbols
from build_disk import DECB, GRANULE_LIMIT, GRANULE_SIZE, SECTOR_SIZE, digest, granules
from gmc_lzss import decompress

DEADLINE = 30
INTERNAL_MASK = 0x16


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate_fat(image, manifest):
    track_size = 18 * SECTOR_SIZE
    require(len(image) == 35 * track_size, "expected a headerless 35-track DECB image")
    track = 17 * track_size
    fat = image[track + SECTOR_SIZE:track + SECTOR_SIZE + GRANULE_LIMIT]
    directory = image[track + 2 * SECTOR_SIZE:track + 11 * SECTOR_SIZE]
    names = set()
    allocated = set()
    for offset in range(0, len(directory), 32):
        entry = directory[offset:offset + 32]
        if entry[0] == 255:
            break
        if entry[0] == 0:
            continue
        name = entry[:8].decode("ascii").rstrip() + "." + entry[8:11].decode("ascii")
        require(name not in names and name in manifest["files"], f"unexpected file {name}")
        require(entry[11:13] == b"\x02\x00", f"{name} is not a machine-language binary")
        names.add(name)
        block = entry[13]
        sectors = 0
        while True:
            require(block < GRANULE_LIMIT and block not in allocated,
                    f"{name} has an invalid, cyclic or cross-linked FAT chain")
            allocated.add(block)
            following = fat[block]
            if 0xC1 <= following <= 0xC9:
                sectors += following - 0xC0
                break
            sectors += 9
            block = following
        last = int.from_bytes(entry[14:16], "big")
        require(1 <= last <= SECTOR_SIZE, f"{name} has an invalid final sector length")
        require((sectors - 1) * SECTOR_SIZE + last == manifest["files"][name]["bytes"],
                f"{name} FAT length disagrees with the package")
    require(names == manifest["files"].keys(), "missing package files")
    require(allocated == {i for i, value in enumerate(fat) if value != 255},
            "disk contains orphaned granules")
    require(len(allocated) == manifest["granules"], "granule count disagrees with build")
    return len(allocated)


def verify_integrity(build, manifest):
    image = build / "ladybug.dsk"
    data = image.read_bytes()
    used = validate_fat(data, manifest)
    require(digest(data) == manifest["disk_sha256"], "disk SHA-256 differs from build")
    subprocess.run([DECB, "dir", f"{image},"], check=True, timeout=10)
    with tempfile.TemporaryDirectory(prefix="ladybug-decb-") as tmp:
        for name, expected in manifest["files"].items():
            output = Path(tmp) / name
            subprocess.run([DECB, "copy", "-r", f"{image},{name}", output],
                           check=True, timeout=10)
            extracted = output.read_bytes()
            require(len(extracted) == expected["bytes"] and digest(extracted) == expected["sha256"],
                    f"{name}: extracted payload differs")
            print(f"F21-01 {name} {len(extracted)} bytes sha256={digest(extracted)}")

        cartridge = (build / "ladybug.rom").read_bytes()
        require(digest(cartridge) == manifest["cartridge_sha256"], "cartridge identity changed")
        payload = (Path(tmp) / "LBPAYLD.BIN").read_bytes()
        require(payload[0x800:65536] == cartridge[0x800:],
                "disk sparse/presentation/event, resident or enemy source bytes differ")
        for name, item in {**manifest["audio"], "sound_panel": manifest["sound_panel"]}.items():
            packed = payload[item["offset"]:item["offset"] + item["compressed_bytes"]]
            raw = decompress(packed, item["bytes"])
            require(digest(raw) == item["sha256"], f"{name}: extracted bank differs")

    try:
        granules([bytes(GRANULE_LIMIT * GRANULE_SIZE + 1)])
    except ValueError:
        print("F21-01 oversized negative control rejected at 69 granules")
    else:
        raise ValueError("oversized negative control was accepted")
    print(f"F21-01 PASS {used}/{GRANULE_LIMIT} granules sha256={digest(data)}")


def verify_boot(build, manifest, xroar, gdb):
    version = subprocess.check_output([xroar, "--version"], text=True, timeout=5).splitlines()[0]
    require(version == "XRoar 1.10", f"F21-02 requires XRoar 1.10, found {version}")
    disk = build / "ladybug.dsk"
    require(digest(disk.read_bytes()) == manifest["disk_sha256"], "unexpected boot image SHA-256")
    boot = symbols(build / "disk/ladybug-ram-boot.map")
    handoff = 0x300 + boot["boot_runtime_handoff"] - boot["loader_start"]
    attract = symbols(build / "ladybug-presentation-runtime.map")["attract_tick"]
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        port = sock.getsockname()[1]
    with tempfile.TemporaryDirectory(prefix="ladybug-disk-boot-") as tmp:
        tmp = Path(tmp)
        commands = [
            "set pagination off", "set confirm off",
            "set remote supported-packets-packet off", "set tcp auto-retry on",
            "set tcp connect-timeout 4", f"target remote 127.0.0.1:{port}",
            f"tbreak *0x{handoff:04x} if *(unsigned char *)0x02f0 == 0xa5",
            "continue", "stepi",
            r'printf "F21-HANDOFF %04x\n", $pc',
            "dump binary memory inventory.bin 0x01f0 0x0200",
            "dump binary memory active.bin 0x02be 0x02bf",
            "dump binary memory pars.bin 0xffa0 0xffa8",
            "dump binary memory bank1.bin 0xc000 0xfe00",
        ]
        for name, item in {**manifest["audio"], "sound_panel": manifest["sound_panel"]}.items():
            commands.extend((
                f"set {{unsigned char}}0xffa5 = {item['page']}",
                f"dump binary memory {name}.bin 0xa000 {0xa000 + item['bytes']:#x}",
            ))
        two_player = build / "ladybug-two-player.bin"
        if two_player.is_file():
            commands.extend((
                "set {unsigned char}0xffa5 = 0x27",
                f"dump binary memory two_player.bin 0xa000 {0xa000 + two_player.stat().st_size:#x}",
            ))
        commands.extend((
            "set {unsigned char}0xffa5 = 0x34",
            f"tbreak *0x{attract:04x}", "continue",
            r'printf "F21-ATTRACT %04x mode=%02x owner=%02x\n", $pc, '
            "*(unsigned char *)0xa5, *(unsigned char *)0xd9", "quit",
        ))
        command_file = tmp / "commands.gdb"
        command_file.write_text("\n".join(commands) + "\n")
        start = time.monotonic()
        with (tmp / "xroar.log").open("w") as log:
            process = subprocess.Popen([
                xroar, "-machine", "coco3", "-ram", "512", "-ram-init", "random",
                "-ui", "null", "-ao", "null", "-no-ratelimit", "-cart", "rsdos",
                "-no-disk-write-back", "-load-fd0", disk,
                "-type", 'LOADM"LADYBUG":EXEC\r',
                "-gdb", "-gdb-ip", "127.0.0.1", "-gdb-port", str(port),
            ], cwd=tmp, stdout=log, stderr=log)
            try:
                result = subprocess.run(
                    [gdb, "-nx", "-q", "-batch", "-x", command_file], cwd=tmp,
                    capture_output=True, text=True, timeout=DEADLINE - (time.monotonic() - start),
                )
            except subprocess.TimeoutExpired as error:
                partial = error.stdout.decode(errors="replace") if error.stdout else ""
                raise ValueError(f"30-second boot phase timed out\n{partial}") from error
            finally:
                if process.poll() is None:
                    process.kill()
                process.wait()
        output = result.stdout + result.stderr
        require(result.returncode == 0, output + (tmp / "xroar.log").read_text())
        require(re.search(r"^F21-HANDOFF c002$", output, re.M), output)
        require(re.search(rf"^F21-ATTRACT {attract:04x} mode=02 owner=00$", output, re.M), output)
        inventory = (tmp / "inventory.bin").read_bytes()
        require(inventory == bytes((0x5A, INTERNAL_MASK, *range(0x18, 0x1F), *([0xFF] * 7))),
                f"unexpected RSDOS sound inventory {inventory.hex()}")
        require((tmp / "active.bin").read_bytes() == b"\x1a", "stock DAC page not selected")
        pars = (tmp / "pars.bin").read_bytes()
        require(bytes(value & 0x3F for value in pars) == bytes.fromhex("38 30 31 32 33 34 3e 3f"),
                f"executive PARs differ: {pars.hex()}")
        payload = (build / "disk/LBPAYLD.BIN").read_bytes()
        require((tmp / "bank1.bin").read_bytes() == payload[0x4000:0x7E00],
                "live resident/asset bytes differ from the disk payload")
        for name, item in {**manifest["audio"], "sound_panel": manifest["sound_panel"]}.items():
            require(digest((tmp / f"{name}.bin").read_bytes()) == item["sha256"],
                    f"physical page for {name} differs")
        if two_player.is_file():
            require((tmp / "two_player.bin").read_bytes() == two_player.read_bytes(),
                    "physical page $27 differs from the assembled controller")
            print(f"F24-01 disk page 27 PASS {two_player.stat().st_size} loaded bytes")
    elapsed = time.monotonic() - start
    require(elapsed <= DEADLINE, f"boot phase exceeded its deadline ({elapsed:.2f}s)")
    print(f"F21-02 PASS {elapsed:.2f}/{DEADLINE}s, C002 to Attract, "
          f"BOOT_FLAG=A5 DISK_BUILD_FLAG=5A mask={INTERNAL_MASK:02X}, pages 18-1F byte-exact")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-dir", type=Path, default=Path("build"))
    parser.add_argument("--phase", choices=("integrity", "boot", "all"), default="all")
    parser.add_argument("--xroar", default="/usr/local/bin/xroar")
    parser.add_argument("--gdb", default="/usr/local/bin/m6809-gdb")
    args = parser.parse_args()
    build = args.build_dir.resolve()
    manifest = json.loads((build / "disk/manifest.json").read_text())
    gates = (("F21-01", verify_integrity, ()), ("F21-02", verify_boot, (args.xroar, args.gdb)))
    for (name, verify, extra), phase in zip(gates, ("integrity", "boot")):
        if args.phase in (phase, "all"):
            try:
                verify(build, manifest, *extra)
            except (OSError, ValueError, subprocess.SubprocessError) as error:
                raise SystemExit(f"{name} FAIL {error}") from error


if __name__ == "__main__":
    main()
