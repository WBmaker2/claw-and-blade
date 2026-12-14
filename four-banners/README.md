# 네 개의 깃발 (Four Banners)

`Claw & Blade` 에셋으로 만든 **측량 퍼즐**입니다.
영주의 유언장에 적힌 분수대로, 12×10 영지(120칸)를 네 가문의 땅으로 나눕니다.

- 엔진: Godot 4.8 (GL Compatibility)
- 화면: 1280×720, 가로 / 데스크톱·태블릿 목표
- 언어: 한국어
- 웹에서 실행: <https://wbmaker2.github.io/claw-and-blade/> (네 개의 깃발 웹 빌드)

## 실행

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path "/Volumes/ External Drive 256G/Dev2/godot/claw-and-blade/four-banners"
```

## 웹 빌드

- 공개 주소: <https://wbmaker2.github.io/claw-and-blade/>
- 로컬 산출물: `build/web/` (저장소에는 `gh-pages` 브랜치로 배포)
- 빌드: `python3 tools/build_web.py` (상위 `claw-and-blade` 폴더에서)
- 로컬 확인: `python3 -m http.server 8095 --directory four-banners/build/web`
- 웹 릴리스에서는 `addons/godot_ai`와 `_mcp_game_helper`를 제거하고, 폰트를 게임 문자열 317자로 서브셋(171KB), 음악을 OGG(180KB)로 바꿉니다. pck 1.11MB, wasm 31.26MB(gzip 9.12MB), 전체 gzip 약 10.22MB.
- nothreads 빌드라 COOP/COEP 서버 헤더가 필요 없습니다.
- 1024×768(4:3)에서는 16:9 콘텐츠를 1024×576으로 중앙 배치하고 위아래 96px 여백을 둡니다. 글자가 작아지면 설정의 `글자 크게`(1.15배)를 쓰면 됩니다. 4:3 + 1.15배 조합은 아직 실측하지 않았습니다.

## 유언

| 유언 | 붉은 가문 | 초록 가문 | 푸른 가문 | 왕실 |
|---|---|---|---|---|
| 1 | 전체의 1/2 = 60칸 | 남은 땅의 1/2 = 30칸 | 남은 땅의 1/2 = 15칸 | 나머지 15칸 |
| 2 | 전체의 1/2 = 60칸 | 남은 땅의 1/2 = 30칸 | 남은 땅의 1/2 = 15칸 | 나머지 15칸 |
| 3 | 전체의 1/2 = 60칸 | 남은 땅의 3/5 = 36칸 | 남은 땅의 1/2 = 12칸 | 나머지 12칸 |

- 1·2번 유언은 120칸을 60/30/15/15로 나눕니다. 2번에는 강이 있고 다리 한 칸으로만 건널 수 있습니다.
- 3번 유언은 “남은 땅의 3/5”을 써서 60/36/12/12를 만듭니다.
- 각 가문의 집(2×3칸)은 반드시 그 가문의 땅 안에 있어야 합니다.
- 모든 땅에 집이 하나씩 있어야 하고, 한 땅에 집이 여러 채 있으면 안 됩니다.
- 울타리는 타일 **경계**에 긋습니다. 바깥 경계는 이미 울타리입니다.

## 조작

| 입력 | 동작 |
|---|---|
| 마우스/터치 | 경계를 클릭하거나 드래그해 울타리 긋기/지우기 |
| 마우스/터치 | `측량` 도구에서 땅을 클릭해 넓이 재기 |
| 화살표 | 격자 커서 이동 (처음 누르면 커서가 나타남) |
| Space | 커서 칸의 **위 경계**를 긋기/지우기. 측량 도구에서는 그 칸 측량 |
| Enter | 커서 칸의 **왼쪽 경계**를 긋기/지우기. 측량 도구에서는 그 칸 측량 |
| M | 측량 도구 |
| F | 울타리 도구 |
| R | 되돌리기 |
| C | 모두 지우기 |
| S | 봉인하기 |
| H | 힌트 |
| Esc | 일시정지 |

- 키보드 울타리: 모든 안쪽 경계는 `Space`(위 경계)와 `Enter`(왼쪽 경계)로 그을 수 있습니다. 오른쪽 경계는 오른쪽 칸으로 이동해 `Enter`, 아래 경계는 아래 칸으로 이동해 `Space`를 누릅니다. 커서 칸에는 `Space`/`Enter` 표시와 두 경계 색이 보입니다.
- 마우스를 움직이면 키보드 커서가 잠시 숨고, 다시 화살표를 누르면 나타납니다. 바깥 경계·강·집 안 경계는 커서로 눌러도 그을 수 없고 안내 문구가 나옵니다.
- 측량 잉크는 기본 3회, 설정의 `잉크 넉넉히`를 켜면 4회입니다.
- 측량 도구에서 땅 위를 지나가면 땅의 윤곽이 무료로 보입니다. 클릭해 칸 수를 확인할 때 잉크 1회를 씁니다.
- 별 3개: 첫 봉인 성공 + 힌트 없음 + 측량 2회 이하.

## 폴더

- `assets/` — 원본 팩에서 쓰는 파일만 정리 복사 (`../tools/prepare_four_banners.py`)
- `assets/fonts/` — Noto Sans KR (OFL)
- `assets/audio/` — 직접 합성한 CC0 톤
- `scripts/core/` — 유언 데이터, 분수 목표, flood-fill/봉인 검증
- `scripts/map/` — 12×10 지도, 강/다리, 집, 울타리, 입력
- `scripts/ui/` — 유언장 카드, 설정, 일시정지, 피드백
- `tests/` — 유언 데이터·솔버·폰트 테스트 13개
- `docs/IMPLEMENTATION_PLAN.md`, `docs/PLAYTEST.md`, `docs/PLAYTEST_RESULTS.md`, `docs/UPDATELOG.md`
- `docs/screenshots/` — 웹 빌드 검증 스크린샷

## 개발·검증

- Godot 4.8 · godot-ai 4.6.1 MCP (`addons/godot_ai`, 에디터에서 연결).
- 자동 테스트 **13개 통과**: 유언 데이터 4, 솔버 8, 폰트 1.
- 자가 QA: 3개 유언의 정답 배치(60/30/15/15, 60/30/15/15, 60/36/12/12), 9별 결과, 실패 보고서(“같은 땅”), 측량/힌트/일시정지/설정, 1.15배 글자 크기.
- 키보드 커서 QA: 화살표 이동, `Space`/`Enter`로 1번 유언 21개 울타리 완성→별 3, 측량 도구에서 화살표+`Space`로 잉크 2·하이라이트 120칸, 바깥/강 경계 거부·다리 경계 허용, 마우스 움직임 시 커서 숨김.
- 키보드 전용 자동 완주: 타이틀 `Enter` → 3개 유언(울타리 21·21·20개) → “측량 명인” ★ 9/9 → `다시 측량` `Enter` 재시작, `Esc`/`Enter` 일시정지·복귀.
- 웹 빌드 브라우저 검증(ego-browser): 1280×720에서 **실제 포인터 클릭**으로 3개 유언 완주·★ 9/9, 키보드 커서 `Space`/`Enter` 라벨, 1024×768 4:3 레터박스 확인.
- 아직 실제 참가자 3~5인 플레이 테스트와 4:3 + 글자 크게 1.15배 조합 실측은 하지 않았습니다. 검증 기록은 `docs/PLAYTEST_RESULTS.md`.
- 플레이 테스트 대본: `docs/PLAYTEST.md`
- 웹 릴리스 정리(애드온 제거, 폰트 서브셋, 음악 OGG)는 `tools/build_web.py`가 처리합니다.

## 라이선스

- 아트: SPIRIT CLAW, *Claw & Blade v3.0*. 개인·교육·상업 사용 가능, 원본 팩 재배포/AI 학습 금지. `assets/claw_and_blade/LICENSE.txt` 참고.
- 폰트: Noto Sans KR, SIL Open Font License 1.1.
- 사운드: 이 프로젝트에서 직접 합성한 CC0.
- 팩 분석: [`../royal-banquet/docs/ASSET_ANALYSIS.md`](../royal-banquet/docs/ASSET_ANALYSIS.md)
