import Testing
import CoreFoundation
@testable import BlinkReminder

/// 모든 테스트를 직렬로 실행하여 Settings 싱글턴 상태 오염을 방지한다.
@Suite(.serialized)
struct AllTests {

    // MARK: - Settings 테스트

    /// Settings 싱글턴 클래스에 대한 유닛 테스트
    /// UserDefaults 기반 설정 값의 읽기, 쓰기, 초기화 동작을 검증한다.
    @Suite(.serialized)
    struct SettingsTests {

        /// 각 테스트 실행 전 설정을 기본값으로 초기화하여 테스트 간 격리를 보장한다.
        init() {
            Settings.shared.resetToDefaults()
        }

        @Test("기본 설정값 확인")
        func defaultValues() {
            let settings = Settings.shared

            #expect(settings.interval == 20.0, "기본 알림 간격은 20.0초여야 한다")
            #expect(settings.overlayEnabled == true, "기본 오버레이 설정은 활성화(true)여야 한다")
            #expect(settings.systemNotificationEnabled == false, "기본 시스템 알림 설정은 비활성화(false)여야 한다")
            #expect(settings.soundEnabled == false, "기본 사운드 설정은 비활성화(false)여야 한다")
        }

        @Test("interval 변경 후 값 확인")
        func intervalChange() {
            let settings = Settings.shared
            settings.interval = 30.0
            #expect(settings.interval == 30.0, "interval을 30.0으로 변경하면 30.0을 반환해야 한다")
        }

        @Test("overlayEnabled 토글")
        func overlayToggle() {
            let settings = Settings.shared
            #expect(settings.overlayEnabled == true, "오버레이 기본값은 true여야 한다")
            settings.overlayEnabled = false
            #expect(settings.overlayEnabled == false, "overlayEnabled를 false로 변경하면 false를 반환해야 한다")
        }

        @Test("soundEnabled 토글")
        func soundToggle() {
            let settings = Settings.shared
            #expect(settings.soundEnabled == false, "사운드 기본값은 false여야 한다")
            settings.soundEnabled = true
            #expect(settings.soundEnabled == true, "soundEnabled를 true로 변경하면 true를 반환해야 한다")
        }

        @Test("설정 변경 후 resetToDefaults() 호출 시 기본값 복원")
        func resetToDefaults() {
            let settings = Settings.shared

            settings.interval = 60.0
            settings.soundEnabled = true
            settings.overlayEnabled = false
            settings.systemNotificationEnabled = true
            settings.isPaused = true

            #expect(settings.interval == 60.0)
            #expect(settings.soundEnabled == true)

            settings.resetToDefaults()

            #expect(settings.interval == 20.0, "리셋 후 interval은 기본값 20.0이어야 한다")
            #expect(settings.overlayEnabled == true, "리셋 후 overlayEnabled는 기본값 true여야 한다")
            #expect(settings.systemNotificationEnabled == false, "리셋 후 systemNotificationEnabled는 기본값 false여야 한다")
            #expect(settings.soundEnabled == false, "리셋 후 soundEnabled는 기본값 false여야 한다")
            #expect(settings.isPaused == false, "리셋 후 isPaused는 기본값 false여야 한다")
        }

        @Test("isPaused 토글 확인")
        func pausedState() {
            let settings = Settings.shared
            #expect(settings.isPaused == false, "기본 isPaused는 false여야 한다")
            settings.isPaused = true
            #expect(settings.isPaused == true)
            settings.isPaused = false
            #expect(settings.isPaused == false)
        }
    }

    // MARK: - BlinkTimer 테스트

    /// BlinkTimer 싱글턴 클래스에 대한 유닛 테스트
    @Suite(.serialized)
    struct BlinkTimerTests {

        init() {
            BlinkTimer.shared.stop()
            BlinkTimer.shared.onFire = nil
            Settings.shared.resetToDefaults()
        }

        /// 메인 RunLoop을 지정된 시간 동안 실행하여 Timer 이벤트를 처리한다.
        private func runLoopFor(seconds: Double) {
            CFRunLoopRunInMode(CFRunLoopMode.defaultMode, seconds, false)
        }

        @Test("start() 후 콜백 실행 확인")
        func timerFires() {
            Settings.shared.interval = 0.1
            var fired = false
            BlinkTimer.shared.onFire = { fired = true }
            BlinkTimer.shared.start()
            runLoopFor(seconds: 0.5)
            BlinkTimer.shared.stop()
            Settings.shared.resetToDefaults()
            #expect(fired == true, "start() 후 콜백이 실행되어야 한다")
        }

        @Test("stop() 후 콜백 미실행 확인")
        func timerStop() {
            Settings.shared.interval = 0.1
            var fireCount = 0
            BlinkTimer.shared.onFire = { fireCount += 1 }
            BlinkTimer.shared.start()
            runLoopFor(seconds: 0.2)
            #expect(fireCount >= 1, "stop() 전에 콜백이 최소 1회 실행되어야 한다")
            BlinkTimer.shared.stop()
            let countAfterStop = fireCount
            runLoopFor(seconds: 0.3)
            Settings.shared.resetToDefaults()
            #expect(fireCount == countAfterStop, "stop() 이후에는 콜백이 추가로 실행되지 않아야 한다")
        }

        @Test("pause() 후 미실행, resume() 후 재실행 확인")
        func timerPauseResume() {
            Settings.shared.interval = 0.1
            var fireCount = 0
            BlinkTimer.shared.onFire = { fireCount += 1 }
            BlinkTimer.shared.start()
            runLoopFor(seconds: 0.2)
            #expect(fireCount >= 1)
            BlinkTimer.shared.pause()
            #expect(Settings.shared.isPaused == true)
            let countAfterPause = fireCount
            runLoopFor(seconds: 0.3)
            #expect(fireCount == countAfterPause, "pause() 중에는 콜백이 추가로 실행되지 않아야 한다")
            BlinkTimer.shared.resume()
            #expect(Settings.shared.isPaused == false)
            runLoopFor(seconds: 0.3)
            BlinkTimer.shared.stop()
            Settings.shared.resetToDefaults()
            #expect(fireCount > countAfterPause, "resume() 후에는 콜백이 다시 실행되어야 한다")
        }

        @Test("restart() 후 타이머 리셋 확인")
        func timerRestart() {
            Settings.shared.interval = 0.1
            var fireCount = 0
            BlinkTimer.shared.onFire = { fireCount += 1 }
            BlinkTimer.shared.start()
            runLoopFor(seconds: 0.2)
            #expect(fireCount >= 1)
            let countBeforeRestart = fireCount
            BlinkTimer.shared.restart()
            runLoopFor(seconds: 0.3)
            BlinkTimer.shared.stop()
            Settings.shared.resetToDefaults()
            #expect(fireCount > countBeforeRestart, "restart() 후에는 콜백이 다시 실행되어야 한다")
        }
    }
}
