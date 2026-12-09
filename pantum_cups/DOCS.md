# Pantum Printer (CUPS)

[English](#english) · [Türkçe](#türkçe)

## English

Shares a USB Pantum printer on your network with CUPS, announces it for AirPrint / Bonjour and shows it in
Home Assistant. Pantum's Linux driver is x86-64 only; on ARM (Raspberry Pi) its programs run through `qemu-user`.

### 1. Driver

The driver is not included (Pantum's copyright). Download the **Linux** driver for your model from
[Pantum's website](https://global.pantum.com/) and put the `.zip` (or the `pantum_*_amd64.deb` inside it) into
**`/share/pantum/`**:

- **Samba share** app: `share` folder → create `pantum` → copy the zip;
- or **File editor** (upload, lands in `/homeassistant`) + **Terminal & SSH**:
  `mkdir -p /share/pantum && mv /homeassistant/Pantum*.zip /share/pantum/`

The newest driver in the folder is used. Alternatively set `driver_url` to a direct download link; it is
downloaded once and kept.

### 2. Options

| Option | Default | Meaning |
|---|---|---|
| `driver_path` | `/share/pantum` | Folder with the driver `.zip` / `.deb` |
| `driver_url` | empty | Direct link to the driver, used only when the folder has none |
| `paper_size` | `A4` | Default paper size (A4, Letter, Legal, A5) |
| `airprint` | `true` | Announce the printer on the network (AirPrint, Mac, Android) |
| `ppd` | empty | Model file, only if your model is not detected (the log lists the files) |
| `language` | `en` | Language of the Home Assistant sensor names and states (`en` / `tr`) |

### 3. Printing

The add-on creates a shared queue `Pantum_<model>` (for example `Pantum_P2500`) as soon as the printer
appears on USB, also when it is switched on later.

- **iPhone / iPad / Mac / Android**: the printer appears by itself.
- **Windows**: *Add a printer → The printer that I want isn't listed → Select a shared printer by name* →
  `http://<HA-IP>:631/printers/Pantum_P2500`
- **Web interface** (queue, jobs, test page): `http://<HA-IP>:631`

Anyone on the local network can print and use the web interface; nothing is exposed to the internet.
Do not forward port 631 on your router.

### 4. Home Assistant sensors

Updated every 10 seconds (`<q>` = queue name in lower case, for example `pantum_p2500`):

| Entity | Meaning |
|---|---|
| `binary_sensor.<q>_power` | Printer switched on (seen on USB) |
| `sensor.<q>_status` | Idle / Printing / Stopped / Off |
| `sensor.<q>_queue` | Jobs waiting |
| `sensor.<q>_pages_today` | Pages printed today |
| `sensor.<q>_pages_total` | Pages printed since the add-on was installed |
| `sensor.<q>_last_print` | Time of the last finished job |

Pages are counted by CUPS from the driver's page reports (copies included); a paper jam or a cancelled job can
make the number differ from the printer's own counter. Toner level is not available: Pantum's driver does not
read it. The sensors are created by the add-on, so they cannot be renamed in the UI and briefly show as
unavailable after a Home Assistant restart until the next update.

### 5. Troubleshooting

| Log line | What to do |
|---|---|
| `Pantum driver not found in /share/pantum` | Put the driver zip there (step 1) and restart the add-on |
| `no Pantum printer on USB yet` | Switch the printer on / check the cable; it is picked up within 30 s |
| `no PPD found for "<model>"` | Set the `ppd` option to one of the listed files and restart |
| `CreateProfile failed: ...ColorManager...` | Harmless (no colour management service) |

Building fails with `dpkg: not found`: you are running an old copy; the Dockerfile must start with
`FROM debian:bookworm-slim`.

---

## Türkçe

USB ile bağlı Pantum yazıcıyı CUPS ile ağda paylaşır, AirPrint / Bonjour ile duyurur ve Home Assistant'ta gösterir.
Pantum'un Linux sürücüsü yalnız x86-64 içindir; ARM'da (Raspberry Pi) programları `qemu-user` ile çalışır.

### 1. Sürücü

Sürücü pakette yok (Pantum'un telif hakkı). Modelinizin **Linux** sürücüsünü
[Pantum'un sitesinden](https://global.pantum.com/) indirin ve `.zip`'i (ya da içindeki `pantum_*_amd64.deb`'i)
**`/share/pantum/`** klasörüne koyun:

- **Samba share** uygulaması: `share` klasörü → `pantum` klasörü oluştur → zip'i kopyala;
- ya da **File editor** (yükle; `/homeassistant` içine düşer) + **Terminal & SSH**:
  `mkdir -p /share/pantum && mv /homeassistant/Pantum*.zip /share/pantum/`

Klasördeki en yeni sürücü kullanılır. İsterseniz `driver_url` seçeneğine doğrudan indirme bağlantısını da
yazabilirsiniz; bir kez indirilip saklanır.

### 2. Seçenekler

| Seçenek | Varsayılan | Anlamı |
|---|---|---|
| `driver_path` | `/share/pantum` | Sürücü `.zip` / `.deb` klasörü |
| `driver_url` | boş | Sürücünün doğrudan bağlantısı; yalnız klasörde sürücü yoksa |
| `paper_size` | `A4` | Varsayılan kâğıt (A4, Letter, Legal, A5) |
| `airprint` | `true` | Yazıcıyı ağda duyur (AirPrint, Mac, Android) |
| `ppd` | boş | Model dosyası; yalnız modeliniz tanınmazsa (günlük dosyaları listeler) |
| `language` | `en` | Home Assistant sensör adları ve durumlarının dili (`en` / `tr`) |

### 3. Yazdırma

Yazıcı USB'de görünür görünmez `Pantum_<model>` (ör. `Pantum_P2500`) adlı paylaşılan bir kuyruk kurulur;
yazıcı sonradan açılsa da.

- **iPhone / iPad / Mac / Android**: yazıcı kendiliğinden çıkar.
- **Windows**: *Yazıcı ekle → İstediğim yazıcı listede yok → Paylaşılan bir yazıcıyı adla seç* →
  `http://<HA-IP>:631/printers/Pantum_P2500`
- **Web arayüzü** (kuyruk, işler, deneme sayfası): `http://<HA-IP>:631`

Yerel ağdaki herkes yazdırabilir ve web arayüzünü kullanabilir; internete açık değildir. Modeminizde 631
numaralı bağlantı noktasını dışarı açmayın.

### 4. Home Assistant sensörleri

10 saniyede bir güncellenir (`<q>` = küçük harfle kuyruk adı, ör. `pantum_p2500`). Türkçe adlar için
`language: tr` seçin.

| Varlık | Anlamı |
|---|---|
| `binary_sensor.<q>_power` | Yazıcı açık (USB'de görünüyor) |
| `sensor.<q>_status` | Hazır / Yazdırıyor / Durdu / Kapalı |
| `sensor.<q>_queue` | Bekleyen iş sayısı |
| `sensor.<q>_pages_today` | Bugün basılan sayfa |
| `sensor.<q>_pages_total` | Eklenti kurulduğundan beri basılan sayfa |
| `sensor.<q>_last_print` | Son biten işin zamanı |

Sayfaları CUPS, sürücünün bildirdiği sayfalardan sayar (kopyalar dahil); kâğıt sıkışması ya da iptal edilen iş
yazıcının kendi sayacından farklı sonuç verebilir. Toner seviyesi yok: Pantum'un sürücüsü bunu okumuyor.
Sensörleri eklenti oluşturduğu için arayüzden yeniden adlandırılamazlar; Home Assistant yeniden başlayınca
bir sonraki güncellemeye kadar kısa süre "kullanılamıyor" görünürler.

### 5. Sorun giderme

| Günlük satırı | Ne yapmalı |
|---|---|
| `Pantum driver not found in /share/pantum` | Sürücü zip'ini oraya koyun (adım 1), eklentiyi yeniden başlatın |
| `no Pantum printer on USB yet` | Yazıcıyı açın / kabloyu kontrol edin; 30 sn içinde bulunur |
| `no PPD found for "<model>"` | `ppd` seçeneğine listelenen dosyalardan birini yazıp yeniden başlatın |
| `CreateProfile failed: ...ColorManager...` | Zararsız (renk yönetimi servisi yok) |

Derleme `dpkg: not found` hatası verirse eski bir kopya kullanıyorsunuz; Dockerfile `FROM debian:bookworm-slim`
ile başlamalı.
