// Indicatore del volume a schermo: temi di AlfredO, OSD originale di macOS, oppure nessuno.

import AppKit

// MARK: - Stili disponibili

enum IndicatorStyle: String, CaseIterable {
    case hiEnd, vu, classic, macOS, none

    var title: String {
        switch self {
        case .hiEnd: return "AlfredO · Hi-End"
        case .vu: return "AlfredO · VU meter"
        case .classic: return L("AlfredO · Classico", "AlfredO · Classic")
        case .macOS: return L("OSD originale di macOS", "Original macOS OSD")
        case .none: return L("Nessuno (lascia l'OSD del monitor)", "None (leave the monitor's OSD)")
        }
    }
    /// I temi disegnati da AlfredO (gli altri due non usano il nostro pannello).
    var isTheme: Bool { self == .hiEnd || self == .vu || self == .classic }
}

// MARK: - Palette condivisa con logo e icona

enum Palette {
    static let gold = NSColor(calibratedRed: 0.80, green: 0.64, blue: 0.38, alpha: 1)
    static let goldLight = NSColor(calibratedRed: 0.98, green: 0.86, blue: 0.62, alpha: 1)
    static let silver = NSColor(calibratedWhite: 0.90, alpha: 1)
    static let panelTop = NSColor(calibratedRed: 0.11, green: 0.11, blue: 0.13, alpha: 0.97)
    static let panelBottom = NSColor(calibratedRed: 0.03, green: 0.03, blue: 0.04, alpha: 0.97)
    static let vuFace = NSColor(calibratedRed: 0.96, green: 0.89, blue: 0.70, alpha: 1)
    static let vuInk = NSColor(calibratedRed: 0.16, green: 0.12, blue: 0.08, alpha: 1)
    static let vuRed = NSColor(calibratedRed: 0.78, green: 0.16, blue: 0.12, alpha: 1)
}

// MARK: - Pannello a schermo

final class VolumeHUD {
    private let panel: NSPanel
    private let view = HUDView(frame: .zero)
    private let blur = NSVisualEffectView()
    private let hint = NSTextField(labelWithString: L("Trascina l'indicatore · doppio clic per finire", "Drag the indicator · double-click when done"))
    private var hideWork: DispatchWorkItem?
    private let hintHeight: CGFloat = 26

    /// true mentre l'utente sta spostando l'indicatore.
    private(set) var isPositioning = false
    /// Chiamato quando lo spostamento finisce (doppio clic sull'indicatore).
    var onPositioningEnded: (() -> Void)?

