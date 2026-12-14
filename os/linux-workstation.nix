# Config for linux workstation configs
{ config
, inputs
, lib
, pkgs
, ...
}:
let
  usbguard-select = pkgs.callPackage ../derivations/usbguard-select { };
  jail = inputs.jail-nix.lib.init pkgs;
  jailTools = with pkgs; [
    bashInteractive
    curl
    diffutils
    fd
    findutils
    gawk
    git
    gnugrep
    gnused
    gnutar
    gzip
    jq
    less
    nix
    patch
    ripgrep
    tree
    unzip
    which
    yq
  ];
  commonAgentJail = name: with jail.combinators; [
    network
    no-new-session
    mount-cwd
    (ro-bind "/nix/store" "/nix/store")
    (ro-bind "/nix/var/nix/daemon-socket" "/nix/var/nix/daemon-socket")
    (runtime-deep-ro-bind "/etc/nix")
    (set-env "NIX_REMOTE" "daemon")
    (ro-bind "${pkgs.coreutils}/bin/env" "/usr/bin/env")
    (set-env "SHELL" "${pkgs.bashInteractive}/bin/bash")
    (set-env "SSL_CERT_FILE" "/etc/ssl/certs/ca-certificates.crt")
    (set-env "NIX_SSL_CERT_FILE" "/etc/ssl/certs/ca-certificates.crt")
    (set-env "REQUESTS_CA_BUNDLE" "/etc/ssl/certs/ca-certificates.crt")
    (try-fwd-env "COLORTERM")
    (add-runtime ''
      if [ "$PWD" = "$HOME" ] || [ "$PWD" = "/" ]; then
        echo "${name}: refusing to run from $PWD; cd into a project directory first" >&2
        exit 1
      fi
    '')
    (runtime-deep-ro-bind (noescape "~/.config/git"))
    (add-pkg-deps jailTools)
  ];
  antigravity-cli = inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli;
  jailed-opencode = jail "jailed-opencode" pkgs.opencode (
    commonAgentJail "jailed-opencode"
    ++ (with jail.combinators; [
      (add-runtime "mkdir -p ~/.config/opencode")
      (readwrite (noescape "~/.config/opencode"))
    ])
  );
  jailed-agy = jail "jailed-agy" antigravity-cli (
    commonAgentJail "jailed-agy"
    ++ (with jail.combinators; [
      (add-runtime ''
        mkdir -p ~/.gemini/antigravity-cli
        LINK_CUR=~/.gemini/antigravity-cli/settings.json
        while [ -L "$LINK_CUR" ]; do
          LINK_NEXT=$(readlink "$LINK_CUR")
          if [[ "$LINK_NEXT" == /nix/store/* ]] && [ -e "$LINK_NEXT" ]; then
            RUNTIME_ARGS+=(--ro-bind "$LINK_NEXT" "$LINK_NEXT")
            LINK_CUR="$LINK_NEXT"
          else
            break
          fi
        done
      '')
      (readwrite (noescape "~/.gemini/antigravity-cli"))
      (set-argv [
        "--settings"
        (builtins.toJSON { enableTerminalSandbox = false; })
        (noescape "\"$@\"")
      ])
    ])
  );
  plymouthFonts = pkgs.runCommand "plymouth-fonts" { } ''
    mkdir -p $out
    cp ${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf $out/
    cp ${pkgs.noto-fonts}/share/fonts/noto/NotoSansMono.ttf $out/
  '';
in
{
  imports = [
    ./linux-base.nix
    ./linux-wayland.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  config = {

    my.sudoWrapper = true;

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = { inherit inputs; };
      users.thomas = {
        imports = [ ../home-manager/home.nix ];
      };
    };

    environment.systemPackages = with pkgs; [
      veracrypt
      pulseaudio
      networkmanagerapplet
      hunspell
      hunspellDicts.fr-moderne
      hunspellDicts.en_US
      android-tools

      # Workstation desktop apps (machine/family scope)
      libreoffice
      vlc
      transmission_4
      gimp
      gthumb
      pavucontrol
      gsmartcontrol
      gparted
      audacity
      naps2
      file-roller
      ristretto
      libnotify
      catfish
      xfconf
      usbguard-select
    ];

    environment.sessionVariables = {
      DICPATH = "/run/current-system/sw/share/hunspell";
    };

    programs.firefox = {
      enable = true;
      languagePacks = [ "fr" "en-US" ];
      preferences = {
        "browser.ml.chat.enabled" = false;
        "browser.ml.chat.menu" = false;
        "browser.ml.chat.page" = false;
        "browser.ml.chat.shortcuts" = false;
        "browser.ml.chat.sidebar" = false;
        "browser.ml.enable" = false;
        "browser.ml.linkPreview.enabled" = false;
        "browser.startup.homepage" = "https://google.com";
        "browser.tabs.groups.smart.enabled" = false;
        "browser.tabs.groups.smart.userEnabled" = false;
        "dom.private-attribution.submission.enabled" = false;
        "extensions.ml.enabled" = false;
        "privacy.fingerprintingProtection" = true;
        "privacy.globalprivacycontrol.enabled" = true;
      };
      policies = {
        DisableFirefoxStudies = true;
        DisableProfileImport = true;
        DisableProfileRefresh = true;
        DisableSetDesktopBackground = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DisableFormHistory = true;
        DisablePasswordReveal = true;
        HTTPSOnlyMode = "force_enabled";
        FirefoxHome = {
          SponsoredTopSites = false;
          SponsoredPocket = false;
          Pocket = false;
          Locked = true;
        };
        FirefoxSuggest = {
          SponsoredSuggestions = false;
          ImproveSuggest = false;
          Locked = true;
        };
        UserMessaging = {
          ExtensionRecommendations = false;
          FeatureRecommendations = false;
          MoreFromMozilla = false;
          Locked = true;
        };
        ExtensionSettings = {
          "uBlock0@raymondhill.net" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          };
          "fr-dicollecte@dictionaries.addons.mozilla.org" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/dictionnaire-français1/latest.xpi";
          };
          "@unitedstatesenglishdictionary" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/us-english-dictionary/latest.xpi";
          };
          "{f507746b-2607-45b1-b022-d87a5c5ea3b7}" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/pqspy/latest.xpi";
          };
        };
      };
    };

    programs.captive-browser.enable = true;
    programs.dconf.enable = true;

    # VPN
    services.tailscale =
      {
        enable = true;
        useRoutingFeatures = "client";
        disableUpstreamLogging = true;
        disableTaildrop = true;
        extraSetFlags = [ "--netfilter-mode=on" "--accept-dns=true" ];
        extraDaemonFlags = [ "--no-logs-no-support" ];
      };

    # Accept Tailscale subnet routes only when away from home LAN
    networking.networkmanager.dispatcherScripts = [
      {
        source = pkgs.writeShellScript "tailscale-home-routes" ''
          case "$1" in tailscale0|lo|docker*|br-*|veth*) exit 0 ;; esac
          case "$2" in up|down) ;; *) exit 0 ;; esac

          HOME_GW="192.168.1.1"
          HOME_MAC="18:6a:81:90:bc:e0"

          is_home() {
            ${pkgs.iproute2}/bin/ip neigh show "$HOME_GW" | ${pkgs.gnugrep}/bin/grep -qi "$HOME_MAC" && return 0
            [ "$2" = "up" ] && [ "''${IP4_GATEWAY:-}" = "$HOME_GW" ] && \
              ${pkgs.iputils}/bin/arping -f -c2 -w2 -I "$1" "$HOME_GW" 2>/dev/null | ${pkgs.gnugrep}/bin/grep -qi "$HOME_MAC"
          }

          if is_home "$@"; then
            ${pkgs.tailscale}/bin/tailscale set --accept-routes=false || true
          else
            ${pkgs.tailscale}/bin/tailscale set --accept-routes=true || true
          fi
        '';
      }
    ];

    # Enable the various daemons
    services.gvfs.enable = true;
    services.gvfs.package = pkgs.lib.mkForce pkgs.gvfs;


    # Enable CUPS to print documents.
    #services.printing.logLevel = "debug";
    services.printing = {
      enable = true;
      browsed.enable = false;
      browsing = false;
      drivers = [ pkgs.hplipWithPlugin ];
      extraConf = ''
        ErrorPolicy retry-job
      '';
    };
    hardware.printers = {
      ensurePrinters = [
        {
          name = "HP3639";
          location = "Bureau";
          deviceUri = "hp:/net/DeskJet_3630_series?ip=192.168.1.40";
          model = "HP/hp-deskjet_3630_series.ppd.gz";
          ppdOptions = {
            PageSize = "A4";
          };
        }
        # Potentially use IPP Eve instead; we could then cleanup all references to hplipWithPlugin
        #{
        #  name = "HP3639-IPP";
        #  location = "Bureau";
        #  deviceUri = "ipp://192.168.1.40/ipp/print";
        #  model = "everywhere";
        #}
      ];
      ensureDefaultPrinter = "HP3639";
    };

    hardware.sane.enable = true;
    hardware.sane.extraBackends = [
      pkgs.hplipWithPlugin
      pkgs.sane-airscan
    ];

    # Enables sound using PW
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Enable bt
    services.blueman.enable = true;
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.bluetooth.settings = {
      General = {
        Experimental = true;
      };
    };

    services.pcscd.enable = true;

    services.udev.packages = [ pkgs.sane-airscan pkgs.yubikey-personalization ];
    # Temp fix for https://github.com/NixOS/nixpkgs/issues/292638
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="backlight", KERNEL=="kbd_backlight", GROUP="video", MODE="0664"
    '';

    programs.evince.enable = true;
    programs.nm-applet.enable = true;

    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
      ];
    };
    services.tumbler.enable = true;


    services.tlp = {
      enable = true;
      settings = {
        # ThinkPad battery charge thresholds (preserves battery cycle life)
        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 80;
        START_CHARGE_THRESH_BAT1 = 75;
        STOP_CHARGE_THRESH_BAT1 = 80;
      };
    };
    services.power-profiles-daemon.enable = false; # Conflicts with TLP when activated.
    powerManagement.powertop.enable = false; # Same
    networking.networkmanager.wifi.powersave = true;
    powerManagement.enable = true;
    services.upower = {
      enable = true;
      percentageLow = 25;
      percentageCritical = 15;
      percentageAction = 14;
      criticalPowerAction = "Suspend";
      allowRiskyCriticalPowerAction = true; # 😈
    };
    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "ignore";
      HandlePowerKey = "suspend";
    };

    services.usbguard = {
      enable = true;
      implicitPolicyTarget = "block";
      presentControllerPolicy = "keep";
      presentDevicePolicy = "allow";
      insertedDevicePolicy = "apply-policy";
      IPCAllowedGroups = [ "wheel" ];
    };

    users.mutableUsers = true;

    users.users.thomas = {
      isNormalUser = true;
      extraGroups = [
        "wheel" # Admin of the system
        "networkmanager"
        "clamav" # To trigger scans
        "video"
        "plugdev"
        "dialout" # For Arduino / Esp32 access through tty
      ];
      packages = with pkgs; [
        jailed-agy
        jailed-opencode
      ];
      shell = pkgs.zsh;
      # TODO: Should be changed anyway on each host! It just prevents being locked out by default
      initialHashedPassword = "$y$j9T$NQnV5fxUh6Dza6fFQkP5B1$zu0JwCqa13sSpt1wvVhGB24xpAyiVKcfmxm06.8YYHA";
    };

    services.clamav.daemon.settings.OnAccessIncludePath = [
      "${config.users.users.thomas.home}/Downloads"
      "${config.users.users.thomas.home}/Téléchargements"
    ];

    # Flicker-free graphical boot with Plymouth BGRT (preserves firmware logo)
    boot.loader.timeout = 0;
    boot.consoleLogLevel = 3;
    boot.kernelParams = [
      "quiet"
      "splash"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
      "vt.global_cursor_default=0"
    ];
    boot.plymouth = {
      enable = true;
      theme = "bgrt";
      font = "${pkgs.noto-fonts}/share/fonts/noto/NotoSans.ttf";
    };
    # Plymouth 26's two-step/bgrt console viewer (ESC) renders boot logs via Pango
    # using the fontconfig database initialized in stage 1 (/etc/plymouth/fonts).
    # NixOS's plymouth module only populates /etc/plymouth/fonts in initrd, so after
    # switch-root Pango fails to open the font file and draws squares (tofu).
    # Mirror the fonts directory into stage 2 and bundle NotoSansMono for logs.
    environment.etc."plymouth/fonts".source = plymouthFonts;
    boot.initrd.systemd.contents = {
      "/etc/plymouth/fonts".source = lib.mkForce plymouthFonts;
      "/etc/fonts/fonts.conf".text = lib.mkForce ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
            <dir>/etc/plymouth/fonts</dir>
            <alias>
                <family>monospace</family>
                <prefer><family>Noto Sans Mono</family></prefer>
            </alias>
        </fontconfig>
      '';
    };

    environment.etc."specialisation".text = "default";

    specialisation.Powersave = {
      inheritParentConfig = true;
      configuration = { options, ... }: {
        environment.sessionVariables = {
          NIXOS_SPECIALISATION = "Powersave";
        };
        environment.etc."specialisation".text = lib.mkForce "Powersave";

        # Enable debugfs (for powertop/debugging) and disable watchdogs in powersave
        boot.kernelParams = [
          "debugfs=on"
          "nowatchdog"
          "nmi_watchdog=0"
        ];
        boot.kernel.sysctl = {
          "kernel.nmi_watchdog" = 0;
        };
        powerManagement.cpuFreqGovernor = lib.mkForce "powersave";
        hardware.bluetooth.powerOnBoot = lib.mkForce false;
        services.tlp.settings = lib.mkIf (options ? services && options.services ? tlp) {
          CPU_ENERGY_PERF_POLICY_ON_AC = "power";
          CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
          CPU_BOOST_ON_AC = 0;
          CPU_BOOST_ON_BAT = 0;
          CPU_HWP_DYN_BOOST_ON_AC = 0;
          CPU_HWP_DYN_BOOST_ON_BAT = 0;
          PLATFORM_PROFILE_ON_AC = "low-power";
          PLATFORM_PROFILE_ON_BAT = "low-power";
        };
      };
    };
  };
}
