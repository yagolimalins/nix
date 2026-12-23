# Package group: ides (Cursor, Zed).
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.packages;
  themeCfg = config.${namespace}.theme;
  p = lib.${namespace}.palette;
  on = lib.${namespace}.packageGroupOn cfg;
  ff = hex: "${hex}ff";

  cursorIcons =
    pkgs.runCommand "cursor-app-icons"
      {
        nativeBuildInputs = [ pkgs.imagemagick ];
      }
      ''
        src=${pkgs.code-cursor}/share/pixmaps/cursor.png
        for size in 32 48 64; do
          mkdir -p "$out/share/icons/hicolor/''${size}x''${size}/apps"
          magick "$src" -filter Lanczos -resize "''${size}x''${size}" \
            "$out/share/icons/hicolor/''${size}x''${size}/apps/cursor.png"
        done
      '';

  # Zed diagnostic popovers paint *.background as the tooltip fill. Dark
  # defaults are full-opacity yellow/red/blue; keep fills dark so text stays readable.
  zedErrorBg = "#5e413e"; # readRed at 28% over bg
  zedWarningBg = "#5b402a"; # warning at 28% over bg
  zedInfoBg = "#395154"; # readCyan at 28% over bg
  zedHintBg = "#454545"; # muted at 28% over bg
  zedCreatedBg = "#3c4d32"; # ok at 28% over bg
  # List rows paint git status as filename text. selectionSolid is too light
  # for warning/ok/readRed labels; grey at 28% over bg keeps the row visible.
  zedListSelection = "#414141";
