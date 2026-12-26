#!/usr/bin/env python3
"""Execute FEAT-025's bounded gameplay and alternating-turn fixtures in XRoar."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import subprocess
import tempfile
import time

from build_screen import compile_object_masks
from verify_gate_performance import TRACE_ROW_RE
from verify_two_player import PAR4, PAR5, Probe, death, equal_snapshot, level, snapshot

ROOT = Path(__file__).resolve().parents[1]
WORK_CALL = 0x01A4
STAGE_CELL = (4, 2)              # immediately west of gate 0 at (5, 2)
AFTER_GATE = (6, 2)              # the next legal centre travelling east
SKULL_PIXEL_ROWS = (0x3C, 0x7E, 0xFF, 0xDB, 0xFF, 0x66, 0x24, 0)
SKULL_ICON = b"".join(
    bytes((6 * bool(row & high) * 16 + 6 * bool(row & low))
          for high, low in ((128, 64), (32, 16), (8, 4), (2, 1)))
    for row in SKULL_PIXEL_ROWS
)


def symbol_map(build, module):
    return {name: int(value, 16) for name, value in re.findall(
        r"^Symbol: (\w+) .* = ([0-9A-Fa-f]+)$",
        (build / f"ladybug-{module}.map").read_text(), re.M)}


def fb_address(cell):
    x, y = cell
    return 0x2000 + (y - 1) * 8 * 160 + (x + 7) * 4


class SkullProbe(Probe):
    def __init__(self, build):
        super().__init__(build)
        for module in ("adaptive-active", "enemy-runtime", "keybinding-runtime", "options-runtime"):
            self.maps[module] = symbol_map(build, module)
        self.m = self.maps["main"]

    def put(self, name, *values):
        self.write(self.m[name], *values)

    def expect_symbol(self, label, name, *values):
        self.expect(label, self.m[name], *values)

    def owner(self, owner):
        self.put("FB_BACK_ID", owner)
        self.put("FB_FRONT_ID", owner ^ 1)
        self.put("FB_RENDER_PENDING", 0)
        self.write(0xFFA1, *range(0x30 - owner * 4, 0x34 - owner * 4))
        self.write(PAR5, 0x34)

    def action(self, pressed):
        self.write(PAR5, 0x3D)
        self.write(0x0296, 0x10 if pressed else 0)
        self.call("ks_edges", "keybinding-runtime")
        self.write(PAR5, 0x34)

    def position(self, cell, step=0, direction=0xFF):
        self.put("PLAYER_CELL_X", *cell)
        self.put("PLAYER_STEP", step)
        self.put("TURN_SNAP", 0)
        self.put("PLAYER_MANUAL", 1)
        self.put("JOY_DIR", direction)
        self.put("PLAYER_DIR", direction)
        self.put("PLAYER_WANT", direction)
        address = fb_address(cell) + (step if direction == 1 else 0)
        self.put("PLAYER_FB", address >> 8, address & 255)

    def render_stage(self, owner):
        self.owner(owner)
        self.put("RENDER_FLAGS", 0x40)
        self.call("frame_render_background", "enemy-runtime")
        self.call("skull_render_back", a=1)
        self.put("RENDER_FLAGS", 0, 0)

    def commit(self, owner, label):
        self.owner(owner)
        active = self.maps["adaptive-active"]
        # A legal retained history can force compose before a fresh tick. Use
        # five empty-intent epochs to isolate the drop and its owner replay.
        self.write(active["AD_COUNT_A_ACTIVE"], 5, 0)
        address = active["adaptive_work"]
        # Trap the fixture's JSR after executing its NOP. The normal game also
        # enters adaptive_work and could otherwise consume a trace trigger.
        self.write(WORK_CALL, 0x12, 0xBD, address >> 8, address & 255, 0x39)
        self.run_to(WORK_CALL)
        self.dump(label, 0x2000, 192 * 160)

    def gate_replay(self, owner, tag):
        self.owner(owner)
        self.put("ENTITY_X", *STAGE_CELL)
        self.call("restore_entity_footprint")
        address = fb_address(STAGE_CELL)
        self.dump(f"{tag}-gate-clean", address, 15 * 160 + 8)
        self.put("RENDER_GATE_ID", 1)
        self.call("draw_gate_entities")
        self.dump(f"{tag}-gate-replay", address, 15 * 160 + 8)
        self.put("RENDER_GATE_ID", 0)

    def fixture(self, players=1, stage=1):
        self.write(0xA5, 0)
        self.write(0xEA, 3, stage)
        self.put("MENU_SKULL_MODE", 1)
        self.put("RNG_STATE", 0x1D, 0x0F)
        self.call("tp_new_session", b=players)
        level(self)
        self.put("INITIAL_ENTRY_STATE", 0)
        self.put("DEATH_STATE", 0)
        self.write(0x0297, 0, 0)
        self.dump("fresh-entities", self.m["ENTITY_TABLE"], 32 if stage == 1 else 36)

    def expect_slot(self, name, slot, cell):
        self.expect(name, self.m["ENTITY_TABLE"] + slot * 4, *cell, 1, 0)


def build_drop_probe(p):
    terrain = json.loads((ROOT / "assets/arcade/maze.json").read_text())
    for x, y in (STAGE_CELL, AFTER_GATE):
        assert terrain["gate_owner"][y][x] == 0
        assert terrain["maze_nav"][y][x] & 0x2F in range(1, 16)
    p.fixture()
    p.expect_symbol("stage-quota", "SKULLS_LEFT", 2, 0, 0)
    p.render_stage(0)
    p.render_stage(1)
    p.call("adaptive_install_active")
    p.call("AD_RESET_EXEC")
    p.position(STAGE_CELL)
    # Overlap the skull with a roaming enemy without invoking a contact tick.
    enemy = p.m["ENEMY_TABLE"]
    address = fb_address((5, 2))
    p.write(enemy, 0x11, address >> 8, address & 255, 0, 5, 2, 1, 1)
    p.put("ENEMY_ACTIVE", 1)
    p.owner(0)
    p.dump("stage-a", 0x2000, 192 * 160)
    p.owner(1)
    p.dump("stage-b", 0x2000, 192 * 160)
    dot = p.m["MAZE_STATE"] + STAGE_CELL[1] * 24 + STAGE_CELL[0]
    p.dump("before-dot", dot, 1)
    p.dump("before-dot-count", p.m["DOTS_LEFT"], 1)
    p.action(True)
    p.expect_symbol("edge", "SKULL_DROP_PENDING", 2)
    p.call("player_tick")
    p.expect_slot("aligned-skull", 0, STAGE_CELL)
    p.expect_symbol("aligned-grace", "SKULLS_LEFT", 1, 1, 0)
    p.dump("after-dot", dot, 1)
    p.dump("after-dot-count", p.m["DOTS_LEFT"], 1)
    p.dump("gate-list", p.m["GATE_ENTITY_LISTS"], 77)
    p.expect("both-owners-pending-a", 0xA9C3, 1, 2)
    p.expect("both-owners-pending-b", 0xAAC3, 1, 2)
    p.position((2, 2))
    p.commit(1, "drop-b")
    p.expect("b-painted", 0xAAC3, 0, 1)
    p.expect_symbol("enemy-overlap-recaptured", "ENEMY_CAPTURE_DIRTY", 1)
    p.commit(0, "drop-a")
    p.expect("a-painted", 0xA9C3, 0, 1)
    p.gate_replay(0, "drop")

    p.action(True)
    p.expect_symbol("held-no-latch", "SKULL_DROP_PENDING", 0)
    # Leave east, then reverse at the first step and return to the same centre.
    p.position(STAGE_CELL, 1, 1)
    p.put("PLAYER_WANT", 3)
    p.call("player_tick")
    p.expect_symbol("reverse-cell", "PLAYER_CELL_X", *STAGE_CELL)
    p.expect_symbol("reverse-grace", "SKULL_SAFE_SLOT", 1)
    p.expect_symbol("reverse-no-death", "DEATH_STATE", 0)

    # A press on the eastward approach stays pending across the gate centre.
    p.action(False)
    p.position(STAGE_CELL, 3, 1)
    p.action(True)
    p.call("player_tick")
    p.expect_symbol("gate-centre", "PLAYER_CELL_X", 5, 2)
    p.expect_symbol("gate-kept-latch", "SKULLS_LEFT", 1, 0, 1)
    p.position((5, 2), 3, 1)
    p.call("player_tick")
    p.expect_slot("latched-next-legal", 1, AFTER_GATE)
    p.expect_symbol("inventory-empty", "SKULLS_LEFT", 0, 2, 0)
    p.action(False)
    p.action(True)
    p.expect_symbol("empty-action-no-latch", "SKULL_DROP_PENDING", 0)

    # Leaving the last grace cell, then returning to the first skull, is lethal.
    p.position((7, 2))
    p.call("skull_tick")
    p.expect_symbol("grace-cleared", "SKULL_SAFE_SLOT", 0)
    p.position(STAGE_CELL)
    p.call("check_entity_pickup")
    p.expect_symbol("lethal-reentry", "DEATH_STATE", 1)
    p.expect("first-skull-removed-on-player-death", p.m["ENTITY_TABLE"], *STAGE_CELL, 0, 0)
    p.expect_slot("second-skull-survived-player-death", 1, AFTER_GATE)

    # Restore slot 0 to verify the enemy's own skull collision path consumes one slot.
    p.write(p.m["ENTITY_TABLE"] + 2, 1)
    p.write(enemy, 0x11, address >> 8, address & 255, 0, *STAGE_CELL, 1, 1)
    p.put("ENEMY_ACTIVE", 1)
    p.commands.append(f"set $x = {enemy:#x}")
    p.call("enemy_skull_test", "enemy-runtime")
    p.expect("enemy-removed-only-hit", p.m["ENTITY_TABLE"], *STAGE_CELL, 0, 0)
    p.expect_slot("enemy-spared-second-skull", 1, AFTER_GATE)
    for owner in (0, 1):
        p.owner(owner)
        p.put("RENDER_FLAGS", 0x08)
        p.call("frame_render_background", "enemy-runtime")
        p.call("skull_render_back")
        p.dump(f"enemy-removed-{owner}", 0x2000, 192 * 160)

    p.fixture(stage=18)
    p.expect_symbol("maximum-stage-quota", "SKULLS_LEFT", 6, 0, 0)
    for owner in (0, 1):
        p.render_stage(owner)
        p.dump(f"full-hud-{owner}", 0x9384, 7 * 160 + 24)


def skull_overlay(background):
    mask = compile_object_masks(ROOT / "assets/arcade/chars.json")[0]
    pens = [(chunk >> shift) & 3 for chunk in mask for shift in (6, 4, 2, 0)]
    result = bytearray(background)
    for pixel, pen in enumerate(pens):
        if pen:
            index, half = divmod(pixel, 2)
            result[index] = (result[index] & (0xF0 if half else 0x0F)) | (6 if half else 0x60)
    return bytes(result)


def check_gate_pixels(folder, tag):
    def read(name):
        return block((folder / f"{tag}-gate-{name}").read_bytes(), 0x2000, 8, 16)
    if read("replay") != skull_overlay(read("clean")):
        raise ValueError(f"{tag} gate replay differs from the native skull mask")


def block(frame, address, width, height):
    offset = address - 0x2000
    return b"".join(frame[offset + row * 160:offset + row * 160 + width]
                    for row in range(height))


def verify_drop(folder, p):
    def data(name):
        return (folder / name).read_bytes()

    reserved = data("fresh-entities")
    if reserved[:8] != bytes(8) or STAGE_CELL in [
            tuple(reserved[i:i + 2]) for i in range(8, len(reserved), 4)]:
        raise ValueError("drop fixture needs empty reservations and an unoccupied gate neighbour")
    for mark in ("dot", "dot-count"):
        if data(f"before-{mark}") != data(f"after-{mark}"):
            raise ValueError(f"drop modified {mark}")
    gate = data("gate-list")
    before = bytes.fromhex("a380b000") + fb_address(STAGE_CELL).to_bytes(2, "big")
    if before not in [gate[5 + 6 * i:11 + 6 * i] for i in range(gate[4])]:
        raise ValueError("gate 0 has no exact dropped-skull replay tuple")
    for owner in ("a", "b"):
        before, after = data(f"stage-{owner}"), data(f"drop-{owner}")
        if block(before, 0x9384, 4, 8) != SKULL_ICON or block(before, 0x9388, 4, 8) != SKULL_ICON:
            raise ValueError(f"owner {owner} did not start with two white skull icons")
        if block(after, 0x9384, 4, 8) != SKULL_ICON or block(after, 0x9388, 20, 8) != bytes(160):
            raise ValueError(f"owner {owner} did not erase exactly the rightmost skull icon")
        for row in (15, 17, 19, 21):
            if block(before, 0x2000 + row * 8 * 160 + 33 * 4, 24, 16) != block(
                    after, 0x2000 + row * 8 * 160 + 33 * 4, 24, 16):
                raise ValueError(f"owner {owner} modified life-marker pixels")
        if block(before, fb_address(STAGE_CELL), 8, 16) == block(after, fb_address(STAGE_CELL), 8, 16):
            raise ValueError(f"owner {owner} did not draw the skull footprint")
    check_gate_pixels(folder, "drop")
    for owner in (0, 1):
        for icon in range(6):
            if block(data(f"full-hud-{owner}"), 0x2000 + icon * 4, 4, 8) != SKULL_ICON:
                raise ValueError(f"owner {owner} did not paint white skull icon {icon + 1}")
        frame = data(f"enemy-removed-{owner}")
        erased = block(frame, fb_address(STAGE_CELL), 8, 16)
        remaining = block(frame, fb_address(AFTER_GATE), 8, 16)
        if erased == skull_overlay(erased) or remaining != skull_overlay(remaining):
            raise ValueError(f"owner {owner} enemy removal did not preserve exactly the other skull")
    active = p.maps["adaptive-active"]
    start_pc = f'{active["adaptive_work"]:04x}'
    # The publication path's RTS immediately precedes the no-work exit.
    end_pc = f'{active["aw_output"] - 1:04x}'
    cycles = []
    ticks = None
    with (folder / "emulator.log").open() as trace:
        for line in trace:
            if line.startswith(start_pc + "|"):
                if ticks is not None:
                    raise ValueError("adaptive worklist restarted before finishing")
                ticks = 16      # CLRA takes two fast CPU cycles
            elif ticks is not None:
                timing = TRACE_ROW_RE.fullmatch(line)
                if timing is None:
                    continue
                delta = int(timing[3])
                if delta < 0 or delta % 8:
                    raise ValueError("invalid fast-cycle measurement")
                ticks += delta
                if timing[1] == end_pc:
                    cycles.append(ticks // 8)
                    ticks = None
    if ticks is not None or len(cycles) != 2:
        raise ValueError(f"expected two complete worklists, observed {cycles}")
    if max(cycles) > 27000:
        raise ValueError(f"complete worklists exceed 27,000 cycles: {cycles}")
    print(f"F25-02 PASS drop, latch, grace, gate tuple, enemy removal, A/B HUD and lives; "
          f"full active worklists {cycles} cycles, maximum {max(cycles)}/27000")

def build_turn_probe(p):
    p.fixture(players=2, stage=2)
    p.position(STAGE_CELL)
    p.action(True)
    p.call("skull_tick")
    p.expect_slot("p1-drop", 0, STAGE_CELL)
    p.position((3, 2))
    p.call("skull_tick")
    p.position(AFTER_GATE)
    p.action(False)
    p.action(True)
    p.call("skull_tick")
    p.expect_slot("p1-drop-second", 1, AFTER_GATE)
    p.position((3, 2))
    p.call("skull_tick")
    p.position(AFTER_GATE)
    p.call("check_entity_pickup")
    p.expect_symbol("p1-skull-death", "DEATH_STATE", 1)
    p.expect("p1-collided-skull-removed", p.m["ENTITY_TABLE"] + 6, 0)
    p.expect_slot("p1-other-drop-kept-after-skull-death", 0, STAGE_CELL)
    p.expect_symbol("p1-inventory-kept", "SKULLS_LEFT", 1, 0, 0)
    p.put("LIVES", 2)
    p.live("p1")
    death(p, 3)
    p.write(PAR4, 0x27)
    p.dump("p1-saved", 0x9800, 665)
    p.write(PAR4, 0x33)

    # A different authored stage quota gives distinct nonzero inventories.
    p.write(0xEB, 2)
    p.put("FRAMES", 0, 16)
    level(p)
    p.expect_symbol("p2-owner", "ACTIVE_PLAYER", 1)
    p.expect_symbol("p2-fresh-inventory", "SKULLS_LEFT", 3, 0, 0)
    p.position(AFTER_GATE)
    p.action(False)
    p.action(True)
    p.call("skull_tick")
    p.expect_slot("p2-drop", 0, AFTER_GATE)
    enemy = p.m["ENEMY_TABLE"]
    address = fb_address(AFTER_GATE)
    p.write(enemy, 0x11, address >> 8, address & 255, 0, *AFTER_GATE, 1, 0)
    p.put("ENEMY_ACTIVE", 1)
    p.put("INITIAL_ENTRY_STATE", 0)
    p.call("enemy_tick")
    p.expect_symbol("p2-enemy-death", "DEATH_STATE", 1)
    p.expect_slot("p2-drop-kept-after-enemy-death", 0, AFTER_GATE)
    p.expect_symbol("p2-inventory-kept", "SKULLS_LEFT", 2, 0, 0)
    p.put("LIVES", 2)
    p.live("p2")
    death(p, 3)
    p.write(PAR4, 0x27)
    p.dump("p2-saved", 0x9B00, 665)
    p.write(PAR4, 0x33)
    level(p)
    p.live("p1-restored")
    p.expect_slot("p1-restored-drop", 0, STAGE_CELL)
    p.dump("p1-restored-gate", 0xB600, 77)
    p.render_stage(0)
    p.gate_replay(0, "restored")
    p.position(STAGE_CELL)
    p.call("check_entity_pickup")
    death(p, 2)
    level(p)
    p.live("p2-restored")
    p.expect_slot("p2-restored-drop", 0, AFTER_GATE)

    # Exercise the Arcade branch with the actual randomized stage entities.
    p.put("MENU_SKULL_MODE", 0)
    p.call("tp_new_session", b=1)
    p.write(0xEB, 1)
    level(p)
    p.expect_symbol("arcade-has-no-inventory", "SKULLS_LEFT", 0)
    p.dump("arcade-live", p.m["ENTITY_TABLE"], 8)
    p.commands.extend([
        f"set {{unsigned char}}{p.m['PLAYER_CELL_X']:#x} = *(unsigned char *)0xa380",
        f"set {{unsigned char}}{p.m['PLAYER_CELL_Y']:#x} = *(unsigned char *)0xa381",
    ])
    p.call("check_entity_pickup")
    p.expect("arcade-first-cleared", 0xA382, 0)
    p.expect("arcade-second-cleared", 0xA386, 0)
    p.expect_symbol("arcade-skull-lethal", "DEATH_STATE", 1)


def verify_turns(folder):
    for player, inventory in (("p1", 1), ("p2", 2)):
        expected = snapshot(folder, player)
        actual = (folder / f"{player}-saved").read_bytes()
        equal_snapshot(actual, expected)
        equal_snapshot(snapshot(folder, f"{player}-restored"), expected)
        if actual[-1] != inventory:
            raise ValueError(f"{player} did not save its inventory")
        try:
            equal_snapshot(actual[:-1], expected)
        except ValueError:
            pass
        else:
            raise ValueError("missing inventory passed snapshot verification")
    restored_gate = (folder / "p1-restored-gate").read_bytes()
    pointer = bytes.fromhex("a380b000") + fb_address(STAGE_CELL).to_bytes(2, "big")
    if pointer not in [restored_gate[5 + 6*i:11 + 6*i] for i in range(restored_gate[4])]:
        raise ValueError("P1 restore did not rebuild the dropped skull gate tuple")
    check_gate_pixels(folder, "restored")
    arcade = (folder / "arcade-live").read_bytes()
    if arcade[2::4] != bytes((1, 1)):
        raise ValueError("Arcade fixture did not begin with two live skulls")
    print("F25-03 PASS 665-byte P1/P2 round trips, both death causes, restored gate tuple, "
          "Arcade clear-all and missing-inventory negative control")


def build_layout_probe(p):
    option = p.maps["options-runtime"]
    helper = p.maps["highscore-helper"]
    p.owner(0)
    p.write(PAR5, 0x24)
    p.write(0xA5, 0)
    p.write(0xA6, helper["PRESENTATION_MAP_OPTIONS"])
    p.write(helper["MENU_PREV"], 8)
    p.write(helper["MENU_SELECT"], 4)
    p.expect_symbol("cold-arcade-default", "MENU_SKULL_MODE", 0)
    p.commands.append("restore blank-fb binary 0x2000")
    p.call("options_paint", "options-runtime")
    p.dump("cart-arcade", 0x2000, 192 * 160)
    p.call("menu_horizontal", "highscore-helper", a=8)
    p.expect_symbol("right-toggles-drop", "MENU_SKULL_MODE", 1)
    p.call("options_paint", "options-runtime")
    p.dump("cart-drop", 0x2000, 192 * 160)
    p.write(helper["MENU_SELECT"], 0)
    p.call("menu_step", "highscore-helper", b=255)
    p.expect("cart-back-wrap", helper["MENU_SELECT"], 6)
    p.call("menu_step", "highscore-helper", b=1)
    p.expect("cart-forward-wrap", helper["MENU_SELECT"], 0)

    p.write(option["DISK_BUILD_FLAG"], 0x5A)
    p.write(helper["MENU_SELECT"], 0)
    p.call("menu_step", "highscore-helper", b=255)
    p.expect("disk-back-wrap", helper["MENU_SELECT"], 7)
    p.call("menu_step", "highscore-helper", b=255)
    p.expect("disk-sound-before-back", helper["MENU_SELECT"], 6)
    p.call("options_paint", "options-runtime")
    p.dump("disk-drop", 0x2000, 192 * 160)
    p.call("menu_enter_option", "highscore-helper")
    p.expect("disk-sound-opens-source", helper["MENU_SELECT"], 8)


def verify_layout(folder, p):
    def tiles(name, row, col, count):
        return block((folder / name).read_bytes(), 0x2000 + row * 1280 + col * 4, count * 4, 8)

    if not any(tiles("cart-arcade", 14, 9, 6)):
        raise ValueError("SKULLS label is missing at row 14, column 9")
    if not any(tiles("cart-arcade", 14, 25, 6)) or not any(tiles("cart-drop", 14, 27, 4)):
        raise ValueError("the right-aligned rule value is blank")
    if tiles("cart-arcade", 14, 25, 6) == tiles("cart-drop", 14, 25, 6):
        raise ValueError("switching the rule did not change the Options value")
    for row, col, width in ((16, 9, 11), (20, 18, 4)):
        if not any(tiles("cart-drop", row, col, width)):
            raise ValueError(f"Options row {row} is blank")

    def require_sound_policy(cart, disk):
        if any(cart) or not any(disk):
            raise ValueError("disk sound row missing or cartridge sound row visible")
    sound = tiles("disk-drop", 18, 9, 5)
    require_sound_policy(tiles("cart-drop", 18, 9, 5), sound)
    try:
        require_sound_policy(sound, sound)
    except ValueError:
        pass
    else:
        raise ValueError("cartridge sound omission negative control was accepted")

    source = (ROOT / "src/shared_text_stage.inc").read_text()
    (folder / "shared_text_stage.inc").write_text(source.replace(
        "\noptions_phase_end\n", "\n        rmb $BF81-*\noptions_phase_end\n", 1))
    source = folder / "options_runtime.s"
    source.write_bytes((ROOT / "src/options_runtime.s").read_bytes())
    result = subprocess.run(
        ["lwasm", "-9", "--format=raw", f"-I{folder}", f"-I{p.build}", f"-I{ROOT / 'src'}",
         f"--output={folder / 'oversized.bin'}", str(source)],
        capture_output=True, text=True, timeout=10,
    )
    if not result.returncode or "Options tail exceeds $BCD0-$BF7F" not in result.stderr:
        raise ValueError("689-byte Options tail did not fail its assembly guard")
    print("F25-01 Options layout PASS both rule values, navigation, Sound routing and negative controls")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("card", choices=("drop", "turns", "layout"))
    parser.add_argument("--build-dir", type=Path, default=Path("build"))
    parser.add_argument("--xroar", default="xroar")
    parser.add_argument("--gdb", default="m6809-gdb")
    args = parser.parse_args()
    deadline = time.monotonic() + 60
    p = SkullProbe(args.build_dir.resolve())
    with tempfile.TemporaryDirectory(prefix=f"ladybug-f25-{args.card}-") as tmp:
        folder = Path(tmp)
        extra = ()
        if args.card == "drop":
            build_drop_probe(p)
            extra = ("-trace-timing", "-trap", f"pc=0x{WORK_CALL + 1:04x}", "-trap-range", "1-2", "-trap-trace",
                     "-trap", f"pc=0x{WORK_CALL + 4:04x}", "-trap-range", "1-2", "-trap-no-trace")
        elif args.card == "turns":
            build_turn_probe(p)
        else:
            (folder / "blank-fb").write_bytes(bytes(192 * 160))
            build_layout_probe(p)
        p.execute(folder, args.xroar, args.gdb, deadline, xroar_args=extra)
        if args.card == "drop":
            verify_drop(folder, p)
        elif args.card == "turns":
            verify_turns(folder)
        else:
            verify_layout(folder, p)


if __name__ == "__main__":
    main()
