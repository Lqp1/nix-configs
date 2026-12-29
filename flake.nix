{
  description = "Personal system flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    smount.url = "github:lqp1/smount/main";
    smount.inputs.nixpkgs.follows = "nixpkgs";

    sofka.url = "github:nklmilojevic/sofka";
    sofka.inputs.nixpkgs.follows = "nixpkgs";

    nixos-needsreboot.url = "git+https://codeberg.org/Mynacol/nixos-needsreboot.git";
    nixos-needsreboot.inputs.nixpkgs.follows = "nixpkgs";

    flake-utils.url = "github:numtide/flake-utils";
    jail-nix.url = "sourcehut:~alexdavid/jail.nix";

    antigravity-nix.url = "github:jacopone/antigravity-nix";
    antigravity-nix.inputs.nixpkgs.follows = "nixpkgs";
    antigravity-nix.inputs.flake-utils.follows = "flake-utils";

    kitty-hintsconfig.url = "github:Lqp1/kitty-hintsconfig";
    kitty-hintsconfig.flake = false;

    eza-themes = {
      url = "github:eza-community/eza-themes";
      flake = false;
    };

    vim-solarized8 = {
      url = "github:lifepillar/vim-solarized8";
      flake = false;
    };

    fzf-git = {
      url = "github:junegunn/fzf-git.sh";
      flake = false;
    };

    emacs-keybindings-in-osx = {
      url = "github:fkchang/emacs-keybindings-in-osx";
      flake = false;
    };
  };

  outputs =
    inputs@{ self
    , nixpkgs
    , nixpkgs-unstable
    , nix-darwin
    , nixos-hardware
    , flake-utils
    , ...
    }:
    let
      unstableOverlay = _final: prev: {
        unstable = import nixpkgs-unstable {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        };
      };

      overlayModule = {
        nixpkgs.overlays = [ unstableOverlay ];
      };

      commonSpecialArgs = { inherit inputs; };

      # NixOS system on linux with the workstation profile.
      mkLinuxWorkstation = { system ? "x86_64-linux", extraModules ? [ ] }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = commonSpecialArgs;
          modules = [
            overlayModule
            ./os/linux-workstation.nix
          ] ++ extraModules;
        };

      # NixOS test VM (no workstation profile).
      mkTestVm = { system, extraModules ? [ ] }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = commonSpecialArgs;
          modules = [
            overlayModule
            ./os/linux-base.nix
            ./hosts/vm.nix
          ] ++ extraModules;
        };

      # Run-vm wrapper built with aarch64-darwin pkgs + HVF acceleration,
      # so `nix build .#vmImage` on macOS yields a native darwin script.
      darwinVmHostModule = {
        virtualisation.host.pkgs = import nixpkgs {
          system = "aarch64-darwin";
          config.allowUnfree = true;
        };
        virtualisation.qemu.options = [
          "-machine virt,accel=hvf,highmem=on"
          "-cpu host"
        ];
      };

      # Wraps the run-vm script so the disk image lands outside the current
      # directory. NIX_DISK_IMAGE still overrides the location.
      mkVmRunner = nixos:
        let
          inherit (nixos.config.system) name build;
          hostPkgs = nixos.config.virtualisation.host.pkgs;
        in
        hostPkgs.writeShellScriptBin "run-test-vm" ''
          set -euo pipefail
          umask 077
          export NIX_DISK_IMAGE="''${NIX_DISK_IMAGE:-''${XDG_STATE_HOME:-$HOME/.local/state}/nix-configs/${name}.qcow2}"
          ${hostPkgs.coreutils}/bin/mkdir -p "$(${hostPkgs.coreutils}/bin/dirname "$NIX_DISK_IMAGE")"
          exec ${build.vm}/bin/run-${name}-vm "$@"
        '';
    in
    flake-utils.lib.eachDefaultSystem
      (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ unstableOverlay ];
        };
      in
      {
        formatter = pkgs.nixpkgs-fmt;

        checks = import ./checks.nix {
          inherit self inputs pkgs system;
          inherit (nixpkgs) lib;
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            deadnix
            omnix
            shellcheck
            statix
          ];

          shellHook = ''
            echo "Nix config dev shell (${system})"
            echo "Useful commands:"
            echo "  nix fmt"
            echo "  deadnix ."
            echo "  statix check ."
            echo "  nix flake check"
            echo "  om ci"
          '';
        };
      })
    // {
      darwinConfigurations."FV3Y4FYJ31" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = commonSpecialArgs;
        modules = [
          overlayModule
          ./os/darwin.nix
          ./hosts/FV3Y4FYJ31.nix
        ];
      };

      nixosConfigurations = {

        "thomas-x1gen9" = mkLinuxWorkstation {
          extraModules = [
            ./hosts/x1gen9.nix
            nixos-hardware.nixosModules.lenovo-thinkpad-x1-9th-gen
          ];
        };

        "thomas-t460" = mkLinuxWorkstation {
          extraModules = [
            ./hosts/t460.nix
            nixos-hardware.nixosModules.lenovo-thinkpad-t460
          ];
        };

        test-vm = mkTestVm { system = "x86_64-linux"; };

        test-vm-darwin = mkTestVm {
          system = "aarch64-linux";
          extraModules = [ darwinVmHostModule ];
        };
      };

      packages.x86_64-linux.vmImage = mkVmRunner self.nixosConfigurations.test-vm;
      packages.aarch64-darwin.vmImage = mkVmRunner self.nixosConfigurations.test-vm-darwin;
    };
}
