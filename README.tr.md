# Enyxma Shell

> **Dil:** [English](./README.md) | **Türkçe**

Hyprland için Quickshell ve Qt 6 QML ile yazılmış Solid ve Glass yüzey profilli masaüstü kabuğu.

## Kurulum

### NixOS Flake

Tüm çalışma zamanı ikilileri ve yazı tipleri paketle birlikte gelir. `flake.nix` girdisi:

```nix
inputs.enyxma-shell.url = "git+https://codeberg.org/enyxma/shell";
```

NixOS modülü:

```nix
imports = [ inputs.enyxma-shell.nixosModules.default ];
enyxma.shell.enable = true;
```

Home Manager modülü:

```nix
imports = [ inputs.enyxma-shell.homeManagerModules.default ];
enyxma.shell.enable = true;
```

### Diğer Linux Dağıtımları

Enyxma Shell durum verilerini `~/.config/enyxma/` ve `~/.local/share/enyxma-shell/` dizinlerinde tutar. Matugen tema senkronu çalıştığında `enyxma-theme-apply` ayrıca Hyprland, GTK, Kitty, Foot, Starship, btop, Yazi ve `hyprlock` için sembolik bağ korumalı tema dosyaları yazar (Nix yönetimindeki bağlantıları asla ezmez). Not: çalışma alanı ve kuşbakışı eylemleri şu an `hyprland-lua` (`hl.dsp.*`) kullanan Hyprland 0.56+ ortamını hedefler.

```bash
git clone --depth 1 https://codeberg.org/enyxma/shell ~/.config/quickshell/enyxma && \
  ~/.config/quickshell/enyxma/scripts/install.sh && \
  enyxma-shell
```

`scripts/install.sh` hiçbir dağıtım paket yöneticisine dokunmaz; önce `scripts/doctor.sh` çalıştırır, `bin/enyxma-*` araçlarını `$PREFIX/bin` (varsayılan `~/.local/bin`) altına bağlar ve ilk temayı güvenle hazırlar.

## Özellikler

- **Uyarlanabilir Tema Motoru ve Arayüz Ölçeği:** Birbirinden bağımsız **Solid** (mat koyu yüzey, `0 px` keskin köşe, kenara yaslı çubuk) ve **Glass** (yarı saydam cam yüzey, yumuşak köşe, yüzen çubuk) yüzey profilleri; 10 seçkin renk paleti veya duvar kağıdından canlı Matugen renk senkronu ve monitör ölçeğini değiştirmeden yalnızca kabuk yazı/ikonlarını ayarlayan merkezi **Arayüz Ölçeği** (`%90 / %100 / %115 / %125`).
- **Ayarlar — `SUPER + I`:** Sistem Özeti, Görünüm, Üst Çubuk, Eklentiler, Ekran ve Giriş, Güç ve Bildirim, Sistem (kök yetkisiz NVMe SMART, termal, disk doluluğu ve başarısız systemd servis gözetmeni, canlı `enyxma doctor` sağlık ızgarası, flake girdi tablosu, `nvd` paket farklarıyla NixOS Zaman Makinesi ve 4 adımlı Hoş Geldin Sihirbazı) sekmeleri. Ayarlar `~/.config/enyxma/settings.json` (`schemaVersion: 2`) dosyasında tutulur ve `hyprctl eval` ile yeniden başlatmadan uygulanır.
- **Çalışma Alanı Kuşbakışı — `SUPER + Tab`:** Kapalıyken 0 MB tüketen, donanım `ScreencopyView` pencere önizlemeli, çalışma alanları arası sürükle-bırak pencere taşımalı, klavye gezintili (`Tab`/oklar/`1..9`) ve orta tık kapatmalı çalışma alanı genel görünümü.
- **Enyxma Island Kokpit:** İsteğe bağlı yerleşik modül (`LazyLoader`, kapalıyken 0 MB) — üst ortadan aşağı açılan morf çentik, canlı etkinlik şeritleri (medya + 8 bant CAVA + aktif Pomodoro/Kronometre + aktif Sahne rozeti), ses ve parlaklık için canlı donanım OSD morfu, akıllı bildirim düşüşü, etiketli tek tık **Çevir** ve **Lens** komuta hapları, gerçek Donanım Kontrol Kokpiti (canlı ses/DDC parlaklık kaydırıcıları, güç profilleri, Sessiz, Gece Işığı, Uyanık, Kayıt), alt Sahne Modu şeridi ve 5 canlı kokpit sekmesi (`Kokpit`, 24 bantlı PipeWire CAVA ile `Medya`, `Sayaç`/Kronometre, `#HEX` renk kutulu `Pano` ve `Takvim`).
- **Enyxma Sahne Modları — `SUPER + G` / `SUPER + ALT + G`:** Tek tıkla tüm masaüstü davranışını yöneten sahne motoru (**Çalışma · Oyun · Odak · Sinema**) — Hyprland düşük gecikme/VRR/karartma, `powerprofilesctl`, Rahatsız Etme, `hypridle` Uyanık Tut ve Pomodoro entegrasyonu; Çalışma moduna dönünce eski ayarları otomatik geri yükler.
- **Enyxma Lens ve Ekran Çevirisi — `SUPER + SHIFT + O` / `SUPER + ALT + T`:** `enyxma-shot` içine gömülü ekran zekâsı — RapidOCR `PP-OCRv6` ONNX sahne metni okuma, tek adımda ekran çevirisi (hızlı çevrimiçi çeviri ve yerel Ollama AI açıklama), `zbarimg` ile QR/barkod çözme ve 5 renkli palet çıkarma (`HEX`/`RGB`/`HSL`).
- **Enyxma Kit — `SUPER + K`:** Gecikmeli yüklenen kısayol tarayıcısı, favorili komut defteri ve parola, UUID v4, JSON, Base64/URL, renk/`chmod` çevrimdışı araçları.
- **Masaüstü Panelleri:** Sistem/GPU/NVMe telemetrisi, PipeWire ses mikseri, Wi-Fi QR paylaşımlı NetworkManager, BlueZ Bluetooth, Takvim ve Hava Durumu, Bildirim Merkezi, satır içi hesap makineli OmniLauncher, favorili/paletli Duvar Kağıdı Seçici ve masaüstü sağ tık menüsü.
- **Yerel Eklentiler:** `~/.config/enyxma/plugins/<ad>/` içine `manifest.json` ve `Main.qml` bırakıp Ayarlar -> Sistem altından açabilirsiniz.
- **Uygulama İzolasyonu:** `enyxma-launch` uygulamaları `uwsm app` veya `systemd-run --user --scope` altında başlatır; kabuk yeniden başlasa da açık pencereler kapanmaz.

