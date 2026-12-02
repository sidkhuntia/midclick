import SwiftUI
import Carbon.HIToolbox

/// A button that records the next key combination you press.
struct ShortcutRecorder: View {
    @Binding var shortcut: Shortcut
    @State private var recording = false
    @State private var monitor: Any?

    var body: some View {
        Button(recording ? "Press keys…" : shortcut.display) { recording ? stop() : start() }
            .buttonStyle(.bordered)
            .frame(minWidth: 110)
            .onDisappear(perform: stop)
    }

    private func start() {
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == UInt16(kVK_Escape) { stop(); return nil }
            let mods = Self.carbon(event.modifierFlags)
            // Require a modifier so a bare letter cannot hijack typing everywhere.
            guard mods != 0 else { NSSound.beep(); return nil }
            shortcut = Shortcut(keyCode: UInt32(event.keyCode), carbonModifiers: mods)
            stop()
            return nil
        }
    }

    private func stop() {
        recording = false
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }

    static func carbon(_ f: NSEvent.ModifierFlags) -> UInt32 {
        var m: UInt32 = 0
        if f.contains(.command) { m |= Shortcut.cmd }
        if f.contains(.shift) { m |= Shortcut.shift }
        if f.contains(.option) { m |= Shortcut.option }
        if f.contains(.control) { m |= Shortcut.control }
        return m
    }
}
