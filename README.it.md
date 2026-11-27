<p align="center"><img src="assets/banner.png" width="100%" alt="AlfredO — Audio Output: il volume del tuo monitor, di nuovo sui tasti del Mac"></p>

<p align="center">
  🇬🇧 <a href="README.md">English</a> · 🇮🇹 Italiano · 🌐 <a href="https://www.piratepixel.it/#alfredo">piratepixel.it</a>
</p>

<p align="center">
  <a href="https://github.com/piratepxl/alfredo/releases/latest/download/AlfredO.zip"><b>⬇︎ Scarica AlfredO per Mac</b></a>
  · macOS 14+ · Apple Silicon · <a href="https://github.com/piratepxl/alfredo/releases/latest">note di rilascio</a>
</p>

---

**AlfredO** è una piccola app per macOS che vive nella barra dei menu e regola **il volume degli altoparlanti del monitor esterno** con i tasti volume della tastiera del Mac, tramite **DDC/CI**.

Quando l'audio del Mac esce verso un monitor (HDMI o DisplayPort), macOS non può cambiarne il volume: il cursore resta grigio e i tasti volume non fanno niente. AlfredO intercetta quei tasti e manda il comando direttamente al monitor, che regola i propri altoparlanti.

> Sviluppata e testata su **Mac mini M1** con un **LG HDR 4K** collegato alla porta **HDMI** del Mac, su macOS 27.

---

## Funzionalità

- 🔊 **Tasti volume su e giù:** regolano direttamente il volume del monitor.
- 🎚️ **Passo da audiofilo:** dal menu *Passo del volume* scegli 1 (finissimo, il default), 2, 3, 5 oppure lo standard di macOS (1/16 della scala). Con **⌥ Opzione + ⇧ Maiusc** il passo è sempre 1.
- 🔇 **Tasto muto:** porta il volume a 0 e al secondo tocco ripristina il valore precedente, con una dissolvenza morbida (*fade*).
- ⚡ **Accelerazione:** un tocco cambia il volume di un passo; tenendo premuto, il passo cresce gradualmente (×2, ×4, ×8).
- 🛑 **Volume massimo:** un limite (50–90) che i tasti non possono superare, per proteggere udito e altoparlanti.
- 0️⃣ **Ripartenza da zero:** dal muto o da 0, il primo tocco di "volume su" porta a un valore scelto (5–20) invece che a 1.
- 🎼 **Preset:** *Notte*, *Film* e *Musica* (15, 40, 55 di default), richiamabili dal menu o con ⌃⌥1/2/3. Il volume attuale si può memorizzare in ciascun preset.
- ⌨️ **Scorciatoie globali:** ⌃⌥↑ / ⌃⌥↓ per il volume (anche tenendo premuto), ⌃⌥0 per il muto, ⌃⌥1/2/3 per i preset. Funzionano sempre, anche se l'audio non esce dal monitor.
- 🖱️ **Rotellina sull'icona:** girando la rotellina del mouse (o scorrendo sul trackpad) sopra il marchio nella barra dei menu, il volume cambia.
- 🔄 **Segue i tasti del monitor:** se cambi il volume dai tasti dell'LG, AlfredO se ne accorge entro pochi secondi.
- 🌙 **Ripristino al risveglio:** quando Mac o monitor escono dallo stop, AlfredO riapplica l'ultimo volume.
- 🪟 **Indicatore a schermo con temi:** dal menu *Indicatore a schermo* scegli tra
  - **Hi-End:** pannello nero, valore esatto in grande, barra oro con tacche;
  - **VU meter:** quadrante analogico color crema con lancetta e zona rossa;
  - **Classico:** simile all'indicatore di macOS, con il valore numerico;
  - **OSD originale di macOS:** l'indicatore di sistema;
  - **Nessuno:** AlfredO non mostra nulla, e resta solo l'eventuale OSD del monitor.

  L'indicatore compare sullo schermo dove si trova il mouse. La voce *Anteprima* lo mostra subito.
