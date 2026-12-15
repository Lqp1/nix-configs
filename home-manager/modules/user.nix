{ config, pkgs, lib, ... }:

{
  # Default mime associations (replaces xdg-mime commands)
  xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "thunar.desktop" ];
      "application/pdf" = [ "org.gnome.Evince.desktop" ];
      "image/jpeg" = [ "org.xfce.ristretto.desktop" ];
      "image/png" = [ "org.xfce.ristretto.desktop" ];
      "text/plain" = [ "nvim.desktop" ];
    };
    associations.added = {
      "image/jpeg" = [ "org.gnome.gThumb.desktop" ];
    };
  };

  # Default terminal for Terminal=true .desktop entries (used by GLib/GIO, Thunar, portals)
  xdg.terminal-exec = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    settings = {
      default = [ "kitty.desktop" ];
    };
  };

  home.file = {
    ".smount/01personal" = {
      text = ''
        variables:
            pim: "prompt: Enter PIM:"
        mount_types:
            rclone:
                mount: rclone mount $src $target --daemon --vfs-cache-mode writes --dir-cache-time
                    10s --attr-timeout 1s --vfs-read-chunk-size 16M --vfs-cache-max-size 1G
                    --vfs-cache-max-age 30m
                umount: umount $target
            ssh:
                mount: ssh -o ControlMaster=auto -o ControlPath=${config.home.homeDirectory}/.ssh/cm-%C
                    -o ControlPersist=30s -o ServerAliveInterval=15 -o ServerAliveCountMax=3
                    -o ConnectTimeout=10 thomas@192.168.1.4 true && sshfs -o
                    ControlPath=${config.home.homeDirectory}/.ssh/cm-%C,reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,ConnectTimeout=10,idmap=user,uid=$uid,gid=$gid
                    thomas@192.168.1.4:$src $target
                umount: umount $target
            veracrypt:
                mount: veracrypt --text --mount -mro --fs-options=iocharset=utf8 --keyfiles=""
                    --pim=$pim $src $target
                umount: veracrypt --text --dismount $src
        mounts:
            home:
                src: .
                target: ${config.home.homeDirectory}/shares/home
                type: ssh
            share:
                src: assurancetourix:share
                target: ${config.home.homeDirectory}/shares/share
                type: rclone
            vault:
                expand: last-alpha
                src: ${config.home.homeDirectory}/Documents/Drive.hc*
                target: ${config.home.homeDirectory}/shares/vault
                type: veracrypt
      '';
    };
  } // (lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    "Bureau/tv.desktop" = {
      text = ''
        [Desktop Entry]
        Version=1.0
        Name=TV
        Type=Application
        Terminal=false
        Icon=video-x-generic
        Exec=vlc https://iptv-org.github.io/iptv/languages/fra.m3u
        Name[fr_FR.utf8]=TV
      '';
      executable = true;
    };

    "Bureau/Panoramix.desktop" = {
      text = ''
        [Desktop Entry]
        Version=1.0
        Type=Link
        Name=Panoramix
        Icon=network-server
        URL=smb://thomas@192.168.1.4/
        Name[fr_FR.utf8]=Panoramix
      '';
      executable = true;
    };
  }) // (lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    "Desktop/TV.command" = {
      text = ''
        #!/usr/bin/env bash
        open -a VLC "https://iptv-org.github.io/iptv/languages/fra.m3u"
      '';
      executable = true;
    };

    "Desktop/Panoramix.inetloc" = {
      text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
        	<key>URL</key>
        	<string>smb://thomas@192.168.1.4/</string>
        </dict>
        </plist>
      '';
    };
  });

  # SSH Jump Host configs.
  # Host-specific rules are dropped into ~/.ssh/config.d/ by external tooling.
  # The Include is emitted before any match block below, and ssh is
  # first-match-wins, so those files take precedence over anything set here.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "config.d/*" ];
  };

  # Autocreate mount points for smount and clone user repositories
  home.activation = {
    setupEnvironment = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.python3}/bin/python3 ${../scripts/setup-environment.py} --git-bin ${pkgs.git}/bin/git
    '';
  };
}
