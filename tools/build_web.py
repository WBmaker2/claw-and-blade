#!/usr/bin/env python3
"""Build the release web version of Four Banners.

What it does, in order:
  1. Copies the project into build/release-src WITHOUT the godot-ai addon,
     tests, docs and import caches.
  2. Removes the MCP game-helper autoload and editor plugin from that copy.
  3. Subsets Noto Sans KR to the glyphs the game actually uses.
  4. Converts the 24 s music loop to OGG Vorbis.
  5. Runs Godot's headless Web export (nothreads) and copies the result to
     four-banners/build/web/.

The development project (with the MCP addon) is not modified.

Run from anywhere:
    python3 tools/build_web.py
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "four-banners"
BUILD = PROJECT / "build"
RELEASE = BUILD / "release-src"
WEB_OUT = BUILD / "web"
GLYPHS = BUILD / "glyphs.txt"

GODOT = Path("/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot")
UVX = Path("/Users/kimhongnyeon/.local/bin/uvx")
FONT_FULL = PROJECT / "assets" / "fonts" / "NotoSansKR-Regular.ttf"
MUSIC_WAV = PROJECT / "assets" / "audio" / "music_loop.wav"


def run(cmd: list[str], timeout: int = 300) -> None:
    print("$", " ".join(str(c) for c in cmd))
    result = subprocess.run(cmd, timeout=timeout, text=True, capture_output=True)
    if result.stdout.strip():
        print(result.stdout.strip()[-2000:])
    if result.stderr.strip():
        print(result.stderr.strip()[-2000:])
    if result.returncode != 0:
        raise SystemExit(f"command failed ({result.returncode}): {cmd[0]}")


def collect_glyphs() -> str:
    chars: set[str] = set(chr(c) for c in range(0x20, 0x7F))
    chars.update("★☆·—…“”‘’（）[]{}<>→←↑↓")
    exts = {".gd", ".tscn", ".tres", ".godot", ".cfg"}
    for base in (PROJECT / "scripts", PROJECT / "tests", PROJECT / "scenes"):
        if not base.exists():
            continue
        for path in base.rglob("*"):
            if path.is_file() and path.suffix in exts:
                chars.update(path.read_text(encoding="utf-8", errors="ignore"))
    for name in ("project.godot",):
        p = PROJECT / name
        if p.exists():
            chars.update(p.read_text(encoding="utf-8", errors="ignore"))
    chars = {c for c in chars if ord(c) >= 0x20 and c not in "\r\n"}
    return "".join(sorted(chars))


def main() -> None:
    if not GODOT.exists():
        raise SystemExit(f"Godot not found: {GODOT}")
    if not UVX.exists():
        raise SystemExit(f"uvx not found: {UVX}")
    if not FONT_FULL.exists() or not MUSIC_WAV.exists():
        raise SystemExit("source font or music missing; run tools/prepare_four_banners.py first")

    BUILD.mkdir(parents=True, exist_ok=True)
    if RELEASE.exists():
        shutil.rmtree(RELEASE)
    if WEB_OUT.exists():
        shutil.rmtree(WEB_OUT)

    ignore = shutil.ignore_patterns(
        ".godot", "addons", "tests", "docs", "build", "*.import", "*.uid",
        "README.md", "export_presets.cfg", ".DS_Store",
    )
    shutil.copytree(PROJECT, RELEASE, ignore=ignore)
    shutil.copy2(PROJECT / "export_presets.cfg", RELEASE / "export_presets.cfg")

    # Release-only project settings: no MCP helper / editor plugin.
    pg = RELEASE / "project.godot"
    text = pg.read_text(encoding="utf-8")
    text = "\n".join(
        line for line in text.splitlines()
        if "_mcp_game_helper" not in line
    ) + "\n"
    text = text.replace(
        'enabled=PackedStringArray("res://addons/godot_ai/plugin.cfg")',
        "enabled=PackedStringArray()",
    )
    pg.write_text(text, encoding="utf-8")

    # 1) Font subset
    GLYPHS.write_text(collect_glyphs(), encoding="utf-8")
    print(f"glyph source characters: {len(GLYPHS.read_text(encoding='utf-8'))}")
    run([
        str(UVX), "--from", "fonttools==4.55.0", "pyftsubset",
        str(FONT_FULL),
        f"--text-file={GLYPHS}",
        f"--output-file={RELEASE / 'assets' / 'fonts' / 'NotoSansKR-Regular.ttf'}",
        "--layout-features=*",
        "--no-hinting",
    ])

    # 2) Music OGG (SFX wav files are tiny and stay wav). The Homebrew ffmpeg
    # here has no libvorbis, so use libsndfile's Vorbis encoder via uvx.
    ogg = RELEASE / "assets" / "audio" / "music_loop.ogg"
    run([
        str(UVX), "--with", "soundfile", "python", "-c",
        "import soundfile as sf; "
        f"d, sr = sf.read(r'{MUSIC_WAV}'); "
        f"sf.write(r'{ogg}', d, sr, format='OGG', subtype='VORBIS')",
    ])
    wav_copy = RELEASE / "assets" / "audio" / "music_loop.wav"
    if wav_copy.exists():
        wav_copy.unlink()
    audio_gd = RELEASE / "scripts" / "autoload" / "audio.gd"
    audio_gd.write_text(
        audio_gd.read_text(encoding="utf-8").replace("music_loop.wav", "music_loop.ogg"),
        encoding="utf-8",
    )

    # 3) Import + export (nothreads template, no COOP/COEP server needed)
    run([str(GODOT), "--headless", "--path", str(RELEASE), "--import"], timeout=300)
    (RELEASE / "build" / "web").mkdir(parents=True, exist_ok=True)
    run([
        str(GODOT), "--headless", "--path", str(RELEASE),
        "--export-release", "Web", "build/web/index.html",
    ], timeout=300)

    exported = RELEASE / "build" / "web"
    if not (exported / "index.html").exists():
        raise SystemExit("export finished without build/web/index.html")
    shutil.copytree(exported, WEB_OUT)

    # License/attribution next to the web build.
    license_src = PROJECT / "assets" / "claw_and_blade" / "LICENSE.txt"
    if license_src.exists():
        shutil.copy2(license_src, WEB_OUT / "LICENSE.txt")
    shutil.copy2(PROJECT / "assets" / "ATTRIBUTION.md", WEB_OUT / "ATTRIBUTION.md")
    shutil.copy2(PROJECT / "assets" / "fonts" / "NotoSansKR-OFL.txt", WEB_OUT / "NotoSansKR-OFL.txt")

    print("\nWeb build:")
    total = 0
    for p in sorted(WEB_OUT.iterdir()):
        if p.is_file():
            size = p.stat().st_size
            total += size
            print(f"  {p.name:24s} {size / 1024:8.1f} KB")
    print(f"  {'TOTAL':24s} {total / 1024 / 1024:8.2f} MB")
    print(f"font subset: {(RELEASE / 'assets' / 'fonts' / 'NotoSansKR-Regular.ttf').stat().st_size / 1024:.1f} KB")
    print(f"music ogg:   {ogg.stat().st_size / 1024:.1f} KB")


if __name__ == "__main__":
    try:
        main()
    except subprocess.TimeoutExpired as exc:
        print(f"timeout: {exc}", file=sys.stderr)
        raise SystemExit(1)
