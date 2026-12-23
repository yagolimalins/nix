# Zen profile prefs (layout, privacy, downloads, theme).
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
    programs.zen-browser.profiles.default.settings = {
      # Multiple toolbars: expanded sidebar + top bar (not Single Toolbar).
      "zen.view.sidebar-expanded" = true;
      "zen.view.use-single-toolbar" = false;

      # Compact mode at startup; hide sidebar and top toolbar ("Hide both").
      "zen.view.compact.enable-at-startup" = true;
      "zen.view.compact.hide-tabbar" = true;
      "zen.view.compact.hide-toolbar" = true;

      # Keep Google/etc. logins across restarts (same fix as LibreWolf).
      "privacy.sanitize.sanitizeOnShutdown" = false;
      "privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
      # No form history of any kind.
      "privacy.clearOnShutdown_v2.formdata" = true;

      # Settings → Privacy: "Tell websites not to sell or share my data" (GPC).
      "privacy.globalprivacycontrol.enabled" = true;
      "privacy.globalprivacycontrol.pbmode.enabled" = true;
      "privacy.globalprivacycontrol.functionality.enabled" = true;

      # iQIYI PT dub: audio track is http://akmcdnoversea… (ssl=0) on an https page.
      # HTTPS-Only upgrade fails (bad CDN cert); mixed-active block then kills the fetch.
      "dom.security.https_only_mode" = false;
      "security.mixed_content.block_active_content" = false;

      # Disable Firefox Translations (no offer to translate pages).
      "browser.translations.enable" = false;
      "browser.translations.automaticallyPopup" = false;
      "browser.formfill.enable" = false;
      "extensions.formautofill.addresses.enabled" = false;
      "extensions.formautofill.creditCards.enabled" = false;
      "signon.rememberSignons" = false;

      # Always save downloads to ~/Downloads (no ask-where dialog).
      "browser.download.useDownloadDir" = true;
      "browser.download.folderList" = 2;
      "browser.download.dir" = "${config.home.homeDirectory}/Downloads";

      # Restore previous windows and tabs on startup.
      "browser.startup.page" = 3;
      "browser.sessionstore.privacy_level" = 0;

      # New tabs at the bottom of the sidebar.
      # Zen's own layout pref (not just Firefox insertAfter*): default true = top.
      "zen.view.show-newtab-button-top" = false;
      "browser.tabs.insertAfterCurrent" = false;
      "browser.tabs.insertRelatedAfterCurrent" = false;

      # Ctrl+Tab in visual sidebar order (not MRU).
      "browser.ctrlTab.sortByRecentlyUsed" = false;

      # WhiteSur dark + Inter (mirror LibreWolf).
      "ui.systemUsesDarkTheme" = 1;
      "browser.theme.content.theme" = 0;
      "browser.theme.toolbar-theme" = 0;
      "layout.css.prefers-color-scheme.content-override" = 2;
      "font.name.sans-serif.x-western" = "Inter";
      "font.name.sans-serif.x-unicode" = "Inter";

      "browser.urlbar.placeholderName" = "Google";
      "browser.urlbar.placeholderName.private" = "Google";

      # Hide search-engine icon row in the urlbar (Ctrl+T); @aliases still work.
      "zen.urlbar.hide-one-offs" = true;
    };
  };
}
