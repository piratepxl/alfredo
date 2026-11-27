// AlfredO — Audio Output. Controlla il volume di un monitor esterno via DDC/CI
// con i tasti volume della tastiera Mac (Apple Silicon).

import AppKit
import CoreAudio
import IOKit
import ServiceManagement

// MARK: - API private IOAVService (Apple Silicon)

typealias IOAVServiceRef = CFTypeRef

@_silgen_name("IOAVServiceCreateWithService")
func IOAVServiceCreateWithService(_ allocator: CFAllocator?, _ service: io_service_t) -> Unmanaged<IOAVServiceRef>?

@_silgen_name("IOAVServiceReadI2C")
func IOAVServiceReadI2C(_ service: IOAVServiceRef, _ chipAddress: UInt32, _ offset: UInt32,
                        _ outputBuffer: UnsafeMutableRawPointer, _ outputBufferSize: UInt32) -> IOReturn

@_silgen_name("IOAVServiceWriteI2C")
func IOAVServiceWriteI2C(_ service: IOAVServiceRef, _ chipAddress: UInt32, _ dataAddress: UInt32,
                         _ inputBuffer: UnsafeMutableRawPointer, _ inputBufferSize: UInt32) -> IOReturn

// MARK: - DDC

final class DDC {
    static let volumeVCP: UInt8 = 0x62
    private let service: IOAVServiceRef
    /// 0x37 è l'indirizzo DDC standard; 0xB7 (bit 7 alto) serve per la porta HDMI
    /// del Mac mini M1/M2, che passa dal convertitore MCDP29xx.
    private let chip: UInt32
    private static let hostAddr: UInt32 = 0x51

    init(service: IOAVServiceRef, chip: UInt32) { self.service = service; self.chip = chip }

    /// Cerca tra le uscite esterne quella che risponde al DDC.
    /// Molti LG accettano solo scritture: in quel caso current = nil e max = 100.
    static func findExternal() -> (DDC, max: Int, current: Int?)? {
        var iterator = io_iterator_t()
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("DCPAVServiceProxy"), &iterator) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iterator) }
        var writeOnly: DDC?
        while case let entry = IOIteratorNext(iterator), entry != 0 {
            defer { IOObjectRelease(entry) }
            let loc = IORegistryEntryCreateCFProperty(entry, "Location" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? String
            guard loc == "External",
                  let svc = IOAVServiceCreateWithService(kCFAllocatorDefault, entry)?.takeRetainedValue() else { continue }
            // prima l'indirizzo che ha funzionato l'ultima volta, poi gli altri
            let remembered = UInt32(UserDefaults.standard.integer(forKey: "ddcChip"))
            let chips: [UInt32] = remembered != 0 ? [remembered] + [0x37, 0xB7].filter { $0 != remembered } : [0x37, 0xB7]
            for chip in chips {
                let ddc = DDC(service: svc, chip: chip)
                if let v = ddc.read(volumeVCP), v.max > 0 {
                    UserDefaults.standard.set(Int(chip), forKey: "ddcChip")
                    return (ddc, v.max, v.current)
                }
            }
            // nessuna risposta in lettura: si usa l'indirizzo memorizzato (o lo standard)
            if writeOnly == nil { writeOnly = DDC(service: svc, chip: chips[0]) }
        }
        return writeOnly.map { ($0, 100, nil) }
    }

    private func checksum(_ bytes: [UInt8]) -> UInt8 {
        bytes.reduce(UInt8(0x37 << 1) ^ UInt8(Self.hostAddr)) { $0 ^ $1 }
    }

    @discardableResult
    func write(_ vcp: UInt8, _ value: Int) -> Bool {
        var data: [UInt8] = [0x84, 0x03, vcp, UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)]
        data.append(checksum(data))
        var ok = false
        for _ in 0..<2 { // alcuni monitor richiedono un doppio invio
            usleep(10_000)
            ok = IOAVServiceWriteI2C(service, chip, Self.hostAddr, &data, UInt32(data.count)) == kIOReturnSuccess || ok
        }
        return ok
    }

    func read(_ vcp: UInt8) -> (current: Int, max: Int)? {
        for _ in 0..<4 {
            var req: [UInt8] = [0x82, 0x01, vcp]
            req.append(checksum(req))
            usleep(10_000)
            guard IOAVServiceWriteI2C(service, chip, Self.hostAddr, &req, UInt32(req.count)) == kIOReturnSuccess else { continue }
            usleep(50_000)
            var reply = [UInt8](repeating: 0, count: 12)
            guard IOAVServiceReadI2C(service, chip, Self.hostAddr, &reply, UInt32(reply.count)) == kIOReturnSuccess else { continue }
            // reply: 6E 88 02 rc vcp type maxH maxL curH curL chk
            guard reply[2] == 0x02, reply[3] == 0x00, reply[4] == vcp else { continue }
            let maxV = Int(reply[6]) << 8 | Int(reply[7])
            let cur = Int(reply[8]) << 8 | Int(reply[9])
            return (cur, maxV)
        }
        return nil
    }
}

