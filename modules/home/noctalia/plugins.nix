# Enabled plugins and Wallhaven browser placement.
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.noctalia;
in
{
  config = lib.mkIf cfg.enable {
    programs.noctalia.settings = {
      plugins.enabled = [ "noctalia/wallhaven" ];

      # Wallhaven browser — floating center (exception to bar-attached panels).
      plugin_settings."noctalia/wallhaven" = {
        browser_placement = "floating";
        browser_position = "center";
        browser_open_near_click = false;
      };
    };
  };
}
