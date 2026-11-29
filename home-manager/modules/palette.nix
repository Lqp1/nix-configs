{ lib }:

let
  templateFile = path: vars:
    let
      names = builtins.attrNames vars;
      placeholders = map (name: "{{ " + name + " }}") names;
      values = map (name: toString vars.${name}) names;
    in
    lib.replaceStrings placeholders values (builtins.readFile path);

  templateVars = {
    "common_ui_color_palette.blue.background" = "#002028";
    "common_ui_color_palette.blue.surface" = "#073642";
    "common_ui_color_palette.blue.surface_alt" = "#0A4555";
    "common_ui_color_palette.blue.dark" = "#1565C0";
    "common_ui_color_palette.blue.base" = "#1E88E5";
    "common_ui_color_palette.blue.focus" = "#42A5F5";
    "common_ui_color_palette.blue.focus_light" = "#90CAF9";
    "common_ui_color_palette.blue.focus_alt" = "#64B5F6";
    "common_ui_color_palette.blue.light" = "#039BE5";
    "common_ui_color_palette.neutral.text" = "#F6FBFF";
    "common_ui_color_palette.neutral.muted" = "#93A1A1";
    "common_ui_color_palette.neutral.soft" = "#D6EAF8";
    "common_ui_color_palette.neutral.grey" = "#757575";
    "common_ui_color_palette.neutral.blue_gray" = "#546E7A";
    "common_ui_color_palette.accent.mode" = "#E60053";
    "common_ui_color_palette.accent.pink" = "#D81B60";
    "common_ui_color_palette.accent.purple" = "#8E24AA";
    "common_ui_color_palette.accent.deep_purple" = "#5E35B1";
    "common_ui_color_palette.accent.indigo" = "#3949AB";
    "common_ui_color_palette.accent.cyan" = "#00ACC1";
    "common_ui_color_palette.accent.teal" = "#00897B";
    "common_ui_color_palette.accent.brown" = "#6D4C41";
    "common_ui_color_palette.status.red" = "#E53935";
    "common_ui_color_palette.status.red_urgent" = "#EF5350";
    "common_ui_color_palette.status.green" = "#43A047";
    "common_ui_color_palette.status.light_green" = "#7CB342";
    "common_ui_color_palette.status.lime" = "#C0CA33";
    "common_ui_color_palette.status.yellow" = "#FDD835";
    "common_ui_color_palette.status.amber" = "#FFB300";
    "common_ui_color_palette.status.orange" = "#FB8C00";
    "common_ui_color_palette.status.deep_orange" = "#F4511E";
    "common_ui_color_palette.terminal.foreground" = "#D6EAF8";
    "common_ui_color_palette.terminal.red" = "#DC322F";
    "common_ui_color_palette.terminal.green" = "#859900";
    "common_ui_color_palette.terminal.yellow" = "#B58900";
    "common_ui_color_palette.terminal.magenta" = "#D33682";
    "common_ui_color_palette.terminal.cyan" = "#2AA198";
    "common_ui_color_palette.terminal.white" = "#C6D8E0";
    "common_ui_color_palette.terminal.orange" = "#CB4B16";
    "common_ui_color_palette.terminal.muted_green" = "#586E75";
    "common_ui_color_palette.terminal.muted_yellow" = "#657B83";
    "common_ui_color_palette.terminal.bright_white" = "#DDEAF0";
    "common_ui_color_palette.terminal.violet" = "#6C71C4";
    "common_ui_color_palette.shadow.opacity" = "0.35";
    "common_ui_color_palette.shadow.red" = "0.00";
    "common_ui_color_palette.shadow.green" = "0.07";
    "common_ui_color_palette.shadow.blue" = "0.10";
  };
in
{
  inherit templateFile templateVars;
}
