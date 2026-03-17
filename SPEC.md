# Blink Reminder - 눈 깜빡임 리마인더 (Swift Native)

## 1. 개요

컴퓨터 장시간 사용 시 눈 깜빡임 횟수가 줄어들어 안구건조증과 눈 피로를 유발한다.
**Blink Reminder**는 macOS 메뉴바에 상주하며 일정 간격으로 눈 깜빡임을 유도하는 **네이티브 경량 앱**이다.

## 2. 핵심 목표

- 사용자가 의식적으로 눈을 깜빡일 수 있도록 시각적 알림 제공
- macOS 네이티브 경험에 부합하는 가벼운 메뉴바 앱
- 작업 흐름을 방해하지 않으면서도 인지할 수 있는 적절한 수준의 알림
- 메모리 5MB 이하, CPU 유휴 시 0%

## 3. 기술 스택

| 항목 | 선택 | 이유 |
|------|------|------|
| 언어 | Swift 5.9+ | macOS 네이티브, 최고 성능 |
| UI 프레임워크 | AppKit (NSWindow, NSView) | 경량, 세밀한 윈도우 제어 |
| 메뉴바 | NSStatusItem | 네이티브 메뉴바 통합 |
| 알림 | UNUserNotificationCenter | 시스템 알림 |
| 설정 저장 | UserDefaults | macOS 네이티브 설정 |
| 빌드 | Swift Package Manager | 경량 빌드 시스템 |

## 4. 기능 요구사항

### 4.1 메뉴바 트레이 아이콘
- macOS 상단 메뉴바에 눈 아이콘 표시 (SF Symbols: eye)
- 클릭 시 설정 메뉴 드롭다운

### 4.2 주기적 알림
- 기본 간격: **20초마다** 눈 깜빡임 리마인드 (20-20-20 규칙 기반)
- 간격 조절 가능: 10초 / 20초 / 30초 / 1분 / 사용자 지정
- 알림 방식:
  - **오버레이 알림**: 화면 상단에 부드럽게 나타났다 사라지는 반투명 패널
  - **시스템 알림**: macOS 알림 센터 활용 (선택 옵션)

### 4.3 오버레이 UI
- 화면 상단 중앙에 표시
- 반투명 다크 배경 + vibrancy 효과 (NSVisualEffectView)
- "눈을 천천히 깜빡이세요 👀" 메시지 + 진행 바
- 3초 후 자동 페이드아웃
- 클릭 시 즉시 닫기

### 4.4 설정 메뉴
- 알림 간격 조절 (라디오 선택)
- 알림 유형 선택 (오버레이 / 시스템 알림)
- 일시정지 / 재개
- 사운드 알림 On/Off
- 오늘 알림 횟수 표시

## 5. UI/UX 디자인

### 5.1 오버레이 디자인
- NSVisualEffectView (Dark Material) 기반
- 둥근 모서리 (cornerRadius: 16)
- 부드러운 fadeIn / fadeOut 애니메이션 (NSAnimationContext)
- 진행 바: CALayer 기반 애니메이션
- 크기: 400 x 80pt

### 5.2 메뉴바 메뉴
```
👁 Blink Reminder
├── ✅ 활성화됨
├── ⏸  일시정지
├── ──────────
├── ⏱  간격
│   ├── 10초
│   ├── 20초 ✓
│   ├── 30초
│   └── 1분
├── 🔔 알림 설정
│   ├── 오버레이 ✓
│   ├── 시스템 알림
│   └── 사운드
├── ──────────
├── 📊 오늘: 0회
├── ──────────
└── ❌ 종료
```

### 5.3 컬러
- Primary: NSColor(#6C5CE7)
- Accent: NSColor(#A29BFE)
- Text: .white

## 6. 프로젝트 구조

```
blinking-eyes/
├── SPEC.md
├── Package.swift
├── Sources/
│   └── BlinkReminder/
│       ├── main.swift              # 앱 진입점
│       ├── AppDelegate.swift       # 앱 델리게이트 + 전체 조율
│       ├── StatusBarController.swift # 메뉴바 트레이 관리
│       ├── OverlayWindow.swift     # 오버레이 윈도우 + 뷰
│       ├── BlinkTimer.swift        # 타이머 관리
│       └── Settings.swift          # UserDefaults 설정
└── Tests/
    └── BlinkReminderTests/
        ├── BlinkTimerTests.swift
        └── SettingsTests.swift
```

## 7. 비기능 요구사항

- 앱 크기: 1MB 이하
- 메모리 사용량: 5MB 이하
- CPU 유휴 시 0%
- Dock에 표시 안 함 (LSUIElement)
- macOS 12+ 지원
