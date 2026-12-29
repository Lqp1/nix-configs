({ modulesPath, lib, ... }: {
  imports = [
    "${modulesPath}/virtualisation/qemu-vm.nix"
  ];
  virtualisation =
    {
      cores = 2;
      diskSize = 20 * 1024;
      memorySize = 2048;
      forwardPorts = [{ from = "host"; host.address = "127.0.0.1"; host.port = 2222; guest.port = 22; }];
      graphics = false;
    };

  services = {
    thermald.enable = lib.mkForce false;
    openssh.enable = lib.mkForce true;
    openssh.settings.PasswordAuthentication = true;
    getty.autologinUser = "admin";
    qemuGuest.enable = true;
    spice-vdagentd.enable = true;
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    initialHashedPassword = "$y$j9T$C6saF1jLcaKQVFZXjpVCt.$CB81YdnzoQb1dej/uSTBAq8aQkF840oAMwIk2bbGJU/";
    openssh.authorizedKeys.keys = [ ];
  };
})
