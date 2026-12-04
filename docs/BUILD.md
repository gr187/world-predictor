# Windows 실행 파일(exe) 빌드 방법

Godot 4.7.2와 내보내기 템플릿(`%APPDATA%\Godot\export_templates\4.7.2.stable`)이 설치되어 있어야 한다. 아래 `godot`은 콘솔판(`Godot_v4.7.2-stable_win64_console.exe`)이다.

## 배포용 exe 만들기
```
godot --headless --path game --export-release "Windows Release" "../dist/세계 예측기.exe"
```
- 결과: `dist\세계 예측기.exe` 한 파일(약 109MB. 엔진 템플릿 자체가 109MB이고 게임 데이터는 0.4MB 정도).
- 설정은 `export_presets.cfg`. 프리셋 이름은 `Windows Release`(배포용), `Windows Test`(시험용).

## 만든 뒤 반드시 확인: 자체 점검
```
"dist\세계 예측기.exe" --headless -- --selfcheck
```
- 데이터·맵·장면·대화 라이브러리가 exe 안에 들어 있고 세계 1 장면이 실제로 만들어지는지 확인한다.
- 정상이면 **종료 코드 0**(콘솔판이면 마지막 줄 `SELFCHECK OK`). 문제가 있으면 `SELFCHECK 문제: ...`와 종료 코드 1.
- 배포용 exe는 콘솔이 없어서 글자가 안 보일 수 있으니 종료 코드로 확인한다. 글자까지 보려면 시험용 빌드를 쓴다.
```
godot --headless --path game --export-debug "Windows Test" "../_build_test/test.exe"
"_build_test\test.console.exe" --headless -- --selfcheck
```

## 새로 받은 PC에서 처음 할 일
가져오기 결과(`.godot/`)는 저장소에 없다. 처음 한 번 `godot --headless --path game --import`를 실행해야 대화 파일(`.dialogue`)이 게임에서 쓰인다.

## 꼭 지킬 것
- 자체 점검(`--selfcheck`)은 세계 1을 실제로 만들고, 인물마다 대화를 시작해 첫 대사가 나오는지까지 확인한다. 대화 파일을 추가하면 `data/npcs.json`에도 등록한다.
- `export_presets.cfg`의 `include_filter`(`data/*.json, data/world1/*.txt, *.dialogue`)를 빼면 **맵 파일(.txt)이 exe에서 빠져** 게임이 시작은 되어도 맵이 비어 버린다. (빼고 내보내 자체 점검이 실패하는 것을 확인함)
- 새로운 종류의 데이터 파일을 추가하면 `include_filter`와 `scripts/self_check.gd`의 점검 목록을 같이 고친다.
- 내보낸 exe는 `-s` 스크립트 옵션을 무시한다(항상 타이틀 화면으로 시작). 자동 테스트는 편집기 방식(`godot --headless --path game -s tests/...`)으로만 돌린다.

## 아직 안 한 것
- exe 아이콘·파일 속성(회사, 버전 등): 리소스 편집 도구(rcedit)가 필요하며 사용자 승인 후에만 적용한다.
- 코드 서명, 설치 프로그램: 하지 않음.
- 저장 파일 위치: `%APPDATA%\Godot\app_userdata\세계 예측기\save.json`
