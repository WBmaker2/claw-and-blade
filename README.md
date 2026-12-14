# Claw & Blade Lab

**웹에서 실행**
- 네 개의 깃발(본편): <https://wbmaker2.github.io/claw-and-blade/>
- 왕의 만찬(프로토타입): <https://wbmaker2.github.io/claw-and-blade/royal-banquet/>

`Claw & Blade – Medieval Asset Pack`으로 만드는 교육용 게임 프로젝트 모음입니다.

| 단계 | 게임 | 상태 | 폴더 |
|---|---|---|---|
| Phase 1 | **왕의 만찬** — 비례 퍼즐 | v0.1 프로토타입 · 자가 QA · 웹 빌드·배포 | [`royal-banquet/`](royal-banquet/) |
| Phase 2 | **네 개의 깃발** — 분수·넓이 측량 퍼즐 | **v0.2** · 유언 5개(15별) · 플레이 기록 · 문양 · 4:3+1.15 · 웹 배포 | [`four-banners/`](four-banners/) |

## 왜 두 개인가

- **왕의 만찬**은 UI 아이콘만으로 완성되므로, 폰트·사운드·버튼·터치 파이프라인을 먼저 검증하는 2주 프로토타입입니다.
- **네 개의 깃발**은 지도·건물·캐릭터를 모두 쓰는 본편입니다. B에서 UI 파이프라인을 검증한 뒤, 12×10 영지와 분수 유언·울타리 검증으로 구현했고 v0.2에서 유언 4·5, 로컬 플레이 기록, 가문 문양, 4:3+글자 1.15배 마감을 더했습니다.

## 공통 도구

```bash
python3 tools/prepare_assets.py        # 원본 팩 → royal-banquet/assets
python3 tools/prepare_four_banners.py # 원본 팩 → four-banners/assets
python3 tools/make_audio.py            # CC0 UI 톤 생성
python3 tools/build_web.py             # 두 프로젝트 웹 릴리스 빌드 (--only four-banners|royal-banquet)
bash tools/deploy_pages.sh             # gh-pages로 공동 배포 (A 루트, B /royal-banquet/)
```

원본 팩은 `/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade`에 있으며, 프로젝트에는 게임에 쓰는 파일만 정리해 넣습니다.

## 문서

- [`royal-banquet/README.md`](royal-banquet/README.md)
- [`royal-banquet/docs/IMPLEMENTATION_PLAN.md`](royal-banquet/docs/IMPLEMENTATION_PLAN.md)
- [`royal-banquet/docs/ASSET_ANALYSIS.md`](royal-banquet/docs/ASSET_ANALYSIS.md)
- [`royal-banquet/docs/UPDATELOG.md`](royal-banquet/docs/UPDATELOG.md)
- [`four-banners/README.md`](four-banners/README.md)
- [`four-banners/docs/IMPLEMENTATION_PLAN.md`](four-banners/docs/IMPLEMENTATION_PLAN.md)
- [`four-banners/docs/IMPLEMENTATION_PLAN_v0.2.md`](four-banners/docs/IMPLEMENTATION_PLAN_v0.2.md) — P0~P2 계획·결과
- [`four-banners/docs/PLAYTEST.md`](four-banners/docs/PLAYTEST.md) — 사람 플레이 테스트 대본
- [`four-banners/docs/PLAYTEST_RESULTS.md`](four-banners/docs/PLAYTEST_RESULTS.md) — 자가 QA·웹 검증·사람 테스트 표
- [`four-banners/docs/UPDATELOG.md`](four-banners/docs/UPDATELOG.md)

## 라이선스

- 아트: SPIRIT CLAW, *Claw & Blade v3.0*. 개인·교육·상업 사용 가능. 원본 팩 재배포/AI 학습 금지.
- 폰트: Noto Sans KR (OFL).
- 사운드: 이 프로젝트에서 직접 합성한 CC0.
