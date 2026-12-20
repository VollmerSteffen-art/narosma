// make_icon.swift – draws the Narosma app icon (1024 px PNG).
// Usage: swift scripts/make_icon.swift Resources/AppIcon.png
// Then: ./scripts/build_icon.sh turns it into Resources/AppIcon.icns.
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// macOS icon grid: 824 px rounded square centred in 1024 px.
let box = NSRect(x: 100, y: 100, width: 824, height: 824)
let shape = NSBezierPath(roundedRect: box, xRadius: 185, yRadius: 185)
NSGradient(colors: [NSColor(srgbRed: 0.08, green: 0.13, blue: 0.25, alpha: 1),
                    NSColor(srgbRed: 0.16, green: 0.29, blue: 0.55, alpha: 1)])!.draw(in: shape, angle: -60)

// Warm glow (bronze / rose gold) in the upper right.
shape.addClip()
let glow = NSGradient(colors: [NSColor(srgbRed: 0.79, green: 0.55, blue: 0.53, alpha: 0.85),
                               NSColor(srgbRed: 0.66, green: 0.45, blue: 0.25, alpha: 0.35),
                               NSColor(srgbRed: 0.66, green: 0.45, blue: 0.25, alpha: 0)])!
glow.draw(fromCenter: NSPoint(x: 820, y: 860), radius: 0, toCenter: NSPoint(x: 820, y: 860), radius: 620, options: [])

// Three rising bars = "steps", in bronze → rose gold.
let bars: [(CGFloat, CGFloat)] = [(260, 220), (450, 340), (640, 470)]
for (i, (x, h)) in bars.enumerated() {
    let r = NSRect(x: x, y: 250, width: 130, height: h)
    let p = NSBezierPath(roundedRect: r, xRadius: 36, yRadius: 36)
    let t = CGFloat(i) / 2
    NSColor(srgbRed: 0.66 + 0.16 * t, green: 0.45 + 0.12 * t, blue: 0.25 + 0.30 * t, alpha: 1).setFill()
    p.fill()
}
// Check mark above the tallest bar.
let check = NSBezierPath()
check.move(to: NSPoint(x: 640, y: 800)); check.line(to: NSPoint(x: 690, y: 750)); check.line(to: NSPoint(x: 790, y: 860))
check.lineWidth = 34; check.lineCapStyle = .round; check.lineJoinStyle = .round
NSColor(srgbRed: 0.97, green: 0.90, blue: 0.86, alpha: 1).setStroke()
check.stroke()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("Icon: \(out)")
