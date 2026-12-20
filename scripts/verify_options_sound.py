"""F22-02: execute assembled Options switching in XRoar with a 60 s phase cap.

Boot the delivered disk naturally through an MPI containing RSDOS in slot 3.
After Attract, controlled fixtures call the delivered page-$24 routines.
External-card cases verify dispatch and MPI selection, not absent card audio.
"""

import argparse
import json
import re
import socket
import subprocess
import tempfile
import time
from pathlib import Path

from build_adaptive_runtime import symbols
from build_disk import digest
import build_screen as screen

ROOT = Path(__file__).resolve().parents[1]
LABELS = ('GMC', 'STOCK PB1', 'STOCK DAC', 'ORCH-90', 'OFF', 'AY PSG', 'TANDY SSC')
DEADLINE = 60


def require(value, message):
    if not value:
        raise ValueError(message)


def verify(build, xroar, gdb):
    manifest = json.loads((build / 'disk/manifest.json').read_text())
    require(digest((build / 'ladybug.dsk').read_bytes()) == manifest['disk_sha256'],
            'disk identity differs from its build manifest')
    helper = symbols(build / 'ladybug-highscore-helper.map')
    helper.update(symbols(build / 'ladybug-options-runtime.map'))
    audio = symbols(build / 'ladybug-audio-runtime.map')
    attract = symbols(build / 'ladybug-presentation-runtime.map')['attract_tick']
    gate_size = helper['menu_sound_gate_end'] - helper['menu_sound_gate']
    require(0 < gate_size < 128, 'stack helper exceeds its bounded allocation')
    require(audio['audio_hw_mute'] == 0xA2BA and audio['audio_init_entry'] == 0xA003,
            'fixed banked audio ABI moved')
    with socket.socket() as sock:
        sock.bind(('127.0.0.1', 0))
        port = sock.getsockname()[1]
    with tempfile.TemporaryDirectory(prefix='ladybug-options-sound-') as directory:
        tmp = Path(directory)
        commands = [
            'set pagination off', 'set confirm off',
            'set remote supported-packets-packet off', 'set tcp auto-retry on',
            'set tcp connect-timeout 4', f'target remote 127.0.0.1:{port}',
            f'tbreak *{attract:#x}', 'continue',
            r'printf "BOOT %u %u %u\n", *(unsigned char*)0x1f0, *(unsigned char*)0x2d9, *(unsigned char*)0x2be',
            'set $cc = $cc | 0x10',  # freeze foreground IRQ publication, retain FIRQ
            'set $dp = 0', 'set $hits = 0',
            'break *0xfe90', 'commands', 'silent', 'set $hits = $hits + 1', 'continue', 'end',
            'set {unsigned char}0xa5 = 1', 'set {unsigned char}0xa6 = 6',
            'set {unsigned char}0x91 = 0',
            'set {unsigned char}0xff7f = 0x33',
        ]
        # A 1000-iteration unbanked loop spans several 4 kHz timer periods.
        # Its return breakpoint is independent of the copied bank helper.
        (tmp / 'spin.bin').write_bytes(bytes.fromhex('8e03e8301f26fc39'))
        commands.append(f'restore {tmp / "spin.bin"} binary 0x1e00')
        cases = []

        def invoke(name, routine, setup=(), mode=None, selection=None, spin=False):
            commands.extend(setup)
            commands.extend((
                'set {unsigned char}0xffa5 = 0x24', 'set $s = 0x1ffc',
                'set {unsigned short}0x1ffc = 0x1e20',
                f'set $pc = {helper[routine]:#x}', 'tbreak *0x1e20', 'continue',
                f'printf "CASE {name} %u %u %u %u %u %u\\n", '
                '*(unsigned char*)0x2d9, *(unsigned char*)0x2be, '
                '*(unsigned char*)0xffa5 & 63, $cc, '
                '*(unsigned char*)0xff7f & 0x33, *(unsigned char*)0xe0',
            ))
            cases.append((name, mode, selection))
            if spin:
                commands.extend((
                    'set $hits = 0', 'set $cc = $cc & 0xbf',
                    'set $s = 0x1ffc', 'set {unsigned short}0x1ffc = 0x1e20',
                    'set $pc = 0x1e00', 'tbreak *0x1e20', 'continue',
                    f'printf "FIRQ {name} %u\\n", $hits',
                ))

        # Only the three internal backends are detected at this boot.
        # Exercise DAC -> OFF -> PB1, both directional wraps, and back again.
        for number, (direction, expected) in enumerate(((8, 4), (8, 1), (8, 2),
                                                        (4, 1), (4, 4), (4, 2))):
            invoke(f'internal-{number}', 'menu_sound_cycle', (
                'set {unsigned char}0xe0 = 5', f'set {{unsigned char}}0xd0 = {direction}',
            ), mode=expected, spin=True)
        # Legal synthetic inventory for all seven IDs and external MPI slots
        # (never route GMC $FF41 writes to slot 3, where rsdos FDC HALT latch lives).
        slots = (0, 255, 255, 2, 255, 1, 2)
        setup = ['set {unsigned char}0x1f1 = 0x7f']
        setup += [f'set {{unsigned char}}{0x1f9 + i:#x} = {slot}' for i, slot in enumerate(slots)]
        for mode in range(7):
            invoke(f'backend-{mode}', 'menu_sound_switch', (*setup, f'set $b = {mode}'),
                   mode=mode, spin=True)
            setup = []
            for selected in (False, True):
                name = f'pixels-{mode}-{int(selected)}'
                invoke(name, 'menu_paint_sound', (
                    f'set {{unsigned char}}0xe0 = {5 if selected else 0}',
                ), mode=mode)
                commands.append(f'dump binary memory {tmp / (name + ".bin")} 0x7a00 0x7f00')
        invoke('all-right-wrap', 'menu_sound_cycle', (
            'set {unsigned char}0xd0 = 8', 'set {unsigned char}0xe0 = 5',
        ), mode=0)
        invoke('all-left-wrap', 'menu_sound_cycle', ('set {unsigned char}0xd0 = 4',), mode=6)
        # Negative controls must leave the previous valid backend unchanged.
        for name, mode, mask, flag in (('invalid', 7, 127, 90), ('unmasked', 2, 64, 90),
                                       ('cart-reject', 2, 127, 0)):
            invoke(name, 'menu_sound_switch', (
                f'set $b = {mode}', f'set {{unsigned char}}0x1f1 = {mask}',
                f'set {{unsigned char}}0x1f0 = {flag}',
            ), mode=6)
        # Cartridge rendering must leave the entire unused row untouched,
        # including when stale MENU_SOUND_MODE is deliberately invalid.
        (tmp / 'blank-row.bin').write_bytes(bytes([0x55]) * 1280)
        invoke('cart-paint', 'menu_paint_options', (
            'set {unsigned char}0x2d9 = 255', 'set {unsigned char}0xe0 = 5',
            f'restore {tmp / "blank-row.bin"} binary 0x7a00',
        ))
        commands.append(f'dump binary memory {tmp / "cart-row.bin"} 0x7a00 0x7f00')
        for flag, last in ((0, 5), (90, 6)):
            for direction, before, expected in (('down', last, 0), ('up', 0, last)):
                invoke(f'nav-{flag}-{direction}', 'menu_' + direction, (
                    f'set {{unsigned char}}0x1f0 = {flag}',
                    f'set {{unsigned char}}0xe0 = {before}',
                ), selection=expected)
        commands.append('quit')
        (tmp / 'commands.gdb').write_text('\n'.join(commands) + '\n')
        start = time.monotonic()
        with (tmp / 'xroar.log').open('w') as log:
            process = subprocess.Popen([
                xroar, '-machine', 'coco3', '-ram', '512', '-ram-init', 'random',
                '-ui', 'null', '-ao', 'null', '-no-ratelimit',
                '-cart', 'mpi', '-mpi-load-cart', '3=rsdos', '-mpi-slot', '3',
                '-no-disk-write-back', '-load-fd0', str(build / 'ladybug.dsk'),
                '-type', 'LOADM"LADYBUG":EXEC\r',
                '-gdb', '-gdb-ip', '127.0.0.1', '-gdb-port', str(port),
            ], cwd=tmp, stdout=log, stderr=log)
            try:
                result = subprocess.run([gdb, '-nx', '-q', '-batch', '-x', tmp / 'commands.gdb'],
                                        cwd=tmp, capture_output=True, text=True,
                                        timeout=DEADLINE - (time.monotonic() - start))
            finally:
                if process.poll() is None:
                    process.kill()
                process.wait()
        output = result.stdout + result.stderr
        # Retain observer failure details in the caller's output, including
        # which breakpoint or case was the last proven marker.
        require(result.returncode == 0, output + (tmp / 'xroar.log').read_text())
        require(re.search(r'^BOOT 90 2 26$', output, re.M), 'natural disk inventory/selection missing\n' + output)
        rows = {m[1]: tuple(map(int, m.groups()[1:])) for m in re.finditer(
            r'^CASE (\S+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)$', output, re.M)}
        firqs = dict((m[1], int(m[2])) for m in re.finditer(r'^FIRQ (\S+) (\d+)$', output, re.M))
        mpi = 0x33
        for name, expected_mode, selection in cases:
            require(name in rows, f'missing assembled case {name}\n{output}')
            mode, page, par, cc, actual_mpi, actual_selection = rows[name]
            require(par == 0x24, f'{name}: PAR5 did not return to page 24')
            if expected_mode is not None:
                require((mode, page) == (expected_mode, 0x18 + expected_mode),
                        f'{name}: wrong filtered mode/page {mode}/{page}')
            if name.startswith('backend-') or name in ('all-right-wrap', 'all-left-wrap'):
                slot = slots[expected_mode]
                if slot < 4:
                    mpi = 0x30 | slot
            require(actual_mpi == mpi, f'{name}: MPI SCS/CTS changed incorrectly {actual_mpi:02x}/{mpi:02x}')
            if name in firqs:
                sampled = expected_mode in (1, 2, 3)
                require(bool(cc & 0x40) != sampled, f'{name}: wrong driver FIRQ mask')
                require((firqs[name] > 0) == sampled,
                        f'{name}: unexpected timer interrupts {firqs[name]}')
            if selection is not None:
                require(actual_selection == selection, f'{name}: navigation did not wrap')
        chars = screen.load_chars(ROOT / 'assets/arcade/chars.json')
        masks = {char: bytes(sum(bool(v) << (7 - x) for x, v in enumerate(row))
                             for row in screen.rotate_ccw(chars[code]))
                 for code, char in enumerate('0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ')}
        masks.update({' ': bytes(8), '-': bytes((0, 0, 0, 0x7E, 0, 0, 0, 0))})
        for char, code in (('(', 43), (')', 44)):
            masks[char] = bytes(sum(bool(v) << (7 - x) for x, v in enumerate(row))
                               for row in screen.rotate_ccw(chars[code]))
        for mode, label in enumerate(LABELS):
            for selected in (False, True):
                data = (tmp / f'pixels-{mode}-{int(selected)}.bin').read_bytes()
                colour = 10 if selected else 7
                value = ('(' + label + ')' if selected else label + ' ').rjust(11)
                for column, char in [(9 + i, c) for i, c in enumerate('SOUND')] + [(21 + i, c) for i, c in enumerate(value)]:
                    expected = bytes(((colour if mask & (128 >> (x * 2)) else 0) << 4)
                                     | (colour if mask & (64 >> (x * 2)) else 0)
                                     for mask in masks[char] for x in range(4))
                    actual = b''.join(data[y * 160 + column * 4:y * 160 + column * 4 + 4] for y in range(8))
                    require(actual == expected, f'pixel mismatch mode={mode} selected={selected} column={column}')
        require((tmp / 'cart-row.bin').read_bytes() == bytes([0x55]) * 1280,
                'cartridge Options painted the omitted SOUND row')
        elapsed = time.monotonic() - start
        require(elapsed <= DEADLINE, 'whole runtime phase exceeded its deadline')
        print(f'F22-02 PASS {len(cases)} assembled cases, 14 label/value pixel comparisons, '
              f'13 real FIRQ windows, MPI SCS/CTS, cart omission, invalid/unmasked controls; '
              f'stack template {gate_size} bytes; {elapsed:.2f}/{DEADLINE}s; '
              f'ROM sha256={digest((build / "ladybug.rom").read_bytes())}; '
              f'DSK sha256={manifest["disk_sha256"]}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build-dir', type=Path, default=Path('build'))
    parser.add_argument('--xroar', default='/usr/local/bin/xroar')
    parser.add_argument('--gdb', default='/usr/local/bin/m6809-gdb')
    args = parser.parse_args()
    try:
        verify(args.build_dir.resolve(), args.xroar, args.gdb)
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        raise SystemExit(f'F22-02 FAIL {error}') from error


if __name__ == '__main__':
    main()
