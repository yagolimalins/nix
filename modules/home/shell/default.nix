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
        highlight = "fg=${palette.muted}";
      };

      syntaxHighlighting = {
        enable = true;
        styles = {
          default = "fg=${palette.text}";
          command = "fg=${palette.readGrey},bold";
          alias = "fg=${palette.readCyan}";
          builtin = "fg=${palette.readGrey}";
          function = "fg=${palette.readGrey}";
          path = "fg=${palette.text},underline";
          globbing = "fg=${palette.warning},bold";
          comment = "fg=${palette.muted}";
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
          style = "bold ${palette.readGrey}";
        };
        git_branch = {
          style = "bold ${palette.text}";
        };
        git_status = {
          style = "bold ${palette.readGrey}";
        };
        cmd_duration = {
          style = palette.muted;
        };
        username = {
          style_user = "bold ${palette.text}";
          style_root = "bold ${palette.readRed}";
        };
        hostname = {
          style = "bold ${palette.muted}";
        };
        nix_shell = {
          style = "bold ${palette.ok}";
        };

        character = {
          success_symbol = "[❯](bold ${palette.readGrey})";
          error_symbol = "[❯](bold ${palette.readRed})";
        };
      };
    };
  };
}
