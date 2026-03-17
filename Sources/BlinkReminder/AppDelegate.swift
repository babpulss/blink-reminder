import Cocoa

/// 앱의 중앙 조율 클래스
/// 메뉴바 트레이 앱의 생명주기 관리 및 각 컴포넌트 초기화 담당
class AppDelegate: NSObject, NSApplicationDelegate {

    // MARK: - 앱 시작

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 1. 설정 싱글턴 초기화 (UserDefaults 로드 및 날짜 리셋 확인)
        _ = Settings.shared

        // 2. 깜빡임 타이머 초기화
        _ = BlinkTimer.shared

        // 3. 메뉴바 상태 아이콘 설정
        _ = StatusBarController.shared

        // 4. 오버레이 윈도우 초기화
        _ = OverlayWindow.shared

        // 5. 타이머 발화 시 실행할 콜백 설정
        BlinkTimer.shared.onFire = { [weak self] in
            self?.handleTimerFire()
        }

        // 6. 타이머 시작
        BlinkTimer.shared.start()

        print("[BlinkReminder] 앱이 시작되었습니다. 간격: \(Settings.shared.interval)초")
    }

    // MARK: - 타이머 발화 핸들러

    /// 타이머가 발화할 때 호출되는 콜백
    /// 사용자 설정에 따라 오버레이, 시스템 알림, 사운드를 실행하고 통계를 갱신
    private func handleTimerFire() {
        let settings = Settings.shared

        // 오버레이 표시 (설정 활성화 시)
        if settings.overlayEnabled {
            OverlayWindow.shared.show()
        }

        // 시스템 알림 발송 (설정 활성화 시)
        if settings.systemNotificationEnabled {
            sendSystemNotification()
        }

        // 사운드 재생 (설정 활성화 시)
        if settings.soundEnabled {
            NSSound.beep()
        }

    }

    // MARK: - 시스템 알림 (osascript 기반)

    /// osascript를 통해 macOS 시스템 알림을 발송
    /// 앱 번들 없이도 동작하는 방식
    private func sendSystemNotification() {
        let script = """
        display notification "천천히 2~3번 깜빡여 주세요 👀" with title "Blink Reminder" sound name "default"
        """
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        do {
            try process.run()
        } catch {
            print("[BlinkReminder] 시스템 알림 발송 실패: \(error.localizedDescription)")
        }
    }

    // MARK: - 앱 종료

    func applicationWillTerminate(_ notification: Notification) {
        // 타이머 정리
        BlinkTimer.shared.stop()
    }
}
