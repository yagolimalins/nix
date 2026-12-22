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
                border = ff p.border;
                "border.variant" = ff p.border;
                "border.focused" = ff p.accent;
                "border.selected" = ff p.accent;
                "border.transparent" = "#00000000";
                "border.disabled" = ff p.muted;
                "elevated_surface.background" = ff p.surface;
                "surface.background" = ff p.surface;
                background = ff p.bg;
                "element.background" = ff p.surface;
                "element.hover" = ff p.border;
                "element.active" = ff p.accent;
                "element.selected" = ff p.accent;
                "element.disabled" = ff p.surface;
                "drop_target.background" = "${p.accent}80";
                "ghost_element.background" = "#00000000";
                "ghost_element.hover" = ff p.border;
                "ghost_element.active" = ff p.accent;
                "ghost_element.selected" = ff p.accent;
                "ghost_element.disabled" = ff p.surface;
                text = ff p.text;
                "text.muted" = ff p.muted;
                "text.placeholder" = ff p.muted;
                "text.disabled" = ff p.muted;
                "text.accent" = ff p.accent;
                icon = ff p.text;
                "icon.muted" = ff p.muted;
                "icon.disabled" = ff p.muted;
                "icon.placeholder" = ff p.muted;
                "icon.accent" = ff p.accent;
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
                "pane.focused_border" = null;
                "scrollbar.thumb.background" = "${p.muted}4c";
                "scrollbar.thumb.hover_background" = ff p.border;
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
                "terminal.background" = ff p.bg;
                "terminal.foreground" = ff p.text;
                "terminal.bright_foreground" = ff p.text;
                "terminal.dim_foreground" = ff p.muted;
                "terminal.ansi.black" = ff p.bg;
                "terminal.ansi.bright_black" = ff p.muted;
                "terminal.ansi.red" = ff p.urgent;
                "terminal.ansi.green" = ff p.ok;
                "terminal.ansi.yellow" = ff p.warning;
                "terminal.ansi.blue" = ff p.accent;
                "terminal.ansi.magenta" = ff p.purple;
                "terminal.ansi.cyan" = ff p.cyan;
                "terminal.ansi.white" = ff p.text;
                "link_text.hover" = ff p.cyan;
                error = ff p.urgent;
                warning = ff p.warning;
                info = ff p.cyan;
                success = ff p.ok;
                created = ff p.ok;
                deleted = ff p.urgent;
                modified = ff p.warning;
                players = [
                  {
                    cursor = ff p.accent;
                    background = ff p.accent;
                    selection = "${p.accent}3d";
                  }
                ];
                syntax = {
                  attribute = {
                    color = ff p.cyan;
                  };
                  boolean = {
                    color = ff p.warning;
                  };
                  comment = {
                    color = ff p.muted;
                    font_style = "italic";
                  };
                  constant = {
                    color = ff p.warning;
                  };
                  function = {
                    color = ff p.cyan;
                  };
                  keyword = {
                    color = ff p.purple;
                  };
                  string = {
                    color = ff p.ok;
                  };
                  type = {
                    color = ff p.warning;
                  };
                  variable = {
                    color = ff p.text;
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
