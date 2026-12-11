{ inputs, pkgs, ... }:
let
  nixPath = [
    "nixpkgs=flake:nixpkgs"
    "nixpkgs-unstable=flake:nixpkgs-unstable"
  ];
in
{
  imports = [
    ./hacks.nix
  ];

  environment.systemPackages = with pkgs; [
    coreutils
    curl
    git
    home-manager
    htop
    less
    lsof
    gnutar
    gnused
    gnugrep
    p7zip
    unzip
    vim
  ];

  programs.zsh.enable = true;
  nix.channel.enable = false;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Pin both flakes (nix shell ...) and legacy <nixpkgs> / nix-shell lookups
  # to the system's flake inputs via /etc/nix/registry.json so live shells
  # follow switches without stale store paths.
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  nix.registry.nixpkgs-unstable.flake = inputs.nixpkgs-unstable;
  nix.nixPath = nixPath;
  nix.settings.nix-path = nixPath;
  nix.optimise.automatic = true;
  nix.settings.auto-optimise-store = false;
  nixpkgs.config.allowUnfree = true;

  # Set Git commit hash for darwin-version.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
}
