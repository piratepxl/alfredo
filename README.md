<p align="center"><img src="assets/banner-en.png" width="100%" alt="AlfredO — Audio Output: your monitor's volume, back on your Mac's keys"></p>

<p align="center">
  🇬🇧 English · 🇮🇹 <a href="README.it.md">Italiano</a> · 🌐 <a href="https://www.piratepixel.it/#alfredo">piratepixel.it</a>
</p>

<p align="center">
  <a href="https://github.com/piratepxl/alfredo/releases/latest/download/AlfredO.zip"><b>⬇︎ Download AlfredO for Mac</b></a>
  · macOS 14+ · Apple silicon · <a href="https://github.com/piratepxl/alfredo/releases/latest">release notes</a>
</p>

---

**AlfredO** is a small macOS menu bar app that controls **the volume of your external monitor's speakers** with the volume keys on your Mac's keyboard, over **DDC/CI**.

When your Mac sends its sound to a monitor (HDMI or DisplayPort), macOS cannot change its volume: the slider is greyed out and the volume keys do nothing. AlfredO, your audio technician, catches those keys and sends the command straight to the monitor, which adjusts its own speakers.

> Built and tested on an **M1 Mac mini** with an **LG HDR 4K** connected to the Mac's **HDMI** port, on macOS 27.

---

## Features

- 🔊 **Volume up and down keys:** they set the monitor's volume directly.
- 🎚️ **Audiophile steps:** in the *Volume step* menu choose 1 (finest, the default), 2, 3, 5 or the macOS standard (1/16 of the range). With **⌥ Option + ⇧ Shift** the step is always 1.
- 🔇 **Mute key:** sets the volume to 0 and restores the previous value on the second press, with a gentle fade.
- ⚡ **Acceleration:** a single press moves one step; hold the key and the step grows gradually (×2, ×4, ×8).
- 🛑 **Maximum volume:** a limit (50–90) the keys cannot go past, to protect your ears and speakers.
- 0️⃣ **Start from zero:** from mute or 0, the first "volume up" jumps to a value you choose (5–20) instead of 1.
- 🎼 **Presets:** *Night*, *Film* and *Music* (15, 40, 55 by default), from the menu or with ⌃⌥1/2/3. You can store the current volume in any preset.
- ⌨️ **Global shortcuts:** ⌃⌥↑ / ⌃⌥↓ for volume (also when held), ⌃⌥0 for mute, ⌃⌥1/2/3 for presets. They always work, even when the sound is not going to the monitor.
- 🖱️ **Scroll on the icon:** scroll the mouse wheel (or the trackpad) over the menu bar icon to change the volume.
- 🔄 **Follows the monitor's buttons:** if you change the volume with the monitor's own buttons, AlfredO notices within a few seconds.
- 🌙 **Restore on wake:** when the Mac or the monitor wakes up, AlfredO applies the last volume again.
- 🪟 **On-screen indicator with themes:** in the *On-screen indicator* menu choose between
  - **Hi-End:** black panel, exact value in large digits, gold bar with tick marks;
  - **VU meter:** cream analogue dial with a needle and a red zone;
  - **Classic:** similar to the macOS indicator, with the numeric value;
  - **Original macOS OSD:** the system indicator;
  - **None:** AlfredO shows nothing, leaving only the monitor's own OSD, if it has one.

  The indicator appears on the screen where the mouse pointer is. *Preview* shows it right away.
