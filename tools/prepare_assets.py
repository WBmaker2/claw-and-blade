#!/usr/bin/env python3
"""Copy the Claw & Blade assets used by the Royal Banquet prototype.

Source pack (do not edit):
    /Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade

Output:
    claw-and-blade/royal-banquet/assets/

The source pack contains spaces, double extensions and a few leading-space
filenames. This script is the single place that knows those quirks; the game
only ever loads clean res:// paths.
"""

from __future__ import annotations

import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = Path("/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade")
DST = ROOT / "royal-banquet" / "assets"

# (source relative path, destination relative path)
COPIES: list[tuple[str, str]] = [
    # Characters (128 px busts read best at 1x on a 1280x720 canvas)
    ("Characters/Character - 128 x 128/character_017.png", "art/characters/chef.png"),
    ("Characters/Character - 128 x 128/character_031.png", "art/characters/king.png"),
    ("Characters/Character - 128 x 128/character_002.png", "art/characters/knight.png"),
    ("Characters/Character - 128 x 128/character_019.png", "art/characters/noble.png"),
    ("Characters/Character - 128 x 128/character_036.png", "art/characters/elf.png"),
    ("Characters/Character - 128 x 128/character_026.png", "art/characters/pirate.png"),
    ("Characters/Character - 128 x 128/character_034.png", "art/characters/monk.png"),
    # Food
    ("Icons/Food/food_012_bread.png", "art/food/bread.png"),
    ("Icons/Food/food_009_meat_raw.png.png", "art/food/meat.png"),
    ("Icons/Food/food_020_grapes.png", "art/food/grapes.png"),
    ("Icons/Food/food_010_mushroom.png.png", "art/food/mushroom.png"),
    ("Icons/Food/food_015_cheese.png", "art/food/cheese.png"),
    ("Icons/Food/food_017_apple.png", "art/food/apple.png"),
    ("Icons/Food/food_044_fish.png", "art/food/fish.png"),
    ("Icons/Food/food_016_honey.png", "art/food/honey.png"),
    # Kitchen tools
    ("Icons/Tools/tools_022_cauldron.png", "art/tools/cauldron.png"),
    ("Icons/Tools/tools_040_fire.png", "art/tools/fire.png"),
    ("Icons/Tools/tools_033_bowl.png", "art/tools/bowl.png"),
    ("Icons/Tools/tools_032_ladle.png", "art/tools/ladle.png"),
    ("Icons/Tools/tools_029_knife.png", "art/tools/knife.png"),
    ("Icons/Tools/tools_024_wine_glass.png", "art/tools/wine.png"),
    ("Icons/Tools/tools_023_horn.png", "art/tools/horn.png"),
    ("Icons/Tools/tools_025_stove.png", "art/tools/stove.png"),
    ("Icons/Tools/tools_026_frying_pan.png", "art/tools/pan.png"),
    ("Icons/Tools/tools_027_soup_pot.png", "art/tools/pot.png"),
    # Banners
    ("GUI/bannner/paper_banner_192x64.png", "art/gui/banner_paper_wide.png"),
    ("GUI/bannner/paper_banner_192x192.png", "art/gui/banner_paper_square.png"),
    ("GUI/bannner/wood_banner_192x64.png", "art/gui/banner_wood_wide.png"),
    ("GUI/bannner/wood_banner_192x192.png", "art/gui/banner_wood_square.png"),
    # Buttons (the 192x64 red button has a leading space in the pack)
    ("GUI/button/192X64_button/green_button_normal_192x64.png", "art/gui/button_green_wide.png"),
    ("GUI/button/192X64_button/green_button_pressed_192x64.png", "art/gui/button_green_wide_pressed.png"),
    ("GUI/button/192X64_button/ red_button_normal_192x64.png", "art/gui/button_red_wide.png"),
    ("GUI/button/192X64_button/red_button_pressed_192x64.png", "art/gui/button_red_wide_pressed.png"),
    ("GUI/button/64x64_button/blue_button_normal_64x64.png", "art/gui/button_blue_small.png"),
    ("GUI/button/64x64_button/blue_button_pressed_64x64.png", "art/gui/button_blue_small_pressed.png"),
    ("GUI/button/64x64_button/red_button_normal_64x64.png", "art/gui/button_red_small.png"),
    ("GUI/button/64x64_button/red_button_pressed_64x64.png", "art/gui/button_red_small_pressed.png"),
    # Icon states
    ("GUI/icon/plus_regular.png", "art/gui/icon_plus.png"),
    ("GUI/icon/plus_pressed.png", "art/gui/icon_plus_pressed.png"),
    ("GUI/icon/plus_disable.png", "art/gui/icon_plus_disabled.png"),
    ("GUI/icon/minus_regular.png", "art/gui/icon_minus.png"),
    ("GUI/icon/minus_pressed.png", "art/gui/icon_minus_pressed.png"),
    ("GUI/icon/minus_disable.png", "art/gui/icon_minus_disabled.png"),
    ("GUI/icon/close_regular.png", "art/gui/icon_close.png"),
    ("GUI/icon/settings_regular.png", "art/gui/icon_settings.png"),
    ("GUI/icon/sound_on_regular.png", "art/gui/icon_sound_on.png"),
    ("GUI/icon/sound_off_regular.png", "art/gui/icon_sound_off.png"),
    ("GUI/icon/lock_on_regular.png", "art/gui/icon_lock_on.png"),
    ("GUI/icon/lock_off_regular.png", "art/gui/icon_lock_off.png"),
    # Buildings + terrain
    ("Buildings/Castle/castle_red.png", "art/world/castle_red.png"),
    ("Buildings/House/house_1_red.png", "art/world/house_red.png"),
    ("Buildings/Tower/tower_red.png", "art/world/tower_red.png"),
    ("Buildings/Bridge/bridge_3x1.png", "art/world/bridge.png"),
    ("Tilemaps/Grounds/ground_all.png", "art/world/ground_all.png"),
    ("Tilemaps/Grounds/ground_grass_dirt_light.png", "art/world/grass.png"),
    ("Tilemaps/Trees/trees_all.png", "art/world/trees_all.png"),
]

