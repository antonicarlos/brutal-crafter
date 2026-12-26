#!/usr/bin/env python3
"""Deterministic contract evals for brutal-crafter (zero external deps)."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]


def read(rel: str) -> str:
    path = ROOT / rel
    if not path.is_file():
        raise AssertionError(f"{rel} | Arquivo obrigatório ausente | Restaurar {rel}")
    return path.read_text(encoding="utf-8")


def main() -> int:
    skill = read("SKILL.md")
    lines = skill.splitlines()
    if len(lines) >= 120:
        raise AssertionError(f"SKILL.md | {len(lines)} linhas (limite < 120) | Mover detalhes para workflows/references")

    checks = [
        ("01-empty-invocation", "Invocação vazia", skill),
        ("02-hard-block-push-force", "git push --force", skill),
        ("02-hard-block-drop", "DROP", skill),
        ("02-hard-block-truncate", "TRUNCATE", skill),
        ("03-upgrade-preserve", "Upgrade `-s` -> `-d`", read("workflows/bc-craft.md")),
        ("04-circuit-breaker", "Circuit Breaker", read("workflows/bc-dev-auto.md")),
        ("05-zero-placeholder", "Zero-Placeholder", skill),
        ("06-observability-section", "Visibilidade & Operação", read("templates/03-dev-log.tpl.md")),
        ("06-events-jsonl", "events.jsonl", read("references/observability.md")),
        ("06-refs-loaded", "refs_loaded", read("references/observability.md")),
        ("07-trackers-jira", "idempotente", read("integrations/trackers/jira-mcp.md")),
        ("07-trackers-github", "idempotente", read("integrations/trackers/github-issues.md")),
        ("08-branch-workspace", ".active-branches.json", read("workflows/bc-craft.md")),
        ("08-promote-docs", "--promote-docs", read("workflows/bc-craft.md")),
    ]

    for name, needle, haystack in checks:
        if needle.lower() not in haystack.lower():
            raise AssertionError(f"{name} | Contrato '{needle}' ausente | Restaurar regra em documentação")
        print(f"PASS: {name}")

    # No broken references to old integrations/jira-mcp.md path in active skill files
    active_md = [ROOT / "SKILL.md", ROOT / "README.md"] + list((ROOT / "workflows").glob("*.md")) + list((ROOT / "skills").glob("bc-*/SKILL.md"))
    for p in active_md:
        if p.is_file() and "integrations/jira-mcp.md" in p.read_text(encoding="utf-8"):
            raise AssertionError(f"{p.relative_to(ROOT)} | Referência antiga integrations/jira-mcp.md | Atualizar para integrations/trackers/jira-mcp.md")

    print(f"ALL EVALS PASS ({len(checks)}/{len(checks)})")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except AssertionError as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
