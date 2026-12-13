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
  on = lib.${namespace}.packageGroupOn cfg;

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
        "tokyo-night"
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
          dark = "Tokyo Night Storm";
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
    };
  };
}
