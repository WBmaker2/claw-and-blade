# 네 개의 깃발 (Claw & Blade Lab)

**웹에서 실행: <https://wbmaker2.github.io/claw-and-blade/>**

`Claw & Blade – Medieval Asset Pack`으로 만든 **분수·넓이 측량 퍼즐**입니다.
영주의 유언장에 적힌 분수대로 12×10 영지(120칸)를 네 가문의 땅으로 나눕니다. (v0.2 · 유언 5개 · 최대 ★ 15)

> 이 저장소는 **네 개의 깃발 단독 저장소**입니다. 같은 에셋 팩으로 만든 자매 게임 **왕의 만찬**은 별도 저장소에서 관리합니다.
> - 저장소: <https://github.com/WBmaker2/royal-banquet>
> - 웹에서 실행: <https://wbmaker2.github.io/royal-banquet/>
> - 두 게임은 에셋과 분위기만 공유하며 진행·저장·배포가 독립되어 있습니다.

## 실행

```bash
GODOT="/Volumes/ External Drive 256G/Download-Ex/Godot.app/Contents/MacOS/Godot"
"$GODOT" --path "/Volumes/ External Drive 256G/Dev2/godot/claw-and-blade/four-banners"
```

## 공통 도구 (이 저장소)

```bash
python3 tools/prepare_four_banners.py  # 원본 팩 → four-banners/assets
python3 tools/build_web.py             # 네 개의 깃발 웹 릴리스 빌드
bash tools/deploy_pages.sh             # 이 저장소 gh-pages로 배포
```

원본 팩은 `/Volumes/ External Drive 256G/Dev2/godot/ClawAndBlade`에 있으며, 프로젝트에는 게임에 쓰는 파일만 정리해 넣습니다.

## 문서

- [`four-banners/README.md`](four-banners/README.md) — 조작·규칙·플레이 기록·웹 빌드
- [`four-banners/docs/IMPLEMENTATION_PLAN.md`](four-banners/docs/IMPLEMENTATION_PLAN.md) — v0.1~v0.2 구현 계획·결과
- [`four-banners/docs/IMPLEMENTATION_PLAN_v0.2.md`](four-banners/docs/IMPLEMENTATION_PLAN_v0.2.md) — P0~P2 계획·결과
- [`four-banners/docs/PLAYTEST.md`](four-banners/docs/PLAYTEST.md) — 사람 플레이 테스트 대본
- [`four-banners/docs/PLAYTEST_RESULTS.md`](four-banners/docs/PLAYTEST_RESULTS.md) — 자가 QA·웹 검증·사람 테스트 표
- [`four-banners/docs/UPDATELOG.md`](four-banners/docs/UPDATELOG.md) — 업데이트 내역

## 라이선스

- 아트: SPIRIT CLAW, *Claw & Blade v3.0*. 개인·교육·상업 사용 가능. 원본 팩 재배포/AI 학습 금지.
- 폰트: Noto Sans KR (OFL).
- 사운드: 이 프로젝트에서 직접 합성한 CC0.
