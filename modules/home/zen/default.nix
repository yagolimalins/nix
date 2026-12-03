#
# zen — Home Manager profile (community flake programs.zen-browser)
#
{
  config,
  lib,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.zen;
in
{
  options.${namespace}.zen.enable = lib.mkEnableOption "Zen Browser with collapsed sidebar by default";

  config = lib.mkIf cfg.enable {
    programs.zen-browser = {
      enable = true;

      profiles.default = {
        id = 0;
        name = "default";
        isDefault = true;

        settings = {
          # Collapsed Toolbar: icon sidebar (not Single Toolbar / expanded).
          "zen.view.sidebar-expanded" = false;
          "zen.view.use-single-toolbar" = false;
        };
      };
    };
  };
}
