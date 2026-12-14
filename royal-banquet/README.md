# 왕의 만찬 (Royal Banquet)

`Claw & Blade` 에셋으로 만든 **비례 퍼즐** 프로토타입입니다.
4인분 조리법을 손님 수에 맞게 늘려, 같은 비율로 세 상을 차립니다.

- 엔진: Godot 4.8 (GL Compatibility)
- 화면: 1280×720, 가로 / 데스크톱·태블릿·웹 목표
- 언어: 한국어
- 웹에서 실행: <https://wbmaker2.github.io/claw-and-blade/royal-banquet/>

## 실행

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path "/Volumes/ External Drive 256G/Dev2/godot/claw-and-blade/royal-banquet"
```

에디터에서 열려면 같은 경로에 `--editor`를 붙입니다.

## 웹 빌드

- 공개 주소: <https://wbmaker2.github.io/claw-and-blade/royal-banquet/>
- 로컬 산출물: `build/web/` (저장소에는 `gh-pages` 브랜치의 `/royal-banquet/`로 배포)
- 빌드: `python3 tools/build_web.py --only royal-banquet` (상위 `claw-and-blade` 폴더에서)
- 배포: `bash tools/deploy_pages.sh` (네 개의 깃발은 루트, 왕의 만찬은 `/royal-banquet/`)
- 릴리스 사본에서 `addons/godot_ai`와 `_mcp_game_helper`를 제거하고, 폰트를 게임 문자열 301자로 서브셋(167KB), 음악을 OGG(180KB)로 바꿉니다. `index.pck` 1.26MB, 전체 gzip 약 10.32MB.
- 웹 확인: 타이틀 → 1상 빵 2·고기 1·포도 2 → `봉사하기` ★★★ → 2상(손님 8명) 전환.

## 조작

| 입력 | 동작 |
|---|---|
| 마우스/터치 | 접시의 ＋/－, 봉사하기, 힌트 |
| 1 / 2 / 3 | 빵 / 고기(버섯) / 포도 한 몫 더 |
| Q / W / E | 빵 / 고기(버섯) / 포도 한 몫 빼기 |
| Enter | 봉사하기 |
| H | 힌트 |
| Esc | 일시정지 |

## 규칙

- 1상: 손님 4명, 빵 2 · 고기 1 · 포도 2 (그대로)
- 2상: 손님 8명, 빵 4 · 고기 2 · 포도 4 (2배)
- 3상: 손님 12명, 빵 6 · 버섯 3 · 포도 6 (3배, 고기→버섯)
- 별 3개: 첫 시도 성공 + 힌트 없음 + 촛불 22% 이상
- 설정에서 **느긋한 만찬**을 켜면 시간 제한이 사라집니다.

## 개발·검증

- Godot 4.8 · godot-ai 4.6.1 MCP (`addons/godot_ai`, 에디터에서 연결).
- 자동 테스트 15개 통과: 조리법 9, 상 데이터 5, 폰트 1 (`tests/`).
- 자가 QA: 타이틀 → 3개 상 → 9별 결과, 실패/타임아웃/힌트/설정/다시 차리기.
- 웹 빌드·공개 배포 완료(위 주소). 소리는 자동화 환경에서 귀로 확인하지 않았습니다.
- 아직 외부 3~5인 플레이 테스트는 하지 않았습니다.
- 릴리스 정리(애드온/MCP 제거, 폰트 서브셋, 음악 OGG)는 `tools/build_web.py`가 처리합니다.

## 폴더

- `assets/` — 원본 팩에서 게임에 쓰는 파일만 정리 복사 (`../tools/prepare_assets.py`)
- `audio/` — 직접 합성한 CC0 톤 (`../tools/make_audio.py`)
- `fonts/` — Noto Sans KR (OFL)
- `scenes/`, `scripts/`, `tests/`
- `docs/IMPLEMENTATION_PLAN.md`, `docs/ASSET_ANALYSIS.md`, `docs/UPDATELOG.md`

## 라이선스

- 아트: SPIRIT CLAW, *Claw & Blade v3.0*. 개인·교육·상업 사용 가능, 원본 팩 재배포/AI 학습 금지. `assets/claw_and_blade/LICENSE.txt` 참고.
- 폰트: Noto Sans KR, SIL Open Font License 1.1. `assets/fonts/NotoSansKR-OFL.txt` 참고.
- 사운드: 이 프로젝트에서 직접 합성한 CC0.
