#!/usr/bin/env python3
"""Build release web versions of the Claw & Blade Lab Godot projects.

For each project (Four Banners, Royal Banquet):
  1. Copies the project into build/release-src WITHOUT the godot-ai addon,
     tests, docs and import caches.
  2. Removes the MCP game-helper autoload and editor plugin from that copy.
  3. Subsets Noto Sans KR to the glyphs the game scripts/tests/scenes use.
  4. Converts the 24 s music loop to OGG Vorbis (libsndfile via uvx, because
     the local ffmpeg has no libvorbis).
  5. Runs Godot's headless Web export (nothreads) into <project>/build/web/.

The development projects (with the MCP addon) are not modified.

Run from anywhere:
    python3 tools/build_web.py                    # both projects
    python3 tools/build_web.py --only four-banners
    python3 tools/build_web.py --only royal-banquet
"""

from __future__ import annotations

import argparse
import gzip
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = Path("/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot")
UVX = Path("/Users/kimhongnyeon/.local/bin/uvx")


@dataclass(frozen=True)
class ProjectSpec:
    name: str
    folder: str
    music_rel: str
    font_rel: str
    ofl_rel: str
    license_rel: str
    attribution_rel: str

    @property
    def project(self) -> Path:
        return ROOT / self.folder

    @property
    def build(self) -> Path:
        return self.project / "build"

    @property
    def release(self) -> Path:
        return self.build / "release-src"

    @property
    def web_out(self) -> Path:
        return self.build / "web"

    @property
    def glyphs(self) -> Path:
        return self.build / "glyphs.txt"


SPECS = {
    "four-banners": ProjectSpec(
        name="four-banners",
        folder="four-banners",
        music_rel="assets/audio/music_loop.wav",
        font_rel="assets/fonts/NotoSansKR-Regular.ttf",
        ofl_rel="assets/fonts/NotoSansKR-OFL.txt",
        license_rel="assets/claw_and_blade/LICENSE.txt",
        attribution_rel="assets/ATTRIBUTION.md",
    ),
    "royal-banquet": ProjectSpec(
        name="royal-banquet",
        folder="royal-banquet",
        music_rel="audio/music_loop.wav",
        font_rel="assets/fonts/NotoSansKR-Regular.ttf",
        ofl_rel="assets/fonts/NotoSansKR-OFL.txt",
        license_rel="assets/claw_and_blade/LICENSE.txt",
        attribution_rel="assets/ATTRIBUTION.md",
    ),
}


def run(cmd: list[str], timeout: int = 300) -> None:
    print("$", " ".join(str(c) for c in cmd))
    result = subprocess.run(cmd, timeout=timeout, text=True, capture_output=True)
    if result.stdout.strip():
        print(result.stdout.strip()[-1600:])
    if result.stderr.strip():
        print(result.stderr.strip()[-1600:])
    if result.returncode != 0:
        raise SystemExit(f"command failed ({result.returncode}): {cmd[0]}")


def collect_glyphs(spec: ProjectSpec) -> str:
    project = spec.project
    chars: set[str] = set(chr(c) for c in range(0x20, 0x7F))
    chars.update("★☆·—…“”‘’（）[]{}<>→←↑↓■")
    exts = {".gd", ".tscn", ".tres", ".godot", ".cfg"}
    for base in (project / "scripts", project / "tests", project / "scenes"):
        if not base.exists():
            continue
        for path in base.rglob("*"):
            if path.is_file() and path.suffix in exts:
                chars.update(path.read_text(encoding="utf-8", errors="ignore"))
    project_file = project / "project.godot"
    chars.update(project_file.read_text(encoding="utf-8", errors="ignore"))
    chars = {c for c in chars if ord(c) >= 0x20 and c not in "\r\n"}
    return "".join(sorted(chars))


