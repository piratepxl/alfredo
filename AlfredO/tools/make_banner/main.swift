// Genera l'immagine di copertina del progetto (anteprima social di GitHub, 1280×640).
// Usa logo e icona già generati in assets/ e disegna dal vivo i temi dell'indicatore.
//
// Uso: swiftc Mustache.swift HUD.swift tools/make_banner/main.swift -o make_banner
//      ./make_banner <cartella assets> [it|en]
// Produce: banner.png (2560×1280, per il README), social-preview.png (1280×640, per GitHub)
// e site-card.png (per il sito). Con "en" produce banner-en.png e social-preview-en.png.

import AppKit

let _ = NSApplication.shared
let assets = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "../assets")
let english = CommandLine.arguments.count > 2 && CommandLine.arguments[2] == "en"
let suffix = english ? "-en" : ""
let tagline = english ? ["Your monitor's volume,", "back on your Mac's keys."]
                      : ["Il volume del tuo monitor,", "di nuovo sui tasti del Mac."]
guard let logo = NSImage(contentsOf: assets.appendingPathComponent("logo-dark.png")),
      let icon = NSImage(contentsOf: assets.appendingPathComponent("icon.png")) else {
    print("Mancano logo-dark.png o icon.png in \(assets.path)"); exit(1)
}

/// Disegna un tema dell'indicatore come immagine, alla scala richiesta.
func hud(_ style: IndicatorStyle, volume: Int, size: NSSize) -> NSImage {
    let v = HUDView(frame: NSRect(origin: .zero, size: size))
    v.style = style
    v.volume = volume
    v.max = 100
    let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds)!
    v.cacheDisplay(in: v.bounds, to: rep)
    let img = NSImage(size: size)
    img.addRepresentation(rep)
    return img
}

func text(_ s: String, _ font: NSFont, _ color: NSColor, kern: CGFloat = 0, at p: NSPoint) {
    NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .kern: kern]).draw(at: p)
}

let W: CGFloat = 1280, H: CGFloat = 640, scale: CGFloat = 2
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H) // disegno in punti, salvato a 2x
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current?.imageInterpolation = .high

// Fondo: pannello nero spazzolato con un leggero alone caldo a destra
NSGradient(starting: NSColor(calibratedRed: 0.10, green: 0.10, blue: 0.12, alpha: 1),
           ending: NSColor(calibratedRed: 0.03, green: 0.03, blue: 0.04, alpha: 1))!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -90)
NSGradient(colors: [Palette.gold.withAlphaComponent(0.16), Palette.gold.withAlphaComponent(0)])!
    .draw(fromCenter: NSPoint(x: 980, y: 330), radius: 0, toCenter: NSPoint(x: 980, y: 330), radius: 420, options: [])
// filetti oro in alto e in basso, come le cornici dei frontali hi-fi
Palette.gold.withAlphaComponent(0.55).setFill()
NSRect(x: 60, y: H - 42, width: W - 120, height: 1).fill()
NSRect(x: 60, y: 41, width: W - 120, height: 1).fill()

// Colonna sinistra: logo, frase, punti di forza
let logoW: CGFloat = 560, logoH = logoW * logo.size.height / logo.size.width
logo.draw(in: NSRect(x: 64, y: 300, width: logoW, height: logoH))

let tagFont = NSFont(name: "AvenirNext-Regular", size: 27) ?? .systemFont(ofSize: 27)
text(tagline[0], tagFont, Palette.silver, at: NSPoint(x: 92, y: 246))
text(tagline[1], tagFont, Palette.silver, at: NSPoint(x: 92, y: 212))

let chipFont = NSFont(name: "AvenirNext-DemiBold", size: 13) ?? .systemFont(ofSize: 13, weight: .semibold)
var x: CGFloat = 92
for chip in ["DDC/CI", "APPLE SILICON", "HDMI MAC MINI M1", "OPEN SOURCE · MIT"] {
    let a = NSAttributedString(string: chip, attributes: [.font: chipFont, .foregroundColor: Palette.goldLight, .kern: 1.6])
    let r = NSRect(x: x, y: 140, width: a.size().width + 26, height: 32)
    let pill = NSBezierPath(roundedRect: r, xRadius: 16, yRadius: 16)
    Palette.gold.withAlphaComponent(0.12).setFill(); pill.fill()
    Palette.gold.withAlphaComponent(0.6).setStroke(); pill.lineWidth = 1; pill.stroke()
    a.draw(at: NSPoint(x: r.minX + 13, y: r.midY - a.size().height / 2))
    x = r.maxX + 10
}

