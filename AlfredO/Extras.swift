// Preferenze del volume e scorciatoie da tastiera globali.

import AppKit
import Carbon.HIToolbox

// MARK: - Lingua
// L'interfaccia segue la lingua del Mac (o quella scelta per AlfredO in
// Impostazioni di Sistema → Generali → Lingua e Zona → Applicazioni):
// italiano se è la prima lingua preferita, altrimenti inglese.

enum L10n {
    static let isItalian: Bool = (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("it")
}

/// Restituisce il testo nella lingua dell'interfaccia.
func L(_ it: String, _ en: String) -> String { L10n.isItalian ? it : en }

// MARK: - Preferenze

enum Prefs {
    private static let d = UserDefaults.standard
    private static func bool(_ key: String, _ def: Bool) -> Bool { d.object(forKey: key) as? Bool ?? def }

    /// Interruttori del sottomenu "Comportamento": chiave, titolo, valore predefinito.
    static let toggles: [(key: String, title: String, def: Bool)] = [
        ("acceleration", L("Accelerazione tenendo premuto", "Accelerate when held"), true),
        ("softMute", L("Muto e preset morbidi (fade)", "Gentle mute and presets (fade)"), true),
        ("syncWithMonitor", L("Segui i tasti del monitor", "Follow the monitor's buttons"), true),
        ("restoreOnWake", L("Ripristina il volume al risveglio", "Restore volume on wake"), true),
        ("scrollWheel", L("Rotellina del mouse sull'icona", "Scroll on the menu bar icon"), true),
        ("hotKeys", L("Scorciatoie ⌃⌥ ↑ ↓ 0 1 2 3", "Shortcuts ⌃⌥ ↑ ↓ 0 1 2 3"), true),
    ]
    static func isOn(_ key: String) -> Bool { bool(key, toggles.first { $0.key == key }?.def ?? false) }
    static func toggle(_ key: String) { d.set(!isOn(key), forKey: key) }

    static var acceleration: Bool { isOn("acceleration") }
    static var softMute: Bool { isOn("softMute") }
    static var syncWithMonitor: Bool { isOn("syncWithMonitor") }
    static var restoreOnWake: Bool { isOn("restoreOnWake") }
    static var scrollWheel: Bool { isOn("scrollWheel") }
    static var hotKeys: Bool { isOn("hotKeys") }

    /// Volume massimo consentito (0 = nessun limite).
    static let limitChoices = [0, 50, 60, 70, 80, 90]
    static var maxLimit: Int {
        get { d.object(forKey: "maxLimit") as? Int ?? 0 }
        set { d.set(newValue, forKey: "maxLimit") }
    }

    /// Da zero o dal muto, il primo tocco di "volume su" porta a questo valore (0 = disattivato).
    static let resumeChoices = [0, 5, 10, 15, 20]
    static var resumeFromZero: Int {
        get { d.object(forKey: "resumeFromZero") as? Int ?? 0 }
        set { d.set(newValue, forKey: "resumeFromZero") }
    }

    /// Tre preset di volume.
    static let presetNames = [L("Notte", "Night"), L("Film", "Film"), L("Musica", "Music")]
    static var presets: [Int] {
        get { (d.array(forKey: "presets") as? [Int]).flatMap { $0.count == 3 ? $0 : nil } ?? [15, 40, 55] }
        set { d.set(newValue, forKey: "presets") }
    }
}

// MARK: - Scorciatoie globali (Carbon: non richiedono permessi)

final class HotKeys {
    enum Action: UInt32 { case up = 1, down, mute, preset1, preset2, preset3 }

    /// (azione, true se premuto / false se rilasciato)
    var handler: ((Action, Bool) -> Void)?
    private var refs: [EventHotKeyRef] = []
    private var eventHandler: EventHandlerRef?

    func register() {
        unregister()
        var types = [EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
                     EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased))]
        InstallEventHandler(GetApplicationEventTarget(), { _, event, user in
            guard let event, let user else { return OSStatus(eventNotHandledErr) }
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
            let me = Unmanaged<HotKeys>.fromOpaque(user).takeUnretainedValue()
            if let action = Action(rawValue: id.id) {
                me.handler?(action, GetEventKind(event) == UInt32(kEventHotKeyPressed))
            }
            return noErr
        }, types.count, &types, Unmanaged.passUnretained(self).toOpaque(), &eventHandler)

        let mods = UInt32(controlKey | optionKey)
        let keys: [(Action, Int)] = [(.up, kVK_UpArrow), (.down, kVK_DownArrow), (.mute, kVK_ANSI_0),
                                     (.preset1, kVK_ANSI_1), (.preset2, kVK_ANSI_2), (.preset3, kVK_ANSI_3)]
        for (action, key) in keys {
            var ref: EventHotKeyRef?
            let id = EventHotKeyID(signature: OSType(0x414C_464F), id: action.rawValue) // "ALFO"
            if RegisterEventHotKey(UInt32(key), mods, id, GetApplicationEventTarget(), 0, &ref) == noErr, let ref {
                refs.append(ref)
            }
        }
    }

    func unregister() {
        refs.forEach { UnregisterEventHotKey($0) }
        refs = []
        if let h = eventHandler { RemoveEventHandler(h); eventHandler = nil }
    }
}
