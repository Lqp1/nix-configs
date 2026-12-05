{ config, pkgs, lib, ... }:

let
  inherit (import ./palette.nix { inherit lib; }) templateFile templateVars;

  c = {
    bg = templateVars."common_ui_color_palette.blue.surface";
    bgDark = templateVars."common_ui_color_palette.blue.background";
    fg = templateVars."common_ui_color_palette.neutral.text";
    fgAlt = templateVars."common_ui_color_palette.neutral.muted";
    shade2 = templateVars."common_ui_color_palette.blue.surface_alt";
    shade3 = templateVars."common_ui_color_palette.blue.dark";
    shade4 = templateVars."common_ui_color_palette.blue.dark";
    shade6 = templateVars."common_ui_color_palette.blue.focus";
    mode = templateVars."common_ui_color_palette.accent.mode";
    red = templateVars."common_ui_color_palette.status.red";
    amber = templateVars."common_ui_color_palette.status.amber";
  };

  infoBarConfig = builtins.toJSON {
    layer = "overlay";
    exclusive = false;
    passthrough = true;
    position = "bottom";
    height = 32;
    margin-bottom = 10;
    spacing = 12;
    modules-center = [
      "custom/fs"
      "custom/cpu"
      "custom/memory"
      "custom/temperature"
      "clock#utc"
      "clock#jp"
      "clock#ny"
    ];
    "custom/fs" = {
      exec = "~/.config/waybar/info-modules.py fs";
      interval = 10;
      escape = false;
    };
    "custom/cpu" = {
      exec = "~/.config/waybar/info-modules.py cpu";
      escape = false;
    };
    "custom/memory" = {
      exec = "~/.config/waybar/info-modules.py mem";
      interval = 2;
      escape = false;
    };
    "custom/temperature" = {
      exec = "~/.config/waybar/info-modules.py temp";
      interval = 2;
      escape = false;
    };
    "clock#utc" = {
      timezone = "UTC";
      interval = 10;
      format = "🌍 {:%H:%M}";
    };
    "clock#jp" = {
      timezone = "Asia/Tokyo";
      interval = 10;
      format = "🇯🇵 {:%H:%M}";
    };
    "clock#ny" = {
      timezone = "America/New_York";
      interval = 10;
      format = "🇺🇸 {:%H:%M}";
    };
  };