## Bağımlılıklar

| Araç / Yazı Tipi | Düzey | Eksikse ne olur |
| :--- | :--- | :--- |
| `quickshell` | Zorunlu | Kabuk hiç başlamaz |
| `hyprctl` | Zorunlu | Çalışma alanları ve ekran ayarları çalışmaz |
| `wl-copy` | Zorunlu | Kopyalama düğmeleri çalışmaz |
| `matugen` | Zorunlu | Duvar kağıdı paleti varsayılan renklere düşer |
| `JetBrainsMono Nerd Font`, `Inter`, `Orbitron` | Önerilen | Simgeler veya başlıklar sistem fontuna düşer |
| `wpctl` | İsteğe bağlı | Ses mikseri boş kalır |
| `nmcli`, `qrencode` | İsteğe bağlı | Ağ paneli veya Wi-Fi QR çalışmaz |
| `bluetoothctl` | İsteğe bağlı | Bluetooth paneli boş kalır |
| `hyprsunset`, `hypridle`, `brightnessctl` | İsteğe bağlı | Gece Işığı, kilit süresi veya parlaklık kaydırıcısı işlemez |
| `cliphist`, `notify-send`, `yt-dlp` | İsteğe bağlı | Pano geçmişi, bildirimler veya medya indirici devre dışı kalır |
| `python3` + `rapidocr`, `zbarimg` | İsteğe bağlı | Çevrimdışı Enyxma Lens OCR ve QR okuma devre dışı kalır (Nix flake ile gelir) |
| `cava` | İsteğe bağlı | Enyxma Island içindeki 24 bantlı canlı PipeWire ses spektrumu devre dışı kalır (Nix flake ile gelir) |
| `enyxma-record` | İsteğe bağlı | Üst çubuktaki kayıt kapsülü gizlenir |

## Yerel Eklenti Manifesti

```json
{
  "id": "ornek-eklenti",
  "name": "Örnek Widget",
  "description": "Kısa açıklama",
  "slot": "bar",
  "entry": "Main.qml"
}
```

## Geliştirme

```bash
just doctor                # Salt-okunur bağımlılık denetimi
nix develop -c just verify # Statik kontroller ve qmllint
nix develop -c just run    # Yerel dizinden çalıştır
```

## Lisans

GPL-3.0-or-later — [LICENSE](./LICENSE)
