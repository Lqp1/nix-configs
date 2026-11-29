# Wayland (Sway) + GDM configuration for laptop workstations
{ config, lib, pkgs, ... }:

{
  config = lib.mkIf (config.my.linuxType == "laptop") {
    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      xwayland.enable = true;
      extraSessionCommands = ''
        export XDG_CURRENT_DESKTOP=sway
        export XDG_SESSION_DESKTOP=sway
        export MOZ_ENABLE_WAYLAND=1
        export NIXOS_OZONE_WL=1
        export QT_QPA_PLATFORM="wayland;xcb"
        export _JAVA_AWT_WM_NONREPARENTING=1
      '';
      extraPackages = with pkgs; [
        swaylock-effects
        swayidle
        swaybg
        wl-clipboard
        wtype
        grim
        slurp
        wdisplays
        brightnessctl
        xhost
      ];
    };

    # Required so swaylock can authenticate via PAM (fprintd rules merged per host)
    security.pam.services.swaylock = { };

    # Re-enable SSH_ASKPASS (defaults to services.xserver.enable) using a Wayland-native Rofi prompt.
    # Required by ssh-agent for FIDO2/YubiKey (ED25519-SK) PIN and touch confirmation prompts.
    programs.ssh = {
      enableAskPassword = true;
      askPassword = toString (pkgs.writeShellScript "rofi-ssh-askpass" ''
        prompt="''${1:-SSH Passphrase}"
        case "''${SSH_ASKPASS_PROMPT:-}" in
          none)
            exec ${pkgs.rofi}/bin/rofi -e "$prompt"
            ;;
          confirm)
            ans="$(printf 'Yes\nNo\n' | ${pkgs.rofi}/bin/rofi -dmenu -i -p "$prompt")"
            [ "$ans" = "Yes" ]
            ;;
          *)
            exec ${pkgs.rofi}/bin/rofi -dmenu -password -p "$prompt" </dev/null
            ;;
        esac
      '');
    };

    # GDM Wayland display manager with Sway default, touchpad tap-to-click, and French AZERTY
    services.displayManager.gdm.enable = true;
    services.displayManager.defaultSession = "sway";

    environment.systemPackages = with pkgs; [
      material-cursors
      papirus-icon-theme
    ];

    programs.dconf.profiles.gdm.databases = [
      {
        settings = {
          "org/gnome/desktop/peripherals/touchpad" = {
            tap-to-click = true;
            tap-and-drag = false;
            tap-and-drag-lock = false;
          };
          "org/gnome/desktop/input-sources" = {
            sources = [ (lib.gvariant.mkTuple [ "xkb" "fr" ]) ];
            xkb-options = [ "eurosign:e" "compose:rctrl" ];
          };
          "org/gnome/desktop/interface" = {
            cursor-theme = "material_light_cursors";
            icon-theme = "Papirus-Dark";
            color-scheme = "prefer-dark";
          };
        };
      }
    ];

    # Wayland portals for screensharing (Firefox, Discord, Zoom) and file dialogs
    xdg.portal = {
      enable = true;
      wlr.enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.sway = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.Screencast" = [ "wlr" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };
    };
  };
}
