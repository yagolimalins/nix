# Helix editor settings + Tokyo Night Storm theme gate.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.helix;
  themeCfg = config.${namespace}.theme;
  on = lib.${namespace}.packageGroupOn config.${namespace}.packages;
in
{
  config = lib.mkIf (cfg.enable && on "editors") {
    programs.helix.settings = {
      editor = {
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
    // lib.optionalAttrs themeCfg.enable {
      theme = "tokyonight_storm";
    };
  };
}