    init() {
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 110),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        let container = NSView()
        blur.material = .hudWindow
        blur.state = .active
        blur.wantsLayer = true
        blur.layer?.cornerRadius = 14
        blur.layer?.masksToBounds = true
        container.addSubview(blur)
        container.addSubview(view)
        hint.font = .systemFont(ofSize: 11, weight: .medium)
        hint.textColor = Palette.goldLight
        hint.alignment = .center
        hint.wantsLayer = true
        hint.layer?.backgroundColor = NSColor(white: 0, alpha: 0.75).cgColor
        hint.layer?.cornerRadius = 8
        hint.isHidden = true
        container.addSubview(hint)
        panel.contentView = container
        view.onDoubleClick = { [weak self] in self?.endPositioning() }
    }

    // MARK: Posizione salvata
    // Il centro dell'indicatore è salvato in proporzione allo schermo (0…1), così resta
    // nello stesso punto anche cambiando risoluzione o schermo.

    private var savedAnchor: CGPoint? {
        get {
            let d = UserDefaults.standard
            guard d.object(forKey: "hudPosX") != nil else { return nil }
            return CGPoint(x: d.double(forKey: "hudPosX"), y: d.double(forKey: "hudPosY"))
        }
        set {
            let d = UserDefaults.standard
            if let p = newValue { d.set(Double(p.x), forKey: "hudPosX"); d.set(Double(p.y), forKey: "hudPosY") }
            else { d.removeObject(forKey: "hudPosX"); d.removeObject(forKey: "hudPosY") }
        }
    }

    var hasCustomPosition: Bool { savedAnchor != nil }

    func resetPosition() { savedAnchor = nil }

    private func frame(for size: NSSize, on screen: NSScreen?) -> NSRect {
        guard let f = screen?.visibleFrame else { return NSRect(origin: .zero, size: size) }
        var r: NSRect
        if let a = savedAnchor {
            r = NSRect(x: f.minX + a.x * f.width - size.width / 2, y: f.minY + a.y * f.height - size.height / 2,
                       width: size.width, height: size.height)
        } else {
            r = NSRect(x: f.midX - size.width / 2, y: f.minY + 80, width: size.width, height: size.height)
        }
        // sempre tutto dentro lo schermo
        r.origin.x = min(max(r.minX, f.minX), f.maxX - r.width)
        r.origin.y = min(max(r.minY, f.minY), f.maxY - r.height)
        return r
    }

    // MARK: Mostra

    private func size(for style: IndicatorStyle) -> NSSize {
        switch style {
        case .hiEnd: return NSSize(width: 300, height: 104)
        case .vu: return NSSize(width: 260, height: 168)
        default: return NSSize(width: 230, height: 64)
        }
    }

    private func configure(volume: Int, max: Int, muted: Bool, style: IndicatorStyle, extra: CGFloat) -> NSSize {
        let s = size(for: style)
        view.style = style
        view.volume = volume
        view.max = max
        view.muted = muted
        view.editing = isPositioning
        view.frame = NSRect(x: 0, y: extra, width: s.width, height: s.height)
        blur.frame = view.frame
        blur.isHidden = style != .classic
        hint.frame = NSRect(x: 0, y: 0, width: s.width, height: hintHeight - 6)
        hint.isHidden = extra == 0
        view.needsDisplay = true
        return NSSize(width: s.width, height: s.height + extra)
    }

    func show(volume: Int, max: Int, muted: Bool, style: IndicatorStyle) {
        if isPositioning {
            // durante lo spostamento aggiorna solo i valori, senza muovere né nascondere
            view.volume = volume; view.max = max; view.muted = muted; view.needsDisplay = true
            return
        }
        switch style {
        case .none: return
        case .macOS: NativeOSD.show(volume: volume, max: max, muted: muted, on: screenUnderMouse()); return
        default: break
        }
        let s = configure(volume: volume, max: max, muted: muted, style: style, extra: 0)
        panel.setFrame(frame(for: s, on: screenUnderMouse()), display: true)
        panel.alphaValue = 1
        panel.orderFrontRegardless()

        hideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            NSAnimationContext.runAnimationGroup({ $0.duration = 0.35; self?.panel.animator().alphaValue = 0 },
                                                 completionHandler: { self?.panel.orderOut(nil) })
        }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: work)
    }

    // MARK: Spostamento

    /// Mostra l'indicatore fisso e trascinabile. I temi di sistema usano il tema Hi-End come sagoma.
    func beginPositioning(volume: Int, max: Int, muted: Bool, style: IndicatorStyle) {
        hideWork?.cancel()
        isPositioning = true
        let theme = style.isTheme ? style : .hiEnd
        let s = configure(volume: volume, max: max, muted: muted, style: theme, extra: hintHeight)
        var r = frame(for: size(for: theme), on: screenUnderMouse())
        r.origin.y -= hintHeight
        r.size = s
        panel.setFrame(r, display: true)
        panel.ignoresMouseEvents = false
        panel.isMovableByWindowBackground = true
        panel.alphaValue = 1
        panel.orderFrontRegardless()
    }

    /// Salva la posizione attuale e torna al funzionamento normale.
    func endPositioning() {
        guard isPositioning else { return }
        let indicator = NSRect(x: panel.frame.minX, y: panel.frame.minY + hintHeight,
                               width: view.frame.width, height: view.frame.height)
        let screen = NSScreen.screens.first { $0.frame.contains(NSPoint(x: indicator.midX, y: indicator.midY)) } ?? NSScreen.main
        if let f = screen?.visibleFrame {
            savedAnchor = CGPoint(x: (indicator.midX - f.minX) / f.width, y: (indicator.midY - f.minY) / f.height)
        }
        isPositioning = false
        view.editing = false
        hint.isHidden = true
        panel.ignoresMouseEvents = true
        panel.isMovableByWindowBackground = false
        NSAnimationContext.runAnimationGroup({ $0.duration = 0.3; panel.animator().alphaValue = 0 },
                                             completionHandler: { [weak self] in self?.panel.orderOut(nil) })
        onPositioningEnded?()
    }

    private func screenUnderMouse() -> NSScreen? {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
    }
}

