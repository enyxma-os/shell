# Enyxma Shell (`v0.3.1`)

> **Dil / Language:** [English](./README.md) | **Türkçe**

Enyxma OS için Quickshell ve Qt 6 / QML tabanlı, olay-güdümlü, çift temalı ve yerel eklenti destekli yeni nesil masaüstü kabuğu.

---

## 🌟 Öne Çıkan Özellikler

- **Çift Tema Mimarisi:**
  - **Gotham 2.0:** Sıfır yuvarlak köşeli, keskin taktiksel düzen; 3 seçilebilir alt palet (`KEHRİBAR`, `NOİR`, `ARKHAM`) ve üst çubukta 4+ tıklanabilir çalışma alanı.
  - **Dinamik Matugen:** Seçilen duvar kağıdından anlık renk çıkarımı ile canlı Hyprland kenarlık, GTK, Kitty, Foot, Starship, btop, Yazi ve `hyprlock` senkronizasyonu.
- **Enyxma Ayarlar 2.0 — `SUPER + I`:**
  - **7 Kategori:** Genel Bakış, Görünüm, Üst Çubuk, Ekran, Klavye ve Fare, NixOS ve Bakım, Sistem.
  - **Canlı Kontrol:** Genel arama, tek tıkla Geri Al bildirimi, `hyprctl eval` ile anlık pencere geometrisi, çözünürlük / Hz / ölçek / VRR / Tam Ekran Otomatik HDR, Düşük Güç Modu, Gece Işığı Kelvin kontrolü, otomatik `hypridle` kilit / DPMS / uyku yönetimi, evrensel NixOS / Linux bakım komutları ve `~/.config/enyxma/settings.json` kalıcılığı.
- **Enyxma Kit — `SUPER + K`:**
  - Gecikmeli yüklenen geliştirici ve masaüstü araç kutusu; canlı `binds.lua` kısayol tarayıcısı, favorilenebilir ve kopyalanabilir komut defteri ile 5 saf JS çevrimdışı araç (Parola, UUID v4, JSON Biçimleyici, Base64/URL, Renk ve `chmod`).
- **Yerleşik Paneller ve Modüller:**
  - **Duvar Kağıdı Galerisi — `SUPER + SHIFT + T`:** Favoriler (`F`), rastgele karıştırma (`R`) ve Gotham / Dinamik temalar için görsel renk paleti seçicisi (`P`).
  - **Masaüstü Sağ Tık Menüsü ve Satır İçi Hesap Makinesi:** Masaüstü katmanında hızlı bağlam menüsü ve OmniLauncher içinde doğrudan matematik hesaplama (`1+1`).
  - **Birleşik Sistem / Performans / Depolama Paneli:** Linux `hwmon` ve DRM sürücüleri — `amdgpu`, `i915`, `xe`, `nouveau` — üzerinden CPU/GPU sıcaklıkları, VRAM kullanımı, top süreçler, disk ve NVMe durumu.
  - **Ağ Paneli:** Wi-Fi tarama ve bağlantı, VPN / DNS yönetimi ve anlık QR kod paylaşımı.
  - **PipeWire / WirePlumber Ses Mikseri:** Çıkış, mikrofon ve uygulama bazlı ses akışları.
  - **BlueZ Bluetooth Yöneticisi:** Cihaz tarama, eşleştirme, bağlanma, kaldırma ve pil düzeyi.
  - **Harmonik Bento Zaman, Takvim ve Hava Durumu Hub'ı:** İnteraktif takvim, gün döngüsü, canlı meteoroloji ve saatlik tahmin akışı.
  - **İsteğe Bağlı Modüller — Odak Sayacı ve Konteyner İzleyici:** `Ayarlar -> Sistem` altından açılabilen Pomodoro zamanlayıcısı ile Docker / Podman konteyner yöneticisi.
  - **3 Sekmeli Yan Panel:** Yerel AI sohbeti, `yt-dlp` ve Cobalt tabanlı medya indirici / dönüştürücü ve aktif pencere tabanlı yerel ekran süresi istatistikleri.
  - **OmniLauncher, Medya & Ekran Görüntüsü Tarayıcısı, Bildirim Merkezi ve Enyxma Shot:** Bulanık aramalı başlatıcı, MPRIS medya kontrolü, ekran görüntüsü / video tarayıcısı, bildirim havuzu ve ekran görüntüsü stüdyosu.
