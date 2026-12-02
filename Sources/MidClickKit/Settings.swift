import Foundation
import Combine
import ServiceManagement

/// A modifier that turns a left click into a middle click.
public enum ClickModifier: String, CaseIterable, Identifiable {
    case none, option, control, command, shift
    public var id: String { rawValue }
    public var label: String {
        switch self {
        case .none: return "Off"
        case .option: return "⌥ Option-click"
        case .control: return "⌃ Control-click"
        case .command: return "⌘ Command-click"
        case .shift: return "⇧ Shift-click"
        }
    }
}

/// A keyboard shortcut stored as a virtual key code and Carbon modifier mask.
public struct Shortcut: Codable, Equatable {
    public var keyCode: UInt32
    public var carbonModifiers: UInt32
    public static let `default` = Shortcut(keyCode: 46, carbonModifiers: Shortcut.cmd | Shortcut.shift) // ⌘⇧M

    public static let cmd: UInt32 = 1 << 8
    public static let shift: UInt32 = 1 << 9
    public static let option: UInt32 = 1 << 11
    public static let control: UInt32 = 1 << 12

    public var display: String {
        var s = ""
        if carbonModifiers & Shortcut.control != 0 { s += "⌃" }
        if carbonModifiers & Shortcut.option != 0 { s += "⌥" }
        if carbonModifiers & Shortcut.shift != 0 { s += "⇧" }
        if carbonModifiers & Shortcut.cmd != 0 { s += "⌘" }
        return s + (Shortcut.keyNames[keyCode] ?? "Key \(keyCode)")
    }

    static let keyNames: [UInt32: String] = [
        0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V", 11: "B", 12: "Q", 13: "W",
        14: "E", 15: "R", 16: "Y", 17: "T", 18: "1", 19: "2", 20: "3", 21: "4", 22: "6", 23: "5", 25: "9", 26: "7",
        28: "8", 29: "0", 31: "O", 32: "U", 34: "I", 35: "P", 37: "L", 38: "J", 40: "K", 45: "N", 46: "M",
        36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "⎋", 123: "←", 124: "→", 125: "↓", 126: "↑",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12",
    ]
}

/// User preferences, persisted in UserDefaults.
public final class Settings: ObservableObject {
    public static let shared = Settings()
    private let defaults: UserDefaults

    @Published public var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: "enabled") } }
    @Published public var threeFingerTap: Bool { didSet { defaults.set(threeFingerTap, forKey: "threeFingerTap") } }
    @Published public var modifierClick: ClickModifier { didSet { defaults.set(modifierClick.rawValue, forKey: "modifierClick") } }
    @Published public var shortcutEnabled: Bool { didSet { defaults.set(shortcutEnabled, forKey: "shortcutEnabled") } }
    @Published public var shortcut: Shortcut {
        didSet { defaults.set(try? JSONEncoder().encode(shortcut), forKey: "shortcut") }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: ["enabled": true, "threeFingerTap": true, "modifierClick": "option", "shortcutEnabled": true])
        isEnabled = defaults.bool(forKey: "enabled")
        threeFingerTap = defaults.bool(forKey: "threeFingerTap")
        modifierClick = ClickModifier(rawValue: defaults.string(forKey: "modifierClick") ?? "") ?? .option
        shortcutEnabled = defaults.bool(forKey: "shortcutEnabled")
        shortcut = defaults.data(forKey: "shortcut").flatMap { try? JSONDecoder().decode(Shortcut.self, from: $0) } ?? .default
    }

    // MARK: Launch at login

    public var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            objectWillChange.send()
            do {
                if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("MidClick: launch at login failed: \(error.localizedDescription)")
            }
        }
    }
}
