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
            fg = p.text;
            bg = p.bg;
          };
          "ui.text" = p.text;
          "ui.cursor" = {
            fg = p.bg;
            bg = p.readGrey;
          };
          "ui.selection" = {
            fg = p.text;
            bg = p.selectionSolid;
          };
          "ui.linenr" = p.muted;
          "ui.linenr.selected" = p.text;
          "ui.statusline" = {
            fg = p.text;
            bg = p.surface;
          };
          "ui.statusline.inactive" = {
            fg = p.muted;
            bg = p.surface;
          };
          "ui.popup" = {
            fg = p.text;
            bg = p.surface;
          };
          "ui.menu" = {
            fg = p.text;
            bg = p.surface;
          };
          "ui.menu.selected" = {
            fg = p.onAccent;
            bg = p.accent;
          };
          "ui.help" = {
            fg = p.text;
            bg = p.surface;
          };
          "ui.window" = p.border;
          "ui.virtual.whitespace" = p.border;
          comment = {
            fg = p.comment;
            modifiers = [ "italic" ];
          };
          keyword = p.readMagenta;
          "keyword.control" = p.readMagenta;
          function = p.readBlue;
          "function.macro" = p.readBlue;
          string = p.ok;
          constant = p.yellow;
          "constant.numeric" = p.yellow;
          type = p.warning;
          variable = p.text;
          "variable.builtin" = p.readBlue;
          operator = p.text;
          attribute = p.readCyan;
          namespace = p.readBlue;
          label = p.readBlue;
          "diff.plus" = p.ok;
          "diff.delta" = p.warning;
          "diff.minus" = p.readRed;
          "diagnostic.error" = {
            underline = {
              color = p.readRed;
              style = "curl";
            };
          };
          "diagnostic.warning" = {
            underline = {
              color = p.warning;
              style = "curl";
            };
          };
          warning = p.warning;
          error = p.readRed;
          info = p.readCyan;
          hint = p.muted;
        };
      })
    ]
  );
}
