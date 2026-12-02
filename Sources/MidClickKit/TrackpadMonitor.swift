import Cocoa
import CMultitouch

/// Watches every trackpad for a three-finger tap and sends a middle click.
public final class TrackpadMonitor {
    public static let shared = TrackpadMonitor()
    public private(set) var deviceCount = 0

    private var detector = TapDetector()
    private let lock = NSLock()
    private var running = false
    private var wakeObserver: NSObjectProtocol?

    public func start() {
        guard !running else { return }
        running = true
        begin()
        // Devices are dropped across sleep, so start them again on wake.
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self?.restart() }
        }
    }

    public func stop() {
        guard running else { return }
        running = false
        mt_stop()
        deviceCount = 0
        if let o = wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(o) }
        wakeObserver = nil
    }

    public func restart() {
        guard running else { return }
        begin()
    }

    private func begin() {
        lock.lock(); detector.reset(); lock.unlock()
        deviceCount = Int(mt_start { _, touches, count, timestamp, _ in
            TrackpadMonitor.shared.frame(touches, Int(count), timestamp)
            return 0
        })
        if deviceCount == 0 { NSLog("MidClick: no trackpad found or MultitouchSupport unavailable") }
    }

    // Called on the multitouch thread, many times a second.
    fileprivate func frame(_ touches: UnsafeMutablePointer<MTTouch>?, _ count: Int, _ timestamp: Double) {
        var list: [Touch] = []
        if let touches, count > 0 {
            for i in 0..<count {
                let t = touches[i]
                list.append(Touch(id: t.identifier, x: t.normalized.position.x, y: t.normalized.position.y))
            }
        }
        lock.lock()
        let tapped = detector.feed(list, at: timestamp) != nil
        lock.unlock()
        if tapped {
            DispatchQueue.main.async { ClickInjector.middleClick() }
        }
    }
}