- ✋ **Movable indicator:** with *On-screen indicator → Move the indicator…* the indicator stays on screen with a dashed border: drag it wherever you like (for example away from the monitor's OSD) and double-click it, or choose *Done moving*. The position is remembered relative to the screen; *Default position* puts it back at the bottom centre.
- 🔢 **Volume in the menu bar:** if you turn it on, the current value appears next to the icon.
- 🎛️ **Slider in the menu:** you can also set the volume with the mouse from the menu bar.
- 🎧 **"Only when sound goes to the monitor"** (on by default): if the audio output is something else (the Mac's speakers, headphones, AirPods), the keys work as usual.
- 🚀 **Open at login:** from the menu.
- 🔄 **Reconnect monitor** (⌘R): useful after unplugging and plugging the cable back in.
- 💻 **Command line:** `--get` and `--set` to read and set the volume from Terminal or scripts.

> 🌐 **Language:** the app speaks **English** and **Italian** and follows your Mac's language. You can also choose a language just for AlfredO in *System Settings → General → Language & Region → Applications*.

<p align="center"><img src="assets/themes.png" width="760" alt="The indicator themes: Hi-End, VU meter, Classic"></p>

## Compatible monitors

AlfredO works with **any monitor that has speakers and supports DDC/CI** with the standard volume command (VCP `0x62`), from any brand: LG, Dell, Samsung, BenQ, ASUS, AOC, Philips, ViewSonic, Eizo… There is no closed list of models: the protocol is a VESA standard.

| Setup | Works? |
|-------|--------|
| Monitor with speakers and DDC/CI enabled | ✅ Yes |
| USB-C / Thunderbolt port on the Mac (also with USB-C→HDMI/DP adapters) | ✅ Yes |
| HDMI port on the M1 / M2 Mac mini | ✅ Yes (address `0xB7`, picked automatically) |
| HDMI port on MacBook Pro / Mac Studio / M2 Pro Mac mini and later | ✅ Usually yes |
| Monitor without speakers (audio from the jack or external speakers) | ⚠️ It depends: some adjust the headphone jack volume |
| **DisplayLink** docks or adapters | ❌ No: they do not pass DDC through |
| Most **TVs** | ❌ No: they usually do not support DDC (HDMI-CEC would be needed) |
| **Intel** Macs | ❌ Not yet |
| **Several monitors at once** | ⚠️ For now AlfredO controls the first one that answers |

**Tested:** LG 34WK95U (HDMI on an M1 Mac mini).

To check a monitor without starting the app:

```bash
./build/AlfredO.app/Contents/MacOS/AlfredO --get
```

If it answers `Volume: X / 100`, the monitor is compatible.

## Requirements

- A Mac with **Apple silicon** (M1, M2, M3, M4…). Intel Macs are not supported: they use a different API for DDC.
- macOS 14 Sonoma or later.
- A monitor with **DDC/CI enabled**: turn it on in the monitor's menu, under "DDC/CI" or similar. The monitor must also allow volume control over DDC (VCP code `0x62`).
- Xcode or the **Command Line Tools**, to build it (`xcode-select --install`).

## Building

```bash
cd AlfredO
./build.sh
```

The script compiles the app with `swiftc`, draws the icon (the moustache) and turns it into `AppIcon.icns` with `iconutil`, then creates the `build/AlfredO.app` bundle with its `Info.plist` and a local (ad-hoc) signature. No Xcode project is needed and there are no images to maintain by hand: the icon is generated from code.

## Installation and first launch

**Ready-made app:** download [AlfredO.zip](https://github.com/piratepxl/alfredo/releases/latest/download/AlfredO.zip) from the [releases](https://github.com/piratepxl/alfredo/releases/latest), unzip it and follow the steps below (no need to build it). The app is not signed with an Apple certificate: on first launch macOS blocks it, and you unblock it from **System Settings → Privacy & Security → Open Anyway** (or with `xattr -dr com.apple.quarantine /Applications/AlfredO.app`).

**From source:** build it with `./build.sh` as described above.

1. Move `AlfredO.app` to the **Applications** folder. "Open at login" only works reliably from there.
2. Open the app: the **AO with the moustache** icon appears in the menu bar.
3. macOS asks for the **Accessibility** permission (System Settings → Privacy & Security → Accessibility). Grant it: it is needed to catch the volume keys. The app notices on its own within a few seconds.
4. Quit any other app that controls the monitor's volume, otherwise they fight over the keys.

> ⚠️ Every time you rebuild, the ad-hoc signature changes and macOS may ask for the Accessibility permission again. If the keys stop working after a rebuild, remove the app from the Accessibility list and add it again.

## Command line

```bash
# Read the monitor's current volume
./build/AlfredO.app/Contents/MacOS/AlfredO --get
# → Volume: 81 / 100

# Set the volume to 50
./build/AlfredO.app/Contents/MacOS/AlfredO --set 50

# Read or write any VCP code (hexadecimal)
./build/AlfredO.app/Contents/MacOS/AlfredO --vcp 10        # brightness
./build/AlfredO.app/Contents/MacOS/AlfredO --vcp 62 30     # volume to 30
```

In command-line mode the app opens no interface and asks for no permissions.

---

## How it works

### 1. DDC/CI in short

**DDC/CI** (Display Data Channel / Command Interface) is a VESA standard that lets the computer talk to the monitor through the video cable, over an **I²C** channel. The commands are defined by the **MCCS** standard, which gives each setting a "VCP" code:

| VCP code | Setting |
|---------:|---------|
| `0x10` | Brightness |
| `0x12` | Contrast |
| `0x62` | **Audio volume** |
| `0x8D` | Mute (not every monitor supports it) |

The monitor answers at I²C address `0x37`; the computer uses `0x51` as its source address.

**Write packet** ("Set VCP Feature"):

```
0x84  0x03  <vcp>  <value_high>  <value_low>  <checksum>
```

**Read packet** ("Get VCP Feature"):

```
0x82  0x01  <vcp>  <checksum>
```

The **checksum** is the XOR of `0x6E` (that is `0x37 << 1`, the destination address), of `0x51` and of every byte of the packet.

The **reply** to a read is 11–12 bytes long:

```
6E 88 02 <result> <vcp> <type> <max_hi> <max_lo> <cur_hi> <cur_lo> <checksum>
```

A real example from our LG, for the volume: `6E 88 02 00 62 00 00 64 00 51 …`, meaning maximum `0x64` = 100 and current value `0x51` = 81.

### 2. DDC on Apple silicon: `IOAVService`

On Apple silicon Macs the old `IOFramebuffer`/`IOI2C` framework no longer exists. DDC goes through a few **private** IOKit functions, which the app declares with `@_silgen_name`:

```swift
IOAVServiceCreateWithService(allocator, io_service_t) -> IOAVService
IOAVServiceWriteI2C(service, chipAddress, dataAddress, buffer, size) -> IOReturn
IOAVServiceReadI2C (service, chipAddress, dataAddress, buffer, size) -> IOReturn
```

The service is found by looking in the IOKit registry for `DCPAVServiceProxy` objects with the property `Location = "External"`.

### 3. The M1 Mac mini HDMI port and the `0xB7` fix

On the **M1 Mac mini** (and the base M2 Mac mini), the HDMI port does not come straight from the chip: it goes through a **DisplayPort→HDMI converter** (MegaChips **MCDP29xx**, which shows up in the IOKit registry as `AppleDCPMCDP29XX`).

With the standard address `0x37`:

- writes are accepted (`kIOReturnSuccess`) but **the monitor does not change anything**;
- reads always return the same repeating pattern: `6E 80 BE 6E 80 BE …`. Formally it is a DDC "null message", but it comes from the converter, not from the monitor.

This is why the M1 Mac mini's HDMI port is often described as "not supporting DDC".

**The fix:** use **`0xB7`** as the chip address instead of `0x37`, that is the same address with **bit 7 set**. The converter then really forwards the I²C transaction to the monitor, which answers correctly:

```
vcp 0x62 → 6E 88 02 00 62 00 00 64 00 51   (volume 81/100) ✅
```

We checked both writing and reading back: set 50, read 50; set 81, read 81.

The app tries both addresses automatically: first `0x37`, which works on USB-C/Thunderbolt ports and on other Macs, then `0xB7`. It picks the first one the monitor answers on, and remembers it for the next launch. If neither answers a read, the app switches to **write-only** mode: 0–100 scale, starting from the last saved volume.

### 4. Catching the volume keys

Media keys are not normal keyboard events: they arrive as **`NSSystemDefined`** events (type 14, subtype 8). The app installs a session-level **`CGEventTap`**, which is why it needs the Accessibility permission. From each event it reads:

```
keyCode  = (data1 & 0xFFFF0000) >> 16   // 0 = volume up, 1 = volume down, 7 = mute
keyDown  = ((data1 & 0xFF00) >> 8) == 0x0A
```

When the app handles a key it returns `nil`, so the event never reaches macOS and the "volume not available" symbol does not appear. If the system disables the tap (`tapDisabledByTimeout`), the app turns it back on by itself.

### 5. Knowing whether the sound goes to the monitor

Through CoreAudio the app reads the **default output device** and its **transport type** (`kAudioDevicePropertyTransportType`). It only catches the keys when the transport is `kAudioDeviceTransportTypeHDMI` or `kAudioDeviceTransportTypeDisplayPort`.

### 6. Performance

Each DDC transaction takes tens of milliseconds, so writes run on a **serial background queue**. When you hold a key the value in memory updates at once, while older pending writes are cancelled: only the latest value reaches the monitor. Each write is sent **twice**, because some monitors drop the first packet.

---

## Project layout

```
AlfredO/
├── main.swift                 # the app: DDC, menu, event tap, CLI
├── HUD.swift                  # on-screen indicator: themes, macOS OSD
├── Extras.swift               # volume preferences and global ⌃⌥ shortcuts
├── Mustache.swift             # the moustache and the AO + moustache mark (menu bar, indicator, icon)
├── tools/make_icon/main.swift # builds the app icon from the moustache
├── tools/make_logo/main.swift # builds the logo (light, dark and panel versions)
├── tools/make_banner/main.swift # builds the cover, GitHub preview and website image (it/en)
└── build.sh                   # builds the app, generates AppIcon.icns, ad-hoc signature
assets/
├── icon.png                   # app icon
├── logo-light.png             # logo for light backgrounds
├── logo-dark.png              # logo for dark backgrounds
├── logo-panel.png             # logo on a black panel (social, slides)
├── banner.png / banner-en.png # README cover, Italian / English (2560×1280)
├── social-preview.png / social-preview-en.png # GitHub social preview (1280×640)
└── site-card.png              # portrait image for the website card (1200×1440)
```

The parts of the code:

| Part | Contents |
|------|----------|
| `IOAVService private API` | `@_silgen_name` declarations of the IOKit functions |
| `DDC` | Finding the monitor, VCP read/write, checksum, `0x37`/`0xB7` fallback |
| `CoreAudio` | `defaultOutputIsDisplay()` |
| `HUD.swift` | `VolumeHUD` and `HUDView`: Hi-End, VU meter and Classic themes; `NativeOSD` for the macOS OSD |
| `AppDelegate` | Menu bar menu, slider, preferences, event tap, key handling |
| CLI mode | `--get` / `--set <value>` / `--vcp <code> [value]` |

## Saved preferences

They are stored in `UserDefaults` (domain `it.piratepixel.alfredo`):

| Key | Meaning |
|-----|---------|
| `onlyDisplay` | Catch the keys only when the sound goes to the monitor (default `true`) |
| `lastVolume` | Last volume set, used in write-only mode |
| `hudPosX`, `hudPosY` | Indicator position (centre, relative to the screen 0…1) |
| `ddcChip` | DDC address that worked (55 = `0x37`, 183 = `0xB7`), tried first at launch |
| `volumeStep` | Volume key step (1, 2, 3, 5; 0 = macOS standard) |
| `indicatorStyle` | Indicator: `hiEnd`, `vu`, `classic`, `macOS`, `none` |
| `showValueInMenuBar` | Show the volume value next to the icon |
| `maxLimit` | Maximum volume (0 = no limit) |
| `resumeFromZero` | Value to start from at zero (0 = off) |
| `presets` | The three presets `[Night, Film, Music]` |
| `acceleration`, `softMute`, `syncWithMonitor`, `restoreOnWake`, `scrollWheel`, `hotKeys` | Switches in the *Behaviour* menu (all on by default) |

## Troubleshooting

| Problem | What to do |
|---------|------------|
| The menu says "No DDC monitor found" | AlfredO keeps trying for a few minutes and reconnects when a monitor is turned on or plugged in. If that is not enough: enable **DDC/CI** in the monitor's menu and use **Reconnect monitor**; try `--get` in Terminal. |
| The menu says the Accessibility permission is needed | System Settings → Privacy & Security → Accessibility → enable AlfredO. |
| The keys do nothing after a rebuild | Remove and re-add the app in the Accessibility list (the ad-hoc signature changed). |
| The keys change the Mac's volume instead of the monitor's | Check that the audio output is the monitor, or turn off "Only when sound goes to the monitor". |
| The volume jumps back and forth | Another monitor control app is handling the same keys: quit it. |

## Known limitations

- **Apple silicon** Macs only.
- It uses **private** IOKit APIs (`IOAVService*`) and, for the original OSD, the private `OSD.framework`: it cannot go on the Mac App Store and a future macOS update could break it.
- It controls **one external monitor**: the first one that answers.
- The monitor's own OSD (for example the LG one) appears on every DDC volume change and cannot be turned off: the monitor ignores the standard `0xCA` command.
- Mute is done in software: it sets the volume to 0 instead of using VCP `0x8D`, which many monitors do not support.
- No Developer ID signature: macOS may warn you when you open a downloaded copy.

## Ideas for the future

- Brightness with the F1/F2 keys (VCP `0x10`)
- Switching the monitor's input (VCP `0x60`)
- Support for several monitors
- Developer ID signing and notarisation
- Support for Intel Macs (through `IOFramebuffer` / `IOI2CSendRequest`)

## References

- VESA **MCCS** (Monitor Control Command Set) and **DDC/CI**, the VCP code specifications
- [m1ddc](https://github.com/waydabber/m1ddc): command-line tool for DDC on Apple silicon
- [MonitorControl](https://github.com/MonitorControl/MonitorControl): open-source app for controlling external monitors

## Licence

Released under the **MIT** licence: see the [LICENSE](LICENSE) file.
