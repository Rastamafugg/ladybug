#!/usr/bin/env python3
"""Verify source-reference coverage, freshness, anchors, links, and mutations."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from source_reference.coverage import evaluate_coverage
from source_reference.normalize import build_project_reference
from source_reference.render import render_project
from source_reference.verify import MUTATION_COUNT, run_mutation_suite, verify_generated, verify_site


def main() -> int:
    parser = argparse.ArgumentParser()
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--config", type=Path)
    source.add_argument("--fixture", type=Path)
    source.add_argument("--site-root", type=Path)
    parser.add_argument("--generated-root", type=Path)
    parser.add_argument("--source-root", type=Path, default=Path.cwd())
    parser.add_argument("--artifact-root", type=Path)
    parser.add_argument("--wiki-root", type=Path)
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--mutation-suite", action="store_true")
    parser.add_argument("--max-errors", type=int, default=50)
    args = parser.parse_args()

    if args.site_root:
        result = verify_site(args.site_root)
        if result.passed:
            print("source site: PASS under file:// and https://example.invalid/ladybug/")
        return report_errors(result.errors, args.max_errors, "source site")
    if not args.generated_root:
        parser.error("--generated-root is required with --config or --fixture")
    config_path = (args.fixture or args.config).resolve()
    config = json.loads(config_path.read_text(encoding="utf-8"))
    if args.fixture:
        source_root = config_path.parent
        artifact_root = config_path.parent
    else:
        source_root = args.source_root.resolve()
        artifact_root = (args.artifact_root or source_root / "build").resolve()
    wiki_root = (args.wiki_root or source_root / "wiki").resolve()
    try:
        project = build_project_reference(config, source_root, artifact_root, wiki_root=wiki_root)
    except ValueError as exc:
        return report_errors((str(exc),), args.max_errors, "source documentation")
    coverage = evaluate_coverage(project, config["coverage"])
    if args.fixture:
        render_project(project, coverage, args.generated_root.resolve(), wiki_root=wiki_root)
    result = verify_generated(project, config["coverage"], args.generated_root.resolve(), args.wiki_root)
    errors = list(result.errors)
    if args.mutation_suite:
        fixture_path = Path(__file__).parent / "fixtures" / "source-reference" / "project.json"
        mutation_errors = run_mutation_suite(fixture_path)
        errors.extend(mutation_errors)
        if not mutation_errors:
            print(f"source documentation mutation suite: PASS: {MUTATION_COUNT}/{MUTATION_COUNT} mutations rejected")
    if errors:
        return report_errors(errors, args.max_errors, "source documentation")
    print(
        f"source documentation: PASS: {len(project.modules)} modules, "
        f"{coverage.documented_routines}/{coverage.required_routines} routines, "
        f"{coverage.classified_labels}/{coverage.global_labels} labels"
    )
    return 0


def report_errors(errors, max_errors, prefix):
    unique_errors = sorted(set(errors))
    for error in unique_errors[:max_errors]:
        print(f"{prefix}: FAIL: {error}")
    if len(unique_errors) > max_errors:
        print(f"{prefix}: FAIL: {len(unique_errors) - max_errors} additional errors omitted")
    return int(bool(unique_errors))


if __name__ == "__main__":
    raise SystemExit(main())