// MARK: - Disegno dei temi

final class HUDView: NSView {
    var style: IndicatorStyle = .hiEnd
    var volume = 0, max = 100
    var muted = false
    /// In modalità spostamento: bordo tratteggiato e trascinamento.
    var editing = false
    var onDoubleClick: (() -> Void)?

    override func mouseDown(with event: NSEvent) {
        guard editing else { return super.mouseDown(with: event) }
        if event.clickCount >= 2 { onDoubleClick?() } else { window?.performDrag(with: event) }
    }

    private var fraction: CGFloat { muted || max == 0 ? 0 : CGFloat(volume) / CGFloat(max) }

    override func draw(_ dirtyRect: NSRect) {
        switch style {
        case .hiEnd: drawHiEnd()
        case .vu: drawVU()
        default: drawClassic()
        }
        if editing {
            let border = NSBezierPath(roundedRect: bounds.insetBy(dx: 1.5, dy: 1.5), xRadius: 13, yRadius: 13)
            border.lineWidth = 2
            border.setLineDash([6, 4], count: 2, phase: 0)
            Palette.goldLight.setStroke()
            border.stroke()
        }
    }

    // Tema Hi-End: pannello nero, numero grande sottile, barra oro con tacche
    private func drawHiEnd() {
        let b = bounds
        let panel = NSBezierPath(roundedRect: b.insetBy(dx: 0.5, dy: 0.5), xRadius: 14, yRadius: 14)
        NSGradient(starting: Palette.panelTop, ending: Palette.panelBottom)!.draw(in: panel, angle: -90)
        NSColor(white: 1, alpha: 0.12).setStroke()
        panel.lineWidth = 1
        panel.stroke()

        // marchio AO + baffo, poi l'etichetta
        if let ctx = NSGraphicsContext.current?.cgContext {
            ctx.addPath(BrandMark.path(in: CGRect(x: 20, y: 62, width: 30, height: 26)))
            ctx.setFillColor(Palette.gold.cgColor)
            ctx.fillPath()
        }
        text("VOLUME", font: .init(name: "AvenirNext-Medium", size: 10) ?? .systemFont(ofSize: 10),
             color: Palette.gold, kern: 3, at: NSPoint(x: 60, y: 69))

        // valore
        let value = muted ? "MUTE" : "\(volume)"
        let bigSize: CGFloat = muted ? 30 : 46
        let big = NSFont(name: "AvenirNext-UltraLight", size: bigSize) ?? .systemFont(ofSize: bigSize, weight: .ultraLight)
        let str = NSAttributedString(string: value, attributes: [.font: big, .foregroundColor: Palette.silver,
                                                                 .kern: muted ? 4 : 1])
        str.draw(at: NSPoint(x: b.maxX - 20 - str.size().width, y: muted ? 50 : 42))

        // barra con tacche ogni 10%
        let track = NSRect(x: 20, y: 22, width: b.width - 40, height: 2)
        NSColor(white: 1, alpha: 0.15).setFill()
        NSBezierPath(rect: track).fill()
        for i in 0...10 {
            let x = track.minX + track.width * CGFloat(i) / 10
            NSColor(white: 1, alpha: i % 5 == 0 ? 0.35 : 0.18).setFill()
            NSRect(x: x - 0.5, y: track.minY - (i % 5 == 0 ? 6 : 4), width: 1, height: i % 5 == 0 ? 6 : 4).fill()
        }
        let fill = NSRect(x: track.minX, y: track.minY, width: track.width * fraction, height: track.height)
        NSGradient(starting: Palette.gold, ending: Palette.goldLight)!.draw(in: NSBezierPath(rect: fill), angle: 0)
        // cursore
        let knob = NSRect(x: fill.maxX - 1, y: track.minY - 3, width: 2, height: 8)
        Palette.goldLight.setFill()
        NSBezierPath(rect: knob).fill()
    }

