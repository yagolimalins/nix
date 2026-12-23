# Helix editor settings + WhiteSur dark theme gate.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.helix;
  themeCfg = config.${namespace}.theme;
  p = lib.${namespace}.palette;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (cfg.enable && on "editors") (
    lib.mkMerge [
      {
        programs.helix.settings.editor = {
          "auto-format" = true;
          bufferline = "multiple";
          "clipboard-provider" = "wayland";
          "end-of-line-diagnostics" = "error";
          inline-diagnostics = {
            cursor-line = "warning";
          };
          lsp = {
            "display-messages" = true;
            "display-progress-messages" = true;
          };
        };
      }
      (lib.mkIf themeCfg.enable {
        programs.helix.settings.theme = "whitesur";
        programs.helix.themes.whitesur = {
          "ui.background" = {
            fg = p.readText;
            bg = p.bg;
          };
          "ui.text" = p.readText;
          "ui.cursor" = {
            fg = p.bg;
            bg = p.readGrey;
          };
          "ui.selection" = {
            fg = p.readText;
            bg = p.selectionSolid;
          };
          "ui.linenr" = p.readMuted;
          "ui.linenr.selected" = p.readText;
          "ui.statusline" = {
            fg = p.readText;
            bg = p.surface;
          };
          "ui.statusline.inactive" = {
            fg = p.readMuted;
            bg = p.surface;
          };
          "ui.popup" = {
            fg = p.readText;
            bg = p.surface;
          };
          "ui.menu" = {
            fg = p.readText;
            bg = p.surface;
          };
          "ui.menu.selected" = {
            fg = p.onAccent;
            bg = p.accent;
          };
          "ui.help" = {
            fg = p.readText;
            bg = p.surface;
          };
          "ui.window" = p.border;
          "ui.virtual.whitespace" = p.border;
          comment = {
            fg = p.readComment;
            modifiers = [ "italic" ];
          };
          keyword = p.readMagenta;
          "keyword.control" = p.readMagenta;
          function = p.readBlue;
          "function.macro" = p.readBlue;
          string = p.readGreen;
          constant = p.readYellow;
          "constant.numeric" = p.readYellow;
          type = p.readOrange;
          variable = p.readText;
          "variable.builtin" = p.readBlue;
          operator = p.readText;
          attribute = p.readCyan;
          namespace = p.readBlue;
          label = p.readBlue;
          "diff.plus" = p.readGreen;
          "diff.delta" = p.readOrange;
          "diff.minus" = p.readRed;
          "diagnostic.error" = {
            underline = {
              color = p.readRed;
              style = "curl";
            };
          };
          "diagnostic.warning" = {
            underline = {
              color = p.readOrange;
              style = "curl";
            };
          };
          warning = p.readOrange;
          error = p.readRed;
          info = p.readCyan;
          hint = p.readMuted;
        };
      })
    ]
  );
}
