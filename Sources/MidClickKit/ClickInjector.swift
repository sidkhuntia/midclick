import Cocoa

/// Posts middle-button events at the cursor.
public enum ClickInjector {
    /// Where the cursor is, in the global top-left coordinate space CGEvent uses.
    static var cursor: CGPoint { CGEvent(source: nil)?.location ?? .zero }

    public static func middleClick(at point: CGPoint? = nil) {
        let p = point ?? cursor
        post(.otherMouseDown, at: p)
        post(.otherMouseUp, at: p)
    }

    public static func post(_ type: CGEventType, at point: CGPoint, clickCount: Int64 = 1) {
        guard let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .center) else { return }
        event.setIntegerValueField(.mouseEventButtonNumber, value: 2)
        event.setIntegerValueField(.mouseEventClickState, value: clickCount)
        event.post(tap: .cghidEventTap)
    }
}
