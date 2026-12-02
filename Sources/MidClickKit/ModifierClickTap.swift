import Cocoa

/// Turns a left click held with a chosen modifier into a middle click.
/// It needs Accessibility permission because it changes events in flight.
public final class ModifierClickTap {
    public static let shared = ModifierClickTap()

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    fileprivate var modifier: CGEventFlags = .maskAlternate
    fileprivate var isDown = false

    public var isRunning: Bool { tap != nil }

    /// Starts (or retargets) the tap. Returns false without Accessibility permission.
    @discardableResult
    public func start(modifier flag: CGEventFlags) -> Bool {
        modifier = flag
        if tap != nil { return true }
        let mask: CGEventMask = (1 << CGEventType.leftMouseDown.rawValue)
            | (1 << CGEventType.leftMouseUp.rawValue)
            | (1 << CGEventType.leftMouseDragged.rawValue)
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, _ in ModifierClickTap.shared.handle(type, event) },
            userInfo: nil
        ) else { return false }
        tap = port
        source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        return true
    }

    public func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CGEvent.tapEnable(tap: tap, enable: false); CFMachPortInvalidate(tap) }
        tap = nil; source = nil; isDown = false
    }

    fileprivate func handle(_ type: CGEventType, _ event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        case .leftMouseDown:
            // Only that modifier, so ⌘⌥-click and friends are left alone.
            let others: CGEventFlags = [.maskCommand, .maskAlternate, .maskControl, .maskShift]
            guard event.flags.contains(modifier), event.flags.intersection(others) == modifier else {
                return Unmanaged.passUnretained(event)
            }
            isDown = true
            ClickInjector.post(.otherMouseDown, at: event.location, clickCount: event.getIntegerValueField(.mouseEventClickState))
            return nil
        case .leftMouseDragged:
            guard isDown else { return Unmanaged.passUnretained(event) }
            ClickInjector.post(.otherMouseDragged, at: event.location)
            return nil
        case .leftMouseUp:
            guard isDown else { return Unmanaged.passUnretained(event) }
            isDown = false
            ClickInjector.post(.otherMouseUp, at: event.location)
            return nil
        default:
            return Unmanaged.passUnretained(event)
        }
    }
}

extension ClickModifier {
    var flag: CGEventFlags? {
        switch self {
        case .none: return nil
        case .option: return .maskAlternate
        case .control: return .maskControl
        case .command: return .maskCommand
        case .shift: return .maskShift
        }
    }
}
