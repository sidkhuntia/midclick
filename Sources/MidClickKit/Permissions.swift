import Cocoa
import Combine

/// Accessibility permission, which macOS requires to post and rewrite mouse events.
public final class Permissions: ObservableObject {
    public static let shared = Permissions()
    @Published public private(set) var accessibilityGranted = AXIsProcessTrusted()
    private var timer: Timer?

    /// Shows the system prompt once and starts watching for the grant.
    public func request() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        accessibilityGranted = AXIsProcessTrustedWithOptions(opts)
        startWatching()
    }

    public func startWatching() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            guard let self else { return }
            let now = AXIsProcessTrusted()
            if now != self.accessibilityGranted { self.accessibilityGranted = now }
        }
    }

    public func openSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}
