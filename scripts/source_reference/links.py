"""Stable IDs and links for generated and semantic documentation."""

from __future__ import annotations

import re
from html import escape
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import quote, unquote, urlsplit, urlunsplit


def slug(value: str) -> str:
    result = re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")
    return result or "item"


def module_page(module_id: str) -> str:
    return f"module-{slug(module_id)}.html"


def source_line_id(path: str, line: int) -> str:
    return f"line-{slug(path)}-{line}"


def symbol_id(module_id: str, name: str) -> str:
    # The assembler distinguishes names by case. Keep it in the fragment
    # so a constant and a routine with otherwise identical names can coexist.
    return f"symbol-{slug(module_id)}-{name.replace('_', '-')}"


def routine_id(module_id: str, name: str) -> str:
    return f"routine-{slug(module_id)}-{name.replace('_', '-')}"


def header_id(path: str, line: int) -> str:
    return f"header-{slug(path)}-{line}"


URL_ATTRIBUTES = frozenset({
    "href", "src", "action", "formaction", "poster", "data", "cite", "background",
    "longdesc", "manifest", "profile", "usemap", "xlink:href", "codebase",
})
URL_LIST_ATTRIBUTES = frozenset({"ping", "archive"})
SRCSET_ATTRIBUTES = frozenset({"srcset", "imagesrcset"})
DRIVE_RE = re.compile(r"^[A-Za-z]:")


def srcset_urls(value: str):
    # The URL token may include commas, notably in data URLs. A trailing
    # comma or a comma after a density/width descriptor separates candidates.
    while value := value.lstrip(" ,\t\r\n\f"):
        match = re.match(r"\S+", value)
        token = match[0]
        yield token.rstrip(",")
        value = value[match.end():]
        if not token.endswith(","):
            value = value.partition(",")[2]


def document_urls(tag: str, attrs: list[tuple[str, str | None]]):
    for name, value in attrs:
        if value is None:
            continue
        if name in URL_ATTRIBUTES and (name != "data" or tag == "object"):
            yield value
        elif name in SRCSET_ATTRIBUTES:
            yield from srcset_urls(value)
        elif name in URL_LIST_ATTRIBUTES:
            yield from value.split()
    values = dict(attrs)
    if tag == "meta" and (values.get("http-equiv") or "").lower() == "refresh":
        match = re.search(r";\s*url\s*=\s*(.*)", values.get("content") or "", re.I)
        if match:
            yield match[1].strip().strip("\"'")


class _RemapHTML(HTMLParser):
    """Rewrite URL attributes of copied pages, preserving the authored HTML."""

    def __init__(self, text, remap):
        super().__init__(convert_charrefs=False)
        self.remap = remap
        self.edits = []
        self.offsets = [0]
        for line in text.splitlines(keepends=True):
            self.offsets.append(self.offsets[-1] + len(line))
        self.feed(text)
        self.close()

    def handle_starttag(self, tag, attrs):
        if not any(key in URL_ATTRIBUTES for key, _ in attrs):
            return
        rewritten = []
        changed = False
        for name, value in attrs:
            new = self.remap(value) if value is not None and name in URL_ATTRIBUTES else value
            changed |= new != value
            if new is None and value is not None:
                continue
            rewritten.append(name if new is None else f'{name}="{escape(new, quote=True)}"')
        if changed:
            raw = self.get_starttag_text()
            line, column = self.getpos()
            begin = self.offsets[line - 1] + column
            ending = " />" if raw.endswith("/>") else ">"
            self.edits.append((begin, begin + len(raw), " ".join([f"<{tag}", *rewritten]) + ending))

    handle_startendtag = handle_starttag


def remap_release_html(text: str, source: Path, target: Path, mappings: dict[Path, str]) -> str:
    """Translate known wiki/repository crossings to bundle-relative URLs."""
    import posixpath

    def remap(value):
        parts = urlsplit(value)
        if not parts.path or parts.scheme or parts.netloc or parts.path.startswith("/"):
            return value
        canonical = (source.parent / unquote(parts.path)).resolve()
        mapped = mappings.get(canonical)
        if mapped is None:
            return value
        if not mapped:
            return None
        path, _, destination_fragment = mapped.partition("#")
        relative = quote(posixpath.relpath(path, target.parent.as_posix()))
        return urlunsplit(("", "", relative, parts.query, parts.fragment or destination_fragment))

    changes = _RemapHTML(text, remap).edits
    for start, end, replacement in reversed(changes):
        text = text[:start] + replacement + text[end:]
    return text
