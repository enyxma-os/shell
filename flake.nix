{
  description = "Enyxma Shell - Adaptive Solid & Glass Quickshell desktop environment for Enyxma OS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, quickshell, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];

      # Shell'in ÇALIŞMA ANINDA exec ettiği tüm ikili dosyalar.
      # Eksik her giriş, temiz bir NixOS kurulumunda "command not found"tu.
      runtimeDeps = pkgs: with pkgs; [
        bash coreutils procps findutils gnugrep gnused gawk
        wl-clipboard cliphist libnotify
        bluez
        wireplumber
        cava
        qrencode
        matugen
        imagemagick
        (python3.withPackages (ps: [ ps.rapidocr ]))
        zbar translate-shell
        networkmanager networkmanagerapplet iw iproute2
        brightnessctl hyprsunset hypridle hyprlock swaylock ddcutil nvd
        util-linux pciutils udisks2 which
        curl wget yt-dlp ffmpeg
        glib
        zenity kitty foot
        xdg-utils
        nerd-fonts.jetbrains-mono
        inter
        orbitron
        bibata-cursors
        papirus-icon-theme
        hicolor-icon-theme
        adwaita-icon-theme
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          qsPkg = if pkgs ? quickshell then pkgs.quickshell else quickshell.packages.${system}.default;
        in
        f { inherit system pkgs qsPkg; }
      );
    in
    {
      packages = forAllSystems ({ system, pkgs, qsPkg }:
        let
          binPath = pkgs.lib.makeBinPath (runtimeDeps pkgs);

          # ── Çalışma zamanı ağacı ──────────────────────────────────────
          # Dinamik renkler `~/.config/enyxma/colors.json` üzerinden okunur;
          # paket ağacı ilk çalıştırmada yazılabilir dizine kopyalanır.
          bootstrap = ''
            SRC="@src@"
            ROOT="''${XDG_DATA_HOME:-$HOME/.local/share}/enyxma-shell"
            RUNTIME="$ROOT/runtime"
            # matugen sablon yollari: store degil yazilabilir calisma agaci
            export ENYXMA_SHELL_DIR="$RUNTIME"
            if [ -n "''${ENYXMA_DEFAULT_SETTINGS_JSON:-}" ] && [ ! -f "$HOME/.config/enyxma/settings.json" ]; then
              mkdir -p "$HOME/.config/enyxma"
              printf '%s\n' "$ENYXMA_DEFAULT_SETTINGS_JSON" > "$HOME/.config/enyxma/settings.json"
            fi
            if [ ! -f "$RUNTIME/.store-source" ] || [ "$(cat "$RUNTIME/.store-source" 2>/dev/null)" != "$SRC" ]; then
              rm -rf "$RUNTIME"
              mkdir -p "$RUNTIME"
              find "$ROOT" -mindepth 1 -maxdepth 1 -type d ! -name "runtime" \
                -exec rm -rf {} + 2>/dev/null || true
              cp -rf "$SRC"/. "$RUNTIME"/
              chmod -R u+w "$RUNTIME"
              chmod +x "$RUNTIME/enyxma-theme-apply"
              echo "$SRC" > "$RUNTIME/.store-source"
              date -u +%FT%TZ > "$RUNTIME/.stamp"
              WP_PATH=""
              ACTIVE_PROFILE="glass"
              ACTIVE_SOURCE="wallpaper"
              ACTIVE_PALETTE="auto"
              SETTINGS_FILE="$HOME/.config/enyxma/settings.json"
              STATE_FILE=$(find "''${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/by-shell" -maxdepth 2 -name wallpaper.json -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n 1 | cut -d' ' -f2- || true)
              if [ -n "$STATE_FILE" ] && [ -f "$STATE_FILE" ]; then
                CANDIDATE=$(sed -n 's/.*"wallpaper"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$STATE_FILE" | head -n 1 | sed 's|^file://||' || true)
                if [ -n "$CANDIDATE" ] && [ -f "$CANDIDATE" ]; then
                  WP_PATH="$CANDIDATE"
                fi
              fi
              if [ -f "$SETTINGS_FILE" ] && grep -Eq '"styleProfile"[[:space:]]*:' "$SETTINGS_FILE" 2>/dev/null; then
                PROF_CAND=$(sed -n 's/.*"styleProfile"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$SETTINGS_FILE" | head -n 1 || true)
                if [ "$PROF_CAND" = "solid" ] || [ "$PROF_CAND" = "sharp" ]; then
                  ACTIVE_PROFILE="solid"
                fi
                SRC_CAND=$(sed -n 's/.*"colorSource"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$SETTINGS_FILE" | head -n 1 || true)
                [ "$SRC_CAND" = "palette" ] && ACTIVE_SOURCE="palette"
                PAL_CAND=$(sed -n 's/.*"paletteId"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$SETTINGS_FILE" | head -n 1 || true)
                [ -n "$PAL_CAND" ] && ACTIVE_PALETTE="$PAL_CAND"
              elif [ -n "$STATE_FILE" ] && [ -f "$STATE_FILE" ]; then
                THEME_CAND=$(sed -n 's/.*"\(currentTheme\|theme\)"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\2/p' "$STATE_FILE" | head -n 1 || true)
                if [ "$THEME_CAND" = "gotham" ]; then
                  ACTIVE_PROFILE="solid"
                  ACTIVE_SOURCE="palette"
                  TONE_CAND=$(sed -n 's/.*"gothamTone"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$STATE_FILE" | head -n 1 || true)
                  if [ "$TONE_CAND" = "crimson" ] || [ "$TONE_CAND" = "arkham" ] || [ "$TONE_CAND" = "amber" ]; then
                    ACTIVE_PALETTE="$TONE_CAND"
                  else
                    ACTIVE_PALETTE="amber"
                  fi
                fi
              fi
              if [ "$ACTIVE_SOURCE" = "palette" ] && [ "$ACTIVE_PALETTE" != "auto" ]; then
                "$RUNTIME/enyxma-theme-apply" palette "$ACTIVE_PALETTE" "$ACTIVE_PROFILE" >/dev/null 2>&1 || true
              else
                if [ -z "$WP_PATH" ]; then
                  WP_PATH="$RUNTIME/assets/wallpapers/enyxma-obsidian-monolith.jpg"
                fi
                if [ -f "$WP_PATH" ]; then
                  "$RUNTIME/enyxma-theme-apply" image "$WP_PATH" "$ACTIVE_PROFILE" >/dev/null 2>&1 || true
                fi
              fi
            fi
          '';

          launcher = pkgs.writeShellScript "enyxma-shell-launcher" (''
            set -euo pipefail
          '' + bootstrap + ''
            lock="''${XDG_RUNTIME_DIR:-/tmp}/enyxma-shell.lock"
            exec flock --close -n "$lock" ${qsPkg}/bin/quickshell -p "$RUNTIME/shell.qml" "$@"
          '');

          shotLauncher = pkgs.writeShellScript "enyxma-shot-launcher" (''
            set -euo pipefail
          '' + bootstrap + ''
            # Kilit: XDG_RUNTIME_DIR, --close alt süreçlerin kilidi miras almasını önler.
            lock="''${XDG_RUNTIME_DIR:-/tmp}/enyxma-shot.lock"
            if [ "''${1:-}" = "--lens" ] || [ "''${1:-}" = "--ocr" ] || [ "''${1:-}" = "--translate" ] || [ "''${1:-}" = "--qr" ] || [ "''${1:-}" = "--color" ]; then
              case "$1" in
                --lens)      export ENYXMA_SHOT_MODE="auto" ;;
                --ocr)       export ENYXMA_SHOT_MODE="ocr" ;;
                --translate) export ENYXMA_SHOT_MODE="translate" ;;
                --qr)        export ENYXMA_SHOT_MODE="qr" ;;
                --color)     export ENYXMA_SHOT_MODE="color" ;;
              esac
              shift
            fi
            if [ "$#" -eq 0 ] && ! flock -n "$lock" true 2>/dev/null; then
              pkill -f "$RUNTIME/modules/screenshot/shell.qml" 2>/dev/null || true
              exit 0
            fi
            unset QS_CONFIG_PATH
            exec flock --close -n "$lock" ${qsPkg}/bin/quickshell \
              -p "$RUNTIME/modules/screenshot/shell.qml" "$@"
          '');

          launchWrapper = pkgs.writeShellScript "enyxma-launch" ''
            set -euo pipefail
            if [ "$#" -eq 0 ]; then
              exit 0
            fi
            if command -v uwsm >/dev/null 2>&1 && uwsm check is-active >/dev/null 2>&1; then
              exec uwsm app -- "$@"
            elif command -v systemd-run >/dev/null 2>&1; then
              exec systemd-run --user --scope --slice=app.slice --quiet -- "$@"
            else
              exec "$@"
            fi
          '';

        in
        {
          default = pkgs.stdenv.mkDerivation {
            pname = "enyxma-shell";
            version = pkgs.lib.strings.trim (builtins.readFile ./VERSION);
            src = ./.;

            nativeBuildInputs = [ pkgs.makeWrapper ];

            # Kopyalanacak kaynak dışında derleme yok.
            dontBuild = true;
            dontConfigure = true;
            dontPatchShebangs = true;

            installPhase = ''
              mkdir -p $out/share/enyxma-shell
              cp -r shell.qml services modules widgets assets templates matugen.toml \
                    $out/share/enyxma-shell/
              cp VERSION $out/share/enyxma-shell/VERSION


              cp bin/enyxma-theme-apply $out/share/enyxma-shell/enyxma-theme-apply
              chmod +x $out/share/enyxma-shell/enyxma-theme-apply

              mkdir -p $out/bin
              substitute ${launcher} $out/bin/enyxma-shell --replace-fail "@src@" "$out/share/enyxma-shell"
              chmod +x $out/bin/enyxma-shell
              substitute ${shotLauncher} $out/bin/enyxma-shot --replace-fail "@src@" "$out/share/enyxma-shell"
              chmod +x $out/bin/enyxma-shot
              cp bin/enyxma-theme-apply $out/bin/enyxma-theme-apply
              chmod +x $out/bin/enyxma-theme-apply
              cp bin/enyxma-clip $out/bin/enyxma-clip
              chmod +x $out/bin/enyxma-clip
              cp bin/enyxma-lens $out/bin/enyxma-lens
              chmod +x $out/bin/enyxma-lens
              cp bin/enyxma-cliphist $out/bin/enyxma-cliphist
              chmod +x $out/bin/enyxma-cliphist
              cp bin/enyxma-shell-ipc $out/bin/enyxma-shell-ipc
              chmod +x $out/bin/enyxma-shell-ipc
              cp bin/enyxma-lock $out/bin/enyxma-lock
              chmod +x $out/bin/enyxma-lock
              cp bin/enyxma-logout $out/bin/enyxma-logout
              chmod +x $out/bin/enyxma-logout
              cp bin/enyxma-timemachine $out/bin/enyxma-timemachine
              chmod +x $out/bin/enyxma-timemachine
              cp bin/enyxma-health $out/bin/enyxma-health
              chmod +x $out/bin/enyxma-health
              cp bin/enyxma-sysinfo $out/bin/enyxma-sysinfo
              chmod +x $out/bin/enyxma-sysinfo
              cp ${launchWrapper} $out/bin/enyxma-launch
              chmod +x $out/bin/enyxma-launch

              wrapProgram $out/bin/enyxma-shell \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin" \
                --prefix XDG_DATA_DIRS : "${pkgs.papirus-icon-theme}/share:${pkgs.hicolor-icon-theme}/share:${pkgs.adwaita-icon-theme}/share"
              wrapProgram $out/bin/enyxma-shot --prefix PATH : "$out/bin:${binPath}"
              wrapProgram $out/bin/enyxma-theme-apply \
                --prefix PATH : ${binPath} \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin" \
                --set-default ENYXMA_SHELL_DIR "$out/share/enyxma-shell"
              wrapProgram $out/bin/enyxma-clip --prefix PATH : ${binPath}
              wrapProgram $out/bin/enyxma-lens --prefix PATH : ${binPath}
              wrapProgram $out/bin/enyxma-cliphist --prefix PATH : ${binPath}
              wrapProgram $out/bin/enyxma-shell-ipc --prefix PATH : "${qsPkg}/bin:${binPath}"
              wrapProgram $out/bin/enyxma-lock \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin"
              wrapProgram $out/bin/enyxma-logout \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin"
              wrapProgram $out/bin/enyxma-timemachine \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin"
              wrapProgram $out/bin/enyxma-health \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin"
              wrapProgram $out/bin/enyxma-sysinfo \
                --prefix PATH : "$out/bin:${binPath}" \
                --suffix PATH : "/run/wrappers/bin:/run/current-system/sw/bin"
            '';

            meta = with pkgs.lib; {
              description = "Enyxma OS Quickshell desktop shell";
              license = licenses.gpl3Plus;
              platforms = platforms.linux;
              mainProgram = "enyxma-shell";
            };
          };
        });

      devShells = forAllSystems ({ pkgs, qsPkg, ... }: {
        default = pkgs.mkShell {
          packages = (with pkgs; [
            qsPkg
            qt6.qtdeclarative   # qmllint / qmlformat
            just
            ripgrep
            nerd-fonts.jetbrains-mono
            inter
            matugen
          ]) ++ runtimeDeps pkgs;

          shellHook = ''
            echo "🚀 Enyxma Shell Dev Environment hazır."
            echo "  just verify   → statik doğrulama (kabuk/kaçak/qmldir/qmllint)"
            echo "  just run      → bu makinede çalıştır"
            echo "  just deploy   → VM'e senkronize et"
          '';
        };
      });

      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.enyxma.shell;
          pkg = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        in
        {
          options.enyxma.shell = {
            enable = lib.mkEnableOption "Enyxma Quickshell Desktop Environment";
            package = lib.mkOption {
              type = lib.types.package;
              default = pkg;
              description = "Kullanılacak enyxma-shell paketi.";
            };
            settings = lib.mkOption {
              type = lib.types.attrs;
              default = {};
              description = "Initial declarative seed for ~/.config/enyxma/settings.json when missing.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];

            systemd.user.services.enyxma-shell = {
              description = "Enyxma OS Desktop Shell";
              after = [ "graphical-session.target" "wayland-wm.service" ];
              requisite = [ "graphical-session.target" ];
              partOf = [ "graphical-session.target" ];
              path = [ "/run/wrappers" "/run/current-system/sw" ];
              environment = lib.mkIf (cfg.settings != {}) {
                ENYXMA_DEFAULT_SETTINGS_JSON = builtins.toJSON cfg.settings;
              };
              unitConfig = {
                StartLimitIntervalSec = 30;
                StartLimitBurst = 5;
              };
              serviceConfig = {
                ExecStart = "${cfg.package}/bin/enyxma-shell";
                Restart = "always";
                RestartSec = "2s";
              };
              wantedBy = [ "graphical-session.target" ];
            };
          };
        };

      homeManagerModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.enyxma.shell;
          pkg = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        in
        {
          options.enyxma.shell = {
            enable = lib.mkEnableOption "Enyxma Quickshell Desktop";
            package = lib.mkOption {
              type = lib.types.package;
              default = pkg;
              description = "Kullanılacak enyxma-shell paketi.";
            };
            settings = lib.mkOption {
              type = lib.types.attrs;
              default = {};
              description = "Initial declarative seed for ~/.config/enyxma/settings.json when missing.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];

            systemd.user.services.enyxma-shell = {
              Unit = {
                Description = "Enyxma OS Desktop Shell";
                # Wayland socket'i hazır olmadan başlama yarışını kapatır.
                After = [ "graphical-session.target" "wayland-wm.service" ];
                Requisite = [ "graphical-session.target" ];
                PartOf = [ "graphical-session.target" ];
                StartLimitIntervalSec = 30;
                StartLimitBurst = 5;
              };
              Service = {
                ExecStart = "${cfg.package}/bin/enyxma-shell";
                Restart = "always";
                RestartSec = "2s";
                Environment = lib.mkIf (cfg.settings != {}) [
                  "ENYXMA_DEFAULT_SETTINGS_JSON=${builtins.toJSON cfg.settings}"
                ];
              };
              Install = {
                WantedBy = [ "graphical-session.target" ];
              };
            };
          };
        };

      checks = forAllSystems ({ pkgs, ... }: {
        theme-apply-syntax = pkgs.runCommand "enyxma-shell-theme-apply-syntax" {
          nativeBuildInputs = [ pkgs.bash pkgs.python3 ];
        } ''
          bash -n ${./bin/enyxma-theme-apply}
          bash -n ${./bin/enyxma-lock}
          bash -n ${./bin/enyxma-logout}
          bash -n ${./bin/enyxma-sysinfo}
          bash -n ${./bin/enyxma-shell}
          bash -n ${./bin/enyxma-shot}
          bash -n ${./bin/enyxma-launch}
          bash -n ${./scripts/install.sh}
          PYTHONPYCACHEPREFIX=$TMPDIR/pycache python3 -m py_compile ${./bin/enyxma-lens}
          PYTHONPYCACHEPREFIX=$TMPDIR/pycache python3 -m py_compile ${./bin/enyxma-timemachine}
          PYTHONPYCACHEPREFIX=$TMPDIR/pycache python3 -m py_compile ${./bin/enyxma-health}
          bash -n ${./scripts/doctor.sh}
          grep -q 'foreground="##' ${./bin/enyxma-theme-apply}
          grep -q 'foreground="##' ${./templates/hyprlock.conf.in}
          grep -q 'enyxma-theme.conf' ${./matugen.toml}
          touch $out
        '';
      });
    };
}
