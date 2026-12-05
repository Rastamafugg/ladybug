#!/usr/bin/env python3
"""Compile the authored GMC loading screen into ROM spans and bootstrap data."""

from __future__ import annotations

import argparse
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Iterator

from build_screen import (
    BLACK, LIGHT_BLUE, PALETTE, RED, WHITE, char_sheet_code,
    load_chars, pack_tile, parse_csv, recolor, rotate_ccw,
)


FRAMEBUFFER_BASE = 0x2000
ROW_BYTES = 160
RASTER_ROWS = 192
WORD_ROW = 11
WORD_GIDS = (161, 113, 337, 289, 209, 129, 241)
DOT_GID = 290
REGISTERED_MARK = {(4, 29), (4, 30), (5, 29), (5, 30)}


def encode_spans(framebuffer: bytes) -> bytes:
    """Encode big-endian word spans, joining runs separated by one zero word."""
    stream = bytearray()
    for offset in range(0, len(framebuffer), ROW_BYTES):
        row = framebuffer[offset:offset + ROW_BYTES]
        columns = [col for col in range(0, ROW_BYTES, 2) if any(row[col:col + 2])]
        if not columns:
            continue
        begin = previous = columns[0]
        for col in columns[1:] + [ROW_BYTES + 4]:
            if col - previous > 4:
                end = previous + 2
                address = FRAMEBUFFER_BASE + offset + begin
                stream.append((end - begin) // 2)
                stream.extend(address.to_bytes(2, "big"))
                stream.extend(row[begin:end])
                begin = col
            previous = col
    stream.append(0)
    return bytes(stream)


def loading_spans(stream: bytes) -> Iterator[tuple[int, int, int]]:
    """Yield (framebuffer address, stream start, stream end) for valid span data."""
    cursor = 0
    previous_end = FRAMEBUFFER_BASE
    while cursor < len(stream) - 1:
        count = stream[cursor]
        start = cursor + 3
        end = start + count * 2
        address = int.from_bytes(stream[cursor + 1:start], "big")
        offset = address - FRAMEBUFFER_BASE
        if (not count or end >= len(stream) or address < previous_end or offset % 2 or
                offset + count * 2 > ROW_BYTES * RASTER_ROWS or
                offset % ROW_BYTES + count * 2 > ROW_BYTES):
            raise ValueError("loading stream has an out-of-bounds or overlapping span")
        yield address, start, end
        cursor = end
        previous_end = address + count * 2
    if cursor == 0 or stream[cursor:] != b"\0":
        raise ValueError("loading stream must contain spans followed by one zero byte")


def compile_loading(tmx: Path, chars_path: Path) -> tuple[bytes, bytes]:
    root = ET.parse(tmx).getroot()
    if (root.get("width"), root.get("height"), root.get("tilewidth"),
            root.get("tileheight")) != ("40", "24", "8", "8"):
        raise ValueError("loading TMX must be a 40×24 map of 8×8 tiles")
    tileset = root.find("tileset")
    if tileset is None or tileset.attrib != {"firstgid": "1", "source": "chars_raw2bpp.tsx"}:
        raise ValueError("loading TMX must use the raw character tileset")

    layers = {layer.get("name"): parse_csv(layer.find("data"), layer.get("name"))
              for layer in root.findall("layer")}
    if layers["Background"] != [8] * 960:
        raise ValueError("loading screen background must be uniformly black")

    chars = load_chars(chars_path)

    def glyph(gid: int, colour: int) -> bytes:
        code = char_sheet_code(*divmod(gid - 1, 16))
        return pack_tile(recolor(rotate_ccw(chars[code]), (BLACK, colour, colour, colour)))

    text = layers["Loading Text"]
    word_start = WORD_ROW * 40 + 16
    if tuple(text[word_start:word_start + 7]) != WORD_GIDS or any(text[word_start + 7:]):
        raise ValueError("LOADING must use the authored glyphs at row 11, columns 16–22")
    logo = {divmod(i, 40) for i, gid in enumerate(text[:word_start]) if gid}
    if len(logo) != 67 or not REGISTERED_MARK <= logo or any(y >= WORD_ROW for y, _ in logo):
        raise ValueError("Loading Text must contain 67 logo cells above LOADING")
    dots = [(i, gid) for i, gid in enumerate(layers["Loading Animation"]) if gid]
    if dots != [(12 * 40 + col, DOT_GID) for col in range(16, 23)]:
        raise ValueError("Loading Animation must contain seven dots below LOADING")
    dot = glyph(DOT_GID, WHITE)
    offsets = (21, 25)
    if [(i, value) for i, value in enumerate(dot) if value] != [(i, 0x66) for i in offsets]:
        raise ValueError("loading dot must occupy one white byte on each of two rows")

    framebuffer = bytearray(ROW_BYTES * RASTER_ROWS)
    for cell, gid in enumerate(text):
        if not gid:
            continue
        y, x = divmod(cell, 40)
        colour = WHITE if y == WORD_ROW else LIGHT_BLUE
        if (y, x) in REGISTERED_MARK:
            colour = RED
        tile = glyph(gid, colour)
        for row in range(8):
            dst = (y * 8 + row) * ROW_BYTES + x * 4
            framebuffer[dst:dst + 4] = tile[row * 4:row * 4 + 4]
    return encode_spans(framebuffer), bytes(dot[i] for i in offsets) + bytes(PALETTE)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tmx", type=Path)
    parser.add_argument("chars", type=Path)
    parser.add_argument("spans_output", type=Path)
    parser.add_argument("bootstrap_output", type=Path)
    args = parser.parse_args()
    spans, bootstrap = compile_loading(args.tmx, args.chars)
    args.spans_output.write_bytes(spans)
    args.bootstrap_output.write_bytes(bootstrap)


if __name__ == "__main__":
    main()
