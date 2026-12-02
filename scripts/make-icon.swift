// Renders Resources/AppIcon.icns: a rust-to-amber squircle with a mouse whose middle button is lit.
import AppKit

func render(_ px: Int) -> Data {
    let size = CGFloat(px)
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()
    let rect = NSRect(x: size * 0.08, y: size * 0.08, width: size * 0.84, height: size * 0.84)
    let path = NSBezierPath(roundedRect: rect, xRadius: size * 0.19, yRadius: size * 0.19)
    NSGradient(colors: [NSColor(red: 0.96, green: 0.52, blue: 0.22, alpha: 1), NSColor(red: 0.74, green: 0.25, blue: 0.13, alpha: 1)])!
        .draw(in: path, angle: -90)

    // mouse body
    let w = size * 0.30, h = size * 0.46
    let body = NSRect(x: (size - w) / 2, y: (size - h) / 2 - size * 0.01, width: w, height: h)
    let mouse = NSBezierPath(roundedRect: body, xRadius: w / 2, yRadius: w / 2)
    NSColor.white.setFill(); mouse.fill()

    // split line and lit middle button
    NSColor(red: 0.74, green: 0.25, blue: 0.13, alpha: 0.35).setStroke()
    let split = NSBezierPath(); split.lineWidth = size * 0.012
    split.move(to: NSPoint(x: body.midX, y: body.maxY)); split.line(to: NSPoint(x: body.midX, y: body.maxY - h * 0.38))
    split.stroke()
    let wheel = NSBezierPath(roundedRect: NSRect(x: body.midX - w * 0.07, y: body.maxY - h * 0.33, width: w * 0.14, height: h * 0.2), xRadius: w * 0.07, yRadius: w * 0.07)
    NSColor(red: 0.96, green: 0.52, blue: 0.22, alpha: 1).setFill(); wheel.fill()
    img.unlockFocus()

    let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
    return rep.representation(using: .png, properties: [:])!
}

let dir = CommandLine.arguments[1]
let set = "\(dir)/AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! render(base).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base).png"))
    try! render(base * 2).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base)@2x.png"))
}