- **Kesin Veri ve Görünüm Ayrımı:** Arayüz bileşenleri durum tutmaz; tüm mantık ve sistem durumu `services/` altındaki `pragma Singleton` servislerinde merkezi olarak yönetilir.
- **Uygulama İzolasyonu — `enyxma-launch`:** `uwsm app` ve `systemd-run --user --scope` ile başlatılan uygulamalar kabuk yeniden başlasa veya `nh os switch` çalışsa bile kapanmadan yaşamaya devam eder.

---

## 🧩 Yerel Eklenti Yuvası

Kullanıcılar `~/.config/enyxma/plugins/<eklenti-adi>/` dizinine bir `manifest.json` ve QML bileşeni ekleyerek üst çubuğa özel widget'lar yerleştirebilir. `Ayarlar -> Sistem` altından tek tıkla açılıp kapatılabilir.

Örnek `manifest.json`:

```json
{
  "id": "ornek-eklenti",
  "name": "Örnek Widget",
  "description": "Kısa eklenti açıklaması",
  "slot": "bar",
  "entry": "Main.qml"
}
```

---

## 🚀 Kurulum Rehberi

Enyxma Shell bağımsız bir **Lego parçası** olarak tasarlanmıştır: yalnızca `~/.config/enyxma/` ve `~/.local/share/enyxma-shell/` dizinlerini kullanır; Hyprland, uçbirim veya sistem yapılandırmalarınızın üzerine yazmaz.

### Seçenek A: NixOS Flake (Önerilen — Eksik Bağımlılık Yok)

Tüm çalışma zamanı ikilileri, yazı tipleri ve sarmalayıcılar otomatik olarak paketlenir. Ana sisteminizin `flake.nix` dosyasına girdi olarak ekleyin:

```nix
inputs = {
  enyxma-shell.url = "git+https://codeberg.org/enyxma/shell";
};
```

#### NixOS Sistem Modülü Olarak Kullanım

```nix
imports = [
  inputs.enyxma-shell.nixosModules.default
];

enyxma.shell.enable = true;
```

#### Home Manager Kullanıcı Modülü Olarak Kullanım

```nix
imports = [
  inputs.enyxma-shell.homeManagerModules.default
];

enyxma.shell.enable = true;
```

### Seçenek B: Bağımsız Kurulum / Diğer Linux Dağıtımları

Arch, Fedora, Debian veya herhangi bir Wayland + Hyprland dağıtımında dağıtıma özel ağır kurulum betiği olmadan adım adım kullanmak için:

```bash
# 1. Depoyu klonlayın
git clone https://codeberg.org/enyxma/shell ~/.config/quickshell/enyxma
cd ~/.config/quickshell/enyxma

# 2. Zorunlu ve isteğe bağlı bağımlılıkları denetleyin (salt-okunur)
./scripts/doctor.sh

# 3. Kabuğu başlatın
quickshell -p ./shell.qml
```

> **Not:** `scripts/doctor.sh` sisteminizde hiçbir paket kurmaz veya dosya değiştirmez. `[FAIL]` olarak görünen araçları kendi dağıtımınızın paket yöneticisiyle (`pacman`, `dnf`, `apt`, `nix`) kurup `./scripts/doctor.sh` komutunu `0 failed` görene kadar tekrar çalıştırın.

---

## 📦 Bağımlılıklar

