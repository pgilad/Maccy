import AppKit
import ApplicationServices

/// Sends ⌘V to the frontmost application. This needs the permission `Permissions.accessibilityName`.
enum Paster {
  enum Access {
    case allApps
    case someApps
    case none
  }

  private static let allApps = kAXTrustedCheckTargetAllApplications as String

  /// The user can allow Maccy to control all apps or only some.
  static var access: Access {
    if isTrusted(for: allApps) {
      return .allApps
    }
    return AXIsProcessTrusted() ? .someApps : .none
  }

  /// Whether the app that gets the keystroke accepts it.
  static var isTrusted: Bool {
    guard let app = NSWorkspace.shared.frontmostApplication, app != .current else {
      return AXIsProcessTrusted()
    }
    // The user can choose only apps with a bundle ID. Other apps need access to all apps.
    return isTrusted(for: app.bundleIdentifier ?? allApps)
  }

  /// Shows the system prompt that asks for access to all apps.
  static func requestAccess() {
    _ = isTrusted(for: allApps, prompt: true)
  }

  private static func isTrusted(for target: String, prompt: Bool = false) -> Bool {
    let options: [String: Any] = [
      // The value of kAXTrustedCheckOptionPrompt. The global is not concurrency-safe in Swift 6.
      "AXTrustedCheckOptionPrompt": prompt,
      kAXTrustedCheckOptionTargetBundleIdentifier as String: target,
    ]
    return AXIsProcessTrustedWithOptions(options as CFDictionary)
  }

  /// Returns `false` when the permission is missing. Then nothing is sent.
  @discardableResult
  static func paste() -> Bool {
    guard isTrusted else {
      return false
    }
    let keyCode = KeyboardLayout.pasteKeyCode
    // 0x000008 marks the left ⌘ key as down. Some apps check the device-dependent flag.
    let flags = CGEventFlags(rawValue: CGEventFlags.maskCommand.rawValue | 0x000008)
    let source = CGEventSource(stateID: .combinedSessionState)
    // Ignore the physical keyboard while the synthetic keystroke is in flight.
    source?.setLocalEventsFilterDuringSuppressionState(
      [.permitLocalMouseEvents, .permitSystemDefinedEvents],
      state: .eventSuppressionStateSuppressionInterval
    )
    let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
    let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
    keyDown?.flags = flags
    keyUp?.flags = flags
    keyDown?.post(tap: .cgSessionEventTap)
    keyUp?.post(tap: .cgSessionEventTap)
    return true
  }
}