- ✋ **Indicatore spostabile:** con *Indicatore a schermo → Sposta l'indicatore…* l'indicatore resta fermo con un bordo tratteggiato: trascinalo dove vuoi (per esempio lontano dall'OSD del monitor) e fai doppio clic, oppure scegli *Fine spostamento*. La posizione viene ricordata in proporzione allo schermo; *Posizione predefinita* la riporta in basso al centro.
- 🔢 **Volume nella barra dei menu:** se lo attivi, accanto al marchio compare il valore attuale.
- 🎛️ **Cursore nel menu:** il volume si regola anche col mouse dalla barra dei menu.
- 🎧 **"Solo se l'audio esce dal monitor"** (attiva di default): se l'uscita audio è un'altra (casse del Mac, cuffie, AirPods), i tasti funzionano come sempre.
- 🚀 **Avvia al login:** attivabile dal menu.
- 🔄 **Ricollega monitor** (⌘R): utile dopo aver scollegato e ricollegato il cavo.
- 💻 **Riga di comando:** `--get` e `--set` per leggere e impostare il volume da Terminale o da script.

> 🌐 **Lingua:** l'app parla **italiano** e **inglese** e segue la lingua del Mac. Puoi anche scegliere una lingua solo per AlfredO in *Impostazioni di Sistema → Generali → Lingua e Zona → Applicazioni*.

<p align="center"><img src="assets/themes.png" width="760" alt="I temi dell'indicatore: Hi-End, VU meter, Classico"></p>

## Monitor compatibili

AlfredO funziona con **qualsiasi monitor che abbia altoparlanti e supporti il DDC/CI** con il comando di volume standard (VCP `0x62`), di qualunque marca: LG, Dell, Samsung, BenQ, ASUS, AOC, Philips, ViewSonic, Eizo… Non c'è un elenco chiuso di modelli: il protocollo è uno standard VESA.

| Situazione | Funziona? |
|------------|-----------|
| Monitor con altoparlanti e DDC/CI attivo | ✅ Sì |
| Porta USB-C / Thunderbolt del Mac (anche con adattatori USB-C→HDMI/DP) | ✅ Sì |
| Porta HDMI del Mac mini M1 / M2 | ✅ Sì (indirizzo `0xB7`, scelto in automatico) |
| Porta HDMI di MacBook Pro / Mac Studio / Mac mini M2 Pro e successivi | ✅ Di norma sì |
| Monitor senza altoparlanti (audio dal jack o da casse esterne) | ⚠️ Dipende: alcuni regolano il volume del jack cuffie |
| Dock o adattatori **DisplayLink** | ❌ No: non trasmettono il DDC |
| La maggior parte dei **televisori** | ❌ No: di solito non supportano il DDC (servirebbe HDMI-CEC) |
| Mac **Intel** | ❌ Non ancora |
| **Più monitor insieme** | ⚠️ Per ora AlfredO comanda il primo che risponde |

**Testato:** LG 34WK95U (HDMI su Mac mini M1).

Per controllare un monitor senza avviare l'app:

```bash
./build/AlfredO.app/Contents/MacOS/AlfredO --get
```

Se risponde con `Volume: X / 100`, il monitor è compatibile.

## Requisiti

- Mac con **Apple Silicon** (M1, M2, M3, M4…). I Mac Intel non sono supportati: usano un'altra API per il DDC.
- macOS 14 Sonoma o successivo.
- Un monitor con **DDC/CI attivo**: va abilitato nel menu del monitor, alla voce "DDC/CI" o simile. Il monitor deve anche permettere di regolare il volume tramite DDC (codice VCP `0x62`).
- Xcode o i **Command Line Tools**, per compilare (`xcode-select --install`).

## Compilazione

```bash
cd AlfredO
./build.sh
```

Lo script compila l'app con `swiftc`, disegna l'icona (il baffo) e la converte in `AppIcon.icns` con `iconutil`, poi crea il pacchetto `build/AlfredO.app` con il suo `Info.plist` e una firma locale (ad-hoc). Non serve un progetto Xcode e non ci sono immagini da mantenere a mano: l'icona è generata dal codice.

## Installazione e primo avvio

**Versione pronta:** scarica [AlfredO.zip](https://github.com/piratepxl/alfredo/releases/latest/download/AlfredO.zip) dalle [release](https://github.com/piratepxl/alfredo/releases/latest), aprilo e segui i passi qui sotto (non serve compilare). L'app non è firmata con un certificato Apple: al primo avvio macOS la blocca, e va sbloccata da **Impostazioni di Sistema → Privacy e sicurezza → Apri comunque** (oppure con `xattr -dr com.apple.quarantine /Applications/AlfredO.app`).

**Dal codice:** compila con `./build.sh` come descritto sopra.

1. Sposta `build/AlfredO.app` nella cartella **Applicazioni**. "Avvia al login" funziona in modo affidabile solo da lì.
2. Avvia l'app: nella barra dei menu compare il marchio **AO con il baffo**.
3. macOS chiede il permesso **Accessibilità** (Impostazioni di Sistema → Privacy e sicurezza → Accessibilità). Concedilo: serve per intercettare i tasti volume. L'app se ne accorge da sola entro pochi secondi.
4. Chiudi altre app che controllano il volume del monitor, altrimenti si contendono i tasti.

> ⚠️ Ogni volta che ricompili, la firma ad-hoc cambia e macOS può chiedere di nuovo il permesso Accessibilità. Se i tasti smettono di funzionare dopo una ricompilazione, rimuovi l'app dall'elenco Accessibilità e aggiungila di nuovo.

## Uso da riga di comando

```bash
# Legge il volume attuale del monitor
./build/AlfredO.app/Contents/MacOS/AlfredO --get
# → Volume: 81 / 100

# Imposta il volume a 50
./build/AlfredO.app/Contents/MacOS/AlfredO --set 50

# Legge o scrive un qualsiasi codice VCP (esadecimale)
./build/AlfredO.app/Contents/MacOS/AlfredO --vcp 10        # luminosità
./build/AlfredO.app/Contents/MacOS/AlfredO --vcp 62 30     # volume a 30
```

In modalità riga di comando l'app non apre l'interfaccia e non chiede permessi.

---

## Come funziona

### 1. DDC/CI in breve

**DDC/CI** (Display Data Channel / Command Interface) è uno standard VESA che permette al computer di parlare con il monitor attraverso il cavo video, su un canale **I²C**. I comandi sono definiti dallo standard **MCCS**, che assegna un codice "VCP" a ciascuna impostazione:

| Codice VCP | Impostazione |
|-----------:|--------------|
| `0x10` | Luminosità |
| `0x12` | Contrasto |
| `0x62` | **Volume audio** |
| `0x8D` | Muto (non tutti i monitor lo supportano) |

Il monitor risponde all'indirizzo I²C `0x37`; il computer usa come indirizzo sorgente `0x51`.

**Pacchetto di scrittura** ("Set VCP Feature"):

```
0x84  0x03  <vcp>  <valore_alto>  <valore_basso>  <checksum>
```

**Pacchetto di lettura** ("Get VCP Feature"):

```
0x82  0x01  <vcp>  <checksum>
```

Il **checksum** è lo XOR di `0x6E` (cioè `0x37 << 1`, l'indirizzo di destinazione), di `0x51` e di tutti i byte del pacchetto.

La **risposta** a una lettura è di 11–12 byte:

```
6E 88 02 <esito> <vcp> <tipo> <max_hi> <max_lo> <cur_hi> <cur_lo> <checksum>
```

Esempio reale del nostro LG, per il volume: `6E 88 02 00 62 00 00 64 00 51 …`, cioè massimo `0x64` = 100 e valore attuale `0x51` = 81.

### 2. DDC su Apple Silicon: `IOAVService`

Sui Mac Apple Silicon il vecchio framework `IOFramebuffer`/`IOI2C` non esiste più. Il DDC passa per alcune funzioni **private** di IOKit, che l'app dichiara con `@_silgen_name`:

```swift
IOAVServiceCreateWithService(allocator, io_service_t) -> IOAVService
IOAVServiceWriteI2C(service, chipAddress, dataAddress, buffer, size) -> IOReturn
IOAVServiceReadI2C (service, chipAddress, dataAddress, buffer, size) -> IOReturn
```

Il servizio si ottiene cercando nel registro IOKit gli oggetti `DCPAVServiceProxy` con proprietà `Location = "External"`.

### 3. Il problema della porta HDMI del Mac mini M1 e la soluzione `0xB7`

Sul **Mac mini M1** (e sui Mac mini M2 base), la porta HDMI non esce direttamente dal chip: passa da un **convertitore DisplayPort→HDMI** (MegaChips **MCDP29xx**, che nel registro IOKit compare come `AppleDCPMCDP29XX`).

Con l'indirizzo standard `0x37`:

- le scritture vengono accettate (`kIOReturnSuccess`) ma **il monitor non cambia nulla**;
- le letture restituiscono sempre lo stesso schema ripetuto: `6E 80 BE 6E 80 BE …`. Formalmente è un "null message" DDC, ma lo genera il convertitore, non il monitor.

Per questo la porta HDMI del Mac mini M1 è spesso indicata come "non supporta il DDC".

**La soluzione:** usare come indirizzo del chip **`0xB7`** invece di `0x37`, cioè lo stesso indirizzo con il **bit 7 alto**. Così il convertitore inoltra davvero la transazione I²C al monitor, che risponde correttamente:

```
vcp 0x62 → 6E 88 02 00 62 00 00 64 00 51   (volume 81/100) ✅
```

Abbiamo verificato scrittura e rilettura: impostato 50, riletto 50; impostato 81, riletto 81.

L'app prova automaticamente entrambi gli indirizzi: prima `0x37`, che funziona sulle porte USB-C/Thunderbolt e sugli altri Mac, poi `0xB7`. Sceglie il primo con cui il monitor risponde. Se nessuno dei due risponde in lettura, l'app passa in modalità **solo scrittura**: scala 0–100 e ripartenza dall'ultimo volume salvato.

### 4. Intercettare i tasti volume

I tasti multimediali non sono normali eventi di tastiera: arrivano come eventi **`NSSystemDefined`** (tipo 14, sottotipo 8). L'app installa un **`CGEventTap`** a livello di sessione, ed è per questo che serve il permesso Accessibilità. Da ogni evento ricava:

```
keyCode  = (data1 & 0xFFFF0000) >> 16   // 0 = volume su, 1 = volume giù, 7 = muto
keyDown  = ((data1 & 0xFF00) >> 8) == 0x0A
```

Quando l'app gestisce un tasto, restituisce `nil` e l'evento non arriva a macOS. Così non compare il simbolo "volume non disponibile". Se il tap viene disattivato dal sistema (`tapDisabledByTimeout`), l'app lo riattiva da sola.

### 5. Capire se l'audio esce dal monitor

Con CoreAudio l'app legge il **dispositivo di uscita predefinito** e il suo **tipo di trasporto** (`kAudioDevicePropertyTransportType`). Intercetta i tasti solo se il trasporto è `kAudioDeviceTransportTypeHDMI` o `kAudioDeviceTransportTypeDisplayPort`.

### 6. Prestazioni

Ogni transazione DDC richiede decine di millisecondi, quindi le scritture avvengono su una **coda seriale in background**. Se tieni premuto un tasto, il valore in memoria si aggiorna subito, mentre le scritture vecchie in attesa vengono annullate: al monitor arriva solo l'ultimo valore. Ogni scrittura viene inviata **due volte**, perché alcuni monitor perdono il primo pacchetto.

---

## Struttura del progetto

```
AlfredO/
├── main.swift                 # l'app: DDC, HUD, menu, event tap, CLI
├── HUD.swift                  # indicatore a schermo: temi, OSD di macOS
├── Extras.swift               # preferenze del volume e scorciatoie globali ⌃⌥
├── Mustache.swift             # il baffo e il marchio AO + baffo (barra dei menu, indicatore, icona)
├── tools/make_icon/main.swift # genera l'icona dell'app dal baffo
├── tools/make_logo/main.swift # genera il logo (versioni chiara, scura e pannello)
├── tools/make_banner/main.swift # genera copertina, anteprima GitHub e immagine per il sito (it/en)
└── build.sh                   # compila l'app, genera AppIcon.icns, firma ad-hoc
assets/
├── icon.png                   # icona dell'app
├── logo-light.png             # logo per fondi chiari
├── logo-dark.png              # logo per fondi scuri
├── logo-panel.png             # logo su pannello nero (social, presentazioni)
├── banner.png / banner-en.png # copertina del README, italiano / inglese (2560×1280)
├── social-preview.png / social-preview-en.png # anteprima social di GitHub (1280×640)
└── site-card.png              # immagine verticale per la scheda sul sito (1200×1440)
```

Le sezioni di `main.swift`:

| Sezione | Contenuto |
|---------|-----------|
| `API private IOAVService` | Dichiarazioni `@_silgen_name` delle funzioni IOKit |
| `DDC` | Ricerca del monitor, lettura/scrittura VCP, checksum, fallback `0x37`/`0xB7` |
| `CoreAudio` | `defaultOutputIsDisplay()` |
| `HUD.swift` | `VolumeHUD` e `HUDView`: temi Hi-End, VU meter, Classico; `NativeOSD` per l'OSD di macOS |
| `AppDelegate` | Menu nella barra, cursore, preferenze, event tap, gestione dei tasti |
| Modalità CLI | `--get` / `--set <valore>` |

## Preferenze salvate

Sono salvate in `UserDefaults` (dominio `it.piratepixel.alfredo`):

| Chiave | Significato |
|--------|-------------|
| `onlyDisplay` | Intercetta i tasti solo se l'audio esce dal monitor (default `true`) |
| `lastVolume` | Ultimo volume impostato, usato in modalità solo scrittura |
| `hudPosX`, `hudPosY` | Posizione dell'indicatore (centro, in proporzione allo schermo 0…1) |
| `ddcChip` | Indirizzo DDC che ha funzionato (55 = `0x37`, 183 = `0xB7`), provato per primo all'avvio |
| `volumeStep` | Passo dei tasti volume (1, 2, 3, 5; 0 = standard macOS) |
| `indicatorStyle` | Indicatore: `hiEnd`, `vu`, `classic`, `macOS`, `none` |
| `showValueInMenuBar` | Mostra il valore del volume accanto al marchio |
| `maxLimit` | Volume massimo (0 = nessun limite) |
| `resumeFromZero` | Valore di ripartenza da zero (0 = disattivata) |
| `presets` | I tre preset `[Notte, Film, Musica]` |
| `acceleration`, `softMute`, `syncWithMonitor`, `restoreOnWake`, `scrollWheel`, `hotKeys` | Interruttori del menu *Comportamento* (tutti attivi di default) |

## Risoluzione problemi

| Problema | Cosa fare |
|----------|-----------|
| Nel menu compare "Nessun monitor DDC trovato" | AlfredO riprova da sola per alcuni minuti e si ricollega quando un monitor viene acceso o collegato. Se non basta: attiva **DDC/CI** nel menu del monitor e usa **Ricollega monitor**; prova `--get` da Terminale. |
| Nel menu compare "Serve il permesso Accessibilità" | Impostazioni di Sistema → Privacy e sicurezza → Accessibilità → abilita AlfredO. |
| I tasti non fanno nulla dopo una ricompilazione | Rimuovi e riaggiungi l'app nell'elenco Accessibilità (la firma ad-hoc è cambiata). |
| I tasti regolano il Mac invece del monitor | Controlla che l'uscita audio sia il monitor, oppure disattiva "Solo se l'audio esce dal monitor". |
| Il volume va avanti e indietro | Un'altra app di controllo del monitor sta gestendo gli stessi tasti: chiudila. |

## Limiti noti

- Solo Mac **Apple Silicon**.
- Usa **API private** di IOKit (`IOAVService*`) e, per l'OSD originale, il framework privato `OSD.framework`: non può andare sul Mac App Store e un futuro aggiornamento di macOS potrebbe romperla.
- Gestisce **un solo monitor esterno**: il primo che risponde.
- L'OSD del monitor (per esempio quello dell'LG) compare a ogni cambio di volume via DDC e non si può spegnere: il monitor ignora il comando standard `0xCA`.
- Il muto è "software": porta il volume a 0 invece di usare il VCP `0x8D`, che molti monitor non supportano.
- Niente firma con certificato Developer ID: macOS potrebbe avvisare all'apertura di una copia scaricata.

## Idee per il futuro

- Luminosità con i tasti F1/F2 (VCP `0x10`)
- Cambio dell'ingresso del monitor (VCP `0x60`)
- Supporto a più monitor
- Firma Developer ID e notarizzazione
- Supporto ai Mac Intel (via `IOFramebuffer` / `IOI2CSendRequest`)

## Riferimenti

- VESA **MCCS** (Monitor Control Command Set) e **DDC/CI**, le specifiche dei codici VCP
- [m1ddc](https://github.com/waydabber/m1ddc): strumento a riga di comando per il DDC su Apple Silicon
- [MonitorControl](https://github.com/MonitorControl/MonitorControl): app open source per il controllo dei monitor esterni

## Licenza


Distribuito con licenza **MIT**: vedi il file [LICENSE](LICENSE).
