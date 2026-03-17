import Cocoa

// 테스트 환경에서는 NSApplication 실행을 건너뛴다.
// XCTest 프레임워크가 로드된 상태(테스트 실행 중)이면 앱 실행을 건너뛴다.
if NSClassFromString("XCTestCase") == nil {
    // Dock 아이콘 숨기기
    NSApplication.shared.setActivationPolicy(.accessory)

    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.run()
}
