import AppKit
import CoreGraphics

let size = 1024
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: cs,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
)!

ctx.saveGState()

// ── Background: rounded rect, dark gradient ───────────────────────────────
let radius: CGFloat = 220
let full = CGRect(x: 0, y: 0, width: size, height: size)
let path = CGPath(roundedRect: full, cornerWidth: radius, cornerHeight: radius, transform: nil)
ctx.addPath(path)
ctx.clip()

let bgColors = [
    CGColor(red: 0.06, green: 0.06, blue: 0.10, alpha: 1),
    CGColor(red: 0.11, green: 0.11, blue: 0.20, alpha: 1),
]
let grad = CGGradient(colorsSpace: cs, colors: bgColors as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: size), end: CGPoint(x: size, y: 0), options: [])

// ── Orange box outline (the "black box" casing) ───────────────────────────
let orange = CGColor(red: 1.0, green: 0.42, blue: 0.12, alpha: 1)
let boxInset: CGFloat = 140
let boxRect = full.insetBy(dx: boxInset, dy: boxInset)
let boxPath = CGPath(roundedRect: boxRect, cornerWidth: 80, cornerHeight: 80, transform: nil)

// Glow behind the box
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 60, color: CGColor(red: 1.0, green: 0.42, blue: 0.12, alpha: 0.5))
ctx.setStrokeColor(orange)
ctx.setLineWidth(14)
ctx.addPath(boxPath)
ctx.strokePath()
ctx.restoreGState()

// Solid stroke
ctx.setStrokeColor(orange)
ctx.setLineWidth(10)
ctx.addPath(boxPath)
ctx.strokePath()

// ── Circuit-board nodes: 3 × 3 grid of dots inside the box ───────────────
let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)
let dimWhite = CGColor(red: 1, green: 1, blue: 1, alpha: 0.25)

let gridStart = CGPoint(x: 290, y: 290)
let gridStep: CGFloat = 148
let dotR: CGFloat = 14
let smR: CGFloat = 7

// Connection lines first (drawn under dots)
ctx.setStrokeColor(dimWhite)
ctx.setLineWidth(4)
for row in 0..<3 {
    for col in 0..<3 {
        let x = gridStart.x + CGFloat(col) * gridStep
        let y = gridStart.y + CGFloat(row) * gridStep
        if col < 2 {
            ctx.move(to: CGPoint(x: x + dotR, y: y))
            ctx.addLine(to: CGPoint(x: x + gridStep - dotR, y: y))
        }
        if row < 2 {
            ctx.move(to: CGPoint(x: x, y: y + dotR))
            ctx.addLine(to: CGPoint(x: x, y: y + gridStep - dotR))
        }
    }
}
ctx.strokePath()

// Dots: corners are orange, edges are dim white, center is white
let nodeColors: [[CGColor]] = [
    [orange, dimWhite, orange],
    [dimWhite, white, dimWhite],
    [orange, dimWhite, orange],
]
let nodeRadii: [[CGFloat]] = [
    [dotR, smR, dotR],
    [smR, dotR * 1.5, smR],
    [dotR, smR, dotR],
]

for row in 0..<3 {
    for col in 0..<3 {
        let x = gridStart.x + CGFloat(col) * gridStep
        let y = gridStart.y + CGFloat(row) * gridStep
        let r = nodeRadii[row][col]
        let color = nodeColors[row][col]

        // Glow for bright nodes
        if color === white || color === orange {
            ctx.saveGState()
            let glowColor = (color === orange)
                ? CGColor(red: 1.0, green: 0.42, blue: 0.12, alpha: 0.6)
                : CGColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 0.5)
            ctx.setShadow(offset: .zero, blur: 20, color: glowColor)
            ctx.setFillColor(color)
            ctx.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            ctx.restoreGState()
        } else {
            ctx.setFillColor(color)
            ctx.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
        }
    }
}

// ── Corner screws (detail) ────────────────────────────────────────────────
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.15))
ctx.setLineWidth(3)
let screwOffsets: [(CGFloat, CGFloat)] = [(170, 170), (854, 170), (170, 854), (854, 854)]
for (sx, sy) in screwOffsets {
    ctx.strokeEllipse(in: CGRect(x: sx - 12, y: sy - 12, width: 24, height: 24))
    ctx.move(to: CGPoint(x: sx - 7, y: sy)); ctx.addLine(to: CGPoint(x: sx + 7, y: sy))
    ctx.move(to: CGPoint(x: sx, y: sy - 7)); ctx.addLine(to: CGPoint(x: sx, y: sy + 7))
    ctx.strokePath()
}

ctx.restoreGState()

// ── Save PNG ──────────────────────────────────────────────────────────────
let cgImage = ctx.makeImage()!
let nsImage = NSBitmapImageRep(cgImage: cgImage)
let png = nsImage.representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: "icon-1024.png"))
print("icon-1024.png written")
