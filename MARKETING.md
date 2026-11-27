# AlfredO — Audio Output · Nome e marketing

> Documento di lavoro: idee, frasi e scelte da discutere. Niente qui è definitivo.

## 1. Il nome

**AlfredO**, con sottotitolo **Audio Output**.

Il nome si legge su due livelli:

- **Alfredo, il tecnico dell'audio.** Il fonico di fiducia, con i baffi e l'orecchio fino: sta dietro le quinte (la barra dei menu) e regola il suono al punto giusto, senza farsi notare.
- **La O maiuscola.** Sta per **Output**, l'uscita audio. Insieme al sottotitolo, "Audio Output" dice subito cosa fa l'app.

**Come si scrive:** sempre `AlfredO`, con la A e la O maiuscole e il resto minuscolo. Mai "Alfredo", "ALFREDO" o "Alfred-O".

> ⚠️ **Da verificare prima del lancio:** su Mac esiste già **Alfred**, un'app di produttività molto conosciuta. I nomi sono diversi e le app fanno cose diverse, ma chi cerca "Alfred mac" potrebbe confonderle. Conviene controllare i marchi registrati e scegliere un nome di dominio o repository che non generi confusione, per esempio `alfredo-audio`.

## 2. Il carattere del marchio

| Aspetto | Scelta |
|--------|--------|
| **Personalità** | Un tecnico del suono esperto: preciso, appassionato di hi-fi, con un tocco di ironia |
| **Tono** | Semplice, caldo, senza tecnicismi in primo piano |
| **Promessa** | "Fa una cosa sola, e la fa bene" |
| **Pubblico** | Chi ha un Mac collegato a un monitor con altoparlanti (in particolare Mac mini e MacBook usati con il monitor) |
| **Problema che risolve** | Il volume del monitor non si regola dal Mac: cursore grigio, tasti che non fanno niente |

## 3. Frasi di lancio (tagline)

**In italiano**
1. *Il volume del tuo monitor, di nuovo sui tasti del tuo Mac.* (quella attuale del README)
2. *Il tuo tecnico dell'audio, sempre in regia.*
3. *Premi il tasto. Alfredo pensa al resto.*
4. *Finalmente il volume del monitor risponde.*

**In inglese** (per GitHub e un pubblico internazionale)
1. *Your monitor's volume, back on your Mac's keys.*
2. *Your Mac's own sound engineer.*
3. *Press the key. AlfredO handles the rest.*
4. *Fine-tuned, one volume step at a time.*

## 4. Testi pronti

**Descrizione del repository GitHub** (massimo 350 caratteri):
> AlfredO — Audio Output. A tiny macOS menu bar app that controls your external monitor's speaker volume with the Mac's volume keys via DDC/CI. Works on Apple Silicon, including the M1 Mac mini HDMI port.

**Argomenti del repository (topics):** `macos` `menubar-app` `ddc` `ddc-ci` `monitor` `volume-control` `apple-silicon` `swift` `hdmi` `m1`

**Presentazione in 30 secondi:**
> Hai un Mac collegato a un monitor con gli altoparlanti? Allora conosci il problema: premi il tasto volume e macOS ti mostra un divieto. AlfredO risolve. Vive nella barra dei menu e, quando premi i tasti volume, manda il comando direttamente al monitor. Mostra il livello a schermo come fa macOS e funziona anche sulla porta HDMI del Mac mini M1, dove molte altre soluzioni si arrendono. È gratis e open source.

**Post breve per i social:**
> 🎚️ Vi presento AlfredO — Audio Output, il tecnico dell'audio del vostro Mac.
> Il volume del monitor, di nuovo sui tasti del Mac. Gratis e open source.
> Funziona anche sull'HDMI del Mac mini M1. 🔊

## 5. Punti di forza da comunicare

1. **Funziona sulla porta HDMI del Mac mini M1**, dove molti dicono che il DDC "non si può fare". È il vantaggio più forte.
2. **Leggera:** un solo file di codice, niente servizi in background inutili.
3. **Discreta:** interviene solo quando l'audio esce dal monitor; con le cuffie o le casse del Mac non fa nulla.
4. **Gratis e open source** (licenza MIT).
5. **Nativa:** l'indicatore a schermo assomiglia a quello di macOS.

## 6. Icona: baffo e AO ✅

**Scelta:** le lettere **A** e **O** (le iniziali di **A**udio **O**utput) in argento, con sotto un **baffo** oro. Insieme formano un piccolo volto: due occhi e i baffi di Alfredo, il tecnico dell'audio.

- **Icona dell'app:** pannello nero in stile hi-end (quadrato arrotondato macOS), lettere Avenir Next in argento spazzolato, baffo oro sfumato. Si riconosce anche a 32 px.
- **Barra dei menu e indicatore:** lo stesso marchio **AO + baffo**, mai il baffo da solo. Nella barra è monocromatico ("template image") e macOS lo colora in base al tema; nell'indicatore Hi-End è in oro.
- **Dove sta:** il baffo è un tracciato vettoriale in `AlfredO/Mustache.swift`; `tools/make_icon` disegna l'icona e `build.sh` la genera a ogni compilazione. Anteprima in `assets/icon.png`.

## 6b. Logo: stile hi-end ✅

Ispirato all'eleganza essenziale dei marchi hi-fi di fascia alta: lettere sottili, molto spazio, pochi colori.

- **Struttura:** la **A** e la **O** sono grandi e a tratto sottile (Avenir Next Ultra Light); **"lfred"** è piccolo, spaziato e centrato tra le due (Avenir Next Regular), con sotto un **baffo minimale pieno in oro**. Così si legge subito il gioco del nome: **A**…**O**, cioè **A**udio **O**utput.
- **Sottotitolo:** **AUDIO OUTPUT** in maiuscolo, molto spaziato, color oro, tra due filetti sottili.
- **Colori:** argento spazzolato su nero, oppure nero su bianco; l'oro è l'unico accento.
- **File** (in `assets/`, rigenerabili con `AlfredO/tools/make_logo`):
  - `logo-light.png`: nero su trasparente, per fondi chiari
  - `logo-dark.png`: argento su trasparente, per fondi scuri
  - `logo-panel.png`: argento su pannello nero, per social e presentazioni
- **Font:** Avenir Next, di sistema su macOS. Per usi commerciali fuori dal Mac (stampa, sito) va verificata la licenza; in alternativa il logo può essere convertito in tracciati vettoriali.

| Colore | Hex |
|--------|-----|
| Nero pannello | `#17171A` → `#08080A` |
| Argento | `#FAFAFA` → `#ADADAD` |
| Oro (accento) | `#CCA361` |
| Oro baffo (icona) | `#FADB9E` → `#C79954` |

## 7. Prossimi passi

- [ ] Scegliere una tagline principale (IT + EN)
- [x] Icona: baffo stilizzato
- [ ] Verificare i marchi registrati e il nome del repository (`alfredo-audio`?)
- [x] Baffo nella barra dei menu
- [ ] Voce "Informazioni su AlfredO" nel menu
- [ ] Preparare screenshot e una GIF animata per il README
