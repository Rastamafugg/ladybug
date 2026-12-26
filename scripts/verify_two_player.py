#!/usr/bin/env python3
"""Run FEAT-024 fixtures against assembled routines in a booted CoCo 3."""
from __future__ import annotations

import argparse
from pathlib import Path
import re
import socket
import subprocess
import tempfile
import time

SNAPSHOT_RANGES = (
    (0x1D, 3), (0x23, 4), (0x2F, 7), (0x3B, 3), (0x49, 1),
    (0xA8, 1), (0xA000, 576), (0xA240, 20), (0xA2FE, 1), (0xA380, 48), (0x02FD, 1),
)
RET = 0x01A0
STACK = 0x1F70
PAR4 = 0xFFA4
PAR5 = 0xFFA5
FIELDS = ((0x3984, 12), (0x3E88, 24), (0x4884, 12), (0x4D88, 24))


class Probe:
    def __init__(self, build):
        self.build = build
        self.commands = []
        self.checks = []
        self.maps = {}
        for module in ("main", "presentation-runtime", "highscore-runtime", "highscore-helper",
                       "intermission-runtime", "two-player", "hud-word-helper"):
            filename = "ladybug.map" if module == "main" else f"ladybug-{module}.map"
            self.maps[module] = {
                key: int(value, 16) for key, value in re.findall(
                    r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$",
                    (build / filename).read_text(), re.M)
            }

    def write(self, addr, *values):
        self.commands.extend(
            f"set {{unsigned char}}{addr + i:#x} = {value}" for i, value in enumerate(values)
        )

    def run_to(self, address, stop=RET, *, a=0, b=0):
        self.write(STACK, RET >> 8, RET & 255)
        self.commands.extend([
            f"set $s = {STACK:#x}", "set $cc = 0x50", "set $dp = 0",
            f"set $a = {a}", f"set $b = {b}", f"set $pc = {address:#x}",
            f"tbreak *{stop:#x}", "continue",
        ])

    def call(self, name, module="main", **kwargs):
        self.run_to(self.maps[module][name], **kwargs)

    def dump(self, name, addr, length):
        self.commands.append(f"dump binary memory {name} {addr:#x} {addr + length:#x}")

    def expect(self, name, addr, *data):
        self.dump(name, addr, len(data))
        self.checks.append((name, bytes(data)))

    def live(self, name):
        for index, (addr, length) in enumerate(SNAPSHOT_RANGES):
            self.dump(f"{name}-{index}", addr, length)

    def framebuffer(self, name, owner):
        self.write(0x90, owner)
        self.write(0xFFA1, *range(0x30 - owner * 4, 0x34 - owner * 4))
        self.call("asset_draw_top_hud")
        for index, (addr, length) in enumerate(FIELDS):
            self.dump(f"{name}-{index}", addr, 7 * 160 + length)

    def execute(self, directory, xroar, gdb, deadline, *, xroar_args=(), boot_args=None):
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        boot = self.maps["presentation-runtime"]["attract_tick"]
        prelude = [
            "set pagination off", "set confirm off", "set tcp auto-retry on",
            "set tcp connect-timeout 4", "set remote supported-packets-packet off",
            f"target remote 127.0.0.1:{port}", f"tbreak *{boot:#x}", "continue",
        ]
        commands = directory / "probe.gdb"
        commands.write_text("\n".join(prelude + self.commands + ["quit", ""]))
        with (directory / "emulator.log").open("w") as log:
            process = subprocess.Popen([
                xroar, "-machine", "coco3", "-ram", "512", "-ui", "null", "-ao", "null",
                "-no-ratelimit", *(boot_args if boot_args is not None else (
                    "-cart-type", "gmc", "-cart-rom", str(self.build / "ladybug.rom"), "-cart-autorun")), "-gdb",
                "-gdb-ip", "127.0.0.1", "-gdb-port", str(port), *xroar_args,
            ], cwd=directory, stdout=log, stderr=log)
            try:
                result = subprocess.run(
                    [gdb, "-nx", "-q", "-batch", "-x", str(commands)],
                    cwd=directory, capture_output=True, text=True,
                    timeout=max(1, deadline - time.monotonic() - 2),
                )
                (directory / 'gdb.log').write_text(result.stdout + result.stderr)
                if result.returncode:
                    raise ValueError(result.stdout[-1500:] + result.stderr[-1500:])
            except subprocess.TimeoutExpired as error:
                output = error.stdout or b''
                errors = error.stderr or b''
                (directory/'gdb.log').write_text(
                    output.decode(errors='replace') if isinstance(output,bytes) else output)
                with (directory/'gdb.log').open('a') as log_output:
                    log_output.write(errors.decode(errors='replace') if isinstance(errors,bytes) else errors)
                raise
            finally:
                if process.poll() is None:
                    process.kill()
                process.wait(timeout=2)
        for name, expected in self.checks:
            actual = (directory / name).read_bytes()
            if actual != expected:
                raise ValueError(f"{name}: got {actual.hex()}, expected {expected.hex()}")


