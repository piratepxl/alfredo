// Genera l'icona dell'app: "A" e "O" argento (come due occhi) e il baffo oro sotto,
// su un pannello nero in stile hi-end.
// Uso: swiftc Mustache.swift tools/make_icon/main.swift -o make_icon && ./make_icon <iconset> [preview.png]

import AppKit
import CoreText

func glyphPath(_ text: String, _ fontName: String, _ size: CGFloat) -> CGPath {
    let font = CTFontCreateWithName(fontName as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font]))
    let p = CGMutablePath()
    for run in CTLineGetGlyphRuns(line) as! [CTRun] {
        let n = CTRunGetGlyphCount(run)
        var g = [CGGlyph](repeating: 0, count: n), pos = [CGPoint](repeating: .zero, count: n)
        CTRunGetGlyphs(run, CFRange(location: 0, length: n), &g)
        CTRunGetPositions(run, CFRange(location: 0, length: n), &pos)
        for i in 0..<n {
            if let gp = CTFontCreatePathForGlyph(font, g[i], nil) {
                p.addPath(gp, transform: CGAffineTransform(translationX: pos[i].x, y: pos[i].y))
            }
        }
    }
    return p
}

func renderIcon(size px: Int) -> Data {
    let S = CGFloat(px) / 1024
    let ctx = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.scaleBy(x: S, y: S)

    // Pannello: quadrato arrotondato nero (824×824 su tela 1024), con ombra
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    let tilePath = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: CGColor(gray: 0, alpha: 0.45))
    ctx.addPath(tilePath); ctx.setFillColor(CGColor(gray: 0.06, alpha: 1)); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState(); ctx.addPath(tilePath); ctx.clip()
    let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                        colors: [CGColor(red: 0.13, green: 0.13, blue: 0.15, alpha: 1),
                                 CGColor(red: 0.03, green: 0.03, blue: 0.04, alpha: 1)] as CFArray, locations: nil)!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: tile.maxY), end: CGPoint(x: 0, y: tile.minY), options: [])
    // filetto chiaro sul bordo superiore, come un frontale in alluminio
    ctx.addPath(tilePath); ctx.setStrokeColor(CGColor(gray: 1, alpha: 0.10)); ctx.setLineWidth(4); ctx.strokePath()
    ctx.restoreGState()

    // "A" e "O": stesso stile del logo, tratto un po' più pieno per leggersi anche piccoli
    let fontName = "AvenirNext-Regular", fs: CGFloat = 330
    let pA = glyphPath("A", fontName, fs), pO = glyphPath("O", fontName, fs)
    let bA = pA.boundingBoxOfPath, bO = pO.boundingBoxOfPath
    let spacing: CGFloat = 70
    let totalW = bA.width + spacing + bO.width
    let lettersY: CGFloat = 470
    let letters = CGMutablePath()
    letters.addPath(pA, transform: CGAffineTransform(translationX: 512 - totalW / 2 - bA.minX, y: lettersY - bA.minY))
    letters.addPath(pO, transform: CGAffineTransform(translationX: 512 - totalW / 2 + bA.width + spacing - bO.minX,
                                                     y: lettersY - bO.minY))
    let lb = letters.boundingBoxOfPath
    ctx.saveGState(); ctx.addPath(letters); ctx.clip()
    let silver = CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(),
                            colors: [CGColor(gray: 0.98, alpha: 1), CGColor(gray: 0.76, alpha: 1),
                                     CGColor(gray: 0.94, alpha: 1), CGColor(gray: 0.66, alpha: 1)] as CFArray, locations: nil)!
    ctx.drawLinearGradient(silver, start: CGPoint(x: 0, y: lb.maxY), end: CGPoint(x: 0, y: lb.minY), options: [])
    ctx.restoreGState()

    // Baffo oro, centrato sotto le lettere
    let mW: CGFloat = 470, mH = mW / Mustache.aspect
    let mRect = CGRect(x: 512 - mW / 2, y: 255, width: mW, height: mH)
    let m = Mustache.path(in: mRect).cgPath
    ctx.saveGState(); ctx.addPath(m); ctx.clip()
    let gold = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                          colors: [CGColor(red: 0.98, green: 0.86, blue: 0.62, alpha: 1),
                                   CGColor(red: 0.78, green: 0.60, blue: 0.33, alpha: 1)] as CFArray, locations: nil)!
    ctx.drawLinearGradient(gold, start: CGPoint(x: 0, y: mRect.maxY), end: CGPoint(x: 0, y: mRect.minY), options: [])
    ctx.restoreGState()

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    return rep.representation(using: .png, properties: [:])!
}

let args = CommandLine.arguments
let out = URL(fileURLWithPath: args.count > 1 ? args[1] : "AppIcon.iconset")
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! renderIcon(size: base).write(to: out.appendingPathComponent("icon_\(base)x\(base).png"))
    try! renderIcon(size: base * 2).write(to: out.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
if args.count > 2 { try! renderIcon(size: 1024).write(to: URL(fileURLWithPath: args[2])) }
print("Iconset scritto in \(out.path)")