in
{
  # Native Home Manager Sway configuration (uses NixOS system Sway wrapper)
  wayland.windowManager.sway = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    package = null;
    checkConfig = false;
    config = null;
    systemd.enable = true;
    wrapperFeatures.gtk = true;
    extraConfig = templateFile ../templates/sway.j2 (
      templateVars
      // {
        wallpaper_path = pkgs.nixos-artwork.wallpapers.moonscape.gnomeFilePath;
      }
    );
  };

  # Waybar (replicates Polybar main bar look & modules)
  programs.waybar = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    systemd = {
      enable = true;
      targets = [ "sway-session.target" ];
    };
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 32;
      spacing = 0;

      modules-left = [
        "tray"
        "sway/workspaces"
        "sway/mode"
        "custom/duck"
      ];
      modules-right = [
        "custom/tailscale"
        "custom/netstate"
        "battery#bat0"
        "battery#bat1"
        "backlight"
        "pulseaudio"
        "clock"
        "group/power"
      ];

      tray = {
        icon-size = 18;
        spacing = 6;
      };

      "sway/workspaces" = {
        disable-scroll = true;
        all-outputs = true;
        format = "{icon}";
        format-icons = {
          "1:internet" = "󰖟";
          "2:terminal" = "";
          "3:chat" = "󰭹";
          "4:music" = "󰝚";
          "5:misc" = "";
          default = "";
        };
      };

      "sway/mode" = {
        format = "{}";
      };

      "custom/duck" = {
        exec = "~/.config/waybar/custom";
        interval = 2;
        on-click = "~/.config/waybar/custom left";
      };

      "custom/tailscale" = {
        exec = ''sh -c 'if ! ip -4 addr show dev tailscale0 2>/dev/null | grep -q "inet "; then echo "<span foreground=\"#757575\">off</span>"; elif ip -4 route show table 52 2>/dev/null | grep -q "^192\.168\.1\.0/24 "; then echo "<span foreground=\"#42A5F5\">routes</span>"; else echo "<span foreground=\"#43A047\">home</span>"; fi' '';
        interval = 5;
        format = "󰖂 {}";
      };

      "custom/netstate" = {
        exec = ''sh -c 's=$(nmcli networking connectivity 2>/dev/null | tail -n1); case "$s" in full) echo "<span foreground=\"#43A047\">online</span>";; portal) echo "<span foreground=\"#FDD835\">portal</span>";; limited) echo "<span foreground=\"#E53935\">limited</span>";; none) echo "<span foreground=\"#757575\">offline</span>";; *) echo "<span foreground=\"#8E24AA\">unknown</span>";; esac' '';
        interval = 5;
        format = "󰌘 {}";
      };

      "battery#bat0" = {
        bat = "BAT0";
        adapter = "AC";
        interval = 30;
        states = {
          warning = 25;
          critical = 15;
        };
        format = "{icon} {capacity}%";
        format-charging = "󰂄 {capacity}%";
        format-full = " ";
        format-icons = [ "" "" "" "" "" ];
      };

      "battery#bat1" = {
        bat = "BAT1";
        adapter = "AC";
        interval = 30;
        states = {
          warning = 25;
          critical = 15;
        };
        format = "{icon} {capacity}%";
        format-charging = "󰂄 {capacity}%";
        format-full = " ";
        format-icons = [ "" "" "" "" "" ];
      };

      backlight = {
        device = "intel_backlight";
        format = "{icon} {percent}%";
        format-icons = [ "󰃞" "󰃟" "󰃠" ];
        on-scroll-up = "swayosd-client --brightness +5";
        on-scroll-down = "swayosd-client --brightness -5";
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰖁 muted";
        format-icons = {
          default = [ "󰕿" "󰖀" "󰕾" ];
        };
        on-click-right = "pavucontrol";
      };

      clock = {
        interval = 10;
        format = " {:%H:%M}";
        format-alt = "  {:%d-%m-%Y}";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
      };

      "group/power" = {
        orientation = "inherit";
        drawer = {
          transition-duration = 200;
          transition-left-to-right = false;
          click-to-reveal = true;
        };
        modules = [
          "custom/power"
          "custom/lock"
          "custom/reboot"
          "custom/poweroff"
        ];
      };

      "custom/power" = {
        format = "󰩈";
        tooltip = false;
      };

      "custom/lock" = {
        format = "";
        tooltip-format = "Lock";
        on-click = "loginctl lock-session";
      };

      "custom/reboot" = {
        format = "";
        tooltip-format = "Reboot";
        on-click = "systemctl reboot";
      };

      "custom/poweroff" = {
        format = "󰚥";
        tooltip-format = "Poweroff";
        on-click = "systemctl poweroff";
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "FiraCode Nerd Font Mono", "Noto Color Emoji", monospace;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background-color: rgba(7, 54, 66, 0.88);
        color: ${c.fg};
        border-bottom: 1px solid rgba(66, 165, 245, 0.25);
      }

      #tray {
        background-color: rgba(21, 101, 192, 0.85);
        padding: 0 10px;
      }

      #workspaces {
        background-color: rgba(10, 69, 85, 0.88);
      }

      #workspaces button {
        padding: 0 12px;
        background-color: transparent;
        color: ${c.fgAlt};
        font-size: 16px;
        transition: background-color 150ms ease, color 150ms ease;
      }

      #workspaces button:hover {
        background-color: rgba(66, 165, 245, 0.25);
        color: ${c.fg};
      }

      #workspaces button.visible {
        background-color: rgba(21, 101, 192, 0.85);
        color: ${c.fg};
      }

      #workspaces button.focused {
        background-color: ${c.shade6};
        color: ${c.bg};
      }

      #workspaces button.urgent {
        background-color: ${c.red};
        color: ${c.fg};
      }

      #mode {
        background-color: ${c.mode};
        color: ${c.fg};
        padding: 0 12px;
        font-weight: bold;
      }

      #custom-duck {
        padding: 0 12px;
        border-bottom: 2px solid ${c.shade6};
        color: ${c.fg};
        transition: background-color 150ms ease;
      }

      #custom-duck:hover {
        background-color: rgba(66, 165, 245, 0.18);
      }

      #custom-tailscale,
      #custom-netstate {
        padding: 0 10px;
      }

      #battery {
        background-color: rgba(10, 69, 85, 0.88);
        padding: 0 12px;
      }

      #battery.critical:not(.charging) {
        color: ${c.red};
      }

      #backlight,
      #pulseaudio {
        background-color: rgba(21, 101, 192, 0.85);
        padding: 0 12px;
        transition: background-color 150ms ease;
      }

      #backlight:hover,
      #pulseaudio:hover {
        background-color: rgba(30, 136, 229, 0.9);
      }

      #clock {
        background-color: rgba(21, 101, 192, 0.92);
        padding: 0 12px;
        transition: background-color 150ms ease;
      }

      #clock:hover {
        background-color: rgba(30, 136, 229, 0.95);
      }

      #power,
      #custom-power,
      #custom-lock,
      #custom-reboot,
      #custom-poweroff {
        background-color: rgba(21, 101, 192, 0.92);
        padding: 0 8px;
        transition: background-color 150ms ease, color 150ms ease;
      }

      #custom-power:hover,
      #custom-lock:hover,
      #custom-reboot:hover,
      #custom-poweroff:hover {
        background-color: rgba(30, 136, 229, 0.95);
      }

      #custom-lock {
        color: ${c.amber};
      }

      #custom-reboot,
      #custom-poweroff {
        color: ${c.red};
      }

      tooltip {
        background-color: rgba(0, 32, 40, 0.94);
        border: 1px solid ${c.shade6};
        border-radius: 6px;
        color: ${c.fg};
      }
    '';
  };

  # Dynamic display hotplug profiles (replaces autorandr)
  services.kanshi = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    systemdTarget = "sway-session.target";
  };

  # Idle lock, display power-off (DPMS), and sleep lock
  services.swayidle = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    systemdTargets = [ "sway-session.target" ];
    events = {
      before-sleep = "${config.home.homeDirectory}/.config/sway/lock.sh --immediate-render";
      after-resume = "${pkgs.sway}/bin/swaymsg 'output * power on'";
      lock = "${config.home.homeDirectory}/.config/sway/lock.sh";
    };
    timeouts = [
      {
        timeout = 300;
        command = "${config.home.homeDirectory}/.config/sway/lock.sh";
      }
      {
        timeout = 600;
        command = "${pkgs.sway}/bin/swaymsg 'output * power off'";
        resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * power on'";
      }
    ];
  };

  # GPU-accelerated Wayland screen locker with parallel fingerprint + password auth (GDM-style)
  programs.hyprlock = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      animations = {
        enabled = true;
        bezier = "easeOut, 0.16, 1, 0.3, 1";
        animation = [
          "fadeIn, 1, 3, easeOut"
          "fadeOut, 1, 2, easeOut"
        ];
      };

      auth = {
        pam = {
          enabled = true;
          module = "hyprlock";
        };
        fingerprint = {
          enabled = true;
          ready_message = "󰈷  Scan fingerprint to unlock";
          present_message = "󰈷  Scanning fingerprint...";
          retry_delay = 250;
        };
      };

      background = [
        {
          monitor = "";
          path = "screenshot";
          color = "rgb(002028)";
          blur_passes = 3;
          blur_size = 5;
          brightness = 0.75;
          vibrancy = 0.15;
        }
      ];

      input-field = [
        {
          monitor = "";
          size = "320, 48";
          outline_thickness = 2;
          dots_size = 0.25;
          dots_spacing = 0.25;
          dots_center = true;
          outer_color = "rgb(42A5F5)";
          inner_color = "rgba(7, 54, 66, 0.88)";
          font_color = "rgb(F6FBFF)";
          check_color = "rgb(43A047)";
          fail_color = "rgb(E53935)";
          capslock_color = "rgb(FFB300)";
          fade_on_empty = false;
          placeholder_text = "<i>Password...</i>";
          fail_text = "<i>$FAIL ($ATTEMPTS)</i>";
          rounding = -1;
          position = "0, -40";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        {
          monitor = "";
          text = "cmd[update:1000] date +\"%H:%M:%S\"";
          color = "rgb(F6FBFF)";
          font_size = 72;
          font_family = "FiraCode Nerd Font Mono";
          shadow_passes = 2;
          shadow_size = 4;
          position = "0, 120";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "cmd[update:60000] date +\"%A, %d %B %Y\"";
          color = "rgb(93A1A1)";
          font_size = 18;
          font_family = "Noto Sans";
          shadow_passes = 1;
          shadow_size = 2;
          position = "0, 45";
          halign = "center";
          valign = "center";
        }
        {
          monitor = "";
          text = "$FPRINTPROMPT";
          color = "rgb(90CAF9)";
          font_size = 14;
          font_family = "Noto Sans";
          position = "0, -105";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  # Wayland night light
  services.gammastep = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    provider = "manual";
    latitude = 48.86;
    longitude = 2.3333;
    temperature = {
      day = 5500;
      night = 3500;
    };
    settings = {
      general = {
        gamma = 0.8;
      };
    };
    tray = false;
  };

  # On-screen display HUD for volume, mute, and brightness keys
  services.swayosd = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    topMargin = 0.85;
    stylePath = pkgs.writeText "swayosd.css" ''
      window#osd {
        border-radius: 999px;
        border: 1px solid ${c.shade6};
        background: rgba(7, 54, 66, 0.92);
      }

      window#osd #container {
        margin: 12px 18px;
      }

      window#osd image,
      window#osd label {
        color: ${c.fg};
      }

      window#osd progressbar:disabled,
      window#osd image:disabled {
        opacity: 0.5;
      }

      window#osd progressbar {
        min-height: 6px;
        border-radius: 999px;
        background: transparent;
        border: none;
      }

      window#osd trough {
        min-height: inherit;
        border-radius: inherit;
        border: none;
        background: rgba(147, 161, 161, 0.35);
      }

      window#osd progress {
        min-height: inherit;
        border-radius: inherit;
        border: none;
        background: ${c.shade6};
      }
    '';
  };

  # Wayland user services bound to sway-session.target (start after Waybar tray is ready & stop cleanly on logout)
  systemd.user.services = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    let
      mkTrayService = description: execStart: {
        Unit = {
          Description = description;
          PartOf = [ "sway-session.target" ];
          After = [ "sway-session.target" "waybar.service" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };
        Service = {
          ExecStart = execStart;
          Restart = "on-failure";
          RestartSec = 2;
        };
        Install.WantedBy = [ "sway-session.target" ];
      };
    in
    {
      waybar.Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      kanshi.Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      swayidle.Unit.ConditionEnvironment = "WAYLAND_DISPLAY";
      gammastep = lib.mkIf config.services.gammastep.enable {
        Unit = {
          ConditionEnvironment = "WAYLAND_DISPLAY";
          PartOf = [ "sway-session.target" ];
          After = [ "sway-session.target" ];
        };
        Install.WantedBy = lib.mkForce [ "sway-session.target" ];
      };

      swayosd = {
        Unit = {
          PartOf = [ "sway-session.target" ];
          After = [ "sway-session.target" ];
        };
        Install.WantedBy = lib.mkForce [ "sway-session.target" ];
      };

      nm-applet-sway = mkTrayService "NetworkManager Applet (Wayland)" "${pkgs.networkmanagerapplet}/bin/nm-applet --indicator";
      blueman-applet-sway = mkTrayService "Blueman Applet (Wayland)" "${pkgs.blueman}/bin/blueman-applet";
      hp-systray-sway = (mkTrayService "HPLIP System Tray (Wayland)" "${pkgs.hplipWithPlugin}/bin/hp-systray") // {
        Service = {
          Type = "forking";
          ExecStart = "${pkgs.hplipWithPlugin}/bin/hp-systray";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
      tailscale-systray-sway = mkTrayService "Tailscale System Tray (Wayland)" "${pkgs.tailscale}/bin/tailscale systray";
    }
  );

  # Floating bottom info bar for $mod+i & Waybar/Sway helper scripts
  xdg.configFile = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    "waybar/custom" = {
      source = ../templates/waybar-custom;
      executable = true;
    };

    "waybar/info-modules.py" = {
      source = ../templates/waybar-info.py;
      executable = true;
    };

    "waybar/info-config.jsonc".text = infoBarConfig;
    "waybar/info-style.css".text = ''
      * {
        border: none;
        font-family: "FiraCode Nerd Font Mono", "Noto Color Emoji", monospace;
        font-size: 13px;
        min-height: 0;
      }

      window#waybar {
        background-color: rgba(10, 69, 85, 0.90);
        color: ${c.fg};
        border-radius: 20px;
        border: 1px solid ${c.shade6};
      }

      #custom-fs,
      #custom-cpu,
      #custom-memory,
      #custom-temperature,
      #clock {
        padding: 0 12px;
      }
    '';

    # Screen lock wrapper using hyprlock (absolute store paths for systemd swayidle;
    # backgrounds hyprlock after brief render delay so before-sleep inhibitor releases cleanly)
    "sway/lock.sh" = {
      text = ''
        #!/usr/bin/env bash
        if ${pkgs.procps}/bin/pgrep -x hyprlock >/dev/null 2>&1; then
          exit 0
        fi
        ${pkgs.hyprlock}/bin/hyprlock "$@" >/dev/null 2>&1 &
        sleep 0.5
      '';
      executable = true;
    };

    # Window switcher for $mod+Tab (replaces rofi -show window on Wayland)
    "sway/rofi-window.sh" = {
      text = ''
        #!/usr/bin/env bash
        set -euo pipefail

        selected="$(
          swaymsg -t get_tree | jq -r '
            .. | objects
            | select(.type == "workspace") as $ws
            | $ws
            | .. | objects
            | select(.type == "con" or .type == "floating_con")
            | select(.pid != null and .name != null)
            | "\(.id)\t[\($ws.name)] \(.app_id // .window_properties.class // "window") — \(.name)"
          ' | rofi -dmenu -i -p "window"
        )"

        [ -n "$selected" ] || exit 0
        con_id="$(printf '%s\n' "$selected" | cut -f1)"
        exec swaymsg "[con_id=$con_id] focus"
      '';
      executable = true;
    };

    # Interactive swaymsg prompt for $mod+colon (replaces i3-input)
    "sway/sway-input.sh" = {
      text = ''
        #!/usr/bin/env bash
        set -euo pipefail

        cmd="$(rofi -dmenu -p "sway:" </dev/null || true)"
        [ -n "$cmd" ] || exit 0
        exec swaymsg "$cmd"
      '';
      executable = true;
    };
  };
}
