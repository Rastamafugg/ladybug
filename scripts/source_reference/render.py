"""Render disposable source-reference HTML and its revision manifest."""

from __future__ import annotations

import html
import json
import os
import re
import shutil
from dataclasses import replace
from pathlib import Path
from urllib.parse import quote

from .coverage import CoverageResult
from .links import header_id, module_page, remap_release_html, routine_id, source_line_id, symbol_id
from .model import HeaderKind, ModuleReference, ProjectReference
from .source_parser import label_name, statement


TOKEN_RE = re.compile(r"(?<![\w$.])[A-Za-z_][A-Za-z0-9_.]*")
MNEMONICS = {
    "abx", "adca", "adcb", "adda", "addb", "addd", "anda", "andb", "andcc",
    "asl", "asla", "aslb", "asr", "asra", "asrb", "bcc", "bcs", "beq", "bge",
    "bgt", "bhi", "bhs", "bita", "bitb", "ble", "blo", "bls", "blt", "bmi",
    "bne", "bpl", "bra", "brn", "bsr", "bvc", "bvs", "clr", "clra", "clrb",
    "cmpa", "cmpb", "cmpd", "cmps", "cmpu", "cmpx", "cmpy", "com", "coma",
    "comb", "cwai", "daa", "dec", "deca", "decb", "eora", "eorb", "exg",
    "inc", "inca", "incb", "jmp", "jsr", "lbcc", "lbcs", "lbeq", "lbge",
    "lbgt", "lbhi", "lbhs", "lble", "lblo", "lbls", "lblt", "lbmi", "lbne",
    "lbpl", "lbra", "lbrn", "lbsr", "lbvc", "lbvs", "lda", "ldb", "ldd",
    "lds", "ldu", "ldx", "ldy", "leas", "leau", "leax", "leay", "lsl",
    "lsla", "lslb", "lsr", "lsra", "lsrb", "mul", "neg", "nega", "negb",
    "nop", "ora", "orb", "orcc", "pshs", "pshu", "puls", "pulu", "rol",
    "rola", "rolb", "ror", "rora", "rorb", "rti", "rts", "sbca", "sbcb",
    "sex", "sta", "stb", "std", "sts", "stu", "stx", "sty", "suba", "subb",
    "subd", "swi", "swi2", "swi3", "sync", "tfr", "tst", "tsta", "tstb",
}
MNEMONIC_PAGES = {
    "asla": "asl", "aslb": "asl", "lsl": "asl", "lsla": "asl", "lslb": "asl",
    "asra": "asr", "asrb": "asr", "bhs": "bcc", "blo": "bcs", "clra": "clr",
    "clrb": "clr", "coma": "com", "comb": "com", "deca": "dec", "decb": "dec",
    "inca": "inc", "incb": "inc", "lbhs": "lbcc", "lblo": "lbcs", "lsra": "lsr",
    "lsrb": "lsr", "nega": "neg", "negb": "neg", "rola": "rol", "rolb": "rol",
    "rora": "ror", "rorb": "ror", "swi2": "swi", "swi3": "swi", "tsta": "tst",
    "tstb": "tst",
}


