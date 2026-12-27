set shell := ["bash", "-e", "-o", "pipefail", "-c"]

# Varsayılan: tüm statik doğrulamalar
default: verify

# ── Ajan Doğrulama Protokolü (AGENTS.md Bölüm 3) ───────────────────────
verify: check-shell check-leaks check-typography check-qmldir check-imports lint
    @echo "✅ Tüm statik doğrulamalar geçti."

# 1. Kabuk enjeksiyonu / RCE yüzeyi taraması (P0 kapısı)
#    `bash -c` / `sh -c` ile string birleştirme YASAK. Tek meşru istisna
#    yok: her harici çağrı argüman dizisi olmalı.
check-shell:
    @echo "🔍 Kabuk çağrısı taraması (bash -c / sh -c)..."
    @if rg -n --glob '!Justfile' --glob '!AGENTS.md' --glob '!*.md' \
        '\[\s*"(ba)?sh"\s*,\s*"-c"' . ; then \
        echo "❌ HATA: bash/sh -c kullanımı bulundu (kabuk enjeksiyonu riski)." ; \
        exit 1 ; \
    else echo "  ✔ kabuk yok" ; fi

# 2. Hardcoded renk (#hex / Qt.rgba) ve sabit kullanıcı yolu taraması
#    services/, modules/ ve widgets/ DAHİL — eski tarama services/'i atlıyordu,
#    yani kaçağın gerçekte olduğu yeri görmüyordu (R1).
#    İzin listesi: services/Theme.qml (token tanımları) ve
#    modules/screenshot/Singletons/ (araç kendi paletini taşır).
check-leaks:
    @echo "🔍 Kaçak renk / sabit yol taraması..."
    @if rg -n --glob '!services/Theme.qml' \
        --glob '!services/ColorPalette.qml' \
        --glob '!services/GeneratedColors.qml' \
        --glob '!modules/screenshot/**' \
        --glob '!**/*.md' --glob '!Justfile' \
        '"#[0-9a-fA-F]{3,8}"|/home/|/run/user/[0-9]+' \
        services modules widgets ; then \
        echo "❌ HATA: kaçak sabit renk/yol bulundu." ; exit 1 ; \
    else echo "  ✔ temiz" ; fi

# 2b. Evrensel Tipografi Standardı Kapısı (8–10 px sabit metin YASAK)
check-typography:
    @echo "🔍 Evrensel tipografi ölçek taraması..."
    @if rg -n --glob '*.qml' 'font\.pixelSize\s*:\s*([89]|10)\b' modules widgets ; then \
        echo "❌ HATA: 8-10 px sabit font.pixelSize bulundu; Theme.fontSizeXS / fontPx kullanın." ; exit 1 ; \
    else echo "  ✔ standart ölçek temiz" ; fi

# 3. services/*.qml dosyaları qmldir içinde kayıtlı mı?
check-qmldir:
    @echo "🔍 Singleton qmldir kayıtları..."
    @test -f services/qmldir || { echo "❌ services/qmldir yok"; exit 1; }
    @for f in services/*.qml; do \
        [ -e "$f" ] || continue ; \
        name=`basename "$f" .qml` ; \
        grep -q "singleton $name " services/qmldir || \
            { echo "❌ HATA: $name qmldir içinde kayıtlı değil!" ; exit 1 ; } ; \
    done
    @echo "  ✔ tümü kayıtlı"

# 3b. Singleton ve I18n import kapısı
check-imports:
    @echo "🔍 Singleton ve I18n import kontrolleri..."
    @for f in services/*.qml; do \
        [ -e "$f" ] || continue ; \
        if grep -q 'Singleton {' "$f" && ! grep -q '^import Quickshell' "$f"; then \
            echo "❌ HATA: $f Singleton kullanıyor ama 'import Quickshell' eksik!" ; exit 1 ; \
        fi ; \
    done
    @for f in `find modules widgets -name '*.qml'`; do \
        if grep -q 'I18n\.t(' "$f" && ! grep -qE '^import "(\.\./\.\./|\.\./)?services"' "$f"; then \
            echo "❌ HATA: $f I18n.t() kullanıyor ama services import eksik!" ; exit 1 ; \
        fi ; \
    done
    @echo "  ✔ importlar temiz"

# 4. QML sözdizimi — sabit /nix/store yolu YOK (R1: her nixpkgs
#    güncellemesinde kırılıyordu).
lint:
    @echo "🔍 qmllint..."
    @if command -v qmllint >/dev/null 2>&1; then \
        find . -name '*.qml' -not -path './.git/*' -print0 | xargs -0 qmllint ; \
    else \
        echo "  ⚠ qmllint bulunamadı — 'nix develop' içinde çalıştırın" ; \
    fi

# 5. Belirsizlik raporu
unverified:
    @rg -n "UNVERIFIED" -g '!Justfile' -g '!AGENTS.md' . || echo "Temiz."

# 6. Sahte veri taraması (R1/B9: Math.random ile uydurma istatistik)
fake-data:
    @echo "🔍 Math.random() taraması..."
    @if rg -n 'Math\.random\(' services modules ; then \
        echo "❌ HATA: sahte/rastgele veri üretimi bulundu." ; exit 1 ; \
    else echo "  ✔ temiz" ; fi

run:
    quickshell -p .

# Salt-okunur bağımlılık ve ortam teşhisi
doctor:
    bash scripts/doctor.sh

# Dağıtım bağımsız XDG / PREFIX kurulumu (varsayılan: ~/.local/bin)
install prefix="":
    PREFIX="{{prefix}}" bash scripts/install.sh

# VM senkronizasyonu
deploy vm="enyxma@localhost":
    @echo "🚀 VM'e senkronize ediliyor: {{vm}}"
    rsync -avz --delete \
        --exclude='.git' \
        --exclude='*.qmlc' \
        ./ {{vm}}:~/.config/quickshell/
    @echo "🔄 Yeniden başlatılıyor..."
    ssh {{vm}} 'export XDG_RUNTIME_DIR=/run/user/$(id -u); \
        export WAYLAND_DISPLAY=$(basename $(ls /run/user/$(id -u)/wayland-* 2>/dev/null | grep -v lock | head -n1) 2>/dev/null || echo wayland-1); \
        export HYPRLAND_INSTANCE_SIGNATURE=$(basename $(ls -d /run/user/$(id -u)/hypr/*_* 2>/dev/null | head -n1)); \
        export QT_QPA_PLATFORM=wayland; \
        pkill -x quickshell 2>/dev/null || true; \
        sleep 0.5; \
        quickshell -d'
    @echo "✅ Enyxma Shell VM üzerinde yeniden başlatıldı."