// Colonna destra: i temi dell'indicatore, sovrapposti come in una vetrina
func drop(_ img: NSImage, in r: NSRect) {
    NSGraphicsContext.saveGraphicsState()
    let sh = NSShadow()
    sh.shadowColor = NSColor.black.withAlphaComponent(0.6)
    sh.shadowBlurRadius = 30
    sh.shadowOffset = NSSize(width: 0, height: -12)
    sh.set()
    img.draw(in: r)
    NSGraphicsContext.restoreGraphicsState()
}
let vu = hud(.vu, volume: 63, size: NSSize(width: 260, height: 168))
let hiEnd = hud(.hiEnd, volume: 42, size: NSSize(width: 300, height: 104))
drop(vu, in: NSRect(x: 740, y: 250, width: 260 * 1.45, height: 168 * 1.45))
drop(hiEnd, in: NSRect(x: 860, y: 120, width: 300 * 1.25, height: 104 * 1.25))

// Icona dell'app in alto a destra
drop(icon, in: NSRect(x: 1080, y: 440, width: 150, height: 150))

// Firma
let sigFont = NSFont(name: "AvenirNext-Medium", size: 13) ?? .systemFont(ofSize: 13)
text("by PIRATEPIXEL", sigFont, Palette.gold.withAlphaComponent(0.8), kern: 3, at: NSPoint(x: 92, y: 64))

NSGraphicsContext.restoreGraphicsState()

let png = rep.representation(using: .png, properties: [:])!
try! png.write(to: assets.appendingPathComponent("banner\(suffix).png"))
// versione 1280×640 per l'anteprima social di GitHub
let small = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                             samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                             bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: small)
NSGraphicsContext.current?.imageInterpolation = .high
rep.draw(in: NSRect(x: 0, y: 0, width: W, height: H))
NSGraphicsContext.restoreGraphicsState()
try! small.representation(using: .png, properties: [:])!.write(to: assets.appendingPathComponent("social-preview\(suffix).png"))
print("Scritti banner\(suffix).png (2560×1280) e social-preview\(suffix).png (1280×640)")

// MARK: - Versione per il sito piratepixel.it (riquadro della scheda, verticale 5:6)
// Stesso fondo e stessi elementi della copertina: logo grande in alto, temi sotto.
// Non contiene testo in lingua, quindi viene generata solo una volta (versione italiana).
if !english {
    let w: CGFloat = 600, h: CGFloat = 720
    let site = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(w * 2), pixelsHigh: Int(h * 2), bitsPerSample: 8,
                                samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                bytesPerRow: 0, bitsPerPixel: 0)!
    site.size = NSSize(width: w, height: h)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: site)
    NSGraphicsContext.current?.imageInterpolation = .high
    NSGradient(starting: NSColor(calibratedRed: 0.10, green: 0.10, blue: 0.12, alpha: 1),
               ending: NSColor(calibratedRed: 0.03, green: 0.03, blue: 0.04, alpha: 1))!
        .draw(in: NSRect(x: 0, y: 0, width: w, height: h), angle: -90)
    NSGradient(colors: [Palette.gold.withAlphaComponent(0.16), Palette.gold.withAlphaComponent(0)])!
        .draw(fromCenter: NSPoint(x: w * 0.6, y: 230), radius: 0, toCenter: NSPoint(x: w * 0.6, y: 230), radius: 360, options: [])
    Palette.gold.withAlphaComponent(0.55).setFill()
    NSRect(x: 36, y: h - 30, width: w - 72, height: 1).fill()
    NSRect(x: 36, y: 29, width: w - 72, height: 1).fill()

    let lw: CGFloat = 500, lh = lw * logo.size.height / logo.size.width
    logo.draw(in: NSRect(x: (w - lw) / 2, y: h - 70 - lh, width: lw, height: lh))

    drop(vu, in: NSRect(x: 44, y: 190, width: 260 * 1.3, height: 168 * 1.3))
    drop(hiEnd, in: NSRect(x: 196, y: 78, width: 300 * 1.25, height: 104 * 1.25))
    NSGraphicsContext.restoreGraphicsState()
    try! site.representation(using: .png, properties: [:])!.write(to: assets.appendingPathComponent("site-card.png"))
    print("Scritto site-card.png (1200×1440)")
}
