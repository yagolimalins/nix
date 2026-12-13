# Package ships "Zen Browser (Beta)"; drop the channel suffix in the launcher.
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
  config = lib.mkIf cfg.enable {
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