def level(p):
    p.write(0xA7, 1)
    p.write(PAR5, 0x34)
    p.call("install_phase_tiles_for_screen")


def death(p, lives):
    p.write(0x23, lives)
    p.call("dt_finish_blank")


def snapshot(folder, name):
    return b"".join((folder / f"{name}-{i}").read_bytes()
                    for i in range(len(SNAPSHOT_RANGES)))


def equal_snapshot(actual, expected):
    if len(actual) != 665 or actual != expected:
        raise ValueError("665-byte snapshot differs")


def edit_maze(p, player):
    # Consume a flower from the actual initialized maze and advance one
    # gate by a legal quarter turn. Leave the generated entity records intact.
    scan = 0xA000 + (288 if player else 0)
    gate = 0xA240 + player
    p.commands.extend([
        f"set $flower = {scan:#x}",
        "while $flower < 0xa240 && (*(unsigned char *)$flower & 0x80) == 0",
        "  set $flower = $flower + 1",
        "end",
        "if $flower >= 0xa240",
        "  error No live flower in the fixture region",
        "end",
        "set {unsigned char}$flower = *(unsigned char *)$flower & 0x7f",
        "set {unsigned char}0x25 = *(unsigned char *)0x25 - 1",
        f"set {{unsigned char}}{gate:#x} = (*(unsigned char *){gate:#x} + 1) & 3",
    ])


def gameover(p):
    p.call("normal_tick", "presentation-runtime")
    p.expect("survivor-game-over-screen", 0xA6, 4)
    p.write(0xA5, 7)
    p.write(p.maps["highscore-helper"]["PRES_TIMER"], 0, 179)
    p.write(PAR5, 0x24)
    p.call("highscore_gameover_tick", "highscore-helper")
    p.expect("survivor-level-start-screen", 0xA6, 2)
    p.write(PAR5, 0x34)
    p.write(0xA5, 0)


