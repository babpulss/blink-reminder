import Foundation

/// UserDefaults 기반 설정 관리 싱글턴 클래스
/// 모든 설정은 "BlinkReminder." 접두사를 사용하여 UserDefaults에 저장
final class Settings {

    // MARK: - 싱글턴

    static let shared = Settings()

    // MARK: - UserDefaults 키 상수

    private enum Key {
        static let prefix = "BlinkReminder."
        static let interval = prefix + "interval"
        static let overlayEnabled = prefix + "overlayEnabled"
        static let systemNotificationEnabled = prefix + "systemNotificationEnabled"
        static let soundEnabled = prefix + "soundEnabled"
        static let overlayPosition = prefix + "overlayPosition"
        static let customMessage = prefix + "customMessage"
        static let overlayOpacity = prefix + "overlayOpacity"
        static let displayDuration = prefix + "displayDuration"
    }

    /// 오버레이 표시 위치
    enum OverlayPosition: Int {
        case top = 0
        case center = 1
        case bottom = 2
        case topLeft = 3
        case topRight = 4
        case bottomLeft = 5
        case bottomRight = 6
    }

    // MARK: - 기본값 상수

    private enum Default {
        static let interval: TimeInterval = 20.0
        static let overlayEnabled: Bool = true
        static let systemNotificationEnabled: Bool = false
        static let soundEnabled: Bool = false
        static let overlayPosition: Int = OverlayPosition.top.rawValue
        static let customMessage: String = "\u{1F440}  천천히 2~3번 깜빡이세요"
        static let overlayOpacity: Double = 0.25
        static let displayDuration: Double = 1.0
    }

    // MARK: - UserDefaults 참조

    private let defaults = UserDefaults.standard

    // MARK: - 초기화

    private init() {
        // 기본값 등록 (아직 값이 설정되지 않은 키에만 적용)
        defaults.register(defaults: [
            Key.interval: Default.interval,
            Key.overlayEnabled: Default.overlayEnabled,
            Key.systemNotificationEnabled: Default.systemNotificationEnabled,
            Key.soundEnabled: Default.soundEnabled,
            Key.overlayPosition: Default.overlayPosition,
            Key.customMessage: Default.customMessage,
            Key.overlayOpacity: Default.overlayOpacity,
            Key.displayDuration: Default.displayDuration,
        ])
    }

    // MARK: - 알림 간격 (초 단위, 기본값 20초)

    var interval: TimeInterval {
        get {
            let value = defaults.double(forKey: Key.interval)
            // double(forKey:)는 키가 없으면 0.0을 반환하므로 안전장치
            return value > 0 ? value : Default.interval
        }
        set {
            defaults.set(newValue, forKey: Key.interval)
        }
    }

    // MARK: - 오버레이 표시 여부 (기본값 true)

    var overlayEnabled: Bool {
        get {
            return defaults.bool(forKey: Key.overlayEnabled)
        }
        set {
            defaults.set(newValue, forKey: Key.overlayEnabled)
        }
    }

    // MARK: - 시스템 알림 사용 여부 (기본값 false)

    var systemNotificationEnabled: Bool {
        get {
            return defaults.bool(forKey: Key.systemNotificationEnabled)
        }
        set {
            defaults.set(newValue, forKey: Key.systemNotificationEnabled)
        }
    }

    // MARK: - 사운드 사용 여부 (기본값 false)

    var soundEnabled: Bool {
        get {
            return defaults.bool(forKey: Key.soundEnabled)
        }
        set {
            defaults.set(newValue, forKey: Key.soundEnabled)
        }
    }

    // MARK: - 오버레이 표시 위치 (기본값 상단)

    var overlayPosition: OverlayPosition {
        get {
            OverlayPosition(rawValue: defaults.integer(forKey: Key.overlayPosition)) ?? .top
        }
        set {
            defaults.set(newValue.rawValue, forKey: Key.overlayPosition)
        }
    }

    // MARK: - 커스텀 메시지

    var customMessage: String {
        get {
            defaults.string(forKey: Key.customMessage) ?? Default.customMessage
        }
        set {
            defaults.set(newValue, forKey: Key.customMessage)
        }
    }

    // MARK: - 오버레이 투명도 (0.1~1.0, 기본값 0.25)

    var overlayOpacity: Double {
        get {
            let value = defaults.double(forKey: Key.overlayOpacity)
            return value > 0 ? value : Default.overlayOpacity
        }
        set {
            defaults.set(newValue, forKey: Key.overlayOpacity)
        }
    }

    // MARK: - 오버레이 표시 시간 (0.3~5.0초, 기본값 1.0초)

    var displayDuration: Double {
        get {
            let value = defaults.double(forKey: Key.displayDuration)
            return value > 0 ? value : Default.displayDuration
        }
        set {
            defaults.set(newValue, forKey: Key.displayDuration)
        }
    }

    // MARK: - 일시정지 상태 (런타임 전용, UserDefaults에 저장하지 않음)

    var isPaused: Bool = false


    // MARK: - 메서드

    /// 모든 설정을 기본값으로 복원
    func resetToDefaults() {
        interval = Default.interval
        overlayEnabled = Default.overlayEnabled
        systemNotificationEnabled = Default.systemNotificationEnabled
        soundEnabled = Default.soundEnabled
        overlayPosition = .top
        customMessage = Default.customMessage
        overlayOpacity = Default.overlayOpacity
        displayDuration = Default.displayDuration
        isPaused = false
    }

}
