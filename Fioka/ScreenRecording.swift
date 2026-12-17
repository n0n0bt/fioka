import AppKit

/// The Screen Recording permission, checked before anything covers the screen.
///
/// Without this, macOS shows its own permission dialog while the capture
/// crosshair is already up and taking every click, so the dialog cannot be
/// answered.
@MainActor
enum ScreenRecording {
  // Variables so tests can fake both sides.
  static var isAllowed: () -> Bool = { CGPreflightScreenCaptureAccess() }
  static var explain: () -> Void = showAlert

  private static var isExplaining = false

  /// Whether capturing can go ahead. If not, tells the user what to do.
  static func check() -> Bool {
    if isAllowed() { return true }
    explain()
    return false
  }

  private static func showAlert() {
    // The hotkey still fires while the alert is up.
    guard !isExplaining else { return }
    isExplaining = true
    defer { isExplaining = false }

    let alert = NSAlert()
    alert.messageText = "Fioka needs Screen Recording permission"
    alert.informativeText = """
      Turn on Fioka in System Settings → Privacy & Security → Screen & System Audio Recording, \
      then quit and reopen Fioka.

      If it is already on, remove Fioka from the list with the minus button and add it again: \
      the permission belongs to an earlier version of the app.
      """
    alert.addButton(withTitle: "Open System Settings")
    alert.addButton(withTitle: "Cancel")
    NSApp.activate(ignoringOtherApps: true)
    guard alert.runModal() == .alertFirstButtonReturn else { return }

    // Puts Fioka in the list, so there is a switch to turn on.
    CGRequestScreenCaptureAccess()
    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
      NSWorkspace.shared.open(url)
    }
  }
}