// MARK: - CoreAudio: l'uscita predefinita è un monitor (HDMI/DisplayPort)?

func defaultOutputIsDisplay() -> Bool {
    var dev = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    var addr = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultOutputDevice,
                                          mScope: kAudioObjectPropertyScopeGlobal,
                                          mElement: kAudioObjectPropertyElementMain)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &dev) == noErr else { return false }
    var transport = UInt32(0)
    size = UInt32(MemoryLayout<UInt32>.size)
    addr.mSelector = kAudioDevicePropertyTransportType
    guard AudioObjectGetPropertyData(dev, &addr, 0, nil, &size, &transport) == noErr else { return false }
    return transport == kAudioDeviceTransportTypeHDMI || transport == kAudioDeviceTransportTypeDisplayPort
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var ddc: DDC?
    var ddcReadable = false
    var maxVolume = 100
    var volume = 0
    var muted = false
    var eventTap: CFMachPort?
    let ddcQueue = DispatchQueue(label: "ddc")
    var pendingWrite: DispatchWorkItem?
    let hud = VolumeHUD()
    let hotKeys = HotKeys()

    /// Ultimo valore inviato al monitor (per il fade) e quando è stato chiesto.
    var lastWritten: Int?
    var lastWriteTime = Date.distantPast
    /// Per l'accelerazione: istante dell'ultimo tasto e numero di ripetizioni ravvicinate.
    var lastKeyTime = Date.distantPast
    var repeatCount = 0
    var hotKeyRepeat: Timer?
    var scrollAccumulator: CGFloat = 0
    var scrollMonitor: Any?
    var syncTimer: Timer?

    // MARK: Preferenze
    /// Passo dei tasti volume in unità DDC; 0 = standard macOS (1/16 della scala).
    static let stepChoices: [(Int, String)] = [
        (1, L("1 · finissimo (audiofilo)", "1 · finest (audiophile)")), (2, L("2 · fine", "2 · fine")), (3, "3"), (5, "5"),
        (0, L("Standard macOS (1/16)", "macOS standard (1/16)"))]
    var volumeStep: Int {
        get { UserDefaults.standard.object(forKey: "volumeStep") as? Int ?? 1 }
        set { UserDefaults.standard.set(newValue, forKey: "volumeStep") }
    }
    var indicatorStyle: IndicatorStyle {
        get { IndicatorStyle(rawValue: UserDefaults.standard.string(forKey: "indicatorStyle") ?? "") ?? .hiEnd }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "indicatorStyle") }
    }
    var showValueInMenuBar: Bool {
        get { UserDefaults.standard.bool(forKey: "showValueInMenuBar") }
        set { UserDefaults.standard.set(newValue, forKey: "showValueInMenuBar") }
    }
    var onlyWhenDisplayIsOutput: Bool {
        get { UserDefaults.standard.object(forKey: "onlyDisplay") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "onlyDisplay") }
    }
    /// Volume massimo effettivo, tenendo conto del limite scelto.
    var limit: Int { Prefs.maxLimit > 0 ? min(Prefs.maxLimit, maxVolume) : maxVolume }

    // MARK: Voci di menu
    let slider = NSSlider(value: 0, minValue: 0, maxValue: 100, target: nil, action: nil)
    let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let presetMenu = NSMenu()
    let storeMenu = NSMenu()
    let stepMenu = NSMenu()
    let limitMenu = NSMenu()
    let resumeMenu = NSMenu()
    let behaviourMenu = NSMenu()
    let styleMenu = NSMenu()
    lazy var moveHUDItem = item(L("Sposta l'indicatore…", "Move the indicator…"), #selector(toggleMoveHUD))
    lazy var resetHUDItem = item(L("Posizione predefinita", "Default position"), #selector(resetHUDPosition))
    let valueInBarItem = NSMenuItem(title: L("Mostra il volume nella barra dei menu", "Show the volume in the menu bar"), action: #selector(toggleValueInBar), keyEquivalent: "")
    let onlyDisplayItem = NSMenuItem(title: L("Solo se l'audio esce dal monitor", "Only when sound goes to the monitor"), action: #selector(toggleOnlyDisplay), keyEquivalent: "")
    let loginItem = NSMenuItem(title: L("Avvia al login", "Open at login"), action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ n: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = BrandMark.menuBarImage()
        statusItem.button?.toolTip = "AlfredO — Audio Output"
        buildMenu()
        connect()
        installEventTap()

        hotKeys.handler = { [weak self] action, pressed in self?.hotKey(action, pressed: pressed) }
        hud.onPositioningEnded = { [weak self] in self?.refreshMenu() }
        if Prefs.hotKeys { hotKeys.register() }
        installScrollWheel()
        syncTimer = Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { [weak self] _ in self?.syncFromMonitor() }
        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(self, selector: #selector(didWake), name: NSWorkspace.screensDidWakeNotification, object: nil)
        ws.addObserver(self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    // MARK: Menu

    private func item(_ title: String, _ action: Selector?, key: String = "", tag: Int = 0, object: Any? = nil) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = self
        i.tag = tag
        i.representedObject = object
        return i
    }

    private func submenu(_ title: String, _ menu: NSMenu) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        i.submenu = menu
        return i
    }

    func buildMenu() {
        let menu = NSMenu()
        statusLine.isEnabled = false
        menu.addItem(statusLine)
        menu.addItem(.separator())

        let sliderItem = NSMenuItem()
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 240, height: 30))
        slider.frame = NSRect(x: 18, y: 5, width: 204, height: 20)
        slider.target = self
        slider.action = #selector(sliderMoved(_:))
        slider.isContinuous = true
        container.addSubview(slider)
        sliderItem.view = container
        menu.addItem(sliderItem)

        // Preset
        for i in 0..<3 {
            let p = item("", #selector(applyPresetItem(_:)), key: "\(i + 1)", tag: i)
            p.keyEquivalentModifierMask = [.control, .option]
            presetMenu.addItem(p)
            storeMenu.addItem(item(Prefs.presetNames[i], #selector(storePresetItem(_:)), tag: i))
        }
        presetMenu.addItem(.separator())
        presetMenu.addItem(submenu(L("Memorizza il volume attuale in", "Store the current volume in"), storeMenu))
        menu.addItem(submenu("Preset", presetMenu))
        menu.addItem(.separator())

        // Passo del volume
        for (value, title) in Self.stepChoices { stepMenu.addItem(item(title, #selector(chooseStep(_:)), tag: value)) }
        stepMenu.addItem(.separator())
        let hint = NSMenuItem(title: L("⌥⇧ + tasti volume: sempre passo 1", "⌥⇧ + volume keys: always step 1"), action: nil, keyEquivalent: "")
        hint.isEnabled = false
        stepMenu.addItem(hint)
        menu.addItem(submenu(L("Passo del volume", "Volume step"), stepMenu))

        // Volume massimo
        for v in Prefs.limitChoices {
            limitMenu.addItem(item(v == 0 ? L("Nessun limite", "No limit") : "\(v)", #selector(chooseLimit(_:)), tag: v))
        }
        menu.addItem(submenu(L("Volume massimo", "Maximum volume"), limitMenu))

        // Ripartenza da zero
        for v in Prefs.resumeChoices {
            resumeMenu.addItem(item(v == 0 ? L("Disattivata (riparte da 1)", "Off (start from 1)") : L("Riparti da \(v)", "Start from \(v)"), #selector(chooseResume(_:)), tag: v))
        }
        menu.addItem(submenu(L("Ripartenza da zero", "Start from zero"), resumeMenu))

        // Comportamento
        for t in Prefs.toggles { behaviourMenu.addItem(item(t.title, #selector(toggleBehaviour(_:)), object: t.key)) }
        menu.addItem(submenu(L("Comportamento", "Behaviour"), behaviourMenu))
        menu.addItem(.separator())

        // Indicatore a schermo
        for style in IndicatorStyle.allCases {
            if style == .macOS { styleMenu.addItem(.separator()) }
            let i = item(style.title, #selector(chooseStyle(_:)), object: style.rawValue)
            if style == .macOS && !NativeOSD.isAvailable { i.isEnabled = false }
            styleMenu.addItem(i)
        }
        styleMenu.addItem(.separator())
        styleMenu.addItem(item(L("Anteprima", "Preview"), #selector(previewIndicator)))
        styleMenu.addItem(.separator())
        styleMenu.addItem(moveHUDItem)
        styleMenu.addItem(resetHUDItem)
        menu.addItem(submenu(L("Indicatore a schermo", "On-screen indicator"), styleMenu))
        valueInBarItem.target = self
        menu.addItem(valueInBarItem)
        menu.addItem(.separator())

        onlyDisplayItem.target = self
        menu.addItem(onlyDisplayItem)
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(item(L("Ricollega monitor", "Reconnect monitor"), #selector(reconnect), key: "r"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L("Esci da AlfredO", "Quit AlfredO"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
        refreshMenu()
    }

    func refreshMenu() {
        if ddc == nil {
            statusLine.title = L("Nessun monitor DDC trovato", "No DDC monitor found")
        } else if eventTap == nil {
            statusLine.title = L("Serve il permesso Accessibilità", "Accessibility permission needed")
        } else {
            let lim = Prefs.maxLimit > 0 ? "  (max \(limit))" : ""
            statusLine.title = muted ? L("AlfredO · muto", "AlfredO · muted") : "AlfredO · volume \(volume)\(lim)"
        }
        slider.doubleValue = muted ? 0 : percent()
        slider.isEnabled = ddc != nil
        onlyDisplayItem.state = onlyWhenDisplayIsOutput ? .on : .off
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        let presets = Prefs.presets
        for i in presetMenu.items where i.action == #selector(applyPresetItem(_:)) {
            i.title = "\(Prefs.presetNames[i.tag]) · \(presets[i.tag])"
        }
        for i in stepMenu.items where i.action != nil { i.state = i.tag == volumeStep ? .on : .off }
        for i in limitMenu.items { i.state = i.tag == Prefs.maxLimit ? .on : .off }
        for i in resumeMenu.items { i.state = i.tag == Prefs.resumeFromZero ? .on : .off }
        for i in behaviourMenu.items { i.state = Prefs.isOn(i.representedObject as? String ?? "") ? .on : .off }
        for i in styleMenu.items where i.representedObject != nil {
            i.state = (i.representedObject as? String) == indicatorStyle.rawValue ? .on : .off
        }
        valueInBarItem.state = showValueInMenuBar ? .on : .off
        moveHUDItem.title = hud.isPositioning ? L("Fine spostamento (salva la posizione)", "Done moving (save the position)") : L("Sposta l'indicatore…", "Move the indicator…")
        resetHUDItem.isEnabled = hud.hasCustomPosition && !hud.isPositioning
        updateMenuBarTitle()
    }

    /// Nella barra dei menu: il marchio, e se richiesto il valore del volume accanto.
    func updateMenuBarTitle() {
        guard let button = statusItem?.button else { return }
        if showValueInMenuBar && ddc != nil {
            button.imagePosition = .imageLeading
            button.attributedTitle = NSAttributedString(string: muted ? " —" : " \(volume)", attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)])
        } else {
            button.imagePosition = .imageOnly
            button.title = ""
        }
    }

    @objc func chooseStep(_ i: NSMenuItem) { volumeStep = i.tag; refreshMenu() }
    @objc func chooseResume(_ i: NSMenuItem) { Prefs.resumeFromZero = i.tag; refreshMenu() }

    @objc func chooseLimit(_ i: NSMenuItem) {
        Prefs.maxLimit = i.tag
        if volume > limit { setVolume(limit, showHUD: true, fade: Prefs.softMute) } else { refreshMenu() }
    }

    @objc func toggleBehaviour(_ i: NSMenuItem) {
        guard let key = i.representedObject as? String else { return }
        Prefs.toggle(key)
        if key == "hotKeys" { Prefs.hotKeys ? hotKeys.register() : hotKeys.unregister() }
        refreshMenu()
    }

    @objc func chooseStyle(_ i: NSMenuItem) {
        if let raw = i.representedObject as? String, let style = IndicatorStyle(rawValue: raw) {
            indicatorStyle = style
            refreshMenu()
            previewIndicator()
        }
    }

    @objc func previewIndicator() {
        // piccolo ritardo: lascia chiudere il menu prima di mostrare l'indicatore
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [self] in
            hud.show(volume: volume, max: maxVolume, muted: muted, style: indicatorStyle)
        }
    }

    @objc func toggleMoveHUD() {
        if hud.isPositioning { hud.endPositioning(); return }
        // piccolo ritardo: lascia chiudere il menu prima di mostrare l'indicatore
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [self] in
            hud.beginPositioning(volume: volume, max: maxVolume, muted: muted, style: indicatorStyle)
            refreshMenu()
        }
    }

    @objc func resetHUDPosition() {
        hud.resetPosition()
        refreshMenu()
        previewIndicator()
    }

    @objc func toggleValueInBar() { showValueInMenuBar.toggle(); refreshMenu() }

    @objc func sliderMoved(_ s: NSSlider) {
        muted = false
        setVolume(Int((s.doubleValue / 100 * Double(maxVolume)).rounded()), showHUD: false)
    }

    @objc func toggleOnlyDisplay() { onlyWhenDisplayIsOutput.toggle(); refreshMenu() }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch { NSLog("Login item: \(error)") }
        refreshMenu()
    }

    @objc func reconnect() { connectAttempts = 0; connect() }

    // MARK: Preset

    @objc func applyPresetItem(_ i: NSMenuItem) { applyPreset(i.tag) }

    func applyPreset(_ index: Int) {
        guard ddc != nil else { return }
        muted = false
        setVolume(Prefs.presets[index], showHUD: true, fade: Prefs.softMute)
    }

    @objc func storePresetItem(_ i: NSMenuItem) {
        var p = Prefs.presets
        p[i.tag] = volume
        Prefs.presets = p
        refreshMenu()
    }

    // MARK: DDC

    /// Tentativi di riconnessione automatica dopo un avvio senza risposta dal monitor.
    var connectAttempts = 0
    var retryScheduled = false

    @objc func screensChanged() {
        // un monitor è stato acceso, collegato o riconfigurato: ricollega dopo un attimo
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [self] in connectAttempts = 0; connect() }
    }

    func connect(then: (() -> Void)? = nil) {
        ddcQueue.async {
            let found = DDC.findExternal()
            DispatchQueue.main.async {
                let wasConnected = self.ddc != nil && self.ddcReadable
                // non sostituire una connessione buona con una peggiore (es. lettura fallita per un attimo)
                if wasConnected && (found == nil || found?.current == nil) {
                    NSLog("AlfredO: monitor momentaneamente senza risposta, mantengo la connessione")
                    then?()
                    return
                }
                self.ddc = found?.0
                self.ddcReadable = found?.current != nil
                NSLog("AlfredO: connessione \(found == nil ? "assente" : (self.ddcReadable ? "ok" : "solo scrittura")) (tentativo \(self.connectAttempts + 1))")
                // monitor assente o muto: riprova da solo, prima spesso e poi più di rado
                if !self.ddcReadable && !self.retryScheduled && self.connectAttempts < 40 {
                    self.connectAttempts += 1
                    let delay: Double = self.connectAttempts < 10 ? 3 : 15
                    self.retryScheduled = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.retryScheduled = false
                        if !self.ddcReadable { self.connect() }
                    }
                } else if self.ddcReadable {
                    self.connectAttempts = 0
                }
                if let f = found {
                    self.maxVolume = f.max
                    // se il monitor non permette la lettura, riparte dall'ultimo valore salvato
                    self.volume = f.current ?? (UserDefaults.standard.object(forKey: "lastVolume") as? Int ?? 30)
                    self.lastWritten = f.current
                }
                self.refreshMenu()
                then?()
            }
        }
    }

    func percent() -> Double { maxVolume > 0 ? Double(volume) / Double(maxVolume) * 100 : 0 }

    func setVolume(_ v: Int, showHUD: Bool, fade: Bool = false) {
        volume = max(0, min(limit, v))
        UserDefaults.standard.set(volume, forKey: "lastVolume")
        applyOutput(fade: fade)
        if showHUD { hud.show(volume: volume, max: maxVolume, muted: muted, style: indicatorStyle) }
        refreshMenu()
    }

    /// Invia al monitor il valore attuale (0 se in muto); con `fade` ci arriva per gradi.
    /// Se arrivano tanti comandi, quello in attesa viene annullato e vale solo l'ultimo.
    func applyOutput(fade: Bool) {
        let target = muted ? 0 : volume
        let from = lastWritten
        lastWriteTime = Date()
        pendingWrite?.cancel()
        var work: DispatchWorkItem!
        work = DispatchWorkItem { [weak self] in
            guard let self, let ddc = self.ddc else { return }
            var values = [target]
            if fade, let from, from != target {
                let steps = 8
                values = (1...steps).map { from + (target - from) * $0 / steps }
            }
            for v in values {
                if work.isCancelled { return }
                ddc.write(DDC.volumeVCP, v)
                DispatchQueue.main.async { self.lastWritten = v }
                if values.count > 1 { usleep(15_000) }
            }
        }
        pendingWrite = work
        ddcQueue.async(execute: work)
    }

    /// Se il volume è stato cambiato dai tasti del monitor, AlfredO si aggiorna.
    func syncFromMonitor() {
        guard Prefs.syncWithMonitor, ddcReadable, let ddc, !muted,
              Date().timeIntervalSince(lastWriteTime) > 3 else { return }
        ddcQueue.async {
            guard let r = ddc.read(DDC.volumeVCP) else { return }
            DispatchQueue.main.async {
                guard Date().timeIntervalSince(self.lastWriteTime) > 3, r.current != self.volume else { return }
                self.volume = r.current
                self.lastWritten = r.current
                UserDefaults.standard.set(r.current, forKey: "lastVolume")
                self.refreshMenu()
            }
        }
    }

    /// Al risveglio del Mac o del monitor, riapplica l'ultimo volume.
    @objc func didWake() {
        guard Prefs.restoreOnWake else { return }
        let wanted = volume, wasMuted = muted
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [self] in
            connect {
                guard self.ddc != nil else { return }
                self.volume = wanted
                self.muted = wasMuted
                self.lastWritten = nil
                self.applyOutput(fade: false)
                self.refreshMenu()
            }
        }
    }

    // MARK: Regolazione

    /// Passo base scelto nel menu, in unità DDC.
    var baseStep: Int { volumeStep == 0 ? max(1, Int((Double(maxVolume) / 16).rounded())) : volumeStep }

    /// Alza (+1) o abbassa (-1) il volume di un passo, con accelerazione se il tasto è tenuto premuto.
    func adjust(direction: Int, fine: Bool, accelerate: Bool) {
        let now = Date()
        repeatCount = now.timeIntervalSince(lastKeyTime) < 0.25 ? repeatCount + 1 : 0
        lastKeyTime = now

        var step = fine ? 1 : baseStep
        if accelerate && Prefs.acceleration && !fine {
            step *= repeatCount < 6 ? 1 : repeatCount < 14 ? 2 : repeatCount < 24 ? 4 : 8
        }
        if muted { muted = false }
        if direction > 0 && volume == 0 && Prefs.resumeFromZero > 0 {
            setVolume(Prefs.resumeFromZero, showHUD: true, fade: Prefs.softMute)
        } else {
            setVolume(volume + direction * step, showHUD: true)
        }
    }

    func toggleMute() {
        muted.toggle()
        if !muted && volume == 0 && Prefs.resumeFromZero > 0 { volume = Prefs.resumeFromZero }
        setVolume(volume, showHUD: true, fade: Prefs.softMute)
    }

    // MARK: Tasti volume

    enum Key: Int { case up = 0, down = 1, mute = 7 }

    /// Ritorna true se il tasto è stato gestito (e va quindi bloccato per macOS).
    func handle(key: Key, isDown: Bool, flags: CGEventFlags) -> Bool {
        guard ddc != nil else { return false }
        if onlyWhenDisplayIsOutput && !defaultOutputIsDisplay() { return false }
        guard isDown else { return true }
        // Opzione+Maiusc = sempre il passo minimo, senza accelerazione
        let fine = flags.contains(.maskAlternate) && flags.contains(.maskShift)
        switch key {
        case .up: adjust(direction: 1, fine: fine, accelerate: true)
        case .down: adjust(direction: -1, fine: fine, accelerate: true)
        case .mute: toggleMute()
        }
        return true
    }

    // MARK: Scorciatoie ⌃⌥

    func hotKey(_ action: HotKeys.Action, pressed: Bool) {
        hotKeyRepeat?.invalidate()
        hotKeyRepeat = nil
        guard pressed, ddc != nil else { return }
        switch action {
        case .up, .down:
            let dir = action == .up ? 1 : -1
            adjust(direction: dir, fine: false, accelerate: true)
            // tenendo premuto: dopo una breve pausa il volume continua a cambiare
            hotKeyRepeat = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: false) { [weak self] _ in
                self?.hotKeyRepeat = Timer.scheduledTimer(withTimeInterval: 0.07, repeats: true) { _ in
                    self?.adjust(direction: dir, fine: false, accelerate: true)
                }
            }
        case .mute: toggleMute()
        case .preset1: applyPreset(0)
        case .preset2: applyPreset(1)
        case .preset3: applyPreset(2)
        }
    }

    // MARK: Rotellina sull'icona

    func installScrollWheel() {
        scrollMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] e in
            guard let self, Prefs.scrollWheel, self.ddc != nil,
                  let win = self.statusItem.button?.window, e.window === win else { return e }
            // positivo = gesto verso l'alto, qualunque sia l'impostazione "scorrimento naturale"
            var dy = e.scrollingDeltaY
            if e.isDirectionInvertedFromDevice { dy = -dy }
            self.scrollAccumulator += dy
            let threshold: CGFloat = e.hasPreciseScrollingDeltas ? 6 : 1
            while abs(self.scrollAccumulator) >= threshold {
                let dir = self.scrollAccumulator > 0 ? 1 : -1
                self.scrollAccumulator -= CGFloat(dir) * threshold
                self.adjust(direction: dir, fine: false, accelerate: false)
            }
            return nil
        }
    }

    // MARK: Event tap per i tasti multimediali

    func installEventTap() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        guard AXIsProcessTrustedWithOptions(opts) else {
            refreshMenu()
            // riprova finché l'utente non concede il permesso
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.installEventTapIfTrusted() }
            return
        }
        createTap()
    }

    func installEventTapIfTrusted() {
        if AXIsProcessTrusted() { createTap() }
        else { DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.installEventTapIfTrusted() } }
    }

    func createTap() {
        let mask = CGEventMask(1 << 14) // NSEventTypeSystemDefined
        let callback: CGEventTapCallBack = { _, type, event, refcon in
            let me = Unmanaged<AppDelegate>.fromOpaque(refcon!).takeUnretainedValue()
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let tap = me.eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
                return Unmanaged.passUnretained(event)
            }
            guard let ns = NSEvent(cgEvent: event), ns.subtype.rawValue == 8 else {
                return Unmanaged.passUnretained(event)
            }
            let data = ns.data1
            let code = (data & 0xFFFF0000) >> 16
            let isDown = ((data & 0xFF00) >> 8) == 0xA
            guard let key = Key(rawValue: code) else { return Unmanaged.passUnretained(event) }
            let flags = event.flags
            var handled = false
            if Thread.isMainThread { handled = me.handle(key: key, isDown: isDown, flags: flags) }
            else { DispatchQueue.main.sync { handled = me.handle(key: key, isDown: isDown, flags: flags) } }
            return handled ? nil : Unmanaged.passUnretained(event)
        }
        guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                          eventsOfInterest: mask, callback: callback,
                                          userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            NSLog("Impossibile creare l'event tap")
            return
        }
        eventTap = tap
        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        refreshMenu()
    }
}

// Modalità CLI: AlfredO --get | --set <valore> | --vcp <codice hex> [valore]
let args = CommandLine.arguments
if args.count > 1 {
    guard let found = DDC.findExternal() else { print(L("Nessun monitor DDC trovato", "No DDC monitor found")); exit(1) }
    if args[1] == "--vcp", args.count > 2, let code = UInt8(args[2].replacingOccurrences(of: "0x", with: ""), radix: 16) {
        // Lettura/scrittura di un codice VCP qualsiasi: --vcp CA  oppure  --vcp CA 1
        if args.count > 3, let v = Int(args[3]) {
            found.0.write(code, v)
            print(String(format: L("VCP 0x%02X impostato a %d", "VCP 0x%02X set to %d"), code, v))
        } else if let r = found.0.read(code) {
            print(String(format: "VCP 0x%02X: %d / %d", code, r.current, r.max))
        } else {
            print(String(format: L("VCP 0x%02X: nessuna risposta (non supportato?)", "VCP 0x%02X: no answer (not supported?)"), code))
        }
    } else if args[1] == "--set", args.count > 2, let v = Int(args[2]) {
        found.0.write(DDC.volumeVCP, v)
        print(L("Volume impostato a \(v)", "Volume set to \(v)"))
    } else {
        print(found.current.map { "Volume: \($0) / \(found.max)" } ?? L("Monitor trovato (solo scrittura, lettura non supportata)", "Monitor found (write-only, reading not supported)"))
    }
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
