import Cocoa
import QuartzCore

// MARK: - NSColor 확장 (Hex 문자열 지원)

extension NSColor {
    /// hex 문자열로부터 NSColor를 생성하는 convenience initializer
    /// - Parameter hex: "#6C5CE7" 또는 "6C5CE7" 형태의 16진수 컬러 문자열
    convenience init(hex: String) {
        // "#" 접두사 제거
        let sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let hexString = sanitized.hasPrefix("#") ? String(sanitized.dropFirst()) : sanitized

        // 16진수 문자열을 UInt64로 변환
        var rgbValue: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&rgbValue)

        // RGB 각 채널 추출 (0~255 → 0.0~1.0)
        let red   = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue  = CGFloat(rgbValue & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: - 클릭 감지용 커스텀 컨텐츠 뷰

/// 오버레이 영역 클릭 시 닫기 동작을 처리하는 커스텀 뷰
final class OverlayContentView: NSView {

    /// 클릭 시 실행되는 클로저
    var onMouseDown: (() -> Void)?

    override func mouseDown(with event: NSEvent) {
        onMouseDown?()
    }
}

// MARK: - 오버레이 윈도우

/// 화면에 표시되는 반투명 눈 깜빡임 알림 오버레이 윈도우
/// 3초간 메시지를 표시한 후 자동으로 사라진다.
final class OverlayWindow: NSWindow {

    // MARK: - 싱글턴

    static let shared = OverlayWindow()

    // MARK: - 상수

    /// 오버레이 윈도우 크기
    private let overlayWidth: CGFloat = 300
    private let overlayHeight: CGFloat = 50

    /// 화면 가장자리 여백
    private let edgeOffset: CGFloat = 40

    /// 페이드 인/아웃 애니메이션 지속 시간
    private let fadeDuration: TimeInterval = 0.2

    /// 오버레이 표시 지속 시간 (Settings에서 읽음)

    // MARK: - UI 컴포넌트

    /// 반투명 배경 뷰
    private var backgroundView: NSView!

    /// 메시지 표시 레이블
    private var messageLabel: NSTextField!

    // MARK: - 상태 관리

    /// 자동 숨김 타이머 작업 항목 (취소 가능)
    private var autoHideWorkItem: DispatchWorkItem?

    /// 현재 표시 중인지 여부
    private var isShowing = false

    // MARK: - 초기화

    private init() {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let originX = screenFrame.origin.x + (screenFrame.width - overlayWidth) / 2
        let originY = screenFrame.origin.y + screenFrame.height - overlayHeight - edgeOffset

        let contentRect = NSRect(x: originX, y: originY, width: overlayWidth, height: overlayHeight)

        super.init(
            contentRect: contentRect,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        configureWindowProperties()
        buildUI()
    }

    // MARK: - 윈도우 특성 설정

    private func configureWindowProperties() {
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.statusWindow)) + 1)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        ignoresMouseEvents = false
        collectionBehavior = [.canJoinAllSpaces, .stationary]
    }

    // MARK: - UI 구성

    private func buildUI() {
        let container = OverlayContentView(frame: NSRect(x: 0, y: 0, width: overlayWidth, height: overlayHeight))
        container.onMouseDown = { [weak self] in
            self?.hide()
        }
        contentView = container

        setupBackgroundView(in: container)
        setupMessageLabel(in: container)
    }

    private func setupBackgroundView(in parent: NSView) {
        backgroundView = NSView(frame: parent.bounds)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        backgroundView.wantsLayer = true
        backgroundView.layer?.cornerRadius = 16
        backgroundView.layer?.masksToBounds = true
        backgroundView.layer?.backgroundColor = NSColor.black.withAlphaComponent(Settings.shared.overlayOpacity).cgColor

        parent.addSubview(backgroundView)

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: parent.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
        ])
    }

    private func setupMessageLabel(in parent: NSView) {
        messageLabel = NSTextField(labelWithString: "\u{1F440}  천천히 2~3번 깜빡이세요")
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = .systemFont(ofSize: 16, weight: .medium)
        messageLabel.textColor = .white
        messageLabel.alignment = .center
        messageLabel.backgroundColor = .clear
        messageLabel.isBordered = false
        messageLabel.isEditable = false
        messageLabel.isSelectable = false

        parent.addSubview(messageLabel)

        NSLayoutConstraint.activate([
            messageLabel.centerXAnchor.constraint(equalTo: parent.centerXAnchor),
            messageLabel.centerYAnchor.constraint(equalTo: parent.centerYAnchor),
        ])
    }

    // MARK: - 표시/숨김

    func show() {
        guard !isShowing else { return }
        isShowing = true

        messageLabel.stringValue = Settings.shared.customMessage
        backgroundView.layer?.backgroundColor = NSColor.black.withAlphaComponent(Settings.shared.overlayOpacity).cgColor
        recalculatePosition()

        alphaValue = 0
        orderFrontRegardless()

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = fadeDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            self.animator().alphaValue = 1.0
        })

        scheduleAutoHide()
    }

    func hide() {
        guard isShowing else { return }
        isShowing = false

        cancelAutoHide()

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = fadeDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            self.animator().alphaValue = 0
        }, completionHandler: {
            self.orderOut(nil)
        })
    }

    // MARK: - 위치 계산

    /// 마우스 커서가 위치한 스크린 기준으로 윈도우 위치를 재계산한다.
    private func recalculatePosition() {
        let mouseLocation = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? NSScreen.main
        guard let screen = screen else { return }
        let screenFrame = screen.visibleFrame

        let position = Settings.shared.overlayPosition
        let originX: CGFloat
        let originY: CGFloat

        switch position {
        case .top:
            originX = screenFrame.origin.x + (screenFrame.width - overlayWidth) / 2
            originY = screenFrame.origin.y + screenFrame.height - overlayHeight - edgeOffset
        case .center:
            originX = screenFrame.origin.x + (screenFrame.width - overlayWidth) / 2
            originY = screenFrame.origin.y + (screenFrame.height - overlayHeight) / 2
        case .bottom:
            originX = screenFrame.origin.x + (screenFrame.width - overlayWidth) / 2
            originY = screenFrame.origin.y + edgeOffset
        case .topLeft:
            originX = screenFrame.origin.x + edgeOffset
            originY = screenFrame.origin.y + screenFrame.height - overlayHeight - edgeOffset
        case .topRight:
            originX = screenFrame.origin.x + screenFrame.width - overlayWidth - edgeOffset
            originY = screenFrame.origin.y + screenFrame.height - overlayHeight - edgeOffset
        case .bottomLeft:
            originX = screenFrame.origin.x + edgeOffset
            originY = screenFrame.origin.y + edgeOffset
        case .bottomRight:
            originX = screenFrame.origin.x + screenFrame.width - overlayWidth - edgeOffset
            originY = screenFrame.origin.y + edgeOffset
        }

        setFrameOrigin(NSPoint(x: originX, y: originY))
    }

    // MARK: - 자동 숨김 타이머

    private func scheduleAutoHide() {
        cancelAutoHide()

        let workItem = DispatchWorkItem { [weak self] in
            self?.hide()
        }
        autoHideWorkItem = workItem

        DispatchQueue.main.asyncAfter(
            deadline: .now() + Settings.shared.displayDuration + fadeDuration,
            execute: workItem
        )
    }

    private func cancelAutoHide() {
        autoHideWorkItem?.cancel()
        autoHideWorkItem = nil
    }
}
