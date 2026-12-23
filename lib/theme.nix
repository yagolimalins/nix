# WhiteSur dark theme helpers (used by modules/home/theme/).
{ lib, ... }:

let
  # WhiteSur dark, grey accent — accent = selection/active; semantic colors for status only.
  # Colors from WhiteSur-gtk-theme 2026-08-08 src/sass/_colors.scss and _colors-palette.scss.
  palette = {
    bg = "#242424";
    surface = "#333333";
    border = "#3e3e3e";
    text = "#dadada";
    muted = "#999999";
    accent = "#8c8c8c"; # WhiteSur $theme_color_grey
    # WhiteSur $theme_color_blue — desktop secondary; editors and terminals use readBlue.
    blue = "#2e7cf7";
    cyan = "#3484e2"; # WhiteSur $link_color
    onAccent = "#242424"; # dark text on grey; white on #8c8c8c is 3.36:1
    urgent = "#ed5f5d";
    warning = "#e9873a";
    ok = "#79b757";
    purple = "#9a57a3"; # desktop magenta; terminals use readMagenta
    yellow = "#f3ba4b"; # WhiteSur $theme_color_yellow — editor constants
    comment = "#afafaf"; # WhiteSur dark $alt_fg_color
    # Reading colors for editors and terminals. GTK/Noctalia keep accent/blue/cyan/purple/urgent.
    readGrey = "#b0b0b0"; # lifted grey for cursor, prompt, folders, and tabs
    readRed = "#f28b82"; # lifted WhiteSur red for ANSI red, errors, and diffs
    readRedBright = "#ff8a84";
    readGreenBright = "#86c47a";
    readBlue = "#7aadee";
    readBlueBright = "#8ab4f8";
    readMagenta = "#d08ad6"; # editor keywords
    readMagentaBright = "#dcb0e0";
    readCyan = "#6ec4d0";
    readCyanBright = "#8ad4dc";
    selection = "#8c8c8c59"; # WhiteSur grey at ~35%; VS Code and Zed accept alpha
    # Helix, Neovim, and Kitty reject or mishandle alpha hex — #8c8c8c59 over bg #242424.
    selectionSolid = "#484848";
  };

  # #rrggbb → rrggbb (console, etc.)
  hexBare = lib.removePrefix "#";
