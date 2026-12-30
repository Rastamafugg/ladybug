"""F23-02: execute assembled Options switching in XRoar with a 60 s phase cap.

Boot the delivered disk naturally through an MPI containing RSDOS in slot 3.
After Attract, controlled fixtures call the delivered page-$24 routines.
External-card cases verify dispatch, MPI selection and SSC transport writes.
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


def ssc_probe(build, commands, write):
    """Trace the delivered SSC driver with a controlled command-ready input."""
    ssc = symbols(build / 'disk/audio-ssc.map')
    binary = (build / 'disk/audio-ssc.bin').read_bytes()
    start, end = (ssc[name] - 0xa000 for name in ('audio_driver_init', 'audio_ssc_mode'))
    ports = {b'\xb7\xff\x90': 'map %u', b'\xb7\xff\x7d': 'reset %u',
             b'\x7f\xff\x7d': 'reset 0', b'\xb7\xff\x7e': 'byte %u'}
    ready = 0x1e30
    poll = ssc['audio_ssc_wait']
    require(binary[poll - 0xa000:poll - 0xa000 + 3] == b'\x7d\xff\x7e',
            'SSC ready poll does not read the command port')
    commands.extend((write(0xffa5, 0x1e), write(poll + 1, ready >> 8),
                     write(poll + 2, ready & 255)))
    # Change only the ready poll operand. Observe the real reset, command and
    # INIT0 stores before executing them with the synthetic empty MPI slot.
    for offset in range(start, end):
        event = ports.get(binary[offset:offset + 3])
        if event is None:
            continue
        operand = ', $a & 255' if '%u' in event else ''
        commands.extend((f'break *{0xa000 + offset:#x}', 'commands', 'silent',
                         f'printf "SSC {event}\\n"{operand}'))
        if event == 'byte %u':
            commands.extend(('set $ssc_count = $ssc_count + 1',
                             'if $ssc_count == $ssc_fail',
                             write(ready, 0), 'end'))
        commands.extend(('continue', 'end'))

    expected = {}
    opened, closed = 'map 108', 'map 104'
    reset = ['reset 1', 'reset 0']
    values = (0x21, 2, 0x43, 4, 0x65, 6, 11, 0x38, 14, 13, 12)
    replay = ['byte 175'] + [
        f'byte {byte}' for pair in enumerate(values) for byte in pair
    ]
    mode = ssc['audio_ssc_mode']

    def call(name, events, state, carry=0, routine='audio_hw_publish', setup=(),
             status=0x80, fail_after=0):
        commands.extend((f'printf "SSC START {name}\\n"', *setup, write(ready, status),
                         'set $ssc_count = 0', f'set $ssc_fail = {fail_after}',
                         'set $s = 0x1ffc', 'set {unsigned short}0x1ffc = 0x1e20',
                         f'set $pc = {ssc[routine]:#x}', 'tbreak *0x1e20', 'continue',
                         f'printf "SSC END %u %u\\n", *(unsigned char*){mode:#x}, $cc & 1'))
        expected[name] = (events, state, carry)

    call('init', [opened, *reset, closed], 252, routine='audio_driver_init')
    for remaining in range(3, -1, -1):
        call(f'init-settle-{remaining}', [], (-remaining) & 255)
    setup = []
    for label, data in (('audio_mix_periods', values[:6]),
                        ('audio_mix_noise', (values[6], 15)),
                        ('audio_mix_atten', (1, 2, 3)),
                        ('audio_mix_shadow', values)):
        setup.extend(write(ssc[label] + i, value) for i, value in enumerate(data))
    call('init-replay', [opened, *replay, closed], 2, setup=setup)
    call('shadow-hit', [opened, closed], 2)
    call('data-timeout', [opened, 'byte 0', *reset, closed], 251, carry=1,
         setup=[write(ssc['audio_mix_periods'], 0x33)], fail_after=1)
    for remaining in range(4, -1, -1):
        call(f'data-settle-{remaining}', [], (-remaining) & 255)
    call('command-timeout', [opened, *reset, closed], 251, carry=1, status=0)
    for remaining in range(4, -1, -1):
        call(f'command-settle-{remaining}', [], (-remaining) & 255)
    call('recovery-replay', [opened, *replay, closed], 2, setup=setup)
    return expected


def verify_ssc_trace(output, expected):
    trace = '\n'.join(line for line in output.splitlines() if line.startswith('SSC '))
    observed = {}
    for name, events, state, carry in re.findall(
        r'^SSC START (\S+)\n((?:SSC (?:map|reset|byte) \d+\n)*)SSC END (\d+) (\d+)$',
        trace, re.M,
    ):
        observed[name] = ([event[4:] for event in events.splitlines()], int(state), int(carry))
    for name, result in expected.items():
        require(observed.get(name) == result,
                f'SSC {name}: expected {result}, observed {observed.get(name)}')


def verify(build, xroar, gdb):
    start = time.monotonic()
    manifest = json.loads((build / 'disk/manifest.json').read_text())
    require(digest((build / 'ladybug.dsk').read_bytes()) == manifest['disk_sha256'],
            'disk identity differs from its build manifest')
    helper = symbols(build / 'ladybug-highscore-helper.map')
    helper.update(symbols(build / 'ladybug-options-runtime.map'))
    audio = symbols(build / 'ladybug-audio-runtime.map')
    dac = symbols(build / 'disk/audio-stock-dac.map')
    ay = symbols(build / 'disk/audio-ay.map')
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
            'set {unsigned char}0x91 = 0', 'set {unsigned char}0xdf = 0',
            'set {unsigned char}0xffa4 = 0x33',
            r'printf "DEFAULT %u %u %u\n", *(unsigned char*)0x2da, *(unsigned char*)0x2db, *(unsigned char*)0x1ef',
            'set {unsigned char}0xff7f = 0x33',
        ]
        # A 1000-iteration unbanked loop spans several 4 kHz timer periods.
        # Its return breakpoint is independent of the copied bank helper.
        (tmp / 'spin.bin').write_bytes(bytes.fromhex('8e03e8301f26fc39'))
        commands.append(f'restore {tmp / "spin.bin"} binary 0x1e00')
        cases = []

        def invoke(name, routine, setup=(), mode=None, selection=None, spin=False):
            commands.append('set {unsigned char}0xffa5 = 0x24')
            commands.extend(setup)
            commands.extend((
                'set $s = 0x1ffc', 'set {unsigned short}0x1ffc = 0x1e20',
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

        def write(address, value):
            return f'set {{unsigned char}}{address:#x} = {value}'

        def menu(name, event, row=None, **expected):
            setup = [write(0xd0, event)]
            if row is not None:
                setup.append(write(0xe0, row))
            invoke(name, 'menu_tick', setup, **expected)

        invoke('options-paint', 'menu_paint_options', mode=2, selection=0)
        commands.append(f'dump binary memory {tmp / "options-keys.bin"} 0x7000 0x7500')
        menu('open', 16, 6, mode=2, selection=8)
        invoke('open-paint', 'menu_paint_options', mode=2, selection=8)
        commands.append(f'dump binary memory {tmp / "sound-keys.bin"} 0x7000 0x7500')
        menu('nav-open-up', 1, mode=2, selection=12)
        menu('nav-open-down', 2, mode=2, selection=8)
        menu('nav-open-wave', 2, mode=2, selection=9)
        menu('nav-open-octave', 2, mode=2, selection=10)
        menu('nav-open-mix', 2, mode=2, selection=11)
        menu('nav-open-back', 2, mode=2, selection=12)
        menu('back', 16, mode=2, selection=0)
        commands.append(r'printf "BACK %u %u\n", *(unsigned char*)0xa5, *(unsigned char*)0xa6')
        invoke('back-paint', 'menu_paint_options', mode=2, selection=0)
        commands.append(f'dump binary memory {tmp / "back-paint.bin"} 0x7a00 0x7f00')
        commands.append(f'dump binary memory {tmp / "back-keys.bin"} 0x7000 0x7500')
        menu('reopen', 16, 6, mode=2, selection=8)

        # Only the three internal backends are detected at this boot.
        # Exercise DAC -> OFF -> PB1, both directional wraps, and back again.
        for number, (direction, expected) in enumerate(((8, 4), (8, 1), (8, 2),
                                                        (4, 1), (4, 4), (4, 2))):
            invoke(f'internal-{number}', 'menu_sound_cycle', (
                write(0xe0, 8), write(0xd0, direction),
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
            name = f'panel-{mode}'
            invoke(name, 'menu_paint_options',
                   (write(0xe0, 8), 'set $back_par = *(unsigned char*)0xffa4 & 63'),
                   mode=mode, selection=8)
            commands.append(f'dump binary memory {tmp / (name + ".bin")} 0x3e00 0x6b00')
            commands.append(r'printf "PANEL_PAR %u %u\n", $back_par, *(unsigned char*)0xffa4 & 63')
        invoke('all-right-wrap', 'menu_sound_cycle', (write(0xd0, 8), write(0xe0, 8)), mode=0)
        invoke('all-left-wrap', 'menu_sound_cycle', (write(0xd0, 4),), mode=6)
        menu('nav-ssc-mix', 2, 8, mode=6, selection=11)
        invoke('restore-dac', 'menu_sound_switch', ('set $b = 2',), mode=2)
        commands.append(f'dump binary memory {tmp / "triangle.bin"} 0xfe90 0xfec0')
        menu('square', 8, 9, mode=2)
        commands.append(f'dump binary memory {tmp / "square.bin"} 0xfe90 0xfec0')
        menu('triangle', 4, 9, mode=2)
        commands.append(f'dump binary memory {tmp / "triangle-restored.bin"} 0xfe90 0xfec0')

        def audio_call(name, page, syms, routine, setup, start_address, length):
            commands.extend([write(0xffa5, page), *setup, 'set $s = 0x1ffc',
                             'set {unsigned short}0x1ffc = 0x1e20',
                             f'set $pc = {syms[routine]:#x}', 'tbreak *0x1e20', 'continue',
                             f'dump binary memory {tmp / (name + ".bin")} '
                             f'{start_address:#x} {start_address + length:#x}',
                             write(0xffa5, 0x24)])

        def publish(name, increment):
            period = dac['audio_mix_periods']
            audio_call(name, 0x1a, dac, 'audio_hw_publish',
                       [write(period, increment & 255), write(period + 1, increment >> 8),
                        write(dac['audio_mix_atten'], 3)], 0xfec2, 2)

        publish('normal', 0x405)
        menu('low-octave', 8, 10, mode=2)
        publish('low', 0x405)
        publish('low-minimum', 1)
        publish('low-silent', 0)
        menu('normal-octave', 4, 10, mode=2)
        publish('normal-restored', 0x405)

        def mix(name, page, syms, priorities, exclusive=False):
            setup = []
            for slot, priority in enumerate(priorities):
                base = syms[f'audio_slot{slot}']
                # One audible tone per slot with unique little-endian periods.
                data = {0: slot + 1, 1: priority, 2: int(exclusive and slot == 3),
                        6: slot + 1, 7: 0x10, 12: 3, 13: 15, 14: 15, 16: 15}
                setup.extend(write(base + offset, value) for offset, value in data.items())
            audio_call(name, page, syms, 'audio_mix', setup, syms['audio_mix_periods'], 6)

        mix('dac-balanced', 0x1a, dac, (8, 7, 5, 4))
        menu('dac-music', 8, 11, mode=2)
        mix('dac-music-priority', 0x1a, dac, (6, 8, 7, 5))
        mix('dac-exclusive', 0x1a, dac, (6, 8, 7, 5), exclusive=True)
        menu('dac-sfx', 8, 11, mode=2)
        mix('dac-sfx-priority', 0x1a, dac, (8, 7, 5, 4))
        menu('dac-balanced-wrap', 8, 11, mode=2)
        invoke('switch-ay-mix', 'menu_sound_switch', ('set $b = 5',), mode=5)
        mix('ay-balanced', 0x1d, ay, (6, 8, 7, 5))
        menu('ay-music', 8, 11, mode=5)
        mix('ay-music-priority', 0x1d, ay, (6, 8, 7, 5))
        menu('ay-sfx', 8, 11, mode=5)
        mix('ay-sfx-priority', 0x1d, ay, (6, 8, 7, 5))
        invoke('restore-ssc', 'menu_sound_switch', ('set $b = 6',), mode=6)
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
        for flag, last in ((0, 6), (90, 7)):
            for direction, before, expected in (('down', last, 0), ('up', 0, last)):
                invoke(f'nav-{flag}-{direction}', 'menu_' + direction, (
                    f'set {{unsigned char}}0x1f0 = {flag}',
                    f'set {{unsigned char}}0xe0 = {before}',
                ), selection=expected)
        ssc_expected = ssc_probe(build, commands, write)
        commands.append('quit')
        (tmp / 'commands.gdb').write_text('\n'.join(commands) + '\n')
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
            except subprocess.TimeoutExpired as error:
                partial = error.stdout.decode(errors='replace') if error.stdout else ''
                raise ValueError(f'whole phase timed out after {DEADLINE}s\n{partial}') from error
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
            if name.startswith('backend-') or name in (
                    'all-right-wrap', 'all-left-wrap', 'switch-ay-mix', 'restore-ssc'):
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
        def pixels(data, cell, char, colour):
            expected = bytes(((colour if mask & (128 >> (x * 2)) else 0) << 4)
                             | (colour if mask & (64 >> (x * 2)) else 0)
                             for mask in masks[char] for x in range(4))
            actual = b''.join(data[cell + y * 160:cell + y * 160 + 4] for y in range(8))
            return actual == expected

        require(re.search(r'^DEFAULT 0 0 0$', output, re.M), 'boot preferences were not zero')
        require(re.search(r'^BACK 1 6$', output, re.M), 'BACK did not restart the Options redraw')
        for name, label in (('options-keys', 'KEYBINDINGS'), ('sound-keys', ' ' * 11),
                            ('back-keys', 'KEYBINDINGS')):
            data = (tmp / (name + '.bin')).read_bytes()
            require(all(pixels(data, (9 + j) * 4, char, 7) for j, char in enumerate(label)),
                    f'{name}: expected {label!r} at the Options KEYBINDINGS position')
        panel_pars = re.findall(r'^PANEL_PAR (\d+) (\d+)$', output, re.M)
        require(len(panel_pars) == len(LABELS) and all(before == after for before, after in panel_pars),
                f'panel did not restore the BACK aperture: {panel_pars}')
        for mode, label in enumerate(LABELS):
            data = (tmp / f'panel-{mode}.bin').read_bytes()
            visible = [('SOUND SOURCE', label)]
            if mode in (2, 3):
                visible.append(('WAVEFORM', 'TRIANGLE'))
            if mode in (1, 2, 3):
                visible.append(('OCTAVE', 'NORMAL'))
            if mode != 4:
                visible.append(('CHANNEL MIX', 'BALANCED'))
            visible.append(('BACK', ''))
            visible.extend([('', '')] * (5 - len(visible)))
            for row, (title, value) in enumerate(visible):
                colour = 10 if row == 0 else 7
                for j, char in enumerate(title.ljust(13) + value.ljust(10)):
                    require(pixels(data, row * 2560 + (9 + j) * 4, char, colour),
                            f'provider {label}, row {row}, column {9 + j}: {title!r} {value!r}')
        back = (tmp / 'back-paint.bin').read_bytes()
        require(all(pixels(back, (9 + j) * 4, char, 7) for j, char in enumerate('SOUND')),
                'return to Options omitted SOUND')
        dac_bytes = (build / 'disk/audio-stock-dac.bin').read_bytes()
        for case, first, last in (('triangle', 'audio_firq_bytes', 'audio_firq_end'),
                                  ('square', 'audio_firq_square', 'audio_firq_square_end'),
                                  ('triangle-restored', 'audio_firq_bytes', 'audio_firq_end')):
            length = dac[last] - dac[first]
            require(0 < length <= 0x30, f'{case}: FIRQ stub overlaps sampled state')
            expected = dac_bytes[dac[first] - 0xa000:dac[last] - 0xa000]
            require((tmp / f'{case}.bin').read_bytes()[:length] == expected,
                    f'{case}: copied FIRQ handler does not match the selected template')
        require(dac['audio_firq_end'] - dac['audio_firq_bytes'] == 38
                and dac['audio_firq_square_end'] - dac['audio_firq_square'] == 37,
                'sampled handler size changed')
        for case, value in (('normal', 0x405), ('low', 0x202), ('low-minimum', 1),
                            ('low-silent', 0), ('normal-restored', 0x405)):
            require((tmp / f'{case}.bin').read_bytes() == value.to_bytes(2, 'big'),
                    f'{case}: sampled increment mismatch')
        for case, voices in (('dac-balanced', (1,)), ('dac-music-priority', (1,)),
                             ('dac-exclusive', (4,)), ('dac-sfx-priority', (2,)),
                             ('ay-balanced', (2, 3, 1)), ('ay-music-priority', (1, 2, 3)),
                             ('ay-sfx-priority', (2, 3, 4))):
            expected = b''.join(bytes((slot, 0x10)) for slot in voices)
            require((tmp / f'{case}.bin').read_bytes().startswith(expected),
                    f'{case}: voice periods do not match the expected arbitration order')
        require((tmp / 'cart-row.bin').read_bytes() == bytes([0x55]) * 1280,
                'cartridge Options painted the omitted SOUND row')
        verify_ssc_trace(output, ssc_expected)
        elapsed = time.monotonic() - start
        require(elapsed <= DEADLINE, 'whole runtime phase exceeded its deadline')
        print(f'F23-02 PASS {len(cases)} assembled cases, 7 provider pixel layouts, '
              f'live FIRQ templates and pitch, voice arbitration, MPI, cart omission and rejection controls; '
              f'{len(ssc_expected)} SSC transport cases; '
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
        raise SystemExit(f'F23-02 FAIL {error}') from error


if __name__ == '__main__':
    main()