def _page(title: str, body: str, *, publish: bool = False) -> str:
    stylesheet = '<link rel="stylesheet" href="shared/css/wiki.css">' if publish else ""
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>{html.escape(title)}</title>
  {stylesheet}
  <style>
    body {{ font-family: system-ui, sans-serif; margin: 1.5rem; color: #202124; }}
    nav a {{ margin-right: 1rem; }}
    table {{ border-collapse: collapse; width: 100%; }}
    th, td {{ border-bottom: 1px solid #ddd; padding: .25rem .4rem; text-align: left; vertical-align: top; }}
    code, pre {{ font-family: ui-monospace, SFMono-Regular, Consolas, monospace; }}
    .fail {{ color: #a40000; }} .pass {{ color: #116611; }} .muted {{ color: #666; }}
    .source-code {{ white-space: pre-wrap; overflow-wrap: anywhere; }}
    .source-comment {{ color: #405b46; }}
    .source-header {{ border-left: .25rem solid #406550; padding: .6rem 1rem; background: #f4f8f4; margin: .5rem 0; }}
    .source-header dt {{ font-weight: 600; }}
    .source-header dd {{ white-space: pre-line; margin: 0 0 .45rem; }}
  </style>
</head>
<body>
<nav><a href="index.html">Project</a><a href="addresses.html">Addresses</a><a href="symbols.html">Symbols</a><a href="routines.html">Routines</a><a href="sources.html">Sources</a>{'<a href="ownership.html">Ownership</a>' if publish else ''}</nav>
{body}
</body>
</html>
"""


def _write(path: Path, value: str) -> None:
    path.write_text(value, encoding="utf-8")


def _instruction_link(project: ProjectReference, source_text: str) -> str | None:
    if not project.instruction_reference:
        return None
    opcode = _opcode(statement(source_text)[0])
    mnemonic = opcode[0].lower() if opcode else ""
    if mnemonic not in MNEMONICS:
        return None
    return project.instruction_reference.replace(
        "{mnemonic}", MNEMONIC_PAGES.get(mnemonic, mnemonic)
    )


def _opcode(code: str):
    offset = len(code.split(None, 1)[0]) if label_name(code) else 0
    return TOKEN_RE.search(code, offset)


def _annotated_code(text, instruction, symbol_links):
    code, comment = statement(text)
    if not code.strip() and comment:
        return f'<span class="source-comment">{html.escape(comment)}</span>'
    opcode = _opcode(code)
    parts = []
    previous = 0
    for token in TOKEN_RE.finditer(code):
        parts.append(html.escape(code[previous:token.start()]))
        href = (instruction if opcode and token.span() == opcode.span()
                else symbol_links.get(token[0]) if not opcode or token.start() >= opcode.end()
                else None)
        value = html.escape(token[0])
        parts.append(f'<a href="{html.escape(href, quote=True)}">{value}</a>' if href else value)
        previous = token.end()
    parts.append(html.escape(code[previous:]))
    if comment:
        parts.append(f'<span class="source-comment">{html.escape(comment)}</span>')
    return "".join(parts)


def _header_card(header, deep_dive_reference, active, symbol_links):
    fields = dict(header.fields)
    fields.pop("Name")
    fields.pop("Type")
    category = fields.pop("Category")
    summary = fields.pop("Summary")
    details = []
    for name, value in fields.items():
        content = html.escape(value)
        if name == "Deep dive" and header.deep_dives:
            content = ", ".join(
                f'<a href="{html.escape(deep_dive_reference.format(slug=slug), quote=True)}">{html.escape(slug)}</a>'
                for slug in header.deep_dives
            )
        if name == "Other entry points" and active and header.secondary_entries:
            content = "\n".join(
                f'<a href="{html.escape(symbol_links[entry.name], quote=True)}">{html.escape(entry.name)}</a>'
                f" &mdash; {html.escape(entry.contract)}"
                for entry in header.secondary_entries
            )
        details.append(f"<dt>{html.escape(name)}</dt><dd>{content}</dd>")
    return (
        f'<section class="source-header" id="{header_id(header.file, header.start)}">'
        f'<h3>{header.kind.value} <code>{html.escape(header.name)}</code></h3>'
        f'<p class="muted">{html.escape(category)}{" · inactive in this module" if not active else ""}</p>'
        f'<p>{html.escape(summary)}</p><dl>{"".join(details)}</dl></section>'
    )


def _module_body(project: ProjectReference, module: ModuleReference, *,
                 publish=False, symbol_links=None, ownership_links=None) -> str:
    symbol_links = symbol_links or {}
    ownership_links = ownership_links or {}
    active_headers = set(module.active_headers)
    header_by_line = {(header.file, header.start): header for header in module.headers}
    header_fields = {(header.file, number) for header in module.headers
                     for number in range(header.start, header.end + 1)}
    cards_by_symbol = {header.name: header for header in active_headers}
    cards_by_symbol.update((entry.name, header) for header in active_headers for entry in header.secondary_entries)
    spans = {(span.file, span.line): span for span in module.emitted_spans}
    symbols_by_line: dict[tuple[str, int], list[str]] = {}
    symbol_addresses_by_line: dict[tuple[str, int], list[int]] = {}
    for symbol in module.symbols:
        if symbol.file is not None and symbol.line is not None:
            symbols_by_line.setdefault((symbol.file, symbol.line), []).append(symbol.name)
            symbol_addresses_by_line.setdefault((symbol.file, symbol.line), []).append(
                symbol.assembled_address
            )
    memory_by_line: dict[tuple[str, int], list] = {}
    for reference in module.memory_references:
        memory_by_line.setdefault((reference.source_file, reference.source_line), []).append(reference)
    routines = {routine.name: routine for routine in module.routines}
    blocks = {block.name: block for block in module.basic_blocks}
    owner_starts: dict[str, list[tuple[int, int, str]]] = {}
    for symbol in module.symbols:
        if symbol.file is None or symbol.line is None:
            continue
        if symbol.name in routines:
            priority = 2
            owner = html.escape(symbol.name)
        elif symbol.name in blocks:
            priority = 1
            declared_owner = blocks[symbol.name].routine
            owner = (
                f"{html.escape(declared_owner)} / {html.escape(symbol.name)}"
                if declared_owner else f"[block] / {html.escape(symbol.name)}"
            )
        else:
            continue
        owner_starts.setdefault(symbol.file, []).append((symbol.line, priority, owner))
    for values in owner_starts.values():
        values.sort(key=lambda item: (item[0], item[1]))
    rows: list[str] = []
    for line in module.source_lines:
        location = (line.file, line.number)
        header = header_by_line.get(location)
        if header:
            card = _header_card(header, project.deep_dive_reference, header in active_headers, symbol_links)
            if publish:
                rows.append(f'<tr id="{source_line_id(line.file, line.number)}"><td colspan="8">{card}</td></tr>')
                continue
            rows.append(f'<tr><td colspan="8">{card}</td></tr>')
        span = spans.get((line.file, line.number))
        symbol_addresses = symbol_addresses_by_line.get((line.file, line.number), [])
        address = (
            f"${span.assembled_address:04X}" if span
            else f"${symbol_addresses[0]:04X}" if symbol_addresses
            else ""
        )
        data = span.data.hex().upper() if span else "non-emitting"
        line_labels = []
        for name in symbols_by_line.get(location, []):
            line_labels.append(f'<span id="{symbol_id(module.id, name)}">{html.escape(name)}</span>')
            if name in ownership_links:
                line_labels.append(f'<a href="{ownership_links[name]}">ownership</a>')
        instruction = _instruction_link(project, line.text)
        instruction_cell = (
            f'<a href="{html.escape(instruction, quote=True)}">instruction</a>'
            if instruction
            else ""
        )
        owner = next(
            (value for start, _priority, value in reversed(owner_starts.get(line.file, [])) if start <= line.number),
            f"[block] / {html.escape(module.id)}-entry",
        )
        memory = " ".join(_memory_link(item, symbol_links, publish)
                          for item in memory_by_line.get(location, []))
        if publish and location in header_fields:
            rows.append(f'<tr id="{source_line_id(line.file, line.number)}" hidden><td colspan="8"></td></tr>')
            continue
        source_text = _annotated_code(line.text, instruction, symbol_links)
        if publish and not statement(line.text)[0].strip() and line.text.strip():
            rows.append(f'<tr id="{source_line_id(line.file, line.number)}">'
                        f'<td><code>{html.escape(line.file)}:{line.number}</code></td>'
                        f'<td colspan="7">{source_text}</td></tr>')
            continue
        rows.append(
            f'<tr id="{source_line_id(line.file, line.number)}">'
            f"<td><code>{html.escape(line.file)}:{line.number}</code></td>"
            f"<td><code>{address}</code></td><td><code>{data}</code></td>"
            f"<td>{' '.join(line_labels)}</td><td>{owner}</td><td>{memory}</td><td><code class=\"source-code\">{source_text}</code></td>"
            f"<td>{instruction_cell}</td></tr>"
        )
    routine_items = []
    for routine in module.routines:
        header = cards_by_symbol.get(routine.name)
        semantic = (
            f'<a href="#{header_id(header.file, header.start)}">contract</a>'
            if header
            else '<span class="fail">missing contract</span>'
        )
        if not publish and routine.semantic_id:
            semantic += f' · <a href="{html.escape(routine.semantic_id, quote=True)}">semantic reference</a>'
        routine_items.append(
            f'<li id="{routine_id(module.id, routine.name)}"><code>{html.escape(routine.name)}</code> '
            f"{semantic}; reasons: {html.escape(', '.join(routine.required_reasons))}; "
            f"purpose: {html.escape(routine.purpose or 'missing')}</li>"
        )
    block_items = [
        f'<li><code>{html.escape(module.id)}-entry</code>: module entry, fixed jump table, '
        "or declarations before the first named control owner.</li>"
    ]
    block_items.extend(
        f'<li><code>{html.escape(block.name)}</code>: '
        f'{html.escape(block.purpose or "missing purpose")}; '
        f'enclosing routine <code>{html.escape(block.routine or "resolved by source order")}</code>.</li>'
        for block in module.basic_blocks
    )
    call_items = [
        f"<li><code>{html.escape(edge.caller or '[unknown]')}</code> &rarr; "
        f"<code>{html.escape(edge.target)}</code> ({html.escape(edge.kind.value)}; "
        f"{html.escape(edge.source_file)}:{edge.source_line})</li>"
        for edge in module.calls
    ]
    classification_items = [
        f"<li><code>{html.escape(item.name)}</code>: {html.escape(item.kind.value)}; "
        f"{html.escape(item.reason)}</li>"
        for item in module.label_classifications
    ]
    relocation_items = [
        f"<li><code>{html.escape(item.id)}</code>: assembled ${item.assembled.address:04X}; "
        f"staged {('$' + format(item.cartridge_staged.address, '04X')) if item.cartridge_staged else 'none'}; "
        f"runtime ${item.runtime_destination.address:04X}; {item.length} bytes</li>"
        for item in module.relocations
    ]
    memory_items = [
        f'<li>{_memory_link(item, symbol_links, publish)} at '
        f'<a href="#{source_line_id(item.source_file, item.source_line)}">'
        f"{html.escape(item.source_file)}:{item.source_line}</a></li>"
        for item in module.memory_references
    ]
    return (
        f"<h1>{html.escape(module.title)}</h1>"
        f"<p>Revision <code>{html.escape(project.revision)}</code>. Source <code>{html.escape(module.source)}</code>.</p>"
        f"<h2>Routines</h2><ul>{''.join(routine_items) or '<li>None classified.</li>'}</ul>"
        f"<h2>Basic blocks</h2><ul>{''.join(block_items)}</ul>"
        f"<h2>Typed labels</h2><ul>{''.join(classification_items) or '<li>None declared.</li>'}</ul>"
        f"<h2>Calls</h2><ul>{''.join(call_items) or '<li>None extracted or declared.</li>'}</ul>"
        f"<h2>Memory references</h2><ul>{''.join(memory_items) or '<li>None declared.</li>'}</ul>"
        f"<h2>Delivery identities</h2><ul>{''.join(relocation_items) or '<li>No relocation declared.</li>'}</ul>"
        "<h2>Source lines</h2><table><thead><tr><th>Source</th><th>Address</th><th>Bytes</th>"
        f"<th>Symbols</th><th>Owner</th><th>Memory</th><th>Text</th><th>Reference</th></tr></thead><tbody>{''.join(rows)}</tbody></table>"
    )


def _memory_link(item, symbol_links, publish):
    href = symbol_links.get(item.symbol) if publish else item.semantic_id
    name = f"<code>{html.escape(item.symbol)}</code>"
    if href:
        name = f'<a href="{html.escape(href, quote=True)}">{name}</a>'
    return f"{name} ({html.escape(item.access)})"


def _manifest(project: ProjectReference, coverage: CoverageResult) -> dict:
    return {
        "schema": 1,
        "title": project.title,
        "revision": project.revision,
        "coverage": {
            "passed": coverage.passed,
            "required_routines": coverage.required_routines,
            "documented_routines": coverage.documented_routines,
            "global_labels": coverage.global_labels,
            "classified_labels": coverage.classified_labels,
            "missing_routines": list(coverage.missing_routines),
            "unclassified_labels": list(coverage.unclassified_labels),
            "duplicate_semantic_ids": list(coverage.duplicate_semantic_ids),
            "missing_evidence": list(coverage.missing_evidence),
        },
        "modules": [
            {
                "id": module.id,
                "page": module_page(module.id),
                "source_files": [
                    {"path": item.path, "sha256": item.sha256} for item in module.source_files
                ],
                "artifact_hashes": [
                    {"path": path, "sha256": sha256} for path, sha256 in module.artifact_hashes
                ],
                "counts": {
                    "source_lines": len(module.source_lines),
                    "emitted_lines": len(module.emitted_spans),
                    "symbols": len(module.symbols),
                    "routines": len(module.routines),
                    "calls": len(module.calls),
                    "memory_references": len(module.memory_references),
                    "relocations": len(module.relocations),
                },
            }
            for module in project.modules
        ],
        "evidence": [
            {
                "id": item.id,
                "dimension": item.dimension.value,
                "state": item.state.value,
                "artifact": item.artifact,
                "sha256": item.sha256,
                "note": item.note,
            }
            for item in project.evidence
        ],
        "exclusions": [
            {"path": item.path, "reason": item.reason}
            for item in project.exclusions
        ],
    }


def _copy_release(project, wiki_root, output):
    project_wiki = Path(__file__).resolve().parents[2] / "wiki"
    reference = wiki_root / "release" / "reference"
    if not reference.is_dir():
        reference = project_wiki / "release" / "reference"
    css = wiki_root / "shared" / "css" / "wiki.css"
    if not css.is_file():
        css = project_wiki / "shared" / "css" / "wiki.css"
    deep_dives = wiki_root / "release" / "deep-dives"
    assets = {css: Path("shared/css/wiki.css")}
    for directory, name in ((reference, "reference"), (deep_dives, "deep-dives")):
        for path in directory.rglob("*"):
            if path.is_file():
                assets[path] = Path(name) / path.relative_to(directory)
    mappings = {source.resolve(): target.as_posix() for source, target in assets.items()}
    for wiki in {reference.parent.parent, wiki_root}:
        mappings.update({
            (wiki / "index.html").resolve(): "index.html",
            (wiki / "release/index.html").resolve(): "index.html",
            (wiki / "shared/css/wiki.css").resolve(): "shared/css/wiki.css",
            # Keep citations to material outside the public bundle as text.
            (wiki / "internal/sources/coco-asm-tepolt.html").resolve(): "",
            (wiki.parent / "scripts/build.sh").resolve(): "",
            (wiki.parent / "src/main.s").resolve(): "",
        })
    for module in project.modules:
        for file in module.source_files:
            first = next((line for line in module.source_lines if line.file == file.path), None)
            if first:
                key = Path(file.absolute_path).resolve()
                href = f"{module_page(module.id)}#{source_line_id(file.path, first.number)}"
                if key not in mappings or file.path == module.source:
                    mappings[key] = href
    for source, target in assets.items():
        destination = output / target
        destination.parent.mkdir(parents=True, exist_ok=True)
        if source.suffix.lower() in {".html", ".htm"}:
            _write(destination, remap_release_html(source.read_text(encoding="utf-8"), source, target, mappings))
        else:
            shutil.copyfile(source, destination)
    _write(output / ".nojekyll", "")
    return sorted(path.stem for path in deep_dives.glob("*.html") if path.stem != "index")


def _typed_inventory(project):
    items = []
    for module in project.modules:
        for header in module.active_headers:
            if header.kind is HeaderKind.SUBROUTINE:
                continue
            items.append(
                f'<li id="{symbol_id(module.id, header.name)}">'
                f'<a href="{module_page(module.id)}#{header_id(header.file, header.start)}">'
                f'{html.escape(module.id)}:<code>{html.escape(header.name)}</code></a>'
                f' &mdash; {header.kind.value}. {html.escape(dict(header.fields)["Summary"])}</li>'
            )
    return f'<h2>Typed storage and data</h2><ul>{"".join(items)}</ul>'


def render_project(project: ProjectReference, coverage: CoverageResult, output: Path,
                   *, wiki_root: Path | None = None, publish: bool = False) -> None:
    output.mkdir(parents=True, exist_ok=True)
    if publish:
        deep_dives = _copy_release(project, wiki_root.resolve(), output)
        project = replace(project, instruction_reference="reference/6809/{mnemonic}.html",
                          deep_dive_reference="deep-dives/{slug}.html")
    elif wiki_root is not None:
        relative = os.path.relpath(wiki_root / "release" / "deep-dives", output)
        project = replace(project, deep_dive_reference=relative.replace(os.sep, "/") + "/{slug}.html")

    def page(title, body):
        return _page(title, body, publish=publish)

    all_symbols = {}
    module_symbols = {}
    for module in project.modules:
        local = module_symbols[module.id] = {}
        for symbol in module.symbols:
            if symbol.file is not None:
                href = f"{module_page(module.id)}#{symbol_id(module.id, symbol.name)}"
                all_symbols.setdefault(symbol.name, []).append(href)
                local[symbol.name] = href
    unambiguous = {name: links[0] for name, links in all_symbols.items() if len(links) == 1}
    audit_links = {}
    if project.ownership_audit:
        for record in project.ownership_audit["records"]:
            href = f'ownership.html#{quote(record["id"])}'
            audit_links[(record["module"], record["symbol"])] = href
            for reference in record.get("references", ()):
                audit_links[(reference["module"], reference["symbol"])] = href
    current_module_pages = {module_page(module.id) for module in project.modules}
    for stale in output.glob("module-*.html"):
        if stale.is_file() and stale.name not in current_module_pages:
            stale.unlink()
    for module in project.modules:
        links = {**unambiguous, **module_symbols[module.id]}
        owners = {name: href for (module_id, name), href in audit_links.items() if module_id == module.id}
        for header in module.active_headers:
            if publish and header.kind is not HeaderKind.SUBROUTINE:
                owners.setdefault(header.name, f"ownership.html#{symbol_id(module.id, header.name)}")
        body = _module_body(project, module, publish=publish, symbol_links=links, ownership_links=owners)
        _write(output / module_page(module.id), page(module.title, body))

    module_items = "".join(
        f'<li><a href="{module_page(module.id)}">{html.escape(module.title)}</a>: '
        f"{len(module.source_lines)} source lines, {len(module.symbols)} symbols</li>"
        for module in project.modules
    )
    state = "pass" if coverage.passed else "fail"
    index_body = (
        f"<h1>{html.escape(project.title)}</h1><p>Revision <code>{html.escape(project.revision)}</code>.</p>"
        f'<p class="{state}">Coverage: {state}. {coverage.documented_routines}/{coverage.required_routines} required routines; '
        f"{coverage.classified_labels}/{coverage.global_labels} global labels classified.</p>"
        f"<h2>Modules</h2><ul>{module_items}</ul>"
    )
    if project.ownership_audit is not None:
        from .audit import render_audit
        render_audit(project.ownership_audit, None, output, publish=publish,
                     typed_inventory=_typed_inventory(project) if publish else "")
        if not publish:
            index_body += '<p><a href="ownership.html">Ownership audit</a> ? <a href="ownership.json">Machine-readable audit</a></p>'
    elif publish:
        _write(output / "ownership.html", page("Ownership", "<h1>Ownership</h1>" + _typed_inventory(project)))
    if publish:
        index_body += '<h2>Reference</h2><p><a href="reference/index.html">6809 and CoCo 3 reference</a></p>'
        if deep_dives:
            index_body += "<h2>Deep dives</h2><ul>" + "".join(
                f'<li><a href="deep-dives/{quote(slug)}.html">{html.escape(slug.replace("-", " ").capitalize())}</a></li>'
                for slug in deep_dives
            ) + "</ul>"
    _write(output / "index.html", page(project.title, index_body))

    address_rows = []
    symbol_rows = []
    routine_rows = []
    source_rows = []
    for module in project.modules:
        module_href = module_page(module.id)
        for span in sorted(module.emitted_spans, key=lambda item: (item.assembled_address, item.file, item.line)):
            address_rows.append(
                f"<tr><td><code>${span.assembled_address:04X}</code></td><td>{html.escape(module.id)}</td>"
                f'<td><a href="{module_href}#{source_line_id(span.file, span.line)}">{html.escape(span.file)}:{span.line}</a></td>'
                f"<td><code>{span.data.hex().upper()}</code></td></tr>"
            )
        for symbol in module.symbols:
            href = f"{module_href}#{symbol_id(module.id, symbol.name)}" if symbol.file else module_href
            symbol_rows.append(
                f'<tr><td><a href="{href}"><code>{html.escape(symbol.name)}</code></a></td>'
                f"<td>{html.escape(module.id)}</td><td><code>${symbol.assembled_address:04X}</code></td></tr>"
            )
        for routine in module.routines:
            contract = '<br>'.join(html.escape(field + ': ' + (getattr(routine, field) or 'unresolved'))
                                   for field in ('purpose','inputs','outputs','clobbers','reads','writes','side_effects','invariants'))
            routine_rows.append(
                f'<tr id="{routine_id(module.id, routine.name)}"><td><a href="{module_href}#{routine_id(module.id, routine.name)}"><code>{html.escape(routine.name)}</code></a></td>'
                f"<td>{html.escape(module.id)}</td><td>{html.escape('Source header' if publish and routine.contract_complete else routine.semantic_id or 'missing')}</td><td>{contract}</td></tr>"
            )
        for source_file in module.source_files:
            first = next((line for line in module.source_lines if line.file == source_file.path), None)
            href = f"{module_href}#{source_line_id(source_file.path, first.number)}" if first else module_href
            source_rows.append(
                f'<tr><td><a href="{href}"><code>{html.escape(source_file.path)}</code></a></td>'
                f"<td>{html.escape(module.id)}</td><td><code>{source_file.sha256}</code></td></tr>"
            )

    _write(output / "addresses.html", page("Address index", f"<h1>Address index</h1><table><tbody>{''.join(address_rows)}</tbody></table>"))
    _write(output / "symbols.html", page("Symbol index", f"<h1>Symbol index</h1><table><tbody>{''.join(symbol_rows)}</tbody></table>"))
    _write(output / "routines.html", page("Routine index", f"<h1>Routine index</h1><table><tbody>{''.join(routine_rows)}</tbody></table>"))
    _write(output / "sources.html", page("Source-file index", f"<h1>Source-file index</h1><table><tbody>{''.join(source_rows)}</tbody></table>"))
    if not publish:
        _write(output / "manifest.json", json.dumps(_manifest(project, coverage), indent=2, sort_keys=True) + "\n")
