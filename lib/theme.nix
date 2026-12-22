# WhiteSur dark theme helpers (used by modules/home/theme/).
{ lib, ... }:

let
  # WhiteSur dark — accent = selection/active; semantic colors for status only.
  # Colors from WhiteSur-gtk-theme 2026-08-08 src/sass/_colors.scss and _colors-palette.scss.
  palette = {
    bg = "#242424";
    surface = "#333333";
    border = "#3e3e3e";
    text = "#dadada";
    muted = "#999999";
    accent = "#0860f2";
    # WhiteSur $theme_color_blue — lighter ANSI/terminal blue than the GTK accent.
    blue = "#2e7cf7";
    cyan = "#3484e2";
    onAccent = "#ffffff";
    urgent = "#ed5f5d";
    warning = "#e9873a";
    ok = "#79b757";
    purple = "#9a57a3"; # terminal ANSI magenta only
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

  vscodeTokyoNightSettings = {
    "workbench.colorTheme" = "Default Dark Modern";
    "workbench.preferredDarkColorTheme" = "Default Dark Modern";
    "window.autoDetectColorScheme" = false;
    "editor.fontSize" = 16;
    "editor.fontFamily" = "JetBrainsMono Nerd Font Mono";
    "editor.fontLigatures" = true;
    "terminal.integrated.fontSize" = 16;
    "terminal.integrated.fontFamily" = "JetBrainsMono Nerd Font Mono";
    "terminal.integrated.fontLigatures.enabled" = true;
    "workbench.colorCustomizations" = {
      "editor.background" = palette.bg;
      "editor.foreground" = palette.text;
      "editor.selectionBackground" = palette.accent;
      "editor.lineHighlightBackground" = palette.surface;
      "editorCursor.foreground" = palette.accent;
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

  mkBtopStormTheme = p: ''
    # Theme: mine-storm (WhiteSur dark palette)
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

  # VS Code profile extensions.json entry for enkia.tokyo-night.
  mkVscodeTokyoNightExtEntry =
    {
      homeDirectory,
      extVersion,
    }:
    {
      identifier = {
        id = "enkia.tokyo-night";
        uuid = "1cac7443-911e-48b9-8341-49f3880c288a";
      };
      version = extVersion;
      location = {
        "$mid" = 1;
        path = "${homeDirectory}/.vscode/extensions/enkia.tokyo-night";
        scheme = "file";
      };
      relativeLocation = "enkia.tokyo-night";
      metadata = {
        id = "1cac7443-911e-48b9-8341-49f3880c288a";
        publisherDisplayName = "enkia";
        publisherId = "745c7670-02e7-4a27-b662-e1b5719f2ba7";
        isApplicationScoped = true;
        isPreReleaseVersion = false;
      };
    };

  cursorTheme = {
    name = "WhiteSur-cursors";
    size = 24;
  };

  gtkStormThemeName = "WhiteSur-Dark";
  numixSquareThemeName = "WhiteSur-dark";

  # Noctalia custom palette (version 2) from the WhiteSur colors above.
  # https://docs.noctalia.dev/noctalia/theming/palette/
  mkNoctaliaStormPalette =
    p:
    {
      version = 2;
      dark = {
        primary = p.accent;
        on_primary = p.onAccent;
        secondary = p.cyan;
        on_secondary = p.onAccent;
        tertiary = p.purple;
        on_tertiary = p.onAccent;
        error = p.urgent;
        on_error = p.onAccent;
        surface = p.bg;
        on_surface = p.text;
        surface_container = p.surface;
        on_surface_variant = p.muted;
        outline_variant = p.border;
        shadow = p.surface;
        hover = p.border;
        on_hover = p.text;
        terminal = {
          background = p.bg;
          foreground = p.text;
          cursor = p.text;
          cursor_text = p.bg;
          selection_bg = p.blue;
          selection_fg = p.onAccent;
          normal = {
            black = p.bg;
            red = p.urgent;
            green = p.ok;
            yellow = p.warning;
            blue = p.blue;
            magenta = p.purple;
            cyan = p.cyan;
            white = p.text;
          };
          bright = {
            black = p.muted;
            red = p.urgent;
            green = p.ok;
            yellow = p.warning;
            blue = p.blue;
            magenta = p.purple;
            cyan = p.cyan;
            white = p.text;
          };
        };
      };
    };
}
