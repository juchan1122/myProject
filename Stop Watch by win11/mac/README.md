# DeskTimer for macOS

화면 오른쪽 아래(Dock 바로 위)에 떠 있는 스톱워치 위젯입니다.
하는 일마다 시간이 따로 쌓입니다. 윈도우 버전과 기능, 디자인이 같습니다.

> 아직 실제 맥에서 테스트하지 않은 버전입니다. 안 되는 부분이 있으면 화면이나 오류 메시지를 알려주세요.

## 1. 준비 (처음 한 번만)

터미널(Terminal)을 열고 아래를 입력합니다. 이미 설치돼 있으면 "already installed"라고 나옵니다.

```bash
xcode-select --install
```

## 2. 받기

```bash
git clone <저장소 주소>
cd "<저장소 폴더>/Stop Watch by win11/mac"
```

## 3. 빌드하고 실행

```bash
bash build.sh
open DeskTimer.app
```

화면 오른쪽 아래에 반투명한 `00:00:00`과 `자바 공부`가 보이면 성공입니다.
원하면 `DeskTimer.app`을 응용 프로그램(Applications) 폴더로 옮겨서 써도 됩니다.

코드를 고친 뒤에는 `git pull` → `bash build.sh`만 다시 하면 됩니다.

## 사용법

| 동작 | 기능 |
|---|---|
| 클릭 | 시작 / 일시정지 |
| 더블클릭 | 하는 일 바꾸기 (예전에 한 일 이름을 쓰면 이어서 기록) |
| 두 손가락 클릭 (또는 Control+클릭) | 메뉴: 최근 작업 전환, 기록 보기, 시간 리셋, 항상 위, 로그인 시 자동 실행, 종료 |

- 실행 중: 흰 글씨 + 초록 점 / 정지 중: 반투명 + 회색 점
- Dock에는 아이콘이 생기지 않습니다. 끌 때는 메뉴의 **종료**를 누릅니다.
- 맥이 잠자기 상태였던 시간은 기록되지 않습니다.

## 저장 위치

- 기록: `~/Library/Application Support/DeskTimer/data.json` (윈도우 버전과 같은 형식)
- 자동 실행: `~/Library/LaunchAgents/com.desktimer.widget.plist`
  - 자동 실행을 켠 뒤 앱 위치를 옮기면, 메뉴에서 자동 실행을 한 번 껐다가 다시 켜 주세요.

## 문제가 생기면

- **`swiftc: command not found`** → 1번 준비 단계를 먼저 해 주세요.
- **"확인되지 않은 개발자" 경고** → `DeskTimer.app`을 Control+클릭 → **열기**를 누릅니다.
- **위젯이 안 보임** → 터미널에서 `./DeskTimer.app/Contents/MacOS/DeskTimer`로 직접 실행하면 오류 메시지가 보입니다.
