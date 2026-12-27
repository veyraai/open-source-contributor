#!/usr/bin/env python3
"""Validate SKILL.md and subagent frontmatter against current Claude Code rules.

Checks (per code.claude.com/docs/en/skills and /en/sub-agents):
- file starts with a frontmatter block ('---' on the first line)
- skills: only documented fields; disable-model-invocation: true present
- agents: required 'name' and 'description'; name <= 256 chars, no ':',
  does not start with '-'; names unique; 'tools' entries are known tools
- discovery layout: skills/open-source-contributor/SKILL.md, agents/*.md

Usage: test_frontmatter.py [--root PATH]  (default: repository root)
"""
from __future__ import annotations

import sys
from pathlib import Path

try:
    import yaml  # type: ignore
    HAVE_YAML = True
except Exception:  # pragma: no cover - PyYAML optional
    HAVE_YAML = False

SKILL_FIELDS = {
    "name", "description", "when_to_use", "argument-hint", "arguments",
    "disable-model-invocation", "user-invocable", "allowed-tools",
    "disallowed-tools", "model", "effort", "context", "agent", "background",
    "hooks", "paths", "shell", "metadata", "license", "compatibility",
}
AGENT_FIELDS = {
    "name", "description", "tools", "disallowedTools", "model",
    "permissionMode", "maxTurns", "autoCompactWindow", "skills", "mcpServers",
    "hooks", "memory", "background", "omitClaudeMd", "effort", "isolation",
    "color", "initialPrompt", "experimental",
}
KNOWN_TOOLS = {
    "Read", "Write", "Edit", "Glob", "Grep", "Bash", "WebFetch", "WebSearch",
    "NotebookEdit", "TodoWrite", "Agent", "Skill", "AskUserQuestion",
}

failures: list[str] = []


def fail(msg: str) -> None:
    failures.append(msg)


def parse_frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        fail(f"{path}: first line must be '---' for frontmatter")
        return {}
    try:
        end = lines[1:].index("---")
    except ValueError:
        fail(f"{path}: frontmatter block is never closed")
        return {}
    block = "\n".join(lines[1 : end + 1])
    if not HAVE_YAML:
        # Minimal parse: top-level "key: value" lines only.
        data: dict = {}
        for line in block.splitlines():
            if line and not line.startswith((" ", "\t", "#", "-")) and ":" in line:
                k, _, v = line.partition(":")
                data[k.strip()] = v.strip()
        return data
    loaded = yaml.safe_load(block)
    if not isinstance(loaded, dict):
        fail(f"{path}: frontmatter must be a YAML mapping")
        return {}
    return loaded


def check_tools(path: Path, tools_value: object) -> None:
    if tools_value is None:
        return
    if isinstance(tools_value, str):
        items = [t.strip() for t in tools_value.replace(",", " ").split()]
    elif isinstance(tools_value, list):
        items = [str(t).strip() for t in tools_value]
    else:
        fail(f"{path}: 'tools' must be a string or list")
        return
    unknown = [t for t in items if t and t not in KNOWN_TOOLS]
    if unknown:
        fail(f"{path}: unknown tool entries: {', '.join(unknown)}")


def main() -> int:
    root = Path(sys.argv[sys.argv.index("--root") + 1]) if "--root" in sys.argv else Path(__file__).resolve().parent.parent
    skill_md = root / "skills" / "open-source-contributor" / "SKILL.md"
    agents_dir = root / "agents"

    if not skill_md.is_file():
        fail(f"missing {skill_md}")
    if not agents_dir.is_dir():
        fail(f"missing {agents_dir}")

    names: dict[str, Path] = {}

    if skill_md.is_file():
        fm = parse_frontmatter(skill_md)
        unknown = set(fm) - SKILL_FIELDS
        if unknown:
            fail(f"{skill_md}: unknown skill frontmatter fields: {sorted(unknown)}")
        dmi = str(fm.get("disable-model-invocation", "")).lower()
        if dmi != "true":
            fail(f"{skill_md}: disable-model-invocation must be 'true' so the workflow only runs when the user invokes /open-source-contributor")
        if not str(fm.get("description", "")).strip():
            fail(f"{skill_md}: 'description' is required")
        if "name" in fm and str(fm["name"]).strip() != "open-source-contributor":
            fail(f"{skill_md}: name must be 'open-source-contributor' (got {fm.get('name')!r})")
        print(f"checked skill: {skill_md}")

    if agents_dir.is_dir():
        for path in sorted(agents_dir.glob("*.md")):
            fm = parse_frontmatter(path)
            name = str(fm.get("name", "")).strip()
            if not name:
                fail(f"{path}: missing required 'name' field (Claude Code would treat this file as documentation)")
                continue
            if len(name) > 256:
                fail(f"{path}: name exceeds 256 characters")
            if ":" in name:
                fail(f"{path}: name '{name}' contains ':' (reserved for plugin-scoped identifiers)")
            if name.startswith("-"):
                fail(f"{path}: name '{name}' starts with '-'")
            if name in names:
                fail(f"{path}: duplicate agent name '{name}' (also in {names[name]})")
            else:
                names[name] = path
            if not str(fm.get("description", "")).strip():
                fail(f"{path}: missing required 'description' field")
            unknown = set(fm) - AGENT_FIELDS
            if unknown:
                fail(f"{path}: unknown agent frontmatter fields: {sorted(unknown)}")
            check_tools(path, fm.get("tools"))
            print(f"checked agent: {path} (name={name or '?'})")

    print()
    if failures:
        print(f"FRONTMATTER VALIDATION FAILED ({len(failures)} problem(s)):")
        for f in failures:
            print(f"  - {f}")
        return 1
    print("FRONTMATTER VALIDATION OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
