#!/usr/bin/env python3
"""Shrink the Roboto files of a web build to the characters the site can show.

The engine downloads every font the app declares before the first frame: five Roboto styles from ANThology and the
app's own Regular, about 1 MB. Each keeps Latin with its extensions, Greek for the posts' formulas, punctuation,
arrows and maths, plus every character of the built assets' text and of lib/'s Dart and .arb files. That is about
40 % of each file. Hinting goes too: the web engine does not use it. The files are rewritten in place, so a second run
over the same build only keeps what the first kept. The check at the end fails the build if a character that a source
uses and the original font had is missing from its copy.

usage: subset-web-fonts.py BUILD_WEB_DIR REPO_ROOT
"""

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


def used_text(build: Path, repo: Path) -> set[int]:
    """Every character of the built assets' text and of the app's Dart and .arb sources."""
    files = [p for p in (build / "assets").rglob("*") if p.suffix in TEXT_SUFFIXES]
    files += [p for p in (repo / "lib").rglob("*") if p.suffix in TEXT_SUFFIXES]
    chars: set[int] = set()
    for path in files:
        chars.update(map(ord, path.read_text(encoding="utf-8", errors="ignore")))
    return chars


def kept(used: set[int]) -> set[int]:
    chars = set(used)
    for low, high in RANGES:
        chars.update(range(low, high + 1))
    return chars


def shrink(font_path: Path, unicodes: set[int], used: set[int]) -> tuple[int, int]:
    before = font_path.stat().st_size
    font = TTFont(font_path)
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
    return 0


if __name__ == "__main__":
    sys.exit(main())