# Digits 0-9 (regular state) are used by the count displays.
for digit in range(10):
    COPIES.append(
        (f"GUI/icon/number_{digit}_regular.png", f"art/gui/digit_{digit}.png")
    )


def copy_file(src_rel: str, dst_rel: str, manifest: list[dict]) -> None:
    src = SRC / src_rel
    dst = DST / dst_rel
    if not src.exists():
        raise SystemExit(f"missing source asset: {src}")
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
        copy_file(src_rel, dst_rel, manifest)

    # Font (Noto Sans KR is OFL and covers the full Hangul syllable block).
    font_dir = ROOT.parent / "coin-rush"
    font_files = [
        ("tools/font-source/NotoSansKR.ttf", "fonts/NotoSansKR-Regular.ttf"),
        ("fonts/OFL.txt", "fonts/NotoSansKR-OFL.txt"),
    ]
    for src_rel, dst_rel in font_files:
        src = font_dir / src_rel
        if not src.exists():
            raise SystemExit(f"missing font: {src}")
        dst = DST / dst_rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        manifest.append(
            {
                "source": str(src),
                "output": str(dst.relative_to(ROOT)),
                "bytes": dst.stat().st_size,
            }
        )

    # License + readme travel with the art so the pack terms are always visible.
    for src_name, dst_name in (("License.txt", "LICENSE.txt"), ("README.txt", "README.txt")):
        src = SRC / "Documentation" / src_name
        if src.exists():
            dst = DST / "claw_and_blade" / dst_name
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            manifest.append(
                {
                    "source": str(src),
                    "output": str(dst.relative_to(ROOT)),
                    "bytes": dst.stat().st_size,
                }
            )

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

    attribution = """# 아트 출처

- **Claw & Blade – Medieval Asset Pack v3.0**, SPIRIT CLAW (https://spiritclaw.com/)
- 라이선스: Spirit Claw Free Asset License. 개인·교육·상업 프로젝트 사용 가능.
  원본 에셋 팩의 재판매·재배포, AI 학습 사용은 금지됩니다.
- 이 프로젝트에는 게임에 필요한 일부 파일만 정리해 복사했습니다.
  원본 팩: `/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade`

# 폰트

- **Noto Sans KR** (SIL Open Font License 1.1). `fonts/NotoSansKR-OFL.txt` 참고.
"""
    (DST / "ATTRIBUTION.md").write_text(attribution, encoding="utf-8")

    print(f"prepared {len(manifest)} files in {DST}")


if __name__ == "__main__":
    main()
