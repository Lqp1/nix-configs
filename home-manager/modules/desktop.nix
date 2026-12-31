{ config, pkgs, lib, inputs, ... }:

let
  inherit (import ./palette.nix { inherit lib; }) templateVars;
in
{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    keepassxc
    rofimoji
    fira-code
    nerd-fonts.fira-code
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    discord
    spotify
  ];

  # Native Home Manager notification daemon (Wayland native; shortcuts bound via dunstctl in Sway)
  services.dunst = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    settings = {
      global = {
        monitor = 0;
        follow = "keyboard";
        width = 300;
        height = "(0, 300)";
        origin = "top-right";
        offset = "(30, 20)";
        indicate_hidden = true;
        shrink = false;
        transparency = 0;
        separator_height = 2;
        padding = 8;
        horizontal_padding = 8;
        frame_width = 3;
        frame_color = templateVars."common_ui_color_palette.neutral.muted";
        separator_color = "frame";
        sort = true;
        idle_threshold = 120;
        font = "Noto Sans Mono 12";
        line_height = 0;
        markup = "full";
        format = "[%a] <b>%s</b>\\n%b";
        alignment = "left";
        show_age_threshold = 60;
        word_wrap = true;
        ellipsize = "middle";
        ignore_newline = false;
        stack_duplicates = true;
        hide_duplicate_count = false;
        show_indicators = true;
        icon_position = "left";
        max_icon_size = 32;
        sticky_history = true;
        history_length = 20;
        dmenu = "rofi -dmenu -p dunst:";
        browser = "xdg-open";
        always_run_script = true;
        title = "Dunst";
        class = "Dunst";
        corner_radius = 5;
        mouse_left_click = "close_current";
        mouse_middle_click = "close_all";
        mouse_right_click = "do_action";
      };
      experimental = {
        per_monitor_dpi = false;
      };
      urgency_low = {
        background = templateVars."common_ui_color_palette.blue.background";
        foreground = templateVars."common_ui_color_palette.neutral.muted";
        timeout = 10;
      };
      urgency_normal = {
        background = templateVars."common_ui_color_palette.blue.surface";
        foreground = templateVars."common_ui_color_palette.neutral.text";
        timeout = 10;
      };
      urgency_critical = {
        background = templateVars."common_ui_color_palette.status.red";
        foreground = templateVars."common_ui_color_palette.neutral.text";
        frame_color = templateVars."common_ui_color_palette.status.red_urgent";
        timeout = 0;
      };
    };
  };

  programs.kitty = {
    enable = true;
    font = {
      name = "Fira Code Regular";
      size = 15.0;
    };
    settings = {
      scrollback_lines = 2000;
      scrollback_pager_history_size = 300;
      term = "xterm-kitty";
      shell_integration = "enabled";
      show_hyperlink_targets = "yes";
      enable_audio_bell = "no";
      visual_bell_duration = "0.0";
      cursor_blink_interval = "0.5";
      cursor_stop_blinking_after = 5;
      mouse_hide_wait = 5;
      click_interval = "0.5";
      select_by_word_characters = ":@-./_~?&=%+#";
      strip_trailing_spaces = "smart";
      open_url_with = "default";
      allow_hyperlinks = "ask";
      notify_on_cmd_finish = "unfocused 10.0 notify";
      update_check_interval = 0;

      mark1_background = "gray";
      mark2_background = "orange";
      mark3_background = "red";

      enabled_layouts = "Tall, Fat, Grid, Splits, Stack";

      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
      tab_bar_background = templateVars."common_ui_color_palette.blue.background";
      active_tab_foreground = templateVars."common_ui_color_palette.blue.background";
      active_tab_background = templateVars."common_ui_color_palette.blue.focus";
      active_tab_font_style = "bold";
      inactive_tab_foreground = templateVars."common_ui_color_palette.neutral.muted";
      inactive_tab_background = templateVars."common_ui_color_palette.blue.surface";
      inactive_tab_font_style = "normal";
      tab_title_template = " {index}: {title} ";
      active_tab_title_template = " {fmt.bold}{index}: {title}{fmt.nobold} ";

      custom_shaders = "dim-inactive-windows";

      disable_ligatures = "cursor";

      bold_font = "Fira Code Bold";
      italic_font = "Fira Code Light";
      bold_italic_font = "Fira Code SemiBold";

      macos_option_as_alt = "left";

      background = templateVars."common_ui_color_palette.blue.background";
      background_opacity = "0.94";
      foreground = templateVars."common_ui_color_palette.terminal.foreground";
      cursor = templateVars."common_ui_color_palette.blue.focus";
      selection_background = templateVars."common_ui_color_palette.blue.surface_alt";
      selection_foreground = templateVars."common_ui_color_palette.terminal.foreground";

      color0 = templateVars."common_ui_color_palette.blue.background";
      color1 = templateVars."common_ui_color_palette.terminal.red";
      color2 = templateVars."common_ui_color_palette.terminal.green";
      color3 = templateVars."common_ui_color_palette.terminal.yellow";
      color4 = templateVars."common_ui_color_palette.blue.focus";
      color5 = templateVars."common_ui_color_palette.terminal.magenta";
      color6 = templateVars."common_ui_color_palette.terminal.cyan";
      color7 = templateVars."common_ui_color_palette.terminal.white";
      color8 = templateVars."common_ui_color_palette.blue.surface_alt";
      color9 = templateVars."common_ui_color_palette.terminal.orange";
      color10 = templateVars."common_ui_color_palette.terminal.muted_green";
      color11 = templateVars."common_ui_color_palette.terminal.muted_yellow";
      color12 = templateVars."common_ui_color_palette.blue.focus_light";
      color13 = templateVars."common_ui_color_palette.terminal.violet";
      color14 = templateVars."common_ui_color_palette.neutral.muted";
      color15 = templateVars."common_ui_color_palette.terminal.bright_white";
    };
    keybindings = {
      "ctrl+shift+r" = "focus_visible_window";
      "f1" = "create_marker";
      "f2" = "toggle_marker function kitty-hintsconfig/kitty-hintsconfig.py";
      "ctrl+p" = "scroll_to_mark prev";
      "ctrl+n" = "scroll_to_mark next";
      "ctrl+shift+semicolon" = "kitten unicode_input --tab name";
      "ctrl+shift+colon" = "kitty_shell window";
      "f4" = "launch --allow-remote-control kitty +kitten broadcast";
      "ctrl+shift+o" = "kitten hints --customize-processing ~/.config/kitty/kitty-hintsconfig/kitty-hintsconfig.py";
      "ctrl+shift+e" = "kitten hints --type url";
      "ctrl+shift+y" = "kitten hints --type hyperlink";
      "ctrl+shift+p>f" = "kitten hints --type path --program -";
      "ctrl+shift+p>l" = "kitten hints --type line --program -";
      "ctrl+shift+p>w" = "kitten hints --type word --program -";
      "ctrl+shift+p>n" = "kitten hints --type linenum";
      "f3" = "kitten themes";
      "ctrl+shift+h" = "show_scrollback";
      "ctrl+shift+j" = "next_window";
      "ctrl+shift+k" = "previous_window";
      "ctrl+shift+f" = "move_window_forward";
      "ctrl+shift+l" = "next_layout";
      "ctrl+shift+d" = "detach_tab";
      "ctrl+shift+w" = "close_tab";
      "ctrl+shift+q" = "close_window";
      "ctrl+shift+a" = "set_tab_title";
      "ctrl+shift+z" = "toggle_window_title_bars";
      "f5" = "toggle_layout stack";
    };
    extraConfig = ''
      font_features FiraCode +ss03 +ss05 +ss07
      font_features FiraCode-Regular +ss03 +ss05 +ss07
      font_features FiraCode-Bold +ss03 +ss05 +ss07
      font_features FiraCode-Light +ss03 +ss05 +ss07
      font_features FiraCode-SemiBold +ss03 +ss05 +ss07
      include local.conf
    '';
  };

  programs.rofi = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
    settings = {
      font = "Noto Sans Medium 12";
      show-icons = true;
    };
    theme =
      let
        inherit (config.lib.formats.rasi) mkLiteral;
      in
      {
        "*" = {
          background = mkLiteral "${templateVars."common_ui_color_palette.blue.background"}";
          lightbg = mkLiteral "${templateVars."common_ui_color_palette.blue.surface_alt"}";
          lightfg = mkLiteral "${templateVars."common_ui_color_palette.blue.surface"}";
          foreground = mkLiteral "${templateVars."common_ui_color_palette.neutral.muted"}";
          separatorcolor = mkLiteral "${templateVars."common_ui_color_palette.neutral.muted"}";
          blue = mkLiteral "${templateVars."common_ui_color_palette.blue.focus"}";
          red = mkLiteral "${templateVars."common_ui_color_palette.status.red"}";

          background-color = mkLiteral "var(background)";
          border-color = mkLiteral "var(separatorcolor)";

          normal-background = mkLiteral "var(lightfg)";
          normal-foreground = mkLiteral "var(foreground)";

          alternate-normal-background = mkLiteral "var(lightbg)";
          alternate-normal-foreground = mkLiteral "var(foreground)";

          selected-normal-background = mkLiteral "var(blue)";
          selected-normal-foreground = mkLiteral "var(background)";

          urgent-background = mkLiteral "var(red)";
          urgent-foreground = mkLiteral "var(foreground)";
          selected-urgent-background = mkLiteral "var(red)";
          selected-urgent-foreground = mkLiteral "var(background)";
          alternate-urgent-background = mkLiteral "var(red)";
          alternate-urgent-foreground = mkLiteral "var(foreground)";

          active-background = mkLiteral "var(blue)";
          active-foreground = mkLiteral "var(foreground)";
          selected-active-background = mkLiteral "var(blue)";
          selected-active-foreground = mkLiteral "var(background)";
          alternate-active-background = mkLiteral "var(blue)";
          alternate-active-foreground = mkLiteral "var(foreground)";
        };

        "window" = {
          background-color = mkLiteral "${templateVars."common_ui_color_palette.blue.background"}E8";
          border-radius = 10;
          border = 1;
          border-color = mkLiteral "var(blue)";
          width = mkLiteral "50%";
          location = mkLiteral "center";
          anchor = mkLiteral "center";
        };

        "mainbox" = {
          border = 0;
          padding = 0;
        };

        "inputbar" = {
          background-color = mkLiteral "var(background)";
          text-color = mkLiteral "var(foreground)";
          spacing = 2;
          padding = 12;
          children = map mkLiteral [ "prompt" "entry" "case-indicator" ];
        };

        "entry" = {
          text-color = mkLiteral "var(foreground)";
        };

        "prompt" = {
          text-color = mkLiteral "var(foreground)";
        };

        "case-indicator" = {
          text-color = mkLiteral "var(separatorcolor)";
        };

        "listview" = {
          background-color = mkLiteral "var(background)";
          border = 0;
          padding = 4;
          spacing = 2;
          layout = mkLiteral "vertical";
          dynamic = true;
          cycle = true;
        };

        "element" = {
          background-color = mkLiteral "transparent";
          text-color = mkLiteral "var(foreground)";
          padding = mkLiteral "6px 12px";
          border-radius = 4;
          border = 0;
        };

        "element normal.normal" = {
          background-color = mkLiteral "var(normal-background)";
          text-color = mkLiteral "var(normal-foreground)";
        };

        "element selected" = {
          background-color = mkLiteral "var(blue)";
          text-color = mkLiteral "var(background)";
        };

        "element selected.normal" = {
          background-color = mkLiteral "var(selected-normal-background)";
          text-color = mkLiteral "var(selected-normal-foreground)";
        };

        "element selected.urgent" = {
          background-color = mkLiteral "var(selected-urgent-background)";
          text-color = mkLiteral "var(selected-urgent-foreground)";
        };

        "element selected.active" = {
          background-color = mkLiteral "var(selected-active-background)";
          text-color = mkLiteral "var(selected-active-foreground)";
        };

        "element alternate" = {
          background-color = mkLiteral "var(lightbg)";
        };

        "element alternate.normal" = {
          background-color = mkLiteral "var(alternate-normal-background)";
          text-color = mkLiteral "var(alternate-normal-foreground)";
        };

        "element urgent" = {
          background-color = mkLiteral "var(red)";
          text-color = mkLiteral "var(foreground)";
        };

        "element-text" = {
          background-color = mkLiteral "transparent";
          text-color = mkLiteral "inherit";
        };

        "element-icon" = {
          background-color = mkLiteral "transparent";
          text-color = mkLiteral "inherit";
        };

        "scrollbar" = {
          handle-color = mkLiteral "var(blue)";
          handle-width = 4;
        };

        "button" = {
          background-color = mkLiteral "var(lightbg)";
          text-color = mkLiteral "var(foreground)";
        };

        "button selected" = {
          background-color = mkLiteral "var(blue)";
          text-color = mkLiteral "var(background)";
        };

        "mode-switcher" = {
          background-color = mkLiteral "var(lightbg)";
          spacing = 2;
          padding = 6;
        };

        "message" = {
          background-color = mkLiteral "var(lightbg)";
          text-color = mkLiteral "var(foreground)";
          border = 0;
        };
      };
  };

  home.pointerCursor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    name = "material_light_cursors";
    package = pkgs.material-cursors;
    # Keep x11 cursor theme for XWayland apps alongside GTK
    x11.enable = true;
    gtk.enable = true;
  };

  # Additional static config files from common_ui files
  home.file.".sshbashrc".source = ../templates/kitty-ssh-bashrc;
  home.file.".sshaliases/.keep".text = "";
  xdg.configFile."kitty/ssh.conf".source = ../templates/kitty-ssh.conf;

  # Clone/fetch kitty-hintsconfig
  xdg.configFile."kitty/kitty-hintsconfig".source = pkgs.runCommand "kitty-hintsconfig-patched" { } ''
    mkdir -p $out
    cp -r ${inputs.kitty-hintsconfig}/* $out/
    chmod +w $out/kitty-hintsconfig.py
    substituteInPlace $out/kitty-hintsconfig.py \
      --replace "'/run/current-system/sw/bin/python'" "'${pkgs.python3.withPackages (ps: [ ps.pyyaml ])}/bin/python'"
  '';

  # GTK theme configuration
  gtk = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    theme = {
      name = "Arc-Dark";
      package = pkgs.arc-theme;
    };
    font = {
      name = "Noto Sans 12";
    };
    gtk2.extraConfig = "gtk-key-theme-name = \"Emacs\"";
    gtk3.extraConfig = {
      gtk-key-theme-name = "Emacs";
    };
    gtk3.extraCss = ''
      /* Thunar interface styling */
      .thunar .sidebar treeview {
        background-color: #00252e;
        padding: 4px 0;
      }
      .thunar .sidebar row {
        padding: 4px 6px;
      }
      .thunar .path-bar button {
        border-radius: 4px;
        margin: 1px 2px;
        padding: 2px 8px;
      }
      .thunar treeview:selected,
      .thunar .view:selected {
        background-color: #1E88E5;
        color: #FFFFFF;
      }
    '';
    gtk4.extraConfig = {
      gtk-key-theme-name = "Emacs";
    };
  };

  dconf.settings = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    "org/gnome/desktop/privacy" = {
      report-technical-problems = false;
      send-software-usage-stats = false;
    };
  };

  # Thunar Custom Actions (User Custom Actions - uca.xml)
  xdg.configFile."Thunar/uca.xml" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    force = true;
    text = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <actions>
        <action>
          <icon>system-search</icon>
          <name>Search Files Here</name>
          <unique-id>search-files-here</unique-id>
          <command>catfish --path=%f</command>
          <description>Deep search for files and text content in folder</description>
          <patterns>*</patterns>
          <directories/>
        </action>
        <action>
          <icon>utilities-terminal</icon>
          <name>Open Terminal Here</name>
          <unique-id>open-terminal-here</unique-id>
          <command>kitty --directory %f</command>
          <description>Open Kitty terminal at current location</description>
          <patterns>*</patterns>
          <directories/>
        </action>
        <action>
          <icon>nvim</icon>
          <name>Edit with Neovim</name>
          <unique-id>edit-with-neovim</unique-id>
          <command>kitty -e nvim %F</command>
          <description>Open selected file(s) in Neovim</description>
          <patterns>*</patterns>
          <other-files/>
          <text-files/>
        </action>
        <action>
          <icon>document-open-recent</icon>
          <name>Compare with Neovim</name>
          <unique-id>compare-with-neovim</unique-id>
          <command>kitty -e nvim -d %F</command>
          <description>Compare selected files side-by-side in Neovim</description>
          <patterns>*</patterns>
          <other-files/>
          <text-files/>
        </action>
        <action>
          <icon>edit-copy</icon>
          <name>Copy Path</name>
          <unique-id>copy-file-path</unique-id>
          <command>sh -c 'wl-copy -n -- "$*"' _ %F</command>
          <description>Copy absolute path of selected file(s) to clipboard</description>
          <patterns>*</patterns>
          <directories/>
          <audio-files/>
          <image-files/>
          <other-files/>
          <text-files/>
          <video-files/>
        </action>
        <action>
          <icon>dialog-password</icon>
          <name>Compute SHA-256</name>
          <unique-id>compute-sha256</unique-id>
          <command>sh -c 'sha=$(sha256sum "$1" | cut -d" " -f1); wl-copy -n -- "$sha"; notify-send -a Thunar "SHA-256 Checksum" "$sha"' _ %f</command>
          <description>Compute SHA-256 checksum and copy to clipboard</description>
          <patterns>*</patterns>
          <audio-files/>
          <image-files/>
          <other-files/>
          <text-files/>
          <video-files/>
        </action>
        <action>
          <icon>security-high</icon>
          <name>Scan with ClamAV</name>
          <unique-id>scan-with-clamav</unique-id>
          <command>sh -c 'out=$(clamdscan --multiscan --fdpass "$@" 2&gt;&amp;1); ret=$?; if [ $ret -eq 0 ]; then notify-send -a ClamAV -i security-high "ClamAV Scan: Clean" "No threats found in:\n$*"; elif [ $ret -eq 1 ]; then notify-send -u critical -a ClamAV -i security-low "ClamAV Alert: Threat Detected!" "$out"; else notify-send -u critical -a ClamAV -i dialog-error "ClamAV Scan Error" "$out"; fi' _ %F</command>
          <description>Scan selected file(s) or folder with ClamAV daemon and report status</description>
          <patterns>*</patterns>
          <directories/>
          <audio-files/>
          <image-files/>
          <other-files/>
          <text-files/>
          <video-files/>
        </action>
      </actions>
    '';
  };

  # Thunar Xfconf Preferences (Default Details view, ISO dates, folders first)
  xdg.configFile."xfce4/xfconf/xfce-perchannel-xml/thunar.xml" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    force = true;
    text = ''
      <?xml version="1.0" encoding="UTF-8"?>
      <channel name="thunar" version="1.0">
        <property name="last-view" type="string" value="ThunarDetailsView"/>
        <property name="last-location-bar" type="string" value="ThunarLocationButtons"/>
        <property name="last-show-hidden" type="bool" value="false"/>
        <property name="last-sort-column" type="string" value="THUNAR_COLUMN_NAME"/>
        <property name="last-sort-order" type="string" value="GTK_SORT_ASCENDING"/>
        <property name="misc-date-style" type="string" value="THUNAR_DATE_STYLE_ISO"/>
        <property name="misc-folders-first" type="bool" value="true"/>
        <property name="misc-show-delete-action" type="bool" value="true"/>
      </channel>
    '';
  };

  # Cocoa KeyBindings (Darwin specific)
  home.file."Library/KeyBindings/DefaultKeyBinding.dict" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text =
      let
        original = builtins.readFile "${inputs.emacs-keybindings-in-osx}/DefaultKeybinding.dict";
        patchedLines = ''
          "\Uf72b"  = "moveToEndOfDocument:"; // End
          "\Uf72c"  = "pageUp:"; // PageUp
          "\Uf72d"  = "pageDown:"; // PageDown
          "\Uf729"  = "moveToBeginningOfDocument:"; // Home
          "$\Uf729" = "moveToBeginningOfDocumentAndModifySelection:"; // Shift+Home
          "$\Uf72b" = "moveToEndOfDocumentAndModifySelection:"; // Shift+End
        '';
      in
      builtins.replaceStrings [ "{\n" ] [ "{\n${patchedLines}" ] original;
  };
}
