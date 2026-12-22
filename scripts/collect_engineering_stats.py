#!/usr/bin/env python3
"""collect_engineering_stats.py [--offline] [--out PATH]: what the "under the hood" and projects pages show.

Online it reads the owner's public, non-forked repositories, their languages and the check runs on each default
branch's head (GITHUB_TOKEN raises the rate limit). The featured projects come from the Kataglyphis repository's
profile/projects.json; their images are fetched from each repository into assets/projects/. The skills there link
to the repositories behind them, archived ones included. --offline keeps the repository part and the images of the
existing file, recounts what the vendored hub holds and links the skills again. Standard library only, so CI needs no
install.
"""

from __future__ import annotations

import argparse
import importlib
import json
import os
import sys
import urllib.request
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

OWNER = "Kataglyphis"
ROOT = Path(__file__).resolve().parent.parent
HUB = ROOT / "third_party" / "ANTfrastructure"
DEFAULT_OUT = ROOT / "assets" / "settings" / "engineering_stats.json"
PROJECTS = ROOT / "third_party" / "Kataglyphis" / "profile" / "projects.json"
SKILLS = PROJECTS.parent / "skills" / "en.json"
IMAGES = ROOT / "assets" / "projects"
RAW = "https://raw.githubusercontent.com"
API = "https://api.github.com"
# Imported copies of upstream projects, not the owner's code; counting their bytes would overstate the work.
UPSTREAM_COPIES = {"onnxruntime", "onnxruntime-extensions", "onnxruntime-genai"}
# What GitHub calls a skill, as a language or a topic, where the name itself does not match.
GITHUB_NAMES = {"C++": {"cpp"}, "C#": {"csharp"}, "LaTeX": {"tex"}}
# Less than both is glue, such as the few lines of Java in a Flutter app.
LEAST_SHARE = 0.1
LEAST_BYTES = 100_000
LINKS_PER_SKILL = 3


def _get(path: str) -> Any:
    request = urllib.request.Request(API + path, headers={"Accept": "application/vnd.github+json"})
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def hub_numbers(hub: Path) -> dict[str, int]:
    """What the shared tooling checks: mutations that must be caught, and its test suites."""
    scripts = hub / "docs" / "scripts"
    # The hub's own loader knows where the recipes live; it has moved once, from one file to a directory.
    sys.path.insert(0, str(scripts))
    manifest = importlib.import_module("mutation_manifest")
    mutations = manifest.load(manifest.default_manifest(str(scripts)))
    tests = hub / "linux" / "scripts" / "tests"
    suites = sum(1 for p in tests.iterdir() if p.is_file() and p.suffix in {".sh", ".py"})
    return {"mutations": len(mutations), "testSuites": suites}


def checks_summary(runs: list[dict[str, Any]]) -> dict[str, int]:
    """Counts the completed check runs by outcome; skipped and neutral runs count as neither."""
    passed = sum(1 for r in runs if r.get("conclusion") == "success")
    failed = sum(1 for r in runs if r.get("conclusion") in {"failure", "timed_out", "cancelled"})
    return {"passed": passed, "failed": failed}


def repositories() -> tuple[list[dict[str, Any]], list[dict[str, Any]]]:
    """The owner's current repositories, and the archived ones, which count in no number but stay a skill's reference."""
    current: list[dict[str, Any]] = []
    archived: list[dict[str, Any]] = []
    for repo in _get(f"/users/{OWNER}/repos?per_page=100&type=owner&sort=pushed"):
        if repo["fork"] or repo["private"] or repo["name"] in UPSTREAM_COPIES:
            continue
        name = repo["name"]
        branch = repo["default_branch"]
        entry = {
            "name": name,
            "description": repo.get("description") or "",
            "url": repo["html_url"],
            "topics": repo.get("topics", []),
            "languages": _get(f"/repos/{OWNER}/{name}/languages"),
        }
        if repo["archived"]:
            archived.append(entry)
            continue
        runs = _get(f"/repos/{OWNER}/{name}/commits/{branch}/check-runs?per_page=100").get("check_runs", [])
        entry |= {
            "homepage": repo.get("homepage") or "",
            "defaultBranch": branch,
            "pushedAt": repo["pushed_at"],
            "checks": checks_summary(runs),
        }
        current.append(entry)
    return current, archived


