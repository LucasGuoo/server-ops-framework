#!/usr/bin/env python3
"""Validate the machine-readable parts of a server-ops repository."""

import argparse
import json
import re
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SECRET_RE = re.compile(r"(?:api[_-]?key|secret|token|password)\s*[:=]\s*[^<\s`]+", re.I)
PLACEHOLDER_RE = re.compile(r"<[^>]+>|待验证|待补充|待确认")
LINK_RE = re.compile(r"!?\[[^]]*\]\(([^)\s]+)\)")


def load_json(path, errors):
    try:
        with path.open(encoding="utf-8") as f:
            return json.load(f)
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"{path.relative_to(ROOT)}: invalid JSON ({exc})")
        return {}


def check_date(value, label, errors):
    if value is not None:
        try:
            date.fromisoformat(value)
        except (TypeError, ValueError):
            errors.append(f"{label}: expected YYYY-MM-DD or null")


def validate_projects(data, errors):
    if data.get("version") != 1:
        errors.append("ops/projects.json: version must be 1")
    projects = data.get("projects")
    if not isinstance(projects, list):
        errors.append("ops/projects.json: projects must be an array")
        return

    ids = set()
    for i, project in enumerate(projects):
        label = f"ops/projects.json: projects[{i}]"
        if not isinstance(project, dict):
            errors.append(f"{label}: expected object")
            continue
        project_id = project.get("id")
        if not isinstance(project_id, str) or not project_id:
            errors.append(f"{label}.id: required non-empty string")
        elif project_id in ids:
            errors.append(f"{label}.id: duplicate {project_id}")
        else:
            ids.add(project_id)
        if project.get("status") not in {"planned", "deploying", "deployed", "offline"}:
            errors.append(f"{label}.status: invalid value")
        check_date(project.get("last_verified"), f"{label}.last_verified", errors)


def validate_network(data, errors):
    if data.get("version") != 1:
        errors.append("ops/network.json: version must be 1")
    ports = data.get("ports")
    if not isinstance(ports, list):
        errors.append("ops/network.json: ports must be an array")
        return

    seen = set()
    for i, port in enumerate(ports):
        label = f"ops/network.json: ports[{i}]"
        if not isinstance(port, dict):
            errors.append(f"{label}: expected object")
            continue
        number = port.get("port")
        if not isinstance(number, int) or not 1 <= number <= 65535:
            errors.append(f"{label}.port: expected integer 1..65535")
        elif number in seen:
            errors.append(f"{label}.port: duplicate {number}")
        else:
            seen.add(number)
        if port.get("exposure") not in {"L1", "L2-auth", "L2-net", "L3"}:
            errors.append(f"{label}.exposure: invalid value")
        check_date(port.get("last_verified"), f"{label}.last_verified", errors)


def scan_markdown(strict, errors, warnings):
    for path in ROOT.rglob("*.md"):
        if ".git" in path.parts or ".codebuddy" in path.parts:
            continue
        if path.name in {"_TEMPLATE.md", "template.md"}:
            continue
        text = path.read_text(encoding="utf-8")
        if SECRET_RE.search(text):
            errors.append(f"{path.relative_to(ROOT)}: possible credential value")
        if strict and PLACEHOLDER_RE.search(text) and path.name != "SETUP.md":
            errors.append(f"{path.relative_to(ROOT)}: unresolved placeholder")
        elif PLACEHOLDER_RE.search(text):
            warnings.append(f"{path.relative_to(ROOT)}: contains template placeholders")
        for target in LINK_RE.findall(text):
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            target_path = (path.parent / target.split("#", 1)[0]).resolve()
            if not target_path.exists():
                errors.append(f"{path.relative_to(ROOT)}: broken link {target}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--strict", action="store_true", help="fail on unfinished template fields")
    args = parser.parse_args()

    errors = []
    warnings = []
    validate_projects(load_json(ROOT / "ops/projects.json", errors), errors)
    validate_network(load_json(ROOT / "ops/network.json", errors), errors)
    scan_markdown(args.strict, errors, warnings)

    for warning in warnings:
        print(f"warning: {warning}")
    for error in errors:
        print(f"error: {error}")
    if errors:
        return 1
    print("ops validation passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
