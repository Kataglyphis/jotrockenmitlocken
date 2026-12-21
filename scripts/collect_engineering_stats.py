#!/usr/bin/env python3
"""collect_engineering_stats.py [--offline] [--out PATH]: what the "under the hood" and projects pages show.

Online it reads the owner's public, non-forked repositories, their languages and the check runs on each default
branch's head (GITHUB_TOKEN raises the rate limit). The featured projects come from the Kataglyphis repository's
profile/projects.json; their images are fetched from each repository into assets/projects/. --offline keeps the
repository part and the images of the existing file and recounts only what the vendored hub holds. Standard library
only, so CI needs no install.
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
IMAGES = ROOT / "assets" / "projects"
RAW = "https://raw.githubusercontent.com"
API = "https://api.github.com"
# Imported copies of upstream projects, not the owner's code; counting their bytes would overstate the work.
UPSTREAM_COPIES = {"onnxruntime", "onnxruntime-extensions", "onnxruntime-genai"}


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


def repositories() -> list[dict[str, Any]]:
    repos = _get(f"/users/{OWNER}/repos?per_page=100&type=owner&sort=pushed")
    out: list[dict[str, Any]] = []
    for repo in repos:
        if repo["fork"] or repo["archived"] or repo["private"] or repo["name"] in UPSTREAM_COPIES:
            continue
        name = repo["name"]
        branch = repo["default_branch"]
        languages = _get(f"/repos/{OWNER}/{name}/languages")
        runs = _get(f"/repos/{OWNER}/{name}/commits/{branch}/check-runs?per_page=100").get("check_runs", [])
        out.append(
            {
                "name": name,
                "description": repo.get("description") or "",
                "url": repo["html_url"],
                "homepage": repo.get("homepage") or "",
                "defaultBranch": branch,
                "pushedAt": repo["pushed_at"],
                "languages": languages,
                "checks": checks_summary(runs),
            }
        )
    return out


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
        repos = json.loads(args.out.read_text(encoding="utf-8"))["repositories"]
    else:
        repos = repositories()
    stats = {
        "generatedAt": datetime.now(UTC).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "hub": hub_numbers(HUB),
        "languages": language_totals(repos),
        "repositories": repos,
        "featured": featured(repos, fetch=not args.offline),
    }
    args.out.write_text(json.dumps(stats, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{args.out}: {len(repos)} repositories, {stats['hub']['mutations']} mutations")
    return 0


if __name__ == "__main__":
    sys.exit(main())