def build_project(spec: ProjectSpec) -> None:
    project = spec.project
    build = spec.build
    release = spec.release
    web_out = spec.web_out
    font_full = project / spec.font_rel
    music_wav = project / spec.music_rel

    if not GODOT.exists():
        raise SystemExit(f"Godot not found: {GODOT}")
    if not UVX.exists():
        raise SystemExit(f"uvx not found: {UVX}")
    if not font_full.exists() or not music_wav.exists():
        raise SystemExit(f"{spec.name}: source font or music missing; run tools/prepare_*.py first")

    build.mkdir(parents=True, exist_ok=True)
    if release.exists():
        shutil.rmtree(release)
    if web_out.exists():
        shutil.rmtree(web_out)

    ignore = shutil.ignore_patterns(
        ".godot", "addons", "tests", "docs", "build", "*.import", "*.uid",
        "README.md", "export_presets.cfg", ".DS_Store",
    )
    shutil.copytree(project, release, ignore=ignore)
    shutil.copy2(project / "export_presets.cfg", release / "export_presets.cfg")

    # Release-only project settings: no MCP helper / editor plugin.
    pg = release / "project.godot"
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
    glyph_text = collect_glyphs(spec)
    spec.glyphs.write_text(glyph_text, encoding="utf-8")
    print(f"[{spec.name}] glyph source characters: {len(glyph_text)}")
    run([
        str(UVX), "--from", "fonttools==4.55.0", "pyftsubset",
        str(font_full),
        f"--text-file={spec.glyphs}",
        f"--output-file={release / spec.font_rel}",
        "--layout-features=*",
        "--no-hinting",
    ])

    # 2) Music OGG (SFX wav files are tiny and stay wav).
    music_rel_in_release = Path(spec.music_rel).with_suffix(".ogg")
    ogg = release / music_rel_in_release
    run([
        str(UVX), "--with", "soundfile", "python", "-c",
        "import soundfile as sf; "
        f"d, sr = sf.read(r'{music_wav}'); "
        f"sf.write(r'{ogg}', d, sr, format='OGG', subtype='VORBIS')",
    ])
    wav_copy = release / spec.music_rel
    if wav_copy.exists():
        wav_copy.unlink()
    audio_gd = release / "scripts" / "autoload" / "audio.gd"
    audio_gd.write_text(
        audio_gd.read_text(encoding="utf-8").replace("music_loop.wav", "music_loop.ogg"),
        encoding="utf-8",
    )

    # 3) Import + export (nothreads template, no COOP/COEP server needed).
    run([str(GODOT), "--headless", "--path", str(release), "--import"], timeout=300)
    (release / "build" / "web").mkdir(parents=True, exist_ok=True)
    run([
        str(GODOT), "--headless", "--path", str(release),
        "--export-release", "Web", "build/web/index.html",
    ], timeout=300)

    exported = release / "build" / "web"
    if not (exported / "index.html").exists():
        raise SystemExit(f"{spec.name}: export finished without build/web/index.html")
    shutil.copytree(exported, web_out)

    # License/attribution next to the web build.
    for rel, target in (
        (spec.license_rel, "LICENSE.txt"),
        (spec.attribution_rel, "ATTRIBUTION.md"),
        (spec.ofl_rel, "NotoSansKR-OFL.txt"),
    ):
        src = project / rel
        if not src.exists():
            raise SystemExit(f"{spec.name}: missing {rel}")
        shutil.copy2(src, web_out / target)

    print(f"\n[{spec.name}] Web build: {web_out}")
    total = 0
    gzip_total = 0
    for p in sorted(web_out.iterdir()):
        if not p.is_file():
            continue
        size = p.stat().st_size
        total += size
        gz = len(gzip.compress(p.read_bytes(), compresslevel=9)) if p.stat().st_size > 50000 else 0
        gzip_total += gz
        extra = f"  gzip {gz / 1024 / 1024:5.2f} MB" if gz else ""
        print(f"  {p.name:28s} {size / 1024:9.1f} KB{extra}")
    print(f"  {'TOTAL':28s} {total / 1024 / 1024:9.2f} MB  gzip {gzip_total / 1024 / 1024:.2f} MB")
    print(f"  font subset: {(release / spec.font_rel).stat().st_size / 1024:.1f} KB")
    print(f"  music ogg:   {ogg.stat().st_size / 1024:.1f} KB\n")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build web releases for Claw & Blade Lab.")
    parser.add_argument("--only", choices=sorted(SPECS.keys()), default=None)
    args = parser.parse_args()
    names = [args.only] if args.only else ["four-banners", "royal-banquet"]
    for name in names:
        build_project(SPECS[name])


if __name__ == "__main__":
    try:
        main()
    except subprocess.TimeoutExpired as exc:
        print(f"timeout: {exc}", file=sys.stderr)
        raise SystemExit(1)
