# Blink Reminder

> 과학적 연구에 기반한 macOS 눈 깜빡임 리마인더

사람은 평소 **3~4초마다** 눈을 깜빡이지만, 모니터를 볼 때는 깜빡임 횟수가 **1/3~1/5 수준으로 급감**합니다. Blink Reminder는 자연스러운 깜빡임 주기에 맞춰 화면에 부드러운 시각적 리마인더를 표시하여, 안구건조증과 눈 피로를 예방합니다.

## 왜 필요한가?

| 상태 | 깜빡임 빈도 | 출처 |
|------|------------|------|
| 평상시 | 분당 15~20회 (3~4초마다) | Blehm et al., 2005 |
| 모니터 사용 시 | 분당 3.6~7회 | Tsubota & Nakamori, 1993 |

깜빡임이 줄면 눈물막이 불안정해지고, 안구건조증·눈 피로·시력 저하로 이어집니다. 깜빡임 리마인더 소프트웨어는 이러한 증상을 유의미하게 개선하는 것으로 입증되었습니다 (Ashwini et al., 2021).

## 특징

- **경량** — 외부 의존성 없음, 순수 Swift + AppKit
- **비침투적** — 반투명 오버레이가 부드럽게 나타났다 사라짐
- **멀티 디스플레이** — 마우스 커서가 있는 화면에 표시
- **커스터마이징** — 간격(3~10초), 위치(상단/가운데/하단), 알림 방식 선택
- **Dock 미표시** — 메뉴바에만 상주하여 작업 흐름 방해 없음

## 설치 및 실행

### 요구사항

- macOS 12 (Monterey) 이상
- Swift 5.9+

### 소스에서 빌드

```bash
git clone https://github.com/pildong/blinking-eyes.git
cd blinking-eyes

# 디버그 빌드 후 실행
swift build
.build/debug/BlinkReminder

# 또는 .app 번들 생성
./build-app.sh
open BlinkReminder.app
```

## 사용법

메뉴바의 눈 아이콘을 클릭하면 설정 메뉴가 나타납니다.

```
👀 Blink Reminder
├── ✅ 활성화됨
├── ⏸  일시정지
├── ──────────
├── ⏱  간격
│   ├── 3초
│   ├── 4초 (권장) ✓
│   ├── 5초
│   ├── 7초
│   └── 10초
├── 🔔 알림 설정
│   ├── 오버레이 ✓
│   ├── 시스템 알림
│   └── 사운드
├── 📍 위치
│   ├── 상단 ✓
│   ├── 가운데
│   └── 하단
├── ──────────
├── ℹ️ 프로그램 소개
├── ──────────
└── ❌ 종료
```

기본값은 **4초 간격**으로, 정상적인 눈 깜빡임 주기(분당 15~20회)에 기반합니다.

## 프로젝트 구조

```
Sources/BlinkReminder/
├── main.swift                # 앱 진입점
├── AppDelegate.swift         # 앱 생명주기 및 컴포넌트 조율
├── StatusBarController.swift # 메뉴바 아이콘 및 설정 메뉴
├── OverlayWindow.swift       # 반투명 알림 오버레이
├── BlinkTimer.swift          # 주기적 타이머 관리
└── Settings.swift            # UserDefaults 기반 설정
```

## 참고 문헌

1. Tsubota K, Nakamori K. "Dry eyes and video display terminals." *N Engl J Med.* 1993;328(8):584.
2. Blehm C, et al. "Computer vision syndrome: a review." *Surv Ophthalmol.* 2005;50(3):253-262.
3. Patel S, et al. "Effect of visual display unit use on blink rate and tear stability." *Optom Vis Sci.* 1991;68(11):888-892.
4. Ashwini DL, et al. "Efficacy of blink software in improving the blink rate and dry eye symptoms." *Indian J Ophthalmol.* 2021;69(11):3178-3182.
5. Sadhwani D, et al. "The Impact of Optimized Blinking on Vision in Individuals With Computer Vision Syndrome." *Cureus.* 2024;16(8):e67653.

## 라이선스

MIT License
