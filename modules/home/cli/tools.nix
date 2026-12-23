#
# cli/tools — fzf, zoxide, bat, eza, jq, delta, tealdeer.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages "cli";
  themeCfg = config.${namespace}.theme;
  palette = lib.${namespace}.palette;
  tmTheme = pkgs.writeText "whitesur-read.tmTheme" (lib.${namespace}.mkTmTheme palette);
in
{
  config = lib.mkIf on (
    lib.mkMerge [
      {
        programs.fzf = {
          enable = true;
          enableZshIntegration = true;
          defaultCommand = "fd --type f --hidden --follow --exclude .git";
          fileWidget.command = "fd --type f --hidden --follow --exclude .git";
          changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";
          defaultOptions = [
            "--height 40%"
            "--border"
            "--reverse"
            "--bind=ctrl-/:toggle-preview"
          ];
        };

        programs.zoxide = {
          enable = true;
          enableZshIntegration = true;
        };

        programs.bat = {
          enable = true;
          config = {
            theme = if themeCfg.enable then "whitesur-read" else "TwoDark";
            style = "numbers,changes,header";
            pager = "less -FR";
          };
        };

        programs.eza = {
          enable = true;
          enableZshIntegration = true;
          icons = "auto";
          git = true;
        };

        programs.jq.enable = true;

        programs.delta = {
          enable = true;
          enableGitIntegration = true;
          options = {
            navigate = true;
            side-by-side = true;
            line-numbers = true;
            syntax-theme = if themeCfg.enable then "whitesur-read" else "Dracula";
          };
        };

        programs.tealdeer.enable = true;
      }
      (lib.mkIf themeCfg.enable {
        programs.fzf.colors = {
          bg = palette.bg;
          fg = palette.readText;
          "bg+" = palette.selectionSolid;
          "fg+" = palette.readText;
          hl = palette.readCyan;
          "hl+" = palette.readCyan;
          prompt = palette.readGrey;
          pointer = palette.readCyan;
          marker = palette.readGreen;
          spinner = palette.readGrey;
          info = palette.readMuted;
          header = palette.readMuted;
          border = palette.border;
          gutter = palette.bg;
        };

        # src may be the .tmTheme file itself when file is unset.
        programs.bat.themes.whitesur-read.src = tmTheme;

        programs.eza.theme = lib.${namespace}.mkEzaTheme palette;

        programs.delta.options = {
          dark = true;
          plus-style = "syntax ${palette.readGreen}";
          plus-emph-style = "syntax bold ${palette.readGreen}";
          minus-style = "syntax ${palette.readRed}";
          minus-emph-style = "syntax bold ${palette.readRed}";
          plus-non-emph-style = "syntax ${palette.readGreen}";
          minus-non-emph-style = "syntax ${palette.readRed}";
          zero-style = "syntax";
          line-numbers-plus-style = palette.readGreen;
          line-numbers-minus-style = palette.readRed;
          line-numbers-zero-style = palette.readMuted;
          line-numbers-left-style = palette.readMuted;
          line-numbers-right-style = palette.readMuted;
          file-style = "bold ${palette.readGrey}";
          file-decoration-style = palette.readGrey;
          hunk-header-decoration-style = palette.readCyan;
        };
      })
    ]
  );
}
