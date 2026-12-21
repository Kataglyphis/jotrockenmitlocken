#!/usr/bin/env python3
"""Shrink the Roboto files of a web build to the characters the site can show.

The engine downloads every font the app declares before the first frame: five Roboto styles from ANThology and the
app's own Regular, about 1 MB. Each keeps Latin with its extensions, Greek for the posts' formulas, punctuation,
arrows and maths, plus every character of the built assets' text and of lib/'s Dart and .arb files. That is about
40 % of each file. Hinting goes too: the web engine does not use it. The files are rewritten in place, so a second run
over the same build only keeps what the first kept. The check at the end fails the build if a character that a source
uses and the original font had is missing from its copy.

Font files left byte for byte alike then share one URL in FontManifest.json, the package's: the app declares its own
Roboto only so that the engine does not fetch one from Google, and that is the same Regular file as ANThology's.

The engine's emoji font comes in slices under fallback-fonts/ and loads one when a page shows an emoji from it, up to
740 KB on a page with a few. A slice holding emoji the site uses keeps only those, with the joiner and the emoji
variation selector for sequences; a slice the site never touches stays whole. The site's emoji are those in its text,
also written as \\u escapes, and in the compiled app's strings, which include every package's. An emoji a visitor types
that the site never uses may then show as an empty box. Writing WOFF2 needs brotli; a Python without it, or a build
without main.dart.js, leaves the slices whole and says so.

usage: subset-web-fonts.py BUILD_WEB_DIR REPO_ROOT
"""

import hashlib
import json
import re
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

RANGES = (
    (0x0000, 0x024F),  # Basic Latin to Latin Extended-B
    (0x0259, 0x0259),
    (0x02B0, 0x036F),  # modifier letters and combining marks
    (0x0370, 0x03FF),  # Greek
    (0x1E00, 0x1EFF),  # Latin Extended Additional
    (0x2000, 0x206F),  # punctuation
    (0x20A0, 0x20CF),  # currency
    (0x2100, 0x22FF),  # letterlike, number forms, arrows, maths
    (0x25A0, 0x25FF),  # shapes
    (0xFB00, 0xFB06),  # ligatures
    (0xFEFF, 0xFEFF),
    (0xFFFD, 0xFFFD),
)
TEXT_SUFFIXES = {".md", ".json", ".csv", ".txt", ".arb", ".dart"}


# A character as Dart, JSON and compiled JavaScript spell it: \u{1F63A}, a surrogate pair or \u2615.
ESCAPE = re.compile(
    r"\\u\{([0-9a-fA-F]{1,6})\}|\\u([dD][89abAB][0-9a-fA-F]{2})\\u([dD][c-fC-F][0-9a-fA-F]{2})|\\u([0-9a-fA-F]{4})"
)


def characters(path: Path) -> set[int]:
    """Every character a text file holds, written out or as an escape."""
    text = path.read_text(encoding="utf-8", errors="ignore")
    found = set(map(ord, text))
    for braced, high, low, plain in ESCAPE.findall(text):
        if high:
            found.add(0x10000 + ((int(high, 16) - 0xD800) << 10) + int(low, 16) - 0xDC00)
        elif (code := int(braced or plain, 16)) <= 0x10FFFF:
            found.add(code)
    return found


def used_text(build: Path, repo: Path) -> set[int]:
    """Every character of the built assets' text and of the app's Dart and .arb sources."""
    files = [p for p in (build / "assets").rglob("*") if p.suffix in TEXT_SUFFIXES]
    files += [p for p in (repo / "lib").rglob("*") if p.suffix in TEXT_SUFFIXES]
    chars: set[int] = set()
    for path in files:
        chars.update(characters(path))
    return chars


def kept(used: set[int]) -> set[int]:
    chars = set(used)
    for low, high in RANGES:
        chars.update(range(low, high + 1))
    return chars