| Araç / Yazı Tipi | Düzey | Görev ve Eksiklik Durumu |
| :--- | :--- | :--- |
| `quickshell` | **Zorunlu** | Qt 6 / QML masaüstü kabuk çalışma zamanı |
| `hyprctl` | **Zorunlu** | Hyprland IPC, çalışma alanları ve canlı ekran/pencere kontrolü |
| `wl-copy` | **Zorunlu** | Wayland pano desteği (`wl-clipboard`) |
| `matugen` | **Zorunlu** | Dinamik duvar kağıdı renk çıkarımı |
| `JetBrainsMono Nerd Font`, `Inter`, `Orbitron` | **Önerilen** | Simgeler, arayüz tipografisi ve Gotham başlıkları |
| `wpctl` | İsteğe Bağlı | PipeWire / WirePlumber ses mikseri |
| `nmcli`, `qrencode` | İsteğe Bağlı | NetworkManager Wi-Fi / VPN paneli ve Wi-Fi QR paylaşımı |
| `bluetoothctl` | İsteğe Bağlı | BlueZ Bluetooth cihaz yöneticisi |
| `hyprsunset`, `hypridle`, `brightnessctl` | İsteğe Bağlı | Gece Işığı, otomatik kilit / DPMS ve parlaklık kontrolü |
| `cliphist`, `notify-send`, `yt-dlp` | İsteğe Bağlı | Pano geçmişi, masaüstü bildirimleri ve medya indirici |
| `enyxma-record` | İsteğe Bağlı | Üst çubuk GPU ekran kaydedici eklentisi |

---

## 📁 Dizin Mimarisi