in
{
  config = lib.mkIf (on "ides") {
    home.packages = [
      pkgs.code-cursor
      cursorIcons
    ];

    programs.zed-editor = {
      enable = true;
      mutableUserSettings = false;
      extraPackages = [ pkgs.taplo ];

      extensions = [
        "csharp"
        "html"
        "java"
        "nix"
        "prisma"
        "proto"
        "sql"
        "toml"
        "xml"
      ];

      userSettings = {
        edit_predictions.provider = "zed";
        show_edit_predictions = false;
        format_on_save = "on";
        code_lens = "off";
        semantic_tokens = "combined";
        show_signature_help_after_edits = false;
        auto_signature_help = false;
        gutter.runnables = true;

        languages.Rust = {
          show_edit_predictions = false;
          format_on_save = "on";
          inlay_hints = {
            enabled = true;
            show_type_hints = false;
            show_parameter_hints = false;
            show_other_hints = false;
          };
        };

        project_panel.dock = "left";
        outline_panel.dock = "left";
        collaboration_panel.dock = "left";
        agent = {
          dock = "right";
          favorite_models = [ ];
          model_parameters = [ ];
        };
        git_panel.dock = "left";

        ui_font_family = "Inter";
        ui_font_size = 16;
        buffer_font_family = "JetBrainsMono Nerd Font Mono";
        buffer_font_size = 16;
        terminal = {
          font_family = "JetBrainsMono Nerd Font Mono";
          font_size = 16;
        };
        theme = {
          mode = "dark";
          light = "One Light";
          dark = if themeCfg.enable then "WhiteSur Dark" else "One Dark";
        };

        lsp.rust-analyzer.initialization_options = {
          check = {
            command = "clippy";
          };
          completion.postfix.enable = true;
          rust.analyzerTargetDir = true;
          procMacro = {
            enable = true;
            attributes.enable = true;
          };
          cargo = {
            buildScripts.enable = true;
            allFeatures = true;
          };
          inlayHints = {
            chainingHints.enable = false;
            maxLength = null;
            lifetimeElisionHints = {
              enable = "skip_trivial";
              useParameterNames = true;
            };
            closureReturnTypeHints.enable = "always";
            bindingModeHints.enable = true;
          };
          imports = {
            granularity.group = "module";
            prefix = "self";
          };
        };
      };

      userKeymaps = [
        {
          context = "Editor";
          bindings = {
            shift-space = "task::Rerun";
          };
        }
      ];

      themes = lib.mkIf themeCfg.enable {
        whitesur = {
          "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
          name = "WhiteSur";
          author = "mine";
          themes = [
            {
              name = "WhiteSur Dark";
              appearance = "dark";
              style = {
                accents = [
                  (ff p.accent)
                  (ff p.warning)
                  (ff p.readMagenta)
                  (ff p.readCyan)
                  (ff p.readRed)
                  (ff p.ok)
                  (ff p.yellow)
                ];
                border = ff p.border;
                "border.variant" = ff p.border;
                "border.focused" = ff p.accent;
                "border.selected" = ff p.accent;
                "border.transparent" = "#00000000";
                "border.disabled" = ff p.border;
                "elevated_surface.background" = ff p.surface;
                "surface.background" = ff p.surface;
                background = ff p.bg;
                "element.background" = ff p.surface;
                "element.hover" = ff p.border;
                # Project panel marks the open file with element.selected and
                # keeps filename text at `text`. Solid grey accent is 2.41:1.
                "element.active" = ff zedListSelection;
                "element.selected" = ff zedListSelection;
                "element.selection_background" = p.selection;
                "element.disabled" = ff p.surface;
                "drop_target.background" = "${p.accent}80";
                "drop_target.border" = ff p.text;
                "ghost_element.background" = "#00000000";
                "ghost_element.hover" = ff p.border;
                "ghost_element.active" = ff zedListSelection;
                "ghost_element.selected" = ff zedListSelection;
                "ghost_element.disabled" = ff p.surface;
                text = ff p.text;
                "text.muted" = ff p.muted;
                "text.placeholder" = ff p.muted;
                "text.disabled" = ff p.muted;
                # Accent text on surface is 3.76:1; lifted grey stays readable.
                "text.accent" = ff p.readGrey;
                icon = ff p.text;
                "icon.muted" = ff p.muted;
                "icon.disabled" = ff p.muted;
                "icon.placeholder" = ff p.muted;
                "icon.accent" = ff p.readGrey;
                "debugger.accent" = ff p.readRed;
                "status_bar.background" = ff p.surface;
                "title_bar.background" = ff p.bg;
                "title_bar.inactive_background" = ff p.surface;
                "toolbar.background" = ff p.bg;
                "tab_bar.background" = ff p.surface;
                "tab.inactive_background" = ff p.surface;
                "tab.active_background" = ff p.bg;
                "search.match_background" = "${p.accent}66";
                "search.active_match_background" = "${p.warning}66";
                "panel.background" = ff p.surface;
                "panel.focused_border" = null;
                "panel.indent_guide" = ff p.border;
                "panel.indent_guide_hover" = ff p.muted;
                "panel.indent_guide_active" = ff p.readGrey;
                "panel.overlay_background" = ff p.surface;
                "panel.overlay_hover" = ff p.border;
                "pane.focused_border" = null;
                "pane_group.border" = ff p.border;
                "scrollbar.thumb.background" = "${p.muted}4c";
                "scrollbar.thumb.hover_background" = ff p.border;
                "scrollbar.thumb.active_background" = ff p.muted;
                "scrollbar.thumb.border" = ff p.border;
                "scrollbar.track.background" = "#00000000";
                "scrollbar.track.border" = ff p.surface;
                "editor.foreground" = ff p.text;
                "editor.background" = ff p.bg;
                "editor.gutter.background" = ff p.bg;
                "editor.subheader.background" = ff p.surface;
                "editor.active_line.background" = "${p.surface}bf";
                "editor.highlighted_line.background" = ff p.surface;
                "editor.line_number" = p.muted;
                "editor.active_line_number" = p.text;
                "editor.hover_line_number" = p.text;
                "editor.invisible" = p.muted;
                "editor.wrap_guide" = "${p.border}cc";
                "editor.active_wrap_guide" = ff p.border;
                "editor.indent_guide" = "${p.border}cc";
                "editor.indent_guide_active" = ff p.muted;
                "editor.document_highlight.read_background" = p.selection;
                "editor.document_highlight.write_background" = "${p.warning}40";
                "editor.document_highlight.bracket_background" = "${p.readCyan}40";
                "terminal.background" = ff p.bg;
                "terminal.ansi.background" = ff p.bg;
                "terminal.foreground" = ff p.text;
                "terminal.bright_foreground" = ff p.text;
                "terminal.dim_foreground" = ff p.muted;
                "terminal.ansi.black" = ff p.bg;
                "terminal.ansi.bright_black" = ff p.muted;
                "terminal.ansi.dim_black" = ff p.bg;
                "terminal.ansi.red" = ff p.readRed;
                "terminal.ansi.bright_red" = ff p.readRedBright;
                "terminal.ansi.dim_red" = ff p.readRed;
                "terminal.ansi.green" = ff p.ok;
                "terminal.ansi.bright_green" = ff p.readGreenBright;
                "terminal.ansi.dim_green" = ff p.ok;
                "terminal.ansi.yellow" = ff p.warning;
                "terminal.ansi.bright_yellow" = ff p.yellow;
                "terminal.ansi.dim_yellow" = ff p.warning;
                "terminal.ansi.blue" = ff p.readBlue;
                "terminal.ansi.bright_blue" = ff p.readBlueBright;
                "terminal.ansi.dim_blue" = ff p.readBlue;
                "terminal.ansi.magenta" = ff p.readMagenta;
                "terminal.ansi.bright_magenta" = ff p.readMagentaBright;
                "terminal.ansi.dim_magenta" = ff p.readMagenta;
                "terminal.ansi.cyan" = ff p.readCyan;
                "terminal.ansi.bright_cyan" = ff p.readCyanBright;
                "terminal.ansi.dim_cyan" = ff p.readCyan;
                "terminal.ansi.white" = ff p.text;
                "terminal.ansi.bright_white" = ff p.text;
                "terminal.ansi.dim_white" = ff p.muted;
                "link_text.hover" = ff p.readCyan;
                "version_control.added" = ff p.ok;
                "version_control.deleted" = ff p.readRed;
                "version_control.modified" = ff p.warning;
                "version_control.renamed" = ff p.readCyan;
                "version_control.conflict" = ff p.warning;
                "version_control.ignored" = ff p.muted;
                "version_control.word_added" = "${p.ok}59";
                "version_control.word_deleted" = "${p.readRed}59";
                "version_control.conflict_marker.ours" = "${p.ok}40";
                "version_control.conflict_marker.theirs" = "${p.readCyan}40";
                "vim.yank.background" = p.selection;
                "vim.helix_jump_label.foreground" = ff p.readRed;
                error = ff p.readRed;
                "error.background" = ff zedErrorBg;
                "error.border" = ff p.readRed;
                warning = ff p.warning;
                "warning.background" = ff zedWarningBg;
                "warning.border" = ff p.warning;
                hint = ff p.muted;
                "hint.background" = ff zedHintBg;
                "hint.border" = ff p.border;
                info = ff p.readCyan;
                "info.background" = ff zedInfoBg;
                "info.border" = ff p.readCyan;
                success = ff p.ok;
                "success.background" = ff zedCreatedBg;
                "success.border" = ff p.ok;
                created = ff p.ok;
                "created.background" = ff zedCreatedBg;
                "created.border" = ff p.ok;
                deleted = ff p.readRed;
                "deleted.background" = ff zedErrorBg;
                "deleted.border" = ff p.readRed;
                modified = ff p.warning;
                "modified.background" = ff zedWarningBg;
                "modified.border" = ff p.warning;
                conflict = ff p.warning;
                "conflict.background" = ff zedWarningBg;
                "conflict.border" = ff p.warning;
                hidden = ff p.muted;
                "hidden.background" = ff zedHintBg;
                "hidden.border" = ff p.border;
                ignored = ff p.muted;
                "ignored.background" = ff zedHintBg;
                "ignored.border" = ff p.border;
                predictive = ff p.muted;
                "predictive.background" = ff zedHintBg;
                "predictive.border" = ff p.border;
                renamed = ff p.readCyan;
                "renamed.background" = ff zedInfoBg;
                "renamed.border" = ff p.readCyan;
                unreachable = ff p.muted;
                "unreachable.background" = ff zedHintBg;
                "unreachable.border" = ff p.border;
                players = [
                  {
                    cursor = ff p.readGrey;
                    background = ff p.readGrey;
                    selection = p.selection;
                  }
                ];
                syntax = {
                  attribute = {
                    color = ff p.readCyan;
                  };
                  boolean = {
                    color = ff p.yellow;
                  };
                  comment = {
                    color = ff p.comment;
                    font_style = "italic";
                  };
                  "comment.doc" = {
                    color = ff p.comment;
                    font_style = "italic";
                  };
                  constant = {
                    color = ff p.yellow;
                  };
                  constructor = {
                    color = ff p.readBlue;
                  };
                  "diff.minus" = {
                    color = ff p.readRed;
                  };
                  "diff.plus" = {
                    color = ff p.ok;
                  };
                  embedded = {
                    color = ff p.text;
                  };
                  emphasis = {
                    color = ff p.text;
                    font_style = "italic";
                  };
                  "emphasis.strong" = {
                    color = ff p.text;
                    font_weight = 700;
                  };
                  enum = {
                    color = ff p.warning;
                  };
                  function = {
                    color = ff p.readBlue;
                  };
                  hint = {
                    color = ff p.muted;
                  };
                  keyword = {
                    color = ff p.readMagenta;
                  };
                  label = {
                    color = ff p.readBlue;
                  };
                  lifetime = {
                    color = ff p.readCyan;
                  };
                  link_text = {
                    color = ff p.readBlue;
                  };
                  link_uri = {
                    color = ff p.readCyan;
                    font_style = "italic";
                  };
                  namespace = {
                    color = ff p.text;
                  };
                  number = {
                    color = ff p.yellow;
                  };
                  operator = {
                    color = ff p.text;
                  };
                  predictive = {
                    color = ff p.muted;
                    font_style = "italic";
                  };
                  preproc = {
                    color = ff p.readMagenta;
                  };
                  primary = {
                    color = ff p.text;
                  };
                  property = {
                    color = ff p.text;
                  };
                  punctuation = {
                    color = ff p.text;
                  };
                  "punctuation.bracket" = {
                    color = ff p.text;
                  };
                  "punctuation.delimiter" = {
                    color = ff p.text;
                  };
                  "punctuation.list_marker" = {
                    color = ff p.readRed;
                  };
                  "punctuation.special" = {
                    color = ff p.readCyan;
                  };
                  string = {
                    color = ff p.ok;
                  };
                  "string.escape" = {
                    color = ff p.readCyan;
                  };
                  "string.regex" = {
                    color = ff p.warning;
                  };
                  "string.special" = {
                    color = ff p.yellow;
                  };
                  tag = {
                    color = ff p.readBlue;
                  };
                  "text.literal" = {
                    color = ff p.ok;
                  };
                  title = {
                    color = ff p.text;
                    font_weight = 700;
                  };
                  type = {
                    color = ff p.warning;
                  };
                  variable = {
                    color = ff p.text;
                  };
                  "variable.special" = {
                    color = ff p.readBlue;
                  };
                  variant = {
                    color = ff p.readBlue;
                  };
                };
              };
            }
          ];
        };
      };
    };
  };
}
