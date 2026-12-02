import Cocoa
import SwiftUI

public final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = Settings.shared
    private let permissions = Permissions.shared
    private let controller = Controller()
    private var menuBar: MenuBar?
    private var window: NSWindow?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        menuBar = MenuBar(settings: settings, permissions: permissions) { [weak self] in self?.showSettings() }
        controller.start()
        permissions.startWatching()

        // First launch: ask for permission and open Settings so the app explains itself.
        if !permissions.accessibilityGranted {
            permissions.request()
            showSettings()
        }
    }

    public func applicationWillTerminate(_ notification: Notification) {
        TrackpadMonitor.shared.stop()
        ModifierClickTap.shared.stop()
        HotkeyManager.shared.unregister()
    }

    // Opening the app again (Spotlight, Finder) brings up Settings.
    public func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return true
    }

    func showSettings() {
        if window == nil {
            let hosting = NSHostingController(rootView: SettingsView(settings: settings, permissions: permissions))
            let w = NSWindow(contentViewController: hosting)
            w.title = "MidClick"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
