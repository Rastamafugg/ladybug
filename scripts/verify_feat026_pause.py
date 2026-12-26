#!/usr/bin/env python3
"""Bounded FEAT-026 boot, surface-C and selected-backend transactions."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import time

from build_pause import compile_pause, pause_text_masks
from build_loading import compile_loading, loading_spans
from gmc_lzss import decompress
from verify_feat025_skulls import SkullProbe, symbol_map
from verify_two_player import PAR4, PAR5, RET
from build_audio import BACKENDS

ROOT = Path(__file__).resolve().parents[1]


def same(actual, expected, label):
    if actual != expected:
        detail = [(i,a,b) for i,(a,b) in enumerate(zip(actual,expected)) if a != b][:16] if isinstance(actual,bytes) and isinstance(expected,bytes) else (actual,expected)
        raise ValueError(f'{label}: {detail}')


def rejected(function):
    try:
        function()
    except (ValueError, AssertionError):
        return
    raise ValueError('negative control was accepted')


def medium_args(build, disk):
    return ('-cart','mpi','-mpi-load-cart','3=rsdos','-mpi-slot','3',
            '-no-disk-write-back','-load-fd0',str(build/'ladybug.dsk'),
            '-type','LOADM"LADYBUG":EXEC\r') if disk else (
                '-cart-type','gmc','-cart-rom',str(build/'ladybug.rom'),'-cart-autorun')


def live_loading(build, disk, xroar, deadline, folder):
    from verify_gmc_boot import raster_loading_frame, find_ram
    m = symbol_map(build/'disk','ram-boot') if disk else symbol_map(build,'gmc-boot')
    snapshot = folder/'loading.sna'
    result = subprocess.run([xroar,'-machine','coco3','-ram','512','-ui','null','-ao','null',
                             '-no-ratelimit',*medium_args(build,disk),'-trap',
                             f'pc=0x{m["boot_loading_unblank"]:04x}','-trap-range','1',
                             '-trap-snap',str(snapshot),'-trap-timeout','0'],
                            capture_output=True,text=True,timeout=max(1,deadline-time.monotonic()))
    (folder/'loading.log').write_text(result.stdout+result.stderr)
    if result.returncode or not snapshot.is_file():
        raise ValueError('first Loading snapshot missing: '+result.stdout+result.stderr)
    ram = find_ram(snapshot.read_bytes())
    same(ram[0x30*8192:0x30*8192+30720],
         raster_loading_frame(ROOT/'tiled/coco-loading-screen.tmx'),'first Loading pixels')
    print('F26-01 live first Loading pixels PASS', 'DECB' if disk else 'GMC')


def boot(build):
    layout = json.loads((build / 'ladybug-sparse-layout.json').read_text())
    image = (build / 'ladybug.rom').read_bytes()
    asset = next(a for a in layout['gmc']['rom_assets'] if a['name'] == 'loading_spans')
    packed = image[asset['source_offset']:asset['source_end'] - 0xC000]
    expected, _ = compile_loading(ROOT / 'tiled/coco-loading-screen.tmx', ROOT / 'assets/arcade/chars.json')
    same(decompress(packed, len(expected)), expected, 'Loading LZSS differs')
    damaged = bytearray(packed)
    damaged[len(damaged) // 2] ^= 0x55
    rejected(lambda: same(decompress(bytes(damaged), len(expected)), expected, 'damaged transport'))
    list(loading_spans(expected))
    import re
    main = {k: int(v, 16) for k, v in re.findall(r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$',
                                                               (build / 'ladybug.map').read_text(), re.M)}
    boot_map = symbol_map(build, 'gmc-boot')
    capacities = {'resident': main['resident_end'] - 0xC000,
                  'assets': main['asset_end'] - main['asset_start'],
                  'page27': (build / 'ladybug-two-player.bin').stat().st_size,
                  'boot_end': boot_map['boot_image_end'],
                  'gmc_spare': layout['gmc']['spare_bytes']}
    for key, limit in [('resident',8192), ('assets',7680), ('page27',6144), ('boot_end',0xC800)]:
        if capacities[key] > limit:
            raise ValueError(f'{key} exceeds {limit}')
    if capacities['boot_end'] >= 0xC800 or capacities['gmc_spare'] < 512:
        raise ValueError('bootstrap/source spare guard failed')
    disk = build / 'disk/manifest.json'
    if disk.is_file():
        manifest = json.loads(disk.read_text())
        same(manifest['cartridge_sha256'],hashlib.sha256(image).hexdigest(),'disk uses current cartridge')
        same(manifest['disk_sha256'],hashlib.sha256((build/'ladybug.dsk').read_bytes()).hexdigest(),'disk identity')
        capacities['disk_granules'] = manifest['granules']
        if capacities['disk_granules'] > 68:
            raise ValueError('DECB granule guard failed')
    print('F26-01 host transport/capacity PASS', json.dumps(capacities, sort_keys=True))


class PauseProbe(SkullProbe):
    def __init__(self, build):
        super().__init__(build)
        self.tp = self.maps['two-player']
        self.compares = []

    def pause_call(self, name, **kwargs):
        self.write(PAR4, 0x27)
        self.call(name, 'two-player', **kwargs)

    def image(self, name, owner):
        self.write(0xFFA1, *range(0x30 - owner * 4, 0x34 - owner * 4))
        self.dump(name, 0x2000, 30720)

    def compatibility(self, name):
        for index, page in enumerate(range(0x28, 0x2C)):
            self.write(PAR5, page)
            self.dump(f'{name}-{index}', 0xA000, 6144 if index == 3 else 8192)

    def frozen(self, tag):
        self.dump(tag + '-dp', 0, 0xF0)
        self.write(PAR5, 0x34)
        self.dump(tag + '-state', 0xA000, 8192)
        self.write(PAR4, 0x27)
        self.dump(tag + '-snapshots', 0x9800, 0x598)

    def start_pause(self, baseline=None):
        self.write(PAR4, 0x27)
        self.write(0x029A, 0x20)
        self.write(0x02F2, 0)
        self.run_to(self.tp['pause_check'], stop=self.tp['pause_freeze'])
        self.commands.append('set $cc = 0x50')
        if baseline:
            self.frozen(baseline + '-before')
            self.dump(baseline + '-maps-before', 0xFFA1, 5)
        self.commands.extend([f'tbreak *{self.tp["pause_loop"]:#x}', 'continue'])

    def finish_pause(self, quit=False):
        # Continue the existing transaction with its actual stacked return.
        target = self.tp['pause_activate' if quit else 'pause_resume']
        self.commands.extend([f'set $pc = {target:#x}', f'tbreak *{RET:#x}', 'continue'])


def build_pause_probe(p):
    p.fixture()
    # Legal centre inside the menu footprint, west of the nest. Drop a skull
    # naturally, then retain a player/enemy overlap without another simulation.
    p.position((10,12))
    p.action(True)
    p.call('player_tick')
    p.expect_slot('pause-overlapping-skull',0,(10,12))
    enemy=p.m['ENEMY_TABLE']
    from verify_feat025_skulls import fb_address
    address=fb_address((10,10))
    p.write(enemy,0x11,address >> 8,address & 255,0,10,10,1,1)
    p.put('ENEMY_ACTIVE',1)
    for owner in (0,1):
        p.render_stage(owner)
        p.call('draw_player')
        p.call('actor_closure_draw','enemy-runtime')
    p.call('adaptive_install_active')
    p.call('AD_RESET_EXEC')
    # Distinct legitimate retained images make swapped-owner controls fail.
    for owner in (0, 1):
        p.owner(owner)
        p.write(0x5244, 0x12 + owner)
    for front in (0, 1):
        tag = f'front{front}'
        p.owner(front ^ 1)
        p.put('PRES_MODE', 0)
        p.put('INITIAL_ENTRY_STATE', 0)
        p.put('DEATH_STATE', 0)
        p.put('STAGE_PENDING', 0)
        p.put('PRES_INTERMISSION', 0)
        p.write(0x02FA, 0)
        for owner in (0, 1):
            p.image(f'{tag}-before-{owner}', owner)
        p.owner(front ^ 1)
        p.frozen(tag + '-before')
        p.dump(tag + '-maps-before', 0xFFA1, 5)
        p.put('SKULL_DROP_PENDING',1)
        p.write(0x0296,0x10)
        p.start_pause(tag)
        p.expect_symbol(tag+'-simultaneous-action-rejected','SKULL_DROP_PENDING',0)
        p.expect(tag + '-published', 0x02F3, 0)
        p.expect(tag + '-owners', p.m['FB_FRONT_ID'], front, front ^ 1, 0)
        p.compatibility(tag + '-menu')
        # Exercise a complete hardware VBLANK interval inside the frozen loop.
        p.commands += [f'tbreak *{p.tp["pause_loop"]:#x}', 'continue']
        p.dump(tag + '-paused-dp', 0, 0xF0)
        # Supply controlled physical scan results at the instruction following
        # SYNC/LBSR pause_scan; execute the real edge/wrap/activation branches.
        def keys(value, stop=None):
            p.write(0x029A,value)
            p.commands.extend([f'set $pc = {p.tp["pause_loop"]+4:#x}',
                               f'tbreak *{(stop or p.tp["pause_loop"]):#x}','continue'])
        keys(0)
        keys(2)
        p.expect(tag+'-down-selects-quit',p.tp['pause_selection'],1)
        keys(2)
        p.expect(tag+'-held-down-no-repeat',p.tp['pause_selection'],1)
        p.compatibility(tag + '-selected')
        keys(1)
        p.expect(tag+'-up-selects-resume',p.tp['pause_selection'],0)
        keys(0)
        keys(1)
        p.expect(tag+'-up-wraps',p.tp['pause_selection'],1)
        keys(2)
        p.expect(tag+'-down-wraps',p.tp['pause_selection'],0)
        keys(16 if front == 0 else 32, RET)
        p.dump(tag + '-maps-after', 0xFFA1, 5)
        p.expect(tag + '-retired', 0x02F1, 0, 0, 0)
        p.frozen(tag + '-after')
        for owner in (0, 1):
            p.image(f'{tag}-after-{owner}', owner)
    # Excluded phases consume BREAK history, so a hold cannot become an edge.
    for field in ('PRES_MODE', 'INITIAL_ENTRY_STATE', 'DEATH_STATE', 'STAGE_PENDING', 'PRES_INTERMISSION'):
        p.put(field, 1)
        p.write(0x029A, 0x20)
        p.write(0x02F2, 0)
        p.pause_call('pause_check')
        p.expect('excluded-' + field, 0x02F1, 0, 0x20, 0)
        p.put(field, 0)
        p.pause_call('pause_check')
        p.expect('held-' + field, 0x02F1, 0, 0x20, 0)
    # Private scan never routes through the global skull admission routine.
    p.put('SKULL_DROP_PENDING', 0)
    p.pause_call('pause_scan')
    p.expect_symbol('private-no-action', 'SKULL_DROP_PENDING', 0)
    p.pause_call('pause_prime')
    p.expect('primed-released', 0x0296, 0, 0)


def verify_pause(folder):
    masks, cells = compile_pause(ROOT / 'tiled/coco-screen.tmx', ROOT / 'assets/arcade/chars.json')
    text_masks = pause_text_masks(ROOT / 'tiled/coco-screen.tmx', ROOT / 'assets/arcade/chars.json')
    for front in (0, 1):
        tag = f'front{front}'
        for part in ('dp', 'state', 'snapshots'):
            same((folder / f'{tag}-before-{part}').read_bytes(),
                 (folder / f'{tag}-after-{part}').read_bytes(), tag + '-' + part)
        same(bytes(v & 0x3F for v in (folder / f'{tag}-maps-before').read_bytes()),
             bytes(v & 0x3F for v in (folder / f'{tag}-maps-after').read_bytes()), tag + '-physical-mappings')
        same((folder / f'{tag}-before-dp').read_bytes(),
             (folder / f'{tag}-paused-dp').read_bytes(), tag + '-frozen-clock')
        for owner in (0, 1):
            same((folder / f'{tag}-before-{owner}').read_bytes(),
                 (folder / f'{tag}-after-{owner}').read_bytes(), tag + '-A/B')
        menu = b''.join((folder / f'{tag}-menu-{i}').read_bytes() for i in range(4))
        selected = b''.join((folder / f'{tag}-selected-{i}').read_bytes() for i in range(4))
        for index, tile in enumerate(cells):
            row, col = divmod(index, 10)
            if tile == 255:
                continue
            for raster, mask in enumerate(masks[tile*8:tile*8+8]):
                expected = bytes(((5 if mask & (128 >> (2*i)) else 0) << 4) |
                                 (5 if mask & (64 >> (2*i)) else 0) for i in range(4))
                at = ((row+9)*8+raster)*160+(col+15)*4
                same(menu[at:at+4], expected, 'authored border pixels')
        for label, row, pen, selected_pen in (('paused',10,1,1), ('resume',12,10,7), ('quit',14,7,10)):
            for image, colour in ((menu,pen),(selected,selected_pen)):
                for index, glyph in enumerate(text_masks[label]):
                    for raster, bits in enumerate(glyph):
                        at = (row*8+raster)*160+(17+index)*4
                        expected = bytes((colour if bits & (128 >> (2*i)) else 0)*16 +
                                         (colour if bits & (64 >> (2*i)) else 0) for i in range(4))
                        same(image[at:at+4], expected, 'authored ' + label + ' glyph pixels')
        for raster in range(13*8, 14*8):
            same(menu[raster*160+16*4:raster*160+24*4], bytes(32), 'full black interior')
        before = (folder / f'{tag}-before-dp').read_bytes()
        changed = bytearray(before); changed[3] ^= 1
        rejected(lambda: same(before, bytes(changed), 'injected clock advance'))
        rejected(lambda: same((folder / f'{tag}-before-0').read_bytes(),
                              (folder / f'{tag}-before-1').read_bytes(), 'swapped owners'))
    import re
    trace = (folder / 'emulator.log').read_text()
    stores = [int(value,16) for value in re.findall(r'^....\|\s*b7ff9d.*? a=([0-9a-f]{2})', trace, re.M)]
    same(stores, [0xA0,0xC0,0xA0,0xB0], 'VBLANK scanout sequence')
    print('F26-02 PASS both FRONT identities, exact A/B/state, private IRQ, border/text pixels, phase/history controls')


def audio_symbols(build, name):
    import re
    return {key: int(value,16) for key,value in re.findall(
        r'^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$',
        (build / 'disk' / f'audio-{name}.map').read_text(), re.M)}


def build_audio_probe(p):
    for driver, name in enumerate(BACKENDS):
        m = audio_symbols(p.build, name)
        page = 0x18 + driver
        p.write(PAR5, page)
        p.commands.append(f'restore {p.build / "disk" / ("audio-" + name + ".bin")} binary 0xa000')
        p.write(0x02BE, page)
        p.write(0x01F0, 0x5A)
        p.write(0x02D9, driver, 1, 1)
        p.write(0x01EF, 2)
        p.run_to(0xA003)
        p.write(PAR5,page)  # Semantic init returns through the unbanked $34 gateway.
        p.run_to(0xA006, a=0)
        p.run_to(m['audio_process_queue'])
        p.run_to(m['audio_advance_all'])
        p.run_to(m['audio_mix_write'])
        p.run_to(0xA006, a=1)  # Retain a pending cue as well as active voices.
        for slot in range(4):
            p.dump(f'{name}-slot-before-{slot}', m['audio_slot0']+slot*28,17)
        p.dump(name+'-queue-before',0xEC,4)
        p.dump(name+'-osc-before',0xFEC0,6)
        p.dump(name+'-frames-before',2,2)
        p.pause_call('pause_audio_suspend')
        for slot in range(4):
            p.dump(f'{name}-slot-muted-{slot}',m['audio_slot0']+slot*28,17)
        p.dump(name+'-queue-muted',0xEC,4)
        if driver in (1,2,3):
            p.expect(name+'-hardware-muted',0xFEC2,0,0,0,0x80)
        # Run the actual dedicated IRQ while audio is suspended. No tick service.
        p.write(0x02F3,0)
        p.pause_call('pause_irq')
        p.dump(name+'-frames-muted',2,2)
        p.pause_call('pause_audio_resume')
        for slot in range(4):
            p.dump(f'{name}-slot-resumed-{slot}',m['audio_slot0']+slot*28,17)
        p.dump(name+'-queue-resumed',0xEC,4)
        p.dump(name+'-osc-resumed',0xFEC0,6)
        p.pause_call('pause_audio_abort')
        p.expect(name+'-abort-queue',0xEC,0,0,0,0)
        for slot in range(4):
            p.expect(f'{name}-abort-slot-{slot}',m['audio_slot0']+slot*28,0xFF,0,0,0)
        p.expect(name+'-preferences',0x02D9,driver,1,1)
        p.expect(name+'-mix-preference',0x01EF,2)
        p.expect(name+'-active-page',0x02BE,page)


def build_quit_probe(p):
    # Use a fresh delivered machine, independent of driver-injection fixtures.
    p.dump('cold-attract',0x2000,30720)
    for players in (1,2):
        p.fixture(players=players)
        p.position((2,2))
        for owner in (0,1):
            p.render_stage(owner)
            p.call('draw_player')
        p.call('adaptive_install_active')
        p.call('AD_RESET_EXEC')
        p.owner(0)
        p.put('SCORE_BCD',0x99,0x99,0x99)
        p.put('PRES_INTERMISSION',0)
        p.put('STAGE_PENDING',0)
        p.write(0x02FA,0)
        p.write(0x029A,0x20)
        p.write(0x02F2,0)
        p.write(PAR4,0x33)
        p.write(PAR5,0x34)
        p.commands += ['set $cc = 0', f'set $pc = {p.m["mainloop"]:#x}',
                       f'tbreak *{p.maps["presentation-runtime"]["pft_pause_check"]:#x}', 'continue']
        p.write(0x029A,0x20)
        p.commands += [f'tbreak *{p.tp["pause_loop"]:#x}', 'continue']
        p.write(p.tp['pause_selection'],1)
        p.commands += [f'set $pc = {p.tp["pause_activate"]:#x}',
                       f'tbreak *{p.m["mainloop"]:#x}', 'continue']
        p.expect(f'quit-{players}-session',0x02F4,1,0,0,0,0,255,0,0)
        p.expect(f'quit-{players}-display',0x02F1,0,0,0)
        p.expect(f'quit-{players}-no-drop',0x02FE,0,0)
        p.expect(f'quit-{players}-attract-load',0xA5,1,0,0,0)
        # Continue the real dispatcher until the delivered Attract is loaded.
        p.commands += [f'tbreak *{p.maps["presentation-runtime"]["load_tick"]:#x}','continue',
                       f'tbreak *{p.maps["presentation-runtime"]["attract_tick"]:#x}','continue']
        p.expect(f'quit-{players}-attract',0xA5,2,0)
        # Execute two actual Attract ticks, publishing phase-zero actors to
        # both owners before comparing against the cold, hydrated display.
        for _ in range(2):
            p.commands += [f'tbreak *{p.maps["presentation-runtime"]["attract_tick"]:#x}','continue']
        p.dump(f'quit-{players}-pixels',0x2000,30720)


def build_resume_probe(p):
    """Resume the actual foreground call chain, then observe input-free frames."""
    for front in (0, 1):
        p.fixture()
        p.position((2, 2))
        from verify_feat025_skulls import fb_address
        address = fb_address((10, 10))
        p.write(p.m['ENEMY_TABLE'],0x11,address >> 8,address & 255,0,10,10,1,1)
        p.put('ENEMY_ACTIVE',1)
        p.put('BOX_TIMER',2)
        for owner in (0,1):
            p.render_stage(owner)
            p.call('draw_player')
            p.call('actor_closure_draw','enemy-runtime')
        p.call('adaptive_install_active')
        p.call('AD_RESET_EXEC')
        p.owner(front ^ 1)
        p.put('PRES_INTERMISSION',0)
        p.put('STAGE_PENDING',0)
        p.write(0x02FA,0)
        p.write(PAR4,0x33)
        p.commands += ['set $cc = 0', f'set $pc = {p.m["mainloop"]:#x}',
                       f'tbreak *{p.maps["presentation-runtime"]["pft_pause_check"]:#x}', 'continue']
        p.write(0x029A,0x20)
        p.write(0x02F2,0)
        p.commands += [f'tbreak *{p.tp["pause_loop"]:#x}', 'continue']
        p.expect(f'resume-{front}-front',p.m['FB_FRONT_ID'],front)
        # BREAK opened the menu. Release it before testing a new Escape edge.
        p.write(0x029A,0)
        p.commands += [f'set $pc = {p.tp["pause_loop"]+4:#x}',
                       f'tbreak *{p.tp["pause_loop"]:#x}', 'continue']
        p.write(0x029A,16 if front == 0 else 32)
        p.commands += [f'set $pc = {p.tp["pause_loop"]+4:#x}',
                       f'tbreak *{p.m["mainloop"]:#x}', 'continue']
        p.expect(f'resume-{front}-flag',0x02F1,0)
        for frame in range(25):
            tag = f'resume-{front}-{frame}'
            p.dump(tag+'-dp',0,0xF0)
            p.dump(tag+'-enemy',p.m['ENEMY_TABLE'],8)
            p.dump(tag+'-adaptive',p.m['AD_LAST_TIME'],2)
            p.dump(tag+'-input',0x0296,2)
            p.expect_symbol(tag+'-manual','PLAYER_MANUAL',1)
            p.expect_symbol(tag+'-direction','JOY_DIR',255)
            if frame < 24:
                # Sample completed work, not SYNC wakeups: sampled-audio
                # FIRQ can wake the loop hundreds of times per VBLANK.
                p.commands += [f'tbreak *{p.m["ad_dispatch_work"]:#x}', 'continue',
                               f'tbreak *{p.m["mainloop"]:#x}', 'continue']


def verify_resume(folder):
    for front in (0,1):
        states = [(folder/f'resume-{front}-{i}-dp').read_bytes() for i in range(25)]
        clocks = [int.from_bytes(s[2:4],'big') for s in states]
        enemies = [(folder/f'resume-{front}-{i}-enemy').read_bytes() for i in range(25)]
        adaptive = [(folder/f'resume-{front}-{i}-adaptive').read_bytes() for i in range(25)]
        same([ (folder/f'resume-{front}-{i}-input').read_bytes() for i in range(25)],
             [bytes(2)]*25, 'no physical input after resume')
        # Samples are completed foreground iterations, which can span more
        # than one VBLANK. Never equate worklist count with interrupt count.
        if any(((b-a)&65535) == 0 for a,b in zip(clocks,clocks[1:])) or ((clocks[-1]-clocks[0])&65535) < 20:
            raise ValueError(f'input-free frame clock stalled: {clocks}')
        if len(set(adaptive)) < 2 or len(set(s[0x4A:0x4D] for s in states)) < 2:
            raise ValueError('input-free adaptive/perimeter clock stalled')
        if len(set(enemies)) < 2:
            raise ValueError('input-free roaming enemy stalled')
        print(f'F26-02 input-free FRONT={front} PASS: 24 completed worklists, clocks {clocks[0]}..{clocks[-1]}, '
              f'{len(set(enemies))} enemy states, {len(set(adaptive))} adaptive epochs')
    verify_scanout(folder)


def verify_scanout(folder):
    import re
    trace = (folder/'emulator.log').read_text()
    stores = [int(value,16) for value in re.findall(r'^....\|\s*b7ff9d.*? a=([0-9a-f]{2})',trace,re.M)]
    same(stores,[0xA0,0xC0,0xA0,0xB0],'VBLANK scanout writes (write-only register)')


def verify_audio(folder):
    for driver,name in enumerate(BACKENDS):
        for slot in range(4):
            before=(folder/f'{name}-slot-before-{slot}').read_bytes()
            for phase in ('muted','resumed'):
                same((folder/f'{name}-slot-{phase}-{slot}').read_bytes(),before,'semantic audio state')
        for phase in ('muted','resumed'):
            same((folder/f'{name}-queue-{phase}').read_bytes(),
                 (folder/f'{name}-queue-before').read_bytes(),'pending audio queue')
        same((folder/f'{name}-frames-before').read_bytes(),
             (folder/f'{name}-frames-muted').read_bytes(),'audio frozen clock')
        if driver in (1,2,3):
            same((folder/f'{name}-osc-before').read_bytes(),
                 (folder/f'{name}-osc-resumed').read_bytes(),'sampled oscillator restore')
        before=(folder/f'{name}-frames-before').read_bytes()
        rejected(lambda:same(before,bytes([before[0],before[1]^1]),'continued tick negative control'))
    print('F26-03 seven backend suspend/resume/abort transactions PASS')


def verify_quit(folder):
    import xml.etree.ElementTree as ET
    from build_screen import parse_csv
    from build_presentation import parse_attract_actors
    expected=bytes([1,0,0,0,0,255,0,0])
    rejected(lambda:same(expected,bytes([2,1,3,0,0,255,0,0]),'incomplete 2P cleanup'))
    # Attract animates its native actors and logo immediately. Its authored
    # animation rectangles are the only pixels outside this static oracle.
    path = ROOT/'tiled/coco-attract-screen.tmx'
    root = ET.parse(path).getroot()
    destinations = [int(a['destination'])-0x2000 for a in parse_attract_actors(path)]
    for name in ('Logo Frame 1','Logo Frame 2'):
        cells = parse_csv(root.find(f"layer[@name='{name}']/data"),name)
        destinations += [(i//40//2*2)*1280+(i%40//2*2)*4 for i,gid in enumerate(cells) if gid]
    def static_pixels(frame):
        frame = bytearray(frame)
        for destination in destinations:
            for row in range(16):
                at = destination+row*160
                frame[at:at+8] = bytes(8)
        return bytes(frame)
    for players in (1,2):
        same(static_pixels((folder/f'quit-{players}-pixels').read_bytes()),
             static_pixels((folder/'cold-attract').read_bytes()),'QUIT static Attract pixels')
    print('F26-03 full live 1P/2P QUIT through start_screen/load_tick/attract_tick PASS; static Attract pixels exact')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('card', choices=('boot','pause','audio','timing'))
    parser.add_argument('--build-dir', type=Path, default=Path('build'))
    parser.add_argument('--xroar', default='xroar')
    parser.add_argument('--gdb', default='m6809-gdb')
    parser.add_argument('--medium',choices=('gmc','disk'),default='gmc')
    parser.add_argument('--resume-diagnostic',action='store_true')
    parser.add_argument('--evidence-dir', type=Path, default=ROOT / 'repro/feat026-pause')
    args = parser.parse_args()
    deadline = time.monotonic() + 60
    build = args.build_dir.resolve()
    if args.card == 'timing':
        subprocess.run(['python3', str(ROOT / 'scripts/verify_feat025_skulls.py'), 'drop',
                        '--build-dir', str(build), '--xroar', args.xroar, '--gdb', args.gdb],
                       check=True, timeout=max(1, deadline-time.monotonic()))
        print('F26-04 automated PASS qualified active-play fixture; manual acceptance pending')
        return
    if args.card == 'boot':
        boot(build)
        folder = args.evidence_dir.resolve()
        folder.mkdir(parents=True,exist_ok=True)
        live_loading(build,args.medium=='disk',args.xroar,deadline,folder)
    else:
        p = PauseProbe(build)
        p.disk = args.medium == 'disk'
        (build_resume_probe if args.resume_diagnostic else
         build_pause_probe if args.card == 'pause' else build_audio_probe)(p)
        folder = args.evidence_dir.resolve()
        folder.mkdir(parents=True, exist_ok=True)
        if folder:
            trace_args = (
                '-trap', f'pc=0x{p.tp.get("pause_irq_scanout", p.tp["pause_irq_repaint"] - 8):04x}', '-trap-range', '1-4', '-trap-trace',
                '-trap', f'pc=0x{p.tp["pause_irq_scanout"]+3:04x}', '-trap-range', '1-4', '-trap-no-trace') if args.card == 'pause' else ()
            boot_args = medium_args(build,p.disk)
            if args.card != 'audio' or not p.disk:
                p.execute(folder, args.xroar, args.gdb, deadline, xroar_args=trace_args,boot_args=boot_args)
                (verify_resume if args.resume_diagnostic else
                 verify_pause if args.card == 'pause' else verify_audio)(folder)
            else:
                print('F26-03 disk uses delivered DAC for full QUIT; seven-backend checks belong to the GMC fixture')
            if args.card == 'pause' and not args.resume_diagnostic:
                r = PauseProbe(build)
                r.disk = p.disk
                build_resume_probe(r)
                resume_folder = folder/'resume'
                resume_folder.mkdir(exist_ok=True)
                r.execute(resume_folder,args.xroar,args.gdb,deadline,
                          xroar_args=trace_args,boot_args=boot_args)
                verify_resume(resume_folder)
            if args.card == 'audio':
                q = PauseProbe(build)
                q.disk = p.disk
                build_quit_probe(q)
                quit_folder = folder/'quit'
                quit_folder.mkdir(exist_ok=True)
                q.execute(quit_folder,args.xroar,args.gdb,deadline,boot_args=boot_args)
                verify_quit(quit_folder)


if __name__ == '__main__':
    main()
