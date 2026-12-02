import Foundation

/// One finger on the trackpad surface, positions normalised to 0...1.
public struct Touch: Equatable {
    public var id: Int32
    public var x: Float
    public var y: Float
    public init(id: Int32, x: Float, y: Float) { self.id = id; self.x = x; self.y = y }
}

/// Recognises a three-finger tap from a stream of touch frames.
///
/// A tap is exactly three fingers that land together, barely move, and lift
/// within a short time. Four fingers, a slow press, or a drag cancels it, so
/// swipes and Mission Control gestures never fire a click.
public struct TapDetector {
    public var maxDuration: TimeInterval = 0.35
    public var maxLandingSpread: TimeInterval = 0.12
    public var maxTravel: Float = 0.04

    private var firstTouchTime: TimeInterval?
    private var threeFingerTime: TimeInterval?
    private var start: [Int32: (x: Float, y: Float)] = [:]
    private var cancelled = false

    public init() {}

    /// Feed one frame. Returns the tap position (centroid, 0...1) when the last
    /// finger lifts after a valid three-finger tap, otherwise nil.
    public mutating func feed(_ touches: [Touch], at time: TimeInterval) -> (x: Float, y: Float)? {
        let n = touches.count

        if n == 0 {
            defer { reset() }
            guard !cancelled, let first = firstTouchTime, let three = threeFingerTime,
                  time - first <= maxDuration, three - first <= maxLandingSpread,
                  start.count == 3 else { return nil }
            let xs = start.values.map(\.x), ys = start.values.map(\.y)
            return (xs.reduce(0, +) / 3, ys.reduce(0, +) / 3)
        }

        if firstTouchTime == nil { firstTouchTime = time }
        if n > 3 { cancelled = true }
        if time - (firstTouchTime ?? time) > maxDuration { cancelled = true }

        if n == 3 && threeFingerTime == nil {
            threeFingerTime = time
            start = Dictionary(uniqueKeysWithValues: touches.map { ($0.id, (x: $0.x, y: $0.y)) })
        } else if threeFingerTime != nil {
            for t in touches {
                guard let s = start[t.id] else { cancelled = true; continue }
                if abs(t.x - s.x) > maxTravel || abs(t.y - s.y) > maxTravel { cancelled = true }
            }
        }
        return nil
    }

    public mutating func reset() {
        firstTouchTime = nil
        threeFingerTime = nil
        start = [:]
        cancelled = false
    }
}
