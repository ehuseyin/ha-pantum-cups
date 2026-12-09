# Changelog

## 1.0.2

- Fix: after a Home Assistant restart the sensors showed no value for up to 5 minutes; they are now sent again within 10 seconds.

## 1.0.1

- Fix: saving the options failed with "expected a URL" (empty optional `driver_url` / `ppd` in the defaults).

## 1.0.0

- First public version.
- Installs Pantum's official Linux driver from `/share/pantum` (or `driver_url`) on start; every x86-64 filter runs
  through `qemu-user` on ARM.
- Finds Pantum printers on USB by themselves and creates a shared queue per printer (model detected from USB).
- AirPrint / Bonjour announcement.
- Home Assistant sensors: power, status, queue, pages today, pages total, last print (English or Turkish names).
