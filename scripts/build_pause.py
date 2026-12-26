#!/usr/bin/env python3
"""Compile authored pause borders and shared-font glyph indices from TMX."""
import sys
import re
from pathlib import Path
import xml.etree.ElementTree as ET
from build_screen import char_sheet_code, load_chars, parse_csv, rotate_ccw
from build_presentation import raw_char_code, transform, GID_MASK, FLIP_H, FLIP_V, FLIP_D


def pause_text_masks(tmx, chars_path):
    """Read the authored orientation, independently of runtime character codes."""
    root = ET.parse(tmx).getroot()
    cells = parse_csv(root.find("layer[@name='Pause Menu']/data"), 'Pause Menu')
    chars = load_chars(chars_path)
    result = {}
    for label, row, width in (('paused', 10, 6), ('resume', 12, 6), ('quit', 14, 4)):
        masks = []
        for col in range(17, 17 + width):
            gid = cells[row * 40 + col]
            if gid & FLIP_D:
                raise ValueError('diagonal pause text is unsupported')
            code = raw_char_code(root, Path(tmx), gid & GID_MASK)
            rows = transform(rotate_ccw(chars[code]), bool(gid & FLIP_H), bool(gid & FLIP_V))
            masks.append(bytes(sum(bool(v) << (7-x) for x, v in enumerate(r)) for r in rows))
        result[label] = masks
    return result


def compile_pause(tmx, chars_path):
    root = ET.parse(tmx).getroot()
    layer = next(x for x in root.findall('layer') if x.get('name') == 'Pause Menu')
    cells = parse_csv(layer.find('data'), 'Pause Menu')
    gids = (275, 211, 259, 163, 227, 243)
    chars = load_chars(chars_path)
    masks = []
    for gid in gids:
        rows = rotate_ccw(chars[char_sheet_code(*divmod(gid - 1, 16))])
        masks.extend(sum((value == 2) << (7 - x) for x, value in enumerate(row))
                     for row in rows)
    border = []
    for row in range(9, 16):
        for col in range(15, 25):
            if row in (9, 15) or col in (15, 24):
                border.append(gids.index(cells[row * 40 + col]))
            else:
                border.append(255)
    return bytes(masks), bytes(border)


if __name__ == '__main__':
    masks, border = compile_pause(Path(sys.argv[1]), Path(sys.argv[2]))
    def emit(label, data):
        return label + '\n' + ''.join('        fcb ' + ','.join(f'${x:02X}' for x in data[i:i+16]) + '\n'
                                     for i in range(0, len(data), 16))
    shared = (Path(sys.argv[3]).parent / 'ladybug_shared_text.inc').read_text()
    font_data = shared.split('\nfont\n', 1)[1].split('\ncolour_lut\n', 1)[0]
    values = bytes(int(v) for line in font_data.splitlines() if 'fcb' in line
                   for v in re.findall(r'\d+', line.split('fcb', 1)[1]))
    font = [values[i:i+8] for i in range(0, len(values), 8)]
    text = ''.join(emit('pause_text_' + label, [font.index(mask) for mask in rows] + [255])
                   for label, rows in pause_text_masks(Path(sys.argv[1]), Path(sys.argv[2])).items())
    Path(sys.argv[3]).write_text(emit('pause_border_masks', masks) + emit('pause_border_cells', border) + text)
