import XCTest
@testable import Fioka

/// The permission is faked, so no test shows a dialog or an overlay.
@MainActor
class ScreenRecordingTests: XCTestCase {
  private let isAllowed = ScreenRecording.isAllowed
  private let explain = ScreenRecording.explain
  private var explanations = 0

  override func setUp() {
    explanations = 0
    ScreenRecording.explain = { [weak self] in self?.explanations += 1 }
  }

  override func tearDown() {
    ScreenRecording.isAllowed = isAllowed
    ScreenRecording.explain = explain
  }

  func testAllowedPassesWithoutExplaining() {
    ScreenRecording.isAllowed = { true }
    XCTAssertTrue(ScreenRecording.check())
    XCTAssertEqual(explanations, 0)
  }

  func testScreenshotWithoutPermissionExplainsInsteadOfCapturing() {
    ScreenRecording.isAllowed = { false }
    ScreenshotController.shared.capture()
    XCTAssertFalse(ScreenshotController.shared.isCapturing)
    XCTAssertEqual(explanations, 1)
  }

  func testTextCaptureWithoutPermissionExplainsInsteadOfCapturing() {
    ScreenRecording.isAllowed = { false }
    TextCaptureController.shared.capture()
    XCTAssertFalse(RegionSelector.shared.isActive)
    XCTAssertEqual(explanations, 1)
  }
}
