# Changelog

## 1.0.5

- AirPrint is announced as plain IPP (no TLS): some iPhones refused the add-on's self-signed certificate and could not print at all,
  others warned that the printer's identity had changed. The printer is reachable from the local network only, as before.
  AirPrint artık şifresiz (TLS'siz) duyuruluyor: bazı iPhone'lar eklentinin kendi sertifikasını reddedip hiç yazdıramıyordu.
- The printer is called "Pantum P2500" instead of "Pantum P2500 series", and iPhones show the host as "pantum" instead of the container name.
  Yazıcının adı "Pantum P2500"; iPhone'da altında kapsayıcı adı yerine "pantum" yazıyor.

## 1.0.4

- The printer keeps its identity (TLS certificate, queue and UUID) across add-on updates and restarts: they are now stored in `/data`.
  Before, every update created a new certificate and iPhones warned that the printer's identity had changed (AirPrint could fail until confirmed).
  After updating to 1.0.4 you may see the warning one last time.
  Yazıcı kimliği (sertifika, kuyruk, UUID) artık `/data`'da saklanıyor; güncellemeden sonra iPhone "kimliği değişti" uyarısı vermiyor. 1.0.4'e geçerken uyarı son bir kez çıkabilir.

## 1.0.3

- The add-on no longer asks CUPS for USB devices every 30 seconds (one "CUPS-Get-Devices" log line each time):
  it watches `/sys` for a Pantum USB device and only asks CUPS when that changes.
  Eklenti artık 30 saniyede bir CUPS'a USB cihazlarını sormuyor (her seferinde bir "CUPS-Get-Devices" günlük satırı);
  `/sys`'te Pantum USB cihazına bakıyor, yalnız değişince CUPS'a soruyor.
- Short jobs that finish between two checks now also show up as "Printing" in the history (for one round, 10 s).
  İki kontrol arasında biten kısa işler de geçmişte bir tur (10 sn) "Yazdırıyor" olarak görünüyor.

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
