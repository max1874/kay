#!/usr/bin/env swift
// Makes the Mac and Windows icons from the iPhone one. Run via `make icon`.
//
// The drawing is macOS/Resources/AppIcon.svg. iOS/Kay/Assets.xcassets/AppIcon.appiconset/AppIcon.png is that
// file rendered by a browser at 1024 px without an alpha channel: AppKit's SVG reader drops the blur and the mask.

import AppKit

let root = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".")
let drawing = NSBitmapImageRep(data: try Data(contentsOf: root.appendingPathComponent(
    "iOS/Kay/Assets.xcassets/AppIcon.appiconset/AppIcon.png")))!.cgImage!

/// iPhone icons fill the square and the system rounds them; the desktop ones sit on an inset squircle.
func png(_ pixels: Int) -> Data {
    let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let inset = CGFloat(pixels) * 0.08
    let rect = CGRect(x: 0, y: 0, width: pixels, height: pixels).insetBy(dx: inset, dy: inset)
    let radius = rect.width * 0.2237  // Apple's continuous-corner ratio
    context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
    context.clip()
    context.interpolationQuality = .high
    context.draw(drawing, in: rect)
    return NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
}

/// An .ico is a directory of 16-byte entries followed by the images, here PNGs.
func ico(_ sizes: [Int]) -> Data {
    func bytes(_ value: Int, _ count: Int) -> [UInt8] { (0..<count).map { UInt8(value >> ($0 * 8) & 0xff) } }
    let images = sizes.map(png)
    var file = Data(bytes(0, 2) + bytes(1, 2) + bytes(sizes.count, 2))
    var offset = file.count + 16 * sizes.count
    for (size, image) in zip(sizes, images) {
        file.append(contentsOf: bytes(size, 1) + bytes(size, 1) + [0, 0] + bytes(1, 2) + bytes(32, 2)
            + bytes(image.count, 4) + bytes(offset, 4))
        offset += image.count
    }
    return images.reduce(file, +)
}

let iconset = root.appendingPathComponent("build/AppIcon.iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try png(base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try png(base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
let iconutil = try Process.run(URL(fileURLWithPath: "/usr/bin/iconutil"), arguments: [
    "-c", "icns", iconset.path, "-o", root.appendingPathComponent("macOS/Resources/AppIcon.icns").path])
iconutil.waitUntilExit()
guard iconutil.terminationStatus == 0 else { fatalError("iconutil failed") }

let windows = root.appendingPathComponent("windows/src-tauri/icons")
for (name, pixels) in ["32x32": 32, "128x128": 128, "128x128@2x": 256, "icon": 512] {
    try png(pixels).write(to: windows.appendingPathComponent("\(name).png"))
}
try ico([16, 24, 32, 48, 64, 256]).write(to: windows.appendingPathComponent("icon.ico"))
