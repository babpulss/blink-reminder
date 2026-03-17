import Foundation

/// 눈 깜빡임 알림을 위한 타이머 관리 클래스
/// Settings.shared.interval에 설정된 간격으로 주기적으로 콜백을 호출한다.
final class BlinkTimer {

    // MARK: - 싱글턴

    static let shared = BlinkTimer()

    // MARK: - 프로퍼티

    /// 내부 타이머 인스턴스
    private var timer: Timer?

    /// 타이머가 발화될 때 실행되는 콜백
    var onFire: (() -> Void)?

    // MARK: - 초기화

    private init() {}

    // MARK: - 타이머 제어

    /// 타이머를 시작한다.
    /// 이미 실행 중인 타이머가 있으면 중지 후 재시작한다.
    /// Settings.shared.interval 값을 간격으로 사용한다.
    func start() {
        // 기존 타이머가 있으면 먼저 정리
        stop()

        let interval = Settings.shared.interval

        // 메인 런루프에서 반복 타이머 생성
        timer = Timer.scheduledTimer(
            withTimeInterval: interval,
            repeats: true
        ) { [weak self] _ in
            self?.onFire?()
        }

        // 스크롤 등의 상황에서도 타이머가 동작하도록 common 모드에 추가
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    /// 타이머를 중지한다.
    func stop() {
        timer?.invalidate()
        timer = nil
    }

    /// 타이머를 일시정지한다.
    /// Settings.shared.isPaused를 true로 설정하고 타이머를 중지한다.
    func pause() {
        Settings.shared.isPaused = true
        stop()
    }

    /// 타이머를 재개한다.
    /// Settings.shared.isPaused를 false로 설정하고 타이머를 다시 시작한다.
    func resume() {
        Settings.shared.isPaused = false
        start()
    }

    /// 타이머를 재시작한다.
    /// 먼저 중지한 후, 일시정지 상태가 아니면 다시 시작한다.
    /// 간격 변경 시 호출하여 새로운 간격을 적용한다.
    func restart() {
        stop()
        if !Settings.shared.isPaused {
            start()
        }
    }
}