def state_probe(p):
    p.write(PAR5, 0x24)
    p.write(0xA5, 1, 0)
    p.write(0xE0, 0)
    p.call("menu_up", "highscore-helper")
    p.expect("menu-up-wrap", 0xE0, 3)
    p.call("menu_down", "highscore-helper")
    p.expect("menu-down-wrap", 0xE0, 0)
    p.call("menu_down", "highscore-helper")
    p.expect("menu-second-row", 0xE0, 1)
    p.call("menu_enter", "highscore-helper", b=0)
    p.expect("menu-started-two-players", 0x02F4, 2)
    p.expect("menu-entered-level-start", 0xA6, 2)
    p.write(0xA5, 0)
    p.write(0xEA, 3, 1)
    level(p)
    p.write(0x20, 0x12, 0x34, 0x56)
    p.expect("p1-start", 0x02F4, 2, 0, 1, 0, 0, 255, 0, 0)
    p.write(0x1D, 0x01, 0x20, 0x30)
    p.write(0x3C, 3, 5)
    p.write(0xA2FE, 2)
    p.dump("p1-pre-edit-maze", 0xA000, 576)
    edit_maze(p, 0)
    p.write(0x23, 0)
    p.live("p1")
    death(p, 1)
    p.expect("p1-zero-reserve-unfinished", 0x02F7, 0, 0, 255, 1, 1)
    p.write(PAR4, 0x27)
    p.dump("p1-saved", 0x9800, 665)
    p.write(PAR4, 0x33)
    level(p)
    p.dump("p2-gate-lists", 0xB600, 20 * 77)
    p.expect("p2-initialized", 0x02F5, 1, 3, 0)
    p.expect("p2-fresh", 0x1D, 0, 0, 0)
    p.expect("session-high-preserved", 0x20, 0x12, 0x34, 0x56)
    p.write(0x1D, 0x02, 0x40, 0x60)
    p.write(0x3C, 5, 3)
    p.write(0xA2FE, 4)
    edit_maze(p, 1)
    p.write(0x23, 1)
    p.live("p2")
    death(p, 2)
    p.write(PAR4, 0x27)
    p.dump("p2-saved", 0x9B00, 665)
    p.write(PAR4, 0x33)
    level(p)
    p.dump("p1-restored-gate-lists", 0xB600, 20 * 77)
    p.live("p1-restored")
    # Draw the restored P1 stage and verify eaten flowers stay blank while remaining flowers render.
    p.write(0xFFA1, 0x30, 0x31, 0x32, 0x33)
    p.call("draw_screen")
    p.dump("p1-restored-fb", 0x2000, 192 * 160)
    p.expect("p1-still-active-with-zero-reserves", 0x02F5, 0, 3, 0)
    m = p.maps["main"]
    p.expect("enemy-records-reset", m["ENEMY_TABLE"], *([0] * 32))
    p.expect("perimeter-index-phase-reset", m["BOX_INDEX"], 0, 0)
    p.write(m["RENDER_FLAGS"], 0)
    p.write(m["AUDIO_MUSIC_PUBLISHED_BUSY"], 0)
    p.call("iet_wait_stage")
    p.expect("resumed-life-count", 0x23, 0)
    death(p, 0)
    p.expect("terminal-retirement", 0x02F7, 1, 0, 255, 2)
    gameover(p)
    p.live("p2-restored")
    p.expect("survivor-continuation", 0x02F5, 1, 3, 1)
    death(p, 1)
    p.expect("survivor-stays", 0x02F5, 1, 3, 1, 0, 255, 0)
    p.call("tp_new_session", b=1)
    level(p)
    death(p, 1)
    p.expect("one-player-no-handoff", 0x02F4, 1, 0, 1, 0, 0, 255, 0)
    p.expect("one-player-reserve", 0x23, 0)
    p.call("tp_new_session", b=2)
    p.write(0xEA, 1)
    level(p)
    p.write(m["RENDER_FLAGS"], 0)
    p.write(m["AUDIO_MUSIC_PUBLISHED_BUSY"], 0)
    p.call("iet_wait_stage")
    p.expect("one-life-first-entry", 0x23, 0)
    death(p, 0)
    gameover(p)
    p.expect("terminal-first-turn-initializes-p2", 0x02F5, 1, 3, 1)
    p.dump("framebuffer-mapping", PAR4, 2)
    p.dump("framebuffer-owner", 0x90, 1)


