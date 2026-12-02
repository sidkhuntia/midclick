import Cocoa
import Combine

/// The status item and its menu.
final class MenuBar: NSObject, NSMenuDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let settings: Settings
    private let permissions: Permissions
    private let openSettings: () -> Void
    private var bag = Set<AnyCancellable>()

    init(settings: Settings, permissions: Permissions, openSettings: @escaping () -> Void) {
        self.settings = settings
        self.permissions = permissions
        self.openSettings = openSettings
        super.init()

        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        item.button?.toolTip = "MidClick"

        settings.objectWillChange.merge(with: permissions.objectWillChange)
            .debounce(for: .milliseconds(30), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshIcon() }
            .store(in: &bag)
        refreshIcon()
    }

    private func refreshIcon() {
        let active = settings.isEnabled && permissions.accessibilityGranted
        let symbol = permissions.accessibilityGranted ? "computermouse.fill" : "exclamationmark.triangle.fill"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "MidClick")
        image?.isTemplate = true
        item.button?.image = image
        item.button?.appearsDisabled = !active
    }

    // Rebuilt on every open so the checkmarks and status line are always current.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let status: String
        if !permissions.accessibilityGranted { status = "Needs Accessibility access" }
        else if !settings.isEnabled { status = "Paused" }
        else { status = "Active" + (TrackpadMonitor.shared.deviceCount == 0 && settings.threeFingerTap ? " (no trackpad found)" : "") }
        let header = NSMenuItem(title: status, action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        if !permissions.accessibilityGranted {
            menu.addItem(action("Allow Accessibility…", #selector(allow)))
        } else {
            let toggle = action(settings.isEnabled ? "Pause MidClick" : "Resume MidClick", #selector(toggle))
            menu.addItem(toggle)
        }
        menu.addItem(.separator())
        menu.addItem(action("Settings…", #selector(showSettings), key: ","))
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit MidClick", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
    }

    private func action(_ title: String, _ sel: Selector, key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: sel, keyEquivalent: key)
        i.target = self
        return i
    }

    @objc private func toggle() { settings.isEnabled.toggle() }
    @objc private func allow() { permissions.request() }
    @objc private func showSettings() { openSettings() }
}
