# 세계 예측기 — 다음 작업 시작 가이드

최종 갱신: 2026-12-04

## 한 줄 요약
인공지능프로그래밍실습 과제용 Windows 단독 실행 게임. 멸망한 시뮬레이션 세계를 탐험하며 단서를 모으고, 현실로 돌아와 보고서로 추론하는 횡스크롤 게임. 8시간 안에 완성이 목표.

## 현재 상태
- 완료
  - 이동·점프·카메라, 바닥 재질별(wet/mud) 이동 보정
  - 메뉴식 확률 전투, 징후 문장, 적 데이터 `data/enemies.json`, 맵 접촉 시작 (텍스트 UI 플레이스홀더)
  - 전투 확장: 매 턴 선택지 3개가 랜덤으로 바뀜(공격·방어·회피·강타·치료), 자원 "집중"(행동별 비용), 5초 원형 타이머, 시간 종료 시 화면의 선택지 중 랜덤 자동 선택. 스토리용 고정 선택지는 적 데이터 `options.fixed`로 지정
  - 조사 지점(E)과 단서 수첩(Q), 세계 1 단서 16개 `data/clues.json`, 장면 재시작 후에도 단서 유지
  - 단서 분석(수첩 안): 믿음/보류/의심 표시(Z/X/C), 단서 연결 모순/뒷받침(V), 추론 카드 만들기(R: 단서 2~3개 + 결론 후보 선택), 카드 목록(Tab, 삭제 Del). 결론 후보는 `data/inferences.json`(참 5개, 거짓 3개). 수첩은 정답 여부를 알려 주지 않으며, `ClueBook.evaluate_card()`가 보고서 단계에서 쓸 평가("valid"/"unsupported"/"wrong")를 이미 제공함
  - 보고서 시스템: 귀환 장치(맵 끝, E) 또는 전투 패배 시 보고 화면 → 원인 선택 → 근거 카드 첨부 → 등급·한 줄 코멘트·힌트 → 보급품 선택 → 새 시뮬레이션. B 이상이면 다음 세계 해금 안내(세계 2·3은 아직 없음). 점수 계산은 `scripts/report_logic.gd`, 설정은 `data/report.json`. 설계는 `design/03_보고서_설계.md`
  - 이동 장치 4종(사다리 W/S, 크랭크 승강기 E, 스파크 구간, 전력 레버·전자문)과 맵 상태 규칙(전력 레버는 매 판 초기화, 지름길은 영구). 시험장: `godot --path game scenes/gym.tscn` (R로 새 판). 맵 제작 도구는 `scripts/level_kit.gd`. 설계는 `design/04_세계1_레벨_설계.md`
  - **연속 맵 조립**: 글자 격자 구역 파일(`data/world1/*.txt` + `world.json`)을 읽어 하나의 큰 맵으로 만든다(`world_data.gd`, `world_builder.gd`, 장면 `scenes/world1.tscn`). 지금은 거리 + 병원 두 구역. 도달 가능성 자동 검사(`world_nav.gd`). 승강기는 정류장에서 E로 부를 수 있음. 실행: `godot --path game scenes/world1.tscn`
  - **타이틀·인트로·조작 안내·일시정지·저장**: 프로젝트 기본 장면은 이제 `scenes/title.tscn`(시작하기/이어하기/조작 방법/종료). 새로 시작하면 인트로(상사 소개 3쪽) → 세계 1 → 처음 한 번 조작 안내. Esc로 일시정지(계속하기/조작 방법/처음 화면으로/게임 종료). 진행 상황은 `user://save.json`에 자동 저장(`save_game.gd`: 단서·표시·연결·카드·해금·등급·보급품·지름길·안내 확인 여부). 깨진 파일은 거부하고 안내. 타이틀을 거쳐 시작했을 때만 자동 저장이 켜지므로(`SaveGame.autosave_enabled`) 테스트와 `scenes/world1.tscn` 직접 실행은 저장하지 않는다.
  - **대화 시스템**: 맵의 인물(노인 `O`, 간호사 `N`, `data/npcs.json`)에게 E로 말을 건다. 대화 파일은 `data/dialogue/*.dialogue`(Dialogue Manager 문법), 진행은 `dialogue_runner.gd`, 게임과의 연결은 `dialogue_bridge.gd`(`give_clue`, `has_clue`, `has_flag`, `set_permanent_flag`), 화면은 `dialogue_ui.gd`(옛 컴퓨터 창 모양, 글자가 하나씩 나옴, Enter 다음 / ↑↓·숫자 선택 / Esc 나가기). 대화 메뉴에 **[수첩의 단서를 보여 준다]**가 자동으로 붙고, 고른 단서의 `~ show_<단서id>` 분기(없으면 `~ show_default`)가 실행된다. 노인은 대화로 증언 단서 c를 주고 멈춘 차량(i)을 보여 주면 열쇠(영구 지름길 `elder_key`)를 준다. 간호사는 증언 단서 g를 주고 점검표(h)를 보여 주면 `nurse_trust`가 켜진다. 대화 규칙은 `dialogue_runner.gd` 맨 위 주석 참고.
  - 그래픽은 **보류 중**(사용자 결정). 방향만 정해 둠: Retro Diffusion은 유료라 쓰지 않고 직접 코드로 그린 도트를 쓴다. 사용자가 준 참고 이미지(겹겹이 쌓인 안개 낀 도시 배경, 밝은 배경 위 어두운 실루엣과 빛줄기, 옛 컴퓨터 창 모양 UI, 녹색 CRT, 보라·청록 도트 도시, 도트 초상화)를 분위기 기준으로 삼는다. 주인공은 그대로 따라 그리지 않는다. 폰트는 **Galmuri**(도트 한글, SIL OFL 1.1)로 바꾸기로 하고 `..\_external_review\galmuri\`에 받아 두었지만 **아직 적용 안 함**. `art/retro_diffusion_prompts.md`는 더 이상 쓰지 않는 초안.
  - `art/concepts/`에 출처를 모르는 그림 2개(`concept_street.png`, `concept_protagonists.png`, 2026-12-03 생성)가 저장소에 올라가지 않은 채로 있다.
- 임시 처리 (스토리 확정 후 바꿀 것)
  - 단서와 전투 징후의 연결: 지금은 F1 키로 징후 단계(0/1)를 수동 전환. 연결 규칙은 사용자가 나중에 확정하기로 함.
  - 처치 보상, 전투 후 맵의 적 처리: 이기면 적이 사라지고, 지면 시뮬레이션 재시작
  - 조사 지점 16개를 테스트 맵에 일렬로 배치(실제 구역 배치는 레벨 단계에서)
  - 단서의 시점(사건 전/중/후)은 설계 문서에 명시가 없어 제가 임의로 지정함. 확인 필요.
- 임시 처리 추가: 추론 결론 후보는 세계 1용만 있음. 화면 왼쪽 위의 "[F1] 징후 단계(임시)" 문구는 개발용이라 제품에서는 없애야 함.
- 미착수: 나머지 5개 구역(단서 12개가 맵에 없음, 약탈범·방송국 직원 대화도 그때), 효과음·음악, 현실 거점(3D), 세계 2·3, 그래픽(보류)
- 대화 파일(`.dialogue`)을 추가·수정하면 **먼저 `godot --headless --path game --import`를 한 번** 실행해야 한다(가져오기 결과는 저장소에 없어서 새로 받은 PC에서도 필요). 안 하면 대화 테스트가 실패한다.
- 대화의 한계(임시): 인물마다 말투·초상화·표정 없음, 전투로 이어지는 선택(약탈범)은 아직 없음, 증거 제시는 단서 id별로 분기를 직접 써야 함.
- **빌드(exe) 완료·검증됨**: `dist\세계 예측기.exe`(단일 파일 109MB)가 만들어지고 실행된다. 방법과 주의점은 `docs/BUILD.md`. 만든 뒤 `--headless -- --selfcheck`로 데이터·맵이 exe에 들어 있는지 확인한다(포함 설정을 빼면 맵이 빠져 점검이 실패함을 확인). 아이콘·파일 속성은 미적용(rcedit는 사용자 승인 후에만).

## 설계 문서
- `..\design\01_세계관_단서_설계.md` (v0.2): 세계 3개의 장소, 단서, 모순, 추론 카드
- `..\design\02_전투_설계.md`: 전투 규칙과 그래픽 단계에서 해결할 것
- 위 문서는 저장소 밖에 있다. 저장소에 포함하려면 `game\design`으로 옮길지 사용자에게 먼저 묻는다.

## 환경
- 저장소: https://github.com/gr187/world-predictor (비공개, main)
- 엔진: Godot 4.7.2 (winget 설치). 내보내기 템플릿 설치됨.
- 실행 파일: `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe`
  - 콘솔판: 같은 폴더의 `..._win64_console.exe`
- 게임 실행: `Godot_v4.7.2-stable_win64.exe --path game --windowed` (타이틀 화면부터 시작). 세계 1만 바로 보려면 끝에 `scenes/world1.tscn`, 장치 시험장은 `scenes/gym.tscn`.
- 테스트(콘솔판, `--headless --path game -s tests/<이름>.gd`): test_player, test_surface, test_battle, test_battle_flow, test_battle_timer, test_clues, test_investigation_flow, test_analysis, test_report, test_mechanics, test_dialogue_addon, test_world, test_save, test_menus, test_selfcheck, test_dialogue (16종, 확인 항목 544개)
- GitHub CLI: `C:\Program Files\GitHub CLI\gh.exe` (gr187로 로그인됨)
- 유료 AI API는 사용 불가.

## 외부 라이브러리 (도입한 것)
- **Dialogue Manager v4.2.0** (nathanhoad, MIT, Godot 4.6+). `addons/dialogue_manager/`에 원본 그대로 넣었고 라이선스 원문도 같은 폴더에 있다. 대화 파일(`.dialogue`)에서 우리 게임 함수를 조건(`[if has_clue("s1_f") /]`)과 동작(`$> give_clue("s1_c")`)으로 호출할 수 있다. 사용법과 우리 상태와의 연결 예는 `tests/test_dialogue_addon.gd` 참고.
  - 검토 결과: 런타임 코드에 네트워크·외부 실행 호출 없음. 에디터 전용 코드(`components/`, `views/`)만 GitHub 업데이트 확인(HTTP)과 `OS.shell_open`을 쓰며 내보낼 때 제외된다. 에디터를 열 때 업데이트를 확인하므로 `user://dialogue_manager_user_config.json`에 `check_for_updates=false`를 넣어 두었다(이 파일은 저장소에 없고 PC마다 다름). 조건·동작 평가에 `Expression`을 쓰므로 **신뢰할 수 없는 대화 파일은 불러오지 않는다**(우리가 쓴 파일만 사용).
  - 업데이트는 직접 하지 않는다. 새 버전이 필요하면 별도 폴더에 받아 같은 방식으로 검토한다.
