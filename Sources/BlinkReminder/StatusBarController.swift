import Cocoa

/// macOS 메뉴바 트레이 아이콘과 컨텍스트 메뉴를 관리하는 클래스
/// 메뉴바에 눈 아이콘을 표시하고, 클릭 시 설정 메뉴를 제공한다.
final class StatusBarController {

    // MARK: - 싱글턴

    static let shared = StatusBarController()

    // MARK: - 프로퍼티

    /// 메뉴바 상태 아이템
    let statusItem: NSStatusItem

    // MARK: - 초기화

    private init() {
        // 메뉴바에 가변 길이 상태 아이템 생성
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        // 버튼 이미지 설정
        if let button = statusItem.button {
            // SF Symbols의 "eye" 아이콘 사용 (macOS 11+)
            if let eyeImage = NSImage(systemSymbolName: "eyes", accessibilityDescription: "Blink Reminder") {
                eyeImage.isTemplate = true
                button.image = eyeImage
            } else {
                // SF Symbols를 사용할 수 없는 경우 이모지 텍스트로 대체
                button.title = "\u{1F441}"
            }
        }

        // 메뉴 구성
        updateMenu()
    }

    // MARK: - 메뉴 구성

    /// 메뉴를 새로 생성하여 statusItem에 할당한다.
    /// 설정 변경 시 호출하여 메뉴 상태를 갱신한다.
    func updateMenu() {
        let menu = NSMenu()

        // 1. 활성화 상태 표시 (체크마크)
        let isPaused = Settings.shared.isPaused
        let statusTitle = isPaused ? "일시정지됨" : "활성화됨"
        let statusMenuItem = NSMenuItem(
            title: statusTitle,
            action: #selector(togglePause),
            keyEquivalent: ""
        )
        statusMenuItem.target = self
        statusMenuItem.state = isPaused ? .off : .on
        menu.addItem(statusMenuItem)

        // 2. 일시정지 / 재개 버튼
        let pauseResumeTitle = isPaused ? "재개" : "일시정지"
        let pauseResumeItem = NSMenuItem(
            title: pauseResumeTitle,
            action: #selector(togglePause),
            keyEquivalent: ""
        )
        pauseResumeItem.target = self
        menu.addItem(pauseResumeItem)

        // 3. 구분선
        menu.addItem(NSMenuItem.separator())

        // 4. 간격 서브메뉴
        let intervalItem = NSMenuItem(title: "간격", action: nil, keyEquivalent: "")
        let intervalSubmenu = NSMenu()

        let intervals: [(title: String, seconds: TimeInterval)] = [
            ("10초", 10),
            ("20초", 20),
            ("30초", 30),
            ("1분", 60)
        ]

        let currentInterval = Settings.shared.interval

        for entry in intervals {
            let item = NSMenuItem(
                title: entry.title,
                action: #selector(changeInterval(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = Int(entry.seconds)
            // 현재 설정된 간격에 체크마크 표시
            item.state = (currentInterval == entry.seconds) ? .on : .off
            intervalSubmenu.addItem(item)
        }

        intervalItem.submenu = intervalSubmenu
        menu.addItem(intervalItem)

        // 5. 알림 설정 서브메뉴
        let notificationItem = NSMenuItem(title: "알림 설정", action: nil, keyEquivalent: "")
        let notificationSubmenu = NSMenu()

        // 오버레이 토글
        let overlayItem = NSMenuItem(
            title: "오버레이",
            action: #selector(toggleOverlay),
            keyEquivalent: ""
        )
        overlayItem.target = self
        overlayItem.state = Settings.shared.overlayEnabled ? .on : .off
        notificationSubmenu.addItem(overlayItem)

        // 시스템 알림 토글
        let systemNotifItem = NSMenuItem(
            title: "시스템 알림",
            action: #selector(toggleSystemNotification),
            keyEquivalent: ""
        )
        systemNotifItem.target = self
        systemNotifItem.state = Settings.shared.systemNotificationEnabled ? .on : .off
        notificationSubmenu.addItem(systemNotifItem)

        // 사운드 토글
        let soundItem = NSMenuItem(
            title: "사운드",
            action: #selector(toggleSound),
            keyEquivalent: ""
        )
        soundItem.target = self
        soundItem.state = Settings.shared.soundEnabled ? .on : .off
        notificationSubmenu.addItem(soundItem)

        notificationItem.submenu = notificationSubmenu
        menu.addItem(notificationItem)

        // 오버레이 위치 서브메뉴
        let positionItem = NSMenuItem(title: "위치", action: nil, keyEquivalent: "")
        let positionSubmenu = NSMenu()
        let positions: [(title: String, position: Settings.OverlayPosition)] = [
            ("상단", .top),
            ("가운데", .center),
            ("하단", .bottom),
            ("좌상단", .topLeft),
            ("우상단", .topRight),
            ("좌하단", .bottomLeft),
            ("우하단", .bottomRight)
        ]
        let currentPosition = Settings.shared.overlayPosition
        for entry in positions {
            let item = NSMenuItem(
                title: entry.title,
                action: #selector(changePosition(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = entry.position.rawValue
            item.state = (currentPosition == entry.position) ? .on : .off
            positionSubmenu.addItem(item)
        }
        positionItem.submenu = positionSubmenu
        menu.addItem(positionItem)

        // 투명도 슬라이더
        let opacityItem = NSMenuItem(title: "투명도", action: nil, keyEquivalent: "")
        let opacityView = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 50))
        let opacityLabel = NSTextField(labelWithString: "투명도")
        opacityLabel.frame = NSRect(x: 20, y: 28, width: 160, height: 16)
        opacityLabel.font = .systemFont(ofSize: 12)
        opacityLabel.textColor = .secondaryLabelColor
        opacityView.addSubview(opacityLabel)
        let slider = NSSlider(frame: NSRect(x: 20, y: 5, width: 160, height: 20))
        slider.minValue = 0.1
        slider.maxValue = 0.8
        slider.doubleValue = Settings.shared.overlayOpacity
        slider.target = self
        slider.action = #selector(changeOpacity(_:))
        slider.isContinuous = true
        opacityView.addSubview(slider)
        opacityItem.view = opacityView
        menu.addItem(opacityItem)

        // 표시 시간 슬라이더
        let durationItem = NSMenuItem(title: "표시 시간", action: nil, keyEquivalent: "")
        let durationView = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 50))
        let durationLabel = NSTextField(labelWithString: "표시 시간")
        durationLabel.frame = NSRect(x: 20, y: 28, width: 160, height: 16)
        durationLabel.font = .systemFont(ofSize: 12)
        durationLabel.textColor = .secondaryLabelColor
        durationView.addSubview(durationLabel)
        let durationSlider = NSSlider(frame: NSRect(x: 20, y: 5, width: 160, height: 20))
        durationSlider.minValue = 0.3
        durationSlider.maxValue = 5.0
        durationSlider.doubleValue = Settings.shared.displayDuration
        durationSlider.target = self
        durationSlider.action = #selector(changeDuration(_:))
        durationSlider.isContinuous = true
        durationView.addSubview(durationSlider)
        durationItem.view = durationView
        menu.addItem(durationItem)

        // 메시지 편집
        let messageItem = NSMenuItem(
            title: "메시지 편집...",
            action: #selector(editMessage),
            keyEquivalent: ""
        )
        messageItem.target = self
        menu.addItem(messageItem)

        // 6. 구분선
        menu.addItem(NSMenuItem.separator())

        // 7. 프로그램 소개
        let aboutItem = NSMenuItem(
            title: "프로그램 소개",
            action: #selector(showAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)

        // 8. 구분선
        menu.addItem(NSMenuItem.separator())

        // 9. 종료
        let quitItem = NSMenuItem(
            title: "종료",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    // MARK: - 메뉴 액션

    /// 일시정지 / 재개를 토글한다.
    @objc private func togglePause() {
        if Settings.shared.isPaused {
            BlinkTimer.shared.resume()
        } else {
            BlinkTimer.shared.pause()
        }
        updateMenu()
    }

    /// 알림 간격을 변경한다.
    /// 메뉴 아이템의 tag 값을 초 단위 간격으로 사용한다.
    @objc private func changeInterval(_ sender: NSMenuItem) {
        let newInterval = TimeInterval(sender.tag)
        Settings.shared.interval = newInterval
        BlinkTimer.shared.restart()
        updateMenu()
    }

    /// 오버레이 알림을 토글한다.
    @objc private func toggleOverlay() {
        Settings.shared.overlayEnabled.toggle()
        updateMenu()
    }

    /// 시스템 알림을 토글한다.
    @objc private func toggleSystemNotification() {
        Settings.shared.systemNotificationEnabled.toggle()
        updateMenu()
    }

    /// 오버레이 위치를 변경한다.
    /// 오버레이 투명도를 변경한다.
    @objc private func changeOpacity(_ sender: NSSlider) {
        Settings.shared.overlayOpacity = sender.doubleValue
    }

    /// 오버레이 표시 시간을 변경한다.
    @objc private func changeDuration(_ sender: NSSlider) {
        Settings.shared.displayDuration = sender.doubleValue
    }

    @objc private func changePosition(_ sender: NSMenuItem) {
        if let position = Settings.OverlayPosition(rawValue: sender.tag) {
            Settings.shared.overlayPosition = position
        }
        updateMenu()
    }

    /// 사운드 알림을 토글한다.
    @objc private func toggleSound() {
        Settings.shared.soundEnabled.toggle()
        updateMenu()
    }

    /// 메시지 편집 다이얼로그를 표시한다.
    @objc private func editMessage() {
        let alert = NSAlert()
        alert.messageText = "오버레이 메시지 편집"
        alert.informativeText = "오버레이에 표시할 메시지를 입력하세요."
        alert.addButton(withTitle: "저장")
        alert.addButton(withTitle: "취소")

        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        textField.stringValue = Settings.shared.customMessage
        alert.accessoryView = textField

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let newMessage = textField.stringValue
            if !newMessage.isEmpty {
                Settings.shared.customMessage = newMessage
            }
        }
    }

    /// 프로그램 소개 패널을 표시한다.
    @objc private func showAbout() {
        let message = """
        Blink Reminder는 과학적 연구에 기반하여 눈 깜빡임을 유도하는 앱입니다.

        사람은 평소 분당 15~20회 눈을 깜빡이지만, 모니터를 볼 때는 분당 3.6~7회로 급격히 감소합니다. 이로 인해 안구건조증과 눈 피로가 발생합니다.

        이 앱은 시각적 리마인더를 제공하여, 모니터 사용 중에도 정상적인 깜빡임 빈도를 유지할 수 있도록 돕습니다.

        ── 참고 문헌 ──

        [1] Tsubota K, Nakamori K. "Dry eyes and video display terminals." N Engl J Med. 1993;328(8):584.

        [2] Blehm C, et al. "Computer vision syndrome: a review." Surv Ophthalmol. 2005;50(3):253-262.

        [3] Patel S, et al. "Effect of visual display unit use on blink rate and tear stability." Optom Vis Sci. 1991;68(11):888-892.

        [4] Ashwini DL, et al. "Efficacy of blink software in improving the blink rate and dry eye symptoms." Indian J Ophthalmol. 2021;69(11):3178-3182.

        [5] Sadhwani D, et al. "The Impact of Optimized Blinking on Vision in Individuals With Computer Vision Syndrome." Cureus. 2024;16(8):e67653.
        """

        let alert = NSAlert()
        alert.messageText = "Blink Reminder"
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "확인")
        alert.runModal()
    }

    /// 앱을 종료한다.
    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