def shrink(font_path: Path, unicodes: set[int], used: set[int]) -> tuple[int, int]:
    before = font_path.stat().st_size
    # The original's timestamp, not the time of the run, so equal inputs give equal files.
    font = TTFont(font_path, recalcTimestamp=False)
    had = set(font.getBestCmap())
    options = subset.Options()
    options.layout_features = ["*"]
    options.hinting = False
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=unicodes)
    subsetter.subset(font)
    font.save(font_path)
    missing = (used & had) - set(TTFont(font_path).getBestCmap())
    if missing:
        sample = "".join(sorted(map(chr, missing))[:20])
        raise SystemExit(f"{font_path}: lost {len(missing)} used characters, e.g. {sample!r}")
    return before, font_path.stat().st_size


# The zero-width joiner and the emoji variation selector hold multi-character emoji together.
EMOJI_GLUE = {0x200D, 0xFE0F}


def shrink_emoji(build: Path, used: set[int]) -> str:
    """Cuts each emoji slice the site uses down to its used characters; returns the line to print."""
    slices = sorted((build / "fallback-fonts").glob("notocoloremoji/**/*.woff2"))
    if not slices:
        return "Emoji: no slices under fallback-fonts/"
    compiled = sorted(build.glob("main.dart.js*"))
    if not compiled:
        return f"Emoji: {len(slices)} slices left whole, no main.dart.js to read the app's strings from"
    used = used.union(*map(characters, compiled))
    try:
        import brotli  # noqa: F401
    except ImportError:
        return f"Emoji: {len(slices)} slices left whole, this Python has no brotli to write WOFF2 (hub CON359)"
    before = after = cut = 0
    for path in slices:
        size = path.stat().st_size
        before += size
        font = TTFont(path, recalcTimestamp=False)
        had = set(font.getBestCmap())
        wanted = (used - EMOJI_GLUE) & had
        if not wanted:
            after += size
            continue
        options = subset.Options()
        options.layout_features = ["*"]
        options.notdef_outline = True
        options.flavor = "woff2"
        subsetter = subset.Subsetter(options)
        subsetter.populate(unicodes=wanted | (EMOJI_GLUE & had))
        subsetter.subset(font)
        font.save(path)
        if missing := wanted - set(TTFont(path).getBestCmap()):
            raise SystemExit(f"{path}: lost {len(missing)} used emoji, e.g. {''.join(map(chr, sorted(missing)[:10]))!r}")
        after += path.stat().st_size
        cut += 1
    return f"Emoji: {cut} of {len(slices)} slices cut to the site's emoji, {before // 1024} KB -> {after // 1024} KB"


def share_identical(build: Path) -> int:
    """Points every font asset in the manifest at one URL per distinct file; returns how many it moved."""
    manifest_path = build / "assets" / "FontManifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = [font for family in manifest for font in family["fonts"]]
    by_digest: dict[str, list[str]] = {}
    for font in entries:
        data = (build / "assets" / font["asset"]).read_bytes()
        by_digest.setdefault(hashlib.sha256(data).hexdigest(), []).append(font["asset"])
    # A package's path first, so the shared file is the one every app of the package has.
    chosen = {
        digest: sorted(set(assets), key=lambda a: (not a.startswith("packages/"), a))[0]
        for digest, assets in by_digest.items()
    }
    moved = 0
    for font in entries:
        data = (build / "assets" / font["asset"]).read_bytes()
        target = chosen[hashlib.sha256(data).hexdigest()]
        if font["asset"] != target:
            font["asset"] = target
            moved += 1
    if moved:
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
    return moved


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__.strip().splitlines()[-1], file=sys.stderr)
        return 2
    build, repo = Path(sys.argv[1]), Path(sys.argv[2])
    fonts = sorted((build / "assets").rglob("fonts/Roboto/*.ttf"))
    if not fonts:
        print(f"no Roboto files under {build / 'assets'}", file=sys.stderr)
        return 1
    used = used_text(build, repo)
    unicodes = kept(used)
    total_before = total_after = 0
    for path in fonts:
        before, after = shrink(path, unicodes, used)
        total_before += before
        total_after += after
    print(f"Roboto: {len(fonts)} files, {total_before // 1024} KB -> {total_after // 1024} KB")
    print(shrink_emoji(build, used))
    moved = share_identical(build)
    print(f"FontManifest: {moved} font(s) now share an identical file's URL")
    return 0


if __name__ == "__main__":
    sys.exit(main())
