// Genera il logo di AlfredO in stile hi-end: "A" e "O" grandi a tratto sottile,
// "lfred" piccolo e spaziato al centro con un baffo sottile sotto, "AUDIO OUTPUT" in oro tra due filetti.
// Usa solo font di sistema (Avenir Next).
//
// Uso: swiftc Mustache.swift tools/make_logo/main.swift -o make_logo && ./make_logo <cartella_output>
// Produce:
//   logo-dark.png   argento, sfondo trasparente (per fondi scuri)
//   logo-light.png  nero, sfondo trasparente (per fondi chiari)
//   logo-panel.png  argento su pannello nero (social, presentazioni)

import AppKit
import CoreText

// MARK: Parametri del marchio
let bigFont = "AvenirNext-UltraLight", smallFont = "AvenirNext-Regular", subFont = "AvenirNext-Medium"
let bigSize: CGFloat = 520
let smallSize: CGFloat = bigSize * 0.30, smallTracking: CGFloat = bigSize * 0.115
let gold = CGColor(red: 0.80, green: 0.64, blue: 0.38, alpha: 1)

// MARK: Testo → tracciato
func textPath(_ text: String, _ fontName: String, _ size: CGFloat, tracking: CGFloat = 0) -> (CGPath, CGFloat) {
    let font = CTFontCreateWithName(fontName as CFString, size, nil)
    let attr = NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking])
    let line = CTLineCreateWithAttributedString(attr)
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
    // larghezza senza la spaziatura dopo l'ultima lettera
    return (p, CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) - tracking)
}

// MARK: Composizione
let (pA, wA) = textPath("A", bigFont, bigSize)
let (pL, wL) = textPath("lfred", smallFont, smallSize, tracking: smallTracking)
let (pO, _) = textPath("O", bigFont, bigSize)
let capH = CTFontGetCapHeight(CTFontCreateWithName(bigFont as CFString, bigSize, nil))
let gap = bigSize * 0.07
let lb = pL.boundingBoxOfPath
let lY = (capH - lb.height) / 2 - lb.minY   // "lfred" centrato verticalmente

let mark = CGMutablePath()
mark.addPath(pA)
mark.addPath(pL, transform: CGAffineTransform(translationX: wA + gap, y: lY))
mark.addPath(pO, transform: CGAffineTransform(translationX: wA + gap + wL + gap, y: 0))
let mb = mark.boundingBoxOfPath

// Baffo minimale pieno, centrato sotto "lfred", nello spazio fino alla linea di base
let lfredMidX = wA + gap + lb.midX
let lfredBottom = lY + lb.minY
let mW = lb.width * 0.34, mH = mW / Mustache.aspect
let mRect = CGRect(x: lfredMidX - mW / 2, y: (lfredBottom - mH) * 0.15, width: mW, height: mH) // vicino alla linea di base
let mustache = Mustache.path(in: mRect).cgPath

let subSize = bigSize * 0.11
let (pS, _) = textPath("AUDIO OUTPUT", subFont, subSize, tracking: subSize * 0.6)
let sb0 = pS.boundingBoxOfPath
let sub = CGMutablePath()
sub.addPath(pS, transform: CGAffineTransform(translationX: mb.midX - sb0.midX,
                                             y: mb.minY - bigSize * 0.24 - sb0.maxY))
let sb = sub.boundingBoxOfPath
let content = mb.union(sb)

// MARK: Disegno
enum Variant { case dark, light, panel }

func render(_ v: Variant, to url: URL) {
    let pad: CGFloat = v == .panel ? 220 : 40
    let W = Int(content.width + pad * 2), H = Int(content.height + pad * 2)
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    if v == .panel {
        // pannello nero con leggera sfumatura, come un frontale in alluminio anodizzato
        let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                            colors: [CGColor(red: 0.09, green: 0.09, blue: 0.10, alpha: 1),
                                     CGColor(red: 0.03, green: 0.03, blue: 0.04, alpha: 1)] as CFArray, locations: nil)!
        ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: CGFloat(H)), end: .zero, options: [])
    }
    ctx.translateBy(x: pad - content.minX, y: pad - content.minY)

    // marchio: argento spazzolato (scuro/pannello) o nero (chiaro)
    ctx.saveGState(); ctx.addPath(mark); ctx.clip()
    let silver: [CGColor] = [CGColor(gray: 0.98, alpha: 1), CGColor(gray: 0.76, alpha: 1),
                             CGColor(gray: 0.94, alpha: 1), CGColor(gray: 0.68, alpha: 1)]
    let ink: [CGColor] = [CGColor(gray: 0.16, alpha: 1), CGColor(gray: 0.04, alpha: 1)]
    let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(),
                          colors: (v == .light ? ink : silver) as CFArray, locations: nil)!
    ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: mb.maxY), end: CGPoint(x: 0, y: mb.minY), options: [])
    ctx.restoreGState()

    // baffo pieno, in oro
    ctx.saveGState()
    ctx.addPath(mustache); ctx.clip()
    let goldGrad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: [CGColor(red: 0.98, green: 0.86, blue: 0.62, alpha: 1),
                                       CGColor(red: 0.78, green: 0.60, blue: 0.33, alpha: 1)] as CFArray, locations: nil)!
    ctx.drawLinearGradient(goldGrad, start: CGPoint(x: 0, y: mRect.maxY), end: CGPoint(x: 0, y: mRect.minY), options: [])
    ctx.restoreGState()

    // sottotitolo in oro con due filetti
    ctx.addPath(sub); ctx.setFillColor(gold); ctx.fillPath()
    ctx.setStrokeColor(gold); ctx.setLineWidth(bigSize * 0.006)
    let lineGap = subSize * 0.9
    ctx.move(to: CGPoint(x: mb.minX, y: sb.midY)); ctx.addLine(to: CGPoint(x: sb.minX - lineGap, y: sb.midY))
    ctx.move(to: CGPoint(x: sb.maxX + lineGap, y: sb.midY)); ctx.addLine(to: CGPoint(x: mb.maxX, y: sb.midY))
    ctx.strokePath()

    let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
    try! rep.representation(using: .png, properties: [:])!.write(to: url)
    print("Scritto \(url.lastPathComponent) (\(W)×\(H))")
}

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
render(.dark, to: out.appendingPathComponent("logo-dark.png"))
render(.light, to: out.appendingPathComponent("logo-light.png"))
render(.panel, to: out.appendingPathComponent("logo-panel.png"))
