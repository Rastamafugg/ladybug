#!/usr/bin/env python3
"""Generate disposable lwasm source-reference HTML."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from source_reference.coverage import evaluate_coverage
from source_reference.normalize import build_project_reference
from source_reference.render import render_project


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--source-root", type=Path, default=Path.cwd())
    parser.add_argument("--artifact-root", type=Path)
    parser.add_argument("--wiki-root", type=Path)
    parser.add_argument("--publish", action="store_true")
    args = parser.parse_args()

    config = json.loads(args.config.read_text(encoding="utf-8"))
    source_root = args.source_root.resolve()
    artifact_root = (args.artifact_root or source_root / "build").resolve()
    wiki_root = (args.wiki_root or source_root / "wiki").resolve()
    try:
        project = build_project_reference(config, source_root, artifact_root, wiki_root=wiki_root)
    except ValueError as exc:
        parser.exit(1, f"source reference: FAIL: {exc}\n")
    coverage = evaluate_coverage(project, config["coverage"])
    render_project(project, coverage, args.output.resolve(), wiki_root=wiki_root, publish=args.publish)
    print(
        f"source reference: {len(project.modules)} modules, "
        f"{sum(len(module.source_lines) for module in project.modules)} source lines, "
        f"coverage={'pass' if coverage.passed else 'incomplete'}"
    )
    if project.ownership_audit and project.ownership_audit['errors']:
        for error in project.ownership_audit['errors']:
            print('ownership audit: FAIL: ' + error)
        return 1
    return int(args.publish and not coverage.passed)


if __name__ == "__main__":
    raise SystemExit(main())
