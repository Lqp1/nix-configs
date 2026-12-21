{ self
, inputs
, pkgs
, lib
, system
,
}:
let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  isX86Linux = system == "x86_64-linux";

  # Rendered Sway config from palette.nix + sway.j2 (works on all platforms)
  palette = import ./home-manager/modules/palette.nix { inherit lib; };
  renderedSwayConfig = pkgs.writeText "sway-config" (
    palette.templateFile ./home-manager/templates/sway.j2 (
      palette.templateVars
      // {
        wallpaper_path = pkgs.nixos-artwork.wallpapers.moonscape.gnomeFilePath;
      }
    )
  );

  x1gen9Config = self.nixosConfigurations.thomas-x1gen9.config;
  x1gen9Hm = x1gen9Config.home-manager.users.thomas;
  darwinHm = self.darwinConfigurations.FV3Y4FYJ31.config.home-manager.users."t.lange";

  # Evaluated Sway config on x86_64-linux (actual Home Manager output); fallback on other Linux arches
  swayConfigToCheck =
    if isX86Linux then
      x1gen9Hm.xdg.configFile."sway/config".source
    else
      renderedSwayConfig;

  docker-clean = pkgs.callPackage ./derivations/docker-clean { };
  usbguard-select = pkgs.callPackage ./derivations/usbguard-select { };

  pythonWithYaml = pkgs.python3.withPackages (ps: [ ps.pyyaml ]);
  pythonWithFlake8 = pkgs.python3.withPackages (ps: [ ps.flake8 ]);

  # Pure string extraction of generated XML/JSON/YAML files across Linux & Darwin configs.
  # Using .text (rather than .source) lets us validate both Linux and Darwin generated
  # configs on any host architecture without triggering cross-platform builds.
  generatedXmlFiles = {
    "linux-thunar-uca.xml" = x1gen9Hm.xdg.configFile."Thunar/uca.xml".text;
    "linux-thunar-xfconf.xml" = x1gen9Hm.xdg.configFile."xfce4/xfconf/xfce-perchannel-xml/thunar.xml".text;
    "linux-initrd-fonts.conf" = x1gen9Config.boot.initrd.systemd.contents."/etc/fonts/fonts.conf".text;
    "darwin-panoramix.inetloc" = darwinHm.home.file."Desktop/Panoramix.inetloc".text;
  };

  generatedJsonFiles = {
    "linux-waybar-info-config.json" = x1gen9Hm.xdg.configFile."waybar/info-config.jsonc".text;
    "linux-antigravity-settings.json" = x1gen9Hm.home.file.".gemini/antigravity-cli/settings.json".text;
    "darwin-antigravity-settings.json" = darwinHm.home.file.".gemini/antigravity-cli/settings.json".text;
  };

  generatedYamlFiles = {
    "linux-smount-01personal.yml" = x1gen9Hm.home.file.".smount/01personal".text;
    "darwin-smount-01personal.yml" = darwinHm.home.file.".smount/01personal".text;
  };

  writeFileMap = dir: files:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList
        (name: content: ''
          cp ${pkgs.writeText name content} "${dir}/${name}"
        '')
        files
    );
