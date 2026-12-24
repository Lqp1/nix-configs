{ config
, pkgs
, inputs
, ...
}:

{
  home.packages = [
    inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli
  ];

  home.file.".gemini/antigravity-cli/settings.json" = {
    text = builtins.toJSON {
      enableTerminalSandbox = true;
      toolPermission = "request-review";
      allowNonWorkspaceAccess = false;
      artifactReviewPolicy = "asks-for-review";
      colorScheme = "solarized dark";
      altScreenMode = "always";
      copyOnSelect = true;
      usageIndicators = [
        "context"
        "quota"
        "reset"
      ];
      permissions = {
        allow = [
          "command(git status)"
          "command(git diff)"
          "read_file(/nix/store)"
          "read_file(/nix/var/nix/profiles)"
          "read_file(/run/current-system)"
          "read_file(${config.home.homeDirectory}/.nix-profile)"
          "read_file(${config.home.homeDirectory}/.local/state/nix/profiles)"
        ];
      };
    };
    force = true;
  };
}