```text
.
├── .gitleaks.toml                  # Gizli anahtar tarama yapılandırması
├── AGENTS.md                       # Ajan çalışma ve mimari kuralları
├── Justfile                        # Geliştirici ve CI/CD görev otomasyonu
├── LICENSE                         # GPL-3.0-or-later lisans metni
├── README.md                       # Proje dokümantasyonu (İngilizce)
├── README.tr.md                    # Proje dokümantasyonu (Türkçe)
├── VERSION                         # Sürüm numarası
├── flake.lock                      # Bağımlılık kilit dosyası
├── flake.nix                       # Nix Flake tanımı, paket ve modül çıktıları
├── matugen.toml                    # Matugen renk çıkarımı ve tema şablon hedefleri
├── shell.qml                       # Çoklu ekran ve pencere katmanları giriş noktası
├── assets/                         # Varsayılan duvar kağıtları ve görsel varlıklar
├── bin/                            # Yardımcı kabuk betikleri — enyxma-clip, enyxma-cliphist, enyxma-shot, enyxma-shell-ipc, enyxma-theme-apply
├── docs/
│   ├── design-tokens.md            # Renk, tipografi ve animasyon standartları
│   └── quickshell-gotchas.md       # Quickshell & QML teknik kısıtları
├── templates/                      # Matugen tarafından işlenen uygulama tema şablonları
├── services/                       # Pragma Singleton servis katmanı
│   ├── AIState.qml                 # Yerel LLM soket ve akış durumu
│   ├── AudioState.qml              # PipeWire ve WirePlumber ses mikseri
│   ├── BluetoothState.qml          # BlueZ tarama, eşleştirme ve pil servisi
│   ├── BrightnessState.qml         # Ekran parlaklığı yönetimi
│   ├── ContainerState.qml          # Docker ve Podman konteyner izleme servisi
│   ├── FocusState.qml              # Pomodoro odak sayacı servisi
│   ├── GeneratedColors.qml         # Reaktif M3 / Gotham alt palet köprüsü
│   ├── HyprlandState.qml           # Çalışma alanları (4+ yuva), hl.dsp.focus ve aktif pencere
│   ├── I18n.qml                    # Türkçe / İngilizce yerelleştirme yardımcısı
│   ├── KitState.qml                # Enyxma Kit (`SUPER + K`) kısayollar, komutlar ve JS araçları
│   ├── LauncherState.qml           # Uygulama başlatıcı durumu
│   ├── MediaBrowserState.qml       # Ekran görüntüsü ve ekran kaydı tarayıcısı
│   ├── MediaState.qml              # MPRIS medya oynatıcı ve çalma durumu
│   ├── NetworkState.qml            # Wi-Fi, Ethernet, VPN, DNS ve QR paylaşımı
│   ├── NotificationState.qml       # Masaüstü bildirim havuzu
│   ├── PerformanceState.qml        # CPU, RAM, DRM GPU, VRAM, sıcaklık ve top süreçler
│   ├── PluginState.qml             # Yerel eklenti tarayıcı ve durum yönetimi
│   ├── qmldir                      # Modül ve singleton kayıtları
│   ├── ScreenState.qml             # Odaklı monitör takibi ve çoklu ekran katman politikası
│   ├── ScreenTimeState.qml         # Aktif pencere tabanlı yerel ekran süresi takibi
│   ├── SettingsState.qml           # Merkezi ayarlar, hyprctl eval ve hypridle canlı yönetimi
│   ├── StorageState.qml            # Disk alanı ve NVMe durumu
│   ├── SystemState.qml             # Kontrol Merkezi görünürlüğü, UPower pil, uptime ve ağ özeti
│   ├── Theme.qml                   # Renk paleti ve tasarım token'ları
│   ├── TimeState.qml               # Saat ve takvim biçimlendirme
│   ├── ToolsState.qml              # yt-dlp ve Cobalt tabanlı medya indirme ve dönüştürme servisi
│   ├── UpdateState.qml             # Sistem güncelleme durum izleyicisi
│   ├── WallpaperState.qml          # Duvar kağıdı ve tema yönetimi
│   └── WeatherState.qml            # Canlı meteoroloji ve saatlik tahmin servisi
├── widgets/                        # Atomik görsel bileşenler
│   ├── EnyxmaOverlayWindow.qml     # Ortak kaplama penceresi sarmalayıcısı
│   ├── EnyxmaPill.qml              # Standart durum kapsülü
│   ├── EnyxmaStepperRow.qml        # Ayarlar adım satırı
│   └── EnyxmaSwitch.qml            # Ayarlar geçiş anahtarı
└── modules/                        # Masaüstü katmanları ve açılır paneller
    ├── ai/                         # 3 sekmeli yan panel — AI sohbeti, medya indirici, ekran süresi
    ├── audio/                      # Ses mikseri panelleri
    ├── background/                 # Masaüstü arka plan katmanı
    ├── bar/                        # Gotham ve Dinamik üst çubuk bileşenleri
    ├── bluetooth/                  # Bluetooth yönetim panelleri
    ├── cc/                         # Kontrol merkezi
    ├── containers/                 # Konteyner izleme panelleri
    ├── kit/                        # Enyxma Kit (`SUPER + K`) paneli ve araçları
    ├── launcher/                   # OmniLauncher uygulama başlatıcı ve satır içi hesap makinesi
    ├── media/                      # MPRIS medya kontrol paneli ve ekran görüntüsü tarayıcısı
    ├── network/                    # Ağ ve Wi-Fi QR panelleri
    ├── notifications/              # Bildirim merkezi ve toast'lar
    ├── osd/                        # Ses ve parlaklık OSD katmanı
    ├── performance/                # Sistem, performans ve depolama panelleri
    ├── screenshot/                 # Enyxma Shot ekran görüntüsü ve mockup aracı
    ├── session/                    # Oturum ve güç menüsü (`SUPER + SHIFT + E`)
    ├── settings/                   # Enyxma Ayarlar 2.0 panelleri
    ├── time/                       # Harmonik Bento zaman, takvim ve hava hub'ı
    └── wallpaper/                  # Duvar kağıdı seçici galerisi
```

---

## 🛠️ Geliştirme ve Doğrulama

Kod bütünlüğünü ve tasarım standartlarını korumak için `Justfile` üzerinde tanımlı adımlar `nix develop` ortamında çalıştırılır:

```bash
# 1. Tüm statik kontrolleri çalıştır
nix develop -c just verify

# 2. Kabuk enjeksiyonu taraması
nix develop -c just check-shell

# 3. Kaçak hardcoded renk ve sabit yol taraması
nix develop -c just check-leaks

# 4. Tüm servislerin qmldir içinde kayıtlı olduğunu doğrula
nix develop -c just check-qmldir

# 5. QML sözdizimi doğrulaması
nix develop -c just lint

# 6. Sahte rastgele veri taraması ve doğrulama notları
nix develop -c just fake-data
nix develop -c just unverified

# 7. Salt-okunur bağımlılık denetimini çalıştır
./scripts/doctor.sh

# 8. Kabuğu yerel oturumda çalıştır
nix develop -c just run
```

---

## 📜 Lisans

GPL-3.0-or-later — Ayrıntılar için [LICENSE](./LICENSE) dosyasına bakın. Telif Hakkı © 2026 Enyxma OS Contributors.
