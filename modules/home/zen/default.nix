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

          # Keep Google/etc. logins across restarts (same fix as LibreWolf).
          "privacy.sanitize.sanitizeOnShutdown" = false;
          "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
          "privacy.clearOnShutdown_v2.formdata" = false;
        };
      };
    };

    # Package ships "Zen Browser (Beta)"; drop the channel suffix in the launcher.
    xdg.desktopEntries."zen-beta" = {
      name = "Zen Browser";
      genericName = "Web Browser";
      exec = "zen-beta --name zen-beta %U";
      icon = "zen-browser";
      terminal = false;
      categories = [
        "Network"
        "WebBrowser"
      ];
      mimeType = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "application/vnd.mozilla.xul+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      startupNotify = true;
      settings.StartupWMClass = "zen-beta";
      actions = {
        new-private-window = {
          name = "New Private Window";
          exec = "zen-beta --private-window %U";
        };
        new-window = {
          name = "New Window";
          exec = "zen-beta --new-window %U";
        };
        profile-manager-window = {
          name = "Profile Manager";
          exec = "zen-beta --ProfileManager";
        };
      };
    };
  };
}
