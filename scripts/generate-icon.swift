import AppKit
import Foundation

let sizes: [(name: String, side: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

func drawIcon(side: Int) -> NSImage {
    let image = NSImage(size: NSSize(width: side, height: side))
    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: side, height: side)
    NSColor(calibratedRed: 0.08, green: 0.08, blue: 0.1, alpha: 1).setFill()
    NSBezierPath(ovalIn: rect).fill()

    let inset = CGFloat(side) * 0.18
    let dotRect = rect.insetBy(dx: inset, dy: inset)
    NSColor.white.setFill()
    NSBezierPath(ovalIn: dotRect).fill()

    image.unlockFocus()
    return image
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let iconset = root.appendingPathComponent("Resources/AppIcon.iconset")
let icnsOut = root.appendingPathComponent("Resources/AppIcon.icns")

try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

for entry in sizes {
    let image = drawIcon(side: entry.side)
    guard let tiff = image.tiffRepresentation,
          let rep = NSBitmapImageRep(data: tiff),
          let png = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed to render \(entry.name)\n", stderr)
        exit(1)
    }
    let url = iconset.appendingPathComponent(entry.name)
    try png.write(to: url)
}

let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", icnsOut.path]
try task.run()
task.waitUntilExit()
guard task.terminationStatus == 0 else {
    fputs("iconutil failed\n", stderr)
    exit(1)
}

try FileManager.default.removeItem(at: iconset)
print("Wrote \(icnsOut.path)")
