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
            bg = p.accent;
          };
          "ui.selection" = {
            fg = p.onAccent;
            bg = p.accent;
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
            fg = p.muted;
            modifiers = [ "italic" ];
          };
          keyword = p.purple;
          "keyword.control" = p.purple;
          function = p.cyan;
          "function.macro" = p.cyan;
          string = p.ok;
          constant = p.warning;
          "constant.numeric" = p.warning;
          type = p.warning;
          variable = p.text;
          "variable.builtin" = p.cyan;
          operator = p.text;
          attribute = p.cyan;
          namespace = p.cyan;
          label = p.accent;
          "diff.plus" = p.ok;
          "diff.delta" = p.warning;
          "diff.minus" = p.urgent;
          "diagnostic.error" = {
            underline = {
              color = p.urgent;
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
          error = p.urgent;
          info = p.cyan;
          hint = p.muted;
        };
      })
    ]
  );
}
