import AppKit

guard CommandLine.arguments.count == 2 else { exit(1) }

let output = CommandLine.arguments[1]
let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)

func fillCircle(_ center: NSPoint, radius: CGFloat, color: NSColor) {
    color.setFill()
    NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)).fill()
}

func fillRoundedRect(_ rect: NSRect, radius: CGFloat, color: NSColor) {
    color.setFill()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}

let primary = NSColor(red: 1.00, green: 0.67, blue: 0.26, alpha: 1)
let secondary = NSColor(red: 0.96, green: 0.35, blue: 0.09, alpha: 1)

image.lockFocus()
let canvas = NSRect(origin: .zero, size: size)
let background = NSBezierPath(roundedRect: canvas, xRadius: 230, yRadius: 230)
let gradient = NSGradient(colors: [primary, secondary])!
gradient.draw(in: background, angle: -35)

// Soft lift in the corner keeps the icon from feeling flat.
fillCircle(NSPoint(x: 276, y: 770), radius: 300, color: NSColor.white.withAlphaComponent(0.14))

// Subtle frame for dock/readability.
let frame = NSBezierPath(roundedRect: canvas.insetBy(dx: 22, dy: 22), xRadius: 214, yRadius: 214)
NSColor.white.withAlphaComponent(0.12).setStroke()
frame.lineWidth = 3.5
frame.stroke()

// Main mark: bold capital "T" in pure geometry.
let markColor = NSColor.white
let baseX: CGFloat = 292
let baseY: CGFloat = 246
let width: CGFloat = 460
let lineH: CGFloat = 110
let gap: CGFloat = 130
let barW = width
let stemW: CGFloat = 116
let r: CGFloat = 54

// T = top bar plus vertical stem
fillRoundedRect(NSRect(x: baseX, y: baseY + (2 * gap), width: barW, height: lineH), radius: lineH * 0.45, color: markColor)
fillRoundedRect(NSRect(x: 512 - stemW * 0.5, y: baseY, width: stemW, height: width + lineH * 0.8), radius: r, color: markColor)

// A tiny translation cue made from one stroke only: simple and legible.
let cueColor = NSColor(red: 0.97, green: 0.86, blue: 0.70, alpha: 0.9)
NSColor.white.withAlphaComponent(0.0).setFill()

let arcY: CGFloat = 188
let cueStart = NSPoint(x: 700, y: arcY)
let cueMid = NSPoint(x: 748, y: arcY + 50)
let cueEnd = NSPoint(x: 700, y: arcY + 100)
let arc = NSBezierPath()
arc.move(to: cueStart)
arc.curve(to: cueMid, controlPoint1: NSPoint(x: 810, y: arcY + 26), controlPoint2: NSPoint(x: 810, y: arcY + 44))
arc.line(to: cueEnd)
arc.lineWidth = 18
arc.lineCapStyle = .round
arc.lineJoinStyle = .round
cueColor.setStroke()
arc.stroke()

fillRoundedRect(NSRect(x: 700, y: 278, width: 36, height: 140), radius: 18, color: cueColor.withAlphaComponent(0.32))

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    exit(2)
}
try png.write(to: URL(fileURLWithPath: output))
