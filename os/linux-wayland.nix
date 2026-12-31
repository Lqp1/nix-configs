# Wayland (Sway) + GDM configuration for Linux workstations
{ lib, pkgs, ... }:

{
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
      hyprlock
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

  # PAM service for hyprlock: disable pam_fprintd here because hyprlock talks to fprintd
  # natively over D-Bus in parallel with password auth (just like GDM, zero timeout wait).
  security.pam.services.hyprlock.fprintAuth = false;

  # Re-enable SSH_ASKPASS (defaults to services.xserver.enable) using Seahorse's native GTK3 Wayland prompt.
  # Required by ssh-agent for FIDO2/YubiKey (ED25519-SK) PIN and touch confirmation prompts.
  programs.ssh = {
    enableAskPassword = true;
    askPassword = "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
  };

  # GDM Wayland display manager with Sway default, touchpad tap-to-click, and French AZERTY
  # GDM's login screen reads the keyboard layout from systemd-localed (/etc/X11/xorg.conf.d/00-keyboard.conf),
  # which NixOS generates from services.xserver.xkb even when services.xserver.enable is false.
  services.xserver.xkb = {
    layout = "fr";
    options = "eurosign:e,compose:rctrl";
  };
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
        "org/gnome/desktop/privacy" = {
          report-technical-problems = false;
          send-software-usage-stats = false;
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
}
