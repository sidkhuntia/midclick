import Cocoa
import Combine

/// Keeps the three triggers in line with the settings and the permission state.
public final class Controller {
    private let settings: Settings
    private let permissions: Permissions
    private var bag = Set<AnyCancellable>()

    public init(settings: Settings = .shared, permissions: Permissions = .shared) {
        self.settings = settings
        self.permissions = permissions
    }

    public func start() {
        HotkeyManager.shared.onTrigger = { [weak self] in
            guard let self, self.settings.isEnabled, self.permissions.accessibilityGranted else { return }
            ClickInjector.middleClick()
        }

        // Re-apply whenever any input changes. Settings publish before the value
        // lands, so hop to the next runloop turn.
        Publishers.MergeMany(
            settings.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            permissions.objectWillChange.map { _ in () }.eraseToAnyPublisher()
        )
        .debounce(for: .milliseconds(30), scheduler: DispatchQueue.main)
        .sink { [weak self] in self?.apply() }
        .store(in: &bag)

        apply()
    }

    public func apply() {
        let on = settings.isEnabled
        let trusted = permissions.accessibilityGranted

        if on && trusted && settings.threeFingerTap { TrackpadMonitor.shared.start() } else { TrackpadMonitor.shared.stop() }

        if on && trusted, let flag = settings.modifierClick.flag {
            if !ModifierClickTap.shared.start(modifier: flag) { permissions.startWatching() }
        } else {
            ModifierClickTap.shared.stop()
        }

        if on && trusted && settings.shortcutEnabled {
            HotkeyManager.shared.register(settings.shortcut)
        } else {
            HotkeyManager.shared.unregister()
        }
    }
}
