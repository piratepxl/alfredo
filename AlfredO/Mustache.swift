// Il baffo di AlfredO e il marchio "AO + baffo": forme vettoriali condivise da app, icona e logo.

import AppKit
import CoreText

enum Mustache {
    /// Proporzioni del baffo (larghezza : altezza).
    static let aspect: CGFloat = 100.0 / 40.0

    /// Tracciato del baffo inscritto in `rect`, con coordinate y verso l'alto.
    /// Disegnato su una griglia 100×40: si costruisce la metà destra e la si specchia.
    static func path(in rect: NSRect) -> NSBezierPath {
        // Metà destra, dal centro verso la punta e ritorno (griglia 100×40).
        let right: [(CGPoint, CGPoint, CGPoint)] = [
            // bordo superiore: dal solco centrale verso l'esterno
            (CGPoint(x: 57, y: 33), CGPoint(x: 66, y: 34), CGPoint(x: 74, y: 30)),
            // scende verso la base del ricciolo
            (CGPoint(x: 82, y: 26), CGPoint(x: 87, y: 23), CGPoint(x: 91, y: 26)),
            // risale nella punta arricciata
            (CGPoint(x: 94, y: 28), CGPoint(x: 95, y: 32), CGPoint(x: 93, y: 35)),
            // giro della punta
            (CGPoint(x: 98, y: 33), CGPoint(x: 100, y: 27), CGPoint(x: 97, y: 21)),
            // bordo inferiore: torna verso il centro
            (CGPoint(x: 92, y: 11), CGPoint(x: 78, y: 7), CGPoint(x: 66, y: 12)),
            (CGPoint(x: 59, y: 15), CGPoint(x: 54, y: 19), CGPoint(x: 50, y: 22)),
        ]
        let start = CGPoint(x: 50, y: 28) // solco centrale (sotto il naso)

        let sx = rect.width / 100, sy = rect.height / 40
        func map(_ p: CGPoint, mirror: Bool) -> NSPoint {
            NSPoint(x: rect.minX + (mirror ? 100 - p.x : p.x) * sx, y: rect.minY + p.y * sy)
        }

        let path = NSBezierPath()
        path.move(to: map(start, mirror: false))
        for (c1, c2, end) in right {
            path.curve(to: map(end, mirror: false), controlPoint1: map(c1, mirror: false), controlPoint2: map(c2, mirror: false))
        }
        // metà sinistra: stessi segmenti percorsi al contrario e specchiati
        var points = [start] + right.map { $0.2 }
        points.removeLast() // il punto finale (50,22) è il punto di partenza del ritorno
        for (i, seg) in right.enumerated().reversed() {
            path.curve(to: map(points[i], mirror: true), controlPoint1: map(seg.1, mirror: true), controlPoint2: map(seg.0, mirror: true))
        }
        path.close()
        return path
    }
}

// MARK: - Marchio AlfredO: "AO" con il baffo sotto

enum BrandMark {
    /// Tracciato del marchio (A e O affiancate, baffo centrato sotto) adattato a `rect`, proporzioni mantenute.
    /// `fontName`: un peso più marcato si legge meglio a dimensioni piccole (barra dei menu).
    static func path(in rect: CGRect, fontName: String = "AvenirNext-Medium") -> CGPath {
        let size: CGFloat = 100
        let font = CTFontCreateWithName(fontName as CFString, size, nil)
        func glyph(_ ch: String) -> CGPath {
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: ch, attributes: [
                NSAttributedString.Key(kCTFontAttributeName as String): font]))
            let p = CGMutablePath()
            for run in CTLineGetGlyphRuns(line) as! [CTRun] {
                var g = CGGlyph(0)
                CTRunGetGlyphs(run, CFRange(location: 0, length: 1), &g)
                if let gp = CTFontCreatePathForGlyph(font, g, nil) { p.addPath(gp) }
            }
            return p
        }
        let a = glyph("A"), o = glyph("O")
        let ba = a.boundingBoxOfPath, bo = o.boundingBoxOfPath
        let spacing = size * 0.16
        let letters = CGMutablePath()
        letters.addPath(a, transform: CGAffineTransform(translationX: -ba.minX, y: -ba.minY))
        letters.addPath(o, transform: CGAffineTransform(translationX: ba.width + spacing - bo.minX, y: -bo.minY))
        let lb = letters.boundingBoxOfPath

        // baffo largo quanto l'85% delle lettere, sotto di esse
        let mW = lb.width * 0.85, mH = mW / Mustache.aspect
        let gap = size * 0.12
        let mRect = CGRect(x: lb.midX - mW / 2, y: -gap - mH, width: mW, height: mH)
        let mark = CGMutablePath()
        mark.addPath(letters)
        mark.addPath(Mustache.path(in: mRect).cgPath)

        // adatta al rettangolo richiesto
        let mb = mark.boundingBoxOfPath
        let scale = min(rect.width / mb.width, rect.height / mb.height)
        var t = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: -mb.midX, y: -mb.midY)
        return mark.copy(using: &t)!
    }

    /// Proporzioni del marchio (larghezza / altezza).
    static var aspect: CGFloat {
        let b = path(in: CGRect(x: 0, y: 0, width: 1000, height: 1000)).boundingBoxOfPath
        return b.width / b.height
    }

    /// Icona per la barra dei menu (template: macOS la colora in chiaro/scuro).
    static func menuBarImage(height: CGFloat = 18) -> NSImage {
        let h = height - 2
        let size = NSSize(width: (h * aspect).rounded(.up) + 2, height: height)
        let img = NSImage(size: size, flipped: false) { bounds in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.addPath(path(in: bounds.insetBy(dx: 1, dy: 1), fontName: "AvenirNext-DemiBold"))
            ctx.setFillColor(NSColor.black.cgColor)
            ctx.fillPath()
            return true
        }
        img.isTemplate = true
        return img
    }
}
