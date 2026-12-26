"""Read authored assembly files and resolve their static include trees."""

from __future__ import annotations

import hashlib
import re
from pathlib import Path

from .model import HeaderKind, SecondaryEntry, SourceFile, SourceHeader, SourceLine


INCLUDE_RE = re.compile(r'^\s*include\s+["\']([^"\']+)["\']', re.IGNORECASE)
LABEL = r"[A-Za-z_][A-Za-z0-9_.]*"
LABEL_RE = re.compile(rf"^({LABEL}):?(?=\s|$)")
SLUG_RE = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
HEADER_OPENERS = {f"; === {kind.value} ===": kind for kind in HeaderKind}
HEADER_END = "; === End ==="
LEGACY_MARKER = "; DOC-002 source-contract mirror"
COMMON_FIELDS = ("Name", "Type", "Category", "Summary", "Deep dive", "Reads",
                 "Writes", "Side effects", "Invariants")
ROUTINE_FIELDS = ("Arguments", "Returns", "Clobbers", "Other entry points")
FIELD_RE = re.compile(r"^; ([A-Za-z][A-Za-z ]*):(?: (.*))?$")
CONTINUATION_RE = re.compile(r"^; {3}(\S.*)$")
CONDITIONAL_RE = re.compile(
    r"^\s*(if|ifeq|ifne|iflt|ifle|ifgt|ifge|ifdef|ifndef|ifp1|ifp2|else|endc|endif)(?=\s|$)",
    re.IGNORECASE,
)


class SourceParseError(ValueError):
    """Raised when a configured source or include cannot be resolved."""


def statement(text: str) -> tuple[str, str]:
    """Split an assembler statement and its semicolon comment."""
    # Quoted operands (including FCC strings) can contain literal semicolons.
    match = re.match(r"""(?:[^;"']|"[^"]*"|'[^']*')*""", text)
    end = match.end()
    if end < len(text) and text[end] != ";":
        end = text.find(";", end)
        if end == -1:
            return text, ""
    return text[:end], text[end:]


def label_name(code: str) -> str | None:
    match = LABEL_RE.match(code)
    return match[1] if match else None


def parse_headers(lines: tuple[SourceLine, ...], *, strict: bool = True) -> tuple[SourceHeader, ...]:
    headers = []
    start = end = None
    fields: dict[str, list[str]] = {}
    key = None

    def fail(line: SourceLine, message: str) -> None:
        raise SourceParseError(f"{line.file}:{line.number}: {message}")

    for line in lines:
        if start and line.file != start.file:
            fail(start, "unterminated header" if end is None else "header has no definition")
        text = line.text
        if strict and text.lstrip().startswith(LEGACY_MARKER):
            fail(line, "legacy source-contract mirror")
        opener = HEADER_OPENERS.get(text)
        if opener:
            if start:
                fail(line, "nested header" if end is None else "previous header has no definition")
            start, kind, fields, key = line, opener, {}, None
            continue
        if text == HEADER_END:
            if start is None or end is not None:
                fail(line, "unmatched header end")
            end = line
            continue
        if start is None:
            continue
        if end is None:
            match = FIELD_RE.fullmatch(text)
            if match:
                key, value = match.groups()
                allowed = COMMON_FIELDS + (ROUTINE_FIELDS if kind is HeaderKind.SUBROUTINE else ())
                if key not in allowed:
                    fail(line, f"unknown header field {key}")
                if key in fields:
                    fail(line, f"repeated header field {key}")
                fields[key] = [value.strip()] if value and value.strip() else []
            elif key and (continuation := CONTINUATION_RE.fullmatch(text)):
                fields[key].append(continuation[1].rstrip())
            else:
                fail(line, "invalid header field or continuation")
            continue

        code = statement(text)[0]
        if not code.strip():
            continue
        required = COMMON_FIELDS + (ROUTINE_FIELDS if kind is HeaderKind.SUBROUTINE else ())
        for field in required:
            if not fields.get(field):
                fail(start, f"missing required header field {field}")
            if "None" in fields[field] and fields[field] != ["None"]:
                fail(start, f"None must stand alone in {field}")
        values = {field: "\n".join(value) for field, value in fields.items()}
        name = values["Name"]
        if (not re.fullmatch(LABEL, name) or CONDITIONAL_RE.match(code)
                or label_name(code) != name):
            fail(line, f"header Name {name!r} does not bind to the next statement in its conditional arm")
        if values["Type"] != kind.value:
            fail(start, f"header Type must be {kind.value}")
        if not SLUG_RE.fullmatch(values["Category"]):
            fail(start, "invalid header Category")
        deep_dives = () if values["Deep dive"] == "None" else tuple(
            slug.strip() for slug in values["Deep dive"].split(",")
        )
        if any(not SLUG_RE.fullmatch(slug) for slug in deep_dives):
            fail(start, "invalid Deep dive slug")
        entries = []
        entry_lines = fields.get("Other entry points", ["None"])
        if entry_lines != ["None"]:
            for entry in entry_lines:
                parsed = re.fullmatch(rf"({LABEL}) - (\S.*)", entry)
                if not parsed or parsed[1] in {name, *(item.name for item in entries)}:
                    fail(start, f"invalid or repeated secondary entry {entry!r}")
                entries.append(SecondaryEntry(*parsed.groups()))
        headers.append(SourceHeader(kind, name, start.file, start.number, end.number,
                                    line.number, tuple(values.items()), deep_dives, tuple(entries)))
        start = end = None
    if start:
        fail(start, "unterminated header" if end is None else "header has no definition")
    return tuple(headers)


def _canonical(path: Path, source_root: Path, artifact_root: Path) -> str:
    path = path.resolve()
    for prefix, label in ((source_root.resolve(), ""), (artifact_root.resolve(), "build")):
        try:
            relative = path.relative_to(prefix)
        except ValueError:
            continue
        value = relative.as_posix()
        return f"{label}/{value}" if label else value
    return path.as_posix()


def _resolve_include(name: str, parent: Path, include_dirs: tuple[Path, ...]) -> Path:
    candidates = (parent, *include_dirs)
    for directory in candidates:
        candidate = (directory / name).resolve()
        if candidate.is_file():
            return candidate
    raise SourceParseError(f"unresolved include {name!r} from {parent}")


def read_source_tree(
    top_level: Path,
    source_root: Path,
    artifact_root: Path,
    include_dirs: tuple[Path, ...] = (),
) -> tuple[tuple[SourceFile, ...], tuple[SourceLine, ...]]:
    """Return every source file and line reachable through quoted includes."""

    search_dirs = tuple(path.resolve() for path in include_dirs)
    pending = [top_level.resolve()]
    visited: set[Path] = set()
    files: list[SourceFile] = []
    lines: list[SourceLine] = []

    while pending:
        path = pending.pop()
        if path in visited:
            continue
        if not path.is_file():
            raise SourceParseError(f"source file does not exist: {path}")
        visited.add(path)
        raw = path.read_bytes()
        canonical = _canonical(path, source_root, artifact_root)
        files.append(
            SourceFile(
                path=canonical,
                absolute_path=str(path),
                sha256=hashlib.sha256(raw).hexdigest(),
            )
        )
        text = raw.decode("utf-8")
        for number, value in enumerate(text.splitlines(), 1):
            lines.append(SourceLine(file=canonical, number=number, text=value))
            match = INCLUDE_RE.match(value)
            if match:
                pending.append(_resolve_include(match.group(1), path.parent, search_dirs))

    files.sort(key=lambda item: item.path)
    lines.sort(key=lambda item: (item.file, item.number))
    return tuple(files), tuple(lines)
