"""Parse lwasm listings into source-line and emitted-byte relationships."""

from __future__ import annotations

import re
from dataclasses import replace
from pathlib import Path

from .model import EmittedSpan, ListingDefinition, SourceFile, SourceLine
from .source_parser import CONDITIONAL_RE, label_name, statement


SOURCE_MARKER_RE = re.compile(r"\(([^)]+)\):(\d{5,})\s(.*)$")
ADDRESS_PREFIX_RE = re.compile(r"^([0-9A-Fa-f]{4})[. ]\s*([0-9A-Fa-f]{2,16})?\s*$")
EQU_PREFIX_RE = re.compile(r"^ {5}([0-9A-Fa-f]{4})\s*$")
CONTINUATION_RE = re.compile(r"^\s{5}([0-9A-Fa-f]{2,16})\s*$")


class ListingParseError(ValueError):
    """Raised for an unsupported or ambiguous listing construct."""


def _resolve_display_path(display: str, source_files: tuple[SourceFile, ...]) -> str:
    suffix = display.strip().replace("\\", "/").lower()
    parts = [part for part in suffix.split("/") if part]
    relative_suffixes = {suffix}
    for root_name in ("src", "build"):
        if root_name in parts:
            relative_suffixes.add("/".join(parts[parts.index(root_name):]))
    if len(parts) >= 2:
        relative_suffixes.add("/".join(parts[-2:]))
    matches = [
        item.path
        for item in source_files
        if any(
            item.absolute_path.replace("\\", "/").lower().endswith(value)
            or item.path.lower().endswith(value)
            for value in relative_suffixes
        )
    ]
    unique = sorted(set(matches))
    if len(unique) != 1:
        raise ListingParseError(
            f"listing path {display!r} resolves to {len(unique)} source files: {unique}"
        )
    return unique[0]


def parse_listing(
    path: Path, module: str, source_files: tuple[SourceFile, ...],
    source_lines: tuple[SourceLine, ...],
) -> tuple[tuple[EmittedSpan, ...], tuple[ListingDefinition, ...]]:
    spans: list[EmittedSpan] = []
    definitions: list[ListingDefinition] = []
    definition_arms = []
    arms = []
    visited_arms = {}
    paths: dict[str, str] = {}
    authored = {(line.file, line.number): statement(line.text)[0] for line in source_lines}
    last_index: int | None = None

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        marker = SOURCE_MARKER_RE.search(raw_line)
        if marker:
            prefix = raw_line[: marker.start()]
            address = ADDRESS_PREFIX_RE.match(prefix)
            equ = EQU_PREFIX_RE.match(prefix)
            last_index = None
            display, number, listing_text = marker.groups()
            if display not in paths:
                paths[display] = _resolve_display_path(display, source_files)
            file, line = paths[display], int(number)
            code = authored.get((file, line), "")
            conditional = CONDITIONAL_RE.match(code)
            if conditional:
                operation = conditional[1].lower()
                if operation == "else" and arms:
                    arms[-1] = (arms[-1][0], True)
                elif operation in {"endc", "endif"}:
                    if arms:
                        arms.pop()
                else:
                    arms.append(((file, line), False))
            if not address and not equ:
                continue
            listed_code = statement(listing_text)[0]
            name = label_name(code)
            data = bytes.fromhex(address[2]) if address and address[2] else b""
            value = int((address or equ)[1], 16)
            if data or equ:
                for key, alternate in arms:
                    visited_arms.setdefault(key, set()).add(alternate)
            if name:
                # lwasm aligns the displayed source in its own columns, but
                # the leading token still identifies the definition.
                if listed_code.split()[:1] != code.split()[:1]:
                    raise ListingParseError(f"{file}:{line}: listing definition disagrees with source")
                definitions.append(ListingDefinition(name, file, line, value, bool(data or equ)))
                definition_arms.append(tuple(arms))
            if not data:
                continue
            spans.append(
                EmittedSpan(
                    module=module,
                    file=file,
                    line=line,
                    assembled_address=value,
                    data=data,
                )
            )
            last_index = len(spans) - 1
            continue

        continuation = CONTINUATION_RE.match(raw_line)
        if continuation and last_index is not None:
            previous = spans[last_index]
            spans[last_index] = EmittedSpan(
                module=previous.module,
                file=previous.file,
                line=previous.line,
                assembled_address=previous.assembled_address,
                data=previous.data + bytes.fromhex(continuation.group(1)),
            )
            continue
        last_index = None

    if not spans:
        raise ListingParseError(f"no emitted source lines found in {path}")
    definitions = tuple(
        replace(row, inactive=any(key in visited_arms and alternate not in visited_arms[key]
                                  for key, alternate in row_arms))
        for row, row_arms in zip(definitions, definition_arms)
    )
    return tuple(spans), definitions


def active_definitions(symbols, definitions):
    """Join map values to listing rows and exclude proven inactive arms.

    lwasm can display the current program counter on skipped label rows.
    Emitted bytes and evaluated equates prove which conditional arms ran.
    """
    candidates = {}
    for row in definitions:
        if not row.inactive:
            key = (row.name, row.address)
            candidates.setdefault(key, {})[(row.file, row.line)] = row

    selected = {}
    for symbol in symbols:
        rows = list(candidates.get((symbol.name, symbol.assembled_address), {}).values())
        certain = [row for row in rows if row.proven_active]
        if certain:
            rows = certain
        if len(rows) > 1:
            locations = ", ".join(f"{row.file}:{row.line}" for row in rows)
            raise ListingParseError(f"{symbol.module}:{symbol.name}: ambiguous active definitions: {locations}")
        if rows:
            selected[symbol.name] = rows[0]
    return selected
