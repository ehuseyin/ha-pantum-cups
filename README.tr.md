# Home Assistant için Pantum Yazıcı (CUPS)

[🇬🇧 English](README.md)

[![Depoyu Home Assistant'a ekle](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fehuseyin%2Fha-pantum-cups)

**USB ile bağlı Pantum yazıcıyı** evdeki herkesin kullanabileceği bir **ağ yazıcısına** çeviren Home Assistant OS
eklentisi (uygulaması). Pantum'un sürücüsü olmayan **Raspberry Pi** gibi ARM kartlarda da çalışır.

- **Windows, macOS, Linux, iPhone / iPad (AirPrint) ve Android**'den yazdırma.
- Pantum'un resmî Linux sürücüsünü kullanır; ARM'da sürücünün x86-64 parçaları `qemu-user` ile çalışır.
- Yazıcıyı kendisi bulur; yazıcı sonradan açılsa da.
- Yazıcıyı Home Assistant'ta gösterir: **açık / kapalı, durum, kuyruk, bugün basılan, toplam basılan, son yazdırma**.

> Raspberry Pi 5 (Home Assistant OS) ve **Pantum P2500** ile denendi: Windows ve iPhone'dan (AirPrint) yazdırıyor.
> Sürücü paketi başka birçok Pantum modelini de içeriyor; aynı şekilde çalışmaları beklenir ama denenmedi.
> Sonuçlarınızı [Issues](https://github.com/ehuseyin/ha-pantum-cups/issues) bölümünde paylaşabilirsiniz.

## Sürücü depoda yok

Pantum'un sürücüsü telif hakkıyla korunuyor ("All rights reserved"), bu yüzden burada dağıtılamıyor. Sürücüyü bir
kez Pantum'un sitesinden indirip bir klasöre koyarsınız; eklenti her açılışta oradan kurar.

## Kurulum

1. **Depoyu ekleyin**: yukarıdaki düğmeye basın ya da *Ayarlar → Uygulamalar (Eklentiler) → Mağaza → ⋮ → Depolar*
   bölümüne `https://github.com/ehuseyin/ha-pantum-cups` adresini ekleyin.
2. **Sürücüyü indirin**: [Pantum'un sitesinde](https://global.pantum.com/) *Destek → Sürücü indirme*'den
   modelinizi seçip **Linux** sürücüsünü indirin (`.zip`, ör. `Pantum_Linux_Driver_V1_1_186.zip`).
3. **`.zip`'i `/share/pantum/` klasörüne koyun** (klasörü oluşturun). İki yol:
   - **Samba share** uygulamasıyla: `share` klasörünü açın, `pantum` klasörü oluşturup zip'i içine kopyalayın;
   - **File editor** + **Terminal & SSH** ile: zip'i File editor ile yükleyin (`/homeassistant` içine düşer),
     sonra Terminal'de:
     ```sh
     mkdir -p /share/pantum && mv /homeassistant/Pantum*.zip /share/pantum/
     ```
4. Mağazadan **Pantum Printer (CUPS)**'ı kurun (eklenti cihazınızda derlenir: Raspberry Pi'de 5–10 dakika),
   **Başlat**'a basın ve **Günlük** sekmesine bakın. Şunları görmelisiniz:
   ```
   [pantum] driver installed: 337 printer models, 21 filters
   [pantum] printer ready: Pantum_P2500 (Pantum P2500 Series.ppd) - usb://Pantum/P2500%20series?serial=...
   ```

Ayrıntılar, seçenekler, sensörler ve sorun giderme: [DOCS.md](pantum_cups/DOCS.md) (eklentinin
*Belgeler* sekmesinde de var).

## Yazdırma

| Cihaz | Nasıl |
|---|---|
| iPhone / iPad | *Paylaş → Yazdır*: yazıcı kendiliğinden çıkar (AirPrint) |
| macOS / Android | kendiliğinden çıkar |
| Windows | *Yazıcı ekle → İstediğim yazıcı listede yok → Paylaşılan bir yazıcıyı adla seç* → `http://<HA-IP>:631/printers/Pantum_P2500` |
| Linux | kendiliğinden çıkar ya da `ipp://<HA-IP>:631/printers/Pantum_P2500` |

Kuyruk adı `Pantum_` + model (`Pantum_P2500`, `Pantum_M6500` …); günlükte yazar.

## Lisans

Eklenti (bu depo) MIT lisanslıdır, bkz. [LICENSE](LICENSE). Pantum sürücüsü Zhuhai Pantum Electronics Co., Ltd.'ye
aittir ve bu deponun parçası değildir. Pantum, sahibinin ticari markasıdır; bu proje Pantum ile bağlantılı değildir.
