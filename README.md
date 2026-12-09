# Pantum Printer (CUPS) for Home Assistant

[🇹🇷 Türkçe](README.tr.md)

[![Add repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fehuseyin%2Fha-pantum-cups)

A Home Assistant OS add-on (app) that turns a **USB Pantum printer** into a **network printer** for the whole
house, also on ARM boards such as the **Raspberry Pi**, for which Pantum publishes no driver.

- Print from **Windows, macOS, Linux, iPhone / iPad (AirPrint) and Android**.
- Runs Pantum's official Linux driver; on ARM its x86-64 parts run through `qemu-user`.
- Finds the printer by itself, also when it is switched on later.
- Shows the printer in Home Assistant: **on / off, status, queue, pages today, pages total, last print**.

> Tested on a Raspberry Pi 5 (Home Assistant OS) with a **Pantum P2500**: Windows and iPhone (AirPrint) print.
> The driver package covers many other Pantum models; they should work the same way but are untested.
> Reports are welcome in [Issues](https://github.com/ehuseyin/ha-pantum-cups/issues).

## The driver is not included

Pantum's driver is copyrighted ("All rights reserved"), so it cannot be shipped here. You download it once from
Pantum's website and put it in a folder; the add-on installs it on every start.

## Installation

1. **Add the repository**: click the button above, or go to *Settings → Apps (Add-ons) → Store → ⋮ →
   Repositories* and add `https://github.com/ehuseyin/ha-pantum-cups`.
2. **Download the driver**: on [Pantum's website](https://global.pantum.com/) open *Support → Driver
   download*, pick your model and download the **Linux** driver (a `.zip`, for example
   `Pantum_Linux_Driver_V1_1_186.zip`).
3. **Put the `.zip` into `/share/pantum/`** (create the folder). Either:
   - with the **Samba share** app: open the `share` folder, create `pantum`, copy the zip into it; or
   - with **File editor** + **Terminal & SSH**: upload the zip with File editor (it lands in `/homeassistant`),
     then run in Terminal:
     ```sh
     mkdir -p /share/pantum && mv /homeassistant/Pantum*.zip /share/pantum/
     ```
4. Install **Pantum Printer (CUPS)** from the store (the image is built on your device: 5–10 minutes on a
   Raspberry Pi), then **Start** it and look at the **Log** tab. You should see:
   ```
   [pantum] driver installed: 337 printer models, 21 filters
   [pantum] printer ready: Pantum_P2500 (Pantum P2500 Series.ppd) - usb://Pantum/P2500%20series?serial=...
   ```

Details, options, sensors and troubleshooting: [DOCS.md](pantum_cups/DOCS.md) (also in the add-on's
*Documentation* tab).

## Printing

| Device | How |
|---|---|
| iPhone / iPad | *Share → Print*: the printer appears by itself (AirPrint) |
| macOS / Android | appears by itself |
| Windows | *Add a printer → The printer that I want isn't listed → Select a shared printer by name* → `http://<HA-IP>:631/printers/Pantum_P2500` |
| Linux | appears by itself, or `ipp://<HA-IP>:631/printers/Pantum_P2500` |

The queue name is `Pantum_` + the model (`Pantum_P2500`, `Pantum_M6500`, …); the log shows it.

## License

The add-on (this repository) is MIT licensed, see [LICENSE](LICENSE). The Pantum driver belongs to Zhuhai
Pantum Electronics Co., Ltd. and is not part of this repository. Pantum is a trademark of its owner; this project
is not affiliated with Pantum.