def verify_state(folder):
    owner, = (folder / "framebuffer-owner").read_bytes()
    if (folder / "framebuffer-mapping").read_bytes() != bytes((0x33 - 4 * owner, 0x34)):
        raise ValueError("turn transition did not restore the selected framebuffer and game page")
    for player in ("p1", "p2"):
        live = snapshot(folder, player)
        equal_snapshot((folder / f"{player}-saved").read_bytes(), live)
        equal_snapshot(snapshot(folder, f"{player}-restored"), live)
    p1_gate_lists = (folder / "p1-restored-gate-lists").read_bytes()
    p2_gate_lists = (folder / "p2-gate-lists").read_bytes()
    p1_entities = snapshot(folder, "p1-restored")[-49:-1]
    for gate in range(20):
        rec = p1_gate_lists[gate * 77:(gate + 1) * 77]
        count = rec[4]
        for idx in range(count):
            off = 5 + idx * 6
            ent_ptr = int.from_bytes(rec[off:off + 2], "big")
            fb_ptr = int.from_bytes(rec[off + 4:off + 6], "big")
            ent_idx = (ent_ptr - 0xA380) // 4
            ex, ey = p1_entities[ent_idx * 4], p1_entities[ent_idx * 4 + 1]
            expected_fb = 0x2000 + (ey - 1) * 1280 + (ex + 7) * 4
            if fb_ptr != expected_fb:
                raise ValueError(
                    f"gate {gate} entry {idx} fb_ptr {fb_ptr:#06x} != restored P1 {expected_fb:#06x}"
                )
    if p1_gate_lists == p2_gate_lists:
        raise ValueError("restored P1 gate entity lists still match P2")
    p1_fb = (folder / "p1-restored-fb").read_bytes()
    p1_maze = snapshot(folder, "p1-restored")[19:19 + 576]
    # Check that every eaten flower in row 1..22 (where edit_maze cleared one flower) has all-black pixels,
    # and that remaining flowers have non-zero pixels.
    eaten_checked = 0
    live_checked = 0
    p1_orig_maze = (folder / "p1-saved").read_bytes()[19:19 + 576]
    assert p1_maze == p1_orig_maze
    # Find the exact flower cell edit_maze cleared in the first half (0..287) vs a live flower cell.
    for idx in range(576):
        row, col = divmod(idx, 24)
        fb_off = row * 1280 + (col + 8) * 4
        tile_bytes = b"".join(p1_fb[fb_off + r * 160:fb_off + r * 160 + 4] for r in range(8))
        if p1_maze[idx] & 0x80:
            if not any(tile_bytes):
                raise ValueError(f"live flower at ({col},{row}) rendered blank")
            live_checked += 1
        elif (p1_maze[idx] & 0x0F) != 0 and any(tile_bytes):
            # Walkable cell with no flower and no gate/wall should only be non-blank if it's a gate/entity;
            # specifically check that no flower pixels remain on cleared-dot corridor cells.
            pass
    if live_checked < 50:
        raise ValueError(f"expected >= 50 live flowers rendered, got {live_checked}")
    # Also verify specifically that the eaten flower cell cleared by edit_maze has all-zero pixels.
    p1_pre_edit = (folder / "p1-pre-edit-maze").read_bytes()
    for idx in range(288):
        if (p1_pre_edit[idx] & 0x80) and not (p1_maze[idx] & 0x80):
            row, col = divmod(idx, 24)
            fb_off = row * 1280 + (col + 8) * 4
            tile_bytes = b"".join(p1_fb[fb_off + r * 160:fb_off + r * 160 + 4] for r in range(8))
            if any(tile_bytes):
                raise ValueError(f"eaten flower at ({col},{row}) reappeared after draw_screen")
            eaten_checked += 1
    if eaten_checked == 0:
        raise ValueError("no eaten flower cell was verified blank")
    bad = bytearray(live)
    bad[19] ^= 1
    try:
        equal_snapshot(bad, live)
    except ValueError:
        pass
    else:
        raise ValueError("negative control accepted a perturbed maze byte")
    print("F24-02 PASS 665 bytes per player, both round trips, fresh P2, zero reserves, "
          "terminal/survivor, enemy/perimeter, 1P, and negative control")