in
{
  # 1. Nix formatting & static analysis
  nix-fmt = pkgs.runCommand "check-nix-fmt"
    {
      nativeBuildInputs = [ pkgs.nixpkgs-fmt ];
    } ''
    nixpkgs-fmt --check ${self}
    touch $out
  '';

  nix-deadnix = pkgs.runCommand "check-nix-deadnix"
    {
      nativeBuildInputs = [ pkgs.deadnix ];
    } ''
    deadnix --fail --exclude derivations/lunchy/gemset.nix ${self}
    touch $out
  '';

  nix-statix = pkgs.runCommand "check-nix-statix"
    {
      nativeBuildInputs = [ pkgs.statix ];
    } ''
    statix check --config ${self}/statix.toml ${self}
    touch $out
  '';

  # 2. Shell script linting
  shellcheck = pkgs.runCommand "check-shellcheck"
    {
      nativeBuildInputs = [ pkgs.shellcheck ];
    } ''
    shellcheck -s bash ${self}/scripts/* ${self}/files/sudo ${docker-clean}/bin/docker-clean
    ${lib.optionalString isLinux ''
      shellcheck ${usbguard-select}/bin/usbguard-select
    ''}
    ${lib.optionalString isX86Linux ''
      shellcheck \
        ${x1gen9Hm.xdg.configFile."sway/lock.sh".source} \
        ${x1gen9Hm.xdg.configFile."sway/rofi-window.sh".source} \
        ${x1gen9Hm.xdg.configFile."sway/sway-input.sh".source} \
        ${(builtins.head x1gen9Config.networking.networkmanager.dispatcherScripts).source}
    ''}
    touch $out
  '';

  # 3. Python syntax & lint
  python-lint = pkgs.runCommand "check-python-lint"
    {
      nativeBuildInputs = [ pythonWithFlake8 ];
    } ''
    py_files=(
      ${self}/home-manager/scripts/setup-environment.py
      ${self}/home-manager/templates/waybar-info.py
      ${self}/home-manager/templates/waybar-custom
    )
    export PYTHONPYCACHEPREFIX="$TMPDIR/pycache"
    python3 -m py_compile "''${py_files[@]}"
    flake8 --max-line-length=120 "''${py_files[@]}"
    touch $out
  '';

  # 4. Template placeholder verification (no unreplaced {{ ... }} tokens)
  templates = pkgs.runCommand "check-templates"
    {
      nativeBuildInputs = [ pkgs.gnugrep ];
    } ''
    check_file() {
      local label="$1"
      local file="$2"
      if grep -nE '\{\{|\}\}' "$file"; then
        echo "ERROR: Unreplaced template placeholder found in $label" >&2
        exit 1
      fi
    }

    check_file "rendered sway.j2" ${renderedSwayConfig}
    ${lib.optionalString isX86Linux ''
      check_file "evaluated x1gen9 sway/config" ${x1gen9Hm.xdg.configFile."sway/config".source}
    ''}
    touch $out
  '';

  # 5. XML, JSON, and YAML config well-formedness
  config-formats = pkgs.runCommand "check-config-formats"
    {
      nativeBuildInputs = [ pythonWithYaml ];
    } ''
    mkdir -p work/xml work/json work/yaml

    ${writeFileMap "work/xml" generatedXmlFiles}
    ${writeFileMap "work/json" generatedJsonFiles}
    ${writeFileMap "work/yaml" generatedYamlFiles}
    ${lib.optionalString isX86Linux ''
      cp ${x1gen9Hm.xdg.configFile."waybar/config".source} work/json/linux-waybar-config.json
    ''}

    cp ${inputs.eza-themes}/themes/gruvbox-dark.yml work/yaml/eza-theme.yml
    for f in ${self}/.github/dependabot.yml ${self}/.github/workflows/*.yml; do
      [ -f "$f" ] && cp "$f" "work/yaml/github-$(basename "$f")"
    done

    python3 - <<'EOF'
    import glob
    import json
    import sys
    import xml.etree.ElementTree as ET
    import yaml

    errors = []

    for path in sorted(glob.glob("work/xml/*")):
        try:
            ET.parse(path)
        except Exception as e:
            errors.append(f"XML {path}: {e}")

    for path in sorted(glob.glob("work/json/*")):
        try:
            with open(path, encoding="utf-8") as f:
                json.load(f)
        except Exception as e:
            errors.append(f"JSON {path}: {e}")

    for path in sorted(glob.glob("work/yaml/*")):
        try:
            with open(path, encoding="utf-8") as f:
                data = yaml.safe_load(f)
            if data is None:
                errors.append(f"YAML {path}: parsed as empty/None")
        except Exception as e:
            errors.append(f"YAML {path}: {e}")

    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        sys.exit(1)

    print(
        f"Validated {len(glob.glob('work/xml/*'))} XML, "
        f"{len(glob.glob('work/json/*'))} JSON, and "
        f"{len(glob.glob('work/yaml/*'))} YAML configs."
    )
    EOF
    touch $out
  '';
}
  // lib.optionalAttrs isLinux {
  # 6. Headless Sway configuration syntax validation
  sway-config = pkgs.runCommand "check-sway-config"
    {
      nativeBuildInputs = [ pkgs.sway-unwrapped ];
    } ''
    export HOME="$TMPDIR"
    export XDG_RUNTIME_DIR="$TMPDIR/runtime"
    mkdir -p "$XDG_RUNTIME_DIR"
    export WLR_BACKENDS=headless
    export WLR_RENDERER=pixman
    export WLR_LIBINPUT_NO_DEVICES=1

    sway -C -c ${swayConfigToCheck}
    touch $out
  '';
}