in
{
  inherit palette hexBare;

  # #rrggbb → rgb(r, g, b) with decimal channels (broot)
  hexToRgbFunc =
    hex:
    let
      h = hexBare hex;
      dec = s: toString (lib.fromHexString s);
    in
    "rgb(${dec (builtins.substring 0 2 h)}, ${dec (builtins.substring 2 2 h)}, ${dec (builtins.substring 4 2 h)})";

  vscodeThemeSettings = {
    "workbench.colorTheme" = "Default Dark Modern";
    "workbench.preferredDarkColorTheme" = "Default Dark Modern";
    "window.autoDetectColorScheme" = false;
    "editor.fontSize" = 16;
    "editor.fontFamily" = "JetBrainsMono Nerd Font Mono";
    "editor.fontLigatures" = true;
    "terminal.integrated.fontSize" = 16;
    "terminal.integrated.fontFamily" = "JetBrainsMono Nerd Font Mono";
    "terminal.integrated.fontLigatures.enabled" = true;
    "editor.tokenColorCustomizations" = {
      comments = {
        foreground = palette.comment;
        fontStyle = "italic";
      };
      keywords = palette.readMagenta;
      functions = palette.readBlue;
      strings = palette.ok;
      numbers = palette.yellow;
      types = palette.warning;
      variables = palette.text;
      textMateRules = [
        {
          scope = [
            "constant"
            "constant.numeric"
            "constant.language"
            "constant.character"
          ];
          settings.foreground = palette.yellow;
        }
        {
          scope = [
            "entity.other.attribute-name"
            "meta.attribute"
          ];
          settings.foreground = palette.readCyan;
        }
      ];
    };
    "workbench.colorCustomizations" = {
      "editor.background" = palette.bg;
      "editor.foreground" = palette.text;
      "editor.selectionBackground" = palette.selection;
      "editor.lineHighlightBackground" = palette.surface;
      "editorCursor.foreground" = palette.readGrey;
      "editorLineNumber.foreground" = palette.muted;
      "editorLineNumber.activeForeground" = palette.text;
      "sideBar.background" = palette.surface;
      "sideBar.foreground" = palette.text;
      "activityBar.background" = palette.bg;
      "activityBar.foreground" = palette.text;
      "statusBar.background" = palette.surface;
      "statusBar.foreground" = palette.text;
      "titleBar.activeBackground" = palette.bg;
      "titleBar.activeForeground" = palette.text;
      "panel.background" = palette.bg;
      "tab.activeBackground" = palette.bg;
      "tab.inactiveBackground" = palette.surface;
      "list.activeSelectionBackground" = palette.accent;
      "list.activeSelectionForeground" = palette.onAccent;
      "focusBorder" = palette.accent;
      "terminal.background" = palette.bg;
      "terminal.foreground" = palette.text;
      "terminalCursor.foreground" = palette.readGrey;
      "terminal.selectionBackground" = palette.selectionSolid;
      "terminal.selectionForeground" = palette.text;
      "terminal.ansiBlack" = palette.bg;
      "terminal.ansiRed" = palette.readRed;
      "terminal.ansiGreen" = palette.ok;
      "terminal.ansiYellow" = palette.warning;
      "terminal.ansiBlue" = palette.readBlue;
      "terminal.ansiMagenta" = palette.readMagenta;
      "terminal.ansiCyan" = palette.readCyan;
      "terminal.ansiWhite" = palette.text;
      "terminal.ansiBrightBlack" = palette.muted;
      "terminal.ansiBrightRed" = palette.readRedBright;
      "terminal.ansiBrightGreen" = palette.readGreenBright;
      "terminal.ansiBrightYellow" = palette.yellow;
      "terminal.ansiBrightBlue" = palette.readBlueBright;
      "terminal.ansiBrightMagenta" = palette.readMagentaBright;
      "terminal.ansiBrightCyan" = palette.readCyanBright;
      "terminal.ansiBrightWhite" = palette.text;
    };
  };

  # HM fastfetch replaces the whole config — modules must be explicit.
  fastfetchDefaultModules = [
    "title"
    "separator"
    "os"
    "host"
    "kernel"
    "uptime"
    "packages"
    "shell"
    "display"
    "de"
    "wm"
    "wmtheme"
    "theme"
    "icons"
    "font"
    "cursor"
    "terminal"
    "terminalfont"
    "cpu"
    "gpu"
    "memory"
    "swap"
    "disk"
    "localip"
    "battery"
    "poweradapter"
    "locale"
    "break"
    "colors"
  ];

  mkBtopTheme = p: ''
    # Theme: mine-whitesur (WhiteSur dark palette)
    theme[main_bg]="${p.bg}"
    theme[main_fg]="${p.text}"
    theme[title]="${p.text}"
    theme[hi_fg]="${p.cyan}"
    theme[selected_bg]="${p.accent}"
    theme[selected_fg]="${p.onAccent}"
    theme[inactive_fg]="${p.muted}"
    theme[proc_misc]="${p.cyan}"
    theme[cpu_box]="${p.muted}"
    theme[mem_box]="${p.muted}"
    theme[net_box]="${p.muted}"
    theme[proc_box]="${p.muted}"
    theme[div_line]="${p.muted}"
    theme[temp_start]="${p.ok}"
    theme[temp_mid]="${p.warning}"
    theme[temp_end]="${p.urgent}"
    theme[cpu_start]="${p.ok}"
    theme[cpu_mid]="${p.warning}"
    theme[cpu_end]="${p.urgent}"
    theme[free_start]="${p.ok}"
    theme[free_mid]="${p.warning}"
    theme[free_end]="${p.urgent}"
    theme[cached_start]="${p.ok}"
    theme[cached_mid]="${p.warning}"
    theme[cached_end]="${p.urgent}"
    theme[available_start]="${p.ok}"
    theme[available_mid]="${p.warning}"
    theme[available_end]="${p.urgent}"
    theme[used_start]="${p.ok}"
    theme[used_mid]="${p.warning}"
    theme[used_end]="${p.urgent}"
    theme[download_start]="${p.ok}"
    theme[download_mid]="${p.warning}"
    theme[download_end]="${p.urgent}"
    theme[upload_start]="${p.ok}"
    theme[upload_mid]="${p.warning}"
    theme[upload_end]="${p.urgent}"
  '';

  cursorTheme = {
    name = "WhiteSur-cursors";
    size = 24;
  };

  gtkThemeName = "WhiteSur-Dark-grey";
  iconThemeName = "WhiteSur-grey-dark";

  # Noctalia custom palette (version 2) from the WhiteSur colors above.
  # https://docs.noctalia.dev/noctalia/theming/palette/
  mkNoctaliaPalette =
    p:
    {
      version = 2;
      dark = {
        primary = p.accent;
        on_primary = p.onAccent;
        secondary = p.accent;
        on_secondary = p.onAccent;
        tertiary = p.purple;
        on_tertiary = "#ffffff";
        error = p.urgent;
        on_error = "#ffffff";
        surface = p.bg;
        on_surface = p.text;
        surface_container = p.surface;
        on_surface_variant = p.muted;
        outline_variant = p.border;
        shadow = p.surface;
        hover = p.accent;
        on_hover = p.onAccent;
        terminal = {
          background = p.bg;
          foreground = p.text;
          cursor = p.text;
          cursor_text = p.bg;
          selection_bg = p.selectionSolid;
          selection_fg = p.text;
          normal = {
            black = p.bg;
            red = p.readRed;
            green = p.ok;
            yellow = p.warning;
            blue = p.readBlue;
            magenta = p.readMagenta;
            cyan = p.readCyan;
            white = p.text;
          };
          bright = {
            black = p.muted;
            red = p.readRedBright;
            green = p.readGreenBright;
            yellow = p.yellow;
            blue = p.readBlueBright;
            magenta = p.readMagentaBright;
            cyan = p.readCyanBright;
            white = p.text;
          };
        };
      };
    };
}