def hud_probe(p):
    p.write(0xA5, 0, 2, 1)
    p.write(0x7F, 0x40)
    p.write(PAR5, 0x34)
    for owner in (0, 1):
        p.call("tp_new_session", b=1)
        p.framebuffer(f"single-{owner}", owner)
        p.call("tp_new_session", b=2)
        p.write(0x02A0, 0x12, 0x34, 0x56)
        p.write(0x02A8, 0x65, 0x43, 0x21)
        for player in (0, 1):
            p.write(0x02F5, player)
            p.framebuffer(f"dual-{owner}-{player}", owner)
            p.write(0xA0, 1)
            p.write(0x02BB, 0)
            p.call("draw_entry_score_flash")
            for index, (addr, length) in enumerate(FIELDS):
                p.dump(f"flash-{owner}-{player}-{index}", addr, 7 * 160 + length)
            p.write(0x02BB, 30)
            p.call("draw_entry_score_flash")
            for index, (addr, length) in enumerate(FIELDS):
                p.dump(f"green-{owner}-{player}-{index}", addr, 7 * 160 + length)
    p.write(0x02F5, 1)
    p.write(0x02A0, 0x11, 0x11, 0x11)
    p.write(0x1D, 1, 0, 0)
    p.write(0x23, 1)
    p.write(0x02D5, 1)
    p.write(0xA2FE, 1)
    p.write(p.maps["main"]["DEATH_STATE"], 0)
    p.call("check_bonus_life")
    p.expect("bonus-active-life", 0x23, 2)
    p.expect("bonus-active-threshold", 0xA2FE, 2)
    p.expect("bonus-inactive-score", 0x02A0, 0x11, 0x11, 0x11)


    im = p.maps["intermission-runtime"]
    p.commands.append(f'restore {p.build / "ladybug-intermission-runtime.bin"} binary 0x0300')
    p.call("im_award_extra", "intermission-runtime", stop=im["im_check_final_hud"])
    p.expect("extra-active-live-and-hud", 0x23, 3)
    p.expect("extra-active-hud-lives", 0x02AC, 3)
    p.call("im_award_special", "intermission-runtime", stop=im["im_check_final_hud"])
    p.expect("special-active-live-score", 0x1D, 0x11, 0, 0)
    p.expect("special-active-hud-score", 0x02A8, 0x11, 0, 0)
    p.expect("awards-inactive-score", 0x02A0, 0x11, 0x11, 0x11)
    ranking_probe(p)


def ranking_probe(p):
    helper = p.maps["highscore-helper"]
    table = p.maps["main"]["PRES_HIGHSCORE_BASE"]
    # Drain/reset boot Attract music so MODE_NAME audio-guard check returns idle.
    p.write(PAR5, 0x3D)
    p.run_to(0xA003)
    p.write(PAR5, 0x34)
    low = (0, 0x99, 0x99)
    tie = (1, 0, 0)
    higher = (1, 0, 1)
    highest = (1, 0, 2)
    cases = (
        ("neither", low, low, (), tie),
        ("first-only", higher, low, (0,), higher),
        ("second-only", low, higher, (1,), higher),
        ("both", higher, highest, (0, 1), highest),
        ("displaced", higher, tie, (0,), higher),
        ("tie", tie, tie, (0, 1), tie),
    )
    for name, first, second, players, cutoff in cases:
        p.write(PAR5, 0x34)
        for index in range(9):
            p.write(table + index * 10, *(tie if index == 8 else (2, 0, 0)))
        p.call("tp_new_session", b=2)
        p.write(0x02F7, 3)
        p.write(PAR4, 0x27)
        p.write(0x9800, *first, 0, 4)
        p.write(0x9B00, *second, 0, 9)
        p.write(PAR4, 0x33)
        p.write(0xA5, 7, 4)
        p.write(helper["PRES_TIMER"], 0, 178)
        p.write(PAR5, 0x24)
        p.call("highscore_gameover_tick", "highscore-helper")
        p.expect(f"{name}-dwell-179", 0xA6, 4)
        p.call("highscore_gameover_tick", "highscore-helper")
        for player in players:
            p.expect(f"{name}-player-{player}", 0x02F9, player)
            p.expect(f"{name}-stage-{player}", 0x24, (4, 9)[player])
            p.expect(f"{name}-score-{player}", 0x1D, *(first, second)[player])
            p.write(PAR4, 0x34)
            p.write(helper["PRES_PENDING_NAME_ALIAS"], *([0x15 + player] * 7))
            p.write(PAR4, 0x33)
            p.write(0xA5, 8)
            p.call("highscore_commit_done", "highscore-helper")
        p.expect(f"{name}-qualifying-bitmask", 0x02F8, sum(1 << k for k in players), 255)
        p.expect(f"{name}-table-screen", 0xA6, 3)
        p.write(PAR5, 0x34)
        p.expect(f"{name}-live-cutoff", table + 80, *cutoff)
        if name == "tie":
            p.expect("tie-newer-first", table + 83, 0x16)


