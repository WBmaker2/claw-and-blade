#!/usr/bin/env python3
"""Copy the Claw & Blade assets used by Four Banners.

Source pack:
    /Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade

Output:
    claw-and-blade/four-banners/assets/
"""

from __future__ import annotations

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = Path("/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade")
DST = ROOT / "four-banners" / "assets"

COPIES: list[tuple[str, str]] = [
    # Houses (four claimant colours)
    ("Buildings/House/house_1_red.png", "art/houses/red.png"),
    ("Buildings/House/house_1_green.png", "art/houses/green.png"),
    ("Buildings/House/house_1_blue.png", "art/houses/blue.png"),
    ("Buildings/House/house_1_yellow.png", "art/houses/yellow.png"),
    ("Buildings/Castle/castle_red.png", "art/world/castle_red.png"),
    ("Buildings/Bridge/bridge_3x1.png", "art/world/bridge.png"),
    ("Tilemaps/Trees/trees_all.png", "art/world/trees_all.png"),
    ("Tilemaps/Grounds/ground_all.png", "art/world/ground_all.png"),
    # Characters
    ("Characters/Character - 128 x 128/character_002.png", "art/characters/red.png"),
    ("Characters/Character - 128 x 128/character_022.png", "art/characters/green.png"),
    ("Characters/Character - 128 x 128/character_019.png", "art/characters/blue.png"),
    ("Characters/Character - 128 x 128/character_031.png", "art/characters/yellow.png"),
    ("Characters/Character - 128 x 128/character_034.png", "art/characters/surveyor.png"),
    # Banners / buttons
    ("GUI/bannner/paper_banner_192x64.png", "art/gui/banner_paper_wide.png"),
    ("GUI/bannner/paper_banner_192x192.png", "art/gui/banner_paper_square.png"),
    ("GUI/bannner/wood_banner_192x64.png", "art/gui/banner_wood_wide.png"),
    ("GUI/button/192X64_button/green_button_normal_192x64.png", "art/gui/button_green_wide.png"),
    ("GUI/button/192X64_button/green_button_pressed_192x64.png", "art/gui/button_green_wide_pressed.png"),
    # GUI icons
    ("GUI/icon/close_regular.png", "art/gui/icon_close.png"),
    ("GUI/icon/settings_regular.png", "art/gui/icon_settings.png"),
    ("GUI/icon/sound_on_regular.png", "art/gui/icon_sound_on.png"),
    ("GUI/icon/sound_off_regular.png", "art/gui/icon_sound_off.png"),
    ("GUI/icon/lock_on_regular.png", "art/gui/icon_lock_on.png"),
    ("GUI/icon/flag_cursor_variant1.png", "art/gui/flag_1.png"),
    ("GUI/icon/flag_cursor_variant2.png", "art/gui/flag_2.png"),
    # Icons
    ("Icons/Tools/tools_018_feather.png", "art/icons/feather.png"),
    ("Icons/Tools/tools_010_scroll_red.png", "art/icons/scroll.png"),
    ("Icons/Tools/tools_009_letter.png", "art/icons/letter.png"),
    ("Icons/Potions/potion_003_small_blue.png", "art/icons/ink.png"),
]


def copy_file(src: Path, dst: Path, manifest: list[dict]) -> None:
    if not src.exists():
        raise SystemExit(f"missing source: {src}")
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)
    manifest.append(
        {
            "source": str(src),
            "output": str(dst.relative_to(ROOT)),
            "bytes": dst.stat().st_size,
        }
    )


def main() -> None:
    if not SRC.exists():
        raise SystemExit(f"asset pack not found: {SRC}")
    manifest: list[dict] = []
    for src_rel, dst_rel in COPIES:
        copy_file(SRC / src_rel, DST / dst_rel, manifest)

    # Fonts and CC0 tones are project assets already kept in this repository.
    # Preserve them across asset-pack refreshes; no sibling repository needed.
    for name in ("NotoSansKR-Regular.ttf", "NotoSansKR-OFL.txt"):
        existing = DST / "fonts" / name
        if not existing.exists():
            raise SystemExit(f"missing project font asset: {existing}")
        manifest.append(
            {
                "source": "project asset",
                "output": str(existing.relative_to(ROOT)),
                "bytes": existing.stat().st_size,
            }
        )
    audio_dir = DST / "audio"
    if audio_dir.exists():
        for wav in sorted(audio_dir.glob("*.wav")):
            manifest.append(
                {
                    "source": "project asset",
                    "output": str(wav.relative_to(ROOT)),
                    "bytes": wav.stat().st_size,
                }
            )

    for name, dst_name in (("License.txt", "LICENSE.txt"), ("README.txt", "README.txt")):
        src = SRC / "Documentation" / name
        if src.exists():
            copy_file(src, DST / "claw_and_blade" / dst_name, manifest)

    (DST / "manifest.json").write_text(
        json.dumps(
            {
                "pack": "Claw & Blade - Medieval Asset Pack v3.0 (SPIRIT CLAW)",
                "source": str(SRC),
                "files": manifest,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )

    (DST / "ATTRIBUTION.md").write_text(
        """# 아트 출처

- **Claw & Blade – Medieval Asset Pack v3.0**, SPIRIT CLAW (https://spiritclaw.com/)
- 라이선스: Spirit Claw Free Asset License. 개인·교육·상업 사용 가능.
  원본 팩 재판매·재배포, AI 학습 사용은 금지됩니다.
- 원본: `/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade`

# 폰트·소리

- **Noto Sans KR** (SIL Open Font License 1.1). `fonts/NotoSansKR-OFL.txt`.
- 효과음·음악: 이 프로젝트에서 직접 합성한 CC0.
""",
        encoding="utf-8",
    )
    print(f"prepared {len(manifest)} files in {DST}")


if __name__ == "__main__":
    main()