    // Tema VU meter: quadrante color crema con lancetta, come gli strumenti analogici
    private func drawVU() {
        let b = bounds
        let frame = NSBezierPath(roundedRect: b.insetBy(dx: 0.5, dy: 0.5), xRadius: 12, yRadius: 12)
        NSGradient(starting: Palette.panelTop, ending: Palette.panelBottom)!.draw(in: frame, angle: -90)
        let faceRect = b.insetBy(dx: 10, dy: 10)
        let face = NSBezierPath(roundedRect: faceRect, xRadius: 6, yRadius: 6)
        NSGradient(starting: Palette.vuFace, ending: Palette.vuFace.blended(withFraction: 0.18, of: .brown)!)!
            .draw(in: face, angle: -90)

        let center = NSPoint(x: b.midX, y: faceRect.minY + 18)
        let radius = faceRect.height - 40
        let start: CGFloat = 140, end: CGFloat = 40 // gradi, da sinistra a destra
        func angle(_ f: CGFloat) -> CGFloat { (start + (end - start) * f) * .pi / 180 }
        func point(_ f: CGFloat, _ r: CGFloat) -> NSPoint {
            NSPoint(x: center.x + cos(angle(f)) * r, y: center.y + sin(angle(f)) * r)
        }

        // arco della scala: nero fino all'80%, rosso dopo
        for (from, to, color, w) in [(0.0, 0.8, Palette.vuInk, 1.5), (0.8, 1.0, Palette.vuRed, 4.0)] as [(CGFloat, CGFloat, NSColor, CGFloat)] {
            let arc = NSBezierPath()
            arc.appendArc(withCenter: center, radius: radius, startAngle: start + (end - start) * from,
                          endAngle: start + (end - start) * to, clockwise: true)
            arc.lineWidth = w
            color.setStroke()
            arc.stroke()
        }
        // tacche e numeri
        let tickFont = NSFont(name: "AvenirNext-Medium", size: 8) ?? .systemFont(ofSize: 8)
        for i in 0...20 {
            let f = CGFloat(i) / 20
            let major = i % 5 == 0
            let p1 = point(f, radius), p2 = point(f, radius + (major ? 9 : 5))
            let t = NSBezierPath(); t.move(to: p1); t.line(to: p2)
            t.lineWidth = major ? 1.4 : 0.8
            (f > 0.8 ? Palette.vuRed : Palette.vuInk).setStroke()
            t.stroke()
            if major {
                let s = NSAttributedString(string: "\(i * 5)", attributes: [.font: tickFont, .foregroundColor: Palette.vuInk])
                let p = point(f, radius + 17)
                s.draw(at: NSPoint(x: p.x - s.size().width / 2, y: p.y - s.size().height / 2))
            }
        }
        // scritte negli angoli in basso, lontano dalla lancetta
        let vu = NSAttributedString(string: "VU", attributes: [
            .font: NSFont(name: "Didot", size: 16) ?? .systemFont(ofSize: 16), .foregroundColor: Palette.vuInk])
        vu.draw(at: NSPoint(x: faceRect.minX + 14, y: faceRect.minY + 8))
        let val = NSAttributedString(string: muted ? "MUTE" : "\(volume)", attributes: [
            .font: NSFont(name: "AvenirNext-Medium", size: 13) ?? .systemFont(ofSize: 13),
            .foregroundColor: muted ? Palette.vuRed : Palette.vuInk, .kern: 1.5])
        val.draw(at: NSPoint(x: faceRect.maxX - 14 - val.size().width, y: faceRect.minY + 10))

        // lancetta
        let needle = NSBezierPath()
        needle.move(to: center)
        needle.line(to: point(fraction, radius + 4))
        needle.lineWidth = 1.6
        needle.lineCapStyle = .round
        Palette.vuInk.setStroke()
        needle.stroke()
        // perno
        Palette.vuInk.setFill()
        NSBezierPath(ovalIn: NSRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)).fill()
        Palette.gold.setFill()
        NSBezierPath(ovalIn: NSRect(x: center.x - 2, y: center.y - 2, width: 4, height: 4)).fill()
    }

    // Tema Classico: simile all'indicatore di macOS, con il valore numerico
    private func drawClassic() {
        let b = bounds
        let name = muted || volume == 0 ? "speaker.slash.fill"
            : fraction < 0.34 ? "speaker.wave.1.fill" : fraction < 0.67 ? "speaker.wave.2.fill" : "speaker.wave.3.fill"
        if let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 18, weight: .medium)) {
            let tinted = img.copy() as! NSImage
            tinted.lockFocus()
            NSColor.labelColor.set()
            NSRect(origin: .zero, size: tinted.size).fill(using: .sourceAtop)
            tinted.unlockFocus()
            tinted.draw(at: NSPoint(x: 16, y: (b.height - tinted.size.height) / 2), from: .zero, operation: .sourceOver, fraction: 1)
        }
        let track = NSRect(x: 52, y: b.midY - 3, width: b.width - 52 - 52, height: 6)
        NSColor.labelColor.withAlphaComponent(0.2).setFill()
        NSBezierPath(roundedRect: track, xRadius: 3, yRadius: 3).fill()
        NSColor.labelColor.setFill()
        NSBezierPath(roundedRect: NSRect(x: track.minX, y: track.minY, width: track.width * fraction, height: 6),
                     xRadius: 3, yRadius: 3).fill()
        let s = NSAttributedString(string: muted ? "—" : "\(volume)", attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium), .foregroundColor: NSColor.labelColor])
        s.draw(at: NSPoint(x: b.maxX - 16 - s.size().width, y: b.midY - s.size().height / 2))
    }

    private func text(_ s: String, font: NSFont, color: NSColor, kern: CGFloat, at p: NSPoint) {
        NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .kern: kern]).draw(at: p)
    }

    private func text(_ s: String, font: NSFont, color: NSColor, kern: CGFloat, centeredAt p: NSPoint) {
        let a = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color, .kern: kern])
        a.draw(at: NSPoint(x: p.x - a.size().width / 2, y: p.y - a.size().height / 2))
    }
}

