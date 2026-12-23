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
    yellow = "#f3ba4b"; # WhiteSur $theme_color_yellow — desktop status only
    comment = "#afafaf"; # WhiteSur dark $alt_fg_color
    # Reading colors for editors and terminals. GTK/Noctalia keep accent/blue/cyan/purple/urgent.
    readText = "#d2d2d2"; # softer body text for long reading
    readComment = "#8e8e8e"; # receded comments
    readMuted = "#9a9a9a"; # line numbers, hints, inactive chrome
    readGrey = "#b4b4b4"; # cursor, prompt, folders, and tabs
    readRed = "#e08a84"; # ANSI red, errors, and diffs
    readRedBright = "#f0a39e";
    readGreen = "#7fb87a"; # strings and diffs+
    readGreenBright = "#97c892";
    readYellow = "#d4b06a"; # constants and numbers
    readOrange = "#d49a62"; # types and reading warnings
    readBlue = "#7eaddd";
    readBlueBright = "#9bc4ea";
    readMagenta = "#c992d0"; # editor keywords
    readMagentaBright = "#dbb0e0";
    readCyan = "#6eb8c4";
    readCyanBright = "#8ecad4";
    selection = "#8c8c8c59"; # WhiteSur grey at ~35%; VS Code and Zed accept alpha
    # Helix, Neovim, and Kitty reject or mishandle alpha hex — #8c8c8c59 over bg #242424.
    selectionSolid = "#4c4c4c";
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
        foreground = palette.readComment;
        fontStyle = "italic";
      };
      keywords = palette.readMagenta;
      functions = palette.readBlue;
      strings = palette.readGreen;
      numbers = palette.readYellow;
      types = palette.readOrange;
      variables = palette.readText;
      textMateRules = [
        {
          scope = [
            "constant"
            "constant.numeric"
            "constant.language"
            "constant.character"
          ];
          settings.foreground = palette.readYellow;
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
      "editor.foreground" = palette.readText;
      "editor.selectionBackground" = palette.selection;
      "editor.lineHighlightBackground" = palette.surface;
      "editorCursor.foreground" = palette.readGrey;
      "editorLineNumber.foreground" = palette.readMuted;
      "editorLineNumber.activeForeground" = palette.readText;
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
      "terminal.foreground" = palette.readText;
      "terminalCursor.foreground" = palette.readGrey;
      "terminal.selectionBackground" = palette.selectionSolid;
      "terminal.selectionForeground" = palette.readText;
      "terminal.ansiBlack" = palette.bg;
      "terminal.ansiRed" = palette.readRed;
      "terminal.ansiGreen" = palette.readGreen;
      "terminal.ansiYellow" = palette.readOrange;
      "terminal.ansiBlue" = palette.readBlue;
      "terminal.ansiMagenta" = palette.readMagenta;
      "terminal.ansiCyan" = palette.readCyan;
      "terminal.ansiWhite" = palette.readText;
      "terminal.ansiBrightBlack" = palette.readMuted;
      "terminal.ansiBrightRed" = palette.readRedBright;
      "terminal.ansiBrightGreen" = palette.readGreenBright;
      "terminal.ansiBrightYellow" = palette.readYellow;
      "terminal.ansiBrightBlue" = palette.readBlueBright;
      "terminal.ansiBrightMagenta" = palette.readMagentaBright;
      "terminal.ansiBrightCyan" = palette.readCyanBright;
      "terminal.ansiBrightWhite" = palette.readText;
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

  # Terminal UIs use the read layer: lifted grey/cyan, not the desktop accent.
  mkBtopTheme = p: ''
    # Theme: mine-whitesur (WhiteSur dark palette)
    theme[main_bg]="${p.bg}"
    theme[main_fg]="${p.readText}"
    theme[title]="${p.readText}"
    theme[hi_fg]="${p.readCyan}"
    theme[selected_bg]="${p.readGrey}"
    theme[selected_fg]="${p.bg}"
    theme[inactive_fg]="${p.readMuted}"
    theme[proc_misc]="${p.readCyan}"
    theme[cpu_box]="${p.readMuted}"
    theme[mem_box]="${p.readMuted}"
    theme[net_box]="${p.readMuted}"
    theme[proc_box]="${p.readMuted}"
    theme[div_line]="${p.readMuted}"
    theme[temp_start]="${p.readGreen}"
    theme[temp_mid]="${p.readOrange}"
    theme[temp_end]="${p.readRed}"
    theme[cpu_start]="${p.readGreen}"
    theme[cpu_mid]="${p.readOrange}"
    theme[cpu_end]="${p.readRed}"
    theme[free_start]="${p.readGreen}"
    theme[free_mid]="${p.readOrange}"
    theme[free_end]="${p.readRed}"
    theme[cached_start]="${p.readGreen}"
    theme[cached_mid]="${p.readOrange}"
    theme[cached_end]="${p.readRed}"
    theme[available_start]="${p.readGreen}"
    theme[available_mid]="${p.readOrange}"
    theme[available_end]="${p.readRed}"
    theme[used_start]="${p.readGreen}"
    theme[used_mid]="${p.readOrange}"
    theme[used_end]="${p.readRed}"
    theme[download_start]="${p.readGreen}"
    theme[download_mid]="${p.readOrange}"
    theme[download_end]="${p.readRed}"
    theme[upload_start]="${p.readGreen}"
    theme[upload_mid]="${p.readOrange}"
    theme[upload_end]="${p.readRed}"
  '';

  # Shared TextMate theme for bat, delta, broot preview, Yazi preview, and gitui.
  mkTmTheme =
    p:
    let
      item = name: scope: fg: fontStyle: ''
        <dict>
          <key>name</key>
          <string>${name}</string>
          <key>scope</key>
          <string>${scope}</string>
          <key>settings</key>
          <dict>
            <key>foreground</key>
            <string>${fg}</string>
            ${lib.optionalString (fontStyle != "") ''
              <key>fontStyle</key>
              <string>${fontStyle}</string>
            ''}
          </dict>
        </dict>
      '';
    in
    ''
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>name</key>
        <string>whitesur-read</string>
        <key>settings</key>
        <array>
          <dict>
            <key>settings</key>
            <dict>
              <key>background</key>
              <string>${p.bg}</string>
              <key>foreground</key>
              <string>${p.readText}</string>
              <key>caret</key>
              <string>${p.readGrey}</string>
              <key>selection</key>
              <string>${p.selectionSolid}</string>
              <key>invisibles</key>
              <string>${p.readMuted}</string>
              <key>lineHighlight</key>
              <string>${p.surface}</string>
            </dict>
          </dict>
          ${item "Comment" "comment, punctuation.definition.comment" p.readComment "italic"}
          ${item "Keyword" "keyword, storage, storage.type, storage.modifier" p.readMagenta ""}
          ${item "Function" "entity.name.function, support.function, meta.function-call" p.readBlue ""}
          ${item "String" "string, punctuation.definition.string" p.readGreen ""}
          ${item "Constant" "constant, constant.numeric, constant.language, constant.character" p.readYellow ""}
          ${item "Type" "entity.name.type, entity.name.class, support.type, support.class" p.readOrange ""}
          ${item "Attribute" "entity.other.attribute-name, meta.attribute" p.readCyan ""}
          ${item "Variable builtin" "variable.language, variable.other.constant" p.readBlue ""}
          ${item "Invalid" "invalid, invalid.illegal" p.readRed ""}
          ${item "Deleted" "markup.deleted, punctuation.definition.deleted" p.readRed ""}
          ${item "Inserted" "markup.inserted, punctuation.definition.inserted" p.readGreen ""}
          ${item "Changed" "markup.changed" p.readOrange ""}
        </array>
      </dict>
      </plist>
    '';

  mkYaziTheme = p: tmThemePath: ''
    [app]
    overall = { bg = "${p.bg}" }

    [mgr]
    cwd = { fg = "${p.readGrey}" }
    find_keyword = { fg = "${p.readCyan}", bold = true, italic = true, underline = true }
    find_position = { fg = "${p.readMagenta}", italic = true }
    symlink_target = { fg = "${p.readCyan}", italic = true }
    marker_copied = { fg = "${p.readGreen}", bg = "${p.readGreen}" }
    marker_cut = { fg = "${p.readRed}", bg = "${p.readRed}" }
    marker_marked = { fg = "${p.readCyan}", bg = "${p.readCyan}" }
    marker_selected = { fg = "${p.readOrange}", bg = "${p.readOrange}" }
    count_copied = { fg = "${p.bg}", bg = "${p.readGreen}" }
    count_cut = { fg = "${p.bg}", bg = "${p.readRed}" }
    count_selected = { fg = "${p.bg}", bg = "${p.readOrange}" }
    border_style = { fg = "${p.border}" }
    syntect_theme = "${tmThemePath}"

    [indicator]
    parent = { fg = "${p.readMuted}" }
    current = { fg = "${p.readText}", bg = "${p.selectionSolid}", bold = true }
    preview = { fg = "${p.readMuted}" }

    [tabs]
    active = { fg = "${p.bg}", bg = "${p.readGrey}", bold = true }
    inactive = { fg = "${p.readMuted}", bg = "${p.surface}" }

    [mode]
    normal_main = { fg = "${p.bg}", bg = "${p.readGrey}", bold = true }
    normal_alt = { fg = "${p.readGrey}", bg = "${p.surface}" }
    select_main = { fg = "${p.bg}", bg = "${p.readCyan}", bold = true }
    select_alt = { fg = "${p.readCyan}", bg = "${p.surface}" }
    unset_main = { fg = "${p.bg}", bg = "${p.readMagenta}", bold = true }
    unset_alt = { fg = "${p.readMagenta}", bg = "${p.surface}" }

    [status]
    overall = { fg = "${p.readText}", bg = "${p.surface}" }
    perm_type = { fg = "${p.readCyan}" }
    perm_read = { fg = "${p.readOrange}" }
    perm_write = { fg = "${p.readRed}" }
    perm_exec = { fg = "${p.readGreen}" }
    perm_sep = { fg = "${p.readMuted}" }
    progress_label = { fg = "${p.readText}", bold = true }
    progress_normal = { fg = "${p.readGreen}", bg = "${p.surface}" }
    progress_error = { fg = "${p.readRed}", bg = "${p.surface}" }

    [which]
    border = { fg = "${p.border}" }
    cand = { fg = "${p.readCyan}" }
    rest = { fg = "${p.readMuted}" }
    desc = { fg = "${p.readText}" }
    separator_style = { fg = "${p.readMuted}" }

    [confirm]
    border = { fg = "${p.border}" }
    title = { fg = "${p.readGrey}" }
    body = { fg = "${p.readText}" }
    list = { fg = "${p.readText}" }
    btn_yes = { fg = "${p.bg}", bg = "${p.readGreen}", bold = true }
    btn_no = { fg = "${p.bg}", bg = "${p.readRed}", bold = true }

    [spot]
    border = { fg = "${p.border}" }
    title = { fg = "${p.readGrey}" }
    tbl_col = { fg = "${p.readCyan}" }
    tbl_cell = { fg = "${p.readText}", bg = "${p.selectionSolid}" }

    [notify]
    title_info = { fg = "${p.readCyan}" }
    title_warn = { fg = "${p.readOrange}" }
    title_error = { fg = "${p.readRed}" }

    [pick]
    border = { fg = "${p.border}" }
    active = { fg = "${p.readText}", bg = "${p.selectionSolid}" }
    inactive = { fg = "${p.readText}" }

    [input]
    border = { fg = "${p.border}" }
    title = { fg = "${p.readGrey}" }
    value = { fg = "${p.readText}" }
    selected = { bg = "${p.selectionSolid}" }

    [cmp]
    border = { fg = "${p.border}" }
    active = { fg = "${p.readText}", bg = "${p.selectionSolid}" }
    inactive = { fg = "${p.readText}" }

    [tasks]
    border = { fg = "${p.border}" }
    title = { fg = "${p.readGrey}" }
    hovered = { fg = "${p.readText}", bg = "${p.selectionSolid}" }

    [help]
    border = { fg = "${p.border}" }
    chord = { fg = "${p.readCyan}" }
    action = { fg = "${p.readText}" }
    hovered = { fg = "${p.readText}", bg = "${p.selectionSolid}" }

    [filetype]
    rules = [
      { mime = "**/image/*", fg = "${p.readOrange}" },
      { mime = "**/{audio,video}/*", fg = "${p.readMagenta}" },
      { mime = "inode/empty", fg = "${p.readCyan}" },
      { url = "*", is = "orphan", fg = "${p.readRed}" },
      { url = "*", is = "exec", fg = "${p.readGreen}" },
      { url = "*", is = "link", fg = "${p.readMagenta}" },
      { url = "*/", fg = "${p.readGrey}" },
    ]
  '';

  mkEzaTheme = p: {
    filekinds = {
      normal = {
        foreground = p.readText;
      };
      directory = {
        foreground = p.readGrey;
        is_bold = true;
      };
      symlink = {
        foreground = p.readMagenta;
      };
      pipe = {
        foreground = p.readOrange;
      };
      block_device = {
        foreground = p.readOrange;
        is_bold = true;
      };
      char_device = {
        foreground = p.readOrange;
        is_bold = true;
      };
      socket = {
        foreground = p.readRed;
        is_bold = true;
      };
      special = {
        foreground = p.readOrange;
      };
      executable = {
        foreground = p.readGreen;
        is_bold = true;
      };
      mount_point = {
        foreground = p.readGrey;
        is_bold = true;
        is_underline = true;
      };
    };
    git = {
      new = {
        foreground = p.readGreen;
      };
      modified = {
        foreground = p.readOrange;
      };
      deleted = {
        foreground = p.readRed;
      };
      renamed = {
        foreground = p.readCyan;
      };
      ignored = {
        foreground = p.readMuted;
      };
      conflicted = {
        foreground = p.readRed;
      };
    };
    git_repo = {
      branch_main = {
        foreground = p.readGrey;
      };
      branch_other = {
        foreground = p.readCyan;
      };
      git_clean = {
        foreground = p.readGreen;
      };
      git_dirty = {
        foreground = p.readOrange;
      };
    };
  };

  mkGituiTheme = p: ''
    (
        selected_tab: Some("${p.readGrey}"),
        command_fg: Some("${p.readText}"),
        selection_bg: Some("${p.selectionSolid}"),
        selection_fg: Some("${p.readText}"),
        use_selection_fg: Some(true),
        cmdbar_bg: Some("${p.surface}"),
        disabled_fg: Some("${p.readMuted}"),
        diff_line_add: Some("${p.readGreen}"),
        diff_line_delete: Some("${p.readRed}"),
        diff_file_added: Some("${p.readGreen}"),
        diff_file_removed: Some("${p.readRed}"),
        diff_file_moved: Some("${p.readCyan}"),
        diff_file_modified: Some("${p.readOrange}"),
        commit_hash: Some("${p.readMagenta}"),
        commit_time: Some("${p.readMuted}"),
        commit_author: Some("${p.readCyan}"),
        danger_fg: Some("${p.readRed}"),
        push_gauge_bg: Some("${p.readGrey}"),
        push_gauge_fg: Some("${p.bg}"),
        tag_fg: Some("${p.readMagenta}"),
        branch_fg: Some("${p.readGrey}"),
        block_title_focused: Some("${p.readGrey}"),
        syntax: Some("whitesur-read"),
    )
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
          foreground = p.readText;
          cursor = p.readGrey;
          cursor_text = p.bg;
          selection_bg = p.selectionSolid;
          selection_fg = p.readText;
          normal = {
            black = p.bg;
            red = p.readRed;
            green = p.readGreen;
            yellow = p.readOrange;
            blue = p.readBlue;
            magenta = p.readMagenta;
            cyan = p.readCyan;
            white = p.readText;
          };
          bright = {
            black = p.readMuted;
            red = p.readRedBright;
            green = p.readGreenBright;
            yellow = p.readYellow;
            blue = p.readBlueBright;
            magenta = p.readMagentaBright;
            cyan = p.readCyanBright;
            white = p.readText;
          };
        };
      };
    };
}