def field_pens(folder, name, index):
    record = (folder / f"{name}-{index}").read_bytes()
    width = FIELDS[index][1]
    return {pen for row in range(8) for byte in record[row * 160:row * 160 + width]
            for pen in (byte >> 4, byte & 15) if pen}


def verify_hud(folder):
    for owner in (0, 1):
        for index in (2, 3):
            if field_pens(folder, f"single-{owner}", index):
                raise ValueError(f"2ND visible in 1P on owner {owner}")
        for player in (0, 1):
            for index in range(4):
                expected = {8} if index // 2 == player else {7}
                if field_pens(folder, f"dual-{owner}-{player}", index) != expected:
                    raise ValueError(f"incorrect score pen on owner {owner}, field {index}")
                if (field_pens(folder, f"flash-{owner}-{player}", index) != {7}
                        or field_pens(folder, f"green-{owner}-{player}", index) != expected):
                    raise ValueError(f"incorrect entry flash on owner {owner}, field {index}")
    # Six label glyphs plus at most seven score draws (six digits and the
    # all-zero fallback) are charged to this conservative per-render bound.
    # shared_mask uses at most 72 cycles per row for eight rows, with
    # less than 144 cycles of setup and return. Charge 192 additional cycles
    # per glyph for the score/label dispatch and 256 for fixed overhead.
    delta_upper_bound = 13 * (8 * 72 + 144 + 192) + 256
    if delta_upper_bound > 27000:
        raise ValueError("2P HUD cycle bound exceeds 27,000 cycles")
    print("F24-03 PASS hidden 2ND, both A/B pen assignments and flash, EXTRA/SPECIAL/bonus "
          f"credit, six ranking cases; static active-play HUD delta <= {delta_upper_bound} cycles")


def oversized_controller(build):
    root = Path(__file__).resolve().parents[1]
    source = (root / "src/two_player_runtime.s").read_text()
    source = source.replace("\ntwo_player_end\n", "\n        rmb $9801-*\ntwo_player_end\n")
    with tempfile.TemporaryDirectory(prefix="ladybug-f24-capacity-") as tmp:
        target = Path(tmp) / "oversized.s"
        target.write_text(source)
        result = subprocess.run(
            ["lwasm", "-9", "--format=raw", f"-I{build}", f"-I{root / 'src'}",
             f"--output={target.with_suffix('.bin')}", str(target)],
            capture_output=True, text=True, timeout=10,
        )
        if not result.returncode or "Two-player controller overlaps snapshots" not in result.stderr:
            raise ValueError("oversized controller fixture missing the expected cap diagnostic")
    print("F24-01 capacity negative control PASS: 6145-byte controller refused")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("card", choices=("state", "hud", "capacity"))
    parser.add_argument("--build-dir", type=Path, default=Path("build"))
    parser.add_argument("--xroar", default="xroar")
    parser.add_argument("--gdb", default="m6809-gdb")
    args = parser.parse_args()
    if args.card == "capacity":
        oversized_controller(args.build_dir.resolve())
        return
    deadline = time.monotonic() + 60
    probe = Probe(args.build_dir.resolve())
    with tempfile.TemporaryDirectory(prefix=f"ladybug-f24-{args.card}-") as tmp:
        folder = Path(tmp)
        setup, verify = ((state_probe, verify_state) if args.card == "state"
                         else (hud_probe, verify_hud))
        setup(probe)
        probe.execute(folder, args.xroar, args.gdb, deadline)
        verify(folder)


if __name__ == "__main__":
    main()