- 검토용 복사본은 저장소 밖 `..\_external_review\`에 있다(지워도 됨).
- 사다리·스파크·레버·승강기를 주는 외부 애드온은 마땅한 것이 없어 직접 구현했다.

## 확정된 결정
- 조작: A/D 이동, Space 점프, W/S 사다리, E 조사·조작, Q 수첩, 전투는 1/2/3 또는 마우스(5초 안에 선택)
- 해상도: 480x270을 임시 사용. 최종 도트 크기는 그래픽 단계에서 확정.
- 이동·점프 수치는 현재 값 유지. 환경별(비, 진흙 등)로는 다르게 한다.
- 전투: 실시간 아님. 메뉴식 확률 전투, 징후는 문장으로만, 단서를 모을수록 징후가 구체적. 손맛은 탐험(맵 난이도, 오르기·잠수 등)에서.
- 최종 반전과 세계 간 복선은 이번 구현에서 제외.
- 그래픽은 마지막에 입힌다. 주인공·캐릭터·배경은 컨셉아트 시안을 여러 개 보여 주고 확인받은 뒤 작업. 전투 화면도 텍스트만이 아니라 플레이어·적 그래픽 연출이 필요.
- 모든 결정은 사용자에게 검증받고 진행한다.

## 다음에 할 일 (제안 순서)
1. **나머지 5개 구역 추가**(추천 다음 단계): 지하철, 물류센터(하역장), 배전소, 시청·방송국, 관측소를 같은 방식으로 `data/world1/`에 추가(구역 설계는 `design/04_세계1_레벨_설계.md` 4번). 아래쪽 구역은 거리 바닥 아래, 위쪽 구역은 시청·관측소. 전력 레버·전자문·스파크도 이때 실제로 쓰인다. 단서 16개를 모두 배치하고 `tests/test_world.gd`의 확인 대상 수를 갱신. 모두 만든 뒤 프로젝트 기본 장면을 `world1.tscn`으로 바꾸고 일렬 테스트 맵 관련 테스트를 정리.
1-1. 보고서 힌트 문장을 실제 구역에 맞춰 다듬기(`data/clues.json`의 `hint`)
2. (보류) 단서와 전투 징후 단계의 연결 규칙 — 사용자가 나중에 확정하기로 함
3. (일부 완료) 대화: 노인·간호사 완료. 남은 것: 방송국 직원, 약탈범(싸움·거래·회피, 전투 연결), 보스급 관제관(대화로 기록 열람)
4. 현실 거점(작은 3D 사무실), 물품 선택 (지금은 보고 화면 하나로 대체)
5. 세계 2·3 콘텐츠 추가 (보고서용 원인 후보·추론 결론·단서·힌트 데이터 포함)
6. 효과음(코드로 합성하면 무료)
7. (완료) 빌드. 구역·대화 등을 추가할 때마다 `docs/BUILD.md`의 절차로 다시 내보내고 자체 점검 확인
8. 그래픽(보류): 폰트(Galmuri) 적용, 참고 이미지에 맞춘 시안 → 확인 → 타일·캐릭터·배경·창 모양 UI 적용

## 새 세션 시작 방법
1. 이 파일과 설계 문서 2개를 읽는다.
2. `git pull`로 최신 상태를 확인한다.
3. 다음 작업의 시작 전 질문을 사용자에게 먼저 한다.
4. 한 단계 끝날 때마다 결과를 보여 주고 다음 방향을 확인받는다.

## 임시 그래픽 (2026-12-04, 커밋 전)
- 그림은 코드로 생성: `godot --headless --path game -s tools/art/make_world1.gd -- 전부` → `art/world1/*.png` (배경 6, 타일 2, 차/컨테이너, 주인공).
- 게임 연결: `scripts/world_art.gd`(시차 배경·낮밤 색), `world_tiles.gd`(타일 그리기), `player.gd`(스프라이트). 그림 파일이 없으면 단색으로 대체.
- 낮/밤: `set_time_of_day("day"|"night")`, 게임 중 F2로 전환(임시). 어느 규칙으로 쓸지는 사용자 확인 필요.
- 폰트: Galmuri(OFL) `assets/fonts/`, `assets/theme.tres`가 기본 테마. 크기 스냅·창 UI 레트로화·소품/NPC/적 그림은 아직.
- `export_presets.cfg`: `art/world1/*.png` 포함, `art/concepts/*`만 제외.
