# Base Linux config (headless)
{ config
, inputs
, lib
, pkgs
, ...
}:
let
  nameservers = [
    "80.67.169.12#ns0.fdn.fr"
    "80.67.169.40#ns1.fdn.fr"
    "2001:910:800::12#ns0.fdn.fr"
    "2001:910:800::40#ns1.fdn.fr"
  ];
in
{
  imports = [
    ../base.nix
    ./linux-tmpfs.nix
    ./linux-security.nix
    ./linux-polkit.nix
  ];

  options = {
    my.use-resolved = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to use systemd-resolved as the DNS resolver";
    };
  };

  config = {

    # Select internationalisation properties.
    i18n.defaultLocale = "fr_FR.UTF-8";
    console = {
      font = "Lat2-Terminus16";
      keyMap = "fr";
    };

    location = {
      latitude = 48.86;
      longitude = 2.333;
    };

    # Set your time zone.
    time.timeZone = "Europe/Paris";

    environment.enableAllTerminfo = true;
    environment.systemPackages = with pkgs; [
      powertop
      pciutils
      samba
      lshw
      usbutils
      hdparm
      lm_sensors
      iptraf-ng
      fwupd
    ];

    # List services that you want to enable:
    services.fstrim.enable = true;

    # systemd logrotate serrvice
    services.logrotate.enable = true;

    boot.loader.systemd-boot.configurationLimit = 5;
    boot.loader.grub.configurationLimit = 5;


    # Enable the various daemons
    services.openssh.enable = false;
    services.fwupd.enable = true;
    services.thermald.enable = true;

    services.acpid.enable = true;

    virtualisation.docker = {
      enable = false;
      rootless = {
        enable = true;
        setSocketVariable = true;
      };
    };

    networking.networkmanager = {
      enable = true;
      ethernet.macAddress = "random";
      wifi = {
        macAddress = "random";
        scanRandMacAddress = true;
      };
      # Enable IPv6 privacy extensions in NetworkManager.
      connectionConfig."ipv6.ip6-privacy" = 2;
      connectionConfig."connection.dns-over-tls" = 1;
      connectionConfig."connection.dnssec" = 1;
      dns = lib.mkIf config.my.use-resolved "systemd-resolved";
      settings = {
        connectivity = {
          uri = "http://nmcheck.gnome.org/check_network_status.txt";
          response = "NetworkManager is online";
          interval = 300;
        };
      };
    };

    services.resolved.enable = config.my.use-resolved;
    services.resolved.settings.Resolve = {
      DNSSEC = "true";
      DNSOverTLS = "true";
      LLMNR = "false";
      Domains = [ "~." ];
      DNS = nameservers;
      FallbackDNS = nameservers;
    };
    networking.nameservers = nameservers;


    programs.less.enable = true;
    programs.iotop.enable = true;

    hardware.enableRedistributableFirmware = true;

    nix.settings.max-jobs = 4;
    nix.settings.allowed-users = [ "@wheel" ];
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    system.activationScripts = {
      nixos-needsreboot = {
        supportsDryActivation = true;
        text = "${lib.getExe inputs.nixos-needsreboot.packages.${pkgs.stdenv.hostPlatform.system}.default} \"$systemConfig\" || true";
      };
    };
  };
}
