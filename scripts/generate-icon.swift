#!/usr/bin/env swift

import Cocoa

// Generate a macOS app icon: rounded rect with a coffee cup + moon design

func createIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s))
    image.lockFocus()

    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }

    let rect = CGRect(x: 0, y: 0, width: s, height: s)
    let cornerRadius = s * 0.22 // macOS Big Sur style

    // Background gradient — deep indigo to dark blue
    let bgPath = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    ctx.addPath(bgPath)
    ctx.clip()

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let gradColors = [
        CGColor(colorSpace: colorSpace, components: [0.18, 0.12, 0.42, 1.0])!,  // deep purple
        CGColor(colorSpace: colorSpace, components: [0.08, 0.16, 0.38, 1.0])!,  // dark navy
    ]
    if let gradient = CGGradient(colorsSpace: colorSpace, colors: gradColors as CFArray, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: s), end: CGPoint(x: s, y: 0), options: [])
    }

    // Subtle inner glow at top
    let glowColor = CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.06])!
    ctx.setFillColor(glowColor)
    ctx.fillEllipse(in: CGRect(x: s * 0.1, y: s * 0.5, width: s * 0.8, height: s * 0.6))

    // Reset clip for drawing elements
    ctx.resetClip()
    ctx.addPath(bgPath)
    ctx.clip()

    // --- Draw coffee cup ---
    let white = CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.95])!
    ctx.setFillColor(white)
    ctx.setStrokeColor(white)
    ctx.setLineWidth(s * 0.02)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    // Cup body (rounded rectangle)
    let cupX = s * 0.24
    let cupY = s * 0.15
    let cupW = s * 0.38
    let cupH = s * 0.40
    let cupRadius = s * 0.06

    let cupRect = CGRect(x: cupX, y: cupY, width: cupW, height: cupH)
    let cupPath = CGPath(roundedRect: cupRect, cornerWidth: cupRadius, cornerHeight: cupRadius, transform: nil)
    ctx.addPath(cupPath)
    ctx.fillPath()

    // Cup handle (arc on the right side)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.0])!)
    ctx.setStrokeColor(white)
    ctx.setLineWidth(s * 0.045)
    let handleCenterX = cupX + cupW + s * 0.01
    let handleCenterY = cupY + cupH * 0.55
    let handleRadius = s * 0.09
    ctx.addArc(center: CGPoint(x: handleCenterX, y: handleCenterY),
               radius: handleRadius,
               startAngle: .pi * 0.4,
               endAngle: -.pi * 0.4,
               clockwise: true)
    ctx.strokePath()

    // Saucer (wide ellipse below cup)
    ctx.setFillColor(white)
    let saucerRect = CGRect(x: s * 0.17, y: s * 0.10, width: s * 0.52, height: s * 0.09)
    ctx.fillEllipse(in: saucerRect)

    // --- Steam wisps ---
    let steamColor = CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.7])!
    ctx.setStrokeColor(steamColor)
    ctx.setLineWidth(s * 0.025)
    ctx.setLineCap(.round)

    // Three steam curves
    for i in 0..<3 {
        let baseX = cupX + cupW * (0.25 + 0.25 * CGFloat(i))
        let baseY = cupY + cupH + s * 0.03
        let steamH = s * 0.18
        let waveW = s * 0.04

        ctx.move(to: CGPoint(x: baseX, y: baseY))
        ctx.addCurve(
            to: CGPoint(x: baseX, y: baseY + steamH),
            control1: CGPoint(x: baseX + waveW, y: baseY + steamH * 0.33),
            control2: CGPoint(x: baseX - waveW, y: baseY + steamH * 0.66)
        )
        ctx.strokePath()
    }

    // --- Small moon in top-right corner ---
    let moonColor = CGColor(colorSpace: colorSpace, components: [0.95, 0.90, 0.55, 0.8])!
    ctx.setFillColor(moonColor)

    let moonR = s * 0.10
    let moonCX = s * 0.78
    let moonCY = s * 0.80

    // Draw crescent: full circle minus an overlapping circle
    ctx.addArc(center: CGPoint(x: moonCX, y: moonCY), radius: moonR,
               startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()

    // Cut out part to make crescent
    let bgCutout = CGColor(colorSpace: colorSpace, components: [0.12, 0.14, 0.38, 1.0])!
    ctx.setFillColor(bgCutout)
    ctx.addArc(center: CGPoint(x: moonCX + moonR * 0.45, y: moonCY + moonR * 0.3),
               radius: moonR * 0.78,
               startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()

    // Tiny stars
    let starColor = CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 0.85, 0.6])!
    ctx.setFillColor(starColor)
    let stars: [(CGFloat, CGFloat, CGFloat)] = [
        (0.68, 0.92, 0.015),
        (0.88, 0.88, 0.012),
        (0.90, 0.72, 0.010),
        (0.72, 0.70, 0.013),
    ]
    for (sx, sy, sr) in stars {
        ctx.fillEllipse(in: CGRect(x: s * sx, y: s * sy, width: s * sr * 2, height: s * sr * 2))
    }

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to path: String, size: Int) {
    let s = NSSize(width: size, height: size)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = s

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(origin: .zero, size: s),
               from: NSRect(origin: .zero, size: image.size),
               operation: .copy,
               fraction: 1.0)
    NSGraphicsContext.restoreGraphicsState()

    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: path))
}

// --- Main ---

let iconsetDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "DontSleep.iconset"

// Create iconset directory
try? FileManager.default.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

// macOS iconset requires these specific sizes
let sizes: [(name: String, pixels: Int)] = [
    ("icon_16x16",        16),
    ("icon_16x16@2x",     32),
    ("icon_32x32",        32),
    ("icon_32x32@2x",     64),
    ("icon_128x128",     128),
    ("icon_128x128@2x",  256),
    ("icon_256x256",     256),
    ("icon_256x256@2x",  512),
    ("icon_512x512",     512),
    ("icon_512x512@2x", 1024),
]

print("Generating icon PNGs...")
for entry in sizes {
    let icon = createIcon(size: entry.pixels)
    let path = "\(iconsetDir)/\(entry.name).png"
    savePNG(icon, to: path, size: entry.pixels)
    print("  \(entry.name).png (\(entry.pixels)px)")
}

print("Done! Iconset at: \(iconsetDir)")
