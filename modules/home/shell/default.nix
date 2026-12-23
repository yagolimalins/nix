#
# shell — Zsh + Starship (direnv hooks come from programs.direnv)
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.shell;
  palette = lib.${namespace}.palette;
in
{
  options.${namespace}.shell.enable = lib.mkEnableOption "Zsh + Starship prompt";

  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;

      autosuggestion = {
        enable = true;
        highlight = "fg=${palette.readMuted}";
      };

      syntaxHighlighting = {
        enable = true;
        styles = {
          default = "fg=${palette.readText}";
          command = "fg=${palette.readCyan},bold";
          alias = "fg=${palette.readCyan}";
          builtin = "fg=${palette.readCyan},bold";
          function = "fg=${palette.readCyan},bold";
          path = "fg=${palette.readText},underline";
          globbing = "fg=${palette.readOrange},bold";
          comment = "fg=${palette.readComment}";
          unknown-token = "fg=${palette.readRed}";
          redirection = "fg=${palette.readCyan}";
        };
      };

      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "docker"
          "rust"
          "npm"
        ];
      };

      # Blank line before the prompt except the first draw in this shell, or right after clear.
      initContent = ''
        typeset -g _mine_first_prompt=1
        _mine_prompt_newline() {
          if (( _mine_first_prompt )); then
            _mine_first_prompt=0
          else
            print
          fi
        }
        add-zsh-hook precmd _mine_prompt_newline
        clear() {
          _mine_first_prompt=1
          command clear "$@"
        }
      '';
    };

    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        # Home and other large trees exceed the default 30ms directory scan.
        scan_timeout = 100;

        directory = {
          style = "bold ${palette.readCyan}";
        };
        git_branch = {
          style = "bold ${palette.readMagenta}";
        };
        git_status = {
          style = "bold ${palette.readOrange}";
        };
        cmd_duration = {
          style = palette.readMuted;
        };
        username = {
          style_user = "bold ${palette.readText}";
          style_root = "bold ${palette.readRed}";
        };
        hostname = {
          style = "bold ${palette.readMuted}";
        };
        nix_shell = {
          style = "bold ${palette.readGreen}";
        };

        character = {
          success_symbol = "[❯](bold ${palette.readGreen})";
          error_symbol = "[❯](bold ${palette.readRed})";
        };
      };
    };
  };
}
