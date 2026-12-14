{ pkgs, inputs, ... }:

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
      permissions = {
        allow = [
          "command(git status)"
          "command(git diff)"
        ];
      };
    };
    force = true;
  };
}