// MARK: - OSD originale di macOS (framework privato OSD.framework)

enum NativeOSD {
    private static let manager: NSObject? = {
        guard dlopen("/System/Library/PrivateFrameworks/OSD.framework/OSD", RTLD_NOW) != nil,
              let cls = NSClassFromString("OSDManager") as? NSObject.Type,
              let m = cls.perform(NSSelectorFromString("sharedManager"))?.takeUnretainedValue() as? NSObject
        else { return nil }
        return m
    }()

    static var isAvailable: Bool { manager != nil }

    static func show(volume: Int, max: Int, muted: Bool, on screen: NSScreen?) {
        let sel = NSSelectorFromString("showImage:onDisplayID:priority:msecUntilFade:filledChiclets:totalChiclets:locked:")
        guard let m = manager, m.responds(to: sel) else { return }
        typealias Fn = @convention(c) (AnyObject, Selector, Int64, UInt32, UInt32, UInt32, UInt32, UInt32, Bool) -> Void
        let fn = unsafeBitCast(m.method(for: sel), to: Fn.self)
        let display = (screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
            ?? CGMainDisplayID()
        // 3 = altoparlante, 4 = altoparlante muto
        fn(m, sel, muted ? 4 : 3, display, 0x1f4, 1500, UInt32(muted ? 0 : volume), UInt32(max), false)
    }
}