def _names(skill: str) -> set[str]:
    """The names a skill goes by on GitHub, in lower case: "Bash/Shell" is bash and shell, "Unity 3D" is unity-3d too."""
    parts = {skill.casefold(), *skill.casefold().split("/")}
    return parts | {part.replace(" ", "-") for part in parts} | GITHUB_NAMES.get(skill, set())


def _weight(skill: str, repo: dict[str, Any]) -> float | None:
    """How well a repository shows a skill, or None: much code in the language, and mostly that, weighs the most."""
    names = _names(skill)
    code = {language.casefold(): int(size) for language, size in repo["languages"].items()}
    total = sum(code.values()) or 1
    size = sum(code.get(name, 0) for name in names)
    share = size / total
    if share >= LEAST_SHARE or size >= LEAST_BYTES or names & set(repo.get("topics", [])):
        return size * share
    return None


def skill_links(
    skills: list[str], listed: dict[str, list[str]], current: list[dict[str, Any]], archived: list[dict[str, Any]]
) -> dict[str, list[str]]:
    """The repositories behind each skill: the profile's list where it has one, else the best matches on GitHub."""
    links: dict[str, list[str]] = {}
    known = {repo["name"] for repo in current + archived}
    for skill in skills:
        if skill in listed:
            names = [name for name in listed[skill] if name in known]
        else:
            ranked: list[tuple[bool, float, int, str]] = []
            for is_archived, repos in ((False, current), (True, archived)):
                for repo in repos:
                    weight = _weight(skill, repo)
                    if weight is not None:
                        size = sum(int(v) for v in repo["languages"].values())
                        ranked.append((is_archived, -weight, -size, repo["name"]))
            names = [name for *_, name in sorted(ranked)]
        if names:
            links[skill] = names[:LINKS_PER_SKILL]
    return links


def profile_skills() -> list[str]:
    """Every skill of the profile without its remark: "Linux (mainly Debian)" is Linux."""
    groups = json.loads(SKILLS.read_text(encoding="utf-8")).values()
    return [skill.split(" (")[0] for group in groups for skill in group]


def featured(repos: list[dict[str, Any]], *, fetch: bool) -> list[dict[str, str]]:
    """The featured projects in profile/projects.json's order, each image fetched into assets/projects/."""
    branches = {r["name"]: r.get("defaultBranch", "develop") for r in repos}
    out: list[dict[str, str]] = []
    for entry in json.loads(PROJECTS.read_text(encoding="utf-8"))["featured"]:
        name = entry["repo"]
        if name not in branches:
            continue
        item = {"repo": name}
        image = entry.get("image")
        if image:
            target = IMAGES / f"{name}{Path(image).suffix}"
            if fetch:
                IMAGES.mkdir(parents=True, exist_ok=True)
                url = f"{RAW}/{OWNER}/{name}/{branches[name]}/{image}"
                with urllib.request.urlopen(url, timeout=30) as response:
                    target.write_bytes(response.read())
            if target.exists():
                item["image"] = target.relative_to(ROOT).as_posix()
        if entry.get("demo"):
            item["demo"] = entry["demo"]
        out.append(item)
    return out


def language_totals(repos: list[dict[str, Any]]) -> dict[str, int]:
    totals: dict[str, int] = {}
    for repo in repos:
        for language, size in repo["languages"].items():
            totals[language] = totals.get(language, 0) + int(size)
    return dict(sorted(totals.items(), key=lambda kv: -kv[1]))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args(argv)

    if args.offline and args.out.exists():
        kept = json.loads(args.out.read_text(encoding="utf-8"))
        repos, archived = kept["repositories"], kept.get("archived", [])
    else:
        repos, archived = repositories()
    listed = json.loads(PROJECTS.read_text(encoding="utf-8")).get("skills", {})
    stats = {
        "generatedAt": datetime.now(UTC).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "hub": hub_numbers(HUB),
        "languages": language_totals(repos),
        "repositories": repos,
        "featured": featured(repos, fetch=not args.offline),
        "archived": archived,
        "skills": skill_links(profile_skills(), listed, repos, archived),
    }
    args.out.write_text(json.dumps(stats, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{args.out}: {len(repos)} repositories, {stats['hub']['mutations']} mutations")
    return 0


if __name__ == "__main__":
    sys.exit(main())
