# AlfredO — Roadmap delle funzionalità audio

Legenda: ✅ fatto · 🟢 facile · 🟡 media difficoltà · 🔴 impegnativo

## Già fatto
- ✅ Volume del monitor via DDC con i tasti del Mac (anche sulla porta HDMI del Mac mini M1, indirizzo `0xB7`)
- ✅ Passo regolabile: 1, 2, 3, 5 oppure lo standard macOS; con ⌥⇧ sempre passo 1
- ✅ Muto (volume a 0 e ripristino del valore precedente)
- ✅ Indicatore a temi (Hi-End, VU meter, Classico), oppure OSD di macOS o nessuno
- ✅ Volume nella barra dei menu, avvio al login, uso da riga di comando (`--get`, `--set`, `--vcp`)
- ✅ Interviene solo quando l'audio esce dal monitor

## 1. Controllo del volume ✅
- ✅ **Limite massimo di volume** (50–90)
- ✅ **Ripartenza da zero** a un valore scelto (5–20)
- ✅ **Accelerazione** tenendo premuto il tasto
- ✅ **Preset** Notte / Film / Musica, con memorizzazione del volume attuale
- ✅ **Scorciatoie globali** ⌃⌥↑ ↓ 0 1 2 3 (per ora fisse, non personalizzabili)
- ✅ **Rotellina sull'icona** nella barra dei menu
- ✅ **Sincronizzazione** con i tasti del monitor (lettura ogni 4 secondi)
- ✅ **Fade** su muto e preset
- ✅ **Ripristino** del volume al risveglio
- 🟢 Da fare: scorciatoie personalizzabili da una finestra Impostazioni

## 2. Volume via software: modalità "senza OSD del monitor"
- 🔴 **Volume digitale**: il volume del monitor resta fisso e AlfredO attenua il segnale prima che esca dal Mac. L'OSD dell'LG non compare mai e i passi possono essere ancora più fini (decimi di dB).
- 🔴 **Modalità ibrida da audiofilo**: il monitor si usa in DDC per la regolazione "grossa", mentre il digitale fa solo l'ultimo ritocco, così il segnale perde meno risoluzione
- 🟡 **Scala in decibel**: l'indicatore mostra per esempio −23,5 dB invece di 0–100

## 3. Qualità audio per audiofili
- 🟡 **Frequenza di campionamento automatica**: AlfredO imposta l'uscita (44,1 / 48 / 96 kHz…) sul valore del brano in riproduzione, evitando la conversione di macOS. È molto apprezzato da chi ascolta in alta risoluzione.
- 🟢 **Info sul formato in uso**: nel menu compaiono frequenza, bit e canali dell'uscita attuale
- 🔴 **Equalizzatore parametrico** con preset e correzione della stanza
- 🔴 **Balance sinistra/destra** e **crossfeed** per l'ascolto in cuffia
- 🟢 **Avviso volume alto**: notifica oltre una soglia o dopo un certo tempo d'ascolto

## 4. Uscite e dispositivi
- 🟢 **Cambio rapido dell'uscita audio** dal menu (monitor, casse del Mac, cuffie, AirPods)
- 🟡 **Volume separato per ogni uscita**: ogni dispositivo ricorda il suo volume
- 🟡 **Più monitor**: controllo indipendente di ciascuno, o tutti insieme
- 🟡 **Associazione per nome**: AlfredO decide quale monitor comandare in base al dispositivo audio scelto in macOS

## 5. Oltre il monitor (dispositivi hi-fi)
- 🔴 **HDMI-CEC**: volume e muto di TV, soundbar e amplificatori collegati in HDMI
- 🔴 **Amplificatori in rete**: volume di ricevitori AV via rete locale (per esempio Yamaha MusicCast, Denon/Marantz)
- 🟡 **Cambio ingresso del monitor** (VCP `0x60`)

## 6. Automazioni e integrazioni
- 🟢 **Comandi Comandi Rapidi (Shortcuts)** e **schema URL** (`alfredo://volume/40`)
- 🟢 **Regole per app**: quando si apre una certa app (per esempio Logic, Music, Zoom) il volume va a un preset
- 🟡 **Orari**: volume ridotto automaticamente la sera
- 🟢 **Muto automatico** quando si collegano le cuffie o quando il Mac va in stop

## 7. Interfaccia
- 🟢 **Altri temi**: per esempio "Nixie" (cifre a tubo), "LED" (barra a segmenti), "Vetro" (stile macOS Tahoe)
- 🟢 **Posizione dell'indicatore**: in basso, in alto, al centro; su quale schermo
- 🟢 **Finestra Impostazioni** vera e propria, invece dei soli sottomenu
- 🟢 **Voce "Informazioni su AlfredO"** con logo, versione e crediti
- 🟡 **Widget** per il Centro di Controllo e la scrivania

## Ordine consigliato
1. Limite massimo, accelerazione, rotellina sull'icona, preset (subito utili, tutti facili)
2. Info sul formato e frequenza di campionamento automatica (il cuore "audiofilo")
3. Volume via software e modalità ibrida (risolve l'OSD dell'LG)
4. Uscite, CEC e amplificatori in rete
