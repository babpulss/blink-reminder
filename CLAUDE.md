# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

BlinkReminder — macOS 메뉴바 상주 눈 깜빡임 리마인더 앱. 일정 간격(기본 20초)으로 화면 상단에 반투명 오버레이를 표시하여 눈 깜빡임을 유도한다. Dock에 표시되지 않는 경량 액세서리 앱(LSUIElement).

## 빌드 및 실행

```bash
# 디버그 빌드
swift build

# 릴리즈 빌드 + .app 번들 생성
./build-app.sh

# 앱 실행
open BlinkReminder.app
# 또는 직접 바이너리 실행
.build/debug/BlinkReminder

# 테스트 실행
swift test
```

## 기술 스택

- Swift 5 (swift-tools-version 6.0, swiftLanguageMode .v5), macOS 12+
- AppKit (NSWindow, NSStatusItem, NSVisualEffectView) — SwiftUI 미사용
- Swift Package Manager (외부 의존성 없음)
- 테스트: Swift Testing 프레임워크 (`@Test`, `#expect`)

## 아키텍처

싱글턴 패턴 기반으로 4개 핵심 클래스가 AppDelegate에서 조율된다:

- **`main.swift`** — 앱 진입점. XCTestCase 로드 여부로 테스트 환경을 감지하여 NSApplication 실행을 분기한다.
- **`AppDelegate`** — 전체 조율자. 각 싱글턴 초기화, 타이머 콜백에서 오버레이/시스템알림/사운드/통계 처리.
- **`Settings`** — UserDefaults 래퍼 싱글턴. 모든 키에 `"BlinkReminder."` 접두사 사용. `isPaused`는 런타임 전용(저장 안 함). `checkDayReset()`으로 날짜 변경 시 todayCount 리셋.
- **`BlinkTimer`** — Timer 기반 주기 알림 관리. RunLoop.common 모드로 등록하여 스크롤 중에도 동작. start/stop/pause/resume/restart 제공.
- **`StatusBarController`** — NSStatusItem 메뉴바 아이콘 + 드롭다운 메뉴. 메뉴 상태 변경 시 `updateMenu()`로 전체 재구성.
- **`OverlayWindow`** — 화면 상단 중앙 반투명 패널. NSVisualEffectView + CABasicAnimation 진행 바. 3초 표시 후 자동 페이드아웃, 클릭 시 즉시 닫기.

## 코드 컨벤션

- 한국어 주석 및 MARK 주석 사용
- 색상: Primary `#6C5CE7`, Accent `#A29BFE`
- 시스템 알림은 osascript 기반 (UNUserNotificationCenter 아님)
